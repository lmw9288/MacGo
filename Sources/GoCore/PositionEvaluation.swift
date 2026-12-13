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
    private static let influenceDistanceWeights: [Double] = (0...10).map { 1.0 / Double(1 + $0 * $0) }

    /// Exact evaluation matching `chineseScore(komi:deadStones:)` and `territoryMap(deadStones:)`
    /// once the game is in scoring or finished with known dead stones.
    func evaluationFromScoring(komi: Double, deadStones: Set<BoardPoint> = []) -> PositionEvaluation {
        let total = size * size
        let summary = chineseScore(komi: komi, deadStones: deadStones)
        let owners = territoryMap(deadStones: deadStones)
        var ownership = Array(repeating: 0.0, count: total)

        for i in 0..<total {
            let pt = point(for: i)
            if let stone = grid[i] {
                if !deadStones.contains(pt) {
                    ownership[i] = stone == .black ? 1.0 : -1.0
                }
            } else if let owner = owners[i] {
                ownership[i] = owner == .black ? 1.0 : -1.0
            }
        }

        let lead = summary.blackTotal - summary.whiteTotal
        let winRate: Double
        if abs(lead) < 0.05 {
            winRate = 0.5
        } else {
            winRate = lead > 0 ? 0.98 : 0.02
        }

        return PositionEvaluation(
            ownership: ownership,
            blackEstimate: summary.blackTotal,
            whiteEstimate: summary.whiteTotal,
            komi: komi,
            blackWinRate: winRate
        )
    }

    /// Estimates current territory ownership, area score, and win rate using
    /// deterministic single-pass group strength + enclosed territory + influence diffusion + decaying tempo correction.
    func estimatePosition(komi: Double, nextTurn: StoneColor = .black, simulations: Int = 24) -> PositionEvaluation {
        let total = size * size

        // 0. Compute per-stone group liberty strength & group size in a single allocation-free flood pass
        var stoneStrength = Array(repeating: 0.0, count: total)
        var groupSizeOfStone = Array(repeating: 0, count: total)
        var groupLibsOfStone = Array(repeating: 0, count: total)
        var visited = Array(repeating: false, count: total)
        var libStamp = Array(repeating: 0, count: total)
        var stamp = 0
        var stack: [Int] = []
        stack.reserveCapacity(24)
        var groupStones: [Int] = []
        groupStones.reserveCapacity(24)

        for i in 0..<total {
            guard let color = grid[i], !visited[i] else { continue }
            stamp += 1
            var libCount = 0
            stack.removeAll(keepingCapacity: true)
            groupStones.removeAll(keepingCapacity: true)
            visited[i] = true
            stack.append(i)

            while let curr = stack.popLast() {
                groupStones.append(curr)
                let cy = curr / size
                let cx = curr - cy * size
                if cx > 0 {
                    let nb = curr - 1
                    if let g = grid[nb] {
                        if g == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
                    } else if libStamp[nb] != stamp {
                        libStamp[nb] = stamp; libCount += 1
                    }
                }
                if cx + 1 < size {
                    let nb = curr + 1
                    if let g = grid[nb] {
                        if g == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
                    } else if libStamp[nb] != stamp {
                        libStamp[nb] = stamp; libCount += 1
                    }
                }
                if cy > 0 {
                    let nb = curr - size
                    if let g = grid[nb] {
                        if g == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
                    } else if libStamp[nb] != stamp {
                        libStamp[nb] = stamp; libCount += 1
                    }
                }
                if cy + 1 < size {
                    let nb = curr + size
                    if let g = grid[nb] {
                        if g == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
                    } else if libStamp[nb] != stamp {
                        libStamp[nb] = stamp; libCount += 1
                    }
                }
            }

            let strength: Double
            switch libCount {
            case 1: strength = 0.25
            case 2: strength = 0.65
            default: strength = 1.0
            }
            for s in groupStones {
                stoneStrength[s] = strength
                groupSizeOfStone[s] = groupStones.count
                groupLibsOfStone[s] = libCount
            }
        }

        // 1. Liberty-aware influence diffusion (deterministic, division-free coordinates)
        var influence = Array(repeating: 0.0, count: total)
        let radius = size == 19 ? 5 : 4
        var stoneIdx = 0
        for py in 0..<size {
            let yMin = max(0, py - radius)
            let yMax = min(size - 1, py + radius)
            for px in 0..<size {
                if let c = grid[stoneIdx] {
                    let sign = c == .black ? 1.0 : -1.0
                    let strength = stoneStrength[stoneIdx]
                    let signedStrength = sign * strength
                    let xMin = max(0, px - radius)
                    let xMax = min(size - 1, px + radius)

                    for ny in yMin...yMax {
                        let dy = abs(ny - py)
                        let rem = radius - dy
                        let rowOffset = ny * size
                        for nx in max(xMin, px - rem)...min(xMax, px + rem) {
                            let dx = abs(nx - px)
                            influence[rowOffset + nx] += signedStrength * Self.influenceDistanceWeights[dx + dy]
                        }
                    }
                }
                stoneIdx += 1
            }
        }

        // 2. Smooth territory ownership in [-1, 1], treating strictly single-color enclosed regions (when both colors are on board and border is healthy) as solid territory
        var blackStones = 0
        var whiteStones = 0
        for g in grid {
            if g == .black { blackStones += 1 }
            else if g == .white { whiteStones += 1 }
        }
        let bothColorsPresent = blackStones > 0 && whiteStones > 0
        let enclosedOwners: [StoneColor?] = bothColorsPresent ? territoryMap() : Array(repeating: nil, count: total)
        var finalOwnership = Array(repeating: 0.0, count: total)
        var blackArea = 0.0
        var whiteArea = 0.0
        var openUnsettledCount = 0

        for i in 0..<total {
            if let stone = grid[i] {
                let sign = stone == .black ? 1.0 : -1.0
                let selfWeight = sign * stoneStrength[i] * Self.influenceDistanceWeights[0]
                let externalInf = influence[i] - selfWeight
                let isSurroundedDead = bothColorsPresent
                    && groupSizeOfStone[i] <= 4
                    && groupLibsOfStone[i] <= 5
                    && (sign * externalInf) < -0.55

                if isSurroundedDead {
                    let val = -sign * 0.85
                    finalOwnership[i] = val
                    if stone == .black { whiteArea += 0.85 } else { blackArea += 0.85 }
                } else {
                    let aliveWeight = stoneStrength[i] <= 0.25 ? 0.15 : (stoneStrength[i] <= 0.45 ? 0.65 : 1.0)
                    let val = sign * aliveWeight
                    finalOwnership[i] = val
                    if stone == .black { blackArea += aliveWeight } else { whiteArea += aliveWeight }
                }
            } else if let solidOwner = enclosedOwners[i] {
                let py = i / size
                let px = i - py * size
                var borderHealthy = true
                if px > 0, grid[i - 1] == solidOwner, stoneStrength[i - 1] < 0.65 { borderHealthy = false }
                if px + 1 < size, grid[i + 1] == solidOwner, stoneStrength[i + 1] < 0.65 { borderHealthy = false }
                if py > 0, grid[i - size] == solidOwner, stoneStrength[i - size] < 0.65 { borderHealthy = false }
                if py + 1 < size, grid[i + size] == solidOwner, stoneStrength[i + size] < 0.65 { borderHealthy = false }

                if borderHealthy {
                    let val = solidOwner == .black ? 1.0 : -1.0
                    finalOwnership[i] = val
                    if solidOwner == .black { blackArea += 1.0 } else { whiteArea += 1.0 }
                } else {
                    openUnsettledCount += 1
                    let inf = influence[i]
                    if inf == 0.0 { continue }
                    let own = tanh(inf * 0.55)
                    finalOwnership[i] = own
                    if own > 0 { blackArea += own } else { whiteArea += -own }
                }
            } else {
                openUnsettledCount += 1
                let inf = influence[i]
                if inf == 0.0 { continue }
                let own = tanh(inf * 0.55)
                finalOwnership[i] = own
                if own > 0 {
                    blackArea += own
                } else {
                    whiteArea += -own
                }
            }
        }

        // 3. Half-move tempo correction that scales down smoothly as open space settles
        let openRatio = min(1.0, Double(openUnsettledCount) / Double(max(18, total / 4)))
        let tempoCredit = 2.8 * openRatio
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

    /// Returns auto-detected dead stones and a Fox/Yike-aligned score summary for photo boards.
    /// Uses strict Chinese flood-fill when boundaries are closed, and falls back to AI ownership
    /// when unclosed boundaries/dame would otherwise zero out large territories.
    func smartPhotoScoreSummary(
        komi: Double,
        nextTurn: StoneColor = .black,
        manualDeadStones: Set<BoardPoint>? = nil
    ) -> (summary: ScoreSummary, isAIEstimated: Bool, deadStones: Set<BoardPoint>) {
        var workingBoard = self
        let deadToApply: Set<BoardPoint>
        if let manualDeadStones {
            deadToApply = manualDeadStones
        } else {
            let baseEval = estimatePosition(komi: komi, nextTurn: nextTurn, simulations: 24)
            var autoDead = Set<BoardPoint>()
            let total = size * size
            for i in 0..<total {
                guard let stone = grid[i] else { continue }
                let own = baseEval.ownership[i]
                if (stone == .black && own < -0.35) || (stone == .white && own > 0.35) {
                    autoDead.insert(point(for: i))
                }
            }
            deadToApply = autoDead
        }

        let strict = chineseScore(komi: komi, deadStones: deadToApply)
        let total = size * size
        let unsettled = total - Int((strict.blackStonesAndTerritory + strict.whiteStonesAndTerritory).rounded())
        let maxClosedDame = max(4, total / 28)
        if unsettled <= maxClosedDame {
            return (strict, false, deadToApply)
        }

        for pt in deadToApply where workingBoard.isValid(pt) {
            workingBoard.placeSetupStone(at: pt, color: nil)
        }
        let eval = workingBoard.estimatePosition(komi: komi, nextTurn: nextTurn, simulations: 24)
        let bEst = (eval.blackEstimate * 2.0).rounded() / 2.0
        let wBase = max(0.0, ((eval.whiteEstimate - komi) * 2.0).rounded() / 2.0)
        return (
            ScoreSummary(blackStonesAndTerritory: bEst, whiteStonesAndTerritory: wBase, komi: komi),
            true,
            deadToApply
        )
    }
}
