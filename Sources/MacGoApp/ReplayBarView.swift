import GoCore
import SwiftUI

struct ReplayBarView: View {
    @Bindable var viewModel: GameViewModel

    private var totalMoves: Int {
        viewModel.game.history.count
    }

    private var currentMoveRecord: MoveRecord? {
        let idx = viewModel.displayedMoveIndex
        guard idx >= 1, idx <= totalMoves else { return nil }
        return viewModel.game.history[idx - 1]
    }

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 4) {
                Button { viewModel.jumpToStart() } label: {
                    Image(systemName: "backward.end.fill")
                }
                .disabled(viewModel.displayedMoveIndex == 0)

                Button { viewModel.stepBackward() } label: {
                    Image(systemName: "chevron.left")
                }
                .disabled(viewModel.displayedMoveIndex == 0)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)

            Slider(
                value: Binding(
                    get: { Double(viewModel.displayedMoveIndex) },
                    set: { viewModel.jumpToMove(Int($0.rounded())) }
                ),
                in: 0...Double(max(1, totalMoves)),
                step: 1
            )
            .disabled(totalMoves == 0)

            HStack(spacing: 4) {
                Button { viewModel.stepForward() } label: {
                    Image(systemName: "chevron.right")
                }
                .disabled(viewModel.displayedMoveIndex >= totalMoves)

                Button { viewModel.jumpToEnd() } label: {
                    Image(systemName: "forward.end.fill")
                }
                .disabled(viewModel.displayedMoveIndex >= totalMoves)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)

            Divider()
                .frame(height: 18)

            HStack(spacing: 6) {
                Text("\(viewModel.displayedMoveIndex) / \(totalMoves) 手")
                    .font(.caption.monospacedDigit().weight(.medium))

                if let rec = currentMoveRecord {
                    Circle()
                        .fill(rec.color == .black ? Color.black : Color.white)
                        .overlay(Circle().stroke(Color.gray.opacity(0.5), lineWidth: 0.7))
                        .frame(width: 10, height: 10)
                    Text(moveLabel(rec.move))
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }
            }
            .frame(minWidth: 110, alignment: .leading)

            if viewModel.isReviewing {
                Button("从此步续下") {
                    viewModel.resumeFromReviewedMove()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    private func moveLabel(_ move: Move) -> String {
        switch move {
        case .play(let pt):
            return pt.toGTP(boardSize: viewModel.game.boardSize.rawValue)
        case .pass:
            return "虚着"
        case .resign:
            return "认输"
        }
    }
}
