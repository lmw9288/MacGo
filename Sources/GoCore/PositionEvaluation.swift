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
    /// deterministic liberty-aware influence diffusion with half-move tempo correction.
    /// Zero random jitter and no ply-to-ply sawtooth oscillation.
    func estimatePosition(komi: Double, nextTurn: StoneColor = .black, simulations: Int = 24) -> PositionEvaluation {
        let total = size * size

        // 1. Liberty-aware influence diffusion (deterministic)
        var influence = Array(repeating: 0.0, count: total)
        for i in 0..<total {
            guard let c = grid[i] else { continue }
            let sign = c == .black ? 1.0 : -1.0
            let (_, libs) = groupAndLiberties(at: i)
            let strength: Double
            switch libs.count {
            case 1: strength = 0.25
            case 2: strength = 0.65
            default: strength = 1.0
            }
            let p = point(for: i)
            let radius = size == 19 ? 5 : 4
            for dy in -radius...radius {
                let ny = p.y + dy
                guard ny >= 0, ny < size else { continue }
                for dx in -radius...radius {
                    let nx = p.x + dx
                    guard nx >= 0, nx < size else { continue }
                    let dist = abs(dx) + abs(dy)
                    if dist <= radius {
                        let j = ny * size + nx
                        influence[j] += sign * strength / Double(1 + dist * dist)
                    }
                }
            }
        }

        // 2. Smooth territory ownership in [-1, 1]
        var finalOwnership = Array(repeating: 0.0, count: total)
        var blackArea = 0.0
        var whiteArea = 0.0

        for i in 0..<total {
            if let stone = grid[i] {
                let (_, libs) = groupAndLiberties(at: i)
                let aliveWeight = libs.count == 1 ? 0.35 : 1.0
                let val = (stone == .black ? 1.0 : -1.0) * aliveWeight
                finalOwnership[i] = val
                if stone == .black { blackArea += aliveWeight } else { whiteArea += aliveWeight }
            } else {
                // Smoothly map influence to [-1, 1] without hard cutoffs
                let own = tanh(influence[i] * 0.55)
                finalOwnership[i] = own
                if own > 0 {
                    blackArea += own
                } else {
                    whiteArea += -own
                }
            }
        }

        // 3. Half-move tempo correction:
        // After Black plays, Black temporarily has +1 stone & its influence on the board,
        // while White holds the next move (sente). Compensate by half a move's area+influence (~2.8 pts)
        // in favor of `nextTurn` so alternating moves stay smooth.
        let tempoCredit = 2.8
        let tempoAdjustment = (nextTurn == .black) ? tempoCredit : -tempoCredit

        let whiteTotal = whiteArea + komi
        let lead = (blackArea - whiteTotal) + tempoAdjustment
        let scale = size == 19 ? 10.0 : 6.5
        let winRate = 1.0 / (1.0 + exp(-lead / scale))

        return PositionEvaluation(
            ownership: finalOwnership,
            blackEstimate: blackArea + (nextTurn == .black ? tempoCredit : 0.0),
            whiteEstimate: whiteTotal + (nextTurn == .white ? tempoCredit : 0.0),
            komi: komi,
            blackWinRate: max(0.02, min(0.98, winRate))
        )
    }
}
