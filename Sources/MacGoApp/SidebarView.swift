import GoCore
import SwiftUI

struct SidebarView: View {
    @Bindable var viewModel: GameViewModel
    var panelWidth: CGFloat? = 300
    @State private var showResignConfirm = false
    @State private var showSavedPhotoPreview = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            headerSection

            playersSection

            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    if let puzzle = viewModel.activePuzzle {
                        puzzleSection(puzzle)
                    }

                    evaluationSection(eval: viewModel.showEvaluation ? viewModel.currentEvaluation : nil, isEnabled: viewModel.showEvaluation)

                    if viewModel.showHints && (viewModel.isHumanTurn || viewModel.isLANMatchActive) {
                        hintsSection
                    }

                    if let joseki = viewModel.currentJoseki {
                        josekiSection(joseki)
                    }

                    if let sticky = viewModel.displayedStickyComment {
                        commentarySection(sticky)
                    }

                    statusSection

                    if case .scoring = viewModel.game.status {
                        scoringSection
                    } else if case .finished(_, let reason) = viewModel.game.status,
                              !viewModel.game.deadStones.isEmpty || reason.contains("目") || viewModel.isPhotoRecord {
                        finishedScoringSection(reason: reason)
                        controlsSection
                    } else {
                        controlsSection
                    }

                    Divider()

                    preferencesSection
                }
                .padding(.vertical, 2)
            }
            .scrollIndicators(.hidden)

            Divider()

            fileAndEngineSection
        }
        .padding(14)
        .frame(width: panelWidth)
        .background(.regularMaterial)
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
    }

    private func commentarySection(_ sticky: (moveIndex: Int, text: String, isExactMove: Bool)) -> some View {
        let badgeText = sticky.moveIndex == 0
            ? "导读"
            : (sticky.isExactMove ? "第 \(sticky.moveIndex) 手" : "第 \(sticky.moveIndex) 手（延续）")
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label("棋局解说 / 笔记", systemImage: "text.bubble.fill")
                    .font(.caption.bold())
                    .foregroundStyle(Color.accentColor)
                Text(badgeText)
                    .font(.caption2)
                    .foregroundStyle(sticky.isExactMove ? Color.accentColor : .secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.accentColor.opacity(sticky.isExactMove ? 0.14 : 0.08), in: Capsule())
                Spacer()
                if viewModel.commentedMoveIndices.count > 1 {
                    Button("下一解说") {
                        viewModel.jumpToNextCommentedMove()
                    }
                    .font(.caption2)
                    .buttonStyle(.plain)
                    .foregroundStyle(Color.accentColor)
                }
            }

            Text(sticky.text)
                .font(.caption)
                .foregroundStyle(.primary.opacity(0.92))
                .fixedSize(horizontal: false, vertical: true)
                .animation(nil, value: sticky.text)
        }
        .padding(10)
        .frame(maxWidth: .infinity, minHeight: 74, alignment: .topLeading)
        .background(Color.accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 8))
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("MacGo 围棋")
                        .font(.title2.bold())
                    Text("\(viewModel.game.boardSize.displayName) · 贴 \(String(format: "%.1f", viewModel.game.komi)) 目")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    viewModel.isShowingHome = true
                } label: {
                    Image(systemName: "house")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .help("返回玄关首页")

                Text("第 \(viewModel.game.history.count) 手")
                    .font(.subheadline.monospacedDigit().weight(.medium))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.secondary.opacity(0.14), in: Capsule())
            }
            if let lastLabel = viewModel.displayedLastMoveLabel {
                Text("最新落点：\(lastLabel)")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var playersSection: some View {
        VStack(spacing: 8) {
            playerCard(
                color: .black,
                title: blackTitle,
                subtitle: blackSubtitle,
                captures: viewModel.displayedBoard.blackCaptures,
                clock: viewModel.blackClock,
                isActive: isTurn(.black)
            )
            playerCard(
                color: .white,
                title: whiteTitle,
                subtitle: whiteSubtitle,
                captures: viewModel.displayedBoard.whiteCaptures,
                clock: viewModel.whiteClock,
                isActive: isTurn(.white)
            )
        }
    }

    private var blackTitle: String {
        if let name = viewModel.customBlackName {
            return "执黑：\(name)"
        }
        return viewModel.gameMode == .humanVsHuman ? "黑方（玩家）" : (viewModel.humanColor == .black ? "玩家（执黑）" : "AI（执黑）")
    }

    private var whiteTitle: String {
        if let name = viewModel.customWhiteName {
            return "执白：\(name)"
        }
        return viewModel.gameMode == .humanVsHuman ? "白方（玩家）" : (viewModel.humanColor == .white ? "玩家（执白）" : "AI（执白）")
    }

    private var blackSubtitle: String {
        if viewModel.isLANMatchActive {
            return viewModel.lanLocalColor == .black ? "我方（内网联机）" : "对手（内网联机）"
        }
        if viewModel.customBlackName != nil { return "棋谱执黑" }
        return viewModel.gameMode == .humanVsHuman ? "本地对弈" : (viewModel.humanColor == .black ? "先手" : engineLabel)
    }

    private var whiteSubtitle: String {
        if viewModel.isLANMatchActive {
            return viewModel.lanLocalColor == .white ? "我方（内网联机）" : "对手（内网联机）"
        }
        if viewModel.customWhiteName != nil { return "棋谱执白" }
        return viewModel.gameMode == .humanVsHuman ? "本地对弈" : (viewModel.humanColor == .white ? "后手" : engineLabel)
    }

    private var engineLabel: String {
        if viewModel.useGTPEngine {
            return viewModel.isUsingKataGo
                ? "KataGo · \(viewModel.aiDifficulty.rawValue)"
                : "GTP · \(viewModel.aiDifficulty.rawValue)"
        }
        return viewModel.aiStyle == .balanced
            ? "内置 \(viewModel.aiDifficulty.rawValue)"
            : "\(viewModel.aiDifficulty.rawValue) · \(viewModel.aiStyle.shortName)"
    }

    private func isTurn(_ color: StoneColor) -> Bool {
        if case .playing = viewModel.game.status {
            return viewModel.game.currentTurn == color
        }
        return false
    }

    private func playerCard(color: StoneColor, title: String, subtitle: String, captures: Int, clock: PlayerClockState, isActive: Bool) -> some View {
        let clockColor: Color = {
            if clock.isUrgent && isActive { return .red }
            if clock.isInByoyomi { return .orange }
            return .secondary
        }()
        return HStack(spacing: 10) {
            Circle()
                .fill(color == .black ? Color.black : Color.white)
                .overlay(Circle().stroke(Color.gray.opacity(0.45), lineWidth: 1))
                .frame(width: 22, height: 22)

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 1) {
                HStack(spacing: 6) {
                    if viewModel.customBlackName == nil {
                        Text(clock.displayText)
                            .font(.caption.monospacedDigit().weight(clock.isInByoyomi ? .bold : .regular))
                            .foregroundStyle(clockColor)
                    }
                    Text("提子 \(captures)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                if isActive {
                    Text(viewModel.isAIThinking && color == viewModel.aiColor ? "思考中..." : "轮次")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(isActive ? Color.accentColor.opacity(0.10) : Color.primary.opacity(0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(
                    isActive
                        ? (clock.isUrgent ? Color.red.opacity(0.75) : Color.accentColor.opacity(0.6))
                        : Color.clear,
                    lineWidth: 1.5
                )
        )
    }

    private func evaluationSection(eval: PositionEvaluation?, isEnabled: Bool) -> some View {
        let blackRatio = eval?.blackWinRate ?? 0.5
        let blackPctText = eval.map { "\(Int(($0.blackWinRate * 100).rounded()))%" } ?? "--%"
        let whitePctText = eval.map { "\(100 - Int(($0.blackWinRate * 100).rounded()))%" } ?? "--%"
        let estimateText = eval.map { String(format: "估值 %.1f : %.1f", $0.blackEstimate, $0.whiteEstimate) } ?? "估值 -- : --"
        let statusText: String = {
            if !isEnabled { return "未开启 · 点击开启" }
            return eval?.leadDescription ?? "计算中…"
        }()

        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("形势判断")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text(statusText)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(isEnabled ? Color.accentColor : Color.secondary)
                    .monospacedDigit()
                    .lineLimit(1)
            }

            GeometryReader { geo in
                HStack(spacing: 0) {
                    Rectangle()
                        .fill(isEnabled ? Color.black.opacity(0.85) : Color.secondary.opacity(0.22))
                        .frame(width: geo.size.width * blackRatio)
                    Rectangle()
                        .fill(isEnabled ? Color.white : Color.secondary.opacity(0.10))
                }
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color.gray.opacity(0.35), lineWidth: 0.8))
            }
            .frame(height: 10)

            HStack {
                Text("黑 \(blackPctText)")
                Spacer()
                Text(estimateText)
                    .foregroundStyle(.tertiary)
                Spacer()
                Text("白 \(whitePctText)")
            }
            .font(.caption2.monospacedDigit())
            .foregroundStyle(.secondary)
            .lineLimit(1)
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .frame(height: 68)
        .background(Color.primary.opacity(isEnabled ? 0.04 : 0.025), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .onTapGesture {
            viewModel.showEvaluation.toggle()
        }
    }

    private var hintsSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("AI 指导推荐")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                if viewModel.isThinkingHints {
                    ProgressView().controlSize(.mini)
                }
            }

            if !viewModel.isHumanTurn {
                Text("等待对方落子，轮到你时将自动给出 AI 推荐选点。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if viewModel.currentHints.isEmpty {
                Text("正在分析最佳落点...")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                HStack(spacing: 6) {
                    ForEach(viewModel.currentHints) { hint in
                        let pct = Int((hint.winRate * 100).rounded())
                        let coord = hint.point.toGTP(boardSize: viewModel.game.boardSize.rawValue)
                        Button {
                            viewModel.playHuman(at: hint.point)
                        } label: {
                            VStack(spacing: 2) {
                                Text("\(hint.rank). \(coord)")
                                    .font(.caption.monospaced().weight(.semibold))
                                Text("\(pct)%")
                                    .font(.caption2.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 5)
                            .background(
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .fill(hint.rank == 1 ? Color.green.opacity(0.16) : Color.blue.opacity(0.12))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(10)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func puzzleSection(_ puzzle: TsumegoPuzzle) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("死活闯关：\(puzzle.title)")
                    .font(.caption.weight(.bold))
                Spacer()
                if viewModel.puzzleStreak >= 2 {
                    Text("连胜 \(viewModel.puzzleStreak)")
                        .font(.caption2.bold())
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Color.green.opacity(0.18), in: Capsule())
                        .foregroundStyle(.green)
                }
                if viewModel.mistakePuzzleIDs.contains(puzzle.id) {
                    Text("错题")
                        .font(.caption2.bold())
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Color.orange.opacity(0.18), in: Capsule())
                        .foregroundStyle(.orange)
                }
                Text("\(viewModel.solvedPuzzleIDs.count)/\(TsumegoLibrary.all.count)")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
                Text(puzzle.goal)
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.accentColor.opacity(0.15), in: Capsule())
            }

            switch viewModel.puzzleStatus {
            case .solved:
                Text("解答正确！已掌握本题要点。")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.green)
            case .demonstrating(let msg):
                Text(msg)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.accentColor)
            case .failed(let msg):
                Text(msg)
                    .font(.caption)
                    .foregroundStyle(.orange)
            default:
                Text("提示：\(puzzle.readableHint)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            if let note = viewModel.puzzleWalkthroughNote {
                Text(note)
                    .font(.caption2)
                    .foregroundStyle(.primary)
                    .padding(7)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.accentColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 6))
            }

            if !viewModel.puzzleWalkthroughSteps.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("演练手顺（点击任意一手定位棋盘）：")
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(viewModel.puzzleWalkthroughSteps) { step in
                                let isActive = viewModel.displayedMoveIndex == step.moveNumber
                                Button("\(step.moveNumber). \(step.color.displayName)\(step.coord)") {
                                    viewModel.selectWalkthroughStep(step)
                                }
                                .buttonStyle(.bordered)
                                .tint(isActive ? .accentColor : .secondary)
                                .controlSize(.mini)
                            }
                        }
                    }
                }
            }

            if let summary = viewModel.puzzleActiveSummary {
                Text(summary)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 6) {
                Button("重试本题") { viewModel.retryPuzzle() }
                    .buttonStyle(.bordered)
                if viewModel.puzzleStatus == .solving {
                    Button("提示一手") { viewModel.revealPuzzleHint() }
                        .buttonStyle(.bordered)
                }
                Button("完整演练") { viewModel.demonstratePuzzleSolution() }
                    .buttonStyle(.bordered)
                if viewModel.puzzleStatus == .solved, viewModel.nextPuzzleCandidate != nil {
                    Button("下一题 →") { viewModel.startNextPuzzle() }
                        .buttonStyle(.borderedProminent)
                }
                if let mistakePuzzle = TsumegoLibrary.all.first(where: { viewModel.mistakePuzzleIDs.contains($0.id) && $0.id != puzzle.id }) {
                    Button("错题(\(viewModel.mistakePuzzleIDs.count))") {
                        viewModel.startPuzzle(mistakePuzzle)
                    }
                    .buttonStyle(.bordered)
                    .tint(.orange)
                }
                Button("随机") { viewModel.startRandomPuzzle() }
                    .buttonStyle(.bordered)
                Button("退出") { viewModel.exitPuzzleMode() }
                    .buttonStyle(.bordered)
            }
            .controlSize(.small)

            let branches = puzzle.readableWrongBranches
            if !branches.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("常见误区反击演示：")
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                    ForEach(branches.indices, id: \.self) { idx in
                        let branch = branches[idx]
                        Button {
                            viewModel.demonstrateWrongBranch(branch)
                        } label: {
                            Label(branch.label, systemImage: "exclamationmark.triangle")
                                .font(.caption2)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                    }
                }
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.indigo.opacity(0.10), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func josekiSection(_ joseki: JosekiInfo) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: "book.closed.fill")
                    .font(.caption)
                    .foregroundStyle(Color.accentColor)
                Text("当前定式：\(joseki.title)")
                    .font(.caption.weight(.semibold))
            }
            Text(joseki.description)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.accentColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    @ViewBuilder
    private var statusSection: some View {
        if viewModel.isAIThinking {
            HStack(spacing: 8) {
                ProgressView()
                    .controlSize(.small)
                Text("AI 正在计算落子...")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 4)
        }

        if let err = viewModel.errorMessage {
            Text(err)
                .font(.caption)
                .foregroundStyle(.red)
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
        } else if let banner = viewModel.statusBanner {
            Text(banner)
                .font(.caption.weight(.medium))
                .foregroundStyle(.primary)
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
        }
    }

    private var scoringSection: some View {
        let display = viewModel.activeScoringDisplay
        let summary = display.summary
        return VStack(alignment: .leading, spacing: 8) {
            Text(display.isAIEstimated ? "AI 智能数子（点击棋盘死子切换）" : "终局点目（点击棋盘死子切换）")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            if viewModel.isPhotoRecord {
                Picker("先手假设", selection: Binding(
                    get: { viewModel.game.currentTurn },
                    set: { viewModel.setScoringTurn($0) }
                )) {
                    Text("黑先").tag(StoneColor.black)
                    Text("白先").tag(StoneColor.white)
                }
                .pickerStyle(.segmented)

                HStack(spacing: 6) {
                    Button {
                        viewModel.generatePhotoContinuation(maxMoves: 10)
                    } label: {
                        if viewModel.isGeneratingContinuation {
                            HStack(spacing: 4) {
                                ProgressView().controlSize(.small)
                                Text("推演中...")
                            }
                            .frame(maxWidth: .infinity)
                        } else {
                            Label("AI 续下", systemImage: "sparkles")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .buttonStyle(.bordered)
                    .disabled(viewModel.isGeneratingContinuation)

                    if !viewModel.photoContinuationSteps.isEmpty {
                        Button("上盘演练") {
                            viewModel.previewPhotoContinuation()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }

                if !viewModel.photoContinuationSteps.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(viewModel.photoContinuationSteps.map {
                            "\($0.stepNumber).\($0.color == .black ? "黑" : "白") \($0.coordLabel)"
                        }.joined(separator: "  "))
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        if let last = viewModel.photoContinuationSteps.last {
                            Text("推演末手：\(last.leadText)")
                                .font(.caption2.bold())
                                .foregroundStyle(Color.accentColor)
                        }
                    }
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.accentColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("黑方总目数：")
                    Spacer()
                    Text(String(format: "%.1f", summary.blackTotal)).monospacedDigit()
                }
                HStack {
                    Text("白方总目数：")
                    Spacer()
                    Text(String(format: "%.1f", summary.whiteTotal)).monospacedDigit()
                }
                Text("当前判定：\(summary.formattedResult)")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.accentColor)
                    .padding(.top, 2)
                if let gtpScore = viewModel.gtpPhotoScoreText {
                    Text("KataGo 终局判定：\(gtpScore)")
                        .font(.caption.bold())
                        .foregroundStyle(.orange)
                }
            }
            .font(.caption)
            .padding(10)
            .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 8))

            HStack(spacing: 8) {
                Button("自动标死子") {
                    viewModel.autoMarkDeadStones()
                }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity)

                Button("清空死子") {
                    viewModel.clearDeadStones()
                }
                .buttonStyle(.bordered)
                .disabled(viewModel.game.deadStones.isEmpty)
                .frame(maxWidth: .infinity)
            }

            Button("继续对局") {
                viewModel.resumeFromScoring()
            }
            .buttonStyle(.bordered)
            .frame(maxWidth: .infinity)

            Button("确认终局") {
                viewModel.finalizeScoring()
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)

            if viewModel.currentPhotoURL != nil {
                Button {
                    showSavedPhotoPreview = true
                } label: {
                    Label("查看拍照原图", systemImage: "photo")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private func finishedScoringSection(reason: String) -> some View {
        let summary = viewModel.game.currentScoreSummary()
        return VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.isPhotoRecord ? "拍照数子结果" : "终局数子结果")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("黑方总目数：")
                    Spacer()
                    Text(String(format: "%.1f", summary.blackTotal)).monospacedDigit()
                }
                HStack {
                    Text("白方总目数：")
                    Spacer()
                    Text(String(format: "%.1f", summary.whiteTotal)).monospacedDigit()
                }
                Text("结果：\(reason)")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.accentColor)
                    .padding(.top, 2)
            }
            .font(.caption)
            .padding(10)
            .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 8))

            HStack(spacing: 8) {
                Button("重调死子") {
                    viewModel.reenterScoringMode()
                }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity)

                if viewModel.currentPhotoURL != nil {
                    Button("查看原图") {
                        showSavedPhotoPreview = true
                    }
                    .buttonStyle(.bordered)
                    .frame(maxWidth: .infinity)

                    Menu("重新识别") {
                        Button("一键重新识别") {
                            viewModel.reRecognizeCurrentPhotoRecord()
                        }
                        Button("调整四角重识…") {
                            viewModel.openPhotoCornerAdjustmentForCurrentRecord()
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private var controlsSection: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Button {
                    viewModel.passTurn()
                } label: {
                    Label("虚着", systemImage: "forward.end")
                        .frame(maxWidth: .infinity)
                }
                .disabled(!viewModel.isHumanTurn)

                Button {
                    viewModel.undoMove()
                } label: {
                    Label("悔棋", systemImage: "arrow.uturn.backward")
                        .frame(maxWidth: .infinity)
                }
                .disabled(!viewModel.game.canUndo)
            }

            HStack(spacing: 8) {
                Button {
                    viewModel.enterScoringMode()
                } label: {
                    Label("终局点目", systemImage: "square.grid.3x3")
                        .frame(maxWidth: .infinity)
                }
                .disabled({
                    if case .playing = viewModel.game.status { return false }
                    return true
                }())

                Button {
                    viewModel.showPhotoBoardSheet = true
                } label: {
                    Label("识图数子", systemImage: "camera.viewfinder")
                        .frame(maxWidth: .infinity)
                }
            }

            HStack(spacing: 8) {
                Button {
                    showResignConfirm = true
                } label: {
                    Label("认输", systemImage: "flag")
                        .frame(maxWidth: .infinity)
                }
                .disabled({
                    if case .playing = viewModel.game.status { return false }
                    return true
                }())

                Button {
                    viewModel.showNewGameSheet = true
                } label: {
                    Label("新对局", systemImage: "plus.circle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .buttonStyle(.bordered)
    }

    private func formatClock(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("辅助与显示")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)], spacing: 6) {
                toggleChip(title: "AI 指导", icon: "sparkles", isOn: $viewModel.showHints)
                toggleChip(title: "形势判断", icon: "chart.bar.xaxis", isOn: $viewModel.showEvaluation)
                toggleChip(title: "胜率曲线", icon: "waveform.path.ecg", isOn: $viewModel.showWinRateCurve)
                toggleChip(title: "叫吃提醒", icon: "exclamationmark.circle", isOn: $viewModel.showAtariAlert)
                toggleChip(title: "悬停看气", icon: "eye", isOn: $viewModel.showLibertyOverlay)
                toggleChip(title: "棋盘坐标", icon: "number.square", isOn: $viewModel.showCoordinates)
                toggleChip(title: "显示手数", icon: "list.number", isOn: $viewModel.showMoveNumbers)
                if viewModel.showMoveNumbers {
                    toggleChip(title: "仅近10手", icon: "10.square", isOn: $viewModel.showRecentMovesOnly)
                }
                toggleChip(title: "落子音效", icon: "speaker.wave.2", isOn: $viewModel.soundEnabled)
                toggleChip(title: "防手滑", icon: "hand.tap", isOn: $viewModel.confirmBeforePlay)
            }

            Picker("棋盘主题", selection: $viewModel.boardTheme) {
                ForEach(BoardTheme.allCases) { theme in
                    Text(theme.rawValue).tag(theme)
                }
            }
            .pickerStyle(.segmented)
            .controlSize(.small)
        }
    }

    private func toggleChip(title: String, icon: String, isOn: Binding<Bool>) -> some View {
        Button {
            isOn.wrappedValue.toggle()
        } label: {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.caption2)
                Text(title)
                    .font(.caption.weight(.medium))
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isOn.wrappedValue ? Color.accentColor.opacity(0.16) : Color.primary.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(isOn.wrappedValue ? Color.accentColor.opacity(0.65) : Color.clear, lineWidth: 1)
            )
            .foregroundStyle(isOn.wrappedValue ? Color.accentColor : Color.primary.opacity(0.8))
        }
        .buttonStyle(.plain)
    }

    private var fileAndEngineSection: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Button {
                    viewModel.showClassicGamesSheet = true
                } label: {
                    Label("经典棋谱", systemImage: "books.vertical")
                        .frame(maxWidth: .infinity)
                }

                Button {
                    viewModel.openHistory(filter: viewModel.isPhotoRecord ? .photo : .all)
                } label: {
                    Label("历史(\(viewModel.historyStore.records.count))", systemImage: "clock.arrow.circlepath")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)

            HStack(spacing: 6) {
                Button {
                    viewModel.showOGSTutorialSheet = true
                } label: {
                    Label("OGS 教程", systemImage: "graduationcap.fill")
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.teal)

                Button {
                    viewModel.showPuzzlesSheet = true
                } label: {
                    Label("死活题库", systemImage: "puzzlepiece.extension.fill")
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.indigo)
            }
            .controlSize(.small)

            HStack(spacing: 6) {
                Button {
                    viewModel.showLANLobbySheet = true
                } label: {
                    Label(viewModel.isLANMatchActive ? "已联机" : "内网联机", systemImage: "wifi")
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(viewModel.isLANMatchActive ? .green : .teal)

                Menu {
                    Button("从文件导入 SGF...") { viewModel.importSGF() }
                    Button("从剪贴板粘贴 SGF") { viewModel.importSGFFromClipboard() }
                    Divider()
                    Button("导出 SGF 文件...") { viewModel.exportSGF() }
                    Button("复制当前 SGF") { viewModel.copySGFToClipboard() }
                    Button("复制高清局面图") { viewModel.copyBoardSnapshotToClipboard() }
                    Divider()
                    #if os(macOS)
                    Button("AI 与 GTP 引擎设置...") { viewModel.showSettingsSheet = true }
                    #else
                    Button("AI 难度与棋风设置...") { viewModel.showSettingsSheet = true }
                    #endif
                } label: {
                    Label("更多", systemImage: "ellipsis.circle")
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .controlSize(.small)
        }
    }
}
