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
    public let handicap: Int
    public private(set) var board: GoBoard
    public private(set) var currentTurn: StoneColor = .black
    public private(set) var consecutivePasses: Int = 0
    public private(set) var status: GameStatus = .playing
    public private(set) var history: [MoveRecord] = []
    public private(set) var deadStones: Set<BoardPoint> = []
    public private(set) var moveNumberGrid: [Int?]
    public private(set) var initialSetupBoard: GoBoard?
    public private(set) var initialTurn: StoneColor = .black
    public var rootComment: String?

    private var snapshots: [GoGameSnapshot] = []

    public init(boardSize: BoardSize = .standard, komi: Double = 7.5, handicap: Int = 0) {
        self.boardSize = boardSize
        let clampedHandicap = (handicap >= 2 && handicap <= 9) ? handicap : 0
        self.handicap = clampedHandicap
        self.komi = clampedHandicap > 0 ? 0.5 : komi
        var initialBoard = GoBoard(size: boardSize.rawValue)
        if clampedHandicap > 0 {
            for pt in Self.handicapPoints(for: boardSize, count: clampedHandicap) {
                initialBoard.placeHandicapStone(at: pt)
            }
            self.initialSetupBoard = initialBoard
            self.initialTurn = .white
            self.currentTurn = .white
        }
        self.board = initialBoard
        self.moveNumberGrid = Array(repeating: nil, count: boardSize.rawValue * boardSize.rawValue)
    }

    public static func handicapPoints(for boardSize: BoardSize, count: Int) -> [BoardPoint] {
        let stars = boardSize.starPoints
        guard stars.count >= 9 else {
            return Array(stars.prefix(count))
        }
        // Standard star point order: TR, BL, TL, BR, Center, L, R, T, B
        // stars indices in row-major: 0:(0,0), 1:(1,0), 2:(2,0), 3:(0,1), 4:(1,1), 5:(2,1), 6:(0,2), 7:(1,2), 8:(2,2)
        let order: [Int]
        switch count {
        case 2: order = [2, 6]
        case 3: order = [2, 6, 8]
        case 4: order = [0, 2, 6, 8]
        case 5: order = [0, 2, 6, 8, 4]
        case 6: order = [0, 2, 3, 5, 6, 8]
        case 7: order = [0, 2, 3, 4, 5, 6, 8]
        case 8: order = [0, 1, 2, 3, 5, 6, 7, 8]
        default: order = [0, 1, 2, 3, 4, 5, 6, 7, 8]
        }
        return order.prefix(count).map { stars[$0] }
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

    public mutating func resign(by color: StoneColor? = nil) throws {
        guard case .playing = status else {
            throw GoRuleError.gameAlreadyEnded
        }
        let resigningColor = color ?? currentTurn
        let snapshot = GoGameSnapshot(
            board: board,
            currentTurn: currentTurn,
            consecutivePasses: consecutivePasses,
            lastMove: history.last?.move,
            lastMovePoint: lastMovePoint,
            moveNumberGrid: moveNumberGrid
        )
        snapshots.append(snapshot)
        let moveNum = history.count + 1
        history.append(MoveRecord(id: moveNum, color: resigningColor, move: .resign, capturedCount: 0))
        let winner = resigningColor.opposite
        status = .finished(winner: winner, reason: "\(resigningColor.displayName)认输，\(winner.displayName)中盘胜")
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

    public mutating func enterScoring() {
        deadStones.removeAll()
        status = .scoring
    }

    public mutating func resumeFromScoring() {
        guard case .scoring = status else { return }
        deadStones.removeAll()
        consecutivePasses = 0
        status = .playing
    }

    public mutating func autoMarkDeadStones() {
        guard case .scoring = status else { return }
        let eval = board.estimatePosition(komi: komi, simulations: 32)
        var detected = Set<BoardPoint>()
        let total = board.size * board.size
        for i in 0..<total {
            guard let stone = board.grid[i] else { continue }
            let own = eval.ownership[i]
            if (stone == .black && own < -0.35) || (stone == .white && own > 0.35) {
                detected.insert(board.point(for: i))
            }
        }
        deadStones = detected
    }

    public mutating func setDeadStones(_ stones: Set<BoardPoint>) {
        guard case .scoring = status else { return }
        deadStones = stones
    }

    public mutating func setTurn(_ turn: StoneColor) {
        currentTurn = turn
    }

    public mutating func restoreScoring(deadStones: Set<BoardPoint>) {
        self.deadStones = deadStones
        self.status = .scoring
    }

    public mutating func restoreFinished(winner: StoneColor, reason: String, deadStones: Set<BoardPoint> = []) {
        self.deadStones = deadStones
        self.status = .finished(winner: winner, reason: reason)
    }

    public mutating func reopenForPlay() {
        self.deadStones.removeAll()
        self.consecutivePasses = 0
        self.status = .playing
    }

    public mutating func loadSetupBoard(_ setupBoard: GoBoard, nextTurn: StoneColor) {
        self.board = setupBoard
        self.initialSetupBoard = setupBoard
        self.initialTurn = nextTurn
        self.currentTurn = nextTurn
        self.consecutivePasses = 0
        self.status = .playing
        self.history.removeAll()
        self.deadStones.removeAll()
        self.snapshots.removeAll()
        self.rootComment = nil
        self.moveNumberGrid = Array(repeating: nil, count: boardSize.rawValue * boardSize.rawValue)
    }

    public mutating func setComment(_ comment: String?, atMoveIndex moveIndex: Int) {
        let trimmed = comment?.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalized = (trimmed?.isEmpty == false) ? trimmed : nil
        if moveIndex == 0 {
            rootComment = normalized
        } else if moveIndex > 0, moveIndex <= history.count {
            history[moveIndex - 1].comment = normalized
        }
    }
}

public enum TimeControlPreset: String, CaseIterable, Identifiable, Codable, Sendable {
    case standardByoyomi = "标准 10分+30秒×3"
    case fastByoyomi = "快棋 3分+15秒×3"
    case pureByoyomi = "纯读秒 30秒×3"
    case unlimited = "不限时"

    public var id: String { rawValue }

    public var shortLabel: String {
        switch self {
        case .standardByoyomi: return "10分+30秒×3"
        case .fastByoyomi: return "3分+15秒×3"
        case .pureByoyomi: return "30秒×3"
        case .unlimited: return "不限时"
        }
    }

    public var mainSeconds: Int {
        switch self {
        case .standardByoyomi: return 600
        case .fastByoyomi: return 180
        case .pureByoyomi: return 0
        case .unlimited: return 0
        }
    }

    public var byoyomiSeconds: Int {
        switch self {
        case .standardByoyomi: return 30
        case .fastByoyomi: return 15
        case .pureByoyomi: return 30
        case .unlimited: return 0
        }
    }

    public var byoyomiPeriods: Int {
        switch self {
        case .standardByoyomi, .fastByoyomi, .pureByoyomi: return 3
        case .unlimited: return 0
        }
    }
}

public struct PlayerClockState: Equatable, Sendable {
    public let preset: TimeControlPreset
    public var mainSecondsRemaining: Int
    public var byoyomiSecondsRemaining: Int
    public var byoyomiPeriodsRemaining: Int
    public var elapsedSeconds: Int

    public init(preset: TimeControlPreset) {
        self.preset = preset
        self.mainSecondsRemaining = preset.mainSeconds
        self.byoyomiSecondsRemaining = preset.byoyomiSeconds
        self.byoyomiPeriodsRemaining = preset.byoyomiPeriods
        self.elapsedSeconds = 0
    }

    public var isUnlimited: Bool {
        preset == .unlimited
    }

    public var isInByoyomi: Bool {
        !isUnlimited && mainSecondsRemaining == 0 && byoyomiPeriodsRemaining > 0
    }

    public var isUrgent: Bool {
        isInByoyomi && byoyomiSecondsRemaining <= 10
    }

    /// Advances the clock by 1 second. Returns `true` when time expires completely.
    @discardableResult
    public mutating func tick() -> Bool {
        elapsedSeconds += 1
        guard !isUnlimited else { return false }

        if mainSecondsRemaining > 0 {
            mainSecondsRemaining -= 1
            return false
        }

        guard byoyomiPeriodsRemaining > 0 else {
            return true
        }

        byoyomiSecondsRemaining -= 1
        if byoyomiSecondsRemaining <= 0 {
            if byoyomiPeriodsRemaining > 1 {
                byoyomiPeriodsRemaining -= 1
                byoyomiSecondsRemaining = preset.byoyomiSeconds
                return false
            } else {
                byoyomiPeriodsRemaining = 0
                byoyomiSecondsRemaining = 0
                return true
            }
        }
        return false
    }

    /// Resets the current byo-yomi countdown after the player completes a move.
    public mutating func resetForMove() {
        if isInByoyomi {
            byoyomiSecondsRemaining = preset.byoyomiSeconds
        }
    }

    public var displayText: String {
        if isUnlimited {
            let mins = elapsedSeconds / 60
            let secs = elapsedSeconds % 60
            return String(format: "%02d:%02d", mins, secs)
        }
        if mainSecondsRemaining > 0 {
            let mins = mainSecondsRemaining / 60
            let secs = mainSecondsRemaining % 60
            return String(format: "%02d:%02d", mins, secs)
        }
        if byoyomiPeriodsRemaining > 0 {
            return String(format: "读秒 %02d秒 (%d次)", byoyomiSecondsRemaining, byoyomiPeriodsRemaining)
        }
        return "已超时"
    }
}
