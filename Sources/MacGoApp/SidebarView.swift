import GoCore
import SwiftUI

struct SidebarView: View {
    @Bindable var viewModel: GameViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            headerSection

            playersSection

            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    if let puzzle = viewModel.activePuzzle {
                        puzzleSection(puzzle)
                    }

                    if viewModel.showEvaluation, let eval = viewModel.currentEvaluation {
                        evaluationSection(eval)
                    }

                    if viewModel.showHints && viewModel.isHumanTurn {
                        hintsSection
                    }

                    if let joseki = viewModel.currentJoseki {
                        josekiSection(joseki)
                    }

                    statusSection

                    if case .scoring = viewModel.game.status {
                        scoringSection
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
        .frame(width: 300)
        .background(.regularMaterial)
    }

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("MacGo 围棋")
                    .font(.title2.bold())
                Text("\(viewModel.game.boardSize.displayName) · 贴 \(String(format: "%.1f", viewModel.game.komi)) 目")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("第 \(viewModel.game.history.count) 手")
                .font(.subheadline.monospacedDigit().weight(.medium))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.secondary.opacity(0.14), in: Capsule())
        }
    }

    private var playersSection: some View {
        VStack(spacing: 8) {
            playerCard(
                color: .black,
                title: blackTitle,
                subtitle: blackSubtitle,
                captures: viewModel.displayedBoard.blackCaptures,
                elapsedSeconds: viewModel.blackElapsedSeconds,
                isActive: isTurn(.black)
            )
            playerCard(
                color: .white,
                title: whiteTitle,
                subtitle: whiteSubtitle,
                captures: viewModel.displayedBoard.whiteCaptures,
                elapsedSeconds: viewModel.whiteElapsedSeconds,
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
        if viewModel.customBlackName != nil { return "棋谱执黑" }
        return viewModel.gameMode == .humanVsHuman ? "本地对弈" : (viewModel.humanColor == .black ? "先手" : engineLabel)
    }

    private var whiteSubtitle: String {
        if viewModel.customWhiteName != nil { return "棋谱执白" }
        return viewModel.gameMode == .humanVsHuman ? "本地对弈" : (viewModel.humanColor == .white ? "后手" : engineLabel)
    }

    private var engineLabel: String {
        if viewModel.useGTPEngine { return "GTP 引擎" }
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

    private func playerCard(color: StoneColor, title: String, subtitle: String, captures: Int, elapsedSeconds: Int, isActive: Bool) -> some View {
        HStack(spacing: 10) {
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
                        Text(formatClock(elapsedSeconds))
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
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
                .stroke(isActive ? Color.accentColor.opacity(0.6) : Color.clear, lineWidth: 1.5)
        )
    }

    private func evaluationSection(_ eval: PositionEvaluation) -> some View {
        let blackPct = Int((eval.blackWinRate * 100).rounded())
        let whitePct = 100 - blackPct
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("形势判断")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text(eval.leadDescription)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.accentColor)
            }

            GeometryReader { geo in
                HStack(spacing: 0) {
                    Rectangle()
                        .fill(Color.black.opacity(0.85))
                        .frame(width: geo.size.width * eval.blackWinRate)
                    Rectangle()
                        .fill(Color.white)
                }
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color.gray.opacity(0.4), lineWidth: 0.8))
            }
            .frame(height: 10)

            HStack {
                Text("黑 \(blackPct)%")
                Spacer()
                Text("白 \(whitePct)%")
            }
            .font(.caption2.monospacedDigit())
            .foregroundStyle(.secondary)
        }
        .padding(10)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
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

            if viewModel.currentHints.isEmpty {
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
            case .failed(let msg):
                Text(msg)
                    .font(.caption)
                    .foregroundStyle(.red)
            default:
                Text("提示：\(puzzle.hint)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 6) {
                Button("重试本题") { viewModel.retryPuzzle() }
                    .buttonStyle(.bordered)
                Button("退出闯关") { viewModel.exitPuzzleMode() }
                    .buttonStyle(.bordered)
            }
            .controlSize(.small)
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
        let summary = viewModel.game.currentScoreSummary()
        return VStack(alignment: .leading, spacing: 8) {
            Text("终局点目（点击棋盘死子切换）")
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
                Text("当前判定：\(summary.formattedResult)")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.accentColor)
                    .padding(.top, 2)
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

                Button("继续对局") {
                    viewModel.resumeFromScoring()
                }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity)
            }

            Button("确认终局") {
                viewModel.finalizeScoring()
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)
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
                    viewModel.resignGame()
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
                    viewModel.showHistorySheet = true
                } label: {
                    Label("历史(\(viewModel.historyStore.records.count))", systemImage: "clock.arrow.circlepath")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)

            HStack(spacing: 6) {
                Button {
                    viewModel.showAcademySheet = true
                } label: {
                    Label("围棋教学", systemImage: "graduationcap.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.indigo)

                Menu {
                    Button("导入 SGF 棋谱...") { viewModel.importSGF() }
                    Button("导出 SGF 棋谱...") { viewModel.exportSGF() }
                    Divider()
                    Button("AI 与 GTP 引擎设置...") { viewModel.showSettingsSheet = true }
                } label: {
                    Label("更多", systemImage: "ellipsis.circle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .controlSize(.small)
        }
    }
}
