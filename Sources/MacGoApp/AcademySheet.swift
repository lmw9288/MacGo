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
    @State private var selectedCategory: AcademyCategory = .beginner
    @State private var showUnsolvedOnly: Bool = false
    @State private var showMistakesOnly: Bool = false
    @State private var showUnlearnedOnly: Bool = false
    @State private var puzzleDifficultyFilter: String = "全部"
    @State private var searchText: String = ""
    @State private var quizSelections: [String: Int] = [:]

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
                    Text("参考 Online-Go.com 体系：从零基础 8 步入门、吃子手筋、布局定式到死活闯关")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(AcademyCategory.allCases) { cat in
                        let isSelected = selectedCategory == cat
                        Button {
                            selectedCategory = cat
                        } label: {
                            Text(cat.rawValue)
                                .font(.caption.weight(isSelected ? .bold : .medium))
                                .lineLimit(1)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 6)
                                .background(
                                    isSelected ? Color.accentColor : Color.primary.opacity(0.06),
                                    in: Capsule()
                                )
                                .foregroundStyle(isSelected ? .white : .primary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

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
                        let categoryLessons = GoAcademyLibrary.lessons.filter { $0.category == selectedCategory }
                        let categoryDone = categoryLessons.filter { viewModel.completedLessonIDs.contains($0.id) }.count
                        let nonPuzzleLessons = GoAcademyLibrary.lessons.filter { $0.category != .puzzles }
                        let totalDone = nonPuzzleLessons.filter { viewModel.completedLessonIDs.contains($0.id) }.count
                        let nextLesson = categoryLessons.first(where: { !viewModel.completedLessonIDs.contains($0.id) && $0.demoSGF != nil })

                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 10) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(selectedCategory.rawValue)：已掌握 \(categoryDone) / \(categoryLessons.count) 课")
                                        .font(.caption.bold())
                                    Text("总学习进度 \(totalDone) / \(nonPuzzleLessons.count) 课")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Toggle("仅未学", isOn: $showUnlearnedOnly)
                                    .toggleStyle(.switch)
                                    .controlSize(.mini)
                                    .font(.caption2)
                                ProgressView(
                                    value: Double(categoryDone),
                                    total: Double(max(1, categoryLessons.count))
                                )
                                .frame(width: 84)
                            }

                            if let nextLesson, let sgf = nextLesson.demoSGF {
                                Button {
                                    viewModel.markLessonCompleted(nextLesson.id)
                                    viewModel.loadAcademyDemo(
                                        title: nextLesson.title,
                                        sgf: sgf,
                                        startAtMove: nextLesson.demoStartMove ?? 0
                                    )
                                    dismiss()
                                } label: {
                                    Label(
                                        nextLesson.stepNumber.map { "继续第 \($0) 课：\(nextLesson.title)" } ?? "继续学习：\(nextLesson.title)",
                                        systemImage: "play.fill"
                                    )
                                    .font(.caption.bold())
                                    .lineLimit(1)
                                    .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.borderedProminent)
                                .controlSize(.small)
                            }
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
            HStack(alignment: .center, spacing: 6) {
                if let step = lesson.stepNumber {
                    Text("第 \(step) 课")
                        .font(.caption2.bold())
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Color.accentColor.opacity(0.15), in: Capsule())
                        .foregroundStyle(Color.accentColor)
                }
                if let badge = lesson.levelBadge {
                    Text(badge)
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.teal.opacity(0.14), in: Capsule())
                        .foregroundStyle(.teal)
                }
                if isCompleted {
                    Label("已学习", systemImage: "checkmark.circle.fill")
                        .font(.caption2.bold())
                        .foregroundStyle(.teal)
                }
                Spacer()
                Text(lesson.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Text(lesson.title)
                .font(.headline)

            Text(lesson.content)
                .font(.callout)
                .foregroundStyle(.primary.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)

            if !lesson.keyTakeaways.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(lesson.keyTakeaways, id: \.self) { point in
                        HStack(alignment: .top, spacing: 6) {
                            Image(systemName: "checkmark.circle")
                                .font(.caption2)
                                .foregroundStyle(.teal)
                                .padding(.top, 2)
                            Text(point)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.teal.opacity(0.05), in: RoundedRectangle(cornerRadius: 8))
            }

            if let quiz = lesson.quickQuiz {
                quickQuizBox(lessonID: lesson.id, quiz: quiz)
            }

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

                if let puzzleID = lesson.practicePuzzleID,
                   let puzzle = TsumegoLibrary.all.first(where: { $0.id == puzzleID }) {
                    Button {
                        viewModel.markLessonCompleted(lesson.id)
                        viewModel.startPuzzle(puzzle)
                        dismiss()
                    } label: {
                        Label("随堂练一题", systemImage: "target")
                    }
                    .buttonStyle(.bordered)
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

    @ViewBuilder
    private func quickQuizBox(lessonID: String, quiz: AcademyQuiz) -> some View {
        let selected = quizSelections[lessonID]
        VStack(alignment: .leading, spacing: 6) {
            Label("随堂小测", systemImage: "questionmark.circle.fill")
                .font(.caption2.bold())
                .foregroundStyle(Color.accentColor)

            Text(quiz.question)
                .font(.caption.weight(.medium))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 6) {
                ForEach(Array(quiz.options.enumerated()), id: \.offset) { idx, option in
                    let isPicked = selected == idx
                    let isCorrect = idx == quiz.correctIndex
                    let bgColor: Color = {
                        guard isPicked else { return Color.primary.opacity(0.06) }
                        return isCorrect ? Color.green.opacity(0.18) : Color.orange.opacity(0.2)
                    }()
                    let fgColor: Color = {
                        guard isPicked else { return .primary }
                        return isCorrect ? .green : .orange
                    }()

                    Button {
                        quizSelections[lessonID] = idx
                        if isCorrect {
                            viewModel.markLessonCompleted(lessonID)
                        }
                    } label: {
                        Text(option)
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background(bgColor, in: Capsule())
                            .foregroundStyle(fgColor)
                    }
                    .buttonStyle(.plain)
                }
            }

            if let selected {
                Text((selected == quiz.correctIndex ? "答对了！" : "再想想：") + quiz.explanation)
                    .font(.caption2)
                    .foregroundStyle(selected == quiz.correctIndex ? .green : .orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.accentColor.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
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
