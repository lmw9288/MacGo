#if os(macOS)
import AppKit
#else
import UIKit
#endif
import Foundation
import GoCore
import ImageIO
import Observation
import UniformTypeIdentifiers

enum HistoryRecordFilter: String, CaseIterable, Identifiable {
    case all = "全部"
    case regular = "常规对局"
    case photo = "拍照数子"

    var id: String { rawValue }
}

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
    case demonstrating(String)
    case failed(String)
}

struct PuzzleWalkthroughStep: Identifiable, Equatable {
    let id: Int
    let moveNumber: Int
    let color: StoneColor
    let coord: String
    let explanation: String
}

struct ReviewTurningPoint: Identifiable, Equatable {
    let id: Int
    let moveNumber: Int
    let color: StoneColor
    let coord: String
    let deltaPercent: Double
    let title: String
}

struct ReviewDiagnosis: Equatable {
    let totalMoves: Int
    let finalBlackWinRatePercent: Int
    let blackBlunderCount: Int
    let whiteBlunderCount: Int
    let averageSwingPercent: Double
    let blackMaxGain: ReviewTurningPoint?
    let blackWorstBlunder: ReviewTurningPoint?
    let whiteMaxGain: ReviewTurningPoint?
    let whiteWorstBlunder: ReviewTurningPoint?
    let topTurningPoints: [ReviewTurningPoint]
    let mistakePoints: [ReviewTurningPoint]
}

struct PhotoContinuationStep: Identifiable, Equatable, Sendable {
    let stepNumber: Int
    let color: StoneColor
    let move: Move
    let coordLabel: String
    let leadText: String

    var id: Int { stepNumber }
}

struct PhotoReRecognizeContext {
    let recordID: UUID
    let photoURL: URL
    let boardSize: BoardSize
    let quad: BoardQuad
    let komi: Double
    let nextTurn: StoneColor
}

@MainActor
@Observable
final class GameViewModel {
    var game: GoGame
    var gameMode: GameMode = .humanVsAI
    var humanColor: StoneColor = .black
    var aiDifficulty: AIDifficulty = AIDifficulty(rawValue: UserDefaults.standard.string(forKey: "MacGo.AIDifficulty") ?? "") ?? .intermediate {
        didSet { UserDefaults.standard.set(aiDifficulty.rawValue, forKey: "MacGo.AIDifficulty") }
    }
    var aiStyle: AIStyle = AIStyle(rawValue: UserDefaults.standard.string(forKey: "MacGo.AIStyle") ?? "") ?? .balanced {
        didSet { UserDefaults.standard.set(aiStyle.rawValue, forKey: "MacGo.AIStyle") }
    }

    private static var defaultKataGoArgs: String {
        let model = "/opt/homebrew/share/katago/g170e-b20c256x2-s5303129600-d1228401921.bin.gz"
        let cfg = "/opt/homebrew/etc/katago_low.cfg"
        if FileManager.default.fileExists(atPath: model),
           FileManager.default.fileExists(atPath: cfg) {
            return "gtp -model \(model) -config \(cfg)"
        }
        return "gtp"
    }

    var useGTPEngine: Bool = {
        if let saved = UserDefaults.standard.object(forKey: "MacGo.UseGTPEngine") as? Bool {
            return saved
        }
        #if os(macOS)
        return FileManager.default.isExecutableFile(atPath: "/opt/homebrew/bin/katago")
            && FileManager.default.fileExists(atPath: "/opt/homebrew/etc/katago_low.cfg")
        #else
        return false
        #endif
    }() {
        didSet { UserDefaults.standard.set(useGTPEngine, forKey: "MacGo.UseGTPEngine") }
    }
    var selectedEngineKind: AIEngineKind {
        get { useGTPEngine ? .katago : .builtIn }
        set { useGTPEngine = (newValue == .katago) }
    }
    var gtpExecutablePath: String = UserDefaults.standard.string(forKey: "MacGo.GTPExecutablePath") ?? "/opt/homebrew/bin/katago" {
        didSet { UserDefaults.standard.set(gtpExecutablePath, forKey: "MacGo.GTPExecutablePath") }
    }
    var gtpArguments: String = UserDefaults.standard.string(forKey: "MacGo.GTPArguments") ?? defaultKataGoArgs {
        didSet { UserDefaults.standard.set(gtpArguments, forKey: "MacGo.GTPArguments") }
    }
    var remoteGTPHost: String = UserDefaults.standard.string(forKey: "MacGo.RemoteGTPHost") ?? "" {
        didSet { UserDefaults.standard.set(remoteGTPHost, forKey: "MacGo.RemoteGTPHost") }
    }

    var showCoordinates: Bool = UserDefaults.standard.object(forKey: "MacGo.ShowCoordinates") as? Bool ?? true {
        didSet { UserDefaults.standard.set(showCoordinates, forKey: "MacGo.ShowCoordinates") }
    }
    var showMoveNumbers: Bool = UserDefaults.standard.bool(forKey: "MacGo.ShowMoveNumbers") {
        didSet { UserDefaults.standard.set(showMoveNumbers, forKey: "MacGo.ShowMoveNumbers") }
    }
    var showRecentMovesOnly: Bool = UserDefaults.standard.bool(forKey: "MacGo.ShowRecentMovesOnly") {
        didSet { UserDefaults.standard.set(showRecentMovesOnly, forKey: "MacGo.ShowRecentMovesOnly") }
    }
    var soundEnabled: Bool = UserDefaults.standard.object(forKey: "MacGo.SoundEnabled") as? Bool ?? true {
        didSet { UserDefaults.standard.set(soundEnabled, forKey: "MacGo.SoundEnabled") }
    }
    var showAtariAlert: Bool = true
    var showLibertyOverlay: Bool = UserDefaults.standard.object(forKey: "MacGo.ShowLibertyOverlay") as? Bool ?? true {
        didSet { UserDefaults.standard.set(showLibertyOverlay, forKey: "MacGo.ShowLibertyOverlay") }
    }
    var showWinRateCurve: Bool = false {
        didSet {
            if showWinRateCurve {
                computeFullWinRateCurve()
            } else {
                curveTask?.cancel()
            }
        }
    }
    var confirmBeforePlay: Bool = UserDefaults.standard.bool(forKey: "MacGo.ConfirmBeforePlay") {
        didSet { UserDefaults.standard.set(confirmBeforePlay, forKey: "MacGo.ConfirmBeforePlay") }
    }
    var boardTheme: BoardTheme = BoardTheme(rawValue: UserDefaults.standard.string(forKey: "MacGo.BoardTheme") ?? "") ?? .kaya {
        didSet { UserDefaults.standard.set(boardTheme.rawValue, forKey: "MacGo.BoardTheme") }
    }
    var pendingConfirmPoint: BoardPoint?

    var activePuzzle: TsumegoPuzzle?
    var puzzleStepIndex: Int = 0
    var puzzleStatus: PuzzleStatus = .none
    var puzzleHintPoint: BoardPoint?
    var puzzleWrongPoint: BoardPoint?
    var puzzleWalkthroughNote: String?
    var puzzleActiveSummary: String?
    var puzzleWalkthroughSteps: [PuzzleWalkthroughStep] = []
    var solvedPuzzleIDs: Set<String> = Set(UserDefaults.standard.stringArray(forKey: "MacGo.SolvedPuzzles") ?? [])
    var mistakePuzzleIDs: Set<String> = Set(UserDefaults.standard.stringArray(forKey: "MacGo.MistakePuzzles") ?? [])
    var puzzleStreak: Int = UserDefaults.standard.integer(forKey: "MacGo.PuzzleStreak")
    var studiedClassicGameIDs: Set<String> = Set(UserDefaults.standard.stringArray(forKey: "MacGo.StudiedClassics") ?? [])
    var completedLessonIDs: Set<String> = Set(UserDefaults.standard.stringArray(forKey: "MacGo.CompletedLessons") ?? [])
    private var puzzleHadMistakeThisAttempt: Bool = false

    var isGuessMoveMode: Bool = false
    var guessAttempts: Int = 0
    var guessExactHits: Int = 0
    var guessNearbyHits: Int = 0
    var guessFeedbackPoint: BoardPoint?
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
    var selectedTimeControl: TimeControlPreset = .standardByoyomi
    var blackClock: PlayerClockState = PlayerClockState(preset: .standardByoyomi)
    var whiteClock: PlayerClockState = PlayerClockState(preset: .standardByoyomi)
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
    var historyInitialFilter: HistoryRecordFilter = .all
    var showClassicGamesSheet: Bool = false
    var showAcademySheet: Bool = false
    var academySelectedCategory: AcademyCategory = .beginner
    var activeAcademyLessonID: String?
    var showPhotoBoardSheet: Bool = false
    var pendingPhotoReRecognize: PhotoReRecognizeContext?
    var showLANLobbySheet: Bool = false
    var showOGSLiveSheet: Bool = false
    var activeLiveGameID: Int?
    var liveGameStatusText: String?
    private var liveGamePollTask: Task<Void, Never>?
    var showSGFImporter: Bool = false
    var showSGFExporter: Bool = false
    var pendingExportFilename: String = "MacGo.sgf"
    var pendingExportSGF: String = ""
    var isShowingHome: Bool = true
    var hasActiveBoardSession: Bool {
        !game.history.isEmpty || game.initialSetupBoard != nil || activePuzzle != nil || isLANMatchActive
    }

    var lanManager = LANMatchManager()
    var lanHostPreferredBoardSize: BoardSize = .standard
    var lanHostPreferredColor: StoneColor = .black
    var lanHostColorChoice: ColorSelectionOption = .black
    var lanLocalColor: StoneColor = .black
    var isLANMatchActive: Bool { lanManager.state.isConnected }

    var customBlackName: String?
    var customWhiteName: String?
    var isPhotoRecord: Bool = false
    var currentPhotoFilename: String?
    var currentPhotoQuad: BoardQuad?
    var photoContinuationSteps: [PhotoContinuationStep] = []
    var isGeneratingContinuation: Bool = false
    var gtpPhotoScoreText: String?
    private var continuationTask: Task<Void, Never>?

    let historyStore = GameHistoryStore()
    let syncManager = LANSyncManager()
    let remoteGTPClient = RemoteGTPClient()
    #if os(macOS)
    let remoteGTPServer = RemoteGTPServer()
    #endif
    private var currentGameID: UUID = UUID()

    var currentPhotoURL: URL? {
        if let record = historyStore.records.first(where: { $0.id == currentGameID }),
           let url = historyStore.photoURL(for: record) {
            return url
        }
        guard let currentPhotoFilename else { return nil }
        let placeholder = SavedGameRecord(
            id: currentGameID,
            updatedAt: Date(),
            boardSize: game.boardSize,
            humanColor: humanColor,
            opponentName: "",
            moveCount: game.history.count,
            resultText: "",
            sgf: "",
            isPhotoRecord: isPhotoRecord,
            photoFilename: currentPhotoFilename
        )
        return historyStore.photoURL(for: placeholder)
    }

    var currentPhotoOverlayBoard: GoBoard? {
        guard isPhotoRecord else { return nil }
        return game.initialSetupBoard ?? game.board
    }

    /// `nil` means viewing live board; `0...game.history.count` means reviewing that move index.
    var reviewMoveIndex: Int?

    private var savedMainlineGame: GoGame?
    private var savedMainlineMoveIndex: Int = 0
    private var savedMainlineWinRates: [Double] = []
    private var savedMainlineBlackName: String?
    private var savedMainlineWhiteName: String?
    private var savedMainlineMode: GameMode = .humanVsAI
    private var criticalMoveRankCursor: Int = 0

    var isExploringVariation: Bool { savedMainlineGame != nil }
    var variationBranchMoveIndex: Int { savedMainlineMoveIndex }

    private var moveGeneration: Int = 0
    private var aiTask: Task<Void, Never>?
    private var evalTask: Task<Void, Never>?
    private var hintTask: Task<Void, Never>?
    private var autoPlayTask: Task<Void, Never>?
    private var puzzleDemoTask: Task<Void, Never>?
    private var curveTask: Task<Void, Never>?
    private var clockTask: Task<Void, Never>?

    var aiColor: StoneColor { humanColor.opposite }

    var activeHumanColor: StoneColor {
        if isReviewing && isGuessMoveMode { return displayedSnapshot.currentTurn }
        if isLANMatchActive { return lanLocalColor }
        return gameMode == .humanVsHuman ? game.currentTurn : humanColor
    }

    var canInteractOnBoard: Bool {
        isHumanTurn || (isReviewing && isGuessMoveMode && displayedMoveIndex < game.history.count)
    }

    var isReviewing: Bool {
        guard let idx = reviewMoveIndex else { return false }
        return idx < game.history.count
    }

    var displayedMoveIndex: Int {
        min(reviewMoveIndex ?? game.history.count, game.history.count)
    }

    var displayedComment: String? {
        let idx = displayedMoveIndex
        if idx == 0 { return game.rootComment }
        guard idx >= 1, idx <= game.history.count else { return nil }
        return game.history[idx - 1].comment
    }

    /// 持续显示当前手或最近一次出现的解说/笔记，避免教学自动播放时因中间手无批注而反复闪烁消失。
    var displayedStickyComment: (moveIndex: Int, text: String, isExactMove: Bool)? {
        let idx = displayedMoveIndex
        if idx >= 1 {
            for cursor in stride(from: min(idx, game.history.count), through: 1, by: -1) {
                if let raw = game.history[cursor - 1].comment?.trimmingCharacters(in: .whitespacesAndNewlines),
                   !raw.isEmpty {
                    return (cursor, raw, cursor == idx)
                }
            }
        }
        if let root = game.rootComment?.trimmingCharacters(in: .whitespacesAndNewlines), !root.isEmpty {
            return (0, root, idx == 0)
        }
        return nil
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

    private(set) var currentJoseki: JosekiInfo?

    var displayedLastMoveLabel: String? {
        let idx = displayedMoveIndex
        guard idx >= 1, idx <= game.history.count else { return nil }
        let rec = game.history[idx - 1]
        switch rec.move {
        case .play(let pt):
            return "\(rec.color.displayName) \(pt.toGTP(boardSize: game.boardSize.rawValue))"
        case .pass:
            return "\(rec.color.displayName) 虚着"
        case .resign:
            return "\(rec.color.displayName) 认输"
        }
    }

    var isHumanTurn: Bool {
        guard !isReviewing else { return false }
        if case .playing = game.status {
            if isLANMatchActive {
                return game.currentTurn == lanLocalColor
            }
            if gameMode == .humanVsHuman { return true }
            return game.currentTurn == humanColor && !isAIThinking
        }
        return false
    }

    init() {
        self.game = GoGame(boardSize: .standard, komi: 7.5)
        configureLANCallbacks()
        configureSyncCallbacks()
        syncManager.start()
        #if os(macOS)
        if FileManager.default.isExecutableFile(atPath: gtpExecutablePath) {
            remoteGTPServer.start { [weak self] in
                guard let self else { return ("", []) }
                let args = self.gtpArguments.split(separator: " ").map(String.init)
                return (self.gtpExecutablePath, args)
            }
        }
        #else
        remoteGTPClient.startBrowsing()
        #endif
        startClockLoop()
    }

    private func buildLocalSyncSnapshot() -> SyncSnapshot {
        let progress = SyncProgress(
            completedLessonIDs: Array(completedLessonIDs).sorted(),
            solvedPuzzleIDs: Array(solvedPuzzleIDs).sorted(),
            mistakePuzzleIDs: Array(mistakePuzzleIDs).sorted(),
            studiedClassicGameIDs: Array(studiedClassicGameIDs).sorted(),
            puzzleStreak: puzzleStreak
        )
        return SyncSnapshot(
            deviceID: syncManager.localDeviceID,
            deviceName: syncManager.localDeviceName,
            progress: progress,
            records: historyStore.exportSyncRecords(includePhotos: true)
        )
    }

    private func configureSyncCallbacks() {
        syncManager.snapshotProvider = { [weak self] in
            self?.buildLocalSyncSnapshot() ?? SyncSnapshot(
                deviceID: "",
                deviceName: "",
                progress: SyncProgress(),
                records: []
            )
        }

        syncManager.onApplyRemoteSnapshot = { [weak self] remote in
            guard let self else { return nil }
            let local = self.buildLocalSyncSnapshot()
            let merged = LANSyncMerge.merge(local: local, remote: remote)

            self.completedLessonIDs = Set(merged.progress.completedLessonIDs)
            self.solvedPuzzleIDs = Set(merged.progress.solvedPuzzleIDs)
            self.mistakePuzzleIDs = Set(merged.progress.mistakePuzzleIDs)
            self.studiedClassicGameIDs = Set(merged.progress.studiedClassicGameIDs)
            self.puzzleStreak = merged.progress.puzzleStreak

            UserDefaults.standard.set(Array(self.completedLessonIDs), forKey: "MacGo.CompletedLessons")
            UserDefaults.standard.set(Array(self.solvedPuzzleIDs), forKey: "MacGo.SolvedPuzzles")
            UserDefaults.standard.set(Array(self.mistakePuzzleIDs), forKey: "MacGo.MistakePuzzles")
            UserDefaults.standard.set(Array(self.studiedClassicGameIDs), forKey: "MacGo.StudiedClassics")
            UserDefaults.standard.set(self.puzzleStreak, forKey: "MacGo.PuzzleStreak")

            self.historyStore.applyMergedSyncRecords(merged.records)
            return merged
        }
    }

    func startNewGame(
        size: BoardSize,
        humanColor: StoneColor,
        difficulty: AIDifficulty,
        style: AIStyle = .balanced,
        mode: GameMode = .humanVsAI,
        handicap: Int = 0,
        komi: Double = 7.5,
        engineKind: AIEngineKind? = nil,
        statusMessage: String? = nil
    ) {
        persistCurrentGame()
        cancelAI()
        stopAutoPlay()
        stopWatchingLiveGame()
        curveTask?.cancel()
        self.currentGameID = UUID()
        self.reviewMoveIndex = nil
        self.activeAcademyLessonID = nil
        clearVariationState()
        self.customBlackName = nil
        self.customWhiteName = nil
        self.isPhotoRecord = false
        self.currentPhotoFilename = nil
        self.currentPhotoQuad = nil
        self.continuationTask?.cancel()
        self.photoContinuationSteps = []
        self.isGeneratingContinuation = false
        self.gtpPhotoScoreText = nil
        self.activePuzzle = nil
        self.puzzleStatus = .none
        self.puzzleHintPoint = nil
        self.pendingConfirmPoint = nil
        self.isGuessMoveMode = false
        self.guessFeedbackPoint = nil
        self.isShowingHome = false
        if let engineKind {
            self.selectedEngineKind = engineKind
        }
        self.gameMode = mode
        self.humanColor = humanColor
        self.aiDifficulty = difficulty
        self.aiStyle = style
        self.game = GoGame(boardSize: size, komi: komi, handicap: handicap)
        self.winRateHistory = [handicap > 0 ? 0.65 : 0.5]
        self.blackClock = PlayerClockState(preset: selectedTimeControl)
        self.whiteClock = PlayerClockState(preset: selectedTimeControl)
        self.blackElapsedSeconds = 0
        self.whiteElapsedSeconds = 0
        self.statusBanner = statusMessage
        self.errorMessage = nil

        if mode == .humanVsAI && game.currentTurn == aiColor {
            triggerAIMove()
        }
        refreshEvaluation()
        refreshHints()
    }

    func playHuman(at point: BoardPoint) {
        if isGuessMoveMode, isReviewing {
            submitGuessMove(at: point)
            return
        }
        guard isHumanTurn else { return }
        if confirmBeforePlay {
            if pendingConfirmPoint != point {
                guard displayedBoard.isLegalMove(at: point, color: activeHumanColor) else {
                    errorMessage = displayedBoard.validateMove(at: point, color: activeHumanColor)?.localizedDescription
                    return
                }
                pendingConfirmPoint = point
                errorMessage = nil
                statusBanner = "再次点击确认落子 \(point.toGTP(boardSize: game.boardSize.rawValue))"
                return
            }
            pendingConfirmPoint = nil
            statusBanner = nil
        }

        if let puzzle = activePuzzle {
            playPuzzleMove(at: point, puzzle: puzzle)
            return
        }

        errorMessage = nil
        do {
            let mover = game.currentTurn
            try game.play(move: .play(point))
            resetClockAfterMove(for: mover)
            let captured = game.history.last?.capturedCount ?? 0
            if soundEnabled {
                if captured > 0 { SoundEffectPlayer.shared.playCaptureSound() }
                else { SoundEffectPlayer.shared.playStoneSound() }
            }
            statusBanner = nil
            currentHints = []
            if isLANMatchActive {
                lanManager.send(.play(x: point.x, y: point.y, color: game.history.last?.color.rawValue ?? StoneColor.black.rawValue))
                statusBanner = "已落子，等待 \(lanManager.peerName)..."
            }
            persistCurrentGame()
            recordCurrentWinRate()
            refreshEvaluation()
            refreshHints()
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
            resetClockAfterMove(for: mover)
            if isLANMatchActive {
                lanManager.send(.pass(color: mover.rawValue))
            }
            if case .scoring = game.status {
                game.autoMarkDeadStones()
                if isLANMatchActive {
                    lanManager.send(.autoMarkDead(points: Array(game.deadStones)))
                }
                statusBanner = "双方连续虚着，已自动标记死子，请确认终局"
            } else {
                statusBanner = isLANMatchActive ? "已虚着，等待 \(lanManager.peerName)..." : "\(mover.displayName)虚着"
            }
            currentHints = []
            persistCurrentGame()
            recordCurrentWinRate()
            refreshEvaluation()
            refreshHints()
            triggerAIMoveIfNeeded()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func resignGame() {
        guard case .playing = game.status else { return }
        cancelAI()
        let mover = isLANMatchActive ? lanLocalColor : (gameMode == .humanVsAI ? humanColor : game.currentTurn)
        try? game.resign(by: mover)
        if isLANMatchActive {
            lanManager.send(.resign(color: mover.rawValue))
        }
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
        let steps = (!isLANMatchActive && gameMode == .humanVsAI && game.currentTurn == humanColor && game.history.count >= 2) ? 2 : 1
        _ = game.undo(steps: steps)
        if isLANMatchActive {
            lanManager.send(.undo(steps: steps))
        }
        if winRateHistory.count > game.history.count + 1 {
            winRateHistory = Array(winRateHistory.prefix(game.history.count + 1))
        }
        statusBanner = "已悔棋"
        persistCurrentGame()
        refreshEvaluation()
        refreshHints()
        if !isLANMatchActive && gameMode == .humanVsAI && game.currentTurn == aiColor {
            triggerAIMove()
        }
    }

    // MARK: - Step-by-step Replay

    func jumpToMove(_ index: Int, clearGuessFeedback: Bool = true, stopAutoPlayIfActive: Bool = true) {
        if stopAutoPlayIfActive && isAutoPlaying {
            stopAutoPlay()
        }
        let clamped = max(0, min(index, game.history.count))
        reviewMoveIndex = (clamped == game.history.count) ? nil : clamped
        if clearGuessFeedback {
            guessFeedbackPoint = nil
        }
        refreshEvaluation()
        refreshHints()
    }

    func toggleGuessMoveMode() {
        isGuessMoveMode.toggle()
        guessFeedbackPoint = nil
        if isGuessMoveMode {
            guessAttempts = 0
            guessExactHits = 0
            guessNearbyHits = 0
            if displayedMoveIndex >= game.history.count, !game.history.isEmpty {
                jumpToMove(0)
            }
            if displayedMoveIndex < game.history.count {
                let nextColor = displayedSnapshot.currentTurn.displayName
                statusBanner = "猜下一手挑战：请点击棋盘预测第 \(displayedMoveIndex + 1) 手（\(nextColor)）"
            }
        } else {
            statusBanner = "已关闭猜下一手模式"
        }
    }

    func submitGuessMove(at point: BoardPoint) {
        guard isReviewing, displayedMoveIndex < game.history.count else { return }
        guard displayedBoard.isLegalMove(at: point, color: displayedSnapshot.currentTurn) else {
            errorMessage = "此处不可落子"
            return
        }
        errorMessage = nil
        let targetMoveIdx = displayedMoveIndex + 1
        let record = game.history[displayedMoveIndex]
        let size = game.boardSize.rawValue

        guard case .play(let actual) = record.move else {
            jumpToMove(targetMoveIdx)
            statusBanner = "第 \(targetMoveIdx) 手原谱为虚着/认输，已前进"
            return
        }

        guessAttempts += 1
        let maxDist = max(abs(point.x - actual.x), abs(point.y - actual.y))
        let isExact = (point == actual)
        if isExact {
            guessExactHits += 1
        } else if maxDist <= 1 {
            guessNearbyHits += 1
        }

        jumpToMove(targetMoveIdx, clearGuessFeedback: false)
        guessFeedbackPoint = actual
        if soundEnabled {
            if record.capturedCount > 0 { SoundEffectPlayer.shared.playCaptureSound() }
            else { SoundEffectPlayer.shared.playStoneSound() }
        }

        let actualCoord = actual.toGTP(boardSize: size)
        let guessCoord = point.toGTP(boardSize: size)
        let pct = Int((Double(guessExactHits) / Double(max(guessAttempts, 1)) * 100.0).rounded())
        if isExact {
            statusBanner = "命中第 \(targetMoveIdx) 手原谱 (\(actualCoord))！累计精确率 \(pct)% (\(guessExactHits)/\(guessAttempts))"
        } else if maxDist <= 1 {
            statusBanner = "很接近！第 \(targetMoveIdx) 手原谱为 \(actualCoord)（你猜 \(guessCoord)），精准 \(guessExactHits)/\(guessAttempts)"
        } else {
            statusBanner = "第 \(targetMoveIdx) 手原谱为 \(actualCoord)（你选 \(guessCoord)），继续猜第 \(targetMoveIdx + 1) 手"
        }
        if targetMoveIdx >= game.history.count {
            isGuessMoveMode = false
        }
    }

    func markClassicGameStudied(_ id: String) {
        studiedClassicGameIDs.insert(id)
        UserDefaults.standard.set(Array(studiedClassicGameIDs), forKey: "MacGo.StudiedClassics")
        syncManager.notifyLocalDataChanged()
    }

    func markLessonCompleted(_ id: String) {
        completedLessonIDs.insert(id)
        UserDefaults.standard.set(Array(completedLessonIDs), forKey: "MacGo.CompletedLessons")
        syncManager.notifyLocalDataChanged()
    }

    func stepBackward(by steps: Int = 1) {
        jumpToMove(displayedMoveIndex - max(1, steps))
    }

    func stepForward(by steps: Int = 1) {
        jumpToMove(displayedMoveIndex + max(1, steps))
    }

    func copyBoardSnapshotToClipboard() {
        if BoardSnapshotExporter.copyBoardImageToClipboard(viewModel: self) {
            statusBanner = "高清局面图已复制到剪贴板，可直接粘贴分享"
        } else {
            errorMessage = "生成局面截图失败"
        }
    }

    func jumpToStart() {
        jumpToMove(0)
    }

    func jumpToEnd() {
        stopAutoPlay()
        jumpToMove(game.history.count)
    }

    var commentedMoveIndices: [Int] {
        var indices: [Int] = []
        if let root = game.rootComment, !root.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            indices.append(0)
        }
        for (idx, record) in game.history.enumerated() {
            if let comment = record.comment, !comment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                indices.append(idx + 1)
            }
        }
        return indices
    }

    func jumpToNextCommentedMove() {
        let targets = commentedMoveIndices
        guard !targets.isEmpty else { return }
        let current = displayedMoveIndex
        let next = targets.first(where: { $0 > current }) ?? targets[0]
        jumpToMove(next)
        statusBanner = next == 0 ? "已定位开局解说" : "已跳转至第 \(next) 手解说"
    }

    /// Cycles through the Top 3 moves with the largest win-rate swings for quick review.
    func jumpToBiggestSwingMove() {
        let total = game.history.count
        guard total >= 2 else { return }
        if winRateHistory.count <= total {
            var rates = Array(repeating: 0.5, count: total + 1)
            var smoothed = 0.5
            for idx in 0...total {
                if let snap = game.snapshot(atMoveIndex: idx) {
                    let eval = snap.board.estimatePosition(komi: game.komi, nextTurn: snap.currentTurn)
                    smoothed = idx == 0 ? eval.blackWinRate : (smoothed * 0.35 + eval.blackWinRate * 0.65)
                    rates[idx] = smoothed
                }
            }
            winRateHistory = rates
        }

        var swings: [(move: Int, delta: Double)] = []
        swings.reserveCapacity(total)
        for i in 1..<min(winRateHistory.count, total + 1) {
            swings.append((i, abs(winRateHistory[i] - winRateHistory[i - 1])))
        }
        swings.sort { $0.delta > $1.delta }
        let topSwings = Array(swings.prefix(3))
        guard !topSwings.isEmpty else { return }

        let rankIdx = criticalMoveRankCursor % topSwings.count
        let picked = topSwings[rankIdx]
        criticalMoveRankCursor = (rankIdx + 1) % topSwings.count

        jumpToMove(picked.move)
        let pct = Int((picked.delta * 100).rounded())
        statusBanner = "第 \(picked.move) 手（第 \(rankIdx + 1) 大关键手 · 胜率波动 \(pct)%）"
    }

    func buildReviewDiagnosis() -> ReviewDiagnosis? {
        let total = game.history.count
        guard total >= 2 else { return nil }
        if winRateHistory.count <= total {
            var rates = Array(repeating: 0.5, count: total + 1)
            var smoothed = 0.5
            for idx in 0...total {
                if let snap = game.snapshot(atMoveIndex: idx) {
                    let eval = snap.board.estimatePosition(komi: game.komi, nextTurn: snap.currentTurn)
                    smoothed = idx == 0 ? eval.blackWinRate : (smoothed * 0.35 + eval.blackWinRate * 0.65)
                    rates[idx] = smoothed
                }
            }
            winRateHistory = rates
        }

        let size = game.boardSize.rawValue
        func makePoint(_ moveIdx: Int, deltaPct: Double, title: String) -> ReviewTurningPoint {
            let rec = game.history[moveIdx - 1]
            let coord: String
            switch rec.move {
            case .play(let p): coord = p.toGTP(boardSize: size)
            case .pass: coord = "虚着"
            case .resign: coord = "认输"
            }
            return ReviewTurningPoint(
                id: moveIdx,
                moveNumber: moveIdx,
                color: rec.color,
                coord: coord,
                deltaPercent: deltaPct,
                title: title
            )
        }

        var blackGain: (idx: Int, val: Double)?
        var blackDrop: (idx: Int, val: Double)?
        var whiteGain: (idx: Int, val: Double)?
        var whiteDrop: (idx: Int, val: Double)?
        var blackBlunders = 0
        var whiteBlunders = 0
        var swingSum = 0.0
        var allSwings: [(idx: Int, deltaPct: Double, absVal: Double)] = []

        for i in 1..<min(winRateHistory.count, total + 1) {
            let d = (winRateHistory[i] - winRateHistory[i - 1]) * 100.0
            let rec = game.history[i - 1]
            let absD = abs(d)
            swingSum += absD
            allSwings.append((i, d, absD))
            if rec.color == .black {
                if d > 0, (blackGain == nil || d > blackGain!.val) { blackGain = (i, d) }
                if d < 0, (blackDrop == nil || d < blackDrop!.val) { blackDrop = (i, d) }
                if d <= -6.0 { blackBlunders += 1 }
            } else {
                let wGain = -d
                if wGain > 0, (whiteGain == nil || wGain > whiteGain!.val) { whiteGain = (i, wGain) }
                if wGain < 0, (whiteDrop == nil || wGain < whiteDrop!.val) { whiteDrop = (i, wGain) }
                if wGain <= -6.0 { whiteBlunders += 1 }
            }
        }

        let avgSwing = allSwings.isEmpty ? 0.0 : (swingSum / Double(allSwings.count))
        allSwings.sort { $0.absVal > $1.absVal }
        let top = allSwings.prefix(5).enumerated().map { rank, item in
            makePoint(item.idx, deltaPct: item.deltaPct, title: "第 \(rank + 1) 转折点")
        }
        let mistakesSorted = allSwings
            .compactMap { item -> (idx: Int, deltaPct: Double, drop: Double)? in
                let rec = game.history[item.idx - 1]
                let moverGain = rec.color == .black ? item.deltaPct : -item.deltaPct
                guard moverGain <= -4.0 else { return nil }
                return (item.idx, item.deltaPct, -moverGain)
            }
            .sorted { $0.drop > $1.drop }
        let mistakeList = mistakesSorted.prefix(8).enumerated().map { rank, item in
            makePoint(item.idx, deltaPct: item.deltaPct, title: "失误 #\(rank + 1)")
        }
        let finalPct = Int(((winRateHistory.last ?? 0.5) * 100.0).rounded())

        return ReviewDiagnosis(
            totalMoves: total,
            finalBlackWinRatePercent: finalPct,
            blackBlunderCount: blackBlunders,
            whiteBlunderCount: whiteBlunders,
            averageSwingPercent: avgSwing,
            blackMaxGain: blackGain.map { makePoint($0.idx, deltaPct: $0.val, title: "黑方最佳涨幅") },
            blackWorstBlunder: blackDrop.map { makePoint($0.idx, deltaPct: $0.val, title: "黑方最大失误") },
            whiteMaxGain: whiteGain.map { makePoint($0.idx, deltaPct: -$0.val, title: "白方最佳反击") },
            whiteWorstBlunder: whiteDrop.map { makePoint($0.idx, deltaPct: -$0.val, title: "白方最大失误") },
            topTurningPoints: top,
            mistakePoints: mistakeList
        )
    }

    func enterVariationExploration() {
        guard isReviewing else { return }
        let idx = displayedMoveIndex
        if savedMainlineGame == nil {
            savedMainlineGame = game
            savedMainlineMoveIndex = idx
            savedMainlineWinRates = winRateHistory
            savedMainlineBlackName = customBlackName
            savedMainlineWhiteName = customWhiteName
            savedMainlineMode = gameMode
        }
        cancelAI()
        stopAutoPlay()
        let stepsToUndo = game.history.count - idx
        if stepsToUndo > 0 {
            _ = game.undo(steps: stepsToUndo)
        }
        reviewMoveIndex = nil
        isGuessMoveMode = false
        guessFeedbackPoint = nil
        gameMode = .humanVsHuman
        statusBanner = "试下分支（自第 \(idx) 手）：可自由双方落子，点击「回到原谱」恢复"
        refreshEvaluation()
        refreshHints()
    }

    func exitVariationExploration() {
        guard let mainline = savedMainlineGame else { return }
        cancelAI()
        stopAutoPlay()
        game = mainline
        winRateHistory = savedMainlineWinRates
        customBlackName = savedMainlineBlackName
        customWhiteName = savedMainlineWhiteName
        gameMode = savedMainlineMode
        let targetMove = min(savedMainlineMoveIndex, game.history.count)
        savedMainlineGame = nil
        savedMainlineWinRates = []
        reviewMoveIndex = targetMove < game.history.count ? targetMove : nil
        statusBanner = "已回到原谱第 \(targetMove) 手"
        refreshEvaluation()
        refreshHints()
    }

    func saveCommentForDisplayedMove(_ comment: String?) {
        game.setComment(comment, atMoveIndex: displayedMoveIndex)
        if !isExploringVariation {
            persistCurrentGame()
        }
        statusBanner = (comment?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
            ? "已清除第 \(displayedMoveIndex) 手批注"
            : "已保存第 \(displayedMoveIndex) 手批注（导出 SGF 将保留）"
    }

    private func clearVariationState() {
        savedMainlineGame = nil
        savedMainlineMoveIndex = 0
        savedMainlineWinRates = []
        savedMainlineBlackName = nil
        savedMainlineWhiteName = nil
        criticalMoveRankCursor = 0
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

    private func autoPlayDelayNanoseconds() -> UInt64 {
        let comment = displayedComment?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if activeAcademyLesson != nil {
            if !comment.isEmpty {
                let baseSeconds = min(5.5, max(1.8, 1.4 + Double(comment.count) / 14.0))
                let scaled = autoPlayFast ? baseSeconds * 0.55 : baseSeconds
                return UInt64(scaled * 1_000_000_000)
            }
            return autoPlayFast ? 450_000_000 : 1_000_000_000
        }
        return autoPlayFast ? 380_000_000 : 850_000_000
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
                let delayNs = self.autoPlayDelayNanoseconds()
                try? await Task.sleep(nanoseconds: delayNs)
                guard !Task.isCancelled, self.isAutoPlaying else { break }
                if self.displayedMoveIndex < self.game.history.count {
                    self.jumpToMove(self.displayedMoveIndex + 1, stopAutoPlayIfActive: false)
                } else {
                    if let lesson = self.activeAcademyLesson {
                        self.markLessonCompleted(lesson.id)
                        self.statusBanner = "本课《\(lesson.title)》演示完成，已标记为已学"
                    }
                    self.stopAutoPlay()
                    break
                }
            }
        }
    }

    func resumeFromReviewedMove() {
        guard isReviewing, let idx = reviewMoveIndex else { return }
        let stepsToUndo = max(0, game.history.count - idx)
        cancelAI()
        stopAutoPlay()
        reviewMoveIndex = nil
        activeAcademyLessonID = nil
        if stepsToUndo > 0 {
            _ = game.undo(steps: stepsToUndo)
        } else {
            game.reopenForPlay()
        }
        if winRateHistory.count > idx + 1 {
            winRateHistory = Array(winRateHistory.prefix(idx + 1))
        }
        statusBanner = "从第 \(idx) 手继续对局（轮到\(game.currentTurn.displayName)）"
        persistCurrentGame()
        refreshEvaluation()
        refreshHints()
        triggerAIMoveIfNeeded()
    }

    func enterScoringMode() {
        cancelAI()
        stopAutoPlay()
        reviewMoveIndex = nil
        activeAcademyLessonID = nil
        game.enterScoring()
        game.autoMarkDeadStones()
        if isLANMatchActive {
            lanManager.send(.enterScoring)
            lanManager.send(.autoMarkDead(points: Array(game.deadStones)))
        }
        statusBanner = "终局点目中（点击棋盘死子可切换）"
        persistCurrentGame()
        refreshEvaluation()
    }

    func toggleDeadStone(at point: BoardPoint) {
        guard case .scoring = game.status else { return }
        game.toggleDeadStone(at: point)
        if isLANMatchActive {
            lanManager.send(.toggleDeadStone(x: point.x, y: point.y))
        }
        persistCurrentGame()
        refreshEvaluation()
    }

    func autoMarkDeadStones() {
        game.autoMarkDeadStones()
        if isLANMatchActive {
            lanManager.send(.autoMarkDead(points: Array(game.deadStones)))
        }
        statusBanner = "已自动标记死子，可继续点击棋盘微调"
        persistCurrentGame()
        refreshEvaluation()
    }

    func clearDeadStones() {
        guard case .scoring = game.status else { return }
        game.setDeadStones([])
        if isLANMatchActive {
            lanManager.send(.autoMarkDead(points: []))
        }
        statusBanner = "已清空全部死子标记，可手动点选或重新自动标记"
        persistCurrentGame()
        refreshEvaluation()
    }

    func reenterScoringMode() {
        guard case .finished = game.status else { return }
        reviewMoveIndex = nil
        let existingDead = game.deadStones
        game.restoreScoring(deadStones: existingDead)
        if existingDead.isEmpty {
            game.autoMarkDeadStones()
        }
        statusBanner = "已重新进入点目（点击棋盘死子可切换）"
        persistCurrentGame()
        refreshEvaluation()
    }

    func finalizeScoring() {
        game.finalizeScoring()
        if isLANMatchActive {
            lanManager.send(.finalizeScoring)
        }
        if case .finished(_, let reason) = game.status {
            statusBanner = reason
        }
        persistCurrentGame()
        refreshEvaluation()
    }

    func resumeFromScoring() {
        game.resumeFromScoring()
        if isLANMatchActive {
            lanManager.send(.resumeFromScoring)
        }
        statusBanner = "继续对局"
        persistCurrentGame()
        refreshEvaluation()
        triggerAIMoveIfNeeded()
    }

    // MARK: - LAN Multiplayer

    func startLANMatchAsHost() {
        guard lanManager.state.isConnected else { return }
        let (resolvedHostColor, wasRandom) = lanHostColorChoice.resolveColor()
        lanHostPreferredColor = resolvedHostColor
        startLocalLANBoard(
            boardSize: lanHostPreferredBoardSize,
            localColor: resolvedHostColor,
            komi: 7.5
        )
        if wasRandom {
            statusBanner = "随机分配先手：你执\(resolvedHostColor.displayName) vs \(lanManager.peerName)"
        }
        lanManager.send(
            .gameStart(
                boardSize: lanHostPreferredBoardSize.rawValue,
                komi: 7.5,
                hostColor: resolvedHostColor.rawValue,
                hostName: lanManager.localDeviceName
            )
        )
        showLANLobbySheet = false
    }

    func disconnectLANMatch() {
        lanManager.disconnect(notify: false)
        statusBanner = "已断开内网联机"
    }

    private func startLocalLANBoard(boardSize: BoardSize, localColor: StoneColor, komi: Double) {
        cancelAI()
        stopAutoPlay()
        puzzleDemoTask?.cancel()
        clearVariationState()
        activeAcademyLessonID = nil
        activePuzzle = nil
        puzzleStatus = .none
        puzzleHintPoint = nil
        pendingConfirmPoint = nil
        self.reviewMoveIndex = nil
        self.isShowingHome = false
        currentGameID = UUID()
        gameMode = .humanVsHuman
        lanLocalColor = localColor
        humanColor = localColor
        customBlackName = localColor == .black ? lanManager.localDeviceName : lanManager.peerName
        customWhiteName = localColor == .white ? lanManager.localDeviceName : lanManager.peerName
        isPhotoRecord = false
        currentPhotoFilename = nil
        currentPhotoQuad = nil
        game = GoGame(boardSize: boardSize, komi: komi)
        winRateHistory = [0.5]
        blackClock = PlayerClockState(preset: selectedTimeControl)
        whiteClock = PlayerClockState(preset: selectedTimeControl)
        blackElapsedSeconds = 0
        whiteElapsedSeconds = 0
        errorMessage = nil
        statusBanner = localColor == .black
            ? "内网联机已开始：你执黑先行 vs \(lanManager.peerName)"
            : "内网联机已开始：你执白后行，等待 \(lanManager.peerName) 落子"
        refreshEvaluation()
        refreshHints()
    }

    private func configureLANCallbacks() {
        lanManager.onPeerConnected = { [weak self] _ in
            guard let self else { return }
            if self.lanManager.role == .host {
                self.startLANMatchAsHost()
            } else {
                self.showLANLobbySheet = false
                self.statusBanner = "已连接房主 \(self.lanManager.peerName)，等待同步开局..."
            }
        }

        lanManager.onDisconnected = { [weak self] reason in
            guard let self else { return }
            self.statusBanner = reason ?? "已断开内网联机"
        }

        lanManager.onPacketReceived = { [weak self] packet in
            self?.handleRemoteLANPacket(packet)
        }
    }

    private func handleRemoteLANPacket(_ packet: LANPacket) {
        switch packet {
        case .hello(let name):
            customBlackName = lanLocalColor == .black ? lanManager.localDeviceName : name
            customWhiteName = lanLocalColor == .white ? lanManager.localDeviceName : name

        case .gameStart(let sizeRaw, let komi, let hostColorRaw, let hostName):
            let bSize = BoardSize(rawValue: sizeRaw) ?? .standard
            let hostColor = StoneColor(rawValue: hostColorRaw) ?? .black
            let myColor = hostColor.opposite
            lanManager.updatePeerName(hostName)
            startLocalLANBoard(boardSize: bSize, localColor: myColor, komi: komi)

        case .play(let x, let y, let colorRaw):
            guard let remoteColor = StoneColor(rawValue: colorRaw),
                  remoteColor == game.currentTurn else { return }
            let pt = BoardPoint(x: x, y: y)
            if (try? game.play(move: .play(pt))) != nil {
                reviewMoveIndex = nil
                pendingConfirmPoint = nil
                if soundEnabled {
                    let captured = game.history.last?.capturedCount ?? 0
                    if captured > 0 { SoundEffectPlayer.shared.playCaptureSound() }
                    else { SoundEffectPlayer.shared.playStoneSound() }
                }
                statusBanner = isHumanTurn ? "轮到你落子" : "等待对方落子"
                persistCurrentGame()
                recordCurrentWinRate()
                refreshEvaluation()
                refreshHints()
            }

        case .pass(let colorRaw):
            guard let remoteColor = StoneColor(rawValue: colorRaw),
                  remoteColor == game.currentTurn else { return }
            try? game.play(move: .pass)
            reviewMoveIndex = nil
            if case .scoring = game.status {
                statusBanner = "双方连续虚着，进入终局点目"
            } else {
                statusBanner = "\(remoteColor.displayName)虚着，轮到你行动"
            }
            persistCurrentGame()
            recordCurrentWinRate()
            refreshEvaluation()
            refreshHints()

        case .resign(let colorRaw):
            guard case .playing = game.status else { return }
            cancelAI()
            reviewMoveIndex = nil
            let resigningColor = StoneColor(rawValue: colorRaw) ?? lanLocalColor.opposite
            try? game.resign(by: resigningColor)
            if case .finished(_, let reason) = game.status {
                statusBanner = reason
            }
            persistCurrentGame()

        case .undo(let steps):
            _ = game.undo(steps: max(1, steps))
            reviewMoveIndex = nil
            pendingConfirmPoint = nil
            if winRateHistory.count > game.history.count + 1 {
                winRateHistory = Array(winRateHistory.prefix(game.history.count + 1))
            }
            statusBanner = "对方撤回了一手"
            persistCurrentGame()
            refreshEvaluation()
            refreshHints()

        case .enterScoring:
            cancelAI()
            stopAutoPlay()
            reviewMoveIndex = nil
            game.enterScoring()
            statusBanner = "进入终局点目（点击死子可协同调整）"

        case .autoMarkDead(let points):
            if case .scoring = game.status {
                game.setDeadStones(Set(points))
            }

        case .toggleDeadStone(let x, let y):
            if case .scoring = game.status {
                game.toggleDeadStone(at: BoardPoint(x: x, y: y))
            }

        case .resumeFromScoring:
            game.resumeFromScoring()
            statusBanner = "对方请求继续对局"

        case .finalizeScoring:
            game.finalizeScoring()
            if case .finished(_, let reason) = game.status {
                statusBanner = reason
            }
            persistCurrentGame()

        case .ping:
            break
        }
    }

    func importSGF(from url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer {
            if accessed { url.stopAccessingSecurityScopedResource() }
        }
        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            importSGFContent(content)
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    func importSGFContent(_ content: String) {
        do {
            let parsed = try SGFParser.parseWithMetadata(content)
            cancelAI()
            stopAutoPlay()
            self.currentGameID = UUID()
            self.reviewMoveIndex = nil
            self.activeAcademyLessonID = nil
            clearVariationState()
            self.customBlackName = parsed.formattedBlackName
            self.customWhiteName = parsed.formattedWhiteName
            self.isPhotoRecord = parsed.eventName == "拍照数子" || parsed.eventName == "拍照续下"
            self.currentPhotoFilename = nil
            self.currentPhotoQuad = nil
            self.game = parsed.game
            self.isShowingHome = false
            self.errorMessage = nil
            var metaParts: [String] = ["共 \(parsed.game.history.count) 手"]
            if let event = parsed.eventName { metaParts.append(event) }
            if let date = parsed.dateText { metaParts.append(date) }
            if let res = parsed.resultText { metaParts.append("结果 \(res)") }
            self.statusBanner = "已导入棋谱（\(metaParts.joined(separator: " · "))）"
            persistCurrentGame()
            computeFullWinRateCurve()
            refreshEvaluation()
            refreshHints()
            triggerAIMoveIfNeeded()
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    #if os(macOS)
    func importSGF() {
        let panel = NSOpenPanel()
        panel.title = "导入 SGF 棋谱"
        panel.allowedContentTypes = [UTType(filenameExtension: "sgf") ?? .plainText]
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        importSGF(from: url)
    }
    #else
    func importSGF() {
        showSGFImporter = true
    }
    #endif

    func loadSavedGame(_ record: SavedGameRecord) {
        do {
            let parsed = try SGFParser.parseWithMetadata(record.sgf)
            cancelAI()
            stopAutoPlay()
            self.activeAcademyLessonID = nil
            self.activePuzzle = nil
            self.puzzleStatus = .none
            self.puzzleHintPoint = nil
            self.isGuessMoveMode = false
            self.guessFeedbackPoint = nil
            self.currentGameID = record.id
            self.humanColor = record.humanColor
            self.isPhotoRecord = record.isPhotoRecord
            self.currentPhotoFilename = record.photoFilename
            self.currentPhotoQuad = record.photoQuad
            if let modeRaw = record.gameModeRaw {
                self.gameMode = modeRaw == "humanVsHuman" ? .humanVsHuman : .humanVsAI
            } else if record.isPhotoRecord || record.opponentName.contains("本地") || record.opponentName.contains("拍照") || record.opponentName.contains("联机") {
                self.gameMode = .humanVsHuman
            } else {
                self.gameMode = .humanVsAI
            }
            clearVariationState()
            self.customBlackName = record.blackName ?? parsed.formattedBlackName
            self.customWhiteName = record.whiteName ?? parsed.formattedWhiteName

            var restoredGame = parsed.game
            let deadSet = Set(record.deadStones.isEmpty ? parsed.markedDeadStones : record.deadStones)
            if record.isScoring || record.resultText == "点目中" {
                restoredGame.restoreScoring(deadStones: deadSet)
                self.game = restoredGame
                self.isShowingHome = false
                self.reviewMoveIndex = nil
                self.errorMessage = nil
                self.statusBanner = record.isPhotoRecord
                    ? "已载入拍照数子记录（可点击调整死子）"
                    : "已载入点目对局（可点击调整死子）"
            } else if record.resultText != "进行中" {
                let winner: StoneColor
                if record.resultText.contains("白") || record.resultText.contains("W+") {
                    winner = .white
                } else {
                    winner = .black
                }
                restoredGame.restoreFinished(winner: winner, reason: record.resultText, deadStones: deadSet)
                self.game = restoredGame
                self.isShowingHome = false
                self.reviewMoveIndex = restoredGame.history.isEmpty ? nil : restoredGame.history.count
                self.errorMessage = nil
                self.statusBanner = record.isPhotoRecord
                    ? "已载入拍照数子记录（\(record.resultText)）"
                    : "已载入历史对局（共 \(restoredGame.history.count) 手 · \(record.resultText)）"
            } else {
                self.game = restoredGame
                self.isShowingHome = false
                self.reviewMoveIndex = nil
                self.errorMessage = nil
                self.statusBanner = record.isPhotoRecord
                    ? "已载入拍照续下棋局，轮到\(restoredGame.currentTurn.displayName)落子"
                    : "继续对局（共 \(restoredGame.history.count) 手，轮到\(restoredGame.currentTurn.displayName)）"
            }
            computeFullWinRateCurve()
            refreshEvaluation()
            refreshHints()
            if record.resultText == "进行中" && !record.isScoring {
                triggerAIMoveIfNeeded()
            }
        } catch {
            self.errorMessage = "载入历史对局失败：\(error.localizedDescription)"
        }
    }

    func loadClassicGame(_ classic: ClassicGame, startAtMove: Int) {
        do {
            let parsed = try SGFParser.parseWithMetadata(classic.sgf)
            cancelAI()
            stopAutoPlay()
            clearVariationState()
            self.activePuzzle = nil
            self.puzzleStatus = .none
            self.puzzleHintPoint = nil
            self.isGuessMoveMode = false
            self.guessFeedbackPoint = nil
            markClassicGameStudied(classic.id)
            self.currentGameID = UUID()
            self.gameMode = .humanVsHuman
            self.customBlackName = parsed.blackName
            self.customWhiteName = parsed.whiteName
            self.isPhotoRecord = false
            self.currentPhotoFilename = nil
            self.game = parsed.game
            self.isShowingHome = false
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

    var activeAcademyLesson: AcademyLesson? {
        guard let activeAcademyLessonID else { return nil }
        return GoAcademyLibrary.lessons.first(where: { $0.id == activeAcademyLessonID })
    }

    func adjacentAcademyDemoLesson(offset: Int) -> AcademyLesson? {
        guard let current = activeAcademyLesson else { return nil }
        let curriculumDemos = GoAcademyLibrary.curriculumLessons.filter { $0.demoSGF != nil }
        if let idx = curriculumDemos.firstIndex(where: { $0.id == current.id }) {
            let targetIdx = idx + offset
            guard curriculumDemos.indices.contains(targetIdx) else { return nil }
            return curriculumDemos[targetIdx]
        }
        let demos = GoAcademyLibrary.lessons.filter { $0.category == current.category && $0.demoSGF != nil }
        guard let idx = demos.firstIndex(where: { $0.id == current.id }) else { return nil }
        let targetIdx = idx + offset
        guard demos.indices.contains(targetIdx) else { return nil }
        return demos[targetIdx]
    }

    var activeAcademyLessonProgress: (index: Int, total: Int)? {
        guard let current = activeAcademyLesson else { return nil }
        let curriculumDemos = GoAcademyLibrary.curriculumLessons.filter { $0.demoSGF != nil }
        if let idx = curriculumDemos.firstIndex(where: { $0.id == current.id }) {
            return (idx + 1, curriculumDemos.count)
        }
        let demos = GoAcademyLibrary.lessons.filter { $0.category == current.category && $0.demoSGF != nil }
        if let idx = demos.firstIndex(where: { $0.id == current.id }) {
            return (idx + 1, demos.count)
        }
        return nil
    }

    func stepAcademyDemo(offset: Int) {
        if offset > 0, let current = activeAcademyLesson {
            markLessonCompleted(current.id)
        }
        guard let target = adjacentAcademyDemoLesson(offset: offset), let sgf = target.demoSGF else { return }
        loadAcademyDemo(
            title: target.title,
            sgf: sgf,
            startAtMove: target.demoStartMove ?? 0,
            lessonID: target.id
        )
    }

    func exitAcademyDemo() {
        stopAutoPlay()
        activeAcademyLessonID = nil
        statusBanner = "已退出课程演示，可继续自由复盘或开新对局"
    }

    func replayAcademyDemo() {
        stopAutoPlay()
        jumpToMove(0)
        startAutoPlay()
    }

    func loadAcademyDemo(title: String, sgf: String, startAtMove: Int, lessonID: String? = nil) {
        do {
            let parsed = try SGFParser.parseWithMetadata(sgf)
            cancelAI()
            stopAutoPlay()
            clearVariationState()
            self.activePuzzle = nil
            self.puzzleStatus = .none
            self.puzzleHintPoint = nil
            self.pendingConfirmPoint = nil
            self.activeAcademyLessonID = lessonID
            self.currentGameID = UUID()
            self.gameMode = .humanVsHuman
            self.customBlackName = parsed.blackName ?? "黑方示例"
            self.customWhiteName = parsed.whiteName ?? "白方示例"
            self.isPhotoRecord = false
            self.currentPhotoFilename = nil
            self.game = parsed.game
            self.isShowingHome = false
            self.winRateHistory = [0.5]
            self.showMoveNumbers = true
            self.reviewMoveIndex = parsed.game.history.isEmpty ? nil : 0
            self.errorMessage = nil
            self.statusBanner = "正在演示：《\(title)》（共 \(parsed.game.history.count) 手，可随时暂停或点击棋盘试下）"
            refreshEvaluation()
            refreshHints()
            if !parsed.game.history.isEmpty {
                startAutoPlay()
            }
        } catch {
            self.errorMessage = "载入教学示例失败：\(error.localizedDescription)"
        }
    }

    // MARK: - Tsumego Puzzle Mode

    func openHistory(filter: HistoryRecordFilter = .all) {
        historyInitialFilter = filter
        showHistorySheet = true
    }

    func savePhotoRecognitionRecord(
        recordID: UUID,
        board: GoBoard,
        size: BoardSize,
        komi: Double,
        nextTurn: StoneColor,
        photoJPEGData: Data? = nil,
        photoQuad: BoardQuad? = nil
    ) {
        let existingFilename = historyStore.records.first(where: { $0.id == recordID })?.photoFilename
        let resolvedFilename = photoJPEGData.flatMap { historyStore.savePhotoData($0, for: recordID) } ?? existingFilename

        var snapshotGame = GoGame(boardSize: size, komi: komi)
        snapshotGame.loadSetupBoard(board, nextTurn: nextTurn)
        snapshotGame.enterScoring()
        let smart = board.smartPhotoScoreSummary(komi: komi, nextTurn: nextTurn)
        snapshotGame.setDeadStones(smart.deadStones)

        historyStore.saveOrUpdate(
            id: recordID,
            game: snapshotGame,
            humanColor: nextTurn,
            opponentName: "拍照数子",
            blackName: "拍照棋局·黑",
            whiteName: "拍照棋局·白",
            isPhotoRecord: true,
            photoFilename: resolvedFilename,
            photoQuad: photoQuad,
            gameModeRaw: "humanVsHuman",
            overrideScoreSummary: smart.isAIEstimated ? smart.summary : nil
        )
    }

    var activeScoringDisplay: (summary: ScoreSummary, isAIEstimated: Bool) {
        if isPhotoRecord {
            let smart = game.board.smartPhotoScoreSummary(
                komi: game.komi,
                nextTurn: game.currentTurn,
                manualDeadStones: game.deadStones
            )
            return (smart.summary, smart.isAIEstimated)
        }
        return (game.currentScoreSummary(), false)
    }

    static func kataGoDifficultySummary(for difficulty: AIDifficulty) -> String {
        GTPEngine.kataGoDifficultySummary(for: difficulty)
    }

    var isUsingKataGo: Bool {
        #if os(macOS)
        return useGTPEngine && URL(fileURLWithPath: gtpExecutablePath).lastPathComponent.lowercased().contains("katago")
        #else
        return useGTPEngine
        #endif
    }

    var isKataGoAvailable: Bool {
        #if os(macOS)
        return FileManager.default.isExecutableFile(atPath: gtpExecutablePath)
        #elseif os(iOS) && canImport(KataGoBridge)
        return EmbeddedKataGoEngine.isAvailable || remoteGTPClient.resolvedEndpoint(manualHost: remoteGTPHost) != nil
        #else
        return remoteGTPClient.resolvedEndpoint(manualHost: remoteGTPHost) != nil
        #endif
    }

    private func resolvedGTPArguments() -> [String] {
        let base = gtpArguments
            .split(separator: " ")
            .map(String.init)
        return GTPEngine.resolvedArguments(
            baseArguments: base,
            executablePath: gtpExecutablePath,
            difficulty: aiDifficulty
        )
    }

    private func makeConfiguredGTPEngine() -> GTPEngine? {
        #if os(macOS)
        guard useGTPEngine, FileManager.default.isExecutableFile(atPath: gtpExecutablePath) else { return nil }
        return GTPEngine(executablePath: gtpExecutablePath, arguments: resolvedGTPArguments())
        #else
        return nil
        #endif
    }

    private func analyzePhotoPositionIfAvailable(for simGame: GoGame, maxMoves: Int) async -> GTPPhotoAnalysisResult? {
        #if os(macOS)
        guard let gtp = makeConfiguredGTPEngine() else { return nil }
        return try? await gtp.analyzeAndContinue(for: simGame, maxMoves: maxMoves)
        #elseif os(iOS) && canImport(KataGoBridge)
        guard EmbeddedKataGoEngine.isAvailable else { return nil }
        return try? await EmbeddedKataGoEngine(difficulty: aiDifficulty).analyzeAndContinue(for: simGame, maxMoves: maxMoves)
        #else
        return nil
        #endif
    }

    func refreshGTPPhotoScoreIfEnabled() {
        guard isPhotoRecord else {
            gtpPhotoScoreText = nil
            return
        }
        #if os(macOS)
        guard makeConfiguredGTPEngine() != nil else {
            gtpPhotoScoreText = nil
            return
        }
        #elseif os(iOS) && canImport(KataGoBridge)
        guard EmbeddedKataGoEngine.isAvailable else {
            gtpPhotoScoreText = nil
            return
        }
        #else
        gtpPhotoScoreText = nil
        return
        #endif

        var simGame = GoGame(boardSize: game.boardSize, komi: game.komi)
        simGame.loadSetupBoard(game.board, nextTurn: game.currentTurn)
        Task { [weak self] in
            guard let self else { return }
            guard let res = await self.analyzePhotoPositionIfAvailable(for: simGame, maxMoves: 0) else { return }
            await MainActor.run {
                self.gtpPhotoScoreText = res.scoreText
                if case .scoring = self.game.status {
                    self.game.setDeadStones(res.deadStones)
                }
                self.persistCurrentGame()
            }
        }
    }

    func setScoringTurn(_ turn: StoneColor) {
        continuationTask?.cancel()
        photoContinuationSteps = []
        isGeneratingContinuation = false
        gtpPhotoScoreText = nil
        game.setTurn(turn)
        humanColor = turn
        refreshEvaluation()
        refreshGTPPhotoScoreIfEnabled()
        persistCurrentGame()
    }

    func generatePhotoContinuation(maxMoves: Int = 10) {
        continuationTask?.cancel()
        let baseBoard = game.board
        let startTurn = game.currentTurn
        let boardSize = game.boardSize
        let komi = game.komi
        let limit = max(1, min(10, maxMoves))

        isGeneratingContinuation = true
        photoContinuationSteps = []

        continuationTask = Task { [weak self] in
            guard let self else { return }
            var simGame = GoGame(boardSize: boardSize, komi: komi)
            simGame.loadSetupBoard(baseBoard, nextTurn: startTurn)
            var steps: [PhotoContinuationStep] = []
            var gtpScore: String?
            var gtpDead: Set<BoardPoint>?

            if let gtpResult = await self.analyzePhotoPositionIfAvailable(for: simGame, maxMoves: limit) {
                gtpScore = gtpResult.scoreText
                if !gtpResult.deadStones.isEmpty { gtpDead = gtpResult.deadStones }
                for (idx, item) in gtpResult.continuation.enumerated() {
                    if Task.isCancelled { return }
                    do {
                        try simGame.play(move: item.move)
                    } catch {
                        break
                    }
                    let label: String
                    switch item.move {
                    case .play(let pt): label = pt.toGTP(boardSize: boardSize.rawValue)
                    case .pass: label = "虚着"
                    case .resign: label = "认输"
                    }
                    let eval = simGame.board.estimatePosition(komi: komi, nextTurn: simGame.currentTurn, simulations: 24)
                    steps.append(PhotoContinuationStep(
                        stepNumber: idx + 1,
                        color: item.color,
                        move: item.move,
                        coordLabel: label,
                        leadText: gtpScore ?? eval.leadDescription
                    ))
                }
            } else {
                let engine = MCTSGoEngine(difficulty: .intermediate, style: .balanced)
                for stepIdx in 1...limit {
                    if Task.isCancelled { return }
                    let turn = simGame.currentTurn
                    let move = (try? await engine.generateMove(for: simGame, color: turn)) ?? .pass
                    if Task.isCancelled { return }
                    do {
                        try simGame.play(move: move)
                    } catch {
                        break
                    }
                    let label: String
                    switch move {
                    case .play(let pt):
                        label = pt.toGTP(boardSize: boardSize.rawValue)
                    case .pass:
                        label = "虚着"
                    case .resign:
                        label = "认输"
                    }
                    if case .resign = move { break }

                    let eval = simGame.board.estimatePosition(komi: komi, nextTurn: simGame.currentTurn, simulations: 24)
                    steps.append(PhotoContinuationStep(
                        stepNumber: stepIdx,
                        color: turn,
                        move: move,
                        coordLabel: label,
                        leadText: eval.leadDescription
                    ))
                    if case .finished = simGame.status { break }
                    if simGame.consecutivePasses >= 2 { break }
                    if case .pass = move, stepIdx > 1 { break }
                }
            }

            await MainActor.run {
                guard !Task.isCancelled else { return }
                if let gtpScore { self.gtpPhotoScoreText = gtpScore }
                if let gtpDead, case .scoring = self.game.status { self.game.setDeadStones(gtpDead) }
                self.photoContinuationSteps = steps
                self.isGeneratingContinuation = false
                if let last = steps.last {
                    let prefix = gtpScore != nil ? "KataGo" : "AI"
                    self.statusBanner = "\(prefix) 已推演最佳续下 \(steps.count) 手（\(last.leadText)）"
                } else {
                    self.statusBanner = "当前局面已基本定型，双方均可收官结束"
                }
            }
        }
    }

    func previewPhotoContinuation() {
        guard !photoContinuationSteps.isEmpty else { return }
        let baseBoard = game.initialSetupBoard ?? game.board
        let startTurn = photoContinuationSteps.first?.color ?? game.currentTurn
        var previewGame = GoGame(boardSize: game.boardSize, komi: game.komi)
        previewGame.loadSetupBoard(baseBoard, nextTurn: startTurn)
        for step in photoContinuationSteps {
            try? previewGame.play(move: step.move)
        }
        self.game = previewGame
        self.showMoveNumbers = true
        self.reviewMoveIndex = previewGame.history.isEmpty ? nil : 1
        self.statusBanner = "已上盘 AI 推荐续下（共 \(previewGame.history.count) 手，可用 < > 逐步查看）"
        computeFullWinRateCurve()
        refreshEvaluation()
    }

    func loadPhotoBoard(
        _ setupBoard: GoBoard,
        size: BoardSize,
        komi: Double,
        nextTurn: StoneColor,
        enterScoringImmediately: Bool,
        photoJPEGData: Data? = nil,
        photoQuad: BoardQuad? = nil,
        recordID: UUID = UUID()
    ) {
        persistCurrentGame()
        cancelAI()
        stopAutoPlay()
        clearVariationState()
        activeAcademyLessonID = nil
        activePuzzle = nil
        puzzleStepIndex = 0
        puzzleStatus = .none
        puzzleHintPoint = nil
        pendingConfirmPoint = nil
        let targetID = recordID
        currentGameID = targetID
        reviewMoveIndex = nil
        gameMode = .humanVsHuman
        humanColor = nextTurn
        isPhotoRecord = true
        continuationTask?.cancel()
        photoContinuationSteps = []
        isGeneratingContinuation = false
        gtpPhotoScoreText = nil
        let existingRecord = historyStore.records.first(where: { $0.id == targetID })
        let existingFilename = existingRecord?.photoFilename
        currentPhotoFilename = photoJPEGData.flatMap { historyStore.savePhotoData($0, for: targetID) } ?? existingFilename
        currentPhotoQuad = photoQuad ?? existingRecord?.photoQuad
        customBlackName = "拍照棋局·黑"
        customWhiteName = "拍照棋局·白"

        var newGame = GoGame(boardSize: size, komi: komi)
        newGame.loadSetupBoard(setupBoard, nextTurn: nextTurn)
        if enterScoringImmediately {
            newGame.enterScoring()
            newGame.autoMarkDeadStones()
        }
        self.game = newGame
        self.isShowingHome = false
        self.errorMessage = nil
        self.statusBanner = enterScoringImmediately
            ? "拍照数子完成并已保存记录（可点击调整死子）"
            : "已加载拍照棋局并保存记录，可继续对弈"
        persistCurrentGame()
        computeFullWinRateCurve()
        refreshEvaluation()
        refreshHints()
        if enterScoringImmediately {
            refreshGTPPhotoScoreIfEnabled()
        }
    }

    func reRecognizeCurrentPhotoRecord() {
        guard let photoURL = currentPhotoURL,
              let src = CGImageSourceCreateWithURL(photoURL as CFURL, nil),
              let cgImage = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
            errorMessage = "未找到可重新识别的原始棋盘照片"
            return
        }
        let quad: BoardQuad
        let board: GoBoard
        if let savedQuad = currentPhotoQuad {
            quad = savedQuad
            board = BoardPhotoRecognizer.recognize(cgImage: cgImage, quad: savedQuad, boardSize: game.boardSize)
        } else {
            let detected = BoardPhotoRecognizer.autoDetectAndRecognize(cgImage: cgImage, preferredBoardSize: game.boardSize)
            quad = detected.quad
            board = detected.board
        }
        loadPhotoBoard(
            board,
            size: game.boardSize,
            komi: game.komi,
            nextTurn: game.currentTurn,
            enterScoringImmediately: true,
            photoJPEGData: nil,
            photoQuad: quad,
            recordID: currentGameID
        )
        statusBanner = "已重新识别棋盘并更新数子结果"
    }

    func openPhotoCornerAdjustmentForCurrentRecord() {
        guard let photoURL = currentPhotoURL else {
            errorMessage = "未找到可调整角点的原始棋盘照片"
            return
        }
        pendingPhotoReRecognize = PhotoReRecognizeContext(
            recordID: currentGameID,
            photoURL: photoURL,
            boardSize: game.boardSize,
            quad: currentPhotoQuad ?? .defaultCentered,
            komi: game.komi,
            nextTurn: game.currentTurn
        )
        showPhotoBoardSheet = true
    }

    func startPuzzle(_ puzzle: TsumegoPuzzle) {
        cancelAI()
        stopAutoPlay()
        puzzleDemoTask?.cancel()
        clearVariationState()
        self.activePuzzle = puzzle
        self.activeAcademyLessonID = nil
        self.puzzleStepIndex = 0
        self.puzzleStatus = .solving
        self.puzzleHintPoint = nil
        self.puzzleWrongPoint = nil
        self.puzzleWalkthroughNote = nil
        self.puzzleActiveSummary = nil
        self.puzzleWalkthroughSteps = []
        self.pendingConfirmPoint = nil
        self.isGuessMoveMode = false
        self.guessFeedbackPoint = nil
        self.gameMode = .humanVsHuman
        self.customBlackName = "黑先（挑战者）"
        self.customWhiteName = "白方（题面）"
        self.isPhotoRecord = false
        self.currentPhotoFilename = nil
        self.currentPhotoQuad = nil
        self.continuationTask?.cancel()
        self.photoContinuationSteps = []
        self.isGeneratingContinuation = false
        self.gtpPhotoScoreText = nil
        self.game = puzzle.initialGame()
        self.puzzleHadMistakeThisAttempt = false
        self.isShowingHome = false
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
        puzzleDemoTask?.cancel()
        activePuzzle = nil
        puzzleStepIndex = 0
        puzzleStatus = .none
        puzzleHintPoint = nil
        puzzleWrongPoint = nil
        puzzleWalkthroughNote = nil
        puzzleActiveSummary = nil
        puzzleWalkthroughSteps = []
        startNewGame(size: .standard, humanColor: .black, difficulty: aiDifficulty, style: aiStyle)
    }

    func revealPuzzleHint() {
        guard let puzzle = activePuzzle,
              puzzleStatus == .solving,
              puzzleStepIndex < puzzle.solutionMoves.count else { return }
        let hintPt = puzzle.solutionMoves[puzzleStepIndex]
        puzzleHintPoint = hintPt
        statusBanner = "正解提示：可考虑落子 \(hintPt.toGTP(boardSize: game.boardSize.rawValue))（见橙色★）"
    }

    func selectWalkthroughStep(_ step: PuzzleWalkthroughStep) {
        puzzleDemoTask?.cancel()
        jumpToMove(step.moveNumber)
        puzzleWalkthroughNote = "第 \(step.moveNumber) 手（\(step.color.displayName) \(step.coord)）：\(step.explanation)"
        statusBanner = puzzleWalkthroughNote
    }

    /// Plays through `solutionMoves + followupMoves` step-by-step with move-by-move explanations (also navigable via step chips or ReplayBar).
    func demonstratePuzzleSolution() {
        guard let puzzle = activePuzzle else { return }
        puzzleDemoTask?.cancel()
        puzzleWrongPoint = nil
        puzzleHintPoint = puzzle.solutionMoves.first
        errorMessage = nil
        game = puzzle.initialGame()
        let whyWorks = puzzle.readableWhySolutionWorks
        let whyFail = puzzle.readableWhyOthersFail
        game.setComment("【本题原理】\(whyWorks)", atMoveIndex: 0)
        reviewMoveIndex = nil
        puzzleStepIndex = 0
        puzzleStatus = .demonstrating("正解完整过程演练（共 \(puzzle.fullDemoMoves.count) 手，可点下方步数逐手对照）")

        let demoMoves = puzzle.fullDemoMoves
        let notes = puzzle.readableStepExplanations
        var steps: [PuzzleWalkthroughStep] = []
        var turn: StoneColor = .black
        for (idx, pt) in demoMoves.enumerated() {
            let coord = pt.toGTP(boardSize: 9)
            let note = idx < notes.count ? notes[idx] : "第 \(idx + 1) 手（\(turn.displayName) \(coord)）"
            steps.append(PuzzleWalkthroughStep(id: idx + 1, moveNumber: idx + 1, color: turn, coord: coord, explanation: note))
            turn = turn.opposite
        }
        puzzleWalkthroughSteps = steps
        puzzleWalkthroughNote = "准备演练正解过程（共 \(demoMoves.count) 手）..."
        puzzleActiveSummary = "✅ 为什么下这里有效：\n\(whyWorks)\n\n❌ 为什么别处不行：\n\(whyFail)"
        statusBanner = "正在演练完整正解过程：\(puzzle.title)"

        puzzleDemoTask = Task { [weak self] in
            for (idx, pt) in demoMoves.enumerated() {
                try? await Task.sleep(nanoseconds: idx == 0 ? 400_000_000 : 1_050_000_000)
                guard let self, !Task.isCancelled, self.activePuzzle?.id == puzzle.id else { return }
                let turnLabel = self.game.currentTurn.displayName
                try? self.game.play(move: .play(pt))
                let coord = pt.toGTP(boardSize: self.game.boardSize.rawValue)
                let note = idx < notes.count ? notes[idx] : "第 \(idx + 1) 手（\(turnLabel) \(coord)）"
                self.game.setComment(note, atMoveIndex: self.game.history.count)
                self.puzzleWalkthroughNote = "第 \(idx + 1)/\(demoMoves.count) 手（\(turnLabel) \(coord)）：\(note)"
                self.statusBanner = self.puzzleWalkthroughNote
                if self.soundEnabled {
                    let captured = self.game.history.last?.capturedCount ?? 0
                    if captured > 0 { SoundEffectPlayer.shared.playCaptureSound() }
                    else { SoundEffectPlayer.shared.playStoneSound() }
                }
            }
            guard let self, !Task.isCancelled, self.activePuzzle?.id == puzzle.id else { return }
            self.statusBanner = "正解演练完成：可点击步骤标签回头对照每一步，或点「重试」亲自挑战"
        }
    }

    /// Plays a common wrong move and the opponent's immediate refutation on the board so the learner sees why it fails.
    func demonstrateWrongBranch(_ branch: PuzzleWrongBranch) {
        guard let puzzle = activePuzzle else { return }
        let readable = PuzzleWrongBranch(
            wrongMove: branch.wrongMove,
            label: TsumegoPuzzle.formatReadableCoordinates(branch.label),
            refutationMoves: branch.refutationMoves,
            explanation: TsumegoPuzzle.formatReadableCoordinates(branch.explanation)
        )
        puzzleDemoTask?.cancel()
        puzzleWrongPoint = readable.wrongMove
        puzzleHintPoint = puzzle.solutionMoves.first
        errorMessage = nil
        game = puzzle.initialGame()
        reviewMoveIndex = nil
        puzzleStepIndex = 0
        puzzleStatus = .demonstrating("错解反击对照：\(readable.label)")
        let solCoord = puzzle.solutionMoves.first?.toGTP(boardSize: 9) ?? ""
        puzzleActiveSummary = "❌ 为什么不能下在这里：\n\(readable.explanation)\n\n✅ 对比正解（橙色★ \(solCoord)）：\n\(puzzle.readableWhySolutionWorks)"

        let wrongCoord = readable.wrongMove.toGTP(boardSize: 9)
        var steps: [PuzzleWalkthroughStep] = [
            PuzzleWalkthroughStep(id: 1, moveNumber: 1, color: .black, coord: wrongCoord, explanation: "误着：黑先错走 \(wrongCoord)（\(readable.label)）")
        ]
        var refTurn: StoneColor = .white
        for (idx, pt) in readable.refutationMoves.enumerated() {
            let coord = pt.toGTP(boardSize: 9)
            let exp = idx == 0 ? "白方反击要点：\(readable.explanation)" : "\(refTurn.displayName)紧跟在 \(coord) 扩大战果"
            steps.append(PuzzleWalkthroughStep(id: idx + 2, moveNumber: idx + 2, color: refTurn, coord: coord, explanation: exp))
            refTurn = refTurn.opposite
        }
        puzzleWalkthroughSteps = steps
        puzzleWalkthroughNote = "演练误区「\(readable.label)」：黑先错走 \(wrongCoord)..."
        statusBanner = puzzleWalkthroughNote

        puzzleDemoTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard let self, !Task.isCancelled, self.activePuzzle?.id == puzzle.id else { return }
            try? self.game.play(move: .play(readable.wrongMove))
            self.game.setComment("【常见误手】黑 \(wrongCoord)", atMoveIndex: self.game.history.count)
            if self.soundEnabled { SoundEffectPlayer.shared.playStoneSound() }

            for (idx, refPt) in readable.refutationMoves.enumerated() {
                try? await Task.sleep(nanoseconds: 850_000_000)
                guard !Task.isCancelled, self.activePuzzle?.id == puzzle.id else { return }
                let turnLabel = self.game.currentTurn.displayName
                try? self.game.play(move: .play(refPt))
                let coord = refPt.toGTP(boardSize: self.game.boardSize.rawValue)
                let note = idx == 0 ? "【反击要点】\(turnLabel) \(coord) — \(readable.explanation)" : "\(turnLabel) \(coord)"
                self.game.setComment(note, atMoveIndex: self.game.history.count)
                self.puzzleWalkthroughNote = "\(turnLabel) \(coord) 反击：\(readable.explanation)"
                self.statusBanner = self.puzzleWalkthroughNote
                if self.soundEnabled {
                    let captured = self.game.history.last?.capturedCount ?? 0
                    if captured > 0 { SoundEffectPlayer.shared.playCaptureSound() }
                    else { SoundEffectPlayer.shared.playStoneSound() }
                }
            }
        }
    }

    var nextPuzzleCandidate: TsumegoPuzzle? {
        guard let current = activePuzzle,
              let idx = TsumegoLibrary.all.firstIndex(where: { $0.id == current.id }),
              idx + 1 < TsumegoLibrary.all.count else {
            return nil
        }
        return TsumegoLibrary.all[idx + 1]
    }

    func startNextPuzzle() {
        if let next = nextPuzzleCandidate {
            startPuzzle(next)
        }
    }

    func startRandomPuzzle(preferMistakes: Bool = false) {
        let mistakes = TsumegoLibrary.all.filter { mistakePuzzleIDs.contains($0.id) }
        if preferMistakes, let pick = mistakes.randomElement() {
            startPuzzle(pick)
            return
        }
        let unsolved = TsumegoLibrary.all.filter { !solvedPuzzleIDs.contains($0.id) && $0.id != activePuzzle?.id }
        let pool = unsolved.isEmpty ? TsumegoLibrary.all.filter { $0.id != activePuzzle?.id } : unsolved
        if let picked = (pool.isEmpty ? TsumegoLibrary.all : pool).randomElement() {
            startPuzzle(picked)
        }
    }

    func copyDiagnosisReportToClipboard(_ diag: ReviewDiagnosis) {
        var lines: [String] = [
            "【MacGo AI 复盘诊断报告】",
            "总手数：\(diag.totalMoves) 手｜终局黑胜率参考：\(diag.finalBlackWinRatePercent)%",
            String(format: "大失误统计：黑方 %d 手 · 白方 %d 手｜平均每手波动：%.1f%%", diag.blackBlunderCount, diag.whiteBlunderCount, diag.averageSwingPercent)
        ]
        if !diag.topTurningPoints.isEmpty {
            lines.append("前五大关键转折：")
            for tp in diag.topTurningPoints {
                lines.append(String(format: "- %@ · 第 %d 手 (%@ %@)｜黑%+.1f%%", tp.title, tp.moveNumber, tp.color.displayName, tp.coord, tp.deltaPercent))
            }
        }
        let report = lines.joined(separator: "\n")
        #if os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(report, forType: .string)
        #else
        UIPasteboard.general.string = report
        #endif
        statusBanner = "复盘诊断报告已复制到剪贴板"
    }

    private func playPuzzleMove(at point: BoardPoint, puzzle: TsumegoPuzzle) {
        guard puzzleStatus == .solving else { return }
        errorMessage = nil
        puzzleHintPoint = nil
        do {
            let mover = game.currentTurn
            try game.play(move: .play(point))
            resetClockAfterMove(for: mover)
            let captured = game.history.last?.capturedCount ?? 0
            if soundEnabled {
                if captured > 0 { SoundEffectPlayer.shared.playCaptureSound() }
                else { SoundEffectPlayer.shared.playStoneSound() }
            }

            guard puzzleStepIndex < puzzle.solutionMoves.count else { return }
            let expected = puzzle.solutionMoves[puzzleStepIndex]
            let readableNotes = puzzle.readableStepExplanations
            let whyWorks = puzzle.readableWhySolutionWorks
            let whyFail = puzzle.readableWhyOthersFail
            if point == expected {
                let playedStep = puzzleStepIndex
                if playedStep < readableNotes.count {
                    puzzleWalkthroughNote = readableNotes[playedStep]
                    game.setComment(readableNotes[playedStep], atMoveIndex: game.history.count)
                }
                puzzleStepIndex += 1
                if puzzleStepIndex >= puzzle.solutionMoves.count {
                    completeSolvedPuzzle(puzzle, notes: readableNotes, whyWorks: whyWorks, whyFail: whyFail)
                } else {
                    let replyIdx = puzzleStepIndex
                    let reply = puzzle.solutionMoves[replyIdx]
                    puzzleStepIndex += 1
                    try? game.play(move: .play(reply))
                    if replyIdx < readableNotes.count {
                        puzzleWalkthroughNote = readableNotes[replyIdx]
                        game.setComment(readableNotes[replyIdx], atMoveIndex: game.history.count)
                    }
                    if puzzleStepIndex >= puzzle.solutionMoves.count {
                        completeSolvedPuzzle(puzzle, notes: readableNotes, whyWorks: whyWorks, whyFail: whyFail)
                    }
                }
            } else if let matchingBranch = puzzle.readableWrongBranches.first(where: { $0.wrongMove == point }) {
                SoundEffectPlayer.shared.playWarningHaptic()
                puzzleWrongPoint = point
                puzzleHintPoint = puzzle.solutionMoves.first
                puzzleStatus = .failed("常见误区：\(matchingBranch.label)")
                puzzleHadMistakeThisAttempt = true
                markPuzzleMistake(puzzle.id)
                puzzleWalkthroughNote = "请看对手反击：\(matchingBranch.explanation)"
                puzzleActiveSummary = "❌ 为什么不能这么下：\n\(matchingBranch.explanation)\n\n✅ 正解方向（见橙色★）：\n\(whyWorks)"
                statusBanner = puzzleWalkthroughNote
                let wrongCoord = point.toGTP(boardSize: 9)
                var steps: [PuzzleWalkthroughStep] = [
                    PuzzleWalkthroughStep(id: 1, moveNumber: 1, color: .black, coord: wrongCoord, explanation: "误着：黑走 \(wrongCoord)（\(matchingBranch.label)）")
                ]
                var turn: StoneColor = .white
                for (idx, pt) in matchingBranch.refutationMoves.enumerated() {
                    let c = pt.toGTP(boardSize: 9)
                    let exp = idx == 0 ? "白方反击：\(matchingBranch.explanation)" : "\(turn.displayName)延续在 \(c)"
                    steps.append(PuzzleWalkthroughStep(id: idx + 2, moveNumber: idx + 2, color: turn, coord: c, explanation: exp))
                    turn = turn.opposite
                }
                puzzleWalkthroughSteps = steps
                puzzleDemoTask?.cancel()
                puzzleDemoTask = Task { [weak self] in
                    for refPt in matchingBranch.refutationMoves {
                        try? await Task.sleep(nanoseconds: 550_000_000)
                        guard let self, !Task.isCancelled, self.activePuzzle?.id == puzzle.id else { return }
                        try? self.game.play(move: .play(refPt))
                        if self.soundEnabled { SoundEffectPlayer.shared.playStoneSound() }
                    }
                }
            } else {
                let wrongCoord = point.toGTP(boardSize: 9)
                let solCoord = puzzle.solutionMoves.first?.toGTP(boardSize: 9) ?? ""
                puzzleWrongPoint = point
                puzzleHintPoint = puzzle.solutionMoves.first
                puzzleStatus = .failed("下在 \(wrongCoord) 并非正解（见橙色★ \(solCoord)）")
                puzzleHadMistakeThisAttempt = true
                markPuzzleMistake(puzzle.id)
                puzzleWalkthroughNote = "白棋正在反击你刚才的落子 \(wrongCoord)..."
                puzzleActiveSummary = "❌ 为什么其他下法不行：\n\(whyFail)\n\n✅ 为什么正解在 \(solCoord)：\n\(whyWorks)"
                statusBanner = "试下 \(wrongCoord) 非正解，正在演练对手应对..."
                let snapshotAfterWrong = game
                puzzleDemoTask?.cancel()
                puzzleDemoTask = Task { [weak self] in
                    let refuter = MCTSGoEngine(difficulty: .beginner, style: .balanced)
                    let suggestions = await refuter.suggestMoves(for: snapshotAfterWrong, color: .white, count: 1)
                    try? await Task.sleep(nanoseconds: 250_000_000)
                    guard let self, !Task.isCancelled, self.activePuzzle?.id == puzzle.id else { return }
                    if let replyPt = suggestions.first?.point, snapshotAfterWrong.board.isLegalMove(at: replyPt, color: .white) {
                        try? self.game.play(move: .play(replyPt))
                        let replyCoord = replyPt.toGTP(boardSize: 9)
                        if self.soundEnabled { SoundEffectPlayer.shared.playStoneSound() }
                        self.puzzleWalkthroughSteps = [
                            PuzzleWalkthroughStep(id: 1, moveNumber: 1, color: .black, coord: wrongCoord, explanation: "误着：黑棋随手落子 \(wrongCoord)，错失唯一急所 \(solCoord)。"),
                            PuzzleWalkthroughStep(id: 2, moveNumber: 2, color: .white, coord: replyCoord, explanation: "白方反击 \(replyCoord)：\(whyFail)")
                        ]
                        self.puzzleWalkthroughNote = "黑走 \(wrongCoord) 后白方趁机抢占 \(replyCoord)：\(whyFail)"
                        self.statusBanner = self.puzzleWalkthroughNote
                    } else {
                        self.puzzleWalkthroughNote = whyFail
                        self.statusBanner = "请点「完整演练」查看 \(solCoord) 的全过程"
                    }
                }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func completeSolvedPuzzle(_ puzzle: TsumegoPuzzle, notes: [String], whyWorks: String, whyFail: String) {
        SoundEffectPlayer.shared.playSuccessHaptic()
        puzzleStatus = .solved
        puzzleWrongPoint = nil
        markPuzzleSolved(puzzle.id)
        puzzleActiveSummary = "✅ 为什么下这里有效：\n\(whyWorks)\n\n💡 为什么别处不行：\n\(whyFail)"
        statusBanner = "解答正确！\(puzzle.title) 通关"

        let demoMoves = puzzle.fullDemoMoves
        var steps: [PuzzleWalkthroughStep] = []
        var turn: StoneColor = .black
        for (idx, pt) in demoMoves.enumerated() {
            let coord = pt.toGTP(boardSize: 9)
            let exp = idx < notes.count ? notes[idx] : "第 \(idx + 1) 手（\(turn.displayName) \(coord)）"
            steps.append(PuzzleWalkthroughStep(id: idx + 1, moveNumber: idx + 1, color: turn, coord: coord, explanation: exp))
            turn = turn.opposite
        }
        puzzleWalkthroughSteps = steps

        let playedSoFar = game.history.count
        if demoMoves.count > playedSoFar {
            let remaining = Array(demoMoves.dropFirst(playedSoFar))
            puzzleDemoTask?.cancel()
            puzzleDemoTask = Task { [weak self] in
                for (offset, pt) in remaining.enumerated() {
                    try? await Task.sleep(nanoseconds: 800_000_000)
                    guard let self, !Task.isCancelled, self.activePuzzle?.id == puzzle.id else { return }
                    let stepIdx = playedSoFar + offset
                    try? self.game.play(move: .play(pt))
                    if stepIdx < notes.count {
                        self.puzzleWalkthroughNote = "后续定型第 \(stepIdx + 1) 手：\(notes[stepIdx])"
                        self.game.setComment(notes[stepIdx], atMoveIndex: self.game.history.count)
                    }
                    if self.soundEnabled {
                        let captured = self.game.history.last?.capturedCount ?? 0
                        if captured > 0 { SoundEffectPlayer.shared.playCaptureSound() }
                        else { SoundEffectPlayer.shared.playStoneSound() }
                    }
                }
            }
        }
    }

    private func markPuzzleSolved(_ id: String) {
        if solvedPuzzleIDs.insert(id).inserted {
            UserDefaults.standard.set(Array(solvedPuzzleIDs), forKey: "MacGo.SolvedPuzzles")
        }
        if !puzzleHadMistakeThisAttempt {
            puzzleStreak += 1
            UserDefaults.standard.set(puzzleStreak, forKey: "MacGo.PuzzleStreak")
            if mistakePuzzleIDs.remove(id) != nil {
                UserDefaults.standard.set(Array(mistakePuzzleIDs), forKey: "MacGo.MistakePuzzles")
            }
        }
        syncManager.notifyLocalDataChanged()
    }

    private func markPuzzleMistake(_ id: String) {
        if puzzleStreak != 0 {
            puzzleStreak = 0
            UserDefaults.standard.set(0, forKey: "MacGo.PuzzleStreak")
        }
        if mistakePuzzleIDs.insert(id).inserted {
            UserDefaults.standard.set(Array(mistakePuzzleIDs), forKey: "MacGo.MistakePuzzles")
        }
        syncManager.notifyLocalDataChanged()
    }

    func flushHistoryToDisk() {
        persistCurrentGame()
        historyStore.flushSync()
    }

    private func persistCurrentGame() {
        guard !isExploringVariation, activePuzzle == nil else { return }
        let resolvedHumanColor = isLANMatchActive ? lanLocalColor : humanColor
        let opponentLabel: String
        if isLANMatchActive {
            opponentLabel = "\(lanManager.peerName)（内网联机）"
        } else if isPhotoRecord {
            if case .playing = game.status {
                opponentLabel = "拍照续下"
            } else {
                opponentLabel = game.history.isEmpty ? "拍照数子" : "拍照续下"
            }
        } else if gameMode == .humanVsHuman {
            opponentLabel = resolvedHumanColor == .black
                ? (customWhiteName ?? "本地白方")
                : (customBlackName ?? "本地黑方")
        } else {
            opponentLabel = currentEngine().name
        }
        let modeTag = (isPhotoRecord || isLANMatchActive || gameMode == .humanVsHuman) ? "humanVsHuman" : "humanVsAI"
        let photoOverrideSummary: ScoreSummary?
        if isPhotoRecord, case .scoring = game.status {
            photoOverrideSummary = game.board.smartPhotoScoreSummary(
                komi: game.komi,
                nextTurn: game.currentTurn,
                manualDeadStones: game.deadStones
            ).summary
        } else {
            photoOverrideSummary = nil
        }
        historyStore.saveOrUpdate(
            id: currentGameID,
            game: game,
            humanColor: resolvedHumanColor,
            opponentName: opponentLabel,
            blackName: customBlackName,
            whiteName: customWhiteName,
            isPhotoRecord: isPhotoRecord,
            photoFilename: currentPhotoFilename,
            photoQuad: currentPhotoQuad,
            gameModeRaw: modeTag,
            overrideScoreSummary: photoOverrideSummary,
            overrideScoreText: isPhotoRecord ? gtpPhotoScoreText : nil
        )
    }

    func makeExportSGFPayload() -> (filename: String, content: String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let timestamp = formatter.string(from: Date())
        let filename = "MacGo-\(game.boardSize.rawValue)x\(game.boardSize.rawValue)-\(timestamp).sgf"
        let blackName = customBlackName ?? (humanColor == .black ? "玩家" : currentEngine().name)
        let whiteName = customWhiteName ?? (humanColor == .white ? "玩家" : currentEngine().name)
        let eventName = isPhotoRecord ? "拍照数子" : nil
        let sgf = SGFParser.export(game: game, blackName: blackName, whiteName: whiteName, eventName: eventName)
        return (filename, sgf)
    }

    func copySGFToClipboard(_ explicitSGF: String? = nil) {
        let sgf = explicitSGF ?? makeExportSGFPayload().content
        #if os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(sgf, forType: .string)
        #else
        UIPasteboard.general.string = sgf
        #endif
        statusBanner = "SGF 棋谱已复制到剪贴板"
    }

    func importSGFFromClipboard() {
        #if os(macOS)
        let text = NSPasteboard.general.string(forType: .string)
        #else
        let text = UIPasteboard.general.string
        #endif
        guard let trimmed = text?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else {
            errorMessage = "剪贴板中未检测到 SGF 棋谱文本或链接"
            return
        }
        if LiveBroadcastService.resolveSGFEndpoint(from: trimmed) != nil && !trimmed.contains("(;") {
            Task {
                await loadRemoteSGF(from: trimmed)
            }
            return
        }
        importSGFContent(trimmed)
    }

    func watchOGSLiveGame(_ summary: OGSLiveGameSummary) async {
        cancelAI()
        stopAutoPlay()
        stopWatchingLiveGame()
        clearVariationState()
        activeAcademyLessonID = nil
        activePuzzle = nil
        puzzleStatus = .none
        puzzleHintPoint = nil
        pendingConfirmPoint = nil
        isPhotoRecord = false
        currentPhotoFilename = nil
        currentPhotoQuad = nil

        do {
            let detail = try await OGSLiveGamesService.fetchGameDetail(id: summary.id)
            self.activeLiveGameID = detail.id
            self.currentGameID = UUID()
            self.gameMode = .humanVsHuman
            self.customBlackName = detail.blackName
            self.customWhiteName = detail.whiteName
            self.game = detail.game
            self.isShowingHome = false
            self.reviewMoveIndex = detail.game.history.isEmpty ? nil : detail.game.history.count
            self.liveGameStatusText = detail.isEnded
                ? "已终局\(detail.outcome.map { " · \($0)" } ?? "")"
                : "实时同步中 · 每 4 秒更新"
            self.statusBanner = "正在观战：\(detail.blackName) vs \(detail.whiteName)"
            self.errorMessage = nil
            refreshEvaluation()

            if !detail.isEnded {
                startPollingLiveGame(id: detail.id)
            }
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    func stopWatchingLiveGame() {
        liveGamePollTask?.cancel()
        liveGamePollTask = nil
        activeLiveGameID = nil
        liveGameStatusText = nil
    }

    private func startPollingLiveGame(id: Int) {
        liveGamePollTask?.cancel()
        liveGamePollTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(4))
                guard let self, !Task.isCancelled, self.activeLiveGameID == id else { break }
                guard let detail = try? await OGSLiveGamesService.fetchGameDetail(id: id) else { continue }
                guard !Task.isCancelled, self.activeLiveGameID == id else { break }

                let oldCount = self.game.history.count
                let wasAtLatest = (self.reviewMoveIndex == nil || self.reviewMoveIndex == oldCount)
                if detail.game.history.count != oldCount || detail.isEnded {
                    self.game = detail.game
                    self.customBlackName = detail.blackName
                    self.customWhiteName = detail.whiteName
                    if wasAtLatest {
                        self.reviewMoveIndex = detail.game.history.isEmpty ? nil : detail.game.history.count
                    }
                    if detail.game.history.count > oldCount && self.soundEnabled {
                        SoundEffectPlayer.shared.playStoneSound()
                    }
                    self.refreshEvaluation()
                }
                if detail.isEnded {
                    self.liveGameStatusText = "已终局\(detail.outcome.map { " · \($0)" } ?? "")"
                    self.statusBanner = "观战对局已结束\(detail.outcome.map { "：\($0)" } ?? "")"
                    self.liveGamePollTask = nil
                    break
                }
            }
        }
    }

    @discardableResult
    func loadRemoteSGF(from rawInput: String) async -> Bool {
        errorMessage = nil
        statusBanner = "正在拉取远程 SGF 棋谱..."
        do {
            let fetched = try await LiveBroadcastService.fetchRemoteSGF(from: rawInput)
            importSGFContent(fetched.sgf)
            if let ogsID = fetched.ogsGameID {
                statusBanner = "已载入 OGS 公开对局 #\(ogsID)（共 \(game.history.count) 手）"
            }
            return errorMessage == nil
        } catch {
            statusBanner = nil
            errorMessage = error.localizedDescription
            return false
        }
    }

    #if os(macOS)
    func exportSGF() {
        let payload = makeExportSGFPayload()

        let panel = NSSavePanel()
        panel.title = "导出 SGF 棋谱"
        panel.nameFieldStringValue = payload.filename
        panel.allowedContentTypes = [UTType(filenameExtension: "sgf") ?? .plainText]
        guard panel.runModal() == .OK, let url = panel.url else { return }

        do {
            try payload.content.write(to: url, atomically: true, encoding: .utf8)
            statusBanner = "棋谱已导出"
        } catch {
            errorMessage = "导出失败：\(error.localizedDescription)"
        }
    }
    #else
    func exportSGF() {
        let payload = makeExportSGFPayload()
        pendingExportFilename = payload.filename
        pendingExportSGF = payload.content
        showSGFExporter = true
    }
    #endif

    private func currentEngine() -> any GoEngine {
        if useGTPEngine {
            #if os(macOS)
            return GTPEngine(executablePath: gtpExecutablePath, arguments: resolvedGTPArguments())
            #else
            let trimmedHost = remoteGTPHost.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmedHost.isEmpty,
               let resolved = remoteGTPClient.resolvedEndpoint(manualHost: trimmedHost) {
                return RemoteGTPEngine(
                    endpoint: resolved.endpoint,
                    serverDisplayName: resolved.displayName,
                    difficulty: aiDifficulty
                )
            }
            #if os(iOS) && canImport(KataGoBridge)
            if EmbeddedKataGoEngine.isAvailable {
                return EmbeddedKataGoEngine(difficulty: aiDifficulty)
            }
            #endif
            if let resolved = remoteGTPClient.resolvedEndpoint(manualHost: remoteGTPHost) {
                return RemoteGTPEngine(
                    endpoint: resolved.endpoint,
                    serverDisplayName: resolved.displayName,
                    difficulty: aiDifficulty
                )
            }
            return UnreachableRemoteKataGoEngine()
            #endif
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
        let expectedHistoryCount = gameSnapshot.history.count
        let difficulty = aiDifficulty
        let preferKataGo = isUsingKataGo && isKataGoAvailable
        let kataEngine = preferKataGo ? currentEngine() : nil
        isThinkingHints = true
        hintTask = Task { [weak self] in
            var kataTopPoint: BoardPoint?
            if let kataEngine,
               case .play(let pt) = try? await kataEngine.generateMove(for: gameSnapshot, color: color) {
                kataTopPoint = pt
            }
            let coach = MCTSGoEngine(difficulty: difficulty, style: .balanced)
            var suggestions = await coach.suggestMoves(for: gameSnapshot, color: color, count: 3)
            if let kataTopPoint {
                let eval = gameSnapshot.board.estimatePosition(komi: gameSnapshot.komi, nextTurn: color, simulations: 20)
                let estWinRate = color == .black ? eval.blackWinRate : (1.0 - eval.blackWinRate)
                var merged: [MoveSuggestion] = [
                    MoveSuggestion(rank: 1, point: kataTopPoint, winRate: estWinRate, visits: max(1, suggestions.first?.visits ?? 1))
                ]
                for s in suggestions where s.point != kataTopPoint && merged.count < 3 {
                    merged.append(MoveSuggestion(rank: merged.count + 1, point: s.point, winRate: s.winRate, visits: s.visits))
                }
                suggestions = merged
            }
            guard let self,
                  !Task.isCancelled,
                  self.moveGeneration == gen,
                  self.game.history.count == expectedHistoryCount,
                  self.showHints,
                  self.isHumanTurn else { return }
            self.isThinkingHints = false
            self.currentHints = suggestions
        }
    }

    private func recordCurrentWinRate() {
        guard showWinRateCurve else { return }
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
        guard showWinRateCurve else { return }
        let gameCopy = game
        let total = gameCopy.history.count
        guard total > 0 else {
            winRateHistory = [0.5]
            return
        }
        let gen = moveGeneration
        curveTask = Task { [weak self] in
            let rates = await Task.detached(priority: .utility) {
                let count = total + 1
                let workers = count > 24 ? 4 : 1
                var raw = Array(repeating: 0.5, count: count)

                if workers == 1 {
                    for idx in 0..<count {
                        if Task.isCancelled { break }
                        if let snap = gameCopy.snapshot(atMoveIndex: idx) {
                            raw[idx] = snap.board.estimatePosition(
                                komi: gameCopy.komi,
                                nextTurn: snap.currentTurn
                            ).blackWinRate
                        }
                    }
                } else {
                    let chunk = (count + workers - 1) / workers
                    let chunks: [(Int, [Double])] = await withTaskGroup(of: (Int, [Double]).self) { group in
                        for w in 0..<workers {
                            let start = w * chunk
                            let end = min(count, start + chunk)
                            guard start < end else { continue }
                            group.addTask {
                                var part: [Double] = []
                                part.reserveCapacity(end - start)
                                for idx in start..<end {
                                    if Task.isCancelled {
                                        part.append(0.5)
                                        continue
                                    }
                                    if let snap = gameCopy.snapshot(atMoveIndex: idx) {
                                        part.append(
                                            snap.board.estimatePosition(
                                                komi: gameCopy.komi,
                                                nextTurn: snap.currentTurn
                                            ).blackWinRate
                                        )
                                    } else {
                                        part.append(0.5)
                                    }
                                }
                                return (start, part)
                            }
                        }
                        var collected: [(Int, [Double])] = []
                        for await item in group { collected.append(item) }
                        return collected
                    }
                    for (start, part) in chunks {
                        for (offset, val) in part.enumerated() {
                            raw[start + offset] = val
                        }
                    }
                }

                var result = Array(repeating: 0.5, count: count)
                var smoothed = raw[0]
                for idx in 0..<count {
                    smoothed = idx == 0 ? raw[0] : (smoothed * 0.35 + raw[idx] * 0.65)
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
                let shouldTickClock: Bool = {
                    guard case .playing = self.game.status,
                          !self.isReviewing,
                          self.activePuzzle == nil else { return false }
                    if self.isLANMatchActive { return true }
                    return !self.isShowingHome && self.customBlackName == nil
                }()
                if shouldTickClock {
                    let activeColor = self.game.currentTurn
                    let expired: Bool
                    if activeColor == .black {
                        expired = self.blackClock.tick()
                        self.blackElapsedSeconds = self.blackClock.elapsedSeconds
                    } else {
                        expired = self.whiteClock.tick()
                        self.whiteElapsedSeconds = self.whiteClock.elapsedSeconds
                    }
                    let activeClock = activeColor == .black ? self.blackClock : self.whiteClock
                    if self.soundEnabled && activeClock.isInByoyomi {
                        let sec = activeClock.byoyomiSecondsRemaining
                        if sec == 10 || (sec > 0 && sec <= 5) {
                            SoundEffectPlayer.shared.playByoyomiTick(urgent: activeClock.isUrgent)
                        }
                    }
                    if expired {
                        self.cancelAI()
                        let winner = activeColor.opposite
                        let reason = "\(activeColor.displayName)超时判负，\(winner.displayName)胜"
                        self.game.restoreFinished(winner: winner, reason: reason, deadStones: [])
                        self.statusBanner = reason
                        if self.soundEnabled {
                            SoundEffectPlayer.shared.playWarningHaptic()
                        }
                        self.persistCurrentGame()
                    }
                }
            }
        }
    }

    private func resetClockAfterMove(for color: StoneColor) {
        if color == .black {
            blackClock.resetForMove()
        } else {
            whiteClock.resetForMove()
        }
    }

    func refreshEvaluation() {
        currentJoseki = OpeningBook.identifyCurrentJoseki(
            board: displayedBoard,
            lastMove: displayedLastMovePoint,
            moveCount: displayedMoveIndex
        )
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
        let isScoringLive: Bool
        if !isReviewing {
            switch game.status {
            case .scoring:
                isScoringLive = true
            case .finished(_, let reason):
                isScoringLive = !game.deadStones.isEmpty || reason.contains("目")
            case .playing:
                isScoringLive = false
            }
        } else {
            isScoringLive = false
        }
        let deadSnapshot = game.deadStones

        if isScoringLive {
            self.currentEvaluation = boardSnapshot.evaluationFromScoring(komi: komi, deadStones: deadSnapshot)
            return
        }

        let shouldDebounce = isReviewing
        evalTask = Task { [weak self] in
            if shouldDebounce {
                try? await Task.sleep(nanoseconds: 65_000_000)
                if Task.isCancelled { return }
            }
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
        guard !isLANMatchActive, gameMode == .humanVsAI, case .playing = game.status, game.currentTurn == aiColor else { return }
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
                self.resetClockAfterMove(for: turnColor)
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
