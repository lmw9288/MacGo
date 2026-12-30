import GoCore
import SwiftUI

struct OGSTutorialSheet: View {
    @Bindable var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    @State private var selectedLessonID: String = OGSTutorialLibrary.all[0].id
    @State private var board: GoBoard = OGSTutorialLibrary.all[0].makeInitialBoard()
    @State private var lastMovePoint: BoardPoint?
    @State private var capturedCount: Int = 0
    @State private var status: TutorialStepStatus = .playing
    @State private var showHint: Bool = false
    @State private var showLessonPickerOnCompact: Bool = false

    private enum TutorialStepStatus: Equatable {
        case playing
        case correct(String)
        case wrong(String)
    }

    private var isCompactWidth: Bool {
        #if os(iOS)
        horizontalSizeClass == .compact
        #else
        false
        #endif
    }

    private var currentLesson: OGSTutorialLesson {
        OGSTutorialLibrary.all.first(where: { $0.id == selectedLessonID }) ?? OGSTutorialLibrary.all[0]
    }

    private var currentIndex: Int {
        OGSTutorialLibrary.all.firstIndex(where: { $0.id == currentLesson.id }) ?? 0
    }

    private var completedCount: Int {
        OGSTutorialLibrary.all.filter { viewModel.completedLessonIDs.contains($0.id) }.count
    }

    var body: some View {
        NavigationStack {
            Group {
                if isCompactWidth {
                    compactLayout
                } else {
                    wideLayout
                }
            }
            .navigationTitle("OGS 互动教程")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
                if isCompactWidth {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            showLessonPickerOnCompact = true
                        } label: {
                            Label("目录", systemImage: "list.bullet")
                        }
                    }
                }
            }
            .sheet(isPresented: $showLessonPickerOnCompact) {
                NavigationStack {
                    lessonSidebar
                        .navigationTitle("课程目录 (\(completedCount)/\(OGSTutorialLibrary.all.count))")
                        #if os(iOS)
                        .navigationBarTitleDisplayMode(.inline)
                        #endif
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("完成") { showLessonPickerOnCompact = false }
                            }
                        }
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 780, minHeight: 560)
        #endif
    }

    private var wideLayout: some View {
        HStack(spacing: 0) {
            lessonSidebar
                .frame(width: 260)
            Divider()
            lessonStage
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var compactLayout: some View {
        ScrollView {
            lessonStage
        }
    }

    private var lessonSidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("学习进度")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(completedCount) / \(OGSTutorialLibrary.all.count)")
                        .font(.caption.monospacedDigit().bold())
                        .foregroundStyle(.teal)
                }
                ProgressView(
                    value: Double(completedCount),
                    total: Double(max(1, OGSTutorialLibrary.all.count))
                )
                .tint(.teal)
            }
            .padding(12)

            Divider()

            List {
                ForEach(OGSTutorialChapter.allCases) { chapter in
                    Section {
                        ForEach(OGSTutorialLibrary.lessons(in: chapter)) { lesson in
                            let done = viewModel.completedLessonIDs.contains(lesson.id)
                            let selected = lesson.id == currentLesson.id
                            Button {
                                selectLesson(lesson)
                                showLessonPickerOnCompact = false
                            } label: {
                                HStack(spacing: 8) {
                                    Text(lesson.code)
                                        .font(.caption.monospacedDigit().bold())
                                        .foregroundStyle(selected ? .teal : .secondary)
                                        .frame(width: 26, alignment: .leading)
                                    Text(lesson.title)
                                        .font(.callout)
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)
                                    Spacer(minLength: 4)
                                    if done {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.caption)
                                            .foregroundStyle(.green)
                                    }
                                }
                                .padding(.vertical, 2)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .listRowBackground(selected ? Color.teal.opacity(0.14) : Color.clear)
                        }
                    } header: {
                        HStack(spacing: 6) {
                            Image(systemName: chapter.icon)
                                .foregroundStyle(.teal)
                            Text(chapter.rawValue)
                                .font(.caption.bold())
                        }
                    }
                }
            }
            #if os(macOS)
            .listStyle(.sidebar)
            #else
            .listStyle(.insetGrouped)
            #endif
        }
    }

    private var lessonStage: some View {
        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(currentLesson.chapter.rawValue)
                        .font(.caption2.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.teal.opacity(0.14), in: Capsule())
                        .foregroundStyle(.teal)
                    Text("\(currentLesson.boardSize)×\(currentLesson.boardSize)")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(currentIndex + 1) / \(OGSTutorialLibrary.all.count)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }

                Text("\(currentLesson.code) \(currentLesson.title)")
                    .font(.title3.bold())

                Text(currentLesson.prompt)
                    .font(.callout)
                    .foregroundStyle(.primary.opacity(0.88))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: 460, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.top, 12)

            OGSTutorialBoardCanvas(
                board: board,
                lastMovePoint: lastMovePoint,
                hintPoints: showHint ? currentLesson.solutions : (currentLesson.markers.isEmpty ? [] : currentLesson.markers),
                isSolved: isSolved,
                onTap: handleTap(at:)
            )
            .aspectRatio(1, contentMode: .fit)
            .frame(maxWidth: isCompactWidth ? 360 : 400, maxHeight: isCompactWidth ? 360 : 400)
            .padding(.horizontal, 16)

            feedbackBanner
                .frame(maxWidth: 460)
                .padding(.horizontal, 16)

            HStack(spacing: 10) {
                Button {
                    if currentIndex > 0 {
                        selectLesson(OGSTutorialLibrary.all[currentIndex - 1])
                    }
                } label: {
                    Label("上一关", systemImage: "chevron.left")
                }
                .disabled(currentIndex == 0)

                Button {
                    resetLesson()
                } label: {
                    Label("重置", systemImage: "arrow.counterclockwise")
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        showHint.toggle()
                    }
                } label: {
                    Label("提示", systemImage: showHint ? "lightbulb.fill" : "lightbulb")
                }
                .tint(showHint ? .orange : .primary)

                Spacer()

                if currentIndex + 1 < OGSTutorialLibrary.all.count {
                    Button {
                        selectLesson(OGSTutorialLibrary.all[currentIndex + 1])
                    } label: {
                        Label("下一关", systemImage: "chevron.right")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(isSolved ? .green : .teal)
                } else {
                    Button("完成") {
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .frame(maxWidth: 460)
            .padding(.horizontal, 16)
            .padding(.bottom, 16)

            if !isCompactWidth {
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var isSolved: Bool {
        if case .correct = status { return true }
        return false
    }

    @ViewBuilder
    private var feedbackBanner: some View {
        switch status {
        case .playing:
            if showHint {
                HStack(spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundStyle(.orange)
                    Text(currentLesson.hint)
                        .font(.caption)
                        .foregroundStyle(.primary)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            } else {
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color.black)
                        .frame(width: 10, height: 10)
                    Text("轮到黑棋：点击棋盘交叉点完成本关")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

        case .correct(let message):
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .padding(.top, 1)
                VStack(alignment: .leading, spacing: 2) {
                    Text(capturedCount > 0 ? "答对了！（提掉 \(capturedCount) 子）" : "答对了！")
                        .font(.caption.bold())
                        .foregroundStyle(.green)
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(.primary)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

        case .wrong(let message):
            HStack(spacing: 8) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.orange)
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.primary)
                Spacer(minLength: 0)
                Button("重试") {
                    resetLesson()
                }
                .font(.caption2.bold())
                .buttonStyle(.bordered)
                .controlSize(.mini)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }

    private func selectLesson(_ lesson: OGSTutorialLesson) {
        selectedLessonID = lesson.id
        board = lesson.makeInitialBoard()
        lastMovePoint = nil
        capturedCount = 0
        status = .playing
        showHint = false
    }

    private func resetLesson() {
        board = currentLesson.makeInitialBoard()
        lastMovePoint = nil
        capturedCount = 0
        status = .playing
    }

    private func handleTap(at point: BoardPoint) {
        guard !isSolved else { return }
        guard board[point] == nil else { return }

        var testBoard = board
        do {
            let captured = try testBoard.play(at: point, color: .black)
            board = testBoard
            lastMovePoint = point
            capturedCount = captured

            let solvedByCapture: Bool
            if case .capture(let minStones) = currentLesson.goal {
                solvedByCapture = captured >= minStones
            } else {
                solvedByCapture = false
            }

            if currentLesson.solutions.contains(point) || solvedByCapture {
                status = .correct(currentLesson.successMessage)
                viewModel.markLessonCompleted(currentLesson.id)
                if viewModel.soundEnabled {
                    if captured > 0 {
                        SoundEffectPlayer.shared.playCaptureSound()
                    } else {
                        SoundEffectPlayer.shared.playStoneSound()
                    }
                }
            } else {
                status = .wrong("这一手还不够准确，再想想（可点击「提示」查看要点）")
                if viewModel.soundEnabled {
                    SoundEffectPlayer.shared.playStoneSound()
                }
            }
        } catch {
            status = .wrong("此处为禁入点（不能自杀），请换一个交叉点")
        }
    }
}

private struct OGSTutorialBoardCanvas: View {
    let board: GoBoard
    let lastMovePoint: BoardPoint?
    let hintPoints: [BoardPoint]
    let isSolved: Bool
    let onTap: (BoardPoint) -> Void

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let size = board.size
            let padding = max(20, side * 0.085)
            let gridSpan = side - padding * 2
            let step = size > 1 ? gridSpan / CGFloat(size - 1) : gridSpan
            let stoneRadius = step * 0.44

            Canvas { context, _ in
                let boardRect = CGRect(x: 0, y: 0, width: side, height: side)
                let rounded = Path(roundedRect: boardRect, cornerRadius: 12)
                context.fill(
                    rounded,
                    with: .linearGradient(
                        Gradient(colors: [
                            Color(red: 0.89, green: 0.72, blue: 0.45),
                            Color(red: 0.81, green: 0.62, blue: 0.34)
                        ]),
                        startPoint: .zero,
                        endPoint: CGPoint(x: side, y: side)
                    )
                )
                context.stroke(rounded, with: .color(Color.black.opacity(0.18)), lineWidth: 1)

                var grid = Path()
                for i in 0..<size {
                    let pos = padding + CGFloat(i) * step
                    grid.move(to: CGPoint(x: padding, y: pos))
                    grid.addLine(to: CGPoint(x: side - padding, y: pos))
                    grid.move(to: CGPoint(x: pos, y: padding))
                    grid.addLine(to: CGPoint(x: pos, y: side - padding))
                }
                context.stroke(grid, with: .color(Color.black.opacity(0.68)), lineWidth: 1)

                for star in starPoints(for: size) {
                    let cx = padding + CGFloat(star.x) * step
                    let cy = padding + CGFloat(star.y) * step
                    let r: CGFloat = 3.2
                    context.fill(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)), with: .color(.black.opacity(0.75)))
                }

                for y in 0..<size {
                    for x in 0..<size {
                        let pt = BoardPoint(x: x, y: y)
                        guard let color = board[pt] else { continue }
                        let cx = padding + CGFloat(x) * step
                        let cy = padding + CGFloat(y) * step
                        let shadowRect = CGRect(x: cx - stoneRadius + 1.2, y: cy - stoneRadius + 1.8, width: stoneRadius * 2, height: stoneRadius * 2)
                        context.fill(Path(ellipseIn: shadowRect), with: .color(.black.opacity(0.26)))

                        let stoneRect = CGRect(x: cx - stoneRadius, y: cy - stoneRadius, width: stoneRadius * 2, height: stoneRadius * 2)
                        let stonePath = Path(ellipseIn: stoneRect)
                        if color == .black {
                            context.fill(
                                stonePath,
                                with: .radialGradient(
                                    Gradient(colors: [Color(white: 0.34), Color(white: 0.06)]),
                                    center: CGPoint(x: cx - stoneRadius * 0.3, y: cy - stoneRadius * 0.3),
                                    startRadius: 1,
                                    endRadius: stoneRadius * 1.4
                                )
                            )
                        } else {
                            context.fill(
                                stonePath,
                                with: .radialGradient(
                                    Gradient(colors: [Color.white, Color(white: 0.84)]),
                                    center: CGPoint(x: cx - stoneRadius * 0.3, y: cy - stoneRadius * 0.3),
                                    startRadius: 1,
                                    endRadius: stoneRadius * 1.4
                                )
                            )
                            context.stroke(stonePath, with: .color(.black.opacity(0.22)), lineWidth: 0.7)
                        }

                        if pt == lastMovePoint {
                            let dotR = stoneRadius * 0.32
                            let dotRect = CGRect(x: cx - dotR, y: cy - dotR, width: dotR * 2, height: dotR * 2)
                            context.stroke(
                                Path(ellipseIn: dotRect),
                                with: .color(isSolved ? .green : (color == .black ? .white.opacity(0.9) : .black.opacity(0.8))),
                                lineWidth: 2
                            )
                        }
                    }
                }

                if !isSolved {
                    for pt in hintPoints where board[pt] == nil {
                        let cx = padding + CGFloat(pt.x) * step
                        let cy = padding + CGFloat(pt.y) * step
                        let r = stoneRadius * 0.56
                        let rect = CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)
                        context.stroke(Path(ellipseIn: rect), with: .color(.teal.opacity(0.92)), lineWidth: 2.2)
                        let innerR = stoneRadius * 0.16
                        context.fill(
                            Path(ellipseIn: CGRect(x: cx - innerR, y: cy - innerR, width: innerR * 2, height: innerR * 2)),
                            with: .color(.teal.opacity(0.85))
                        )
                    }
                }
            }
            .frame(width: side, height: side)
            .contentShape(Rectangle())
            .gesture(
                SpatialTapGesture()
                    .onEnded { value in
                        let col = Int(((value.location.x - padding) / step).rounded())
                        let row = Int(((value.location.y - padding) / step).rounded())
                        guard (0..<size).contains(col), (0..<size).contains(row) else { return }
                        onTap(BoardPoint(x: col, y: row))
                    }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func starPoints(for size: Int) -> [BoardPoint] {
        switch size {
        case 5: return [BoardPoint(x: 2, y: 2)]
        case 7: return [BoardPoint(x: 3, y: 3)]
        case 9: return [
            BoardPoint(x: 2, y: 2), BoardPoint(x: 6, y: 2),
            BoardPoint(x: 4, y: 4),
            BoardPoint(x: 2, y: 6), BoardPoint(x: 6, y: 6)
        ]
        default: return []
        }
    }
}
