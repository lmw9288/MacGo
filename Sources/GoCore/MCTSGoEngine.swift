import Foundation

public final class MCTSGoEngine: GoEngine, @unchecked Sendable {
    public let difficulty: AIDifficulty
    public let style: AIStyle
    public var name: String {
        style == .balanced ? "内置 AI (\(difficulty.rawValue))" : "内置 AI (\(difficulty.rawValue)·\(style.shortName))"
    }

    public init(difficulty: AIDifficulty = .intermediate, style: AIStyle = .balanced) {
        self.difficulty = difficulty
        self.style = style
    }

    public func generateMove(for game: GoGame, color: StoneColor) async throws -> Move {
        let board = game.board
        let komi = game.komi
        let lastPoint = game.lastMovePoint
        let moveCount = game.history.count
        let consecutivePasses = game.consecutivePasses
        let activeStyle = style

        return await Task.detached(priority: .userInitiated) { [difficulty] in
            if Task.isCancelled { return .pass }

            // If opponent just passed and we are ahead in Chinese score with no obvious urgent captures, pass too
            if consecutivePasses == 1 && moveCount > board.size * 2 {
                let score = board.chineseScore(komi: komi)
                let margin = color == .black ? (score.blackTotal - score.whiteTotal) : (score.whiteTotal - score.blackTotal)
                if margin > 0.5 && !Self.hasImmediateTacticalMove(on: board, color: color) {
                    return .pass
                }
            }

            // If every remaining empty region is owned by only one side (game is settled) and we are ahead,
            // pass instead of filling our own territory / playing pointless moves inside settled areas.
            if moveCount > board.size * 2 && !Self.hasContestedEmptyRegion(on: board) && !Self.hasImmediateTacticalMove(on: board, color: color) {
                let score = board.chineseScore(komi: komi)
                let margin = color == .black ? (score.blackTotal - score.whiteTotal) : (score.whiteTotal - score.blackTotal)
                if margin > 0.5 {
                    return .pass
                }
            }

            // Immediate capture check: in opening/midgame, never miss a clean capture of an opponent group in atari
            // (skip trivial 1-stone grabs sitting inside our own already-enclosed territory, and never blindly grab
            // a smaller group while a larger friendly group is in atari).
            if moveCount < board.size * 3, let capture = Self.findBestImmediateCapture(on: board, color: color) {
                let ownUrgent = Self.largestOwnAtariGroupSize(on: board, color: color)
                if (capture.count >= 2 && capture.count >= ownUrgent) || (ownUrgent <= 1 && !capture.isInsideOwnTerritory) {
                    return .play(capture.point)
                }
            }

            let searchResult = await Self.runParallelSearch(
                board: board,
                color: color,
                komi: komi,
                lastPoint: lastPoint,
                moveCount: moveCount,
                style: activeStyle,
                maxSims: difficulty.maxSimulations,
                budget: difficulty.timeBudgetSeconds,
                rolloutDepth: difficulty.rolloutDepth
            )

            guard let best = searchResult.rankedStats.first else {
                let lateThreshold = board.size == 9 ? 22 : (board.size == 13 ? 60 : 120)
                if moveCount > lateThreshold {
                    return .pass
                }
                if let fallback = searchResult.fallbackPoint {
                    return .play(fallback)
                }
                return .pass
            }

            // Auto-resign only well past opening when both MCTS & higher-confidence evaluation show a hopeless deficit
            let minResignMoves = board.size == 9 ? 40 : (board.size == 13 ? 75 : 130)
            if moveCount >= minResignMoves && best.visits >= 20 {
                let mctsWinRate = best.wins / Double(max(best.visits, 1))
                if mctsWinRate < 0.03 {
                    let eval = board.estimatePosition(komi: komi, nextTurn: color, simulations: 60)
                    let aiWinRate = color == .black ? eval.blackWinRate : (1.0 - eval.blackWinRate)
                    let aiLead = color == .black ? eval.lead : -eval.lead
                    let resignDeficit = board.size == 9 ? 18.0 : (board.size == 13 ? 24.0 : 35.0)
                    if aiWinRate < 0.04 && aiLead < -resignDeficit {
                        return .resign
                    }
                }
            }

            return .play(best.point)
        }.value
    }

    public func suggestMoves(for game: GoGame, color: StoneColor, count: Int = 3) async -> [MoveSuggestion] {
        let board = game.board
        let komi = game.komi
        let lastPoint = game.lastMovePoint
        let moveCount = game.history.count

        if Task.isCancelled { return [] }
        let searchResult = await Self.runParallelSearch(
            board: board,
            color: color,
            komi: komi,
            lastPoint: lastPoint,
            moveCount: moveCount,
            style: style,
            maxSims: 4800,
            budget: 1.0,
            rolloutDepth: board.size == 19 ? 54 : 44
        )

        var suggestions: [MoveSuggestion] = []
        for (idx, stat) in searchResult.rankedStats.prefix(count).enumerated() {
            let wr = stat.visits > 0 ? (stat.wins / Double(stat.visits)) : 0.5
            suggestions.append(
                MoveSuggestion(
                    rank: idx + 1,
                    point: stat.point,
                    winRate: max(0.01, min(0.99, wr)),
                    visits: stat.visits
                )
            )
        }
        if suggestions.isEmpty, let fallback = searchResult.fallbackPoint {
            suggestions.append(MoveSuggestion(rank: 1, point: fallback, winRate: 0.5, visits: 1))
        }
        return suggestions
    }

    private struct RootMoveStat: Sendable {
        let point: BoardPoint
        var visits: Int
        var wins: Double
    }

    private static func runParallelSearch(
        board: GoBoard,
        color: StoneColor,
        komi: Double,
        lastPoint: BoardPoint?,
        moveCount: Int,
        style: AIStyle,
        maxSims: Int,
        budget: TimeInterval,
        rolloutDepth: Int
    ) async -> (rankedStats: [RootMoveStat], fallbackPoint: BoardPoint?) {
        let cores = ProcessInfo.processInfo.activeProcessorCount
        let workerCount = maxSims >= 300 ? min(max(cores, 2), 6) : 1
        let simsPerWorker = max(1, maxSims / workerCount)

        if workerCount == 1 {
            let single = runSearch(
                board: board,
                color: color,
                komi: komi,
                lastPoint: lastPoint,
                moveCount: moveCount,
                style: style,
                maxSims: maxSims,
                budget: budget,
                rolloutDepth: rolloutDepth
            )
            return (
                single.rankedChildren.compactMap {
                    guard let pt = $0.move else { return nil }
                    return RootMoveStat(point: pt, visits: $0.visits, wins: $0.wins)
                },
                single.fallbackPoint
            )
        }

        let results = await withTaskGroup(of: ([RootMoveStat], BoardPoint?).self) { group in
            for _ in 0..<workerCount {
                group.addTask(priority: .userInitiated) {
                    let single = runSearch(
                        board: board,
                        color: color,
                        komi: komi,
                        lastPoint: lastPoint,
                        moveCount: moveCount,
                        style: style,
                        maxSims: simsPerWorker,
                        budget: budget,
                        rolloutDepth: rolloutDepth
                    )
                    let stats = single.rankedChildren.compactMap { node -> RootMoveStat? in
                        guard let pt = node.move else { return nil }
                        return RootMoveStat(point: pt, visits: node.visits, wins: node.wins)
                    }
                    return (stats, single.fallbackPoint)
                }
            }

            var merged: [BoardPoint: RootMoveStat] = [:]
            var fallback: BoardPoint?
            for await (stats, fb) in group {
                if fallback == nil { fallback = fb }
                for s in stats {
                    if var existing = merged[s.point] {
                        existing.visits += s.visits
                        existing.wins += s.wins
                        merged[s.point] = existing
                    } else {
                        merged[s.point] = s
                    }
                }
            }
            let maxVisits = merged.values.map(\.visits).max() ?? 0
            let minRobustVisits = max(1, (maxVisits * 3) / 4)
            let ranked = merged.values.sorted { a, b in
                let aRobust = a.visits >= minRobustVisits
                let bRobust = b.visits >= minRobustVisits
                if aRobust != bRobust {
                    return aRobust
                }
                if aRobust && bRobust {
                    let lcbA = (a.wins / Double(a.visits)) - 0.35 / sqrt(Double(a.visits))
                    let lcbB = (b.wins / Double(b.visits)) - 0.35 / sqrt(Double(b.visits))
                    if lcbA != lcbB {
                        return lcbA > lcbB
                    }
                }
                if a.visits != b.visits { return a.visits > b.visits }
                if a.wins != b.wins { return a.wins > b.wins }
                if a.point.y != b.point.y { return a.point.y < b.point.y }
                return a.point.x < b.point.x
            }
            return (ranked, fallback)
        }
        return results
    }

    private static func runSearch(
        board: GoBoard,
        color: StoneColor,
        komi: Double,
        lastPoint: BoardPoint?,
        moveCount: Int,
        style: AIStyle,
        maxSims: Int,
        budget: TimeInterval,
        rolloutDepth: Int
    ) -> (rankedChildren: [MCTSNode], fallbackPoint: BoardPoint?) {
        let candidates = Self.selectCandidates(
            board: board,
            color: color,
            lastPoint: lastPoint,
            moveCount: moveCount,
            style: style,
            limit: board.size == 9 ? 28 : 36
        )

        if candidates.isEmpty {
            return ([], nil)
        }

        if candidates.count == 1 && moveCount > board.size * board.size / 2 {
            return ([], candidates[0].point)
        }

        let root = MCTSNode(
            board: board,
            turn: color,
            move: nil,
            prior: 0,
            untriedMoves: candidates
        )

        let boardTotal = board.size * board.size
        var blackStamp = Array<UInt32>(repeating: 0, count: boardTotal)
        var whiteStamp = Array<UInt32>(repeating: 0, count: boardTotal)
        var cavityStamp = Array<UInt32>(repeating: 0, count: boardTotal)
        var libStamp = Array<UInt32>(repeating: 0, count: boardTotal)
        var cavityStampGen: UInt32 = 0
        var libStampGen: UInt32 = 0
        var emptyQueue: [Int] = []
        emptyQueue.reserveCapacity(12)
        var oppSeeds: [Int] = []
        oppSeeds.reserveCapacity(24)
        var oppStack: [Int] = []
        oppStack.reserveCapacity(32)

        let start = Date()
        var sims = 0
        let earlyCheckMinSims = max(80, (maxSims * 3) / 5)
        while sims < maxSims {
            if sims & 15 == 0 {
                if Task.isCancelled { break }
                if Date().timeIntervalSince(start) >= budget { break }
            }
            if sims >= earlyCheckMinSims && (sims & 31 == 0) && root.children.count >= 2 {
                var top1 = 0
                var top2 = 0
                for c in root.children {
                    if c.visits > top1 {
                        top2 = top1
                        top1 = c.visits
                    } else if c.visits > top2 {
                        top2 = c.visits
                    }
                }
                if top1 * 10 > sims * 8 && Double(top1) > Double(max(top2, 1)) * 4.0 {
                    break
                }
            }

            // 1. Selection with progressive widening (explore top candidates deeper before expanding low-prior tail)
            var node = root
            while !node.children.isEmpty {
                if node.hasUntriedMoves {
                    let vSqrt = sqrt(Double(max(node.visits, 1)))
                    let allowed: Int
                    if node.depth == 0 {
                        allowed = max(6, Int(2.4 * vSqrt))
                    } else if node.depth == 1 {
                        allowed = max(4, Int(1.8 * vSqrt))
                    } else {
                        allowed = max(3, Int(1.4 * vSqrt))
                    }
                    if node.children.count < allowed {
                        break
                    }
                }
                let exp: Double = node.depth == 0 ? 1.25 : (node.depth == 1 ? 1.05 : 0.85)
                node = node.selectChild(exploration: exp)
            }

            // 2. Expansion (progressive narrowing by depth for deeper tactical reading)
            if let nextCandidate = node.popUntriedMove() {
                var nextBoard = node.board
                _ = nextBoard.playFast(at: board.index(for: nextCandidate.point), color: node.turn)
                let nextTurn = node.turn.opposite
                let childLimit = node.depth == 0 ? 18 : (node.depth == 1 ? 14 : 10)
                let childCandidates = Self.selectCandidates(
                    board: nextBoard,
                    color: nextTurn,
                    lastPoint: nextCandidate.point,
                    moveCount: moveCount + node.depth + 1,
                    style: style,
                    limit: childLimit,
                    includeOpeningBook: node.depth < 1
                )
                let child = MCTSNode(
                    board: nextBoard,
                    turn: nextTurn,
                    move: nextCandidate.point,
                    prior: nextCandidate.prior,
                    parent: node,
                    untriedMoves: childCandidates,
                    depth: node.depth + 1
                )
                node.children.append(child)
                node = child
            }

            // 3. Simulation (Rollout with zero-allocation timestamp AMAF tracking for RAVE)
            let simStamp = UInt32(sims + 1)
            var trace: MCTSNode? = node
            while let curr = trace, let mv = curr.move {
                let ptIdx = curr.board.index(for: mv)
                if curr.parent?.turn == .black { blackStamp[ptIdx] = simStamp }
                else { whiteStamp[ptIdx] = simStamp }
                trace = curr.parent
            }

            let winner = Self.rollout(
                from: node.board,
                turn: node.turn,
                initialLastIdx: node.move.map { node.board.index(for: $0) },
                komi: komi,
                maxSteps: rolloutDepth,
                simStamp: simStamp,
                blackStamp: &blackStamp,
                whiteStamp: &whiteStamp,
                cavityStamp: &cavityStamp,
                libStamp: &libStamp,
                cavityStampGen: &cavityStampGen,
                libStampGen: &libStampGen,
                emptyQueue: &emptyQueue,
                oppSeeds: &oppSeeds,
                oppStack: &oppStack
            )

            // 4. Backpropagation (UCB + RAVE/AMAF, including root node)
            var current: MCTSNode? = node
            while let curr = current {
                curr.visits += 1
                if let parentTurn = curr.parent?.turn {
                    if winner == parentTurn {
                        curr.wins += 1.0
                    }
                } else if winner == color {
                    curr.wins += 1.0
                }
                if !curr.children.isEmpty {
                    let isBlack = (curr.turn == .black)
                    let raveWon = (winner == curr.turn)
                    let bSize = curr.board.size
                    for child in curr.children {
                        if let mv = child.move {
                            let idx = mv.y * bSize + mv.x
                            let playedInSim = isBlack ? (blackStamp[idx] == simStamp) : (whiteStamp[idx] == simStamp)
                            if playedInSim {
                                child.raveVisits += 1
                                if raveWon {
                                    child.raveWins += 1.0
                                }
                            }
                        }
                    }
                }
                current = curr.parent
            }

            sims += 1
        }

        let ranked = root.children.sorted {
            if $0.visits == $1.visits {
                return $0.wins > $1.wins
            }
            return $0.visits > $1.visits
        }
        return (ranked, candidates.first?.point)
    }

    // MARK: - Heuristic Candidate Selection

    private static let starPoints9: Set<BoardPoint> = Set(BoardSize.small.starPoints)
    private static let starPoints13: Set<BoardPoint> = Set(BoardSize.medium.starPoints)
    private static let starPoints19: Set<BoardPoint> = Set(BoardSize.standard.starPoints)
    private static let emptyStarPoints: Set<BoardPoint> = []

    @inline(__always)
    private static func starPointSet(for size: Int) -> Set<BoardPoint> {
        switch size {
        case 9: return starPoints9
        case 13: return starPoints13
        case 19: return starPoints19
        default: return emptyStarPoints
        }
    }

    private static func selectCandidates(
        board: GoBoard,
        color: StoneColor,
        lastPoint: BoardPoint?,
        moveCount: Int,
        style: AIStyle,
        limit: Int,
        includeOpeningBook: Bool = true
    ) -> [(point: BoardPoint, prior: Double)] {
        let size = board.size
        let total = size * size
        var scored: [(point: BoardPoint, score: Double)] = []
        scored.reserveCapacity(total / 2)

        let opp = color.opposite
        let isOpening = moveCount < (size == 19 ? 24 : (size == 13 ? 12 : 8))
        let isEarlyMidgame = moveCount < size * 3
        let isEndgame = moveCount > (size == 9 ? 22 : (size == 13 ? 60 : 120))
        let joseki = includeOpeningBook ? OpeningBook.josekiBonuses(board: board, color: color, moveCount: moveCount) : [:]
        let (groupCounts, groupLibs) = board.computeGroupStats(libertyCap: 16)
        let cavityTiers = board.enclosedEnemyCavityTier(for: color, groupLibs: groupLibs)
        let ownTerritoryTiers = board.enclosedEnemyCavityTier(for: opp, groupLibs: groupLibs)
        let starPointSet = Self.starPointSet(for: size)
        let centerCoord = size / 2

        for idx in 0..<total where board.grid[idx] == nil {
            let py = idx / size
            let px = idx - py * size
            let p = BoardPoint(x: px, y: py)
            if board.koPoint == p { continue }
            if board.isTrueEye(atIndex: idx, x: px, y: py, for: color) { continue }
            let cavityTier = cavityTiers[idx]

            var emptyAdj = 0
            var touchedFriendly = false
            var touchedOpp = false
            var hasEnemyAtari = false
            var maxFriendlyLibs = 0
            var maxEnemyTwoLibGroupSize = 0

            @inline(__always)
            func scanAdj(_ nb: Int) {
                if let g = board.grid[nb] {
                    if g == color {
                        touchedFriendly = true
                        maxFriendlyLibs = max(maxFriendlyLibs, groupLibs[nb])
                    } else {
                        touchedOpp = true
                        if groupLibs[nb] == 1 {
                            hasEnemyAtari = true
                        } else if groupLibs[nb] == 2 {
                            maxEnemyTwoLibGroupSize = max(maxEnemyTwoLibGroupSize, groupCounts[nb])
                        }
                    }
                } else {
                    emptyAdj += 1
                }
            }

            if px > 0 { scanAdj(idx - 1) }
            if px + 1 < size { scanAdj(idx + 1) }
            if py > 0 { scanAdj(idx - size) }
            if py + 1 < size { scanAdj(idx + size) }

            // Early reject dead enemy cavities before copying the board unless capturing.
            if cavityTier == 1 && !hasEnemyAtari { continue }
            if cavityTier == 2 && !hasEnemyAtari && isEndgame { continue }

            // Never play inside our own sealed territory (unless capturing trapped enemy stones inside it).
            let ownTerritoryTier = ownTerritoryTiers[idx]
            if ownTerritoryTier > 0 && !touchedOpp && !hasEnemyAtari { continue }

            let capturedCount: Int
            let selfGroupCount: Int
            let resultingLibs: Int

            // Fast path: empty intersections that don't capture and already have >= 2 guaranteed liberties need no board copy.
            if !hasEnemyAtari && emptyAdj > 0 && (!touchedFriendly || emptyAdj >= 3 || maxFriendlyLibs >= 3) {
                capturedCount = 0
                selfGroupCount = 1
                resultingLibs = min(3, max(emptyAdj, maxFriendlyLibs > 0 ? maxFriendlyLibs - 1 : emptyAdj))
            } else {
                var test = board
                guard let captured = test.playFast(at: idx, color: color) else { continue }
                capturedCount = captured
                (selfGroupCount, resultingLibs) = test.groupSizeAndLibertiesCapped(at: idx, cap: 3)
            }

            // Skip throwing stones into opponent's strictly dead small captured/enclosed pockets unless capturing.
            if cavityTier == 1 && capturedCount == 0 { continue }
            let isMediumSealedCavity = (cavityTier == 2 && capturedCount == 0)
            if isMediumSealedCavity && (resultingLibs <= 2 || moveCount > board.size * 2) {
                continue
            }

            var score = Double.random(in: 0...0.35) + (joseki[p] ?? 0.0)
            if isMediumSealedCavity {
                score -= 8.5
            }
            if capturedCount > 0 {
                score += 9.0 + Double(capturedCount) * 5.0
            }
            if resultingLibs == 1 && capturedCount == 0 {
                // Self-atari or failed escape that still has 1 liberty -> heavily penalize!
                score -= 12.0 + Double(selfGroupCount) * 2.5
            } else if resultingLibs == 2 && !isMediumSealedCavity {
                score += 0.8
            }

            // O(1) lookup against precomputed board group stats instead of re-flooding neighbors
            var savedAtariGroup = false
            var putEnemyInAtari = false
            var enemyAtariCount = 0
            @inline(__always)
            func inspectNeighbor(_ nb: Int) {
                if board.grid[nb] == color {
                    let libs = groupLibs[nb]
                    let gCount = groupCounts[nb]
                    if libs == 1 && (resultingLibs >= 2 || capturedCount > 0) {
                        savedAtariGroup = true
                        let escapeBonus = (resultingLibs >= 3 && gCount >= 2) ? 10.5 : 8.5
                        score += escapeBonus + Double(gCount) * 3.5
                    } else if libs == 2 && resultingLibs > 2 {
                        score += 2.2 + Double(gCount) * 0.9
                    }
                } else if board.grid[nb] == opp && !isMediumSealedCavity {
                    let libs = groupLibs[nb]
                    let gCount = groupCounts[nb]
                    if libs == 2 && resultingLibs >= 2 {
                        putEnemyInAtari = true
                        enemyAtariCount += 1
                        score += 2.2 + Double(gCount) * 1.8
                        if gCount == 1 && min(p.x, p.y, size - 1 - p.x, size - 1 - p.y) <= 1 {
                            score -= 2.6
                        }
                    } else if libs == 3 && resultingLibs >= 2 && gCount >= 3 {
                        score += 1.4
                    }
                }
            }

            let isKoFight = (board.koPoint != nil)
            if touchedFriendly || touchedOpp {
                if px > 0 { inspectNeighbor(idx - 1) }
                if px + 1 < size { inspectNeighbor(idx + 1) }
                if py > 0 { inspectNeighbor(idx - size) }
                if py + 1 < size { inspectNeighbor(idx + size) }
                if enemyAtariCount >= 2 {
                    // Double-atari tactical bonus
                    score += 7.5
                }
                if isKoFight && putEnemyInAtari {
                    // Prioritize genuine atari ko-threats when a ko is active
                    score += 3.5
                }
            }

            let edgeDist = min(p.x, p.y, size - 1 - p.x, size - 1 - p.y)
            if isEndgame && resultingLibs == 1 && capturedCount == 0 && !savedAtariGroup {
                continue
            }
            if isOpening && edgeDist == 0 && capturedCount == 0 && !savedAtariGroup && !putEnemyInAtari {
                continue
            }
            // Avoid pointless first-line moves through early and middle game unless tactically motivated
            // (capturing, saving a real group, or putting a multi-stone group into atari).
            let singleStoneAtariOnFirstLine = (edgeDist == 0 && putEnemyInAtari && maxEnemyTwoLibGroupSize <= 1)
            if edgeDist == 0 && capturedCount == 0 && !savedAtariGroup && !hasEnemyAtari && (!putEnemyInAtari || singleStoneAtariOnFirstLine) && moveCount < (size * size * 3) / 4 {
                continue
            }

            // Fast bounded ladder check for atari escapes and chases
            if !isMediumSealedCavity && (savedAtariGroup && resultingLibs == 2 && capturedCount == 0) {
                var ladderBoard = board
                if ladderBoard.playFast(at: idx, color: color) != nil {
                    var budget = 36
                    if isCaughtInLadder(board: ladderBoard, targetIndex: idx, defenderColor: color, attackerTurn: true, depth: 0, budget: &budget) {
                        score -= 13.5 + Double(selfGroupCount) * 2.8
                    }
                }
            } else if !isMediumSealedCavity && putEnemyInAtari && resultingLibs >= 2 {
                var ladderBoard = board
                if ladderBoard.playFast(at: idx, color: color) != nil {
                    var checkedLadder = false
                    @inline(__always)
                    func checkEnemyLadder(_ nb: Int) {
                        guard !checkedLadder, ladderBoard.grid[nb] == opp else { return }
                        let (_, nbLibs) = ladderBoard.groupSizeAndLibertiesCapped(at: nb, cap: 2)
                        if nbLibs == 1 {
                            checkedLadder = true
                            var budget = 36
                            if isCaughtInLadder(board: ladderBoard, targetIndex: nb, defenderColor: opp, attackerTurn: false, depth: 0, budget: &budget) {
                                score += 4.2 + Double(groupCounts[nb]) * 1.2
                            }
                        }
                    }
                    if px > 0 { checkEnemyLadder(idx - 1) }
                    if px + 1 < size { checkEnemyLadder(idx + 1) }
                    if py > 0 { checkEnemyLadder(idx - size) }
                    if py + 1 < size { checkEnemyLadder(idx + size) }
                }
            }

            // 3x3 local shape prior: penalize unforced empty triangles, reward cuts & diagonal connections
            if !isMediumSealedCavity && capturedCount == 0 && !savedAtariGroup {
                if ownTerritoryTier == 1 && !putEnemyInAtari {
                    score -= 9.5
                }
                score += localShapeBonus(on: board, x: px, y: py, size: size, color: color)
            }

            // Local proximity to last move (suppressed inside opponent's sealed cavity so captured spots don't bait AI)
            if !isMediumSealedCavity, let last = lastPoint {
                let dist = abs(p.x - last.x) + abs(p.y - last.y)
                if dist <= 2 { score += 1.4 }
                else if dist <= 4 { score += 0.7 }
            }

            // Whole-board open point bonus: reward spacious points away from existing stones so AI doesn't tunnel-vision on local fights
            if !isMediumSealedCavity && !touchedFriendly && !touchedOpp && emptyAdj == 4 {
                var hasStoneNearby = false
                let r = 2
                for dy in -r...r where !hasStoneNearby {
                    let ny = py + dy
                    guard ny >= 0 && ny < size else { continue }
                    for dx in -r...r {
                        let nx = px + dx
                        guard nx >= 0 && nx < size else { continue }
                        if board.grid[ny * size + nx] != nil {
                            hasStoneNearby = true
                            break
                        }
                    }
                }
                if !hasStoneNearby {
                    if edgeDist == 2 || edgeDist == 3 {
                        score += isOpening ? 2.8 : 1.6
                    } else if isOpening && edgeDist == 4 {
                        score += 1.2
                    }
                }
            }

            // Opening: favor 3rd/4th line and star points, avoid 1st line (keep tactical captures/saves unpenalized)
            let isTacticalMove = capturedCount > 0 || savedAtariGroup || putEnemyInAtari
            if !isTacticalMove {
                if edgeDist == 0 {
                    score -= isOpening ? 6.0 : (isEarlyMidgame ? 3.2 : 1.8)
                } else if edgeDist == 1 {
                    score -= isOpening ? 2.8 : (isEarlyMidgame ? 1.2 : 0.4)
                } else if edgeDist == 2 || edgeDist == 3 {
                    score += isOpening ? 3.0 : 0.8
                }
            } else if edgeDist >= 2 && edgeDist <= 3 && isOpening {
                score += 0.8
            }

            // Endgame (yose): prioritize contested boundary points touching both sides
            if isEndgame && !isMediumSealedCavity && touchedFriendly && touchedOpp && resultingLibs >= 2 {
                score += edgeDist <= 1 ? 2.2 : 1.5
            }

            let isStarPoint = starPointSet.contains(p)
            if isOpening && isStarPoint {
                score += 2.8
            }

            // Apply famous Go master playstyle preferences
            if !isMediumSealedCavity {
                switch style {
                case .balanced:
                    break
                case .takemiya:
                    // Cosmic Style: favor 4th+ line, center influence, star points & side stars
                    if edgeDist >= 3 { score += 2.2 }
                    if isStarPoint {
                        score += 3.0
                    }
                    if isOpening && edgeDist <= 1 { score -= 1.8 }
                case .leesedol:
                    // Fighting Style: close-quarters contact, cuts, and sharp invasions
                    if let last = lastPoint {
                        let dist = abs(p.x - last.x) + abs(p.y - last.y)
                        if dist <= 2 { score += 2.4 }
                    }
                    if touchedOpp { score += 1.6 }
                case .leechangho:
                    // Stone Buddha: solid 3rd-line territory, safe liberties, and calm defense
                    if edgeDist == 2 { score += 1.8 }
                    if resultingLibs >= 3 { score += 1.2 }
                    if touchedFriendly { score += 0.9 }
                case .goseigen:
                    // Shin-Fuseki: 3-3, star points, Tengen, and light speedy extensions
                    if isOpening && (edgeDist == 2 || edgeDist == 3) { score += 1.8 }
                    if isOpening && px == centerCoord && py == centerCoord { score += 2.6 }
                case .chochikun:
                    // Mole Style: relentless corner/side territory, 3-3 invasions, 2nd-line crawling & stubborn life
                    if edgeDist == 1 || edgeDist == 2 { score += isOpening ? 2.4 : 1.4 }
                    if isOpening && (px == 2 || px == size - 3) && (py == 2 || py == size - 3) {
                        score += 2.5
                    }
                    if touchedOpp && resultingLibs >= 2 { score += 1.0 }
                case .niehweiping:
                    // Big-Picture Style: open big points, outward thickness, balanced whole-board vision
                    if !touchedOpp && !touchedFriendly && edgeDist >= 2 && edgeDist <= 4 {
                        score += isOpening ? 2.2 : 1.5
                    }
                    if resultingLibs >= 3 && edgeDist >= 3 { score += 1.4 }
                case .guli:
                    // Power Fighting Style: forceful attachments, cross-cuts, and aggressive captures
                    if touchedOpp { score += 2.2 }
                    if touchedOpp && touchedFriendly && resultingLibs >= 2 { score += 1.8 }
                    if capturedCount > 0 { score += 1.5 }
                case .shinjinseo:
                    // Modern AI-precision Style: efficient 3-3 / star-point openings & high-efficiency forcing moves
                    if isOpening && (isStarPoint || edgeDist == 2) { score += 2.0 }
                    if touchedOpp && touchedFriendly && resultingLibs >= 2 { score += 1.3 }
                    if resultingLibs >= 3 { score += 0.8 }
                case .kobayashi:
                    // Subway Style: cash-first 3rd-line territory & tight corner enclosures
                    if edgeDist == 2 { score += 2.3 }
                    if touchedFriendly && edgeDist == 2 { score += 1.5 }
                    if isOpening && edgeDist >= 4 { score -= 1.4 }
                }
            }

            scored.append((p, score))
        }

        scored.sort { $0.score > $1.score }
        let limited = scored.count > limit ? Array(scored.prefix(limit)) : scored
        let topScore = limited.first?.score ?? 1.0
        let bottomScore = limited.last?.score ?? 0.0
        let span = max(topScore - bottomScore, 1.0)
        return limited.map { item in
            let normalized = (item.score - bottomScore) / span
            return (point: item.point, prior: 0.12 + 0.88 * normalized)
        }
    }

    // MARK: - Settled-Position & Urgent-Tactics Helpers

    private static func findBestImmediateCapture(on board: GoBoard, color: StoneColor) -> (point: BoardPoint, count: Int, isInsideOwnTerritory: Bool)? {
        let size = board.size
        let total = size * size
        let opp = color.opposite
        let (_, groupLibs) = board.computeGroupStats(libertyCap: 8)
        let ownTerritoryTiers = board.enclosedEnemyCavityTier(for: opp, groupLibs: groupLibs)
        var testedLibs = Set<Int>()
        var best: (point: BoardPoint, count: Int, isInsideOwnTerritory: Bool)?
        for i in 0..<total where board.grid[i] == opp {
            guard let libIdx = board.singleLibertyOfAtariGroup(at: i) else { continue }
            guard testedLibs.insert(libIdx).inserted else { continue }
            var test = board
            guard let captured = test.playFast(at: libIdx, color: color), captured > 0 else { continue }
            let pt = board.point(for: libIdx)
            let insideOwn = ownTerritoryTiers[libIdx] > 0
            if let current = best {
                if captured > current.count || (captured == current.count && current.isInsideOwnTerritory && !insideOwn) {
                    best = (pt, captured, insideOwn)
                }
            } else {
                best = (pt, captured, insideOwn)
            }
        }
        return best
    }

    private static func largestOwnAtariGroupSize(on board: GoBoard, color: StoneColor) -> Int {
        let total = board.size * board.size
        var largest = 0
        var seen = Set<Int>()
        for i in 0..<total where board.grid[i] == color && !seen.contains(i) {
            let (stones, libs) = board.groupAndLiberties(at: i)
            for s in stones { seen.insert(s) }
            if libs.count == 1 {
                largest = max(largest, stones.count)
            }
        }
        return largest
    }

    private static func hasImmediateTacticalMove(on board: GoBoard, color: StoneColor) -> Bool {
        let size = board.size
        let total = size * size
        let opp = color.opposite
        // Opponent group in atari that can be immediately captured
        for i in 0..<total where board.grid[i] == opp {
            if let libIdx = board.singleLibertyOfAtariGroup(at: i) {
                var test = board
                if test.playFast(at: libIdx, color: color) != nil {
                    return true
                }
            }
        }
        // Own group in atari needs attention (save or counter-capture)
        for i in 0..<total where board.grid[i] == color {
            if board.singleLibertyOfAtariGroup(at: i) != nil {
                return true
            }
        }
        return false
    }

    private static func hasContestedEmptyRegion(on board: GoBoard) -> Bool {
        let size = board.size
        let total = size * size
        var visited = Array(repeating: false, count: total)
        var stack: [Int] = []
        stack.reserveCapacity(32)

        for i in 0..<total where board.grid[i] == nil && !visited[i] {
            var touchesBlack = false
            var touchesWhite = false
            visited[i] = true
            stack.removeAll(keepingCapacity: true)
            stack.append(i)
            while let curr = stack.popLast() {
                let cy = curr / size
                let cx = curr - cy * size
                @inline(__always)
                func checkNeighbor(_ nb: Int) {
                    if let c = board.grid[nb] {
                        if c == .black { touchesBlack = true } else { touchesWhite = true }
                    } else if !visited[nb] {
                        visited[nb] = true
                        stack.append(nb)
                    }
                }
                if cx > 0 { checkNeighbor(curr - 1) }
                if cx + 1 < size { checkNeighbor(curr + 1) }
                if cy > 0 { checkNeighbor(curr - size) }
                if cy + 1 < size { checkNeighbor(curr + size) }
            }
            if (touchesBlack && touchesWhite) || (!touchesBlack && !touchesWhite) {
                return true
            }
        }
        return false
    }

    // MARK: - Tactical Ladder & 3x3 Shape Helpers

    /// Returns true if `targetIndex` (of `defenderColor`) is caught in a forced ladder.
    private static func isCaughtInLadder(
        board: GoBoard,
        targetIndex: Int,
        defenderColor: StoneColor,
        attackerTurn: Bool,
        depth: Int,
        budget: inout Int
    ) -> Bool {
        guard depth < 26, budget > 0 else { return false }
        budget -= 1
        guard board.grid[targetIndex] == defenderColor else { return true }

        let (stones, liberties) = board.groupAndLiberties(at: targetIndex)
        if liberties.isEmpty { return true }
        if liberties.count >= 3 { return false }

        let attackerColor = defenderColor.opposite

        // If any adjacent attacker stone is already in atari, defender can counter-capture to escape.
        for sIdx in stones {
            var counterEscape = false
            board.forEachNeighbor(of: sIdx) { nb in
                if !counterEscape, board.grid[nb] == attackerColor {
                    if let _ = board.singleLibertyOfAtariGroup(at: nb) {
                        counterEscape = true
                    }
                }
            }
            if counterEscape { return false }
        }

        if attackerTurn {
            if liberties.count == 1, let libIdx = liberties.first {
                var nextBoard = board
                guard nextBoard.playFast(at: libIdx, color: attackerColor) != nil else { return false }
                return true
            }
            // liberties.count == 2: attacker tries each liberty to force atari
            for libIdx in liberties {
                var nextBoard = board
                guard nextBoard.playFast(at: libIdx, color: attackerColor) != nil else { continue }
                // Check if defender is still in atari and didn't capture
                if nextBoard.grid[targetIndex] != defenderColor { return true }
                let (_, nextLibs) = nextBoard.groupSizeAndLibertiesCapped(at: targetIndex, cap: 3)
                if nextLibs <= 1 {
                    if isCaughtInLadder(
                        board: nextBoard,
                        targetIndex: targetIndex,
                        defenderColor: defenderColor,
                        attackerTurn: false,
                        depth: depth + 1,
                        budget: &budget
                    ) {
                        return true
                    }
                }
            }
            return false
        } else {
            // Defender's turn
            if liberties.count >= 2 { return false }
            guard let libIdx = liberties.first else { return true }
            var nextBoard = board
            guard nextBoard.playFast(at: libIdx, color: defenderColor) != nil else { return true }
            let (_, nextLibs) = nextBoard.groupSizeAndLibertiesCapped(at: targetIndex, cap: 3)
            if nextLibs >= 3 { return false }
            if nextLibs <= 1 { return true }
            return isCaughtInLadder(
                board: nextBoard,
                targetIndex: targetIndex,
                defenderColor: defenderColor,
                attackerTurn: true,
                depth: depth + 1,
                budget: &budget
            )
        }
    }

    private static func localShapeBonus(
        on board: GoBoard,
        x: Int,
        y: Int,
        size: Int,
        color: StoneColor
    ) -> Double {
        let opp = color.opposite
        var bonus = 0.0

        @inline(__always)
        func stoneAt(_ sx: Int, _ sy: Int) -> StoneColor? {
            guard sx >= 0, sx < size, sy >= 0, sy < size else { return nil }
            return board.grid[sy * size + sx]
        }

        // Check 4 L-corners around (x, y) for empty triangle, tiger's mouth, hane, and cuts
        let corners: [(Int, Int)] = [(-1, -1), (1, -1), (-1, 1), (1, 1)]
        var oppOrthogonal = 0
        var ownOrthogonal = 0
        var emptyOrthogonal = 0
        for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
            let s = stoneAt(x + dx, y + dy)
            if s == opp { oppOrthogonal += 1 }
            else if s == color { ownOrthogonal += 1 }
            else if s == nil, x + dx >= 0, x + dx < size, y + dy >= 0, y + dy < size { emptyOrthogonal += 1 }
        }
        if oppOrthogonal >= 2 && emptyOrthogonal <= 1 {
            // Vital eye-stealing / nakade point inside thin enemy shape
            bonus += 0.85
        }
        if ownOrthogonal >= 3 && oppOrthogonal == 0 {
            // Avoid heavy over-concentrated clumping with no opponent contact
            bonus -= 2.0
        }

        for (dx, dy) in corners {
            let sHoriz = stoneAt(x + dx, y)
            let sVert = stoneAt(x, y + dy)
            let sDiag = stoneAt(x + dx, y + dy)

            // Empty triangle: two orthogonal friendly neighbors and an empty diagonal
            if sHoriz == color && sVert == color && sDiag == nil {
                bonus -= 1.4
            }
            // Crosscut / double-diagonal peep defense or cut
            if sHoriz == opp && sVert == opp && sDiag == color {
                bonus += 1.1
            } else if sHoriz == color && sVert == opp && sDiag == opp {
                // Hane at the head of an opponent stone
                bonus += 0.75
            } else if sVert == color && sHoriz == opp && sDiag == opp {
                bonus += 0.75
            } else if sHoriz == color && sVert == nil && sDiag == color && stoneAt(x - dx, y) == opp {
                // Tiger's mouth defense against enemy peep/push
                bonus += 0.85
            } else if sVert == color && sHoriz == nil && sDiag == color && stoneAt(x, y - dy) == opp {
                bonus += 0.85
            }
        }

        // Solid 1-space jump / bamboo connection when opponent is adjacent
        if stoneAt(x - 1, y) == color && stoneAt(x + 1, y) == color && (stoneAt(x, y - 1) == opp || stoneAt(x, y + 1) == opp) {
            bonus += 0.65
        }
        if stoneAt(x, y - 1) == color && stoneAt(x, y + 1) == color && (stoneAt(x - 1, y) == opp || stoneAt(x + 1, y) == opp) {
            bonus += 0.65
        }
        return bonus
    }

    // MARK: - Fast Tactical Rollout

    private static func rollout(
        from initialBoard: GoBoard,
        turn initialTurn: StoneColor,
        initialLastIdx: Int?,
        komi: Double,
        maxSteps: Int,
        simStamp: UInt32,
        blackStamp: inout [UInt32],
        whiteStamp: inout [UInt32],
        cavityStamp: inout [UInt32],
        libStamp: inout [UInt32],
        cavityStampGen: inout UInt32,
        libStampGen: inout UInt32,
        emptyQueue: inout [Int],
        oppSeeds: inout [Int],
        oppStack: inout [Int]
    ) -> StoneColor {
        var board = initialBoard
        var turn = initialTurn
        let bSize = board.size
        let total = bSize * bSize
        var consecutivePasses = 0
        var lastIdx: Int? = initialLastIdx
        // Fast local xorshift64 PRNG avoids SecRandomCopyBytes syscalls inside hot rollout loops.
        var rngState: UInt64 = UInt64(bitPattern: Int64(total &* 6364136223846793005)) ^ (UInt64(simStamp) &* 1442695040888963407) ^ 0x9E3779B97F4A7C15
        if rngState == 0 { rngState = 0x9E3779B97F4A7C15 }

        @inline(__always)
        func nextRandom(_ upperBound: Int) -> Int {
            rngState ^= rngState << 13
            rngState ^= rngState >> 7
            rngState ^= rngState << 17
            return Int(rngState % UInt64(upperBound))
        }

        for _ in 0..<maxSteps {
            var played = false

            // O(1) local tactical response: capture opponent's 1-liberty self-atari or save friendly group in atari
            if let prev = lastIdx {
                if board.grid[prev] == turn.opposite,
                   let oppAtariLib = board.singleLibertyOfAtariGroup(at: prev) {
                    let ly = oppAtariLib / bSize
                    let lx = oppAtariLib - ly * bSize
                    if !board.isTrueEye(atIndex: oppAtariLib, x: lx, y: ly, for: turn),
                       board.playFast(at: oppAtariLib, color: turn) != nil {
                        if turn == .black { blackStamp[oppAtariLib] = simStamp } else { whiteStamp[oppAtariLib] = simStamp }
                        lastIdx = oppAtariLib
                        played = true
                        consecutivePasses = 0
                    }
                }
                if !played {
                    board.forEachNeighbor(of: prev) { nb in
                        guard !played, board.grid[nb] == turn else { return }
                        if let libIdx = board.singleLibertyOfAtariGroup(at: nb) {
                            let ly = libIdx / bSize
                            let lx = libIdx - ly * bSize
                            if !board.isTrueEye(atIndex: libIdx, x: lx, y: ly, for: turn),
                               board.playFast(at: libIdx, color: turn) != nil {
                                if turn == .black { blackStamp[libIdx] = simStamp } else { whiteStamp[libIdx] = simStamp }
                                lastIdx = libIdx
                                played = true
                                consecutivePasses = 0
                            }
                        }
                    }
                }
            }

            if !played {
                // Local shape response near previous move (~50% of steps) to strengthen fighting playouts
                if let prev = lastIdx, nextRandom(2) == 0 {
                    let bSize = board.size
                    let px = prev % bSize
                    let py = prev / bSize
                    let localOffsets: [(Int, Int)] = [(-1, -1), (1, -1), (-1, 1), (1, 1), (-2, 0), (2, 0), (0, -2), (0, 2)]
                    let startDir = nextRandom(localOffsets.count)
                    for offset in 0..<4 {
                        let (dx, dy) = localOffsets[(startDir + offset) % localOffsets.count]
                        let nx = px + dx
                        let ny = py + dy
                        guard nx >= 0, nx < bSize, ny >= 0, ny < bSize else { continue }
                        let idx = ny * bSize + nx
                        guard board.grid[idx] == nil else { continue }
                        if let ko = board.koPoint, ko.x == nx && ko.y == ny { continue }
                        guard !board.isTrueEye(atIndex: idx, x: nx, y: ny, for: turn) else { continue }
                        guard !board.isInsideSmallDeadEnemyCavity(
                            atIndex: idx,
                            for: turn,
                            cavityStamp: &cavityStamp,
                            libStamp: &libStamp,
                            stamp: &cavityStampGen,
                            extStamp: &libStampGen,
                            emptyQueue: &emptyQueue,
                            oppSeeds: &oppSeeds,
                            oppStack: &oppStack
                        ) else { continue }
                        if board.emptyNeighborCount(at: idx) >= 2 {
                            // Guaranteed >= 2 liberties: play directly without copying GoBoard
                            if board.playFast(at: idx, color: turn) != nil {
                                if turn == .black { blackStamp[idx] = simStamp } else { whiteStamp[idx] = simStamp }
                                lastIdx = idx
                                played = true
                                consecutivePasses = 0
                                break
                            }
                        } else if board.hasQuickLibertyOrFriendlySupport(at: idx, color: turn) {
                            var testBoard = board
                            if let cap = testBoard.playFast(at: idx, color: turn) {
                                let libs = cap > 0 ? 2 : testBoard.groupSizeAndLibertiesCapped(at: idx, cap: 2).liberties
                                if libs >= 2 {
                                    board = testBoard
                                    if turn == .black { blackStamp[idx] = simStamp } else { whiteStamp[idx] = simStamp }
                                    lastIdx = idx
                                    played = true
                                    consecutivePasses = 0
                                    break
                                }
                            }
                        }
                    }
                }
            }

            if !played {
                let startOffset = nextRandom(total)
                let probeCount = board.size <= 9 ? min(total, 32) : min(total, 56)
                let probeStride = 11 // coprime to 81 (9x9), 169 (13x13), and 361 (19x19)
                var fallbackBoard: GoBoard?
                var fallbackIdx: Int?
                for k in 0..<probeCount {
                    let idx = (startOffset + k * probeStride) % total
                    if board.grid[idx] != nil { continue }
                    let py = idx / board.size
                    let px = idx - py * board.size
                    if let ko = board.koPoint, ko.x == px && ko.y == py { continue }
                    if board.isTrueEye(atIndex: idx, x: px, y: py, for: turn) { continue }
                    if board.isInsideSmallDeadEnemyCavity(
                        atIndex: idx,
                        for: turn,
                        cavityStamp: &cavityStamp,
                        libStamp: &libStamp,
                        stamp: &cavityStampGen,
                        extStamp: &libStampGen,
                        emptyQueue: &emptyQueue,
                        oppSeeds: &oppSeeds,
                        oppStack: &oppStack
                    ) { continue }
                    if board.emptyNeighborCount(at: idx) >= 2 {
                        // Guaranteed >= 2 liberties: play directly without copying GoBoard
                        if board.playFast(at: idx, color: turn) != nil {
                            if turn == .black { blackStamp[idx] = simStamp } else { whiteStamp[idx] = simStamp }
                            lastIdx = idx
                            played = true
                            consecutivePasses = 0
                            break
                        }
                        continue
                    }
                    guard board.hasQuickLibertyOrFriendlySupport(at: idx, color: turn) else { continue }
                    var testBoard = board
                    if let cap = testBoard.playFast(at: idx, color: turn) {
                        let libs = cap > 0 ? 2 : testBoard.groupSizeAndLibertiesCapped(at: idx, cap: 2).liberties
                        if libs >= 2 {
                            board = testBoard
                            if turn == .black { blackStamp[idx] = simStamp } else { whiteStamp[idx] = simStamp }
                            lastIdx = idx
                            played = true
                            consecutivePasses = 0
                            break
                        } else if fallbackIdx == nil {
                            fallbackBoard = testBoard
                            fallbackIdx = idx
                        }
                    }
                }
                if !played, let fb = fallbackBoard, let fi = fallbackIdx {
                    board = fb
                    if turn == .black { blackStamp[fi] = simStamp } else { whiteStamp[fi] = simStamp }
                    lastIdx = fi
                    played = true
                    consecutivePasses = 0
                }
            }

            if !played {
                lastIdx = nil
                board.clearKo()
                consecutivePasses += 1
                if consecutivePasses >= 2 { break }
            }
            turn = turn.opposite
        }

        // Zero-allocation Chinese area score reusing rollout stamp buffers
        return board.fastPlayoutWinner(
            komi: komi,
            stamp: &cavityStamp,
            stampGen: &cavityStampGen,
            stack: &oppStack
        )
    }
}

private final class MCTSNode {
    let board: GoBoard
    let turn: StoneColor
    let move: BoardPoint?
    let prior: Double
    weak var parent: MCTSNode?
    var children: [MCTSNode] = []
    let untriedMoves: [(point: BoardPoint, prior: Double)]
    private var untriedIndex: Int = 0
    var hasUntriedMoves: Bool { untriedIndex < untriedMoves.count }
    let depth: Int
    var visits: Int = 0
    var wins: Double = 0.0
    var raveVisits: Int = 0
    var raveWins: Double = 0.0

    init(
        board: GoBoard,
        turn: StoneColor,
        move: BoardPoint?,
        prior: Double,
        parent: MCTSNode? = nil,
        untriedMoves: [(point: BoardPoint, prior: Double)],
        depth: Int = 0
    ) {
        self.board = board
        self.turn = turn
        self.move = move
        self.prior = prior
        self.parent = parent
        self.untriedMoves = untriedMoves
        self.depth = depth
    }

    func popUntriedMove() -> (point: BoardPoint, prior: Double)? {
        guard untriedIndex < untriedMoves.count else { return nil }
        let move = untriedMoves[untriedIndex]
        untriedIndex += 1
        return move
    }

    func selectChild(exploration: Double) -> MCTSNode {
        let sqrtParent = sqrt(Double(max(visits, 1)))
        let size = board.size
        let raveEquiv: Double = size <= 9 ? 450.0 : (size <= 13 ? 900.0 : 1600.0)
        var bestChild = children[0]
        var bestValue = -Double.infinity

        for child in children {
            let v = Double(child.visits)
            if v == 0 { return child }
            let q = child.wins / v
            let rv = Double(child.raveVisits)
            let blendedQ: Double
            if rv > 0 {
                let raveQ = child.raveWins / rv
                let beta = rv / (v + rv + v * rv / raveEquiv)
                blendedQ = (1.0 - beta) * q + beta * raveQ
            } else {
                blendedQ = q
            }
            let puct = exploration * child.prior * (sqrtParent / (1.0 + v))
            let score = blendedQ + puct
            if score > bestValue {
                bestValue = score
                bestChild = child
            }
        }
        return bestChild
    }
}
