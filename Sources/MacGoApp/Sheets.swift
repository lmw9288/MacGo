import GoCore
import SwiftUI

struct NewGameSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: GameViewModel

    @State private var selectedSize: BoardSize
    @State private var selectedColor: StoneColor
    @State private var selectedDifficulty: AIDifficulty

    init(viewModel: GameViewModel) {
        self.viewModel = viewModel
        _selectedSize = State(initialValue: viewModel.game.boardSize)
        _selectedColor = State(initialValue: viewModel.humanColor)
        _selectedDifficulty = State(initialValue: viewModel.aiDifficulty)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("新建对局")
                .font(.title3.bold())

            Form {
                Picker("棋盘规格", selection: $selectedSize) {
                    ForEach(BoardSize.allCases) { size in
                        Text(size.displayName).tag(size)
                    }
                }
                .pickerStyle(.segmented)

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
                        difficulty: selectedDifficulty
                    )
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 400)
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
                Section("内置 AI 难度") {
                    Picker("默认难度", selection: $viewModel.aiDifficulty) {
                        ForEach(AIDifficulty.allCases) { diff in
                            Text(diff.rawValue).tag(diff)
                        }
                    }
                    .pickerStyle(.segmented)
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
