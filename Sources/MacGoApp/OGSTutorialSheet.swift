import GoCore
import SwiftUI

struct OGSTutorialSheet: View {
    @Bindable var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    @State private var selectedSectionIndex: Int = OGSTutorialLibrary.sections.first?.index ?? 1
    @State private var selectedLessonID: String = OGSTutorialLibrary.allLessons.first?.id ?? ""
    @State private var pageIndex: Int = 0
    @State private var board: GoBoard = OGSTutorialLibrary.allLessons.first?.pages.first?.makeInitialBoard() ?? GoBoard(size: 9)
    @State private var moveHistory: [BoardPoint] = []
    @State private var lastMovePoint: BoardPoint?
    @State private var capturedCount: Int = 0
    @State private var status: StepStatus = .playing
    @State private var showHint: Bool = false
    @State private var searchText: String = ""
    @State private var expandedSections: Set<Int> = Set([1, 2, 3])
    @State private var showDirectoryOnCompact: Bool = false
    @AppStorage("MacGo.OGSTutorial.AutoAdvance") private var autoAdvance: Bool = false
    @State private var didAutoLocateProgress: Bool = false
    @State private var replyTask: Task<Void, Never>?
    @State private var autoAdvanceTask: Task<Void, Never>?

    private enum StepStatus: Equatable {
        case playing
        case waitingReply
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

    private var allLessons: [OGSTutorialLesson] {
        OGSTutorialLibrary.allLessons
    }

    private var currentLesson: OGSTutorialLesson? {
        allLessons.first(where: { $0.id == selectedLessonID }) ?? allLessons.first
    }

    private var currentPage: OGSTutorialPage? {
        guard let lesson = currentLesson, !lesson.pages.isEmpty else { return nil }
        let idx = max(0, min(lesson.pages.count - 1, pageIndex))
        return lesson.pages[idx]
    }

    private var currentLessonGlobalIndex: Int {
        guard let lesson = currentLesson else { return 0 }
        return allLessons.firstIndex(where: { $0.id == lesson.id }) ?? 0
    }

    private var completedLessonCount: Int {
        allLessons.filter { viewModel.completedLessonIDs.contains($0.id) }.count
    }

    private var isSolved: Bool {
        if case .correct = status { return true }
        return false
    }

    private var currentTurnColor: StoneColor {
        guard let page = currentPage else { return .black }
        return moveHistory.count % 2 == 0 ? page.initialPlayer : page.initialPlayer.opposite
    }

    var body: some View {
        NavigationStack {
            Group {
                if allLessons.isEmpty {
                    ContentUnavailableView(
                        "未找到教程数据",
                        systemImage: "book.closed",
                        description: Text("请确认 ogs_tutorial.json 资源已正确打包。")
                    )
                } else if isCompactWidth {
                    ScrollView {
                        lessonStage
                    }
                } else {
                    HStack(spacing: 0) {
                        lessonSidebar
                            .frame(width: 280)
                        Divider()
                        ScrollView {
                            lessonStage
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }
            .navigationTitle("OGS 官方教程")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        replyTask?.cancel()
                        dismiss()
                    }
                }
                if isCompactWidth {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            showDirectoryOnCompact = true
                        } label: {
                            Label("目录", systemImage: "list.bullet")
                        }
                    }
                }
            }
            .sheet(isPresented: $showDirectoryOnCompact) {
                NavigationStack {
                    lessonSidebar
                        .navigationTitle("课程目录 (\(completedLessonCount)/\(allLessons.count))")
                        #if os(iOS)
                        .navigationBarTitleDisplayMode(.inline)
                        #endif
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("完成") { showDirectoryOnCompact = false }
                            }
                        }
                }
            }
            .onAppear {
                guard !didAutoLocateProgress else { return }
                didAutoLocateProgress = true
                if let targetLesson = allLessons.first(where: { lesson in
                    !viewModel.completedLessonIDs.contains(lesson.id)
                    || lesson.pages.contains(where: { !viewModel.completedLessonIDs.contains($0.id) })
                }) {
                    let targetPage = targetLesson.pages.firstIndex(where: { !viewModel.completedLessonIDs.contains($0.id) }) ?? 0
                    selectLesson(targetLesson, page: targetPage)
                }
            }
            .onDisappear {
                replyTask?.cancel()
                autoAdvanceTask?.cancel()
            }
        }
        #if os(macOS)
        .frame(minWidth: 840, minHeight: 620)
        #endif
    }

    private var lessonSidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("\(allLessons.count) 课 · \(OGSTutorialLibrary.totalPageCount) 题")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("已学 \(completedLessonCount)")
                        .font(.caption.monospacedDigit().bold())
                        .foregroundStyle(.teal)
                }
                ProgressView(
                    value: Double(completedLessonCount),
                    total: Double(max(1, allLessons.count))
                )
                .tint(.teal)

                TextField("搜索课程（如 打吃 / 征子 / 双活）", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .controlSize(.small)
            }
            .padding(12)

            Divider()

            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            List {
                ForEach(OGSTutorialLibrary.sections) { section in
                    let filteredLessons = q.isEmpty
                        ? section.lessons
                        : section.lessons.filter {
                            $0.title.localizedCaseInsensitiveContains(q)
                            || $0.subtext.localizedCaseInsensitiveContains(q)
                            || $0.code.localizedCaseInsensitiveContains(q)
                        }
                    if !filteredLessons.isEmpty {
                        let isExpanded = !q.isEmpty || expandedSections.contains(section.index)
                        let secDone = section.lessons.filter { viewModel.completedLessonIDs.contains($0.id) }.count

                        Section {
                            if isExpanded {
                                ForEach(filteredLessons) { lesson in
                                    let done = viewModel.completedLessonIDs.contains(lesson.id)
                                    let selected = lesson.id == currentLesson?.id
                                    Button {
                                        selectLesson(lesson, page: 0)
                                        showDirectoryOnCompact = false
                                    } label: {
                                        HStack(spacing: 6) {
                                            Text(lesson.code)
                                                .font(.caption2.monospacedDigit().bold())
                                                .foregroundStyle(selected ? .teal : .secondary)
                                                .frame(width: 30, alignment: .leading)
                                            VStack(alignment: .leading, spacing: 1) {
                                                Text(lesson.title)
                                                    .font(.callout)
                                                    .foregroundStyle(.primary)
                                                    .lineLimit(1)
                                                if !lesson.subtext.isEmpty && lesson.subtext != lesson.title {
                                                    Text(lesson.subtext)
                                                        .font(.caption2)
                                                        .foregroundStyle(.secondary)
                                                        .lineLimit(1)
                                                }
                                            }
                                            Spacer(minLength: 4)
                                            let solvedPages = lesson.pages.filter { viewModel.completedLessonIDs.contains($0.id) }.count
                                            Text(solvedPages > 0 && !done ? "\(solvedPages)/\(lesson.pages.count)" : "\(lesson.pages.count)")
                                                .font(.caption2.monospacedDigit())
                                                .foregroundStyle(done ? .green : (solvedPages > 0 ? .teal : .secondary))
                                            if done {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .font(.caption)
                                                    .foregroundStyle(.green)
                                            }
                                        }
                                        .padding(.vertical, 1)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    .listRowBackground(selected ? Color.teal.opacity(0.14) : Color.clear)
                                }
                            }
                        } header: {
                            Button {
                                if expandedSections.contains(section.index) {
                                    expandedSections.remove(section.index)
                                } else {
                                    expandedSections.insert(section.index)
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                                        .font(.caption2.bold())
                                        .foregroundStyle(.teal)
                                        .frame(width: 12)
                                    Text("\(section.index). \(section.displayName)")
                                        .font(.caption.bold())
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    Text("\(secDone)/\(section.lessons.count)")
                                        .font(.caption2.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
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

    @ViewBuilder
    private var lessonStage: some View {
        if let lesson = currentLesson, let page = currentPage {
            VStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text("\(lesson.code) \(lesson.title)")
                            .font(.headline)
                            .lineLimit(1)
                        Spacer()
                        if viewModel.completedLessonIDs.contains(page.id) {
                            Label("已答", systemImage: "checkmark.circle.fill")
                                .font(.caption2.bold())
                                .foregroundStyle(.green)
                        }
                        Text("第 \(pageIndex + 1) / \(lesson.pages.count) 题")
                            .font(.caption.monospacedDigit().bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.teal.opacity(0.14), in: Capsule())
                            .foregroundStyle(.teal)
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(Array(lesson.pages.enumerated()), id: \.element.id) { idx, pg in
                                let pgSolved = viewModel.completedLessonIDs.contains(pg.id)
                                let isCurrent = idx == pageIndex
                                Button {
                                    pageIndex = idx
                                    resetCurrentPage()
                                } label: {
                                    Text("\(idx + 1)")
                                        .font(.system(size: 10, weight: isCurrent ? .bold : .medium).monospacedDigit())
                                        .frame(minWidth: 20, minHeight: 18)
                                        .padding(.horizontal, 2)
                                        .background(
                                            isCurrent ? Color.teal : (pgSolved ? Color.green.opacity(0.22) : Color.primary.opacity(0.07)),
                                            in: RoundedRectangle(cornerRadius: 4, style: .continuous)
                                        )
                                        .foregroundStyle(isCurrent ? .white : (pgSolved ? .green : .secondary))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    if !page.text.isEmpty {
                        Text(page.text)
                            .font(.callout)
                            .foregroundStyle(.primary.opacity(0.88))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: 480, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 12)

                OGSTutorialBoardCanvas(
                    board: board,
                    bounds: page.bounds,
                    marks: page.marks,
                    lastMovePoint: lastMovePoint,
                    hintPoints: showHint ? nextExpectedMoves : [],
                    isSolved: isSolved,
                    onTap: handleTap(at:)
                )
                .aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: isCompactWidth ? 360 : 420, maxHeight: isCompactWidth ? 360 : 420)
                .padding(.horizontal, 16)

                feedbackBanner(page: page)
                    .frame(maxWidth: 480)
                    .padding(.horizontal, 16)

                HStack(spacing: 8) {
                    Button {
                        goPrevious()
                    } label: {
                        Label("上一题", systemImage: "chevron.left")
                    }
                    .disabled(pageIndex == 0 && currentLessonGlobalIndex == 0)

                    Button {
                        resetCurrentPage()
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

                    Toggle(isOn: $autoAdvance) {
                        Text("自动下一关")
                            .font(.caption)
                            .lineLimit(1)
                    }
                    .toggleStyle(.switch)
                    .controlSize(.mini)
                    .fixedSize()

                    Spacer()

                    Button {
                        goNext()
                    } label: {
                        Label(
                            pageIndex + 1 < lesson.pages.count ? "下一题" : "下一课",
                            systemImage: "chevron.right"
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(isSolved ? .green : .teal)
                    .disabled(pageIndex + 1 >= lesson.pages.count && currentLessonGlobalIndex + 1 >= allLessons.count)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .frame(maxWidth: 480)
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var nextExpectedMoves: [BoardPoint] {
        guard let page = currentPage else { return [] }
        if page.isWildcard { return [] }
        let depth = moveHistory.count
        var seen = Set<BoardPoint>()
        var out: [BoardPoint] = []
        for seq in page.correctSequences {
            guard seq.count > depth else { continue }
            if Array(seq.prefix(depth)) == moveHistory {
                let next = seq[depth]
                if seen.insert(next).inserted { out.append(next) }
            }
        }
        return out
    }

    @ViewBuilder
    private func feedbackBanner(page: OGSTutorialPage) -> some View {
        switch status {
        case .playing:
            HStack(spacing: 8) {
                Circle()
                    .fill(currentTurnColor == .black ? Color.black : Color.white)
                    .overlay(Circle().stroke(Color.gray.opacity(0.6), lineWidth: 0.8))
                    .frame(width: 10, height: 10)
                Text(currentTurnColor == .black ? "轮到黑棋：点击棋盘落子" : "轮到白棋：点击棋盘落子")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

        case .waitingReply:
            HStack(spacing: 8) {
                ProgressView()
                    .controlSize(.mini)
                Text("正确！对手正在应对...")
                    .font(.caption)
                    .foregroundStyle(.teal)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.teal.opacity(0.10), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

        case .correct(let message):
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                Text(capturedCount > 0 ? "\(message)（提子 \(capturedCount)）" : message)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.green)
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
                    resetCurrentPage()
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

    private func selectLesson(_ lesson: OGSTutorialLesson, page: Int) {
        replyTask?.cancel()
        selectedSectionIndex = lesson.sectionIndex
        expandedSections.insert(lesson.sectionIndex)
        selectedLessonID = lesson.id
        pageIndex = max(0, min(lesson.pages.count - 1, page))
        resetCurrentPage()
    }

    private func resetCurrentPage() {
        replyTask?.cancel()
        autoAdvanceTask?.cancel()
        guard let page = currentPage else { return }
        board = page.makeInitialBoard()
        moveHistory = []
        lastMovePoint = nil
        capturedCount = 0
        status = .playing
        showHint = false
    }

    private func goPrevious() {
        guard currentLesson != nil else { return }
        if pageIndex > 0 {
            pageIndex -= 1
            resetCurrentPage()
        } else if currentLessonGlobalIndex > 0 {
            let prevLesson = allLessons[currentLessonGlobalIndex - 1]
            selectLesson(prevLesson, page: prevLesson.pages.count - 1)
        }
    }

    private func goNext() {
        guard let lesson = currentLesson else { return }
        if pageIndex + 1 < lesson.pages.count {
            pageIndex += 1
            resetCurrentPage()
        } else if currentLessonGlobalIndex + 1 < allLessons.count {
            let nextLesson = allLessons[currentLessonGlobalIndex + 1]
            selectLesson(nextLesson, page: 0)
        }
    }

    private func handleTap(at point: BoardPoint) {
        guard let lesson = currentLesson, let page = currentPage else { return }
        guard case .playing = status else { return }
        guard board[point] == nil else { return }

        let color = currentTurnColor
        var testBoard = board
        do {
            let captured = try testBoard.play(at: point, color: color)
            board = testBoard
            lastMovePoint = point
            capturedCount += captured

            if page.isWildcard {
                markSolved(lesson: lesson)
                playSound(captured: captured)
                return
            }

            let candidateHistory = moveHistory + [point]
            let matching = page.correctSequences.filter { $0.count >= candidateHistory.count && Array($0.prefix(candidateHistory.count)) == candidateHistory }

            guard !matching.isEmpty else {
                status = .wrong("这一手不对，再试试看（可点击「提示」查看要点）")
                playSound(captured: captured)
                return
            }

            moveHistory = candidateHistory
            playSound(captured: captured)

            // If any matching sequence is complete at this move, solved!
            if matching.contains(where: { $0.count == candidateHistory.count }) {
                markSolved(lesson: lesson)
                return
            }

            // Otherwise, play opponent's scripted reply from the first matching sequence
            let replyPoint = matching[0][candidateHistory.count]
            status = .waitingReply
            replyTask = Task { @MainActor in
                try? await Task.sleep(nanoseconds: 240_000_000)
                guard !Task.isCancelled else { return }
                var replyBoard = self.board
                if let replyCap = try? replyBoard.play(at: replyPoint, color: color.opposite) {
                    self.board = replyBoard
                    self.lastMovePoint = replyPoint
                    self.moveHistory.append(replyPoint)
                    self.playSound(captured: replyCap)
                    if matching.contains(where: { $0.count == self.moveHistory.count }) {
                        self.markSolved(lesson: lesson)
                    } else {
                        self.status = .playing
                    }
                } else {
                    self.status = .playing
                }
            }
        } catch {
            status = .wrong("此处为禁入点（不能自杀），请换一个交叉点")
        }
    }

    private func markSolved(lesson: OGSTutorialLesson) {
        status = .correct("回答正确！")
        if let page = currentPage {
            viewModel.markLessonCompleted(page.id)
        }
        let allDone = lesson.pages.allSatisfy { viewModel.completedLessonIDs.contains($0.id) }
        if allDone {
            viewModel.markLessonCompleted(lesson.id)
        }
        guard autoAdvance else { return }
        let hasNext = (pageIndex + 1 < lesson.pages.count) || (currentLessonGlobalIndex + 1 < allLessons.count)
        guard hasNext else { return }
        autoAdvanceTask?.cancel()
        autoAdvanceTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            guard !Task.isCancelled else { return }
            self.goNext()
        }
    }

    private func playSound(captured: Int) {
        guard viewModel.soundEnabled else { return }
        if captured > 0 {
            SoundEffectPlayer.shared.playCaptureSound()
        } else {
            SoundEffectPlayer.shared.playStoneSound()
        }
    }
}

private struct OGSTutorialBoardCanvas: View {
    let board: GoBoard
    let bounds: OGSTutorialBounds?
    let marks: [String: [BoardPoint]]
    let lastMovePoint: BoardPoint?
    let hintPoints: [BoardPoint]
    let isSolved: Bool
    let onTap: (BoardPoint) -> Void

    private var visibleRange: (minX: Int, maxX: Int, minY: Int, maxY: Int) {
        let size = board.size
        guard let b = bounds else {
            return (0, size - 1, 0, size - 1)
        }
        let minX = max(0, min(size - 1, b.left))
        let maxX = max(minX, min(size - 1, b.right))
        let minY = max(0, min(size - 1, b.top))
        let maxY = max(minY, min(size - 1, b.bottom))
        return (minX, maxX, minY, maxY)
    }

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let size = board.size
            let vr = visibleRange
            let cols = max(1, vr.maxX - vr.minX + 1)
            let rows = max(1, vr.maxY - vr.minY + 1)
            let span = max(cols, rows)
            let padding = max(18, side * 0.075)
            let step = span > 1 ? (side - padding * 2) / CGFloat(span - 1) : (side - padding * 2)
            let stoneRadius = step * 0.45

            let xOffset = padding + CGFloat(span - cols) * step * 0.5
            let yOffset = padding + CGFloat(span - rows) * step * 0.5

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
                for gx in vr.minX...vr.maxX {
                    let cx = xOffset + CGFloat(gx - vr.minX) * step
                    let topY = yOffset
                    let botY = yOffset + CGFloat(rows - 1) * step
                    grid.move(to: CGPoint(x: cx, y: topY))
                    grid.addLine(to: CGPoint(x: cx, y: botY))
                }
                for gy in vr.minY...vr.maxY {
                    let cy = yOffset + CGFloat(gy - vr.minY) * step
                    let leftX = xOffset
                    let rightX = xOffset + CGFloat(cols - 1) * step
                    grid.move(to: CGPoint(x: leftX, y: cy))
                    grid.addLine(to: CGPoint(x: rightX, y: cy))
                }
                context.stroke(grid, with: .color(Color.black.opacity(0.68)), lineWidth: 1)

                // Star points
                for star in starPoints(for: size) where star.x >= vr.minX && star.x <= vr.maxX && star.y >= vr.minY && star.y <= vr.maxY {
                    let cx = xOffset + CGFloat(star.x - vr.minX) * step
                    let cy = yOffset + CGFloat(star.y - vr.minY) * step
                    let r: CGFloat = 3.0
                    context.fill(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)), with: .color(.black.opacity(0.75)))
                }

                // Stones
                for gy in vr.minY...vr.maxY {
                    for gx in vr.minX...vr.maxX {
                        let pt = BoardPoint(x: gx, y: gy)
                        guard let color = board[pt] else { continue }
                        let cx = xOffset + CGFloat(gx - vr.minX) * step
                        let cy = yOffset + CGFloat(gy - vr.minY) * step
                        let shadowRect = CGRect(x: cx - stoneRadius + 1.0, y: cy - stoneRadius + 1.5, width: stoneRadius * 2, height: stoneRadius * 2)
                        context.fill(Path(ellipseIn: shadowRect), with: .color(.black.opacity(0.25)))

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
                                with: .color(isSolved ? .green : (color == .black ? .white.opacity(0.92) : .black.opacity(0.82))),
                                lineWidth: 2
                            )
                        }
                    }
                }

                // Marks (triangle, A/B/C)
                for (key, pts) in marks {
                    for pt in pts where pt.x >= vr.minX && pt.x <= vr.maxX && pt.y >= vr.minY && pt.y <= vr.maxY {
                        let cx = xOffset + CGFloat(pt.x - vr.minX) * step
                        let cy = yOffset + CGFloat(pt.y - vr.minY) * step
                        let stoneColor = board[pt]
                        let fg: Color = stoneColor == .black ? .white : (stoneColor == .white ? .black : Color(red: 0.08, green: 0.35, blue: 0.65))
                        if key == "triangle" {
                            let r = stoneRadius * 0.48
                            var tri = Path()
                            tri.move(to: CGPoint(x: cx, y: cy - r))
                            tri.addLine(to: CGPoint(x: cx + r * 0.88, y: cy + r * 0.7))
                            tri.addLine(to: CGPoint(x: cx - r * 0.88, y: cy + r * 0.7))
                            tri.closeSubpath()
                            context.stroke(tri, with: .color(fg), lineWidth: 1.8)
                        } else if key == "square" {
                            let s = stoneRadius * 0.74
                            let rect = CGRect(x: cx - s / 2, y: cy - s / 2, width: s, height: s)
                            context.stroke(Path(rect), with: .color(fg), lineWidth: 1.9)
                        } else if key == "cross" {
                            let r = stoneRadius * 0.34
                            var cross = Path()
                            cross.move(to: CGPoint(x: cx - r, y: cy - r))
                            cross.addLine(to: CGPoint(x: cx + r, y: cy + r))
                            cross.move(to: CGPoint(x: cx + r, y: cy - r))
                            cross.addLine(to: CGPoint(x: cx - r, y: cy + r))
                            context.stroke(cross, with: .color(fg), lineWidth: 2.0)
                        } else {
                            if board[pt] == nil {
                                let bgR = stoneRadius * 0.46
                                context.fill(
                                    Path(ellipseIn: CGRect(x: cx - bgR, y: cy - bgR, width: bgR * 2, height: bgR * 2)),
                                    with: .color(Color(red: 0.86, green: 0.68, blue: 0.40))
                                )
                            }
                            let fontSize = key.count >= 2 ? max(9, stoneRadius * 0.72) : max(10, stoneRadius * 0.88)
                            let text = Text(key).font(.system(size: fontSize, weight: .bold)).foregroundStyle(fg)
                            context.draw(text, at: CGPoint(x: cx, y: cy))
                        }
                    }
                }

                // Hints
                if !isSolved {
                    for pt in hintPoints where board[pt] == nil && pt.x >= vr.minX && pt.x <= vr.maxX && pt.y >= vr.minY && pt.y <= vr.maxY {
                        let cx = xOffset + CGFloat(pt.x - vr.minX) * step
                        let cy = yOffset + CGFloat(pt.y - vr.minY) * step
                        let r = stoneRadius * 0.56
                        context.stroke(
                            Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)),
                            with: .color(.teal),
                            lineWidth: 2.4
                        )
                    }
                }
            }
            .frame(width: side, height: side)
            .contentShape(Rectangle())
            .gesture(
                SpatialTapGesture()
                    .onEnded { value in
                        let gx = vr.minX + Int(((value.location.x - xOffset) / step).rounded())
                        let gy = vr.minY + Int(((value.location.y - yOffset) / step).rounded())
                        guard gx >= vr.minX, gx <= vr.maxX, gy >= vr.minY, gy <= vr.maxY else { return }
                        onTap(BoardPoint(x: gx, y: gy))
                    }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func starPoints(for size: Int) -> [BoardPoint] {
        switch size {
        case 9: return [
            BoardPoint(x: 2, y: 2), BoardPoint(x: 6, y: 2),
            BoardPoint(x: 4, y: 4),
            BoardPoint(x: 2, y: 6), BoardPoint(x: 6, y: 6)
        ]
        case 13: return [
            BoardPoint(x: 3, y: 3), BoardPoint(x: 9, y: 3),
            BoardPoint(x: 6, y: 6),
            BoardPoint(x: 3, y: 9), BoardPoint(x: 9, y: 9)
        ]
        case 19: return [
            BoardPoint(x: 3, y: 3), BoardPoint(x: 9, y: 3), BoardPoint(x: 15, y: 3),
            BoardPoint(x: 3, y: 9), BoardPoint(x: 9, y: 9), BoardPoint(x: 15, y: 9),
            BoardPoint(x: 3, y: 15), BoardPoint(x: 9, y: 15), BoardPoint(x: 15, y: 15)
        ]
        default: return []
        }
    }
}
