import AppKit
import Foundation
import GoCore
import Observation
import UniformTypeIdentifiers

@MainActor
@Observable
final class GameViewModel {
    var game: GoGame
    var humanColor: StoneColor = .black
    var aiDifficulty: AIDifficulty = .intermediate

    var useGTPEngine: Bool = false
    var gtpExecutablePath: String = "/opt/homebrew/bin/katago"
    var gtpArguments: String = "gtp"

    var showCoordinates: Bool = true
    var showMoveNumbers: Bool = false
    var soundEnabled: Bool = true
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
    var currentEvaluation: PositionEvaluation?
    var currentHints: [MoveSuggestion] = []
    var statusBanner: String?
    var errorMessage: String?

    var showNewGameSheet: Bool = false
    var showSettingsSheet: Bool = false
    var showHistorySheet: Bool = false

    let historyStore = GameHistoryStore()
    private var currentGameID: UUID = UUID()

    /// `nil` means viewing live board; `0...game.history.count` means reviewing that move index.
    var reviewMoveIndex: Int?

    private var moveGeneration: Int = 0
    private var aiTask: Task<Void, Never>?
    private var evalTask: Task<Void, Never>?
    private var hintTask: Task<Void, Never>?

    var aiColor: StoneColor { humanColor.opposite }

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

    var isHumanTurn: Bool {
        guard !isReviewing else { return false }
        if case .playing = game.status {
            return game.currentTurn == humanColor && !isAIThinking
        }
        return false
    }

    init() {
        self.game = GoGame(boardSize: .standard, komi: 7.5)
    }

    func startNewGame(size: BoardSize, humanColor: StoneColor, difficulty: AIDifficulty) {
        persistCurrentGame()
        cancelAI()
        self.currentGameID = UUID()
        self.reviewMoveIndex = nil
        self.humanColor = humanColor
        self.aiDifficulty = difficulty
        self.game = GoGame(boardSize: size, komi: 7.5)
        self.statusBanner = nil
        self.errorMessage = nil

        if game.currentTurn == aiColor {
            triggerAIMove()
        }
        refreshEvaluation()
        refreshHints()
    }

    func playHuman(at point: BoardPoint) {
        guard isHumanTurn else { return }
        errorMessage = nil
        do {
            try game.play(move: .play(point))
            if soundEnabled { SoundEffectPlayer.shared.playStoneSound() }
            statusBanner = nil
            currentHints = []
            persistCurrentGame()
            refreshEvaluation()
            triggerAIMoveIfNeeded()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func passTurn() {
        guard isHumanTurn else { return }
        errorMessage = nil
        do {
            try game.play(move: .pass)
            statusBanner = "\(humanColor.displayName)虚着"
            currentHints = []
            persistCurrentGame()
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
        let steps = (game.currentTurn == humanColor && game.history.count >= 2) ? 2 : 1
        _ = game.undo(steps: steps)
        statusBanner = "已悔棋"
        persistCurrentGame()
        refreshEvaluation()
        refreshHints()
        if game.currentTurn == aiColor {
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
        jumpToMove(game.history.count)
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
            let loaded = try SGFParser.parse(content)
            cancelAI()
            self.currentGameID = UUID()
            self.reviewMoveIndex = nil
            self.game = loaded
            self.errorMessage = nil
            self.statusBanner = "已导入棋谱（共 \(loaded.history.count) 手）"
            persistCurrentGame()
            refreshEvaluation()
            refreshHints()
            triggerAIMoveIfNeeded()
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    func loadSavedGame(_ record: SavedGameRecord) {
        do {
            let loaded = try SGFParser.parse(record.sgf)
            cancelAI()
            self.currentGameID = record.id
            self.humanColor = record.humanColor
            self.game = loaded
            self.reviewMoveIndex = loaded.history.isEmpty ? nil : loaded.history.count
            self.errorMessage = nil
            self.statusBanner = "已载入历史对局（共 \(loaded.history.count) 手）"
            refreshEvaluation()
            refreshHints()
        } catch {
            self.errorMessage = "载入历史对局失败：\(error.localizedDescription)"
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
        let panel = NSSavePanel()
        panel.title = "导出 SGF 棋谱"
        panel.nameFieldStringValue = "MacGo-\(game.boardSize.rawValue)x\(game.boardSize.rawValue).sgf"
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
        return MCTSGoEngine(difficulty: aiDifficulty)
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
        let color = humanColor
        let gen = moveGeneration
        let difficulty = aiDifficulty
        isThinkingHints = true
        hintTask = Task { [weak self] in
            let coach = MCTSGoEngine(difficulty: difficulty)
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

    func refreshEvaluation() {
        evalTask?.cancel()
        guard showEvaluation else {
            currentEvaluation = nil
            return
        }
        let boardSnapshot = displayedBoard
        let komi = game.komi
        let gen = moveGeneration
        let targetIdx = displayedMoveIndex
        evalTask = Task { [weak self] in
            let evaluation = await Task.detached(priority: .utility) {
                boardSnapshot.estimatePosition(komi: komi, simulations: 24)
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
        guard case .playing = game.status, game.currentTurn == aiColor else { return }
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
                self.refreshEvaluation()
                self.refreshHints()
                switch move {
                case .play:
                    if self.soundEnabled { SoundEffectPlayer.shared.playStoneSound() }
                case .pass:
                    self.statusBanner = "\(turnColor.displayName)（AI）虚着"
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
