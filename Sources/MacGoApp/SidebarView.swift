import GoCore
import SwiftUI

struct SidebarView: View {
    @Bindable var viewModel: GameViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            headerSection

            Divider()

            playersSection

            if viewModel.showEvaluation, let eval = viewModel.currentEvaluation {
                evaluationSection(eval)
            }

            if viewModel.showHints && viewModel.isHumanTurn {
                hintsSection
            }

            statusSection

            if case .scoring = viewModel.game.status {
                scoringSection
            } else {
                controlsSection
            }

            Divider()

            preferencesSection

            Divider()

            historyAndReplaySection

            fileAndEngineSection
        }
        .padding(16)
        .frame(width: 280)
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
                title: viewModel.humanColor == .black ? "玩家（执黑）" : "AI（执黑）",
                subtitle: viewModel.humanColor == .black ? "先手" : engineLabel,
                captures: viewModel.game.board.blackCaptures,
                isActive: isTurn(.black)
            )
            playerCard(
                color: .white,
                title: viewModel.humanColor == .white ? "玩家（执白）" : "AI（执白）",
                subtitle: viewModel.humanColor == .white ? "后手" : engineLabel,
                captures: viewModel.game.board.whiteCaptures,
                isActive: isTurn(.white)
            )
        }
    }

    private var engineLabel: String {
        viewModel.useGTPEngine ? "GTP 引擎" : "内置 \(viewModel.aiDifficulty.rawValue)"
    }

    private func isTurn(_ color: StoneColor) -> Bool {
        if case .playing = viewModel.game.status {
            return viewModel.game.currentTurn == color
        }
        return false
    }

    private func playerCard(color: StoneColor, title: String, subtitle: String, captures: Int, isActive: Bool) -> some View {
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
                Text("提子 \(captures)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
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
                Button("确认终局") {
                    viewModel.finalizeScoring()
                }
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)

                Button("继续对局") {
                    viewModel.resumeFromScoring()
                }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity)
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

    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle("AI 指导（推荐落点）", isOn: $viewModel.showHints)
            Toggle("形势判断", isOn: $viewModel.showEvaluation)
            Toggle("显示坐标", isOn: $viewModel.showCoordinates)
            Toggle("显示手数", isOn: $viewModel.showMoveNumbers)
            Toggle("落子音效", isOn: $viewModel.soundEnabled)
        }
        .font(.subheadline)
        .toggleStyle(.switch)
        .controlSize(.small)
    }

    private var historyAndReplaySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("下棋记录与复盘")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(viewModel.displayedMoveIndex) / \(viewModel.game.history.count)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 4) {
                Button { viewModel.jumpToStart() } label: {
                    Image(systemName: "backward.end.fill")
                }
                .disabled(viewModel.displayedMoveIndex == 0)

                Button { viewModel.stepBackward() } label: {
                    Image(systemName: "chevron.left")
                }
                .disabled(viewModel.displayedMoveIndex == 0)

                Spacer()

                if viewModel.isReviewing {
                    Button("从此步续下") {
                        viewModel.resumeFromReviewedMove()
                    }
                    .font(.caption)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.mini)
                }

                Spacer()

                Button { viewModel.stepForward() } label: {
                    Image(systemName: "chevron.right")
                }
                .disabled(viewModel.displayedMoveIndex >= viewModel.game.history.count)

                Button { viewModel.jumpToEnd() } label: {
                    Image(systemName: "forward.end.fill")
                }
                .disabled(viewModel.displayedMoveIndex >= viewModel.game.history.count)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 3) {
                        if viewModel.game.history.isEmpty {
                            Text("暂无落子记录")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.vertical, 16)
                        } else {
                            ForEach(viewModel.game.history) { record in
                                let isSelected = viewModel.displayedMoveIndex == record.id
                                Button {
                                    viewModel.jumpToMove(record.id)
                                } label: {
                                    HStack(spacing: 6) {
                                        Text("#\(record.id)")
                                            .font(.caption2.monospacedDigit())
                                            .foregroundStyle(.secondary)
                                            .frame(width: 28, alignment: .leading)

                                        Circle()
                                            .fill(record.color == .black ? Color.black : Color.white)
                                            .overlay(Circle().stroke(Color.gray.opacity(0.5), lineWidth: 0.7))
                                            .frame(width: 10, height: 10)

                                        Text(moveLabel(record.move))
                                            .font(.caption.monospaced())
                                            .foregroundStyle(.primary)

                                        Spacer()

                                        if record.capturedCount > 0 {
                                            Text("提\(record.capturedCount)")
                                                .font(.caption2)
                                                .foregroundStyle(.orange)
                                        }
                                    }
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(
                                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                                            .fill(isSelected ? Color.accentColor.opacity(0.18) : Color.clear)
                                    )
                                }
                                .buttonStyle(.plain)
                                .id(record.id)
                            }
                        }
                    }
                }
                .frame(minHeight: 110, maxHeight: .infinity)
                .background(Color.primary.opacity(0.03), in: RoundedRectangle(cornerRadius: 8))
                .onChange(of: viewModel.game.history.count) { _, newCount in
                    if !viewModel.isReviewing && newCount > 0 {
                        withAnimation {
                            proxy.scrollTo(newCount, anchor: .bottom)
                        }
                    }
                }
            }
        }
    }

    private func moveLabel(_ move: Move) -> String {
        switch move {
        case .play(let pt):
            return pt.toGTP(boardSize: viewModel.game.boardSize.rawValue)
        case .pass:
            return "虚着"
        case .resign:
            return "认输"
        }
    }

    private var fileAndEngineSection: some View {
        VStack(spacing: 8) {
            Button {
                viewModel.showHistorySheet = true
            } label: {
                Label("历史对局记录（\(viewModel.historyStore.records.count)）", systemImage: "clock.arrow.circlepath")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            HStack(spacing: 8) {
                Button("导入 SGF") {
                    viewModel.importSGF()
                }
                .frame(maxWidth: .infinity)

                Button("导出 SGF") {
                    viewModel.exportSGF()
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            Button {
                viewModel.showSettingsSheet = true
            } label: {
                Label("AI 与 GTP 引擎设置", systemImage: "cpu")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
    }
}
