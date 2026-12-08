import GoCore
import SwiftUI

struct HomeHubView: View {
    @Bindable var viewModel: GameViewModel
    let onOpenPhotoBoard: () -> Void
    let onImportSGF: () -> Void
    @State private var historyTab: HistoryRecordFilter = .all
    @State private var previewPhotoItem: PhotoPreviewItem?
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
        nonPuzzleLessons.first { !viewModel.completedLessonIDs.contains($0.id) && $0.demoSGF != nil }
            ?? nonPuzzleLessons.first { !viewModel.completedLessonIDs.contains($0.id) }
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
                    photoBoardCard
                }
                HStack(alignment: .top, spacing: 14) {
                    puzzleCard
                    classicCard
                }
                #else
                ViewThatFits(in: .horizontal) {
                    VStack(spacing: 14) {
                        HStack(alignment: .top, spacing: 12) {
                            playAndLANCard
                            photoBoardCard
                        }
                        HStack(alignment: .top, spacing: 12) {
                            puzzleCard
                            classicCard
                        }
                    }
                    .frame(minWidth: 660)

                    VStack(spacing: 12) {
                        playAndLANCard
                        photoBoardCard
                        puzzleCard
                        classicCard
                    }
                }
                #endif

                quickToolsBar

                historyCard

                lessonSpotlightCard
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
                    Text("MacGo 围棋玄关")
                        .font(isCompactWidth ? .title3.bold() : .title2.bold())
                    Text("人机与局域网对弈 · 拍照数子 · \(TsumegoLibrary.all.count) 关死活 · \(ClassicGamesLibrary.all.count) 局名谱")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    if !isCompactWidth {
                        heroStatsRow(doneLessons: doneLessons)
                            .padding(.top, 2)
                    }
                }
                Spacer(minLength: 0)
            }

            if isCompactWidth {
                heroStatsRow(doneLessons: doneLessons)
            }
        }
        .padding(isCompactWidth ? 14 : 16)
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

            Text("内置 MCTS + RAVE 引擎（支持 GTP 接入），也支持同屏双人或同一 Wi-Fi 下 Mac 与 iPhone/iPad 联机手谈。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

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
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.primary.opacity(0.07), lineWidth: 1)
        )
    }

    private var photoBoardCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("拍照数子 / 续下", systemImage: "camera.viewfinder")
                    .font(.headline)
                    .foregroundStyle(.teal)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Spacer()
                Text("支持 9/13/19 路")
                    .font(.caption2.bold())
                    .lineLimit(1)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Color.teal.opacity(0.14), in: Capsule())
                    .foregroundStyle(.teal)
                    .fixedSize(horizontal: true, vertical: false)
            }

            Text("拍摄或选取棋盘照片自动识别黑白子与路数，可微调角点或落子纠错后直接进入点目数子、死子调整，或加载为常规棋局继续手谈。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: isCompactWidth ? 6 : 8) {
                Label("相机拍照", systemImage: "camera")
                Text("·")
                Label("相册选图", systemImage: "photo")
                Text("·")
                Label("数子/续下", systemImage: "square.grid.3x3")
            }
            .font(.caption2)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .foregroundStyle(.secondary)

            Button {
                onOpenPhotoBoard()
            } label: {
                Label("拍照 / 识图数子", systemImage: "camera.viewfinder")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.teal)
            .controlSize(.small)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.primary.opacity(0.07), lineWidth: 1)
        )
    }

    private var puzzleCard: some View {
        let puzzle = recommendedPuzzle
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("每日死活精练", systemImage: "puzzlepiece.extension.fill")
                    .font(.headline)
                    .foregroundStyle(.indigo)
                Spacer()
                if viewModel.puzzleStreak >= 2 {
                    Text("连胜 \(viewModel.puzzleStreak)")
                        .font(.caption2.bold())
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Color.green.opacity(0.16), in: Capsule())
                        .foregroundStyle(.green)
                }
                Text(puzzle.difficulty)
                    .font(.caption2.bold())
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Color.indigo.opacity(0.15), in: Capsule())
                    .foregroundStyle(.indigo)
            }

            Text("\(puzzle.title)（\(puzzle.goal)）")
                .font(.subheadline.weight(.semibold))

            Text(puzzle.readableHint)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)

            VStack(spacing: 8) {
                if isCompactWidth {
                    Button {
                        viewModel.startPuzzle(puzzle)
                    } label: {
                        Label("立刻挑战", systemImage: "play.fill")
                            .lineLimit(1)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.indigo)

                    HStack(spacing: 8) {
                        puzzleSecondaryActionButton(puzzle: puzzle)
                            .frame(maxWidth: .infinity)
                        Button {
                            viewModel.showAcademySheet = true
                        } label: {
                            Text("题库")
                                .lineLimit(1)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                } else {
                    HStack(spacing: 8) {
                        Button {
                            viewModel.startPuzzle(puzzle)
                        } label: {
                            Label("立刻挑战", systemImage: "play.fill")
                                .lineLimit(1)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.indigo)

                        puzzleSecondaryActionButton(puzzle: puzzle)

                        Button("题库") {
                            viewModel.showAcademySheet = true
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
            .controlSize(.small)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.primary.opacity(0.07), lineWidth: 1)
        )
    }

    private var classicCard: some View {
        let classic = recommendedClassic
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("名局赏析 · 猜一手", systemImage: "books.vertical.fill")
                    .font(.headline)
                    .foregroundStyle(.orange)
                Spacer()
                Text(classic.year)
                    .font(.caption2.bold())
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Color.orange.opacity(0.15), in: Capsule())
                    .foregroundStyle(.orange)
            }

            Text("\(classic.title)")
                .font(.subheadline.weight(.semibold))

            Text("\(classic.players)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            VStack(spacing: 8) {
                if isCompactWidth {
                    Button {
                        viewModel.loadClassicGame(classic, startAtMove: 0)
                        viewModel.toggleGuessMoveMode()
                    } label: {
                        Label("猜一手挑战", systemImage: "sparkles")
                            .lineLimit(1)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)

                    HStack(spacing: 8) {
                        Button {
                            viewModel.loadClassicGame(classic, startAtMove: classic.highlightMove)
                        } label: {
                            Text("直达妙手")
                                .lineLimit(1)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)

                        Button {
                            viewModel.showClassicGamesSheet = true
                        } label: {
                            Text("\(ClassicGamesLibrary.all.count) 局谱库")
                                .lineLimit(1)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                } else {
                    HStack(spacing: 8) {
                        Button {
                            viewModel.loadClassicGame(classic, startAtMove: 0)
                            viewModel.toggleGuessMoveMode()
                        } label: {
                            Label("猜一手挑战", systemImage: "sparkles")
                                .lineLimit(1)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.orange)

                        Button("直达妙手") {
                            viewModel.loadClassicGame(classic, startAtMove: classic.highlightMove)
                        }
                        .buttonStyle(.bordered)

                        Button("\(ClassicGamesLibrary.all.count) 局谱库") {
                            viewModel.showClassicGamesSheet = true
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
            .controlSize(.small)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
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
                    viewModel.showAcademySheet = true
                } label: {
                    Label("围棋学院", systemImage: "graduationcap.fill")
                }
                .tint(.teal)

                Button {
                    viewModel.showLiveBroadcastSheet = true
                } label: {
                    Label("赛事直播 / 解说", systemImage: "play.tv")
                }
                .tint(.red)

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

    private var lessonSpotlightCard: some View {
        let lesson = spotlightLesson
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Label("围棋小课堂 · \(lesson.category.rawValue)", systemImage: "lightbulb.fill")
                    .font(.caption2.bold())
                    .foregroundStyle(.teal)
                    .lineLimit(1)
                Text(lesson.title)
                    .font(.caption.bold())
                    .lineLimit(1)
                Text(lesson.content)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 8)
            if let sgf = lesson.demoSGF {
                Button {
                    viewModel.markLessonCompleted(lesson.id)
                    viewModel.loadAcademyDemo(
                        title: lesson.title,
                        sgf: sgf,
                        startAtMove: lesson.demoStartMove ?? 0,
                        lessonID: lesson.id
                    )
                } label: {
                    Text("上盘演示")
                        .lineLimit(1)
                }
                .buttonStyle(.borderedProminent)
                .tint(.teal)
                .controlSize(.small)
                .fixedSize(horizontal: true, vertical: false)
            } else {
                Button {
                    viewModel.showAcademySheet = true
                } label: {
                    Text("去学堂")
                        .lineLimit(1)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .fixedSize(horizontal: true, vertical: false)
            }
        }
        .padding(12)
        .background(Color.teal.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.teal.opacity(0.22), lineWidth: 1)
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

    @ViewBuilder
    private func puzzleSecondaryActionButton(puzzle: TsumegoPuzzle) -> some View {
        if let firstMistake = TsumegoLibrary.all.first(where: { viewModel.mistakePuzzleIDs.contains($0.id) }) {
            Button {
                viewModel.startPuzzle(firstMistake)
            } label: {
                Label("错题(\(viewModel.mistakePuzzleIDs.count))", systemImage: "exclamationmark.circle")
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .frame(maxWidth: isCompactWidth ? .infinity : nil)
            }
            .buttonStyle(.bordered)
            .tint(.orange)
        } else {
            Button {
                let pool = TsumegoLibrary.all.filter { !viewModel.solvedPuzzleIDs.contains($0.id) }
                let picked = (pool.isEmpty ? TsumegoLibrary.all : pool).randomElement() ?? puzzle
                viewModel.startPuzzle(picked)
            } label: {
                Label("随机", systemImage: "shuffle")
                    .lineLimit(1)
                    .frame(maxWidth: isCompactWidth ? .infinity : nil)
            }
            .buttonStyle(.bordered)
        }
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
