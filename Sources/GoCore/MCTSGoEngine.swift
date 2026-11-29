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
                if margin > 2.5 {
                    return .pass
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
                if let fallback = searchResult.fallbackPoint {
                    return .play(fallback)
                }
                return .pass
            }

            // Auto-resign if past opening phase and both MCTS & position evaluation show hopeless deficit
            let minResignMoves = board.size == 9 ? 26 : (board.size == 13 ? 45 : 80)
            if moveCount >= minResignMoves {
                let mctsWinRate = best.wins / Double(max(best.visits, 1))
                if mctsWinRate < 0.10 {
                    let eval = board.estimatePosition(komi: komi, nextTurn: color, simulations: 20)
                    let aiWinRate = color == .black ? eval.blackWinRate : (1.0 - eval.blackWinRate)
                    let aiLead = color == .black ? eval.lead : -eval.lead
                    let resignDeficit = board.size == 19 ? 20.0 : 10.0
                    if aiWinRate < 0.12 && aiLead < -resignDeficit {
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
            budget: 0.40,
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
        let workerCount = maxSims >= 400 ? 4 : 1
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
            let ranked = merged.values.sorted {
                if $0.visits == $1.visits { return $0.wins > $1.wins }
                return $0.visits > $1.visits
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
            limit: board.size == 9 ? 22 : 20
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

        let start = Date()
        var sims = 0
        while sims < maxSims {
            if sims & 15 == 0 {
                if Task.isCancelled { break }
                if Date().timeIntervalSince(start) >= budget { break }
            }

            // 1. Selection
            var node = root
            while node.untriedMoves.isEmpty && !node.children.isEmpty {
                node = node.selectChild(exploration: 1.15)
            }

            // 2. Expansion
            if let nextCandidate = node.popUntriedMove() {
                var nextBoard = node.board
                _ = try? nextBoard.play(at: nextCandidate.point, color: node.turn)
                let nextTurn = node.turn.opposite
                let childCandidates = Self.selectCandidates(
                    board: nextBoard,
                    color: nextTurn,
                    lastPoint: nextCandidate.point,
                    moveCount: moveCount + node.depth + 1,
                    style: style,
                    limit: 12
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

            // 3. Simulation (Rollout with AMAF tracking for RAVE)
            var blackPlayed = Set<Int>()
            var whitePlayed = Set<Int>()
            var trace: MCTSNode? = node
            while let curr = trace, let mv = curr.move {
                let ptIdx = curr.board.index(for: mv)
                if curr.parent?.turn == .black { blackPlayed.insert(ptIdx) }
                else { whitePlayed.insert(ptIdx) }
                trace = curr.parent
            }

            let winner = Self.rollout(
                from: node.board,
                turn: node.turn,
                komi: komi,
                maxSteps: rolloutDepth,
                blackPlayed: &blackPlayed,
                whitePlayed: &whitePlayed
            )

            // 4. Backpropagation (UCB + RAVE/AMAF)
            var current: MCTSNode? = node
            while let curr = current {
                curr.visits += 1
                if let parentTurn = curr.parent?.turn {
                    if winner == parentTurn {
                        curr.wins += 1.0
                    }
                    // Update RAVE stats on sibling/child moves seen in this simulation
                    let playedSet = (curr.turn == .black) ? blackPlayed : whitePlayed
                    for child in curr.children {
                        if let mv = child.move, playedSet.contains(curr.board.index(for: mv)) {
                            child.raveVisits += 1
                            if winner == curr.turn {
                                child.raveWins += 1.0
                            }
                        }
                    }
                } else if winner == color {
                    curr.wins += 1.0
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

    private static func selectCandidates(
        board: GoBoard,
        color: StoneColor,
        lastPoint: BoardPoint?,
        moveCount: Int,
        style: AIStyle,
        limit: Int
    ) -> [(point: BoardPoint, prior: Double)] {
        let size = board.size
        let total = size * size
        var scored: [(point: BoardPoint, score: Double)] = []
        scored.reserveCapacity(total / 2)

        let opp = color.opposite
        let isOpening = moveCount < (size == 19 ? 16 : 8)
        let joseki = OpeningBook.josekiBonuses(board: board, color: color, moveCount: moveCount)

        for idx in 0..<total where board.grid[idx] == nil {
            let p = board.point(for: idx)
            if board.koPoint == p { continue }
            if board.isTrueEye(at: p, for: color) { continue }

            // Try playing directly instead of calling isLegalMove + play (cuts board copies in half)
            var test = board
            guard let captured = try? test.play(at: p, color: color) else { continue }

            var score = Double.random(in: 0...0.35) + (joseki[p] ?? 0.0)
            let capturedCount = captured
            if captured > 0 {
                score += 9.0 + Double(captured) * 5.0
            }
            let (selfGroup, selfLibs) = test.groupAndLiberties(at: idx)
            let resultingLibs = selfLibs.count
            if resultingLibs == 1 && captured == 0 {
                // Self-atari or failed escape that still has 1 liberty -> heavily penalize!
                score -= 12.0 + Double(selfGroup.count) * 2.5
            } else if resultingLibs == 2 {
                score += 0.8
            }

            // Check if adjacent to a friendly group in atari (1 liberty) or low-liberty big dragon (2 liberties)
            for nb in board.neighbors(of: idx) {
                if board.grid[nb] == color {
                    let (grp, libs) = board.groupAndLiberties(at: nb)
                    if libs.count == 1 && (resultingLibs >= 2 || capturedCount > 0) {
                        score += 8.5 + Double(grp.count) * 3.0
                    } else if libs.count == 2 && resultingLibs > 2 {
                        score += 2.2 + Double(grp.count) * 0.9
                    }
                } else if board.grid[nb] == opp {
                    let (grp, libs) = board.groupAndLiberties(at: nb)
                    if libs.count == 2 && resultingLibs >= 2 {
                        // Put opponent in atari safely
                        score += 3.5 + Double(grp.count) * 1.4
                    } else if libs.count == 3 && resultingLibs >= 2 && grp.count >= 3 {
                        score += 1.4
                    }
                }
            }

            // Local proximity to last move
            if let last = lastPoint {
                let dist = abs(p.x - last.x) + abs(p.y - last.y)
                if dist <= 2 { score += 2.6 }
                else if dist <= 4 { score += 1.3 }
            }

            // Opening: favor 3rd/4th line and star points, avoid 1st line
            let edgeDist = min(p.x, p.y, size - 1 - p.x, size - 1 - p.y)
            if edgeDist == 0 {
                score -= isOpening ? 5.0 : 1.8
            } else if edgeDist == 1 {
                score -= isOpening ? 2.2 : 0.4
            } else if edgeDist == 2 || edgeDist == 3 {
                score += isOpening ? 3.0 : 0.8
            }

            if isOpening, let boardSize = BoardSize(rawValue: size), boardSize.starPoints.contains(p) {
                score += 2.8
            }

            // Apply famous Go master playstyle preferences
            switch style {
            case .balanced:
                break
            case .takemiya:
                // Cosmic Style: favor 4th+ line, center influence, star points & side stars
                if edgeDist >= 3 { score += 2.2 }
                if let boardSize = BoardSize(rawValue: size), boardSize.starPoints.contains(p) {
                    score += 3.0
                }
                if isOpening && edgeDist <= 1 { score -= 1.8 }
            case .leesedol:
                // Fighting Style: close-quarters contact, cuts, and sharp invasions
                if let last = lastPoint {
                    let dist = abs(p.x - last.x) + abs(p.y - last.y)
                    if dist <= 2 { score += 2.4 }
                }
                for nb in board.neighbors(of: idx) where board.grid[nb] == opp {
                    score += 1.6
                    break
                }
            case .leechangho:
                // Stone Buddha: solid 3rd-line territory, safe liberties, and calm defense
                if edgeDist == 2 { score += 1.8 }
                if resultingLibs >= 3 { score += 1.2 }
                for nb in board.neighbors(of: idx) where board.grid[nb] == color {
                    score += 0.9
                    break
                }
            case .goseigen:
                // Shin-Fuseki: 3-3, star points, Tengen, and light speedy extensions
                if isOpening && (edgeDist == 2 || edgeDist == 3) { score += 1.8 }
                let center = size / 2
                if isOpening && p == BoardPoint(x: center, y: center) { score += 2.6 }
            }

            scored.append((p, score))
        }

        scored.sort { $0.score > $1.score }
        let limited = scored.count > limit ? Array(scored.prefix(limit)) : scored
        let maxScore = max(limited.first?.score ?? 1.0, 1.0)
        return limited.map { (point: $0.point, prior: max(0.05, $0.score / maxScore)) }
    }

    // MARK: - Fast Tactical Rollout

    private static func rollout(
        from initialBoard: GoBoard,
        turn initialTurn: StoneColor,
        komi: Double,
        maxSteps: Int,
        blackPlayed: inout Set<Int>,
        whitePlayed: inout Set<Int>
    ) -> StoneColor {
        var board = initialBoard
        var turn = initialTurn
        let total = board.size * board.size
        var consecutivePasses = 0
        var lastIdx: Int?

        for _ in 0..<maxSteps {
            var played = false

            // O(1) local tactical response: if previous move put a friendly group in atari, save or counter-capture
            if let prev = lastIdx {
                for nb in board.neighbors(of: prev) where board.grid[nb] == turn {
                    let (_, libs) = board.groupAndLiberties(at: nb)
                    if libs.count == 1, let libIdx = libs.first {
                        let libPt = board.point(for: libIdx)
                        if !board.isTrueEye(at: libPt, for: turn),
                           (try? board.play(at: libPt, color: turn)) != nil {
                            if turn == .black { blackPlayed.insert(libIdx) } else { whitePlayed.insert(libIdx) }
                            lastIdx = libIdx
                            played = true
                            consecutivePasses = 0
                            break
                        }
                    }
                }
            }

            if !played {
                let startOffset = Int.random(in: 0..<total)
                for k in 0..<min(total, 20) {
                    let idx = (startOffset + k * 7) % total
                    if board.grid[idx] != nil { continue }
                    let p = board.point(for: idx)
                    if board.koPoint == p || board.isTrueEye(at: p, for: turn) { continue }
                    if (try? board.play(at: p, color: turn)) != nil {
                        if turn == .black { blackPlayed.insert(idx) } else { whitePlayed.insert(idx) }
                        lastIdx = idx
                        played = true
                        consecutivePasses = 0
                        break
                    }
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

        // Fast area score ignoring 1-liberty dead stones
        return board.chineseScore(komi: komi).winner
    }
}

private final class MCTSNode {
    let board: GoBoard
    let turn: StoneColor
    let move: BoardPoint?
    let prior: Double
    weak var parent: MCTSNode?
    var children: [MCTSNode] = []
    var untriedMoves: [(point: BoardPoint, prior: Double)]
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
        guard !untriedMoves.isEmpty else { return nil }
        return untriedMoves.removeFirst()
    }

    func selectChild(exploration: Double) -> MCTSNode {
        let sqrtParent = sqrt(Double(max(visits, 1)))
        let raveEquiv = 300.0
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
