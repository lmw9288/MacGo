import AppKit
import Foundation
import GoCore
import Observation
import UniformTypeIdentifiers

enum GameMode: String, CaseIterable, Identifiable {
    case humanVsAI = "人机对战"
    case humanVsHuman = "双人对战"

    var id: String { rawValue }
}

enum BoardTheme: String, CaseIterable, Identifiable {
    case kaya = "经典榧木"
    case bamboo = "清雅竹青"
    case slate = "护眼深色"

    var id: String { rawValue }
}

enum PuzzleStatus: Equatable {
    case none
    case solving
    case solved
    case failed(String)
}

@MainActor
@Observable
final class GameViewModel {
    var game: GoGame
    var gameMode: GameMode = .humanVsAI
    var humanColor: StoneColor = .black
    var aiDifficulty: AIDifficulty = .intermediate
    var aiStyle: AIStyle = .balanced

    var useGTPEngine: Bool = false
    var gtpExecutablePath: String = "/opt/homebrew/bin/katago"
    var gtpArguments: String = "gtp"

    var showCoordinates: Bool = true
    var showMoveNumbers: Bool = false
    var soundEnabled: Bool = true
    var showAtariAlert: Bool = true
    var showLibertyOverlay: Bool = true
    var showWinRateCurve: Bool = false
    var confirmBeforePlay: Bool = false
    var boardTheme: BoardTheme = .kaya
    var pendingConfirmPoint: BoardPoint?

    var activePuzzle: TsumegoPuzzle?
    var puzzleStepIndex: Int = 0
    var puzzleStatus: PuzzleStatus = .none
    var showEvaluation: Bool = false {
        didSet {
            if showEvaluation {
                refreshEvaluation()
            } else {
                evalTask?.cancel()
                currentEvaluation = nil
            }
        }
    }
    var showHints: Bool = false {
        didSet {
            if showHints {
                refreshHints()
            } else {
                hintTask?.cancel()
                currentHints = []
                isThinkingHints = false
            }
        }
    }

    var isAIThinking: Bool = false
    var isThinkingHints: Bool = false
    var isAutoPlaying: Bool = false
    var autoPlayFast: Bool = false
    var blackElapsedSeconds: Int = 0
    var whiteElapsedSeconds: Int = 0
    var currentEvaluation: PositionEvaluation?
    var winRateHistory: [Double] = [0.5]
    var currentHints: [MoveSuggestion] = []
    var statusBanner: String?
    var errorMessage: String?

    var showNewGameSheet: Bool = false
    var showSettingsSheet: Bool = false
    var showHistorySheet: Bool = false
    var showClassicGamesSheet: Bool = false
    var showAcademySheet: Bool = false

    var customBlackName: String?
    var customWhiteName: String?

    let historyStore = GameHistoryStore()
    private var currentGameID: UUID = UUID()

    /// `nil` means viewing live board; `0...game.history.count` means reviewing that move index.
    var reviewMoveIndex: Int?

    private var moveGeneration: Int = 0
    private var aiTask: Task<Void, Never>?
    private var evalTask: Task<Void, Never>?
    private var hintTask: Task<Void, Never>?
    private var autoPlayTask: Task<Void, Never>?
    private var curveTask: Task<Void, Never>?
    private var clockTask: Task<Void, Never>?

    var aiColor: StoneColor { humanColor.opposite }

    var activeHumanColor: StoneColor {
        gameMode == .humanVsHuman ? game.currentTurn : humanColor
    }

    var isReviewing: Bool {
        guard let idx = reviewMoveIndex else { return false }
        return idx < game.history.count
    }

    var displayedMoveIndex: Int {
        min(reviewMoveIndex ?? game.history.count, game.history.count)
    }

    var displayedSnapshot: GoGameSnapshot {
        game.snapshot(atMoveIndex: displayedMoveIndex) ?? GoGameSnapshot(
            board: game.board,
            currentTurn: game.currentTurn,
            consecutivePasses: game.consecutivePasses,
            lastMove: game.history.last?.move,
            lastMovePoint: game.lastMovePoint,
            moveNumberGrid: game.moveNumberGrid
        )
    }

    var displayedBoard: GoBoard {
        displayedSnapshot.board
    }

    var displayedLastMovePoint: BoardPoint? {
        displayedSnapshot.lastMovePoint
    }

    var displayedMoveNumberGrid: [Int?] {
        displayedSnapshot.moveNumberGrid
    }

    var currentJoseki: JosekiInfo? {
        OpeningBook.identifyCurrentJoseki(
            board: displayedBoard,
            lastMove: displayedLastMovePoint,
            moveCount: displayedMoveIndex
        )
    }

    var isHumanTurn: Bool {
        guard !isReviewing else { return false }
        if case .playing = game.status {
            if gameMode == .humanVsHuman { return true }
            return game.currentTurn == humanColor && !isAIThinking
        }
        return false
    }

    init() {
        self.game = GoGame(boardSize: .standard, komi: 7.5)
        startClockLoop()
    }

    func startNewGame(
        size: BoardSize,
        humanColor: StoneColor,
        difficulty: AIDifficulty,
        style: AIStyle = .balanced,
        mode: GameMode = .humanVsAI,
        handicap: Int = 0
    ) {
        persistCurrentGame()
        cancelAI()
        stopAutoPlay()
        curveTask?.cancel()
        self.currentGameID = UUID()
        self.reviewMoveIndex = nil
        self.customBlackName = nil
        self.customWhiteName = nil
        self.activePuzzle = nil
        self.puzzleStatus = .none
        self.pendingConfirmPoint = nil
        self.gameMode = mode
        self.humanColor = humanColor
        self.aiDifficulty = difficulty
        self.aiStyle = style
        self.game = GoGame(boardSize: size, komi: 7.5, handicap: handicap)
        self.winRateHistory = [handicap > 0 ? 0.65 : 0.5]
        self.blackElapsedSeconds = 0
        self.whiteElapsedSeconds = 0
        self.statusBanner = nil
        self.errorMessage = nil

        if mode == .humanVsAI && game.currentTurn == aiColor {
            triggerAIMove()
        }
        refreshEvaluation()
        refreshHints()
    }

    func playHuman(at point: BoardPoint) {
        guard isHumanTurn else { return }
        if confirmBeforePlay {
            if pendingConfirmPoint != point {
                guard displayedBoard.isLegalMove(at: point, color: activeHumanColor) else {
                    errorMessage = displayedBoard.validateMove(at: point, color: activeHumanColor)?.localizedDescription
                    return
                }
                pendingConfirmPoint = point
                errorMessage = nil
                return
            }
            pendingConfirmPoint = nil
        }

        if let puzzle = activePuzzle {
            playPuzzleMove(at: point, puzzle: puzzle)
            return
        }

        errorMessage = nil
        do {
            try game.play(move: .play(point))
            let captured = game.history.last?.capturedCount ?? 0
            if soundEnabled {
                if captured > 0 { SoundEffectPlayer.shared.playCaptureSound() }
                else { SoundEffectPlayer.shared.playStoneSound() }
            }
            statusBanner = nil
            currentHints = []
            persistCurrentGame()
            recordCurrentWinRate()
            refreshEvaluation()
            triggerAIMoveIfNeeded()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func passTurn() {
        guard isHumanTurn else { return }
        errorMessage = nil
        let mover = game.currentTurn
        do {
            try game.play(move: .pass)
            if case .scoring = game.status {
                game.autoMarkDeadStones()
                statusBanner = "双方连续虚着，已自动标记死子，请确认终局"
            } else {
                statusBanner = "\(mover.displayName)虚着"
            }
            currentHints = []
            persistCurrentGame()
            recordCurrentWinRate()
            refreshEvaluation()
            triggerAIMoveIfNeeded()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func resignGame() {
        guard case .playing = game.status else { return }
        cancelAI()
        try? game.play(move: .resign)
        if case .finished(_, let reason) = game.status {
            statusBanner = reason
        }
        persistCurrentGame()
    }

    func undoMove() {
        guard game.canUndo else { return }
        cancelAI()
        reviewMoveIndex = nil
        errorMessage = nil
        // In human vs AI, undo back to the human's previous turn when possible
        let steps = (gameMode == .humanVsAI && game.currentTurn == humanColor && game.history.count >= 2) ? 2 : 1
        _ = game.undo(steps: steps)
        if winRateHistory.count > game.history.count + 1 {
            winRateHistory = Array(winRateHistory.prefix(game.history.count + 1))
        }
        statusBanner = "已悔棋"
        persistCurrentGame()
        refreshEvaluation()
        refreshHints()
        if gameMode == .humanVsAI && game.currentTurn == aiColor {
            triggerAIMove()
        }
    }

    // MARK: - Step-by-step Replay

    func jumpToMove(_ index: Int) {
        let clamped = max(0, min(index, game.history.count))
        reviewMoveIndex = (clamped == game.history.count) ? nil : clamped
        refreshEvaluation()
        refreshHints()
    }

    func stepBackward() {
        jumpToMove(displayedMoveIndex - 1)
    }

    func stepForward() {
        jumpToMove(displayedMoveIndex + 1)
    }

    func jumpToStart() {
        jumpToMove(0)
    }

    func jumpToEnd() {
        stopAutoPlay()
        jumpToMove(game.history.count)
    }

    func toggleAutoPlay() {
        if isAutoPlaying {
            stopAutoPlay()
        } else {
            startAutoPlay()
        }
    }

    func stopAutoPlay() {
        autoPlayTask?.cancel()
        autoPlayTask = nil
        isAutoPlaying = false
    }

    private func startAutoPlay() {
        guard !game.history.isEmpty else { return }
        if displayedMoveIndex >= game.history.count {
            jumpToMove(0)
        }
        isAutoPlaying = true
        autoPlayTask?.cancel()
        autoPlayTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self, self.isAutoPlaying else { break }
                let delayNs: UInt64 = self.autoPlayFast ? 380_000_000 : 850_000_000
                try? await Task.sleep(nanoseconds: delayNs)
                guard !Task.isCancelled, self.isAutoPlaying else { break }
                if self.displayedMoveIndex < self.game.history.count {
                    self.stepForward()
                } else {
                    self.stopAutoPlay()
                    break
                }
            }
        }
    }

    func resumeFromReviewedMove() {
        guard isReviewing, let idx = reviewMoveIndex else { return }
        let stepsToUndo = game.history.count - idx
        guard stepsToUndo > 0 else { return }
        cancelAI()
        reviewMoveIndex = nil
        _ = game.undo(steps: stepsToUndo)
        statusBanner = "从第 \(idx) 手继续对局"
        refreshEvaluation()
        refreshHints()
        if game.currentTurn == aiColor {
            triggerAIMove()
        }
    }

    func toggleDeadStone(at point: BoardPoint) {
        guard case .scoring = game.status else { return }
        game.toggleDeadStone(at: point)
    }

    func autoMarkDeadStones() {
        game.autoMarkDeadStones()
        statusBanner = "已自动标记死子，可继续点击棋盘微调"
    }

    func finalizeScoring() {
        game.finalizeScoring()
        if case .finished(_, let reason) = game.status {
            statusBanner = reason
        }
        persistCurrentGame()
    }

    func resumeFromScoring() {
        game.resumeFromScoring()
        statusBanner = "继续对局"
        triggerAIMoveIfNeeded()
    }

    func importSGF() {
        let panel = NSOpenPanel()
        panel.title = "导入 SGF 棋谱"
        panel.allowedContentTypes = [UTType(filenameExtension: "sgf") ?? .plainText]
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }

        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            let parsed = try SGFParser.parseWithMetadata(content)
            cancelAI()
            self.currentGameID = UUID()
            self.reviewMoveIndex = nil
            self.customBlackName = parsed.blackName
            self.customWhiteName = parsed.whiteName
            self.game = parsed.game
            self.errorMessage = nil
            self.statusBanner = "已导入棋谱（共 \(parsed.game.history.count) 手）"
            persistCurrentGame()
            computeFullWinRateCurve()
            refreshEvaluation()
            refreshHints()
            triggerAIMoveIfNeeded()
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    func loadSavedGame(_ record: SavedGameRecord) {
        do {
            let parsed = try SGFParser.parseWithMetadata(record.sgf)
            cancelAI()
            stopAutoPlay()
            self.currentGameID = record.id
            self.humanColor = record.humanColor
            self.customBlackName = parsed.blackName
            self.customWhiteName = parsed.whiteName
            self.game = parsed.game
            self.reviewMoveIndex = parsed.game.history.isEmpty ? nil : parsed.game.history.count
            self.errorMessage = nil
            self.statusBanner = "已载入历史对局（共 \(parsed.game.history.count) 手）"
            computeFullWinRateCurve()
            refreshEvaluation()
            refreshHints()
        } catch {
            self.errorMessage = "载入历史对局失败：\(error.localizedDescription)"
        }
    }

    func loadClassicGame(_ classic: ClassicGame, startAtMove: Int) {
        do {
            let parsed = try SGFParser.parseWithMetadata(classic.sgf)
            cancelAI()
            stopAutoPlay()
            self.currentGameID = UUID()
            self.gameMode = .humanVsHuman
            self.customBlackName = parsed.blackName
            self.customWhiteName = parsed.whiteName
            self.game = parsed.game
            self.winRateHistory = [0.5]
            let clamped = max(0, min(startAtMove, parsed.game.history.count))
            self.reviewMoveIndex = clamped
            self.errorMessage = nil
            self.statusBanner = "经典名局：《\(classic.title)》（可用 ←/→ 或自动演播赏析）"
            computeFullWinRateCurve()
            refreshEvaluation()
            refreshHints()
        } catch {
            self.errorMessage = "载入经典棋谱失败：\(error.localizedDescription)"
        }
    }

    func loadAcademyDemo(title: String, sgf: String, startAtMove: Int) {
        do {
            let parsed = try SGFParser.parseWithMetadata(sgf)
            cancelAI()
            stopAutoPlay()
            self.activePuzzle = nil
            self.puzzleStatus = .none
            self.pendingConfirmPoint = nil
            self.currentGameID = UUID()
            self.gameMode = .humanVsHuman
            self.customBlackName = parsed.blackName ?? "黑方示例"
            self.customWhiteName = parsed.whiteName ?? "白方示例"
            self.game = parsed.game
            self.winRateHistory = [0.5]
            let clamped = max(0, min(startAtMove, parsed.game.history.count))
            self.reviewMoveIndex = clamped
            self.errorMessage = nil
            self.statusBanner = "教学演示：《\(title)》（可按 ←/→ 回看或点击棋盘试下）"
            refreshEvaluation()
            refreshHints()
        } catch {
            self.errorMessage = "载入教学示例失败：\(error.localizedDescription)"
        }
    }

    // MARK: - Tsumego Puzzle Mode

    func startPuzzle(_ puzzle: TsumegoPuzzle) {
        cancelAI()
        stopAutoPlay()
        self.activePuzzle = puzzle
        self.puzzleStepIndex = 0
        self.puzzleStatus = .solving
        self.pendingConfirmPoint = nil
        self.gameMode = .humanVsHuman
        self.customBlackName = "黑先（挑战者）"
        self.customWhiteName = "白方（题面）"
        self.game = puzzle.initialGame()
        self.reviewMoveIndex = nil
        self.winRateHistory = [0.5]
        self.errorMessage = nil
        self.statusBanner = "死活闯关：\(puzzle.title)（\(puzzle.goal)）"
    }

    func retryPuzzle() {
        guard let puzzle = activePuzzle else { return }
        startPuzzle(puzzle)
    }

    func exitPuzzleMode() {
        activePuzzle = nil
        puzzleStatus = .none
        startNewGame(size: .standard, humanColor: .black, difficulty: aiDifficulty, style: aiStyle)
    }

    private func playPuzzleMove(at point: BoardPoint, puzzle: TsumegoPuzzle) {
        guard puzzleStatus == .solving else { return }
        errorMessage = nil
        do {
            try game.play(move: .play(point))
            let captured = game.history.last?.capturedCount ?? 0
            if soundEnabled {
                if captured > 0 { SoundEffectPlayer.shared.playCaptureSound() }
                else { SoundEffectPlayer.shared.playStoneSound() }
            }

            guard puzzleStepIndex < puzzle.solutionMoves.count else { return }
            let expected = puzzle.solutionMoves[puzzleStepIndex]
            if point == expected {
                puzzleStepIndex += 1
                if puzzleStepIndex >= puzzle.solutionMoves.count {
                    puzzleStatus = .solved
                    statusBanner = "解答正确！\(puzzle.title) 通关"
                } else {
                    let reply = puzzle.solutionMoves[puzzleStepIndex]
                    puzzleStepIndex += 1
                    try? game.play(move: .play(reply))
                    if puzzleStepIndex >= puzzle.solutionMoves.count {
                        puzzleStatus = .solved
                        statusBanner = "解答正确！\(puzzle.title) 通关"
                    }
                }
            } else {
                puzzleStatus = .failed("这手不是正解，点击「重试本题」再试一次")
                statusBanner = "提示：\(puzzle.hint)"
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func persistCurrentGame() {
        historyStore.saveOrUpdate(
            id: currentGameID,
            game: game,
            humanColor: humanColor,
            opponentName: currentEngine().name
        )
    }

    func exportSGF() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let timestamp = formatter.string(from: Date())

        let panel = NSSavePanel()
        panel.title = "导出 SGF 棋谱"
        panel.nameFieldStringValue = "MacGo-\(game.boardSize.rawValue)x\(game.boardSize.rawValue)-\(timestamp).sgf"
        panel.allowedContentTypes = [UTType(filenameExtension: "sgf") ?? .plainText]
        guard panel.runModal() == .OK, let url = panel.url else { return }

        let blackName = humanColor == .black ? "玩家" : currentEngine().name
        let whiteName = humanColor == .white ? "玩家" : currentEngine().name
        let sgf = SGFParser.export(game: game, blackName: blackName, whiteName: whiteName)

        do {
            try sgf.write(to: url, atomically: true, encoding: .utf8)
            statusBanner = "棋谱已导出"
        } catch {
            errorMessage = "导出失败：\(error.localizedDescription)"
        }
    }

    private func currentEngine() -> any GoEngine {
        if useGTPEngine {
            let args = gtpArguments
                .split(separator: " ")
                .map(String.init)
            return GTPEngine(executablePath: gtpExecutablePath, arguments: args)
        }
        return MCTSGoEngine(difficulty: aiDifficulty, style: aiStyle)
    }

    private func cancelAI() {
        moveGeneration += 1
        aiTask?.cancel()
        aiTask = nil
        hintTask?.cancel()
        hintTask = nil
        isAIThinking = false
        isThinkingHints = false
    }

    func refreshHints() {
        hintTask?.cancel()
        guard showHints, isHumanTurn else {
            currentHints = []
            isThinkingHints = false
            return
        }
        let gameSnapshot = game
        let color = activeHumanColor
        let gen = moveGeneration
        let difficulty = aiDifficulty
        isThinkingHints = true
        hintTask = Task { [weak self] in
            let coach = MCTSGoEngine(difficulty: difficulty, style: .balanced)
            let suggestions = await coach.suggestMoves(for: gameSnapshot, color: color, count: 3)
            guard let self,
                  !Task.isCancelled,
                  self.moveGeneration == gen,
                  self.showHints,
                  self.isHumanTurn else { return }
            self.isThinkingHints = false
            self.currentHints = suggestions
        }
    }

    private func recordCurrentWinRate() {
        let boardSnapshot = game.board
        let turnSnapshot = game.currentTurn
        let komi = game.komi
        let moveIdx = game.history.count
        let gen = moveGeneration
        Task { [weak self] in
            let eval = await Task.detached(priority: .utility) {
                boardSnapshot.estimatePosition(komi: komi, nextTurn: turnSnapshot, simulations: 24)
            }.value
            guard let self, !Task.isCancelled, self.moveGeneration == gen else { return }
            while self.winRateHistory.count <= moveIdx {
                self.winRateHistory.append(0.5)
            }
            let prev = moveIdx > 0 ? self.winRateHistory[moveIdx - 1] : 0.5
            self.winRateHistory[moveIdx] = prev * 0.35 + eval.blackWinRate * 0.65
        }
    }

    private func computeFullWinRateCurve() {
        curveTask?.cancel()
        let gameCopy = game
        let total = gameCopy.history.count
        guard total > 0 else {
            winRateHistory = [0.5]
            return
        }
        let gen = moveGeneration
        curveTask = Task { [weak self] in
            let rates = await Task.detached(priority: .utility) {
                var result = Array(repeating: 0.5, count: total + 1)
                var smoothed = 0.5
                for idx in 0...total {
                    if Task.isCancelled { break }
                    if let snap = gameCopy.snapshot(atMoveIndex: idx) {
                        let eval = snap.board.estimatePosition(
                            komi: gameCopy.komi,
                            nextTurn: snap.currentTurn
                        )
                        smoothed = idx == 0 ? eval.blackWinRate : (smoothed * 0.35 + eval.blackWinRate * 0.65)
                    }
                    result[idx] = smoothed
                }
                return result
            }.value
            guard let self, !Task.isCancelled, self.moveGeneration == gen else { return }
            self.winRateHistory = rates
        }
    }

    private func startClockLoop() {
        clockTask?.cancel()
        clockTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard let self, !Task.isCancelled else { break }
                if case .playing = self.game.status, !self.isReviewing, self.customBlackName == nil {
                    if self.game.currentTurn == .black {
                        self.blackElapsedSeconds += 1
                    } else {
                        self.whiteElapsedSeconds += 1
                    }
                }
            }
        }
    }

    func refreshEvaluation() {
        evalTask?.cancel()
        guard showEvaluation else {
            currentEvaluation = nil
            return
        }
        let boardSnapshot = displayedBoard
        let turnSnapshot = displayedSnapshot.currentTurn
        let komi = game.komi
        let gen = moveGeneration
        let targetIdx = displayedMoveIndex
        evalTask = Task { [weak self] in
            let evaluation = await Task.detached(priority: .utility) {
                boardSnapshot.estimatePosition(komi: komi, nextTurn: turnSnapshot, simulations: 24)
            }.value
            guard let self,
                  !Task.isCancelled,
                  self.moveGeneration == gen,
                  self.displayedMoveIndex == targetIdx,
                  self.showEvaluation else { return }
            self.currentEvaluation = evaluation
        }
    }

    private func triggerAIMoveIfNeeded() {
        guard gameMode == .humanVsAI, case .playing = game.status, game.currentTurn == aiColor else { return }
        triggerAIMove()
    }

    private func triggerAIMove() {
        cancelAI()
        let gen = moveGeneration
        let snapshotGame = game
        let turnColor = aiColor
        let engine = currentEngine()

        isAIThinking = true
        aiTask = Task { [weak self] in
            do {
                let move = try await engine.generateMove(for: snapshotGame, color: turnColor)
                guard let self, !Task.isCancelled, self.moveGeneration == gen else { return }
                self.isAIThinking = false
                try self.game.play(move: move)
                self.persistCurrentGame()
                self.recordCurrentWinRate()
                self.refreshEvaluation()
                self.refreshHints()
                switch move {
                case .play:
                    let captured = self.game.history.last?.capturedCount ?? 0
                    if self.soundEnabled {
                        if captured > 0 { SoundEffectPlayer.shared.playCaptureSound() }
                        else { SoundEffectPlayer.shared.playStoneSound() }
                    }
                case .pass:
                    if case .scoring = self.game.status {
                        self.game.autoMarkDeadStones()
                        self.statusBanner = "双方连续虚着，已自动标记死子，请确认终局"
                    } else {
                        self.statusBanner = "\(turnColor.displayName)（AI）虚着"
                    }
                case .resign:
                    if case .finished(_, let reason) = self.game.status {
                        self.statusBanner = reason
                    }
                }
            } catch {
                guard let self, !Task.isCancelled, self.moveGeneration == gen else { return }
                self.isAIThinking = false
                self.errorMessage = "AI 思考出错：\(error.localizedDescription)"
            }
        }
    }
}
