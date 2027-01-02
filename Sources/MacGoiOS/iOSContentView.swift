import GoCore
import SwiftUI
import UniformTypeIdentifiers

struct SGFExportDocument: FileDocument {
    static var readableContentTypes: [UTType] { [UTType(filenameExtension: "sgf") ?? .plainText] }
    var text: String

    init(text: String) {
        self.text = text
    }

    init(configuration: ReadConfiguration) throws {
        if let data = configuration.file.regularFileContents,
           let str = String(data: data, encoding: .utf8) {
            text = str
        } else {
            text = ""
        }
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}

struct iOSContentView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Bindable var viewModel: GameViewModel
    @State private var showSettingsDrawer = false
    @State private var showResignConfirm = false
    @State private var showSavedPhotoPreview = false

    private var isRegularWidth: Bool {
        horizontalSizeClass == .regular
    }

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let isPadSplitStudio = !viewModel.isShowingHome && isRegularWidth && geo.size.width >= 900
                Group {
                    if viewModel.isShowingHome {
                        HomeHubView(
                            viewModel: viewModel,
                            onOpenPhotoBoard: { viewModel.showPhotoBoardSheet = true },
                            onImportSGF: { viewModel.importSGF() }
                        )
                    } else if isPadSplitStudio {
                        HStack(spacing: 0) {
                            VStack(spacing: 10) {
                                GoBoardView(viewModel: viewModel)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                                ReplayBarView(viewModel: viewModel)
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color(uiColor: .systemGroupedBackground))

                            Divider()

                            SidebarView(
                                viewModel: viewModel,
                                panelWidth: geo.size.width >= 1100 ? 340 : 310
                            )
                        }
                    } else if isRegularWidth {
                        iPadPortraitStudio(geo: geo)
                    } else {
                        let isCompactLandscape = geo.size.width > geo.size.height && geo.size.width > 700
                        if isCompactLandscape {
                            HStack(spacing: 12) {
                                boardColumn
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                ScrollView {
                                    iOSControlsPanel(
                                        viewModel: viewModel,
                                        onImportSGF: { viewModel.importSGF() },
                                        onExportSGF: triggerExport
                                    )
                                    .padding(.trailing, 12)
                                }
                                .frame(width: 320)
                            }
                            .padding(.vertical, 8)
                        } else {
                            compactPortraitView
                        }
                    }
                }
                .navigationTitle(viewModel.isShowingHome ? "MacGo 围棋" : "MacGo")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar(isPadSplitStudio ? .hidden : .visible, for: .navigationBar)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Menu {
                            if !viewModel.isShowingHome {
                                Button("返回玄关首页", systemImage: "house") {
                                    viewModel.isShowingHome = true
                                }
                                Divider()
                            }
                            Button("新开对局", systemImage: "plus.circle") {
                                viewModel.showNewGameSheet = true
                            }
                            Button("内网双人联机", systemImage: "wifi") {
                                viewModel.showLANLobbySheet = true
                            }
                            Button("拍照数子 / 续下", systemImage: "camera.viewfinder") {
                                viewModel.showPhotoBoardSheet = true
                            }
                            Button("OGS 互动教程", systemImage: "graduationcap.fill") {
                                viewModel.showOGSTutorialSheet = true
                            }
                            Button("死活题库", systemImage: "puzzlepiece.extension.fill") {
                                viewModel.showPuzzlesSheet = true
                            }
                            Button("名局赏析", systemImage: "sparkles") {
                                viewModel.showClassicGamesSheet = true
                            }
                            Button("OGS 实时对局直播", systemImage: "dot.radiowaves.left.and.right") {
                                viewModel.showOGSLiveSheet = true
                            }
                            Button("历史棋谱", systemImage: "clock.arrow.circlepath") {
                                viewModel.openHistory(filter: viewModel.isPhotoRecord ? .photo : .all)
                            }
                            Divider()
                            Button("导入 SGF 文件", systemImage: "square.and.arrow.down") {
                                viewModel.importSGF()
                            }
                            Button("从剪贴板粘贴 SGF", systemImage: "doc.on.clipboard") {
                                viewModel.importSGFFromClipboard()
                            }
                            Button("导出 SGF 文件", systemImage: "square.and.arrow.up") {
                                triggerExport()
                            }
                            Button("复制当前 SGF", systemImage: "doc.on.doc") {
                                viewModel.copySGFToClipboard()
                            }
                            Button("复制高清局面图", systemImage: "photo") {
                                viewModel.copyBoardSnapshotToClipboard()
                            }
                        } label: {
                            Label("菜单", systemImage: "line.3.horizontal.circle")
                        }
                    }
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        if !viewModel.isShowingHome {
                            Button {
                                viewModel.isShowingHome = true
                            } label: {
                                Label("首页", systemImage: "house")
                            }
                        }

                        Button {
                            viewModel.showLANLobbySheet = true
                        } label: {
                            Label("内网联机", systemImage: "wifi")
                                .foregroundStyle(viewModel.isLANMatchActive ? .green : .primary)
                        }

                        Button {
                            showSettingsDrawer = true
                        } label: {
                            Label("设置", systemImage: "slider.horizontal.3")
                        }
                    }
                }
            }
            .sheet(isPresented: $showSettingsDrawer) {
                NavigationStack {
                    ScrollView {
                        iOSControlsPanel(
                            viewModel: viewModel,
                            onImportSGF: {
                                showSettingsDrawer = false
                                viewModel.importSGF()
                            },
                            onExportSGF: {
                                showSettingsDrawer = false
                                triggerExport()
                            }
                        )
                        .padding()
                    }
                    .navigationTitle("对局设置与辅助")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("完成") { showSettingsDrawer = false }
                        }
                    }
                }
                .presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $viewModel.showPhotoBoardSheet) {
                PhotoBoardSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $showSavedPhotoPreview) {
                if let photoURL = viewModel.currentPhotoURL {
                    SavedPhotoPreviewSheet(
                        url: photoURL,
                        title: "拍照原图对比",
                        quad: viewModel.currentPhotoQuad,
                        board: viewModel.currentPhotoOverlayBoard
                    )
                }
            }
            .sheet(isPresented: $viewModel.showLANLobbySheet) {
                LANLobbySheet(viewModel: viewModel)
            }
            .confirmationDialog("确定要认输吗？", isPresented: $showResignConfirm, titleVisibility: .visible) {
                Button("确定认输", role: .destructive) {
                    viewModel.resignGame()
                }
                Button("取消", role: .cancel) {}
            } message: {
                let mover = viewModel.isLANMatchActive
                    ? viewModel.lanLocalColor
                    : (viewModel.gameMode == .humanVsAI ? viewModel.humanColor : viewModel.game.currentTurn)
                Text("将判定\(mover.displayName)认输并立即结束本局。")
            }
            .fileImporter(
                isPresented: $viewModel.showSGFImporter,
                allowedContentTypes: [UTType(filenameExtension: "sgf") ?? .plainText],
                allowsMultipleSelection: false
            ) { result in
                if case .success(let urls) = result, let url = urls.first {
                    viewModel.importSGF(from: url)
                }
            }
            .fileExporter(
                isPresented: $viewModel.showSGFExporter,
                document: SGFExportDocument(text: viewModel.pendingExportSGF),
                contentType: UTType(filenameExtension: "sgf") ?? .plainText,
                defaultFilename: viewModel.pendingExportFilename
            ) { result in
                if case .success = result {
                    viewModel.statusBanner = "棋谱已导出"
                } else if case .failure(let error) = result {
                    viewModel.errorMessage = "导出失败：\(error.localizedDescription)"
                }
            }
        }
    }

    private func iPadPortraitStudio(geo: GeometryProxy) -> some View {
        VStack(spacing: 10) {
            statusHeader
                .frame(maxWidth: 820)

            GoBoardView(viewModel: viewModel)
                .frame(
                    maxWidth: .infinity,
                    maxHeight: min(geo.size.width - 24, max(360, geo.size.height * 0.58))
                )
                .padding(.horizontal, 12)

            VStack(spacing: 8) {
                if viewModel.showEvaluation {
                    iOSEvaluationStrip(eval: viewModel.currentEvaluation)
                }

                if viewModel.showHints, viewModel.isHumanTurn, !viewModel.currentHints.isEmpty {
                    iOSHintsStrip(viewModel: viewModel)
                } else if let joseki = viewModel.currentJoseki, viewModel.activePuzzle == nil {
                    iOSJosekiStrip(joseki: joseki)
                }

                if viewModel.showWinRateCurve && !viewModel.winRateHistory.isEmpty && !viewModel.isReviewing {
                    iOSWinRateStrip(viewModel: viewModel)
                }

                if let puzzle = viewModel.activePuzzle {
                    puzzleActionBar(puzzle)
                } else if case .scoring = viewModel.game.status {
                    scoringActionPanel
                } else if viewModel.isReviewing {
                    ReplayBarView(viewModel: viewModel)
                } else if isGameFinished {
                    finishedActionBar
                } else {
                    playActionBar
                }
            }
            .frame(maxWidth: 780)
            .padding(.horizontal, 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 8)
        .background(Color(uiColor: .systemGroupedBackground))
    }

    private var compactPortraitView: some View {
        GeometryReader { geo in
            let maxBoardHeight = max(250, geo.size.height * 0.56)
            let boardSide = max(240, min(geo.size.width - 8, maxBoardHeight))

            VStack(spacing: 6) {
                statusHeader

                GoBoardView(viewModel: viewModel)
                    .frame(width: boardSide, height: boardSide)
                    .frame(maxWidth: .infinity)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 8) {
                        if viewModel.showEvaluation {
                            iOSEvaluationStrip(eval: viewModel.currentEvaluation)
                                .padding(.horizontal, 12)
                        }

                        if viewModel.showHints, viewModel.isHumanTurn, !viewModel.currentHints.isEmpty {
                            iOSHintsStrip(viewModel: viewModel)
                                .padding(.horizontal, 12)
                        } else if let joseki = viewModel.currentJoseki, viewModel.activePuzzle == nil {
                            iOSJosekiStrip(joseki: joseki)
                                .padding(.horizontal, 12)
                        }

                        if viewModel.showWinRateCurve && !viewModel.winRateHistory.isEmpty {
                            iOSWinRateStrip(viewModel: viewModel)
                                .padding(.horizontal, 12)
                        }

                        if let puzzle = viewModel.activePuzzle {
                            puzzleActionBar(puzzle)
                        } else if case .scoring = viewModel.game.status {
                            scoringActionPanel
                        } else if viewModel.isReviewing {
                            ReplayBarView(viewModel: viewModel)
                                .padding(.horizontal, 10)
                        } else if isGameFinished {
                            finishedActionBar
                        } else {
                            playActionBar
                        }
                    }
                    .padding(.top, 2)
                    .padding(.bottom, 8)
                }
            }
            .padding(.top, 4)
        }
    }

    private var boardColumn: some View {
        VStack(spacing: 8) {
            statusHeader
            GoBoardView(viewModel: viewModel)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            if let puzzle = viewModel.activePuzzle {
                puzzleActionBar(puzzle)
            } else if case .scoring = viewModel.game.status {
                scoringActionPanel
            } else if viewModel.isReviewing {
                ReplayBarView(viewModel: viewModel)
            } else if isGameFinished {
                finishedActionBar
            } else {
                playActionBar
            }
        }
        .padding(.leading, 12)
    }

    private var blackDisplayName: String {
        if let custom = viewModel.customBlackName, !custom.isEmpty { return custom }
        if viewModel.gameMode == .humanVsHuman { return "黑方" }
        return viewModel.humanColor == .black ? "玩家" : "AI"
    }

    private var whiteDisplayName: String {
        if let custom = viewModel.customWhiteName, !custom.isEmpty { return custom }
        if viewModel.gameMode == .humanVsHuman { return "白方" }
        return viewModel.humanColor == .white ? "玩家" : "AI"
    }

    private var statusHeader: some View {
        let snapshot = viewModel.displayedSnapshot
        return VStack(spacing: 4) {
            HStack(spacing: 8) {
                playerPill(
                    color: .black,
                    name: blackDisplayName,
                    captures: snapshot.board.blackCaptures,
                    clock: viewModel.blackClock,
                    isActive: snapshot.currentTurn == .black
                )
                .fixedSize(horizontal: true, vertical: false)

                VStack(spacing: 1) {
                    Text(viewModel.statusBanner ?? "对局中")
                        .font(.caption.bold())
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    if let eval = viewModel.currentEvaluation {
                        Text("第 \(viewModel.displayedMoveIndex) 手 · \(eval.leadDescription)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    } else if let lastLabel = viewModel.displayedLastMoveLabel {
                        Text("第 \(viewModel.displayedMoveIndex) 手 · \(lastLabel)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    } else {
                        Text("第 \(viewModel.displayedMoveIndex) 手")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity)

                playerPill(
                    color: .white,
                    name: whiteDisplayName,
                    captures: snapshot.board.whiteCaptures,
                    clock: viewModel.whiteClock,
                    isActive: snapshot.currentTurn == .white
                )
                .fixedSize(horizontal: true, vertical: false)
            }
            .padding(.horizontal, 12)

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.caption2)
                    .foregroundStyle(.red)
                    .lineLimit(2)
                    .padding(.horizontal, 12)
            }
        }
    }

    private func playerPill(color: StoneColor, name: String, captures: Int, clock: PlayerClockState, isActive: Bool) -> some View {
        let showClock = viewModel.activePuzzle == nil && !viewModel.isReviewing && (!clock.isUnlimited || viewModel.blackElapsedSeconds > 0 || viewModel.whiteElapsedSeconds > 0)
        let clockColor: Color = {
            if clock.isUrgent && isActive { return .red }
            if clock.isInByoyomi { return .orange }
            return .secondary
        }()
        return HStack(spacing: 5) {
            Circle()
                .fill(color == .black ? Color.black : Color.white)
                .overlay(Circle().stroke(Color.gray.opacity(0.6), lineWidth: 1))
                .frame(width: 11, height: 11)
            VStack(alignment: .leading, spacing: 0) {
                Text(name)
                    .font(.caption2.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                if showClock {
                    Text("提\(captures) · \(clock.displayText)")
                        .font(.system(size: 10).monospacedDigit().weight(clock.isInByoyomi ? .semibold : .regular))
                        .foregroundStyle(clockColor)
                        .lineLimit(1)
                } else {
                    Text("提 \(captures)")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            isActive
                ? (clock.isUrgent ? Color.red.opacity(0.14) : Color.accentColor.opacity(0.14))
                : Color.secondary.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 8, style: .continuous)
        )
    }

    private var isGameFinished: Bool {
        if case .finished = viewModel.game.status { return true }
        return false
    }

    private var finishedActionBar: some View {
        let payload = viewModel.makeExportSGFPayload()
        return VStack(spacing: 8) {
            if case .finished(_, let reason) = viewModel.game.status {
                Text("终局结果：\(reason)")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.accentColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }

            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    if viewModel.game.history.isEmpty && (viewModel.isPhotoRecord || viewModel.game.initialSetupBoard != nil) {
                        gridActionButton(
                            title: "重调死子",
                            systemImage: "square.grid.3x3",
                            tint: .accentColor
                        ) {
                            viewModel.reenterScoringMode()
                        }
                    } else {
                        gridActionButton(
                            title: "逐手复盘",
                            systemImage: "arrow.counterclockwise",
                            disabled: viewModel.game.history.isEmpty
                        ) {
                            viewModel.jumpToStart()
                        }
                    }

                    if viewModel.currentPhotoURL != nil {
                        gridActionButton(
                            title: "调角重识",
                            systemImage: "crop",
                            tint: .teal
                        ) {
                            viewModel.openPhotoCornerAdjustmentForCurrentRecord()
                        }
                    } else {
                        gridActionButton(
                            title: "猜手复盘",
                            systemImage: "sparkles",
                            tint: .purple,
                            disabled: viewModel.game.history.isEmpty
                        ) {
                            viewModel.jumpToStart()
                            viewModel.toggleGuessMoveMode()
                        }
                    }

                    gridActionButton(
                        title: "再来一局",
                        systemImage: "plus.circle.fill",
                        tint: .accentColor
                    ) {
                        viewModel.showNewGameSheet = true
                    }
                }

                HStack(spacing: 8) {
                    ShareLink(item: payload.content, subject: Text("MacGo 棋谱"), message: Text(payload.filename)) {
                        VStack(spacing: 3) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 15, weight: .semibold))
                            Text("分享棋谱")
                                .font(.caption2.weight(.medium))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(Color.secondary.opacity(0.11), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    gridActionButton(
                        title: "历史记录",
                        systemImage: "clock"
                    ) {
                        viewModel.openHistory(filter: viewModel.isPhotoRecord ? .photo : .all)
                    }
                }

                HStack(spacing: 6) {
                    compactToggleChip(title: "局势", isOn: $viewModel.showEvaluation)
                    compactToggleChip(title: "胜率", isOn: $viewModel.showWinRateCurve)
                    compactToggleChip(title: "手数", isOn: $viewModel.showMoveNumbers)
                }
            }
        }
        .padding(10)
        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 10)
    }

    private var playActionBar: some View {
        VStack(spacing: 8) {
            if viewModel.isLANMatchActive {
                HStack {
                    Label("内网联机：执\(viewModel.lanLocalColor.displayName) vs \(viewModel.lanManager.peerName)", systemImage: "wifi")
                        .font(.caption.bold())
                        .foregroundStyle(.green)
                    Spacer()
                    Button("房间/断开") {
                        viewModel.showLANLobbySheet = true
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
            }

            if viewModel.isExploringVariation {
                HStack {
                    Label("试下分支中（自第 \(viewModel.variationBranchMoveIndex) 手）", systemImage: "arrow.triangle.branch")
                        .font(.caption.bold())
                        .foregroundStyle(.orange)
                    Spacer()
                    Button("回到原谱") {
                        viewModel.exitVariationExploration()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    .controlSize(.mini)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
            }

            HStack(spacing: 8) {
                gridActionButton(
                    title: "悔棋",
                    systemImage: "arrow.uturn.backward",
                    disabled: !viewModel.game.canUndo
                ) {
                    viewModel.undoMove()
                }

                gridActionButton(
                    title: "虚手",
                    systemImage: "hand.raised",
                    disabled: isGameFinished || viewModel.isAIThinking
                ) {
                    viewModel.passTurn()
                }

                gridActionButton(
                    title: "终局点目",
                    systemImage: "square.grid.3x3",
                    tint: .accentColor,
                    disabled: isGameFinished
                ) {
                    viewModel.enterScoringMode()
                }

                gridActionButton(
                    title: "认输",
                    systemImage: "flag",
                    role: .destructive,
                    disabled: isGameFinished
                ) {
                    showResignConfirm = true
                }
            }

            HStack(spacing: 8) {
                gridActionButton(
                    title: "拍照数子",
                    systemImage: "camera.viewfinder"
                ) {
                    viewModel.showPhotoBoardSheet = true
                }

                gridActionButton(
                    title: viewModel.showHints ? "隐藏提示" : "AI 提示",
                    systemImage: "lightbulb",
                    isHighlighted: viewModel.showHints,
                    disabled: isGameFinished
                ) {
                    viewModel.showHints.toggle()
                }

                gridActionButton(
                    title: "死活题库",
                    systemImage: "puzzlepiece.extension"
                ) {
                    viewModel.showPuzzlesSheet = true
                }

                gridActionButton(
                    title: "新开一局",
                    systemImage: "plus.circle"
                ) {
                    viewModel.showNewGameSheet = true
                }
            }

            HStack(spacing: 6) {
                compactToggleChip(title: "手数", isOn: $viewModel.showMoveNumbers)
                compactToggleChip(title: "防手滑", isOn: $viewModel.confirmBeforePlay)
                compactToggleChip(title: "局势", isOn: $viewModel.showEvaluation)
                compactToggleChip(title: "胜率", isOn: $viewModel.showWinRateCurve)

                Button {
                    viewModel.openHistory(filter: viewModel.isPhotoRecord ? .photo : .all)
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "clock")
                            .font(.caption2)
                        Text("历史")
                            .font(.caption2.weight(.semibold))
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
                    .background(Color.secondary.opacity(0.11), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .foregroundStyle(.primary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
    }

    private func gridActionButton(
        title: String,
        systemImage: String,
        tint: Color? = nil,
        role: ButtonRole? = nil,
        isHighlighted: Bool = false,
        disabled: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(role: role, action: action) {
            VStack(spacing: 3) {
                Image(systemName: systemImage)
                    .font(.system(size: 15, weight: .semibold))
                Text(title)
                    .font(.caption2.weight(.medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 7)
            .background(
                isHighlighted ? Color.accentColor.opacity(0.20) : Color.secondary.opacity(0.11),
                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(isHighlighted ? Color.accentColor : Color.clear, lineWidth: 1)
            )
            .foregroundStyle(role == .destructive ? .red : (tint ?? .primary))
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .opacity(disabled ? 0.42 : 1.0)
    }

    private func compactToggleChip(title: String, isOn: Binding<Bool>) -> some View {
        Button {
            isOn.wrappedValue.toggle()
        } label: {
            Text(title)
                .font(.caption2.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 7)
                .background(
                    isOn.wrappedValue ? Color.accentColor.opacity(0.20) : Color.secondary.opacity(0.11),
                    in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                )
                .foregroundStyle(isOn.wrappedValue ? Color.accentColor : .secondary)
        }
        .buttonStyle(.plain)
    }

    private var scoringActionPanel: some View {
        let display = viewModel.activeScoringDisplay
        let summary = display.summary
        return VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(display.isAIEstimated ? "AI 智能数子（含未封口边界）· 可点棋子调死活" : "终局点目 · 点击棋盘可标/消死子")
                        .font(.caption.bold())
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text(String(format: "黑 %.1f 目  ·  白 %.1f 目", summary.blackTotal, summary.whiteTotal))
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer()
                Text(summary.formattedResult)
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.accentColor)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
            }

            if viewModel.isPhotoRecord {
                Picker("先手", selection: Binding(
                    get: { viewModel.game.currentTurn },
                    set: { viewModel.setScoringTurn($0) }
                )) {
                    Text("假设黑先下").tag(StoneColor.black)
                    Text("假设白先下").tag(StoneColor.white)
                }
                .pickerStyle(.segmented)

                HStack(spacing: 8) {
                    Button {
                        viewModel.generatePhotoContinuation(maxMoves: 10)
                    } label: {
                        if viewModel.isGeneratingContinuation {
                            HStack(spacing: 6) {
                                ProgressView().controlSize(.mini)
                                Text("AI 推演续下中...")
                            }
                            .frame(maxWidth: .infinity)
                        } else {
                            Label("AI 续下", systemImage: "sparkles")
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .buttonStyle(.bordered)
                    .disabled(viewModel.isGeneratingContinuation)

                    if !viewModel.photoContinuationSteps.isEmpty {
                        Button {
                            viewModel.previewPhotoContinuation()
                        } label: {
                            Label("上盘演练", systemImage: "play.rectangle")
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }

                if !viewModel.photoContinuationSteps.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(viewModel.photoContinuationSteps) { step in
                                HStack(spacing: 3) {
                                    Circle()
                                        .fill(step.color == .black ? Color.primary : Color.white)
                                        .overlay(Circle().stroke(Color.secondary.opacity(0.6), lineWidth: 0.8))
                                        .frame(width: 9, height: 9)
                                    Text("\(step.stepNumber).\(step.coordLabel)")
                                        .font(.caption2.monospacedDigit().bold())
                                }
                                .padding(.horizontal, 7)
                                .padding(.vertical, 4)
                                .background(Color.primary.opacity(0.06), in: Capsule())
                            }
                            if let last = viewModel.photoContinuationSteps.last {
                                Text("→ \(last.leadText)")
                                    .font(.caption2.bold())
                                    .foregroundStyle(Color.accentColor)
                                    .padding(.leading, 4)
                            }
                        }
                    }
                }
            }

            HStack(spacing: 8) {
                Button {
                    viewModel.autoMarkDeadStones()
                } label: {
                    Label("自动标死子", systemImage: "wand.and.stars")
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                if !viewModel.game.deadStones.isEmpty {
                    Button {
                        viewModel.clearDeadStones()
                    } label: {
                        Label("清空死子", systemImage: "xmark.circle")
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .buttonStyle(.bordered)
                }

                if viewModel.currentPhotoURL != nil {
                    Button {
                        showSavedPhotoPreview = true
                    } label: {
                        Label("原图", systemImage: "photo")
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    Menu {
                        Button("一键重新识别") {
                            viewModel.reRecognizeCurrentPhotoRecord()
                        }
                        Button("调整四角重识…") {
                            viewModel.openPhotoCornerAdjustmentForCurrentRecord()
                        }
                    } label: {
                        Label("重识", systemImage: "arrow.clockwise")
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                } else {
                    Button {
                        viewModel.resumeFromScoring()
                    } label: {
                        Label("继续对局", systemImage: "play")
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }

                Button {
                    viewModel.finalizeScoring()
                } label: {
                    Label("确认终局", systemImage: "checkmark.circle")
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            .controlSize(.small)
        }
        .padding(10)
        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 12)
    }

    private func puzzleActionBar(_ puzzle: TsumegoPuzzle) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(puzzle.title)（\(puzzle.goal)）")
                        .font(.caption.bold())
                    Text(viewModel.puzzleWalkthroughNote ?? puzzle.readableHint)
                        .font(.caption2)
                        .foregroundStyle(viewModel.puzzleWalkthroughNote == nil ? .secondary : .primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                if viewModel.puzzleStreak >= 2 {
                    Text("连胜 \(viewModel.puzzleStreak)")
                        .font(.caption2.bold())
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.green.opacity(0.18), in: Capsule())
                        .foregroundStyle(.green)
                        .fixedSize(horizontal: true, vertical: false)
                }
            }

            if !viewModel.puzzleWalkthroughSteps.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 5) {
                        ForEach(viewModel.puzzleWalkthroughSteps) { step in
                            let isActive = viewModel.displayedMoveIndex == step.moveNumber
                            Button("\(step.moveNumber).\(step.color.displayName)\(step.coord)") {
                                viewModel.selectWalkthroughStep(step)
                            }
                            .buttonStyle(.bordered)
                            .tint(isActive ? .accentColor : .secondary)
                            .controlSize(.mini)
                        }
                    }
                }
            }

            if let summary = viewModel.puzzleActiveSummary {
                Text(summary)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    Button("重做") {
                        viewModel.retryPuzzle()
                    }
                    .buttonStyle(.bordered)

                    if viewModel.puzzleStatus == .solving {
                        Button("提示一手") {
                            viewModel.revealPuzzleHint()
                        }
                        .buttonStyle(.bordered)
                    }

                    Button("完整演练") {
                        viewModel.demonstratePuzzleSolution()
                    }
                    .buttonStyle(.bordered)

                    let branches = puzzle.readableWrongBranches
                    ForEach(branches.indices, id: \.self) { idx in
                        let branch = branches[idx]
                        Button(branch.label) {
                            viewModel.demonstrateWrongBranch(branch)
                        }
                        .buttonStyle(.bordered)
                        .tint(.orange)
                    }

                    if viewModel.puzzleStatus == .solved, viewModel.nextPuzzleCandidate != nil {
                        Button("下一题 →") {
                            viewModel.startNextPuzzle()
                        }
                        .buttonStyle(.borderedProminent)
                    }

                    if let mistakePuzzle = TsumegoLibrary.all.first(where: { viewModel.mistakePuzzleIDs.contains($0.id) && $0.id != puzzle.id }) {
                        Button("错题(\(viewModel.mistakePuzzleIDs.count))") {
                            viewModel.startPuzzle(mistakePuzzle)
                        }
                        .buttonStyle(.bordered)
                        .tint(.orange)
                    }

                    Button("随机") {
                        viewModel.startRandomPuzzle()
                    }
                    .buttonStyle(.bordered)

                    Button("退出") {
                        viewModel.exitPuzzleMode()
                    }
                    .buttonStyle(.bordered)
                }
                .controlSize(.small)
            }
        }
        .padding(10)
        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 10)
    }

    private func triggerExport() {
        viewModel.exportSGF()
    }
}

private struct iOSEvaluationStrip: View {
    let eval: PositionEvaluation?

    var body: some View {
        HStack(spacing: 8) {
            Text(eval?.leadDescription ?? "形势计算中…")
                .font(.caption.bold())
                .foregroundStyle(Color.accentColor)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 4)
            Text(eval.map { String(format: "黑 %.1f : 白 %.1f", $0.blackEstimate, $0.whiteEstimate) } ?? "黑 -- : 白 --")
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(eval.map { "黑胜率 \(Int(($0.blackWinRate * 100).rounded()))%" } ?? "黑胜率 --%")
                .font(.caption2.monospacedDigit().weight(.medium))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 10)
        .frame(height: 28)
        .background(Color.accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct iOSHintsStrip: View {
    let viewModel: GameViewModel

    var body: some View {
        HStack(spacing: 6) {
            Text("AI 选点")
                .font(.caption2.bold())
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
            ForEach(viewModel.currentHints) { hint in
                let coord = hint.point.toGTP(boardSize: viewModel.game.boardSize.rawValue)
                let pct = Int((hint.winRate * 100).rounded())
                Button {
                    viewModel.playHuman(at: hint.point)
                } label: {
                    Text("\(hint.rank). \(coord) \(pct)%")
                        .font(.caption2.monospacedDigit().weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 4)
                        .frame(maxWidth: .infinity)
                        .background(
                            (hint.rank == 1 ? Color.green : Color.blue).opacity(0.14),
                            in: RoundedRectangle(cornerRadius: 7)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct iOSJosekiStrip: View {
    let joseki: JosekiInfo

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "book.closed.fill")
                .font(.caption2)
                .foregroundStyle(Color.accentColor)
            Text("\(joseki.title)：\(joseki.description)")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.accentColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct iOSWinRateStrip: View {
    let viewModel: GameViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("黑方胜率趋势")
                    .font(.caption2.bold())
                Spacer()
                if let last = viewModel.winRateHistory.last {
                    Text("黑 \(Int((last * 100).rounded()))%")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
            GeometryReader { geo in
                Canvas { context, size in
                    let pts = viewModel.winRateHistory
                    guard pts.count > 1 else { return }

                    let midY = size.height / 2
                    var mid = Path()
                    mid.move(to: CGPoint(x: 0, y: midY))
                    mid.addLine(to: CGPoint(x: size.width, y: midY))
                    context.stroke(mid, with: .color(.secondary.opacity(0.25)), style: StrokeStyle(lineWidth: 0.8, dash: [4, 3]))

                    var path = Path()
                    var area = Path()
                    let denom = CGFloat(max(1, pts.count - 1))
                    for (idx, val) in pts.enumerated() {
                        let x = size.width * CGFloat(idx) / denom
                        let y = size.height * (1.0 - CGFloat(val))
                        if idx == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                            area.move(to: CGPoint(x: x, y: size.height))
                            area.addLine(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                            area.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                    area.addLine(to: CGPoint(x: size.width, y: size.height))
                    area.closeSubpath()
                    context.fill(
                        area,
                        with: .linearGradient(
                            Gradient(colors: [Color.accentColor.opacity(0.24), Color.accentColor.opacity(0.03)]),
                            startPoint: .zero,
                            endPoint: CGPoint(x: 0, y: size.height)
                        )
                    )
                    context.stroke(path, with: .color(Color.accentColor), lineWidth: 2)

                    for idx in 1..<pts.count {
                        let delta = abs(pts[idx] - pts[idx - 1])
                        if delta >= 0.08 {
                            let sx = size.width * CGFloat(idx) / denom
                            let sy = size.height * (1.0 - CGFloat(pts[idx]))
                            context.fill(Path(ellipseIn: CGRect(x: sx - 2.2, y: sy - 2.2, width: 4.4, height: 4.4)), with: .color(.orange.opacity(0.9)))
                        }
                    }

                    let activeIdx = min(viewModel.displayedMoveIndex, pts.count - 1)
                    let ax = size.width * CGFloat(activeIdx) / denom
                    let ay = size.height * (1.0 - CGFloat(pts[activeIdx]))
                    var cursor = Path()
                    cursor.move(to: CGPoint(x: ax, y: 0))
                    cursor.addLine(to: CGPoint(x: ax, y: size.height))
                    context.stroke(cursor, with: .color(Color.accentColor.opacity(0.45)), lineWidth: 1)

                    let dotRect = CGRect(x: ax - 3.5, y: ay - 3.5, width: 7, height: 7)
                    context.fill(Path(ellipseIn: dotRect), with: .color(Color.accentColor))
                    context.stroke(Path(ellipseIn: dotRect), with: .color(.white.opacity(0.85)), lineWidth: 1)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let count = viewModel.winRateHistory.count
                            guard count > 1, geo.size.width > 0 else { return }
                            let ratio = min(max(value.location.x / geo.size.width, 0), 1)
                            let target = Int((ratio * CGFloat(count - 1)).rounded())
                            viewModel.jumpToMove(target)
                        }
                )
            }
            .frame(height: 36)
        }
        .padding(8)
        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
    }
}

private struct iOSControlsPanel: View {
    @Bindable var viewModel: GameViewModel
    let onImportSGF: () -> Void
    let onExportSGF: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            GroupBox("对局设置") {
                VStack(alignment: .leading, spacing: 10) {
                    Picker("模式", selection: $viewModel.gameMode) {
                        ForEach(GameMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    if viewModel.gameMode == .humanVsAI {
                        HStack(spacing: 8) {
                            Picker("执棋", selection: $viewModel.humanColor) {
                                Text("执黑").tag(StoneColor.black)
                                Text("执白").tag(StoneColor.white)
                            }
                            .pickerStyle(.segmented)

                            Button("随机") {
                                let color: StoneColor = Bool.random() ? .black : .white
                                viewModel.startNewGame(
                                    size: viewModel.game.boardSize,
                                    humanColor: color,
                                    difficulty: viewModel.aiDifficulty,
                                    style: viewModel.aiStyle,
                                    mode: .humanVsAI,
                                    handicap: 0,
                                    statusMessage: "随机执手：你执\(color.displayName)"
                                )
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }

                        Picker("AI 棋力", selection: $viewModel.aiDifficulty) {
                            ForEach(AIDifficulty.allCases) { diff in
                                Text(diff.rawValue).tag(diff)
                            }
                        }

                        Picker("棋风", selection: $viewModel.aiStyle) {
                            ForEach(AIStyle.allCases) { style in
                                Text(style.rawValue).tag(style)
                            }
                        }
                    }
                }
                .padding(.top, 4)
            }

            GroupBox("棋盘与辅助") {
                VStack(alignment: .leading, spacing: 8) {
                    Picker("棋盘主题", selection: $viewModel.boardTheme) {
                        ForEach(BoardTheme.allCases) { theme in
                            Text(theme.rawValue).tag(theme)
                        }
                    }
                    .pickerStyle(.segmented)

                    Toggle("防手滑（二次确认落子）", isOn: $viewModel.confirmBeforePlay)
                    Toggle("显示 AI 推荐选点", isOn: $viewModel.showHints)
                    Toggle("显示局势评估", isOn: $viewModel.showEvaluation)
                    Toggle("显示棋盘坐标", isOn: $viewModel.showCoordinates)
                    Toggle("显示手数（近10手限制）", isOn: $viewModel.showRecentMovesOnly)
                    Toggle("显示棋块气数", isOn: $viewModel.showLibertyOverlay)
                    Toggle("显示胜率曲线", isOn: $viewModel.showWinRateCurve)
                    Toggle("落子音效", isOn: $viewModel.soundEnabled)
                }
                .padding(.top, 4)
            }

            GroupBox("棋谱与题库") {
                VStack(spacing: 8) {
                    HStack {
                        Button("OGS 互动教程", action: { viewModel.showOGSTutorialSheet = true })
                            .buttonStyle(.bordered)
                        Button("死活题库", action: { viewModel.showPuzzlesSheet = true })
                            .buttonStyle(.bordered)
                        Button("名局赏析", action: { viewModel.showClassicGamesSheet = true })
                            .buttonStyle(.bordered)
                    }
                    HStack {
                        Button("导入 SGF", action: onImportSGF)
                            .buttonStyle(.bordered)
                        Button("导出 SGF", action: onExportSGF)
                            .buttonStyle(.bordered)
                    }
                }
                .padding(.top, 4)
            }
        }
    }
}
