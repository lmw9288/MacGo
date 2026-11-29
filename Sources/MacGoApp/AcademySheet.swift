import GoCore
import SwiftUI

struct GoAcademySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: GameViewModel
    @State private var selectedCategory: AcademyCategory = .rules

    private var filteredLessons: [AcademyLesson] {
        GoAcademyLibrary.lessons.filter { $0.category == selectedCategory }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("MacGo 围棋教学中心")
                        .font(.title3.bold())
                    Text("包含规则术语、经典定式演示、名局关键手精解与软件操作指南")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            Picker("分类", selection: $selectedCategory) {
                ForEach(AcademyCategory.allCases) { cat in
                    Text(cat.rawValue).tag(cat)
                }
            }
            .pickerStyle(.segmented)

            ScrollView {
                VStack(spacing: 10) {
                    if selectedCategory == .puzzles {
                        ForEach(TsumegoLibrary.all) { puzzle in
                            puzzleCard(puzzle)
                        }
                    } else {
                        ForEach(filteredLessons) { lesson in
                            lessonCard(lesson)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            .frame(minHeight: 360, maxHeight: 450)

            HStack {
                Spacer()
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
        }
        .padding(20)
        .frame(width: 620)
    }

    private func lessonCard(_ lesson: AcademyLesson) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(lesson.title)
                    .font(.headline)
                Spacer()
                Text(lesson.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text(lesson.content)
                .font(.callout)
                .foregroundStyle(.primary.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                if let sgf = lesson.demoSGF {
                    Button {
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

                if let classicID = lesson.classicGameID,
                   let classic = ClassicGamesLibrary.all.first(where: { $0.id == classicID }) {
                    Button {
                        viewModel.loadClassicGame(classic, startAtMove: classic.highlightMove)
                        dismiss()
                    } label: {
                        Label("跳转棋盘：\(classic.highlightLabel)", systemImage: "books.vertical")
                    }
                    .buttonStyle(.borderedProminent)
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

    private func puzzleCard(_ puzzle: TsumegoPuzzle) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(puzzle.difficulty)
                        .font(.caption2.bold())
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(puzzle.difficulty == "入门" ? Color.green.opacity(0.18) : Color.orange.opacity(0.18), in: Capsule())
                    Text(puzzle.title)
                        .font(.headline)
                }
                Text("\(puzzle.goal) · \(puzzle.hint)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("开始挑战") {
                viewModel.startPuzzle(puzzle)
                dismiss()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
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
