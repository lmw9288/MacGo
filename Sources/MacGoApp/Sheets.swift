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
    @State private var selectedDifficulty: AIDifficulty
    @State private var selectedStyle: AIStyle
    @State private var selectedEngineKind: AIEngineKind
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
        _selectedEngineKind = State(initialValue: viewModel.selectedEngineKind)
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

                Picker("计时与读秒", selection: $viewModel.selectedTimeControl) {
                    ForEach(TimeControlPreset.allCases) { preset in
                        Text(preset.shortLabel).tag(preset)
                    }
                }

                if selectedMode == .humanVsAI {
                    Picker("玩家执子", selection: $selectedColorOption) {
                        ForEach(ColorSelectionOption.allCases) { opt in
                            Text(opt.rawValue).tag(opt)
                        }
                    }
                    .pickerStyle(.segmented)

                    if selectedColorOption == .random {
                        Text("开始对局时将随机为您分配执黑先手或执白后手")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Picker("AI 引擎", selection: $selectedEngineKind) {
                        ForEach(AIEngineKind.allCases) { kind in
                            Text(kind.rawValue).tag(kind)
                        }
                    }
                    .pickerStyle(.segmented)

                    Picker("AI 难度", selection: $selectedDifficulty) {
                        ForEach(AIDifficulty.allCases) { diff in
                            Text(diff.rawValue).tag(diff)
                        }
                    }
                    .pickerStyle(.segmented)

                    if selectedEngineKind == .katago {
                        Text(GameViewModel.kataGoDifficultySummary(for: selectedDifficulty))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if !viewModel.isKataGoAvailable {
                            #if os(macOS)
                            Text("未检测到 KataGo 可执行文件，请在「AI 设置」确认路径。")
                                .font(.caption)
                                .foregroundStyle(.orange)
                            #else
                            Text("暂未发现局域网 Mac KataGo（请先在 Mac 打开 MacGo，或在「AI 设置」填写 Mac IP）。")
                                .font(.caption)
                                .foregroundStyle(.orange)
                            #endif
                        }
                    } else {
                        Picker("AI 名人棋风", selection: $selectedStyle) {
                            ForEach(AIStyle.allCases) { style in
                                Text(style.rawValue).tag(style)
                            }
                        }

                        Text(selectedStyle.summary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .formStyle(.grouped)

            HStack {
                Spacer()
                Button("取消") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("开始对局") {
                    let (finalColor, wasRandom) = selectedColorOption.resolveColor()
                    let statusMsg = (selectedMode == .humanVsAI && wasRandom)
                        ? "随机执手：你执\(finalColor.displayName)"
                        : nil
                    let resolvedKomi = selectedHandicap > 0 ? 0.5 : selectedKomi
                    viewModel.startNewGame(
                        size: selectedSize,
                        humanColor: finalColor,
                        difficulty: selectedDifficulty,
                        style: selectedStyle,
                        mode: selectedMode,
                        handicap: selectedHandicap,
                        komi: resolvedKomi,
                        engineKind: selectedMode == .humanVsAI ? selectedEngineKind : nil,
                        statusMessage: statusMsg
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
                Section("AI 引擎与难度") {
                    Picker("AI 引擎", selection: $viewModel.selectedEngineKind) {
                        ForEach(AIEngineKind.allCases) { kind in
                            Text(kind.rawValue).tag(kind)
                        }
                    }
                    .pickerStyle(.segmented)

                    Picker("默认难度", selection: $viewModel.aiDifficulty) {
                        ForEach(AIDifficulty.allCases) { diff in
                            Text(diff.rawValue).tag(diff)
                        }
                    }
                    .pickerStyle(.segmented)

                    if viewModel.selectedEngineKind == .katago {
                        Text(GameViewModel.kataGoDifficultySummary(for: viewModel.aiDifficulty))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("名人棋风", selection: $viewModel.aiStyle) {
                            ForEach(AIStyle.allCases) { style in
                                Text(style.rawValue).tag(style)
                            }
                        }

                        Text(viewModel.aiStyle.summary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                #if os(macOS)
                Section("外部 GTP 引擎（如 KataGo / GNU Go）") {
                    Toggle("启用外部 GTP 引擎", isOn: $viewModel.useGTPEngine)
                    TextField("可执行文件路径", text: $viewModel.gtpExecutablePath)
                        .textFieldStyle(.roundedBorder)
                    TextField("启动参数（如 gtp）", text: $viewModel.gtpArguments)
                        .textFieldStyle(.roundedBorder)
                    if viewModel.remoteGTPServer.isRunning {
                        Text("局域网 KataGo 服务已就绪（端口 \(viewModel.remoteGTPServer.port)），同网络 iPhone / iPad 可直接选择 KataGo 对弈。")
                            .font(.caption)
                            .foregroundStyle(.green)
                    }
                    Text("提示：未安装 KataGo 或 GNU Go 时，可随时切换为「内置 AI」。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                #else
                Section("KataGo 远端算力（局域网 Mac）") {
                    if let first = viewModel.remoteGTPClient.discoveredServers.first {
                        Label("已发现：\(first.name)", systemImage: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.green)
                    } else {
                        Text("正在自动搜索同一局域网内开启 MacGo 的 Mac…")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    TextField("手动输入 Mac IP（可选，如 10.0.10.213）", text: $viewModel.remoteGTPHost)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                    Text("说明：选择「内置 AI」可完全离线对弈；选择「KataGo」时，iPhone / iPad 会通过局域网调用 Mac 上的 KataGo。")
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
    @State private var sourceFilter: HistoryRecordFilter
    @State private var showClearConfirm: Bool = false
    @State private var previewPhotoItem: PhotoPreviewItem?

    init(viewModel: GameViewModel) {
        self.viewModel = viewModel
        _sourceFilter = State(initialValue: viewModel.historyInitialFilter)
    }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f
    }()

    private var scopedRecords: [SavedGameRecord] {
        switch sourceFilter {
        case .all:
            return viewModel.historyStore.records
        case .regular:
            return viewModel.historyStore.regularRecords
        case .photo:
            return viewModel.historyStore.photoRecords
        }
    }

    private var filteredRecords: [SavedGameRecord] {
        scopedRecords.filter { record in
            if let sizeFilter, record.boardSize != sizeFilter { return false }
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !query.isEmpty else { return true }
            return record.opponentName.localizedCaseInsensitiveContains(query)
                || record.resultText.localizedCaseInsensitiveContains(query)
                || record.boardSize.displayName.localizedCaseInsensitiveContains(query)
                || (record.blackName?.localizedCaseInsensitiveContains(query) ?? false)
                || (record.whiteName?.localizedCaseInsensitiveContains(query) ?? false)
                || (record.scoreDetail?.localizedCaseInsensitiveContains(query) ?? false)
                || (record.isPhotoRecord && "拍照数子续下".localizedCaseInsensitiveContains(query))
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

            Picker("记录类型", selection: $sourceFilter) {
                ForEach(HistoryRecordFilter.allCases) { filter in
                    Text(filter.rawValue).tag(filter)
                }
            }
            .pickerStyle(.segmented)

            if !scopedRecords.isEmpty {
                let total = scopedRecords.count
                let finishedRecords = scopedRecords.filter {
                    $0.resultText != "进行中" && $0.resultText != "点目中"
                }
                let winCount = finishedRecords.filter { rec in
                    let playerWinPrefix = rec.humanColor == .black ? "黑方中盘胜" : "白方中盘胜"
                    let playerWinPrefix2 = rec.humanColor == .black ? "黑胜" : "白胜"
                    return rec.resultText.contains(playerWinPrefix) || rec.resultText.contains(playerWinPrefix2)
                }.count
                HStack(spacing: 12) {
                    Text(sourceFilter == .photo ? "拍照共 \(total) 条" : "总对局 \(total) 盘")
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
                    Spacer()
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
                        #if os(iOS)
                        if horizontalSizeClass == .compact {
                            VStack(alignment: .leading, spacing: 8) {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 6) {
                                        Text(record.boardSize.displayName)
                                            .font(.caption.bold())
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background((record.isPhotoRecord ? Color.teal : Color.accentColor).opacity(0.15), in: Capsule())
                                            .foregroundStyle(record.isPhotoRecord ? .teal : Color.accentColor)
                                            .fixedSize(horizontal: true, vertical: false)

                                        Text(record.isPhotoRecord ? record.displayTitle : "玩家执\(record.humanColor == .black ? "黑" : "白") vs \(record.opponentName)")
                                            .font(.subheadline.weight(.medium))
                                            .lineLimit(1)
                                    }

                                    HStack(spacing: 6) {
                                        Text(Self.dateFormatter.string(from: record.updatedAt))
                                        if !record.isPhotoRecord {
                                            Text("·")
                                            Text("共 \(record.moveCount) 手")
                                        } else if record.moveCount > 0 {
                                            Text("·")
                                            Text("续下 \(record.moveCount) 手")
                                        }
                                        Text("·")
                                        Text(record.resultText)
                                            .foregroundStyle(record.resultText == "进行中" ? Color.secondary : Color.accentColor)
                                    }
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                                }

                                HStack(spacing: 8) {
                                    let loadLabel: String = {
                                        if record.isPhotoRecord {
                                            if record.isScoring { return "继续点目" }
                                            return record.resultText == "进行中" ? "继续续下" : "载入查看"
                                        }
                                        return record.resultText == "进行中" ? "继续对弈" : "载入复盘"
                                    }()
                                    Button(loadLabel) {
                                        viewModel.loadSavedGame(record)
                                        dismiss()
                                    }
                                    .buttonStyle(.borderedProminent)

                                    if let photoURL {
                                        Button {
                                            previewPhotoItem = PhotoPreviewItem(record: record, url: photoURL)
                                        } label: {
                                            Label("原图", systemImage: "photo")
                                        }
                                        .buttonStyle(.bordered)
                                    }

                                    Spacer()

                                    Button {
                                        viewModel.copySGFToClipboard(record.sgf)
                                    } label: {
                                        Image(systemName: "doc.on.doc")
                                    }
                                    .buttonStyle(.bordered)

                                    Button {
                                        viewModel.historyStore.delete(id: record.id)
                                    } label: {
                                        Image(systemName: "trash")
                                    }
                                    .buttonStyle(.bordered)
                                    .tint(.red)
                                }
                                .controlSize(.small)
                            }
                            .padding(.vertical, 4)
                        } else {
                            historyRowWide(record: record, photoURL: photoURL)
                        }
                        #else
                        historyRowWide(record: record, photoURL: photoURL)
                        #endif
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
        .frame(width: 560)
        #endif
        .sheet(item: $previewPhotoItem) { item in
            SavedPhotoPreviewSheet(
                url: item.url,
                title: item.title,
                quad: item.quad,
                board: item.board,
                boardSize: item.boardSize
            )
        }
        .confirmationDialog("确定清空全部历史对局记录吗？", isPresented: $showClearConfirm, titleVisibility: .visible) {
            Button("确认清空", role: .destructive) {
                viewModel.historyStore.clearAll()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("该操作将删除本地保存的 \(viewModel.historyStore.records.count) 条对局记录，不可恢复。")
        }
        .onAppear {
            sourceFilter = viewModel.historyInitialFilter
        }
    }

    private func historyRowWide(record: SavedGameRecord, photoURL: URL?) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(record.boardSize.displayName)
                        .font(.caption.bold())
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background((record.isPhotoRecord ? Color.teal : Color.accentColor).opacity(0.15), in: Capsule())
                        .foregroundStyle(record.isPhotoRecord ? .teal : Color.accentColor)

                    Text(record.isPhotoRecord ? record.displayTitle : "玩家执\(record.humanColor == .black ? "黑" : "白") vs \(record.opponentName)")
                        .font(.subheadline.weight(.medium))
                        .lineLimit(1)
                }

                HStack(spacing: 8) {
                    Text(Self.dateFormatter.string(from: record.updatedAt))
                    if !record.isPhotoRecord {
                        Text("·")
                        Text("共 \(record.moveCount) 手")
                    } else if record.moveCount > 0 {
                        Text("·")
                        Text("续下 \(record.moveCount) 手")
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
                    previewPhotoItem = PhotoPreviewItem(record: record, url: photoURL)
                } label: {
                    Image(systemName: "photo")
                }
                .help("查看原图")
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            let loadLabel: String = {
                if record.isPhotoRecord {
                    if record.isScoring { return "继续点目" }
                    return record.resultText == "进行中" ? "继续续下" : "载入查看"
                }
                return record.resultText == "进行中" ? "继续对弈" : "载入复盘"
            }()
            Button(loadLabel) {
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

            #if os(iOS)
            if horizontalSizeClass == .compact {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 14) {
                        Toggle("仅看未研习", isOn: $showUnstudiedOnly)
                            .toggleStyle(.switch)
                            .controlSize(.mini)
                            .font(.caption)

                        Toggle("含解说", isOn: $showCommentedOnly)
                            .toggleStyle(.switch)
                            .controlSize(.mini)
                            .font(.caption)
                        Spacer()
                    }

                    Picker("路数", selection: $sizeFilter) {
                        Text("全路数").tag(BoardSize?.none)
                        ForEach(BoardSize.allCases) { size in
                            Text(size.displayName).tag(BoardSize?.some(size))
                        }
                    }
                    .pickerStyle(.segmented)
                }
            } else {
                classicFilterRowWide
            }
            #else
            classicFilterRowWide
            #endif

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

            if filteredGames.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "books.vertical")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("没有匹配当前筛选条件的名局")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 240)
            } else {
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

                                Button("猜一手") {
                                    viewModel.loadClassicGame(classic, startAtMove: 0)
                                    viewModel.toggleGuessMoveMode()
                                    dismiss()
                                }
                                .buttonStyle(.bordered)
                                .tint(.orange)

                                Button("直达\(classic.highlightLabel)") {
                                    viewModel.loadClassicGame(classic, startAtMove: classic.highlightMove)
                                    dismiss()
                                }
                                .buttonStyle(.borderedProminent)
                            }
                            .controlSize(.small)
                            .lineLimit(1)
                            .padding(.top, 2)
                        }
                        .padding(.vertical, 6)
                    }
                }
                #if os(macOS)
                .frame(minHeight: 340, maxHeight: 420)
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
        .frame(width: 580)
        #endif
    }

    private var classicFilterRowWide: some View {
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
    }
}

struct PhotoPreviewItem: Identifiable {
    let id: UUID
    let url: URL
    let title: String
    let quad: BoardQuad?
    let board: GoBoard?
    let boardSize: BoardSize

    init(record: SavedGameRecord, url: URL) {
        self.id = record.id
        self.url = url
        self.title = record.displayTitle
        self.quad = record.photoQuad
        self.boardSize = record.boardSize
        if record.photoQuad != nil,
           let parsed = try? SGFParser.parseWithMetadata(record.sgf) {
            self.board = parsed.game.initialSetupBoard ?? parsed.game.board
        } else {
            self.board = nil
        }
    }
}

struct SavedPhotoPreviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    let url: URL
    let title: String
    var quad: BoardQuad? = nil
    var board: GoBoard? = nil
    var boardSize: BoardSize = .standard

    @State private var showRecognitionGrid: Bool = true

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                Text(title)
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                if quad != nil {
                    Toggle("识别网格", isOn: $showRecognitionGrid)
                        .toggleStyle(.switch)
                        .controlSize(.small)
                        .font(.caption)
                }
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }

            if quad != nil && showRecognitionGrid && board != nil {
                HStack {
                    Text("已叠加保留的识别网格（绿点 = 黑子 · 红点 = 白子）")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
            }

            Group {
                #if os(macOS)
                if let nsImage = NSImage(contentsOf: url) {
                    photoWithOverlay(
                        imageView: Image(nsImage: nsImage).resizable().scaledToFit(),
                        aspectRatio: nsImage.size.width / max(1, nsImage.size.height)
                    )
                } else {
                    ContentUnavailableView("无法读取原图文件", systemImage: "photo.trianglebadge.exclamationmark")
                }
                #elseif os(iOS)
                if let uiImage = UIImage(contentsOfFile: url.path) {
                    photoWithOverlay(
                        imageView: Image(uiImage: uiImage).resizable().scaledToFit(),
                        aspectRatio: uiImage.size.width / max(1, uiImage.size.height)
                    )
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

    @ViewBuilder
    private func photoWithOverlay<Content: View>(imageView: Content, aspectRatio: CGFloat) -> some View {
        ZStack {
            imageView
            if showRecognitionGrid, let quad {
                Canvas { context, size in
                    let n = board?.size ?? boardSize.rawValue
                    let transform = quad.homography()
                    for i in 0..<n {
                        let t = n > 1 ? Double(i) / Double(n - 1) : 0.5
                        let isEdge = i == 0 || i == n - 1
                        let p0 = transform.map(u: t, v: 0)
                        let p1 = transform.map(u: t, v: 1)
                        var vp = Path()
                        vp.move(to: CGPoint(x: p0.x * size.width, y: p0.y * size.height))
                        vp.addLine(to: CGPoint(x: p1.x * size.width, y: p1.y * size.height))
                        context.stroke(vp, with: .color(isEdge ? .cyan : .cyan.opacity(0.55)), lineWidth: isEdge ? 1.8 : 0.9)

                        let q0 = transform.map(u: 0, v: t)
                        let q1 = transform.map(u: 1, v: t)
                        var hp = Path()
                        hp.move(to: CGPoint(x: q0.x * size.width, y: q0.y * size.height))
                        hp.addLine(to: CGPoint(x: q1.x * size.width, y: q1.y * size.height))
                        context.stroke(hp, with: .color(isEdge ? .cyan : .cyan.opacity(0.55)), lineWidth: isEdge ? 1.8 : 0.9)
                    }

                    if let board {
                        let r = max(2.2, min(size.width, size.height) / CGFloat(max(n, 9) * 5))
                        for y in 0..<n {
                            for x in 0..<n {
                                guard let stone = board[BoardPoint(x: x, y: y)] else { continue }
                                let u = n > 1 ? Double(x) / Double(n - 1) : 0.5
                                let v = n > 1 ? Double(y) / Double(n - 1) : 0.5
                                let p = transform.map(u: u, v: v)
                                let rect = CGRect(x: p.x * size.width - r, y: p.y * size.height - r, width: r * 2, height: r * 2)
                                context.fill(Path(ellipseIn: rect), with: .color(stone == .black ? .green.opacity(0.9) : .red.opacity(0.9)))
                                context.stroke(Path(ellipseIn: rect), with: .color(.white.opacity(0.85)), lineWidth: 0.9)
                            }
                        }
                    }
                }
                .allowsHitTesting(false)
            }
        }
        .aspectRatio(aspectRatio, contentMode: .fit)
    }
}
