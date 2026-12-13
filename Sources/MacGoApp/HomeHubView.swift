import GoCore
import SwiftUI

struct HomeHubView: View {
    @Bindable var viewModel: GameViewModel
    let onOpenPhotoBoard: () -> Void
    let onImportSGF: () -> Void
    @State private var historyTab: HistoryRecordFilter = .all
    @State private var previewPhotoItem: PhotoPreviewItem?
    @State private var showSyncPopover = false
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    private var isCompactWidth: Bool {
        #if os(iOS)
        horizontalSizeClass == .compact
        #else
        false
        #endif
    }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MM-dd HH:mm"
        return f
    }()

    private var recommendedPuzzle: TsumegoPuzzle {
        TsumegoLibrary.all.first { !viewModel.solvedPuzzleIDs.contains($0.id) }
            ?? TsumegoLibrary.all[0]
    }

    private var recommendedClassic: ClassicGame {
        ClassicGamesLibrary.all.first {
            !viewModel.studiedClassicGameIDs.contains($0.id) && $0.sgf.contains("C[")
        }
            ?? ClassicGamesLibrary.all.first { !viewModel.studiedClassicGameIDs.contains($0.id) }
            ?? ClassicGamesLibrary.all[0]
    }

    private var nonPuzzleLessons: [AcademyLesson] {
        GoAcademyLibrary.lessons.filter { $0.category != .puzzles }
    }

    private var spotlightLesson: AcademyLesson {
        let curriculum = GoAcademyLibrary.curriculumLessons
        return curriculum.first { !viewModel.completedLessonIDs.contains($0.id) && $0.demoSGF != nil }
            ?? curriculum.first { $0.demoSGF != nil }
            ?? nonPuzzleLessons.first { !viewModel.completedLessonIDs.contains($0.id) && $0.demoSGF != nil }
            ?? nonPuzzleLessons[0]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: isCompactWidth ? 12 : 18) {
                heroBanner

                if viewModel.hasActiveBoardSession {
                    activeSessionCard
                }

                #if os(macOS)
                HStack(alignment: .top, spacing: 14) {
                    playAndLANCard
                    academyCard
                }
                .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .top, spacing: 12) {
                    photoBoardCard
                    liveBroadcastCompactCard
                    dailyPuzzleTile
                    classicGameTile
                }
                .fixedSize(horizontal: false, vertical: true)
                #else
                ViewThatFits(in: .horizontal) {
                    VStack(spacing: 12) {
                        HStack(alignment: .top, spacing: 12) {
                            playAndLANCard
                            academyCard
                        }
                        .fixedSize(horizontal: false, vertical: true)

                        HStack(alignment: .top, spacing: 10) {
                            photoBoardCard
                            liveBroadcastCompactCard
                            dailyPuzzleTile
                            classicGameTile
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(minWidth: 720)

                    VStack(spacing: 10) {
                        playAndLANCard
                        academyCard
                        HStack(alignment: .top, spacing: 10) {
                            photoBoardCard
                            liveBroadcastCompactCard
                        }
                        .fixedSize(horizontal: false, vertical: true)

                        HStack(alignment: .top, spacing: 10) {
                            dailyPuzzleTile
                            classicGameTile
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    }
                }
                #endif

                quickToolsBar

                historyCard
            }
            .padding(isCompactWidth ? 14 : 20)
            .frame(maxWidth: 980, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background(backgroundSurface)
        .sheet(item: $previewPhotoItem) { item in
            SavedPhotoPreviewSheet(
                url: item.url,
                title: item.title,
                quad: item.quad,
                board: item.board,
                boardSize: item.boardSize
            )
        }
    }

    private var backgroundSurface: some View {
        #if os(macOS)
        Color(nsColor: .windowBackgroundColor)
        #else
        Color(uiColor: .systemGroupedBackground)
        #endif
    }

    private var cardBackground: some ShapeStyle {
        #if os(macOS)
        Color.primary.opacity(0.045)
        #else
        Color(uiColor: .secondarySystemGroupedBackground)
        #endif
    }

    private var heroBanner: some View {
        let doneLessons = nonPuzzleLessons.filter { viewModel.completedLessonIDs.contains($0.id) }.count
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: isCompactWidth ? 12 : 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.87, green: 0.69, blue: 0.42),
                                    Color(red: 0.77, green: 0.57, blue: 0.30)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: isCompactWidth ? 52 : 62, height: isCompactWidth ? 52 : 62)
                        .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 3)

                    let stoneSize: CGFloat = isCompactWidth ? 14 : 17
                    VStack(spacing: isCompactWidth ? 3 : 4) {
                        HStack(spacing: isCompactWidth ? 3 : 4) {
                            Circle()
                                .fill(Color.black)
                                .frame(width: stoneSize, height: stoneSize)
                            Circle()
                                .fill(Color.white)
                                .overlay(Circle().stroke(Color.black.opacity(0.25), lineWidth: 0.6))
                                .frame(width: stoneSize, height: stoneSize)
                        }
                        HStack(spacing: isCompactWidth ? 3 : 4) {
                            Circle()
                                .fill(Color.white)
                                .overlay(Circle().stroke(Color.black.opacity(0.25), lineWidth: 0.6))
                                .frame(width: stoneSize, height: stoneSize)
                            Circle()
                                .fill(Color.black)
                                .frame(width: stoneSize, height: stoneSize)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("MacGo")
                        .font(isCompactWidth ? .title3.bold() : .title2.bold())

                    if !isCompactWidth {
                        heroStatsRow(doneLessons: doneLessons)
                    }
                }
                Spacer(minLength: 0)
            }

            if isCompactWidth {
                heroStatsRow(doneLessons: doneLessons)
            }
        }
        .padding(isCompactWidth ? 12 : 14)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    private func heroStatsRow(doneLessons: Int) -> some View {
        HStack(spacing: isCompactWidth ? 6 : 8) {
            statPill(
                label: "死活 \(viewModel.solvedPuzzleIDs.count)/\(TsumegoLibrary.all.count)",
                icon: "puzzlepiece.extension.fill",
                tint: .indigo
            )
            statPill(
                label: "名局 \(viewModel.studiedClassicGameIDs.count)/\(ClassicGamesLibrary.all.count)",
                icon: "books.vertical.fill",
                tint: .orange
            )
            statPill(
                label: "学堂 \(doneLessons)/\(nonPuzzleLessons.count)",
                icon: "graduationcap.fill",
                tint: .teal
            )
        }
    }

    private var activeSessionCard: some View {
        HStack(spacing: 12) {
            Image(systemName: viewModel.isLANMatchActive ? "wifi" : "checkerboard.rectangle")
                .font(.title3)
                .foregroundStyle(viewModel.isLANMatchActive ? .green : Color.accentColor)
                .frame(width: 34, height: 34)
                .background((viewModel.isLANMatchActive ? Color.green : Color.accentColor).opacity(0.14), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.isLANMatchActive ? "内网联机对局进行中" : "当前棋盘仍有活跃局面")
                    .font(.subheadline.bold())
                if let puzzle = viewModel.activePuzzle {
                    Text("\(puzzle.title)（\(puzzle.goal)）")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("\(viewModel.game.boardSize.displayName) · 已行 \(viewModel.game.history.count) 手")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Button {
                viewModel.isShowingHome = false
            } label: {
                Text("回到棋盘 →")
                    .lineLimit(1)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
            .fixedSize(horizontal: true, vertical: false)
        }
        .padding(14)
        .background((viewModel.isLANMatchActive ? Color.green : Color.accentColor).opacity(0.10), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke((viewModel.isLANMatchActive ? Color.green : Color.accentColor).opacity(0.35), lineWidth: 1)
        )
    }

    private var playAndLANCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("人机 / 双人联机对弈", systemImage: "cpu")
                    .font(.headline)
                Spacer()
                if viewModel.isLANMatchActive {
                    Text("联机中")
                        .font(.caption2.bold())
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Color.green.opacity(0.16), in: Capsule())
                        .foregroundStyle(.green)
                } else {
                    Text("AI · 本地 · 内网")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Picker("AI 引擎", selection: $viewModel.selectedEngineKind) {
                ForEach(AIEngineKind.allCases) { kind in
                    Text(kind.rawValue).tag(kind)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            Spacer(minLength: 0)

            HStack(spacing: 6) {
                quickPlayChip(title: "9 路快棋", size: .small)
                quickPlayChip(title: "13 路中盘", size: .medium)
                quickPlayChip(title: "19 路标准", size: .standard)
            }

            HStack(spacing: 8) {
                Button {
                    viewModel.showNewGameSheet = true
                } label: {
                    Label("自定义开局", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

                Button {
                    viewModel.showLANLobbySheet = true
                } label: {
                    Label(viewModel.isLANMatchActive ? "联机房" : "内网联机", systemImage: "wifi")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.teal)
            }
            .controlSize(.small)

            if let firstIP = viewModel.lanManager.localIPAddresses.first {
                Text("本机内网 IP：\(firstIP)")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.primary.opacity(0.07), lineWidth: 1)
        )
    }

    private var photoBoardCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("拍照数子", systemImage: "camera.viewfinder")
                    .font(.subheadline.bold())
                    .foregroundStyle(.teal)
                    .lineLimit(1)
                Spacer()
                Text("9/13/19 路")
                    .font(.caption2.bold())
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.teal.opacity(0.14), in: Capsule())
                    .foregroundStyle(.teal)
            }

            Text("自动识谱与数子")
                .font(.caption.weight(.semibold))
                .lineLimit(1)

            Text("拍棋盘直接点目或续下")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            Spacer(minLength: 0)

            Button {
                onOpenPhotoBoard()
            } label: {
                Label("拍照识图", systemImage: "camera.viewfinder")
                    .lineLimit(1)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.teal)
            .controlSize(.small)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.primary.opacity(0.07), lineWidth: 1)
        )
    }

    private var liveBroadcastCompactCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("赛事直播", systemImage: "play.tv")
                    .font(.subheadline.bold())
                    .foregroundStyle(.red)
                    .lineLimit(1)
                Spacer()
                Text("官方解说")
                    .font(.caption2.bold())
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.red.opacity(0.14), in: Capsule())
                    .foregroundStyle(.red)
            }

            Text("官方视频直播")
                .font(.caption.weight(.semibold))
                .lineLimit(1)

            Text("日本棋院 / Baduk TV / AGA")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            Spacer(minLength: 0)

            Button {
                viewModel.showLiveBroadcastSheet = true
            } label: {
                Label("观看直播", systemImage: "play.tv")
                    .lineLimit(1)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
            .controlSize(.small)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.primary.opacity(0.07), lineWidth: 1)
        )
    }

    private var academyCard: some View {
        let lesson = spotlightLesson
        let doneLessons = nonPuzzleLessons.filter { viewModel.completedLessonIDs.contains($0.id) }.count
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("围棋学院 · 系统课程", systemImage: "graduationcap.fill")
                    .font(.headline)
                    .foregroundStyle(.teal)
                Spacer()
                Text("\(doneLessons)/\(nonPuzzleLessons.count) 课")
                    .font(.caption2.bold())
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Color.teal.opacity(0.15), in: Capsule())
                    .foregroundStyle(.teal)
            }

            Text(lesson.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)

            Text(lesson.subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            ProgressView(value: Double(doneLessons), total: Double(max(1, nonPuzzleLessons.count)))
                .tint(.teal)

            Spacer(minLength: 0)

            HStack(spacing: 8) {
                Button {
                    viewModel.showAcademySheet = true
                } label: {
                    Label("进入围棋学院", systemImage: "book.pages.fill")
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.teal)

                if let sgf = lesson.demoSGF {
                    Button("继续演示") {
                        viewModel.markLessonCompleted(lesson.id)
                        viewModel.loadAcademyDemo(
                            title: lesson.title,
                            sgf: sgf,
                            startAtMove: lesson.demoStartMove ?? 0,
                            lessonID: lesson.id
                        )
                    }
                    .buttonStyle(.bordered)
                }
            }
            .controlSize(.small)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.teal.opacity(0.22), lineWidth: 1)
        )
    }

    private var dailyPuzzleTile: some View {
        let puzzle = recommendedPuzzle
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("每日精练", systemImage: "puzzlepiece.extension.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(.indigo)
                    .lineLimit(1)
                Spacer()
                Text(viewModel.puzzleStreak >= 2 ? "连胜\(viewModel.puzzleStreak)" : puzzle.difficulty)
                    .font(.caption2.bold())
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background((viewModel.puzzleStreak >= 2 ? Color.green : Color.indigo).opacity(0.15), in: Capsule())
                    .foregroundStyle(viewModel.puzzleStreak >= 2 ? .green : .indigo)
            }

            Text(puzzle.title)
                .font(.caption.weight(.semibold))
                .lineLimit(1)

            Text(puzzle.goal)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            Spacer(minLength: 0)

            HStack(spacing: 6) {
                Button {
                    viewModel.startPuzzle(puzzle)
                } label: {
                    Text("挑战")
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.indigo)

                Button("题库") {
                    viewModel.showAcademySheet = true
                }
                .buttonStyle(.bordered)
            }
            .controlSize(.small)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.primary.opacity(0.07), lineWidth: 1)
        )
    }

    private var classicGameTile: some View {
        let classic = recommendedClassic
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("名局赏析", systemImage: "books.vertical.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(.orange)
                    .lineLimit(1)
                Spacer()
                Text(classic.year)
                    .font(.caption2.bold())
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.orange.opacity(0.15), in: Capsule())
                    .foregroundStyle(.orange)
            }

            Text(classic.title)
                .font(.caption.weight(.semibold))
                .lineLimit(1)

            Text(classic.players)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            Spacer(minLength: 0)

            HStack(spacing: 6) {
                Button {
                    viewModel.loadClassicGame(classic, startAtMove: 0)
                    viewModel.toggleGuessMoveMode()
                } label: {
                    Text("猜一手")
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)

                Button("谱库") {
                    viewModel.showClassicGamesSheet = true
                }
                .buttonStyle(.bordered)
            }
            .controlSize(.small)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.primary.opacity(0.07), lineWidth: 1)
        )
    }

    private var quickToolsBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button {
                    onImportSGF()
                } label: {
                    Label("导入 SGF 文件", systemImage: "folder")
                }

                Button {
                    viewModel.importSGFFromClipboard()
                } label: {
                    Label("从剪贴板导入 SGF", systemImage: "doc.on.clipboard")
                }

                if viewModel.hasActiveBoardSession {
                    Button {
                        viewModel.copyBoardSnapshotToClipboard()
                    } label: {
                        Label("复制高清局面图", systemImage: "photo")
                    }
                }

                Button {
                    showSyncPopover.toggle()
                } label: {
                    let peersCount = viewModel.syncManager.discoveredPeers.count
                    let labelText: String = {
                        if viewModel.syncManager.isSyncing {
                            return "正在同步..."
                        } else if peersCount > 0 {
                            return "局域网同步（\(peersCount)台）"
                        } else if !viewModel.syncManager.autoSyncEnabled {
                            return "局域网同步（已关）"
                        } else {
                            return "局域网同步"
                        }
                    }()
                    Label(labelText, systemImage: peersCount > 0 ? "arrow.triangle.2.circlepath.circle.fill" : "arrow.triangle.2.circlepath")
                }
                .tint(viewModel.syncManager.discoveredPeers.isEmpty ? .primary : .teal)
                .popover(isPresented: $showSyncPopover) {
                    lanSyncPopover
                }

                #if os(macOS)
                Button {
                    viewModel.showSettingsSheet = true
                } label: {
                    Label("AI 与 GTP 引擎", systemImage: "gearshape")
                }
                #endif
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
    }

    private var lanSyncPopover: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("同网络数据同步", systemImage: "arrow.triangle.2.circlepath.circle.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(.teal)
                Spacer()
                Toggle("自动", isOn: Binding(
                    get: { viewModel.syncManager.autoSyncEnabled },
                    set: { viewModel.syncManager.autoSyncEnabled = $0 }
                ))
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.mini)
            }

            Text("同一 Wi-Fi 下自动合并 iOS 与 Mac 的对局棋谱、拍照原图、死活题、名局与围棋学院进度（只增不删、保留最新）。")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if viewModel.syncManager.discoveredPeers.isEmpty {
                Text("暂未发现同网段其他 MacGo 设备，请确保另一台设备也已打开 MacGo。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text("已发现设备：")
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                    ForEach(viewModel.syncManager.discoveredPeers) { peer in
                        Label(peer.name, systemImage: "laptopcomputer.and.iphone")
                            .font(.caption)
                    }
                }
            }

            if let summary = viewModel.syncManager.lastSyncSummary {
                Text(summary)
                    .font(.caption2)
                    .foregroundStyle(.teal)
            }

            HStack {
                Button {
                    viewModel.syncManager.syncNow()
                } label: {
                    Label(viewModel.syncManager.isSyncing ? "同步中..." : "立即同步", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.borderedProminent)
                .tint(.teal)
                .controlSize(.small)
                .disabled(viewModel.syncManager.discoveredPeers.isEmpty || viewModel.syncManager.isSyncing)

                Spacer()
            }
        }
        .padding(14)
        .frame(width: 280)
    }

    private var historyCard: some View {
        let allRecords = viewModel.historyStore.records
        let regularRecords = viewModel.historyStore.regularRecords
        let photoRecords = viewModel.historyStore.photoRecords
        let shownRecords: [SavedGameRecord]
        switch historyTab {
        case .all:
            shownRecords = allRecords
        case .regular:
            shownRecords = regularRecords
        case .photo:
            shownRecords = photoRecords
        }

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("历史记录", systemImage: "clock.arrow.circlepath")
                    .font(.subheadline.bold())

                Spacer()

                Button("查看全部") {
                    viewModel.openHistory(filter: historyTab)
                }
                .font(.caption)
                .buttonStyle(.plain)
                .foregroundStyle(Color.accentColor)
            }

            Picker("历史类型", selection: $historyTab) {
                Text("全部 (\(allRecords.count))").tag(HistoryRecordFilter.all)
                Text("对局 (\(regularRecords.count))").tag(HistoryRecordFilter.regular)
                Text("拍照数子 (\(photoRecords.count))").tag(HistoryRecordFilter.photo)
            }
            .pickerStyle(.segmented)

            if shownRecords.isEmpty {
                let emptyText: String = {
                    switch historyTab {
                    case .all:
                        return "暂无历史记录，对弈或通过上方拍照数子后将自动记录于此。"
                    case .regular:
                        return "暂无对局记录，开始一盘对弈后将自动保存于此。"
                    case .photo:
                        return "暂无拍照数子记录，通过上方拍照数子后将自动记录于此。"
                    }
                }()
                Text(emptyText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 6)
            } else {
                VStack(spacing: 8) {
                    ForEach(shownRecords.prefix(4)) { record in
                        historyRecordRow(record)
                    }
                }
            }
        }
        .padding(14)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.primary.opacity(0.07), lineWidth: 1)
        )
    }

    private func historyRecordRow(_ record: SavedGameRecord) -> some View {
        HStack(spacing: isCompactWidth ? 8 : 10) {
            Text(record.boardSize.displayName)
                .font(.caption2.bold())
                .lineLimit(1)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background((record.isPhotoRecord ? Color.teal : Color.accentColor).opacity(0.14), in: Capsule())
                .foregroundStyle(record.isPhotoRecord ? .teal : Color.accentColor)
                .fixedSize(horizontal: true, vertical: false)

            VStack(alignment: .leading, spacing: 2) {
                Text(record.isPhotoRecord ? record.displayTitle : "执\(record.humanColor == .black ? "黑" : "白") vs \(record.opponentName)")
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                HStack(spacing: 4) {
                    if record.isPhotoRecord {
                        Text("\(Self.dateFormatter.string(from: record.updatedAt)) · \(record.photoFilename != nil ? "含原图 · " : "")")
                    } else {
                        Text("\(Self.dateFormatter.string(from: record.updatedAt)) · \(record.moveCount) 手 ·")
                    }
                    Text(record.resultText)
                        .foregroundStyle(recordResultColor(record))
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }

            Spacer(minLength: 4)

            if let photoURL = viewModel.historyStore.photoURL(for: record) {
                Button {
                    previewPhotoItem = PhotoPreviewItem(record: record, url: photoURL)
                } label: {
                    Image(systemName: "photo")
                }
                .help("查看原图")
                .buttonStyle(.bordered)
                .controlSize(.mini)
                .fixedSize(horizontal: true, vertical: false)
            }

            Button {
                viewModel.loadSavedGame(record)
            } label: {
                let buttonTitle: String = {
                    if record.isPhotoRecord {
                        if record.isScoring { return isCompactWidth ? "点目" : "继续点目" }
                        if record.resultText == "进行中" { return isCompactWidth ? "继续" : "继续续下" }
                        return "查看"
                    }
                    return record.resultText == "进行中" ? (isCompactWidth ? "继续" : "继续对弈") : "复盘"
                }()
                Text(buttonTitle)
                    .lineLimit(1)
            }
            .buttonStyle(.bordered)
            .controlSize(.mini)
            .fixedSize(horizontal: true, vertical: false)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func recordResultColor(_ record: SavedGameRecord) -> Color {
        if record.resultText == "进行中" || record.resultText == "点目中" {
            return .secondary
        }
        let humanWon = (record.humanColor == .black && record.resultText.contains("黑胜"))
            || (record.humanColor == .white && record.resultText.contains("白胜"))
        return humanWon ? .green : .orange
    }

    private func quickPlayChip(title: String, size: BoardSize) -> some View {
        Button {
            let (pickedColor, _) = ColorSelectionOption.random.resolveColor()
            viewModel.startNewGame(
                size: size,
                humanColor: pickedColor,
                difficulty: viewModel.aiDifficulty,
                style: viewModel.aiStyle,
                mode: .humanVsAI,
                handicap: 0,
                statusMessage: "快棋随机执手：你执\(pickedColor.displayName)"
            )
        } label: {
            Text(title)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }

    private func statPill(label: String, icon: String, tint: Color) -> some View {
        Label(label, systemImage: icon)
            .font(.caption2.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .padding(.horizontal, isCompactWidth ? 7 : 8)
            .padding(.vertical, 3)
            .frame(maxWidth: isCompactWidth ? .infinity : nil)
            .background(tint.opacity(0.14), in: Capsule())
            .foregroundStyle(tint)
    }
}
