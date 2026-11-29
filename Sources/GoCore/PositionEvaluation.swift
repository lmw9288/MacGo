import Foundation

public struct PositionEvaluation: Equatable, Sendable {
    /// Per-intersection ownership in [-1.0, 1.0]: +1.0 = Black, -1.0 = White, 0.0 = neutral
    public let ownership: [Double]
    public let blackEstimate: Double
    public let whiteEstimate: Double
    public let komi: Double
    public let blackWinRate: Double

    public var lead: Double {
        blackEstimate - whiteEstimate
    }

    public var leadDescription: String {
        let diff = abs(lead)
        if diff < 0.8 {
            return "形势接近"
        }
        let leader = lead > 0 ? "黑领先" : "白领先"
        return String(format: "%@ %.1f 目", leader, diff)
    }
}

public extension GoBoard {
    /// Estimates current territory ownership, area score, and win rate using
    /// influence diffusion combined with fast tactical rollouts from `nextTurn`.
    func estimatePosition(komi: Double, nextTurn: StoneColor = .black, simulations: Int = 24) -> PositionEvaluation {
        let total = size * size
        var ownershipAccum = Array(repeating: 0.0, count: total)

        // 1. Influence diffusion baseline (fast spatial territory intuition)
        var influence = Array(repeating: 0.0, count: total)
        for i in 0..<total {
            guard let c = grid[i] else { continue }
            let sign = c == .black ? 1.0 : -1.0
            let (_, libs) = groupAndLiberties(at: i)
            let strength = libs.count == 1 ? 0.35 : 1.0
            let p = point(for: i)
            for j in 0..<total {
                let q = point(for: j)
                let dist = abs(p.x - q.x) + abs(p.y - q.y)
                if dist <= 4 {
                    influence[j] += sign * strength / Double(1 + dist * dist)
                }
            }
        }

        // 2. Fast mini-rollouts starting from `nextTurn`.
        // Balance stone-count parity: when White is to move, Black has +1 stone on board,
        // so use an odd step count (White gets 1 extra move). When Black is to move, use an even step count.
        let sims = max(simulations, 12)
        let baseSteps = size == 19 ? 40 : 28
        let rolloutSteps = (nextTurn == .white) ? (baseSteps + 1) : baseSteps
        var leadSum = 0.0

        for _ in 0..<sims {
            var simBoard = self
            var turn: StoneColor = nextTurn
            var passes = 0

            for _ in 0..<rolloutSteps {
                let start = Int.random(in: 0..<total)
                var chosen: BoardPoint?
                for k in 0..<min(total, 18) {
                    let idx = (start + k * 5) % total
                    if simBoard.grid[idx] != nil { continue }
                    let p = simBoard.point(for: idx)
                    if !simBoard.isTrueEye(at: p, for: turn) && simBoard.isLegalMove(at: p, color: turn) {
                        chosen = p
                        break
                    }
                }
                if let pt = chosen {
                    _ = try? simBoard.play(at: pt, color: turn)
                    passes = 0
                } else {
                    simBoard.clearKo()
                    passes += 1
                    if passes >= 2 { break }
                }
                turn = turn.opposite
            }

            let simScore = simBoard.chineseScore(komi: komi)
            leadSum += (simScore.blackTotal - simScore.whiteTotal)

            // Flood-fill final simBoard ownership for visual overlay
            var visited = Array(repeating: false, count: total)
            for i in 0..<total {
                if let c = simBoard.grid[i] {
                    ownershipAccum[i] += (c == .black ? 1.0 : -1.0)
                    continue
                }
                if visited[i] { continue }
                var region: [Int] = []
                var touchesB = false
                var touchesW = false
                var stack = [i]
                visited[i] = true
                while let curr = stack.popLast() {
                    region.append(curr)
                    for nb in simBoard.neighbors(of: curr) {
                        if let nc = simBoard.grid[nb] {
                            if nc == .black { touchesB = true } else { touchesW = true }
                        } else if !visited[nb] {
                            visited[nb] = true
                            stack.append(nb)
                        }
                    }
                }
                if touchesB && !touchesW {
                    for r in region { ownershipAccum[r] += 1.0 }
                } else if touchesW && !touchesB {
                    for r in region { ownershipAccum[r] -= 1.0 }
                }
            }
        }

        // Blend rollout ownership (85%) + spatial influence (15%) for board overlay
        var finalOwnership = Array(repeating: 0.0, count: total)
        var overlayBlack = 0.0
        var overlayWhite = 0.0

        for i in 0..<total {
            if let stone = grid[i] {
                let val = stone == .black ? 1.0 : -1.0
                finalOwnership[i] = val
                if stone == .black { overlayBlack += 1.0 } else { overlayWhite += 1.0 }
            } else {
                let simOwn = ownershipAccum[i] / Double(sims)
                let infOwn = max(-1.0, min(1.0, influence[i] * 0.65))
                let blended = max(-1.0, min(1.0, simOwn * 0.85 + infOwn * 0.15))
                finalOwnership[i] = blended
                if blended > 0.25 {
                    overlayBlack += blended
                } else if blended < -0.25 {
                    overlayWhite += -blended
                }
            }
        }

        // Use unbiased rollout score lead so ply-to-ply stone count alternation never causes sawtooth oscillation
        let avgLead = leadSum / Double(sims)
        let scale = size == 19 ? 8.0 : 5.0
        let winRate = 1.0 / (1.0 + exp(-avgLead / scale))

        return PositionEvaluation(
            ownership: finalOwnership,
            blackEstimate: overlayBlack,
            whiteEstimate: overlayWhite + komi,
            komi: komi,
            blackWinRate: max(0.02, min(0.98, winRate))
        )
    }
}
