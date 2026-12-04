import GoCore
import SwiftUI

struct GoAcademySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif
    @Bindable var viewModel: GameViewModel

    private var isCompactWidth: Bool {
        #if os(iOS)
        horizontalSizeClass == .compact
        #else
        false
        #endif
    }
    @State private var selectedCategory: AcademyCategory = .rules
    @State private var showUnsolvedOnly: Bool = false
    @State private var showMistakesOnly: Bool = false
    @State private var showUnlearnedOnly: Bool = false
    @State private var puzzleDifficultyFilter: String = "全部"
    @State private var searchText: String = ""

    private var filteredLessons: [AcademyLesson] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return GoAcademyLibrary.lessons.filter { lesson in
            guard lesson.category == selectedCategory else { return false }
            if showUnlearnedOnly && viewModel.completedLessonIDs.contains(lesson.id) {
                return false
            }
            guard !q.isEmpty else { return true }
            return lesson.title.lowercased().contains(q)
                || lesson.subtitle.lowercased().contains(q)
                || lesson.content.lowercased().contains(q)
        }
    }

    private var displayedPuzzles: [TsumegoPuzzle] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return TsumegoLibrary.all.filter { puzzle in
            if showUnsolvedOnly && viewModel.solvedPuzzleIDs.contains(puzzle.id) {
                return false
            }
            if showMistakesOnly && !viewModel.mistakePuzzleIDs.contains(puzzle.id) {
                return false
            }
            if puzzleDifficultyFilter != "全部" && puzzle.difficulty != puzzleDifficultyFilter {
                return false
            }
            guard !q.isEmpty else { return true }
            return puzzle.title.lowercased().contains(q)
                || puzzle.goal.lowercased().contains(q)
                || puzzle.readableHint.lowercased().contains(q)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("MacGo 围棋教学中心")
                        .font(.title3.bold())
                    Text("包含规则术语、经典定式演示、名局关键手精解与软件操作指南")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            Picker("分类", selection: $selectedCategory) {
                ForEach(AcademyCategory.allCases) { cat in
                    Text(cat.rawValue).tag(cat)
                }
            }
            .pickerStyle(.segmented)

            TextField(
                selectedCategory == .puzzles ? "搜索死活题（如 倒扑 / 打劫 / 曲四 / 征子）..." : "搜索教程关键字...",
                text: $searchText
            )
            .textFieldStyle(.roundedBorder)

            ScrollView {
                VStack(spacing: 10) {
                    if selectedCategory == .puzzles {
                        let beginnerAll = TsumegoLibrary.all.filter { $0.difficulty == "入门" }
                        let advAll = TsumegoLibrary.all.filter { $0.difficulty == "进阶" }
                        let beginnerDone = beginnerAll.filter { viewModel.solvedPuzzleIDs.contains($0.id) }.count
                        let advDone = advAll.filter { viewModel.solvedPuzzleIDs.contains($0.id) }.count

                        VStack(spacing: 8) {
                            HStack(spacing: 10) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("闯关进度：已通关 \(viewModel.solvedPuzzleIDs.count) / \(TsumegoLibrary.all.count) 题")
                                        .font(.caption.bold())
                                    Text("入门 \(beginnerDone)/\(beginnerAll.count) · 进阶 \(advDone)/\(advAll.count)")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                ProgressView(
                                    value: Double(viewModel.solvedPuzzleIDs.count),
                                    total: Double(max(1, TsumegoLibrary.all.count))
                                )
                                .frame(width: 90)
                            }

                            HStack(spacing: 14) {
                                Toggle("仅看错题(\(viewModel.mistakePuzzleIDs.count))", isOn: $showMistakesOnly)
                                    .toggleStyle(.switch)
                                    .controlSize(.mini)
                                    .font(.caption2)
                                Toggle("仅未通关", isOn: $showUnsolvedOnly)
                                    .toggleStyle(.switch)
                                    .controlSize(.mini)
                                    .font(.caption2)
                                Spacer()
                            }

                            Picker("难度", selection: $puzzleDifficultyFilter) {
                                ForEach(["全部", "入门", "进阶"], id: \.self) { level in
                                    Text(level).tag(level)
                                }
                            }
                            .pickerStyle(.segmented)

                            if isCompactWidth {
                                VStack(spacing: 8) {
                                    if let nextUnsolved = TsumegoLibrary.all.first(where: { !viewModel.solvedPuzzleIDs.contains($0.id) }) {
                                        Button {
                                            viewModel.startPuzzle(nextUnsolved)
                                            dismiss()
                                        } label: {
                                            Label("下一道（\(nextUnsolved.title)）", systemImage: "play.fill")
                                                .lineLimit(1)
                                                .frame(maxWidth: .infinity)
                                        }
                                        .buttonStyle(.borderedProminent)
                                    }

                                    Button {
                                        let pool = TsumegoLibrary.all.filter { !viewModel.solvedPuzzleIDs.contains($0.id) }
                                        let picked = (pool.isEmpty ? TsumegoLibrary.all : pool).randomElement() ?? TsumegoLibrary.all[0]
                                        viewModel.startPuzzle(picked)
                                        dismiss()
                                    } label: {
                                        Label("随机一题", systemImage: "shuffle")
                                            .lineLimit(1)
                                            .frame(maxWidth: .infinity)
                                    }
                                    .buttonStyle(.bordered)
                                }
                                .controlSize(.small)
                            } else {
                                HStack(spacing: 8) {
                                    if let nextUnsolved = TsumegoLibrary.all.first(where: { !viewModel.solvedPuzzleIDs.contains($0.id) }) {
                                        Button {
                                            viewModel.startPuzzle(nextUnsolved)
                                            dismiss()
                                        } label: {
                                            Label("下一道未通关（\(nextUnsolved.title)）", systemImage: "play.fill")
                                                .lineLimit(1)
                                                .frame(maxWidth: .infinity)
                                        }
                                        .buttonStyle(.borderedProminent)
                                        .controlSize(.small)
                                    }

                                    Button {
                                        let pool = TsumegoLibrary.all.filter { !viewModel.solvedPuzzleIDs.contains($0.id) }
                                        let picked = (pool.isEmpty ? TsumegoLibrary.all : pool).randomElement() ?? TsumegoLibrary.all[0]
                                        viewModel.startPuzzle(picked)
                                        dismiss()
                                    } label: {
                                        Label("随机一题", systemImage: "shuffle")
                                            .lineLimit(1)
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)
                                }
                            }
                        }
                        .padding(10)
                        .background(Color.accentColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))

                        if displayedPuzzles.isEmpty {
                            let allDone = viewModel.solvedPuzzleIDs.count >= TsumegoLibrary.all.count
                            Text(allDone ? "全部 \(TsumegoLibrary.all.count) 道死活题已全部通关，太棒了！" : "当前搜索或筛选条件下无匹配题目")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                                .padding(.vertical, 20)
                        } else {
                            ForEach(displayedPuzzles) { puzzle in
                                puzzleCard(puzzle)
                            }
                        }
                    } else {
                        let nonPuzzleLessons = GoAcademyLibrary.lessons.filter { $0.category != .puzzles }
                        let doneCount = nonPuzzleLessons.filter { viewModel.completedLessonIDs.contains($0.id) }.count
                        HStack(spacing: 10) {
                            Text("专题学习进度：已掌握 \(doneCount) / \(nonPuzzleLessons.count) 课")
                                .font(.caption.bold())
                            Spacer()
                            Toggle("仅未学", isOn: $showUnlearnedOnly)
                                .toggleStyle(.switch)
                                .controlSize(.mini)
                                .font(.caption2)
                            ProgressView(
                                value: Double(doneCount),
                                total: Double(max(1, nonPuzzleLessons.count))
                            )
                            .frame(width: 90)
                        }
                        .padding(10)
                        .background(Color.teal.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))

                        if filteredLessons.isEmpty {
                            Text("当前筛选条件下无匹配课程")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                                .padding(.vertical, 20)
                        } else {
                            ForEach(filteredLessons) { lesson in
                                lessonCard(lesson)
                            }
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            #if os(macOS)
            .frame(minHeight: 360, maxHeight: 450)
            #endif

            HStack {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        Button("OGS 入门教程") {
                            if let url = URL(string: "https://online-go.com/learn-to-play-go") { openURL(url) }
                        }
                        Button("OGS 定式辞典") {
                            if let url = URL(string: "https://online-go.com/joseki") { openURL(url) }
                        }
                        Button("OGS 死活题库") {
                            if let url = URL(string: "https://online-go.com/puzzles") { openURL(url) }
                        }
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                }
                Spacer()
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
        }
        .padding(isCompactWidth ? 14 : 20)
        #if os(macOS)
        .frame(width: 620)
        #endif
    }

    private func lessonCard(_ lesson: AcademyLesson) -> some View {
        let isCompleted = viewModel.completedLessonIDs.contains(lesson.id)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(lesson.title)
                    .font(.headline)
                if isCompleted {
                    Label("已学习", systemImage: "checkmark.circle.fill")
                        .font(.caption2.bold())
                        .foregroundStyle(.teal)
                }
                Spacer()
                Text(lesson.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text(lesson.content)
                .font(.callout)
                .foregroundStyle(.primary.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                if let sgf = lesson.demoSGF {
                    Button {
                        viewModel.markLessonCompleted(lesson.id)
                        viewModel.loadAcademyDemo(
                            title: lesson.title,
                            sgf: sgf,
                            startAtMove: lesson.demoStartMove ?? 0
                        )
                        dismiss()
                    } label: {
                        Label("在棋盘演示", systemImage: "play.rectangle")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }

                if let classicID = lesson.classicGameID,
                   let classic = ClassicGamesLibrary.all.first(where: { $0.id == classicID }) {
                    Button {
                        viewModel.markLessonCompleted(lesson.id)
                        viewModel.loadClassicGame(classic, startAtMove: classic.highlightMove)
                        dismiss()
                    } label: {
                        Label("跳转棋盘：\(classic.highlightLabel)", systemImage: "books.vertical")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }

                Spacer()

                if !isCompleted {
                    Button("标记已学") {
                        viewModel.markLessonCompleted(lesson.id)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }

    private func puzzleCard(_ puzzle: TsumegoPuzzle) -> some View {
        let isSolved = viewModel.solvedPuzzleIDs.contains(puzzle.id)
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(puzzle.difficulty)
                        .font(.caption2.bold())
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(puzzle.difficulty == "入门" ? Color.green.opacity(0.18) : Color.orange.opacity(0.18), in: Capsule())
                    Text(puzzle.title)
                        .font(.headline)
                    if isSolved {
                        Label("已通关", systemImage: "checkmark.seal.fill")
                            .font(.caption2.bold())
                            .foregroundStyle(.green)
                    }
                    if viewModel.mistakePuzzleIDs.contains(puzzle.id) {
                        Label("错题本", systemImage: "exclamationmark.circle.fill")
                            .font(.caption2.bold())
                            .foregroundStyle(.orange)
                    }
                }
                Text("\(puzzle.goal) · \(puzzle.readableHint)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                viewModel.startPuzzle(puzzle)
                dismiss()
            } label: {
                Text(isSolved ? "重刷" : "开始挑战")
                    .lineLimit(1)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
            .fixedSize(horizontal: true, vertical: false)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }
}
