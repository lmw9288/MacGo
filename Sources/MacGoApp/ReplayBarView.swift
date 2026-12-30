import GoCore
import SwiftUI

struct ReplayBarView: View {
    @Bindable var viewModel: GameViewModel
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif
    @State private var showNoteEditor = false
    @State private var noteDraft = ""
    @State private var showDiagnosisSheet = false
    @State private var activeDiagnosis: ReviewDiagnosis?
    @State private var diagnosisTab: Int = 0
    @State private var showMoveJumpAlert = false
    @State private var moveJumpInput = ""

    private var isCompactWidth: Bool {
        #if os(iOS)
        horizontalSizeClass == .compact
        #else
        false
        #endif
    }

    private var totalMoves: Int {
        viewModel.game.history.count
    }

    private var currentMoveRecord: MoveRecord? {
        let idx = viewModel.displayedMoveIndex
        guard idx >= 1, idx <= totalMoves else { return nil }
        return viewModel.game.history[idx - 1]
    }

    private var activeComment: String? {
        viewModel.displayedComment
    }

    private var activeStickyComment: (moveIndex: Int, text: String, isExactMove: Bool)? {
        viewModel.displayedStickyComment
    }

    private var currentWinRateDeltaPercent: Double? {
        let idx = viewModel.displayedMoveIndex
        guard idx >= 1, idx < viewModel.winRateHistory.count else { return nil }
        let delta = (viewModel.winRateHistory[idx] - viewModel.winRateHistory[idx - 1]) * 100.0
        guard abs(delta) >= 0.5 else { return nil }
        return delta
    }

    var body: some View {
        VStack(spacing: 6) {
            if let liveID = viewModel.activeLiveGameID {
                ogsLiveWatchingBar(gameID: liveID)
            }

            if let lesson = viewModel.activeAcademyLesson {
                academyDemoBar(lesson)
            }

            if viewModel.showWinRateCurve && viewModel.winRateHistory.count >= 2 {
                winRateCurve
            }

            if isCompactWidth {
                if let sticky = activeStickyComment {
                    let badge = sticky.moveIndex == 0 ? "导读" : "第\(sticky.moveIndex)手"
                    HStack(alignment: .top, spacing: 6) {
                        Image(systemName: "text.bubble.fill")
                            .font(.caption)
                            .foregroundStyle(Color.accentColor)
                            .padding(.top, 2)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(badge)
                                .font(.caption2.bold())
                                .foregroundStyle(Color.accentColor)
                            ScrollView(.vertical, showsIndicators: true) {
                                Text(sticky.text)
                                    .font(.caption)
                                    .foregroundStyle(.primary.opacity(0.92))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 76, alignment: .topLeading)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.accentColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .transaction { $0.animation = nil }
                }

                compactControls
            } else {
                ViewThatFits(in: .horizontal) {
                    wideSingleRowControls
                        .frame(minWidth: 740)

                    VStack(spacing: 6) {
                        HStack(spacing: 8) {
                            wideNavButtons
                            wideTimelineSlider
                            wideForwardNavButtons
                            wideStatusInfo
                        }
                        HStack(spacing: 8) {
                            wideAnalysisButtons
                            Spacer(minLength: 6)
                            wideModeActions
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
        .sheet(isPresented: $showNoteEditor) {
            noteEditorSheet
        }
        .sheet(isPresented: $showDiagnosisSheet) {
            if let diag = activeDiagnosis {
                diagnosisSheet(diag)
            }
        }
        .alert("跳转到指定手数", isPresented: $showMoveJumpAlert) {
            TextField("手数 (0 ~ \(totalMoves))", text: $moveJumpInput)
                #if os(iOS)
                .keyboardType(.numberPad)
                #endif
            Button("跳转") {
                if let target = Int(moveJumpInput.trimmingCharacters(in: .whitespacesAndNewlines)) {
                    viewModel.jumpToMove(max(0, min(totalMoves, target)))
                }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("输入 0 ~ \(totalMoves) 之间的手数")
        }
    }

    private func diagnosisSheet(_ diag: ReviewDiagnosis) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("AI 整盘复盘诊断报告")
                        .font(.title3.bold())
                    Text("共 \(diag.totalMoves) 手 · 终局黑胜率参考 \(diag.finalBlackWinRatePercent)%（点击条目直达该手）")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            HStack(spacing: 8) {
                diagnosisMetricPill(label: "黑大失误(≥6%)", value: "\(diag.blackBlunderCount) 手", tint: diag.blackBlunderCount == 0 ? .green : .orange)
                diagnosisMetricPill(label: "白大失误(≥6%)", value: "\(diag.whiteBlunderCount) 手", tint: diag.whiteBlunderCount == 0 ? .green : .orange)
                diagnosisMetricPill(label: "平均手波动", value: String(format: "%.1f%%", diag.averageSwingPercent), tint: .accentColor)
            }

            VStack(spacing: 6) {
                if let p = diag.blackMaxGain { diagnosisRow(p, isPositiveForMover: true) }
                if let p = diag.blackWorstBlunder { diagnosisRow(p, isPositiveForMover: false) }
                if let p = diag.whiteMaxGain { diagnosisRow(p, isPositiveForMover: true) }
                if let p = diag.whiteWorstBlunder { diagnosisRow(p, isPositiveForMover: false) }
            }

            Divider()

            Picker("诊断列表", selection: $diagnosisTab) {
                Text("转折前 5").tag(0)
                Text("失误手清单 (\(diag.mistakePoints.count))").tag(1)
            }
            .pickerStyle(.segmented)

            ScrollView {
                VStack(spacing: 6) {
                    if diagnosisTab == 0 {
                        ForEach(diag.topTurningPoints) { tp in
                            let moverGain = tp.color == .black ? tp.deltaPercent : -tp.deltaPercent
                            diagnosisRow(tp, isPositiveForMover: moverGain >= 0)
                        }
                    } else if diag.mistakePoints.isEmpty {
                        Text("本局暂无明显失误手（未出现单手胜率下降 ≥ 4% 的着法）")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 16)
                    } else {
                        ForEach(diag.mistakePoints) { tp in
                            diagnosisRow(tp, isPositiveForMover: false)
                        }
                    }
                }
            }
            #if os(macOS)
            .frame(maxHeight: 220)
            #endif

            HStack {
                Button {
                    viewModel.copyDiagnosisReportToClipboard(diag)
                } label: {
                    Label("复制报告", systemImage: "doc.on.doc")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)

                Spacer()
                Button("关闭") { showDiagnosisSheet = false }
                    .keyboardShortcut(.cancelAction)
            }
        }
        .padding(18)
        #if os(macOS)
        .frame(width: 440)
        #else
        .presentationDetents([.medium, .large])
        #endif
    }

    private func diagnosisMetricPill(label: String, value: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.caption.monospacedDigit().bold())
                .foregroundStyle(tint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(tint.opacity(0.10), in: RoundedRectangle(cornerRadius: 8))
    }

    private func diagnosisRow(_ tp: ReviewTurningPoint, isPositiveForMover: Bool) -> some View {
        Button {
            viewModel.jumpToMove(tp.moveNumber)
            showDiagnosisSheet = false
        } label: {
            HStack(spacing: 8) {
                Circle()
                    .fill(tp.color == .black ? Color.black : Color.white)
                    .overlay(Circle().stroke(Color.gray.opacity(0.6), lineWidth: 0.8))
                    .frame(width: 11, height: 11)
                Text(tp.title)
                    .font(.caption.bold())
                Text("第 \(tp.moveNumber) 手 (\(tp.coord))")
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                Spacer()
                Text(String(format: "黑%+.1f%%", tp.deltaPercent))
                    .font(.caption2.monospacedDigit().bold())
                    .foregroundStyle(isPositiveForMover ? .green : .orange)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }

    private var noteEditorSheet: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(viewModel.displayedMoveIndex == 0 ? "编辑开局说明 (SGF C[...])" : "编辑第 \(viewModel.displayedMoveIndex) 手批注")
                .font(.headline)

            TextEditor(text: $noteDraft)
                .font(.callout)
                .frame(minHeight: 110)
                .padding(6)
                .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.primary.opacity(0.12), lineWidth: 1)
                )

            HStack {
                Button("清空") {
                    viewModel.saveCommentForDisplayedMove(nil)
                    showNoteEditor = false
                }
                .buttonStyle(.bordered)
                Spacer()
                Button("取消") { showNoteEditor = false }
                    .buttonStyle(.bordered)
                Button("保存批注") {
                    viewModel.saveCommentForDisplayedMove(noteDraft)
                    showNoteEditor = false
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(18)
        #if os(macOS)
        .frame(width: 400)
        #else
        .presentationDetents([.height(280), .medium])
        #endif
    }

    private var winRateCurve: some View {
        GeometryReader { geo in
            Canvas { context, size in
                let rates = viewModel.winRateHistory
                guard rates.count >= 2 else { return }

                let midY = size.height / 2
                var midLine = Path()
                midLine.move(to: CGPoint(x: 0, y: midY))
                midLine.addLine(to: CGPoint(x: size.width, y: midY))
                context.stroke(midLine, with: .color(.secondary.opacity(0.28)), style: StrokeStyle(lineWidth: 0.8, dash: [4, 3]))

                var line = Path()
                var area = Path()
                let denom = CGFloat(max(rates.count - 1, 1))
                for (idx, rate) in rates.enumerated() {
                    let x = size.width * CGFloat(idx) / denom
                    let y = size.height * (1.0 - CGFloat(rate))
                    if idx == 0 {
                        line.move(to: CGPoint(x: x, y: y))
                        area.move(to: CGPoint(x: x, y: size.height))
                        area.addLine(to: CGPoint(x: x, y: y))
                    } else {
                        line.addLine(to: CGPoint(x: x, y: y))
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
                context.stroke(line, with: .color(Color.accentColor), lineWidth: 1.8)

                for idx in 1..<rates.count {
                    let delta = abs(rates[idx] - rates[idx - 1])
                    if delta >= 0.08 {
                        let sx = size.width * CGFloat(idx) / denom
                        let sy = size.height * (1.0 - CGFloat(rates[idx]))
                        let marker = CGRect(x: sx - 2.2, y: sy - 2.2, width: 4.4, height: 4.4)
                        context.fill(Path(ellipseIn: marker), with: .color(.orange.opacity(0.9)))
                    }
                }

                let activeIdx = min(viewModel.displayedMoveIndex, rates.count - 1)
                let ax = size.width * CGFloat(activeIdx) / denom
                let ay = size.height * (1.0 - CGFloat(rates[activeIdx]))
                var cursorLine = Path()
                cursorLine.move(to: CGPoint(x: ax, y: 0))
                cursorLine.addLine(to: CGPoint(x: ax, y: size.height))
                context.stroke(cursorLine, with: .color(Color.accentColor.opacity(0.45)), lineWidth: 1)

                let dotRect = CGRect(x: ax - 3.5, y: ay - 3.5, width: 7, height: 7)
                context.fill(Path(ellipseIn: dotRect), with: .color(Color.accentColor))
                context.stroke(Path(ellipseIn: dotRect), with: .color(.white.opacity(0.85)), lineWidth: 1)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let count = viewModel.winRateHistory.count
                        guard count >= 2, geo.size.width > 0 else { return }
                        let ratio = min(max(value.location.x / geo.size.width, 0), 1)
                        let target = Int((ratio * CGFloat(count - 1)).rounded())
                        viewModel.jumpToMove(target)
                    }
            )
        }
        .frame(height: 28)
    }

    private var compactControls: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                Button {
                    moveJumpInput = "\(viewModel.displayedMoveIndex)"
                    showMoveJumpAlert = true
                } label: {
                    HStack(spacing: 3) {
                        Text("\(viewModel.displayedMoveIndex) / \(totalMoves) 手")
                        Image(systemName: "arrow.up.and.down.text.horizontal")
                            .font(.system(size: 9))
                            .foregroundStyle(.secondary)
                    }
                    .font(.caption.monospacedDigit().weight(.medium))
                    .lineLimit(1)
                }
                .buttonStyle(.plain)
                .disabled(totalMoves == 0)
                if let rec = currentMoveRecord {
                    Circle()
                        .fill(rec.color == .black ? Color.black : Color.white)
                        .overlay(Circle().stroke(Color.gray.opacity(0.5), lineWidth: 0.7))
                        .frame(width: 10, height: 10)
                    Text(moveLabel(rec.move))
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                if let delta = currentWinRateDeltaPercent {
                    winRateDeltaBadge(delta)
                }
                Spacer()
                Button(viewModel.autoPlayFast ? "2x 速度" : "1x 速度") {
                    viewModel.autoPlayFast.toggle()
                }
                .font(.caption2.monospacedDigit())
                .buttonStyle(.bordered)
                .controlSize(.mini)
                .disabled(totalMoves == 0)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    if !viewModel.commentedMoveIndices.isEmpty {
                        Button("解说") { viewModel.jumpToNextCommentedMove() }
                            .buttonStyle(.bordered)
                            .controlSize(.mini)
                    }
                    if totalMoves >= 2 {
                        Button("关键手") { viewModel.jumpToBiggestSwingMove() }
                            .buttonStyle(.bordered)
                            .controlSize(.mini)
                        Button("诊断") {
                            activeDiagnosis = viewModel.buildReviewDiagnosis()
                            showDiagnosisSheet = (activeDiagnosis != nil)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                    }
                    Button("手数") {
                        viewModel.showMoveNumbers.toggle()
                    }
                    .buttonStyle(.bordered)
                    .tint(viewModel.showMoveNumbers ? .accentColor : .primary)
                    .controlSize(.mini)

                    Button("笔记") {
                        noteDraft = activeComment ?? ""
                        showNoteEditor = true
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)

                    Button("截盘") {
                        viewModel.copyBoardSnapshotToClipboard()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)

                    if viewModel.isExploringVariation {
                        Button("回原谱") {
                            viewModel.exitVariationExploration()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.orange)
                        .controlSize(.mini)
                    } else if viewModel.isReviewing {
                        Button(viewModel.isGuessMoveMode ? "退出猜手" : "猜一手") {
                            viewModel.toggleGuessMoveMode()
                        }
                        .buttonStyle(.bordered)
                        .tint(viewModel.isGuessMoveMode ? .purple : .primary)
                        .controlSize(.mini)

                        Button("试下") {
                            viewModel.enterVariationExploration()
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.mini)

                        Button("从此步续下") {
                            viewModel.resumeFromReviewedMove()
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.mini)
                    } else if totalMoves > 0 {
                        Button(viewModel.isGuessMoveMode ? "退出猜手" : "猜一手") {
                            viewModel.toggleGuessMoveMode()
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                    }
                }
            }

            wideTimelineSlider

            HStack(spacing: 6) {
                compactNavButton(disabled: viewModel.displayedMoveIndex == 0) {
                    viewModel.jumpToStart()
                } label: {
                    Image(systemName: "backward.end.fill")
                }

                compactNavButton(disabled: viewModel.displayedMoveIndex == 0) {
                    viewModel.stepBackward(by: 10)
                } label: {
                    Text("-10")
                        .monospacedDigit()
                }

                compactNavButton(disabled: viewModel.displayedMoveIndex == 0) {
                    viewModel.stepBackward()
                } label: {
                    Image(systemName: "chevron.left")
                }

                compactNavButton(isPrimary: true, disabled: totalMoves == 0) {
                    viewModel.toggleAutoPlay()
                } label: {
                    Image(systemName: viewModel.isAutoPlaying ? "pause.fill" : "play.fill")
                }

                compactNavButton(disabled: viewModel.displayedMoveIndex >= totalMoves) {
                    viewModel.stepForward()
                } label: {
                    Image(systemName: "chevron.right")
                }

                compactNavButton(disabled: viewModel.displayedMoveIndex >= totalMoves) {
                    viewModel.stepForward(by: 10)
                } label: {
                    Text("+10")
                        .monospacedDigit()
                }

                compactNavButton(disabled: viewModel.displayedMoveIndex >= totalMoves) {
                    viewModel.jumpToEnd()
                } label: {
                    Image(systemName: "forward.end.fill")
                }
            }
        }
    }

    private func compactNavButton<Label: View>(
        isPrimary: Bool = false,
        disabled: Bool,
        action: @escaping () -> Void,
        @ViewBuilder label: () -> Label
    ) -> some View {
        Button(action: action) {
            label()
                .font(.caption.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity)
                .frame(height: 30)
                .background(
                    isPrimary ? Color.accentColor.opacity(0.20) : Color.primary.opacity(0.08),
                    in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                )
                .foregroundStyle(isPrimary ? Color.accentColor : Color.primary)
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .opacity(disabled ? 0.38 : 1.0)
    }

    private var wideSingleRowControls: some View {
        HStack(spacing: 10) {
            wideNavButtons
            wideTimelineSlider
            wideForwardNavButtons
            wideAnalysisButtons

            Divider()
                .frame(height: 18)

            wideStatusInfo

            wideModeActions
        }
    }

    private var wideForwardNavButtons: some View {
        HStack(spacing: 4) {
            Button { viewModel.stepForward() } label: {
                Image(systemName: "chevron.right")
            }
            .disabled(viewModel.displayedMoveIndex >= totalMoves)

            Button("+10") { viewModel.stepForward(by: 10) }
                .font(.caption2.monospacedDigit())
                .disabled(viewModel.displayedMoveIndex >= totalMoves)

            Button { viewModel.jumpToEnd() } label: {
                Image(systemName: "forward.end.fill")
            }
            .disabled(viewModel.displayedMoveIndex >= totalMoves)
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }

    private var wideNavButtons: some View {
        HStack(spacing: 4) {
            Button { viewModel.jumpToStart() } label: {
                Image(systemName: "backward.end.fill")
            }
            .disabled(viewModel.displayedMoveIndex == 0)

            Button("-10") { viewModel.stepBackward(by: 10) }
                .font(.caption2.monospacedDigit())
                .disabled(viewModel.displayedMoveIndex == 0)

            Button { viewModel.stepBackward() } label: {
                Image(systemName: "chevron.left")
            }
            .disabled(viewModel.displayedMoveIndex == 0)
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }

    private var wideTimelineSlider: some View {
        Slider(
            value: Binding(
                get: { Double(viewModel.displayedMoveIndex) },
                set: { viewModel.jumpToMove(Int($0.rounded())) }
            ),
            in: 0...Double(max(1, totalMoves)),
            step: 1
        )
        .disabled(totalMoves == 0)
    }

    private var wideAnalysisButtons: some View {
        HStack(spacing: 4) {
            Button { viewModel.toggleAutoPlay() } label: {
                Image(systemName: viewModel.isAutoPlaying ? "pause.fill" : "play.fill")
            }
            .disabled(totalMoves == 0)

            Button(viewModel.autoPlayFast ? "2x" : "1x") {
                viewModel.autoPlayFast.toggle()
            }
            .font(.caption2.monospacedDigit())
            .disabled(totalMoves == 0)

            if !viewModel.commentedMoveIndices.isEmpty {
                Button("解说") {
                    viewModel.jumpToNextCommentedMove()
                }
                .font(.caption2)
                .help("跳转至下一处棋谱解说/批注")
            }

            Button("关键手") {
                viewModel.jumpToBiggestSwingMove()
            }
            .font(.caption2)
            .disabled(totalMoves < 2)

            Button("诊断") {
                activeDiagnosis = viewModel.buildReviewDiagnosis()
                showDiagnosisSheet = (activeDiagnosis != nil)
            }
            .font(.caption2)
            .disabled(totalMoves < 2)

            Button("笔记") {
                noteDraft = activeComment ?? ""
                showNoteEditor = true
            }
            .font(.caption2)

            Button("截盘") {
                viewModel.copyBoardSnapshotToClipboard()
            }
            .font(.caption2)
            .help("复制当前棋盘高清 PNG 图片到剪贴板")
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }

    private var wideStatusInfo: some View {
        HStack(spacing: 6) {
            Button {
                moveJumpInput = "\(viewModel.displayedMoveIndex)"
                showMoveJumpAlert = true
            } label: {
                Text("\(viewModel.displayedMoveIndex) / \(totalMoves) 手")
                    .font(.caption.monospacedDigit().weight(.medium))
                    .lineLimit(1)
                    .frame(width: 72, alignment: .trailing)
            }
            .buttonStyle(.plain)
            .disabled(totalMoves == 0)
            .help("点击输入手数快速跳转")

            HStack(spacing: 4) {
                Circle()
                    .fill(currentMoveRecord?.color == .black ? Color.black : Color.white)
                    .overlay(Circle().stroke(Color.gray.opacity(0.5), lineWidth: 0.7))
                    .frame(width: 10, height: 10)
                Text(currentMoveRecord.map { moveLabel($0.move) } ?? "")
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .frame(width: 48, alignment: .leading)
            .opacity(currentMoveRecord == nil ? 0 : 1)

            ZStack(alignment: .leading) {
                if let delta = currentWinRateDeltaPercent {
                    winRateDeltaBadge(delta)
                }
            }
            .frame(width: 76, alignment: .leading)
        }
    }

    @ViewBuilder
    private var wideModeActions: some View {
        if viewModel.isExploringVariation {
            Button("回到原谱 (第\(viewModel.variationBranchMoveIndex)手)") {
                viewModel.exitVariationExploration()
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
            .controlSize(.small)
        } else if viewModel.isReviewing {
            HStack(spacing: 6) {
                Button(viewModel.isGuessMoveMode ? "退出猜手 \(viewModel.guessExactHits)/\(viewModel.guessAttempts)" : "猜一手") {
                    viewModel.toggleGuessMoveMode()
                }
                .buttonStyle(.bordered)
                .tint(viewModel.isGuessMoveMode ? .purple : .primary)
                .controlSize(.small)

                Button("试下") {
                    viewModel.enterVariationExploration()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)

                Button("从此步续下") {
                    viewModel.resumeFromReviewedMove()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
        } else if totalMoves > 0 {
            Button("从头猜一手") {
                viewModel.toggleGuessMoveMode()
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
    }

    private func winRateDeltaBadge(_ delta: Double) -> some View {
        Text(String(format: "%@%.1f%%", delta >= 0 ? "黑+" : "黑", delta))
            .font(.system(size: 10, weight: .semibold, design: .rounded).monospacedDigit())
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
            .padding(.horizontal, 5)
            .padding(.vertical, 2)
            .foregroundStyle(delta >= 0 ? .green : .orange)
            .background((delta >= 0 ? Color.green : Color.orange).opacity(0.14), in: Capsule())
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

    private func ogsLiveWatchingBar(gameID: Int) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Color.green)
                .frame(width: 8, height: 8)
            Text("OGS 实时观战 #\(gameID)")
                .font(.caption.bold())
                .foregroundStyle(.green)
                .lineLimit(1)
            if let status = viewModel.liveGameStatusText {
                Text(status)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)
            Button("换一局") {
                viewModel.showOGSLiveSheet = true
            }
            .buttonStyle(.bordered)
            .controlSize(.mini)
            Button("退出") {
                viewModel.stopWatchingLiveGame()
                viewModel.statusBanner = "已退出实时观战，可继续自由复盘"
            }
            .buttonStyle(.bordered)
            .controlSize(.mini)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.green.opacity(0.09), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func academyDemoBar(_ lesson: AcademyLesson) -> some View {
        let prevLesson = viewModel.adjacentAcademyDemoLesson(offset: -1)
        let nextLesson = viewModel.adjacentAcademyDemoLesson(offset: 1)
        let progress = viewModel.activeAcademyLessonProgress
        let isCompleted = viewModel.completedLessonIDs.contains(lesson.id)
        return VStack(alignment: .leading, spacing: 6) {
            if isCompactWidth {
                HStack(spacing: 6) {
                    Label(lesson.title, systemImage: "graduationcap.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.teal)
                        .lineLimit(1)
                    if let progress {
                        Text("\(progress.index)/\(progress.total)")
                            .font(.caption2.bold().monospacedDigit())
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(Color.teal.opacity(0.16), in: Capsule())
                            .foregroundStyle(.teal)
                    }
                    if isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption2)
                            .foregroundStyle(.green)
                    }
                    Spacer(minLength: 4)
                    Button("学堂") {
                        viewModel.stopAutoPlay()
                        viewModel.showAcademySheet = true
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                    Button {
                        viewModel.exitAcademyDemo()
                    } label: {
                        Image(systemName: "xmark")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                    .accessibilityLabel("退出课程演示")
                }

                HStack(spacing: 6) {
                    Button {
                        viewModel.toggleAutoPlay()
                    } label: {
                        Label(viewModel.isAutoPlaying ? "暂停" : "播放", systemImage: viewModel.isAutoPlaying ? "pause.fill" : "play.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.teal)

                    Button {
                        viewModel.replayAcademyDemo()
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel("重播")

                    Button(viewModel.autoPlayFast ? "快" : "1x") {
                        viewModel.autoPlayFast.toggle()
                    }
                    .buttonStyle(.bordered)

                    Spacer(minLength: 4)

                    if prevLesson != nil {
                        Button("上一课") {
                            viewModel.stepAcademyDemo(offset: -1)
                        }
                        .buttonStyle(.bordered)
                    }

                    if nextLesson != nil {
                        Button("下一课") {
                            viewModel.stepAcademyDemo(offset: 1)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .controlSize(.mini)
            } else {
                HStack(spacing: 6) {
                    Label(lesson.title, systemImage: "graduationcap.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.teal)
                        .lineLimit(1)

                    if let progress {
                        Text("第 \(progress.index)/\(progress.total) 课")
                            .font(.caption2.bold().monospacedDigit())
                            .padding(.horizontal, 6)
                            .padding(.vertical, 1)
                            .background(Color.teal.opacity(0.16), in: Capsule())
                            .foregroundStyle(.teal)
                    }

                    if isCompleted {
                        Label("已学", systemImage: "checkmark.circle.fill")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.green)
                    }

                    Spacer(minLength: 4)

                    Button {
                        viewModel.toggleAutoPlay()
                    } label: {
                        Label(viewModel.isAutoPlaying ? "暂停" : "播放", systemImage: viewModel.isAutoPlaying ? "pause.fill" : "play.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.teal)
                    .controlSize(.mini)

                    Button {
                        viewModel.replayAcademyDemo()
                    } label: {
                        Label("重播", systemImage: "arrow.counterclockwise")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)

                    Button(viewModel.autoPlayFast ? "快" : "1x") {
                        viewModel.autoPlayFast.toggle()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)

                    if prevLesson != nil {
                        Button("上一课") {
                            viewModel.stepAcademyDemo(offset: -1)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                    }

                    if nextLesson != nil {
                        Button("下一课") {
                            viewModel.stepAcademyDemo(offset: 1)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                    }

                    Button("学堂") {
                        viewModel.stopAutoPlay()
                        viewModel.showAcademySheet = true
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)

                    Button("退出") {
                        viewModel.exitAcademyDemo()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                }
            }

            if let sticky = activeStickyComment, !isCompactWidth, viewModel.activeAcademyLesson != nil {
                let badge = sticky.moveIndex == 0 ? "导读" : "第\(sticky.moveIndex)手"
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "text.bubble.fill")
                        .font(.caption)
                        .foregroundStyle(.teal)
                        .padding(.top, 2)
                    Text(badge)
                        .font(.caption2.bold())
                        .foregroundStyle(.teal)
                        .padding(.top, 1)
                    ScrollView(.vertical, showsIndicators: true) {
                        Text(sticky.text)
                            .font(.caption)
                            .foregroundStyle(.primary.opacity(0.92))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 52, alignment: .topLeading)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.teal.opacity(0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .transaction { $0.animation = nil }
            }

            if viewModel.commentedMoveIndices.isEmpty {
                Text(lesson.content.replacingOccurrences(of: "\n", with: " "))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.teal.opacity(0.09), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}
