import GoCore
import SwiftUI

private enum AcademyMainTab: String, CaseIterable, Identifiable {
    case curriculum = "系统课程"
    case joseki = "定式专题"
    case catalog = "分类浏览"
    case puzzles = "死活题库"

    var id: String { rawValue }
}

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

    @AppStorage("MacGo.AcademyMainTab") private var mainTabRaw: String = AcademyMainTab.curriculum.rawValue
    private var mainTab: AcademyMainTab {
        get { AcademyMainTab(rawValue: mainTabRaw) ?? .curriculum }
        nonmutating set { mainTabRaw = newValue.rawValue }
    }
    @State private var expandedStageIDs: Set<String> = ["stage-1-basics"]
    @State private var expandedLessonIDs: Set<String> = []
    @State private var showUnsolvedOnly: Bool = false
    @State private var showMistakesOnly: Bool = false
    @State private var showUnlearnedOnly: Bool = false
    @State private var puzzleDifficultyFilter: String = "全部"
    @State private var searchText: String = ""
    @State private var quizSelections: [String: Int] = [:]

    private static let lessonsByID: [String: AcademyLesson] = Dictionary(
        uniqueKeysWithValues: GoAcademyLibrary.lessons.map { ($0.id, $0) }
    )

    private var curriculumLessons: [AcademyLesson] {
        GoAcademyLibrary.curriculumStages.flatMap { stage in
            stage.lessonIDs.compactMap { Self.lessonsByID[$0] }
        }
    }

    private var nextCurriculumLesson: AcademyLesson? {
        curriculumLessons.first(where: { !viewModel.completedLessonIDs.contains($0.id) })
            ?? curriculumLessons.first
    }

    private var filteredLessons: [AcademyLesson] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return GoAcademyLibrary.lessons.filter { lesson in
            if q.isEmpty && lesson.category != viewModel.academySelectedCategory {
                return false
            }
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
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("MacGo 围棋教学中心")
                        .font(.title3.bold())
                    Text("系统进阶课程 · 分类手筋定式 · 死活闯关题库")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            Picker("教学模式", selection: Binding(
                get: { mainTab },
                set: { mainTab = $0 }
            )) {
                ForEach(AcademyMainTab.allCases) { tab in
                    Text(tab.rawValue).tag(tab)
                }
            }
            .pickerStyle(.segmented)

            TextField(
                mainTab == .puzzles
                    ? "搜索死活题（如 倒扑 / 打劫 / 曲四 / 征子）..."
                    : (mainTab == .joseki
                        ? "搜索定式或布局（如 雪崩 / 大斜 / 飞刀 / 点三三）..."
                        : "全库搜索课程关键字（跨分类检索）..."),
                text: $searchText
            )
            .textFieldStyle(.roundedBorder)

            ScrollView {
                VStack(spacing: 10) {
                    switch mainTab {
                    case .curriculum:
                        curriculumContent
                    case .joseki:
                        josekiLibraryContent
                    case .catalog:
                        catalogContent
                    case .puzzles:
                        puzzlesContent
                    }
                }
                .padding(.vertical, 4)
            }
            #if os(macOS)
            .frame(minHeight: 380, maxHeight: 470)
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
        .frame(width: 640)
        #endif
        .onAppear {
            if let activeID = viewModel.activeAcademyLessonID,
               let activeStage = GoAcademyLibrary.curriculumStages.first(where: { $0.lessonIDs.contains(activeID) }) {
                expandedStageIDs = [activeStage.id]
                expandedLessonIDs.insert(activeID)
            } else if let nextStage = GoAcademyLibrary.curriculumStages.first(where: { stage in
                stage.lessonIDs.contains(where: { !viewModel.completedLessonIDs.contains($0) })
            }) {
                expandedStageIDs = [nextStage.id]
            }
            if let nextLesson = nextCurriculumLesson {
                expandedLessonIDs.insert(nextLesson.id)
            }
        }
    }

    // MARK: - 系统课程

    private var curriculumContent: some View {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let totalCount = curriculumLessons.count
        let doneCount = curriculumLessons.filter { viewModel.completedLessonIDs.contains($0.id) }.count
        return VStack(spacing: 10) {
            if !q.isEmpty {
                let matched = curriculumLessons.filter {
                    $0.title.lowercased().contains(q)
                        || $0.subtitle.lowercased().contains(q)
                        || $0.content.lowercased().contains(q)
                }
                if matched.isEmpty {
                    Text("系统课程中未找到匹配「\(searchText)」的内容")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 20)
                } else {
                    ForEach(Array(matched.enumerated()), id: \.element.id) { idx, lesson in
                        lessonCard(lesson, sequenceNumber: idx + 1, showCategoryBadge: true)
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("五阶系统课程进度：\(doneCount) / \(totalCount) 课")
                                .font(.subheadline.bold())
                            Text("按阶段循序渐进：从规则步法 → 吃子手筋 → 死活对杀 → 布局定式 → 中盘官子")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        ProgressView(value: Double(doneCount), total: Double(max(1, totalCount)))
                            .frame(width: 90)
                    }

                    if let next = nextCurriculumLesson {
                        HStack(spacing: 8) {
                            if let sgf = next.demoSGF {
                                Button {
                                    launchDemo(next, sgf: sgf)
                                } label: {
                                    Label("继续学习：\(next.title)", systemImage: "play.fill")
                                        .lineLimit(1)
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(.teal)
                                .controlSize(.small)
                            } else if let puzzleID = next.practicePuzzleID,
                                      let puzzle = TsumegoLibrary.all.first(where: { $0.id == puzzleID }) {
                                Button {
                                    viewModel.markLessonCompleted(next.id)
                                    viewModel.startPuzzle(puzzle)
                                    dismiss()
                                } label: {
                                    Label("随堂挑战：\(next.title)", systemImage: "target")
                                        .lineLimit(1)
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(.teal)
                                .controlSize(.small)
                            }
                        }
                    }
                }
                .padding(12)
                .background(Color.teal.opacity(0.09), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                ForEach(GoAcademyLibrary.curriculumStages) { stage in
                    stageSection(stage)
                }
            }
        }
    }

    private func stageSection(_ stage: GoAcademyLibrary.CurriculumStage) -> some View {
        let lessons = stage.lessonIDs.compactMap { Self.lessonsByID[$0] }
        let done = lessons.filter { viewModel.completedLessonIDs.contains($0.id) }.count
        let isExpanded = expandedStageIDs.contains(stage.id)
        let isStageDone = !lessons.isEmpty && done == lessons.count

        return VStack(alignment: .leading, spacing: 8) {
            Button {
                withAnimation(.easeInOut(duration: 0.18)) {
                    if isExpanded {
                        expandedStageIDs.remove(stage.id)
                    } else {
                        expandedStageIDs.insert(stage.id)
                    }
                }
            } label: {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            Text(stage.levelRange)
                                .font(.caption2.bold())
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background((isStageDone ? Color.green : Color.accentColor).opacity(0.15), in: Capsule())
                                .foregroundStyle(isStageDone ? .green : Color.accentColor)

                            Text(stage.title)
                                .font(.subheadline.bold())
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                        }

                        Text(stage.summary)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(isExpanded ? 3 : 1)
                    }

                    Spacer(minLength: 6)

                    Text("\(done)/\(lessons.count)")
                        .font(.caption.bold().monospacedDigit())
                        .foregroundStyle(isStageDone ? .green : .secondary)

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 8) {
                    ForEach(Array(lessons.enumerated()), id: \.element.id) { idx, lesson in
                        lessonCard(lesson, sequenceNumber: idx + 1, showCategoryBadge: false)
                    }
                }
                .padding(.top, 2)
            }
        }
        .padding(12)
        .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }

    // MARK: - 定式专题库

    private struct JosekiGroup: Identifiable {
        let id: String
        let title: String
        let subtitle: String
        let ids: [String]
    }

    private static let josekiGroups: [JosekiGroup] = [
        JosekiGroup(
            id: "grp-star",
            title: "星位高频定式",
            subtitle: "点三三、小飞挂、各类夹击与双飞燕",
            ids: [
                "joseki-33", "joseki-33-timing", "joseki-knight-approach",
                "joseki-star-low-pincer", "joseki-two-space-low-pincer",
                "joseki-star-high-pincer", "joseki-star-one-space-high",
                "joseki-star-large-knight", "joseki-double-wing"
            ]
        ),
        JosekiGroup(
            id: "grp-komoku",
            title: "小目与高目定式",
            subtitle: "无忧角、托退、高挂低挂与高目外靠",
            ids: [
                "joseki-komoku-shimari", "joseki-komoku-totui", "joseki-komoku-low-approach",
                "joseki-high-approach-tsuke", "joseki-tsuke-nobashi", "joseki-komoku-large-knight",
                "joseki-takamoku-tsuke", "joseki-corner-enclosures", "joseki-invasion-two-space",
                "joseki-aftermath-aji"
            ]
        ),
        JosekiGroup(
            id: "grp-complex",
            title: "三大难解定式与 AI 飞刀",
            subtitle: "雪崩（传统/AI）、大雪崩内拐、大斜、妖刀与芈氏飞刀",
            ids: [
                "joseki-avalanche-small", "joseki-avalanche-ai", "joseki-avalanche-large",
                "joseki-taisha", "joseki-mi-flying-dagger", "joseki-muramasa-yoto",
                "joseki-magic-sword-intro"
            ]
        ),
        JosekiGroup(
            id: "grp-fuseki",
            title: "经典布局阵型",
            subtitle: "三连星、中国流、小林流、二连星与错小目",
            ids: [
                "joseki-modern-balance", "joseki-9x9-opening", "joseki-sanrensei",
                "joseki-chinese-fuseki", "joseki-kobayashi-mini", "joseki-two-star-direction",
                "joseki-misaligned-komoku", "joseki-takamoku-mokuhazushi"
            ]
        )
    ]

    private var josekiLibraryContent: some View {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let allJoseki = GoAcademyLibrary.lessons.filter { $0.category == .joseki }
        let doneCount = allJoseki.filter { viewModel.completedLessonIDs.contains($0.id) }.count

        return VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("定式与布局专题库：已掌握 \(doneCount) / \(allJoseki.count) 个")
                        .font(.caption.bold())
                    Text("独立于系统课程主线，随时按角型或流派查阅完整手顺、避坑禁手与 AI 评估")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(10)
            .background(Color.accentColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))

            ForEach(Self.josekiGroups) { group in
                let items = group.ids.compactMap { Self.lessonsByID[$0] }.filter { lesson in
                    guard !q.isEmpty else { return true }
                    return lesson.title.lowercased().contains(q)
                        || lesson.subtitle.lowercased().contains(q)
                        || lesson.content.lowercased().contains(q)
                }
                if !items.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(group.title)
                                    .font(.subheadline.bold())
                                Text(group.subtitle)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(items.count) 节")
                                .font(.caption2.bold())
                                .foregroundStyle(.secondary)
                        }
                        ForEach(Array(items.enumerated()), id: \.element.id) { idx, lesson in
                            lessonCard(lesson, sequenceNumber: idx + 1, showCategoryBadge: false)
                        }
                    }
                    .padding(12)
                    .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
    }

    // MARK: - 分类浏览

    private var catalogContent: some View {
        let browsingCategories = AcademyCategory.allCases.filter { $0 != .puzzles }
        let isSearching = !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let categoryLessons = GoAcademyLibrary.lessons.filter { $0.category == viewModel.academySelectedCategory }
        let categoryDone = categoryLessons.filter { viewModel.completedLessonIDs.contains($0.id) }.count

        return VStack(spacing: 10) {
            if !isSearching {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(browsingCategories) { cat in
                            let catLessons = GoAcademyLibrary.lessons.filter { $0.category == cat }
                            let catDone = catLessons.filter { viewModel.completedLessonIDs.contains($0.id) }.count
                            let isSelected = viewModel.academySelectedCategory == cat
                            Button {
                                viewModel.academySelectedCategory = cat
                            } label: {
                                Text("\(cat.rawValue) \(catDone)/\(catLessons.count)")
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
            }

            HStack(spacing: 10) {
                Text(isSearching ? "全库匹配 \(filteredLessons.count) 课" : "\(viewModel.academySelectedCategory.rawValue)：已掌握 \(categoryDone) / \(categoryLessons.count) 课")
                    .font(.caption.bold())
                Spacer()
                Toggle("仅未学", isOn: $showUnlearnedOnly)
                    .toggleStyle(.switch)
                    .controlSize(.mini)
                    .font(.caption2)
                Button(expandedLessonIDs.isEmpty ? "全部展开" : "全部收起") {
                    if expandedLessonIDs.isEmpty {
                        expandedLessonIDs = Set(filteredLessons.map(\.id))
                    } else {
                        expandedLessonIDs.removeAll()
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color.teal.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))

            if filteredLessons.isEmpty {
                Text("当前筛选条件下无匹配课程")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 20)
            } else {
                ForEach(Array(filteredLessons.enumerated()), id: \.element.id) { idx, lesson in
                    lessonCard(lesson, sequenceNumber: isSearching ? lesson.stepNumber : (idx + 1), showCategoryBadge: isSearching)
                }
            }
        }
    }

    // MARK: - 死活题库

    private var puzzlesContent: some View {
        let beginnerAll = TsumegoLibrary.all.filter { $0.difficulty == "入门" }
        let advAll = TsumegoLibrary.all.filter { $0.difficulty == "进阶" }
        let beginnerDone = beginnerAll.filter { viewModel.solvedPuzzleIDs.contains($0.id) }.count
        let advDone = advAll.filter { viewModel.solvedPuzzleIDs.contains($0.id) }.count

        return VStack(spacing: 10) {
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

                HStack(spacing: 8) {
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
        }
    }

    // MARK: - Cards

    private func lessonCard(_ lesson: AcademyLesson, sequenceNumber: Int?, showCategoryBadge: Bool) -> some View {
        let isCompleted = viewModel.completedLessonIDs.contains(lesson.id)
        let isActive = viewModel.activeAcademyLessonID == lesson.id
        let isExpanded = expandedLessonIDs.contains(lesson.id)

        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 8) {
                Button {
                    withAnimation(.easeInOut(duration: 0.16)) {
                        if isExpanded {
                            expandedLessonIDs.remove(lesson.id)
                        } else {
                            expandedLessonIDs.insert(lesson.id)
                        }
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            if let num = sequenceNumber {
                                Text("第 \(num) 课")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.accentColor.opacity(0.15), in: Capsule())
                                    .foregroundStyle(Color.accentColor)
                            }
                            if showCategoryBadge {
                                Text(lesson.category.rawValue)
                                    .font(.caption2.weight(.semibold))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.purple.opacity(0.14), in: Capsule())
                                    .foregroundStyle(.purple)
                            }
                            if let badge = lesson.levelBadge {
                                Text(badge)
                                    .font(.caption2.weight(.semibold))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.teal.opacity(0.14), in: Capsule())
                                    .foregroundStyle(.teal)
                            }
                            if isActive {
                                Text("学习中")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.teal.opacity(0.18), in: Capsule())
                                    .foregroundStyle(.teal)
                            }
                            if isCompleted {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.caption)
                                    .foregroundStyle(.teal)
                            }
                        }

                        Text(lesson.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(isExpanded ? 2 : 1)

                        if !isExpanded {
                            Text(lesson.subtitle)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if !isExpanded {
                    if let sgf = lesson.demoSGF {
                        Button("演示") {
                            launchDemo(lesson, sgf: sgf)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.mini)
                    } else if let puzzleID = lesson.practicePuzzleID,
                              let puzzle = TsumegoLibrary.all.first(where: { $0.id == puzzleID }) {
                        Button("练题") {
                            viewModel.markLessonCompleted(lesson.id)
                            viewModel.startPuzzle(puzzle)
                            dismiss()
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                    }
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.16)) {
                        if isExpanded {
                            expandedLessonIDs.remove(lesson.id)
                        } else {
                            expandedLessonIDs.insert(lesson.id)
                        }
                    }
                } label: {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(4)
                }
                .buttonStyle(.plain)
            }

            if isExpanded {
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

                if !lesson.realGameRefs.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Label("真实名局出处", systemImage: "books.vertical.fill")
                            .font(.caption2.bold())
                            .foregroundStyle(.orange)
                        ForEach(Array(lesson.realGameRefs.enumerated()), id: \.offset) { _, ref in
                            HStack(spacing: 8) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(ref.title)
                                        .font(.caption.bold())
                                    Text(ref.detail)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if let gid = ref.classicGameID,
                                   let classic = ClassicGamesLibrary.all.first(where: { $0.id == gid }) {
                                    Button(ref.jumpMove.map { "跳转第 \($0) 手" } ?? "看该局") {
                                        viewModel.markLessonCompleted(lesson.id)
                                        viewModel.loadClassicGame(classic, startAtMove: ref.jumpMove ?? classic.highlightMove)
                                        dismiss()
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.mini)
                                }
                            }
                            .padding(7)
                            .background(Color.orange.opacity(0.07), in: RoundedRectangle(cornerRadius: 7))
                        }
                    }
                }

                HStack(spacing: 8) {
                    if let sgf = lesson.demoSGF {
                        Button {
                            launchDemo(lesson, sgf: sgf)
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
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background((isActive ? Color.teal.opacity(0.08) : Color.primary.opacity(0.04)), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(isActive ? Color.teal.opacity(0.55) : (isExpanded ? Color.accentColor.opacity(0.28) : Color.primary.opacity(0.06)), lineWidth: isActive ? 1.5 : 1)
        )
    }

    private func launchDemo(_ lesson: AcademyLesson, sgf: String) {
        viewModel.loadAcademyDemo(
            title: lesson.title,
            sgf: sgf,
            startAtMove: lesson.demoStartMove ?? 0,
            lessonID: lesson.id
        )
        dismiss()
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

            LazyVGrid(columns: [GridItem(.adaptive(minimum: isCompactWidth ? 130 : 150), spacing: 6)], alignment: .leading, spacing: 6) {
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
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 6)
                            .background(bgColor, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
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
                        .font(.subheadline.weight(.semibold))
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
                Text(puzzle.goal)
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
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }
}
