import Foundation

public struct GoGameSnapshot: Equatable, Sendable {
    public let board: GoBoard
    public let currentTurn: StoneColor
    public let consecutivePasses: Int
    public let lastMove: Move?
    public let lastMovePoint: BoardPoint?
    public let moveNumberGrid: [Int?]

    public init(
        board: GoBoard,
        currentTurn: StoneColor,
        consecutivePasses: Int,
        lastMove: Move?,
        lastMovePoint: BoardPoint?,
        moveNumberGrid: [Int?]
    ) {
        self.board = board
        self.currentTurn = currentTurn
        self.consecutivePasses = consecutivePasses
        self.lastMove = lastMove
        self.lastMovePoint = lastMovePoint
        self.moveNumberGrid = moveNumberGrid
    }
}

public struct GoGame: Sendable {
    public let boardSize: BoardSize
    public let komi: Double
    public private(set) var board: GoBoard
    public private(set) var currentTurn: StoneColor = .black
    public private(set) var consecutivePasses: Int = 0
    public private(set) var status: GameStatus = .playing
    public private(set) var history: [MoveRecord] = []
    public private(set) var deadStones: Set<BoardPoint> = []
    public private(set) var moveNumberGrid: [Int?]

    private var snapshots: [GoGameSnapshot] = []

    public init(boardSize: BoardSize = .standard, komi: Double = 7.5) {
        self.boardSize = boardSize
        self.komi = komi
        self.board = GoBoard(size: boardSize.rawValue)
        self.moveNumberGrid = Array(repeating: nil, count: boardSize.rawValue * boardSize.rawValue)
    }

    public var lastMovePoint: BoardPoint? {
        for record in history.reversed() {
            if case .play(let p) = record.move {
                return p
            }
        }
        return nil
    }

    public var canUndo: Bool {
        !snapshots.isEmpty
    }

    /// Returns the board snapshot after `moveIndex` moves (`0` = empty board, `history.count` = current board).
    public func snapshot(atMoveIndex moveIndex: Int) -> GoGameSnapshot? {
        guard moveIndex >= 0, moveIndex <= history.count else { return nil }
        if moveIndex == history.count {
            return GoGameSnapshot(
                board: board,
                currentTurn: currentTurn,
                consecutivePasses: consecutivePasses,
                lastMove: history.last?.move,
                lastMovePoint: lastMovePoint,
                moveNumberGrid: moveNumberGrid
            )
        }
        return snapshots[moveIndex]
    }

    public mutating func play(move: Move) throws {
        guard case .playing = status else {
            throw GoRuleError.gameAlreadyEnded
        }

        let snapshot = GoGameSnapshot(
            board: board,
            currentTurn: currentTurn,
            consecutivePasses: consecutivePasses,
            lastMove: history.last?.move,
            lastMovePoint: lastMovePoint,
            moveNumberGrid: moveNumberGrid
        )

        switch move {
        case .play(let point):
            let captured = try board.play(at: point, color: currentTurn)
            snapshots.append(snapshot)
            let moveNum = history.count + 1
            moveNumberGrid[board.index(for: point)] = moveNum
            history.append(MoveRecord(id: moveNum, color: currentTurn, move: move, capturedCount: captured))
            consecutivePasses = 0
            currentTurn = currentTurn.opposite

        case .pass:
            snapshots.append(snapshot)
            board.clearKo()
            let moveNum = history.count + 1
            history.append(MoveRecord(id: moveNum, color: currentTurn, move: .pass, capturedCount: 0))
            consecutivePasses += 1
            currentTurn = currentTurn.opposite
            if consecutivePasses >= 2 {
                status = .scoring
                deadStones.removeAll()
            }

        case .resign:
            snapshots.append(snapshot)
            let moveNum = history.count + 1
            history.append(MoveRecord(id: moveNum, color: currentTurn, move: .resign, capturedCount: 0))
            let winner = currentTurn.opposite
            status = .finished(winner: winner, reason: "\(currentTurn.displayName)认输，\(winner.displayName)中盘胜")
        }
    }

    @discardableResult
    public mutating func undo(steps: Int = 1) -> Bool {
        guard steps > 0, !snapshots.isEmpty else { return false }
        let actualSteps = min(steps, snapshots.count)
        var target: GoGameSnapshot?
        for _ in 0..<actualSteps {
            target = snapshots.popLast()
            _ = history.popLast()
        }
        guard let restored = target else { return false }
        board = restored.board
        currentTurn = restored.currentTurn
        consecutivePasses = restored.consecutivePasses
        moveNumberGrid = restored.moveNumberGrid
        status = .playing
        deadStones.removeAll()
        return true
    }

    public mutating func toggleDeadStone(at point: BoardPoint) {
        guard case .scoring = status, board[point] != nil else { return }
        let idx = board.index(for: point)
        let (groupIndices, _) = board.groupAndLiberties(at: idx)
        let groupPoints = groupIndices.map { board.point(for: $0) }
        let isCurrentlyDead = deadStones.contains(point)
        for p in groupPoints {
            if isCurrentlyDead {
                deadStones.remove(p)
            } else {
                deadStones.insert(p)
            }
        }
    }

    public func currentScoreSummary() -> ScoreSummary {
        board.chineseScore(komi: komi, deadStones: deadStones)
    }

    public mutating func finalizeScoring() {
        guard case .scoring = status else { return }
        let summary = currentScoreSummary()
        status = .finished(winner: summary.winner, reason: summary.formattedResult)
    }

    public mutating func resumeFromScoring() {
        guard case .scoring = status else { return }
        deadStones.removeAll()
        consecutivePasses = 0
        status = .playing
    }
}
