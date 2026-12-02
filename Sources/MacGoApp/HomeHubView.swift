import GoCore
import SwiftUI

struct HomeHubView: View {
    @Bindable var viewModel: GameViewModel
    let onOpenPhotoBoard: () -> Void
    let onImportSGF: () -> Void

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
            VStack(alignment: .leading, spacing: 18) {
                heroBanner

                if viewModel.hasActiveBoardSession {
                    activeSessionCard
                }

                #if os(macOS)
                HStack(alignment: .top, spacing: 14) {
                    playCard
                    lanCard
                }
                HStack(alignment: .top, spacing: 14) {
                    puzzleCard
                    classicCard
                }
                #else
                ViewThatFits(in: .horizontal) {
                    VStack(spacing: 14) {
                        HStack(alignment: .top, spacing: 12) {
                            playCard
                            lanCard
                        }
                        HStack(alignment: .top, spacing: 12) {
                            puzzleCard
                            classicCard
                        }
                    }
                    .frame(minWidth: 660)

                    VStack(spacing: 12) {
                        playCard
                        lanCard
                        puzzleCard
                        classicCard
                    }
                }
                #endif

                quickToolsBar

                lessonSpotlightCard

                if !viewModel.historyStore.records.isEmpty {
                    recentGamesCard
                }
            }
            .padding(20)
            .frame(maxWidth: 980, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background(backgroundSurface)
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
        HStack(spacing: 16) {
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
                    .frame(width: 62, height: 62)
                    .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 3)

                VStack(spacing: 4) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.black)
                            .frame(width: 17, height: 17)
                        Circle()
                            .fill(Color.white)
                            .overlay(Circle().stroke(Color.black.opacity(0.25), lineWidth: 0.6))
                            .frame(width: 17, height: 17)
                    }
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.white)
                            .overlay(Circle().stroke(Color.black.opacity(0.25), lineWidth: 0.6))
                            .frame(width: 17, height: 17)
                        Circle()
                            .fill(Color.black)
                            .frame(width: 17, height: 17)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 5) {
                Text("MacGo 围棋玄关")
                    .font(.title2.bold())
                Text("手谈对弈 · 局域网双人对战 · \(TsumegoLibrary.all.count) 关死活详解 · \(ClassicGamesLibrary.all.count) 局名谱赏析")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 8) {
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
                    let doneLessons = nonPuzzleLessons.filter { viewModel.completedLessonIDs.contains($0.id) }.count
                    statPill(
                        label: "学堂 \(doneLessons)/\(nonPuzzleLessons.count)",
                        icon: "graduationcap.fill",
                        tint: .teal
                    )
                }
                .padding(.top, 2)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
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
            Button("回到棋盘 →") {
                viewModel.isShowingHome = false
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
        }
        .padding(14)
        .background((viewModel.isLANMatchActive ? Color.green : Color.accentColor).opacity(0.10), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke((viewModel.isLANMatchActive ? Color.green : Color.accentColor).opacity(0.35), lineWidth: 1)
        )
    }

    private var playCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("人机 / 本地对弈", systemImage: "cpu")
                    .font(.headline)
                Spacer()
                Text("支持五大师风")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Text("内置 MCTS + RAVE 引擎（支持入门/进阶/高手/GTP 接入），也可以同屏双人手谈或让子对局。")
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
                    let outcome = NigiriOutcome.draw()
                    viewModel.startNewGame(
                        size: .standard,
                        humanColor: outcome.challengerGetsBlack ? .black : .white,
                        difficulty: viewModel.aiDifficulty,
                        style: viewModel.aiStyle,
                        mode: .humanVsAI,
                        handicap: 0,
                        nigiriOutcome: outcome
                    )
                } label: {
                    Label("猜先开局", systemImage: "dice")
                }
                .buttonStyle(.bordered)

                Button {
                    viewModel.showNewGameSheet = true
                } label: {
                    Label("自定义开局", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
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

    private var lanCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("内网双人联机", systemImage: "wifi")
                    .font(.headline)
                    .foregroundStyle(.teal)
                Spacer()
                Text(viewModel.isLANMatchActive ? "已连接" : "Mac ↔ iPhone")
                    .font(.caption2.bold())
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background((viewModel.isLANMatchActive ? Color.green : Color.teal).opacity(0.16), in: Capsule())
                    .foregroundStyle(viewModel.isLANMatchActive ? .green : .teal)
            }

            Text("同一 Wi-Fi 下自动发现附近设备，支持一键建房或 IP:端口直连，同步落子、AI 辅助、协同标死子与认输确认。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if let firstIP = viewModel.lanManager.localIPAddresses.first {
                Text("本机内网 IP：\(firstIP)")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)
            }

            Button {
                viewModel.showLANLobbySheet = true
            } label: {
                Label(viewModel.isLANMatchActive ? "查看联机房间" : "创建 / 加入联机房间", systemImage: "antenna.radiowaves.left.and.right")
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

            HStack(spacing: 8) {
                Button {
                    viewModel.startPuzzle(puzzle)
                } label: {
                    Label("立刻挑战", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.indigo)

                if let firstMistake = TsumegoLibrary.all.first(where: { viewModel.mistakePuzzleIDs.contains($0.id) }) {
                    Button {
                        viewModel.startPuzzle(firstMistake)
                    } label: {
                        Label("错题(\(viewModel.mistakePuzzleIDs.count))", systemImage: "exclamationmark.circle")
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
                    }
                    .buttonStyle(.bordered)
                }

                Button("题库") {
                    viewModel.showAcademySheet = true
                }
                .buttonStyle(.bordered)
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

            HStack(spacing: 8) {
                Button {
                    viewModel.loadClassicGame(classic, startAtMove: 0)
                    viewModel.toggleGuessMoveMode()
                } label: {
                    Label("猜一手挑战", systemImage: "sparkles")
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
                    onOpenPhotoBoard()
                } label: {
                    Label("拍照 / 识图数子", systemImage: "camera.viewfinder")
                }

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

                Button {
                    viewModel.showHistorySheet = true
                } label: {
                    Label("全部历史 (\(viewModel.historyStore.records.count))", systemImage: "clock.arrow.circlepath")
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

    private var lessonSpotlightCard: some View {
        let lesson = spotlightLesson
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Label("围棋小课堂 · \(lesson.category.rawValue)", systemImage: "lightbulb.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.teal)
                    Text(lesson.title)
                        .font(.caption.bold())
                }
                Text(lesson.content)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 8)
            if let sgf = lesson.demoSGF {
                Button("上盘演示") {
                    viewModel.markLessonCompleted(lesson.id)
                    viewModel.loadAcademyDemo(
                        title: lesson.title,
                        sgf: sgf,
                        startAtMove: lesson.demoStartMove ?? 0
                    )
                }
                .buttonStyle(.borderedProminent)
                .tint(.teal)
                .controlSize(.small)
            } else {
                Button("去学堂") {
                    viewModel.showAcademySheet = true
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .padding(12)
        .background(Color.teal.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.teal.opacity(0.22), lineWidth: 1)
        )
    }

    private var recentGamesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("最近对局记录", systemImage: "clock.arrow.circlepath")
                    .font(.subheadline.bold())
                Spacer()
                Button("查看全部") {
                    viewModel.showHistorySheet = true
                }
                .font(.caption)
                .buttonStyle(.plain)
                .foregroundStyle(Color.accentColor)
            }

            VStack(spacing: 8) {
                ForEach(viewModel.historyStore.records.prefix(3)) { record in
                    HStack(spacing: 10) {
                        if let photoURL = viewModel.historyStore.photoURL(for: record) {
                            SavedPhotoThumbnailView(url: photoURL, size: 32)
                        } else {
                            Text(record.boardSize.displayName)
                                .font(.caption2.bold())
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(Color.accentColor.opacity(0.14), in: Capsule())
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 5) {
                                if record.isPhotoRecord {
                                    Label(record.boardSize.displayName, systemImage: "camera.viewfinder")
                                        .font(.caption2.bold())
                                        .foregroundStyle(.teal)
                                }
                                Text(record.displayTitle)
                                    .font(.caption.weight(.semibold))
                                    .lineLimit(1)
                            }
                            HStack(spacing: 4) {
                                Text(Self.dateFormatter.string(from: record.updatedAt))
                                if let detail = record.scoreDetail, !detail.isEmpty {
                                    Text("· \(detail)")
                                } else {
                                    Text("· \(record.moveCount) 手")
                                }
                                Text("·")
                                Text(record.resultText)
                                    .foregroundStyle(recordResultColor(record))
                            }
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        }

                        Spacer()

                        Button(record.actionButtonTitle) {
                            viewModel.loadSavedGame(record)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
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

    private func recordResultColor(_ record: SavedGameRecord) -> Color {
        if record.isScoring || record.resultText.hasPrefix("点目中") {
            return .accentColor
        }
        if record.resultText == "进行中" {
            return .secondary
        }
        if record.isPhotoRecord {
            return .teal
        }
        let humanWon = (record.humanColor == .black && record.resultText.contains("黑胜"))
            || (record.humanColor == .white && record.resultText.contains("白胜"))
        return humanWon ? .green : .orange
    }

    private func quickPlayChip(title: String, size: BoardSize) -> some View {
        Button(title) {
            viewModel.startNewGame(
                size: size,
                humanColor: viewModel.humanColor,
                difficulty: viewModel.aiDifficulty,
                style: viewModel.aiStyle,
                mode: .humanVsAI,
                handicap: 0
            )
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .frame(maxWidth: .infinity)
    }

    private func statPill(label: String, icon: String, tint: Color) -> some View {
        Label(label, systemImage: icon)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(tint.opacity(0.14), in: Capsule())
            .foregroundStyle(tint)
    }
}
