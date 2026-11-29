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
        VStack(spacing: 6) {
            if viewModel.showWinRateCurve && viewModel.winRateHistory.count >= 2 {
                winRateCurve
            }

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

                    Button { viewModel.toggleAutoPlay() } label: {
                        Image(systemName: viewModel.isAutoPlaying ? "pause.fill" : "play.fill")
                    }
                    .disabled(totalMoves == 0)

                    Button(viewModel.autoPlayFast ? "2x" : "1x") {
                        viewModel.autoPlayFast.toggle()
                    }
                    .font(.caption2.monospacedDigit())
                    .disabled(totalMoves == 0)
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
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    private var winRateCurve: some View {
        Canvas { context, size in
            let rates = viewModel.winRateHistory
            guard rates.count >= 2 else { return }

            let midY = size.height / 2
            var midLine = Path()
            midLine.move(to: CGPoint(x: 0, y: midY))
            midLine.addLine(to: CGPoint(x: size.width, y: midY))
            context.stroke(midLine, with: .color(.secondary.opacity(0.28)), style: StrokeStyle(lineWidth: 0.8, dash: [4, 3]))

            var line = Path()
            let denom = CGFloat(max(rates.count - 1, 1))
            for (idx, rate) in rates.enumerated() {
                let x = size.width * CGFloat(idx) / denom
                let y = size.height * (1.0 - CGFloat(rate))
                if idx == 0 { line.move(to: CGPoint(x: x, y: y)) }
                else { line.addLine(to: CGPoint(x: x, y: y)) }
            }
            context.stroke(line, with: .color(Color.accentColor), lineWidth: 1.8)

            let activeIdx = min(viewModel.displayedMoveIndex, rates.count - 1)
            let ax = size.width * CGFloat(activeIdx) / denom
            let ay = size.height * (1.0 - CGFloat(rates[activeIdx]))
            let dotRect = CGRect(x: ax - 3.5, y: ay - 3.5, width: 7, height: 7)
            context.fill(Path(ellipseIn: dotRect), with: .color(Color.accentColor))
        }
        .frame(height: 26)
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
