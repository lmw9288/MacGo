import GoCore
import SwiftUI
#if os(macOS)
import AppKit
#elseif os(iOS)
import UIKit
#endif

struct NewGameSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: GameViewModel

    @State private var selectedSize: BoardSize
    @State private var selectedMode: GameMode
    @State private var selectedColorOption: ColorSelectionOption
    @State private var nigiriOutcome: NigiriOutcome?
    @State private var selectedDifficulty: AIDifficulty
    @State private var selectedStyle: AIStyle
    @State private var selectedHandicap: Int
    @State private var selectedKomi: Double

    private let handicapOptions = [0, 2, 3, 4, 5, 6, 9]
    private let komiOptions: [(String, Double)] = [
        ("中国 7.5 目", 7.5),
        ("日韩 6.5 目", 6.5),
        ("分先不贴目", 0.0)
    ]

    init(viewModel: GameViewModel) {
        self.viewModel = viewModel
        _selectedSize = State(initialValue: viewModel.game.boardSize)
        _selectedMode = State(initialValue: viewModel.gameMode)
        _selectedColorOption = State(initialValue: viewModel.humanColor == .black ? .black : .white)
        _selectedDifficulty = State(initialValue: viewModel.aiDifficulty)
        _selectedStyle = State(initialValue: viewModel.aiStyle)
        _selectedHandicap = State(initialValue: viewModel.game.handicap)
        let currentKomi = viewModel.game.komi
        _selectedKomi = State(initialValue: [7.5, 6.5, 0.0].contains(currentKomi) ? currentKomi : 7.5)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("新建对局")
                .font(.title3.bold())

            Form {
                Picker("对局模式", selection: $selectedMode) {
                    ForEach(GameMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                Picker("棋盘规格", selection: $selectedSize) {
                    ForEach(BoardSize.allCases) { size in
                        Text(size.displayName).tag(size)
                    }
                }
                .pickerStyle(.segmented)

                Picker("让子设置", selection: $selectedHandicap) {
                    ForEach(handicapOptions, id: \.self) { h in
                        Text(h == 0 ? "分先（不让子）" : "让 \(h) 子").tag(h)
                    }
                }

                if selectedHandicap == 0 {
                    Picker("贴目规则", selection: $selectedKomi) {
                        ForEach(komiOptions, id: \.1) { item in
                            Text(item.0).tag(item.1)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                if selectedMode == .humanVsAI {
                    Picker("玩家执子", selection: $selectedColorOption) {
                        ForEach(ColorSelectionOption.allCases) { opt in
                            Text(opt.rawValue).tag(opt)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: selectedColorOption) { _, newValue in
                        if newValue != .nigiri {
                            nigiriOutcome = nil
                        }
                    }

                    if selectedColorOption == .nigiri {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("传统猜先：对方抓一把白子，请落黑子猜单双定先手")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            HStack(spacing: 8) {
                                Button("抓 1 子（猜单）") {
                                    nigiriOutcome = NigiriOutcome.draw(guessOdd: true)
                                }
                                .buttonStyle(.bordered)

                                Button("抓 2 子（猜双）") {
                                    nigiriOutcome = NigiriOutcome.draw(guessOdd: false)
                                }
                                .buttonStyle(.bordered)
                            }
                            .controlSize(.small)

                            if let outcome = nigiriOutcome {
                                Text(outcome.summaryText)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(outcome.challengerGetsBlack ? Color.accentColor : Color.orange)
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    Picker("AI 难度", selection: $selectedDifficulty) {
                        ForEach(AIDifficulty.allCases) { diff in
                            Text(diff.rawValue).tag(diff)
                        }
                    }
                    .pickerStyle(.segmented)
                    .disabled(viewModel.useGTPEngine)

                    Picker("AI 名人棋风", selection: $selectedStyle) {
                        ForEach(AIStyle.allCases) { style in
                            Text(style.rawValue).tag(style)
                        }
                    }
                    .disabled(viewModel.useGTPEngine)

                    Text(selectedStyle.summary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .formStyle(.grouped)

            HStack {
                Spacer()
                Button("取消") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("开始对局") {
                    let finalColor: StoneColor
                    let resolvedNigiri: NigiriOutcome?
                    switch selectedColorOption {
                    case .black:
                        finalColor = .black
                        resolvedNigiri = nil
                    case .white:
                        finalColor = .white
                        resolvedNigiri = nil
                    case .nigiri:
                        let outcome = nigiriOutcome ?? NigiriOutcome.draw()
                        finalColor = outcome.challengerGetsBlack ? .black : .white
                        resolvedNigiri = outcome
                    }
                    viewModel.startNewGame(
                        size: selectedSize,
                        humanColor: finalColor,
                        difficulty: selectedDifficulty,
                        style: selectedStyle,
                        mode: selectedMode,
                        handicap: selectedHandicap,
                        komi: selectedKomi,
                        nigiriOutcome: resolvedNigiri
                    )
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        #if os(macOS)
        .frame(width: 420)
        #endif
    }
}

struct GTPSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: GameViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            #if os(macOS)
            Text("AI 与外部 GTP 引擎设置")
                .font(.title3.bold())
            #else
            Text("AI 难度与棋风设置")
                .font(.title3.bold())
            #endif

            Form {
                Section("内置 AI 难度与棋风") {
                    Picker("默认难度", selection: $viewModel.aiDifficulty) {
                        ForEach(AIDifficulty.allCases) { diff in
                            Text(diff.rawValue).tag(diff)
                        }
                    }
                    .pickerStyle(.segmented)

                    Picker("名人棋风", selection: $viewModel.aiStyle) {
                        ForEach(AIStyle.allCases) { style in
                            Text(style.rawValue).tag(style)
                        }
                    }

                    Text(viewModel.aiStyle.summary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                #if os(macOS)
                Section("外部 GTP 引擎（如 KataGo / GNU Go）") {
                    Toggle("启用外部 GTP 引擎", isOn: $viewModel.useGTPEngine)
                    TextField("可执行文件路径", text: $viewModel.gtpExecutablePath)
                        .textFieldStyle(.roundedBorder)
                    TextField("启动参数（如 gtp）", text: $viewModel.gtpArguments)
                        .textFieldStyle(.roundedBorder)
                    Text("提示：未安装 KataGo 或 GNU Go 时，请保持关闭以使用内置纯 Swift MCTS AI。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                #endif
            }
            .formStyle(.grouped)

            HStack {
                Spacer()
                Button("完成") { dismiss() }
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        #if os(macOS)
        .frame(width: 460)
        #endif
    }
}

struct GameHistorySheet: View {
    @Environment(\.dismiss) private var dismiss
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif
    @Bindable var viewModel: GameViewModel
    @State private var searchText: String = ""
    @State private var sizeFilter: BoardSize?
    @State private var photoOnly: Bool = false
    @State private var showClearConfirm: Bool = false
    @State private var previewPhotoItem: PhotoPreviewItem?

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f
    }()

    private var filteredRecords: [SavedGameRecord] {
        viewModel.historyStore.records.filter { record in
            if photoOnly && !record.isPhotoRecord { return false }
            if let sizeFilter, record.boardSize != sizeFilter { return false }
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !query.isEmpty else { return true }
            return record.displayTitle.localizedCaseInsensitiveContains(query)
                || record.opponentName.localizedCaseInsensitiveContains(query)
                || record.resultText.localizedCaseInsensitiveContains(query)
                || record.boardSize.displayName.localizedCaseInsensitiveContains(query)
                || (record.scoreDetail?.localizedCaseInsensitiveContains(query) ?? false)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("历史对局记录")
                    .font(.title3.bold())
                Spacer()
                if !viewModel.historyStore.records.isEmpty {
                    Button("清空全部", role: .destructive) {
                        showClearConfirm = true
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }

            if !viewModel.historyStore.records.isEmpty {
                let total = viewModel.historyStore.records.count
                let finishedRecords = viewModel.historyStore.records.filter {
                    $0.resultText != "进行中" && $0.resultText != "点目中"
                }
                let winCount = finishedRecords.filter { rec in
                    let playerWinPrefix = rec.humanColor == .black ? "黑方中盘胜" : "白方中盘胜"
                    let playerWinPrefix2 = rec.humanColor == .black ? "黑胜" : "白胜"
                    return rec.resultText.contains(playerWinPrefix) || rec.resultText.contains(playerWinPrefix2)
                }.count
                HStack(spacing: 12) {
                    Text("总对局 \(total) 盘")
                        .font(.caption.bold())
                    Text("已终局 \(finishedRecords.count) 盘")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if !finishedRecords.isEmpty {
                        let pct = Int((Double(winCount) / Double(finishedRecords.count) * 100.0).rounded())
                        Text("我方胜率 \(pct)% (\(winCount)/\(finishedRecords.count))")
                            .font(.caption.bold())
                            .foregroundStyle(.teal)
                    }
                    let photoCount = viewModel.historyStore.photoRecords.count
                    if photoCount > 0 {
                        Spacer()
                        Toggle("只看拍照 (\(photoCount))", isOn: $photoOnly)
                            .toggleStyle(.button)
                            .controlSize(.mini)
                    } else {
                        Spacer()
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(Color.teal.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))

                #if os(iOS)
                if horizontalSizeClass == .compact {
                    VStack(spacing: 8) {
                        TextField("搜索对手、棋盘或结果", text: $searchText)
                            .textFieldStyle(.roundedBorder)
                        Picker("路数", selection: $sizeFilter) {
                            Text("全部").tag(BoardSize?.none)
                            ForEach(BoardSize.allCases) { size in
                                Text(size.displayName).tag(BoardSize?.some(size))
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                } else {
                    HStack(spacing: 8) {
                        TextField("搜索对手、棋盘或结果", text: $searchText)
                            .textFieldStyle(.roundedBorder)
                        Picker("路数", selection: $sizeFilter) {
                            Text("全部").tag(BoardSize?.none)
                            ForEach(BoardSize.allCases) { size in
                                Text(size.displayName).tag(BoardSize?.some(size))
                            }
                        }
                        .pickerStyle(.segmented)
                        .frame(maxWidth: 220)
                    }
                }
                #else
                HStack(spacing: 8) {
                    TextField("搜索对手、棋盘或结果", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                    Picker("路数", selection: $sizeFilter) {
                        Text("全部").tag(BoardSize?.none)
                        ForEach(BoardSize.allCases) { size in
                            Text(size.displayName).tag(BoardSize?.some(size))
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(maxWidth: 220)
                }
                #endif
            }

            if filteredRecords.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text(viewModel.historyStore.records.isEmpty ? "暂无历史对局记录" : "无匹配的历史对局")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 220)
            } else {
                List {
                    ForEach(filteredRecords) { record in
                        let photoURL = viewModel.historyStore.photoURL(for: record)
                        HStack(spacing: 10) {
                            if let photoURL {
                                Button {
                                    previewPhotoItem = PhotoPreviewItem(
                                        id: record.id,
                                        url: photoURL,
                                        title: "\(record.displayTitle) · \(record.boardSize.displayName)"
                                    )
                                } label: {
                                    SavedPhotoThumbnailView(url: photoURL, size: 40)
                                }
                                .buttonStyle(.plain)
                                .help("查看拍照原图")
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 6) {
                                    Text(record.boardSize.displayName)
                                        .font(.caption.bold())
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.accentColor.opacity(0.15), in: Capsule())

                                    if record.isPhotoRecord {
                                        Label("拍照", systemImage: "camera.viewfinder")
                                            .font(.caption2.bold())
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.teal.opacity(0.15), in: Capsule())
                                            .foregroundStyle(.teal)
                                    }

                                    Text(record.displayTitle)
                                        .font(.subheadline.weight(.medium))
                                        .lineLimit(1)
                                }

                                HStack(spacing: 6) {
                                    Text(Self.dateFormatter.string(from: record.updatedAt))
                                    if let detail = record.scoreDetail, !detail.isEmpty {
                                        Text("·")
                                        Text(detail)
                                    } else {
                                        Text("·")
                                        Text("共 \(record.moveCount) 手")
                                    }
                                    Text("·")
                                    Text(record.resultText)
                                        .foregroundStyle(record.resultText == "进行中" ? Color.secondary : Color.accentColor)
                                }
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                            }

                            Spacer()

                            if let photoURL {
                                Button {
                                    previewPhotoItem = PhotoPreviewItem(
                                        id: record.id,
                                        url: photoURL,
                                        title: "\(record.displayTitle) · \(record.boardSize.displayName)"
                                    )
                                } label: {
                                    Image(systemName: "photo")
                                }
                                .help("查看原图")
                                .buttonStyle(.bordered)
                                .controlSize(.small)
                            }

                            Button(record.actionButtonTitle) {
                                viewModel.loadSavedGame(record)
                                dismiss()
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)

                            Button {
                                viewModel.copySGFToClipboard(record.sgf)
                            } label: {
                                Image(systemName: "doc.on.doc")
                            }
                            .help("复制 SGF 棋谱")
                            .buttonStyle(.bordered)
                            .controlSize(.small)

                            Button {
                                viewModel.historyStore.delete(id: record.id)
                            } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }
                        .padding(.vertical, 4)
                    }
                }
                #if os(macOS)
                .frame(minHeight: 260, maxHeight: 360)
                #endif
            }

            HStack {
                Spacer()
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
        }
        .padding(20)
        #if os(macOS)
        .frame(width: 600)
        #endif
        .sheet(item: $previewPhotoItem) { item in
            SavedPhotoPreviewSheet(url: item.url, title: item.title)
        }
        .confirmationDialog("确定清空全部历史对局记录吗？", isPresented: $showClearConfirm, titleVisibility: .visible) {
            Button("确认清空", role: .destructive) {
                viewModel.historyStore.clearAll()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("该操作将删除本地保存的 \(viewModel.historyStore.records.count) 条对局记录，不可恢复。")
        }
    }
}

struct ClassicGamesSheet: View {
    @Environment(\.dismiss) private var dismiss
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif
    @Bindable var viewModel: GameViewModel
    @State private var searchText: String = ""
    @State private var selectedCategory: String = "全部"
    @State private var sizeFilter: BoardSize?
    @State private var showUnstudiedOnly: Bool = false
    @State private var showCommentedOnly: Bool = false

    private let categories = ["全部", "教学专题", "AI 时代", "人类名局"]

    private var filteredGames: [ClassicGame] {
        ClassicGamesLibrary.all.filter { game in
            if let sizeFilter, game.boardSize != sizeFilter {
                return false
            }
            if showUnstudiedOnly && viewModel.studiedClassicGameIDs.contains(game.id) {
                return false
            }
            if showCommentedOnly && !game.sgf.contains("C[") {
                return false
            }
            let matchesCategory: Bool
            switch selectedCategory {
            case "教学专题":
                matchesCategory = game.id.hasPrefix("study-") || game.year == "教学"
            case "AI 时代":
                matchesCategory = game.players.contains("AlphaGo") || game.players.contains("Master") || game.year == "AI时代"
            case "人类名局":
                matchesCategory = !game.id.hasPrefix("study-") && !game.players.contains("AlphaGo") && !game.players.contains("Master")
            default:
                matchesCategory = true
            }
            if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return matchesCategory
            }
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            return matchesCategory && (
                game.title.lowercased().contains(q) ||
                game.players.lowercased().contains(q) ||
                game.year.lowercased().contains(q) ||
                game.summary.lowercased().contains(q)
            )
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("经典名局棋谱库（\(ClassicGamesLibrary.all.count) 局）")
                        .font(.title3.bold())
                    Text("已研习 \(viewModel.studiedClassicGameIDs.count) / \(ClassicGamesLibrary.all.count) 局 · 支持按步赏析与「猜一手」盲测")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if let pick = filteredGames.randomElement() {
                    Button {
                        viewModel.loadClassicGame(pick, startAtMove: 0)
                        dismiss()
                    } label: {
                        Label("随机一局", systemImage: "shuffle")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }

            HStack(spacing: 12) {
                Toggle("仅看未研习", isOn: $showUnstudiedOnly)
                    .toggleStyle(.switch)
                    .controlSize(.mini)
                    .font(.caption)

                Toggle("含解说", isOn: $showCommentedOnly)
                    .toggleStyle(.switch)
                    .controlSize(.mini)
                    .font(.caption)

                Spacer()

                Picker("路数", selection: $sizeFilter) {
                    Text("全路数").tag(BoardSize?.none)
                    ForEach(BoardSize.allCases) { size in
                        Text(size.displayName).tag(BoardSize?.some(size))
                    }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 210)
            }

            #if os(iOS)
            if horizontalSizeClass == .compact {
                VStack(spacing: 8) {
                    TextField("搜索棋手、年份或对局名称...", text: $searchText)
                        .textFieldStyle(.roundedBorder)

                    Picker("分类", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { cat in
                            Text(cat).tag(cat)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            } else {
                HStack(spacing: 10) {
                    TextField("搜索棋手、年份或对局名称...", text: $searchText)
                        .textFieldStyle(.roundedBorder)

                    Picker("分类", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { cat in
                            Text(cat).tag(cat)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 280)
                }
            }
            #else
            HStack(spacing: 10) {
                TextField("搜索棋手、年份或对局名称...", text: $searchText)
                    .textFieldStyle(.roundedBorder)

                Picker("分类", selection: $selectedCategory) {
                    ForEach(categories, id: \.self) { cat in
                        Text(cat).tag(cat)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 280)
            }
            #endif

            List {
                ForEach(filteredGames) { classic in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(classic.year)
                                .font(.caption.bold())
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.accentColor.opacity(0.15), in: Capsule())

                            Text(classic.title)
                                .font(.headline)

                            if classic.sgf.contains("C[") {
                                Text("含解说")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(Color.green.opacity(0.16), in: Capsule())
                                    .foregroundStyle(.green)
                            }

                            if viewModel.studiedClassicGameIDs.contains(classic.id) {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.caption)
                                    .foregroundStyle(.teal)
                            }

                            Spacer()

                            Text(classic.boardSize.displayName)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Text(classic.players)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)

                        Text(classic.summary)
                            .font(.caption)
                            .foregroundStyle(.primary.opacity(0.85))
                            .fixedSize(horizontal: false, vertical: true)

                        HStack(spacing: 8) {
                            Button("从第 1 手赏析") {
                                viewModel.loadClassicGame(classic, startAtMove: 0)
                                dismiss()
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)

                            Button("直达\(classic.highlightLabel)") {
                                viewModel.loadClassicGame(classic, startAtMove: classic.highlightMove)
                                dismiss()
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                        }
                        .padding(.top, 2)
                    }
                    .padding(.vertical, 6)
                }
            }
            #if os(macOS)
            .frame(minHeight: 340, maxHeight: 420)
            #endif

            HStack {
                Spacer()
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
        }
        .padding(20)
        #if os(macOS)
        .frame(width: 580)
        #endif
    }
}

struct PhotoPreviewItem: Identifiable {
    let id: UUID
    let url: URL
    let title: String
}

struct SavedPhotoThumbnailView: View {
    let url: URL
    var size: CGFloat = 38

    var body: some View {
        Group {
            #if os(macOS)
            if let nsImage = NSImage(contentsOf: url) {
                Image(nsImage: nsImage)
                    .resizable()
                    .scaledToFill()
            } else {
                fallbackIcon
            }
            #elseif os(iOS)
            if let uiImage = UIImage(contentsOfFile: url.path) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                fallbackIcon
            }
            #endif
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .stroke(Color.primary.opacity(0.12), lineWidth: 0.75)
        )
    }

    private var fallbackIcon: some View {
        ZStack {
            Color.teal.opacity(0.14)
            Image(systemName: "camera.viewfinder")
                .font(.caption)
                .foregroundStyle(.teal)
        }
    }
}

struct SavedPhotoPreviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    let url: URL
    let title: String

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(title)
                    .font(.headline)
                Spacer()
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }

            Group {
                #if os(macOS)
                if let nsImage = NSImage(contentsOf: url) {
                    Image(nsImage: nsImage)
                        .resizable()
                        .scaledToFit()
                } else {
                    ContentUnavailableView("无法读取原图文件", systemImage: "photo.trianglebadge.exclamationmark")
                }
                #elseif os(iOS)
                if let uiImage = UIImage(contentsOfFile: url.path) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                } else {
                    ContentUnavailableView("无法读取原图文件", systemImage: "photo.trianglebadge.exclamationmark")
                }
                #endif
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .padding(16)
        #if os(macOS)
        .frame(minWidth: 520, minHeight: 460)
        #endif
    }
}

struct RecentPhotoRecordsSection: View {
    @Bindable var viewModel: GameViewModel
    let onOpenRecord: () -> Void
    @State private var previewItem: PhotoPreviewItem?

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MM-dd HH:mm"
        return f
    }()

    var body: some View {
        let records = viewModel.historyStore.photoRecords
        if !records.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("最近拍照记录（共 \(records.count) 条）", systemImage: "clock.arrow.circlepath")
                        .font(.caption.bold())
                    Spacer()
                    Button("全部记录") {
                        onOpenRecord()
                        viewModel.showHistorySheet = true
                    }
                    .font(.caption)
                    .buttonStyle(.plain)
                    .foregroundStyle(Color.accentColor)
                }

                VStack(spacing: 6) {
                    ForEach(records.prefix(5)) { record in
                        let photoURL = viewModel.historyStore.photoURL(for: record)
                        HStack(spacing: 8) {
                            if let photoURL {
                                Button {
                                    previewItem = PhotoPreviewItem(
                                        id: record.id,
                                        url: photoURL,
                                        title: "\(record.displayTitle) · \(record.boardSize.displayName)"
                                    )
                                } label: {
                                    SavedPhotoThumbnailView(url: photoURL, size: 36)
                                }
                                .buttonStyle(.plain)
                            } else {
                                Text(record.boardSize.displayName)
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 4)
                                    .background(Color.teal.opacity(0.14), in: Capsule())
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 4) {
                                    Text(record.boardSize.displayName)
                                        .font(.caption2.bold())
                                        .foregroundStyle(.teal)
                                    Text(record.displayTitle)
                                        .font(.caption.weight(.semibold))
                                        .lineLimit(1)
                                }
                                HStack(spacing: 4) {
                                    Text(Self.dateFormatter.string(from: record.updatedAt))
                                    if let detail = record.scoreDetail, !detail.isEmpty {
                                        Text("· \(detail)")
                                    }
                                    Text("· \(record.resultText)")
                                        .foregroundStyle(Color.accentColor)
                                }
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                            }

                            Spacer()

                            if let photoURL {
                                Button {
                                    previewItem = PhotoPreviewItem(
                                        id: record.id,
                                        url: photoURL,
                                        title: "\(record.displayTitle) · \(record.boardSize.displayName)"
                                    )
                                } label: {
                                    Image(systemName: "photo")
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.mini)
                                .help("查看原图")
                            }

                            Button(record.actionButtonTitle) {
                                viewModel.loadSavedGame(record)
                                onOpenRecord()
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.mini)

                            Button {
                                viewModel.copySGFToClipboard(record.sgf)
                            } label: {
                                Image(systemName: "doc.on.doc")
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.mini)
                            .help("复制 SGF")

                            Button {
                                viewModel.historyStore.delete(id: record.id)
                            } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.mini)
                            .help("删除记录")
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                }
            }
            .padding(10)
            .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .sheet(item: $previewItem) { item in
                SavedPhotoPreviewSheet(url: item.url, title: item.title)
            }
        }
    }
}
