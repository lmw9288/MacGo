import GoCore
import SwiftUI

struct TsumegoPuzzlesSheet: View {
    @Bindable var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var difficultyFilter: String = "全部"
    @State private var searchText: String = ""

    private var filteredPuzzles: [TsumegoPuzzle] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return TsumegoLibrary.all.filter { puzzle in
            if difficultyFilter != "全部" && puzzle.difficulty != difficultyFilter {
                return false
            }
            if !query.isEmpty {
                let hay = "\(puzzle.title) \(puzzle.goal) \(puzzle.hint) \(puzzle.difficulty)"
                return hay.localizedCaseInsensitiveContains(query)
            }
            return true
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("已通关 \(viewModel.solvedPuzzleIDs.count) / \(TsumegoLibrary.all.count) 题")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.indigo)
                        Spacer()
                        if let next = TsumegoLibrary.all.first(where: { !viewModel.solvedPuzzleIDs.contains($0.id) }) {
                            Button("继续闯关") {
                                viewModel.startPuzzle(next)
                                dismiss()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.indigo)
                            .controlSize(.small)
                        }
                    }

                    ProgressView(
                        value: Double(viewModel.solvedPuzzleIDs.count),
                        total: Double(max(1, TsumegoLibrary.all.count))
                    )
                    .tint(.indigo)

                    HStack(spacing: 8) {
                        Picker("难度", selection: $difficultyFilter) {
                            Text("全部").tag("全部")
                            Text("入门").tag("入门")
                            Text("进阶").tag("进阶")
                        }
                        .pickerStyle(.segmented)
                        .frame(maxWidth: 220)

                        TextField("搜索题目或关键词", text: $searchText)
                            .textFieldStyle(.roundedBorder)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)

                ScrollView {
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 220), spacing: 10)],
                        spacing: 10
                    ) {
                        ForEach(filteredPuzzles) { puzzle in
                            puzzleCard(puzzle)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 16)
                }
            }
            .navigationTitle("死活题库")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 560, minHeight: 500)
        #endif
    }

    private func puzzleCard(_ puzzle: TsumegoPuzzle) -> some View {
        let solved = viewModel.solvedPuzzleIDs.contains(puzzle.id)
        return Button {
            viewModel.startPuzzle(puzzle)
            dismiss()
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(puzzle.difficulty)
                        .font(.caption2.bold())
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.indigo.opacity(0.14), in: Capsule())
                        .foregroundStyle(.indigo)
                    if solved {
                        Label("已通过", systemImage: "checkmark.circle.fill")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.green)
                    }
                    Spacer(minLength: 0)
                }

                Text(puzzle.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(puzzle.goal)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                solved ? Color.green.opacity(0.08) : Color.primary.opacity(0.045),
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(solved ? Color.green.opacity(0.28) : Color.primary.opacity(0.08), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
