import GoCore
import SwiftUI

struct NewGameSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: GameViewModel

    @State private var selectedSize: BoardSize
    @State private var selectedMode: GameMode
    @State private var selectedColor: StoneColor
    @State private var selectedDifficulty: AIDifficulty
    @State private var selectedStyle: AIStyle
    @State private var selectedHandicap: Int

    private let handicapOptions = [0, 2, 3, 4, 5, 6, 9]

    init(viewModel: GameViewModel) {
        self.viewModel = viewModel
        _selectedSize = State(initialValue: viewModel.game.boardSize)
        _selectedMode = State(initialValue: viewModel.gameMode)
        _selectedColor = State(initialValue: viewModel.humanColor)
        _selectedDifficulty = State(initialValue: viewModel.aiDifficulty)
        _selectedStyle = State(initialValue: viewModel.aiStyle)
        _selectedHandicap = State(initialValue: viewModel.game.handicap)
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

                if selectedMode == .humanVsAI {
                    Picker("玩家执子", selection: $selectedColor) {
                        Text("执黑（先手）").tag(StoneColor.black)
                        Text("执白（后手）").tag(StoneColor.white)
                    }
                    .pickerStyle(.segmented)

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
                    viewModel.startNewGame(
                        size: selectedSize,
                        humanColor: selectedColor,
                        difficulty: selectedDifficulty,
                        style: selectedStyle,
                        mode: selectedMode,
                        handicap: selectedHandicap
                    )
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 420)
    }
}

struct GTPSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: GameViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("AI 与外部 GTP 引擎设置")
                .font(.title3.bold())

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
        .frame(width: 460)
    }
}

struct GameHistorySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: GameViewModel

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("历史对局记录")
                    .font(.title3.bold())
                Spacer()
                if !viewModel.historyStore.records.isEmpty {
                    Button("清空全部", role: .destructive) {
                        viewModel.historyStore.clearAll()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }

            if viewModel.historyStore.records.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("暂无历史对局记录")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 220)
            } else {
                List {
                    ForEach(viewModel.historyStore.records) { record in
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 6) {
                                    Text(record.boardSize.displayName)
                                        .font(.caption.bold())
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.accentColor.opacity(0.15), in: Capsule())

                                    Text("玩家执\(record.humanColor == .black ? "黑" : "白") vs \(record.opponentName)")
                                        .font(.subheadline.weight(.medium))
                                }

                                HStack(spacing: 8) {
                                    Text(Self.dateFormatter.string(from: record.updatedAt))
                                    Text("·")
                                    Text("共 \(record.moveCount) 手")
                                    Text("·")
                                    Text(record.resultText)
                                        .foregroundStyle(record.resultText == "进行中" ? Color.secondary : Color.accentColor)
                                }
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Button("载入复盘") {
                                viewModel.loadSavedGame(record)
                                dismiss()
                            }
                            .buttonStyle(.borderedProminent)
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
                .frame(minHeight: 260, maxHeight: 360)
            }

            HStack {
                Spacer()
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
        }
        .padding(20)
        .frame(width: 560)
    }
}

struct ClassicGamesSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: GameViewModel
    @State private var searchText: String = ""
    @State private var selectedCategory: String = "全部"

    private let categories = ["全部", "AI 时代", "人类名局"]

    private var filteredGames: [ClassicGame] {
        ClassicGamesLibrary.all.filter { game in
            let matchesCategory: Bool
            switch selectedCategory {
            case "AI 时代":
                matchesCategory = game.players.contains("AlphaGo") || game.players.contains("Master")
            case "人类名局":
                matchesCategory = !game.players.contains("AlphaGo") && !game.players.contains("Master")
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
            VStack(alignment: .leading, spacing: 2) {
                Text("经典名局棋谱库（\(ClassicGamesLibrary.all.count) 局）")
                    .font(.title3.bold())
                Text("载入后可通过棋盘下方进度条、自动演播 ▶ 或键盘 ← / → 按步赏析")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 10) {
                TextField("搜索棋手、年份或对局名称...", text: $searchText)
                    .textFieldStyle(.roundedBorder)

                Picker("分类", selection: $selectedCategory) {
                    ForEach(categories, id: \.self) { cat in
                        Text(cat).tag(cat)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 220)
            }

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
            .frame(minHeight: 340, maxHeight: 420)

            HStack {
                Spacer()
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
        }
        .padding(20)
        .frame(width: 580)
    }
}
