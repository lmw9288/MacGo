import GoCore
import SwiftUI

struct GoBoardView: View {
    let viewModel: GameViewModel
    @State private var hoveredPoint: BoardPoint?

    private static let coordLetters = Array("ABCDEFGHJKLMNOPQRST")

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let boardLength = max(side - 24, 240)
            let size = viewModel.game.boardSize.rawValue
            let marginRatio: CGFloat = viewModel.showCoordinates ? 0.068 : 0.045
            let margin = boardLength * marginRatio
            let gridSpan = boardLength - margin * 2
            let cellSize = gridSpan / CGFloat(max(size - 1, 1))

            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(boardGradient)
                    .shadow(color: .black.opacity(0.32), radius: 14, x: 0, y: 8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(borderColor, lineWidth: 2)
                    )

                Canvas { context, canvasSize in
                    drawWoodGrain(in: &context, size: canvasSize)
                    drawGrid(in: &context, boardCount: size, margin: margin, cellSize: cellSize)
                    drawStarPoints(in: &context, margin: margin, cellSize: cellSize)
                    if viewModel.showCoordinates {
                        drawCoordinates(in: &context, boardCount: size, margin: margin, cellSize: cellSize)
                    }
                    drawStones(in: &context, boardCount: size, margin: margin, cellSize: cellSize)
                    if viewModel.showAtariAlert {
                        drawAtariOverlay(in: &context, margin: margin, cellSize: cellSize)
                    }
                    if viewModel.showEvaluation, let eval = viewModel.currentEvaluation {
                        drawEvaluationOverlay(in: &context, evaluation: eval, boardCount: size, margin: margin, cellSize: cellSize)
                    }
                    if viewModel.showHints, viewModel.isHumanTurn, !viewModel.currentHints.isEmpty {
                        drawHintsOverlay(in: &context, hints: viewModel.currentHints, margin: margin, cellSize: cellSize)
                    }
                    if viewModel.showLibertyOverlay {
                        drawHoveredLibertyOverlay(in: &context, margin: margin, cellSize: cellSize)
                    }
                    if let pending = viewModel.pendingConfirmPoint, viewModel.confirmBeforePlay {
                        drawPendingConfirm(in: &context, point: pending, margin: margin, cellSize: cellSize)
                    }
                    drawHoverPreview(in: &context, margin: margin, cellSize: cellSize)
                }
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .frame(width: boardLength, height: boardLength)
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
            .onContinuousHover { phase in
                switch phase {
                case .active(let location):
                    let originX = (geo.size.width - boardLength) / 2
                    let originY = (geo.size.height - boardLength) / 2
                    let local = CGPoint(x: location.x - originX, y: location.y - originY)
                    hoveredPoint = nearestPoint(to: local, boardCount: size, margin: margin, cellSize: cellSize)
                case .ended:
                    hoveredPoint = nil
                }
            }
            .gesture(
                SpatialTapGesture()
                    .onEnded { value in
                        let originX = (geo.size.width - boardLength) / 2
                        let originY = (geo.size.height - boardLength) / 2
                        let local = CGPoint(x: value.location.x - originX, y: value.location.y - originY)
                        guard let pt = nearestPoint(to: local, boardCount: size, margin: margin, cellSize: cellSize) else {
                            return
                        }
                        if !viewModel.isReviewing, case .scoring = viewModel.game.status {
                            viewModel.toggleDeadStone(at: pt)
                        } else {
                            viewModel.playHuman(at: pt)
                        }
                    }
            )
        }
    }

    private var boardGradient: LinearGradient {
        switch viewModel.boardTheme {
        case .kaya:
            return LinearGradient(
                colors: [
                    Color(red: 0.87, green: 0.72, blue: 0.48),
                    Color(red: 0.82, green: 0.65, blue: 0.40),
                    Color(red: 0.85, green: 0.69, blue: 0.44)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .bamboo:
            return LinearGradient(
                colors: [
                    Color(red: 0.78, green: 0.84, blue: 0.70),
                    Color(red: 0.71, green: 0.78, blue: 0.63),
                    Color(red: 0.75, green: 0.81, blue: 0.67)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .slate:
            return LinearGradient(
                colors: [
                    Color(red: 0.24, green: 0.27, blue: 0.30),
                    Color(red: 0.19, green: 0.22, blue: 0.25),
                    Color(red: 0.22, green: 0.25, blue: 0.28)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var borderColor: Color {
        switch viewModel.boardTheme {
        case .kaya: return Color(red: 0.45, green: 0.30, blue: 0.14).opacity(0.6)
        case .bamboo: return Color(red: 0.30, green: 0.40, blue: 0.24).opacity(0.6)
        case .slate: return Color.white.opacity(0.18)
        }
    }

    private var gridLineColor: Color {
        switch viewModel.boardTheme {
        case .kaya: return Color(red: 0.22, green: 0.14, blue: 0.06).opacity(0.85)
        case .bamboo: return Color(red: 0.16, green: 0.24, blue: 0.12).opacity(0.85)
        case .slate: return Color.white.opacity(0.55)
        }
    }

    private func drawPendingConfirm(in context: inout GraphicsContext, point: BoardPoint, margin: CGFloat, cellSize: CGFloat) {
        let cx = margin + CGFloat(point.x) * cellSize
        let cy = margin + CGFloat(point.y) * cellSize
        let radius = cellSize * 0.46
        let rect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)
        let previewColor: Color = viewModel.activeHumanColor == .black ? .black.opacity(0.65) : .white.opacity(0.82)
        context.fill(Path(ellipseIn: rect), with: .color(previewColor))
        context.stroke(Path(ellipseIn: rect), with: .color(.green), lineWidth: 2.5)
    }

    private func nearestPoint(to location: CGPoint, boardCount: Int, margin: CGFloat, cellSize: CGFloat) -> BoardPoint? {
        let gx = Int(round((location.x - margin) / cellSize))
        let gy = Int(round((location.y - margin) / cellSize))
        guard gx >= 0, gx < boardCount, gy >= 0, gy < boardCount else { return nil }
        let px = margin + CGFloat(gx) * cellSize
        let py = margin + CGFloat(gy) * cellSize
        let dist = hypot(location.x - px, location.y - py)
        guard dist <= cellSize * 0.48 else { return nil }
        return BoardPoint(x: gx, y: gy)
    }

    private func drawWoodGrain(in context: inout GraphicsContext, size: CGSize) {
        let grainColor = Color(red: 0.62, green: 0.43, blue: 0.21).opacity(0.08)
        let step: CGFloat = 10
        var y: CGFloat = 0
        while y < size.height {
            var path = Path()
            path.move(to: CGPoint(x: 0, y: y))
            path.addCurve(
                to: CGPoint(x: size.width, y: y + sin(y * 0.05) * 3),
                control1: CGPoint(x: size.width * 0.33, y: y + cos(y * 0.03) * 4),
                control2: CGPoint(x: size.width * 0.66, y: y - sin(y * 0.04) * 3)
            )
            context.stroke(path, with: .color(grainColor), lineWidth: 1)
            y += step
        }
    }

    private func drawGrid(in context: inout GraphicsContext, boardCount: Int, margin: CGFloat, cellSize: CGFloat) {
        let lineColor = gridLineColor
        let end = margin + CGFloat(boardCount - 1) * cellSize

        for i in 0..<boardCount {
            let pos = margin + CGFloat(i) * cellSize
            let isBorder = (i == 0 || i == boardCount - 1)
            let width: CGFloat = isBorder ? 1.6 : 0.9

            var hPath = Path()
            hPath.move(to: CGPoint(x: margin, y: pos))
            hPath.addLine(to: CGPoint(x: end, y: pos))
            context.stroke(hPath, with: .color(lineColor), lineWidth: width)

            var vPath = Path()
            vPath.move(to: CGPoint(x: pos, y: margin))
            vPath.addLine(to: CGPoint(x: pos, y: end))
            context.stroke(vPath, with: .color(lineColor), lineWidth: width)
        }
    }

    private func drawStarPoints(in context: inout GraphicsContext, margin: CGFloat, cellSize: CGFloat) {
        let radius = max(2.8, cellSize * 0.095)
        let color = gridLineColor
        for pt in viewModel.game.boardSize.starPoints {
            let cx = margin + CGFloat(pt.x) * cellSize
            let cy = margin + CGFloat(pt.y) * cellSize
            let rect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)
            context.fill(Path(ellipseIn: rect), with: .color(color))
        }
    }

    private func drawCoordinates(in context: inout GraphicsContext, boardCount: Int, margin: CGFloat, cellSize: CGFloat) {
        let fontSize = max(9, min(12, cellSize * 0.32))
        let textColor = gridLineColor
        let end = margin + CGFloat(boardCount - 1) * cellSize

        for i in 0..<boardCount {
            let pos = margin + CGFloat(i) * cellSize
            let colStr = String(Self.coordLetters[i])
            let rowStr = "\(boardCount - i)"

            let colText = Text(colStr).font(.system(size: fontSize, weight: .medium, design: .rounded)).foregroundColor(textColor)
            context.draw(colText, at: CGPoint(x: pos, y: margin * 0.45))
            context.draw(colText, at: CGPoint(x: pos, y: end + margin * 0.55))

            let rowText = Text(rowStr).font(.system(size: fontSize, weight: .medium, design: .rounded)).foregroundColor(textColor)
            context.draw(rowText, at: CGPoint(x: margin * 0.45, y: pos))
            context.draw(rowText, at: CGPoint(x: end + margin * 0.55, y: pos))
        }
    }

    private func drawStones(in context: inout GraphicsContext, boardCount: Int, margin: CGFloat, cellSize: CGFloat) {
        let radius = cellSize * 0.465
        let board = viewModel.displayedBoard
        let lastPt = viewModel.displayedLastMovePoint
        let moveNums = viewModel.displayedMoveNumberGrid

        for y in 0..<boardCount {
            for x in 0..<boardCount {
                let pt = BoardPoint(x: x, y: y)
                guard let color = board[pt] else { continue }
                let cx = margin + CGFloat(x) * cellSize
                let cy = margin + CGFloat(y) * cellSize
                let isDead = !viewModel.isReviewing && viewModel.game.deadStones.contains(pt)

                let rect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)
                let shadowRect = rect.offsetBy(dx: cellSize * 0.04, dy: cellSize * 0.06)
                context.fill(Path(ellipseIn: shadowRect), with: .color(.black.opacity(isDead ? 0.12 : 0.34)))

                let stoneOpacity: Double = isDead ? 0.42 : 1.0
                if color == .black {
                    let grad = Gradient(colors: [
                        Color(white: 0.34).opacity(stoneOpacity),
                        Color(white: 0.11).opacity(stoneOpacity),
                        Color(white: 0.04).opacity(stoneOpacity)
                    ])
                    context.fill(
                        Path(ellipseIn: rect),
                        with: .radialGradient(
                            grad,
                            center: CGPoint(x: cx - radius * 0.32, y: cy - radius * 0.32),
                            startRadius: radius * 0.05,
                            endRadius: radius * 1.15
                        )
                    )
                } else {
                    let grad = Gradient(colors: [
                        Color.white.opacity(stoneOpacity),
                        Color(white: 0.93).opacity(stoneOpacity),
                        Color(white: 0.80).opacity(stoneOpacity)
                    ])
                    context.fill(
                        Path(ellipseIn: rect),
                        with: .radialGradient(
                            grad,
                            center: CGPoint(x: cx - radius * 0.3, y: cy - radius * 0.3),
                            startRadius: radius * 0.05,
                            endRadius: radius * 1.15
                        )
                    )
                    context.stroke(Path(ellipseIn: rect), with: .color(.black.opacity(0.18 * stoneOpacity)), lineWidth: 0.7)
                }

                if isDead {
                    let d = radius * 0.45
                    var cross = Path()
                    cross.move(to: CGPoint(x: cx - d, y: cy - d))
                    cross.addLine(to: CGPoint(x: cx + d, y: cy + d))
                    cross.move(to: CGPoint(x: cx + d, y: cy - d))
                    cross.addLine(to: CGPoint(x: cx - d, y: cy + d))
                    context.stroke(cross, with: .color(.red.opacity(0.85)), lineWidth: 2)
                } else if viewModel.showMoveNumbers,
                          let num = moveNums[board.index(for: pt)] {
                    let numColor: Color = color == .black ? .white.opacity(0.92) : .black.opacity(0.85)
                    let fontSize = max(8, cellSize * 0.34)
                    let text = Text("\(num)").font(.system(size: fontSize, weight: .semibold, design: .rounded)).foregroundColor(numColor)
                    context.draw(text, at: CGPoint(x: cx, y: cy))
                } else if lastPt == pt {
                    let ringRadius = radius * 0.36
                    let ringRect = CGRect(x: cx - ringRadius, y: cy - ringRadius, width: ringRadius * 2, height: ringRadius * 2)
                    let ringColor: Color = color == .black ? Color.white.opacity(0.88) : Color.red.opacity(0.82)
                    context.stroke(Path(ellipseIn: ringRect), with: .color(ringColor), lineWidth: 2)
                }
            }
        }
    }

    private func drawEvaluationOverlay(
        in context: inout GraphicsContext,
        evaluation: PositionEvaluation,
        boardCount: Int,
        margin: CGFloat,
        cellSize: CGFloat
    ) {
        let board = viewModel.displayedBoard
        for y in 0..<boardCount {
            for x in 0..<boardCount {
                let pt = BoardPoint(x: x, y: y)
                guard board[pt] == nil else { continue }
                let idx = board.index(for: pt)
                guard idx < evaluation.ownership.count else { continue }
                let own = evaluation.ownership[idx]
                let strength = abs(own)
                guard strength > 0.25 else { continue }

                let cx = margin + CGFloat(x) * cellSize
                let cy = margin + CGFloat(y) * cellSize
                let side = cellSize * (0.20 + 0.18 * strength)
                let rect = CGRect(x: cx - side / 2, y: cy - side / 2, width: side, height: side)
                let path = Path(roundedRect: rect, cornerRadius: side * 0.2)

                if own > 0 {
                    context.fill(path, with: .color(.black.opacity(0.65 * strength)))
                    context.stroke(path, with: .color(.white.opacity(0.35)), lineWidth: 0.6)
                } else {
                    context.fill(path, with: .color(.white.opacity(0.75 * strength)))
                    context.stroke(path, with: .color(.black.opacity(0.45)), lineWidth: 0.7)
                }
            }
        }
    }

    private func drawAtariOverlay(
        in context: inout GraphicsContext,
        margin: CGFloat,
        cellSize: CGFloat
    ) {
        let atari = viewModel.displayedBoard.atariPoints()
        guard !atari.isEmpty else { return }
        let radius = cellSize * 0.48
        for pt in atari {
            let cx = margin + CGFloat(pt.x) * cellSize
            let cy = margin + CGFloat(pt.y) * cellSize
            let rect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)
            context.stroke(Path(ellipseIn: rect), with: .color(.orange.opacity(0.9)), lineWidth: 2.2)
        }
    }

    private func drawHintsOverlay(
        in context: inout GraphicsContext,
        hints: [MoveSuggestion],
        margin: CGFloat,
        cellSize: CGFloat
    ) {
        let board = viewModel.displayedBoard
        for hint in hints {
            guard board[hint.point] == nil else { continue }
            let cx = margin + CGFloat(hint.point.x) * cellSize
            let cy = margin + CGFloat(hint.point.y) * cellSize
            let radius = cellSize * (hint.rank == 1 ? 0.42 : 0.37)
            let rect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)
            let badgeColor: Color = hint.rank == 1
                ? Color(red: 0.16, green: 0.78, blue: 0.42)
                : Color(red: 0.14, green: 0.56, blue: 0.92)

            context.fill(Path(ellipseIn: rect), with: .color(badgeColor.opacity(hint.rank == 1 ? 0.28 : 0.18)))
            context.stroke(Path(ellipseIn: rect), with: .color(badgeColor.opacity(0.95)), lineWidth: hint.rank == 1 ? 2.4 : 1.8)

            let fontSize = max(9, cellSize * 0.36)
            let label = Text("\(hint.rank)")
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
                .foregroundColor(badgeColor)
            context.draw(label, at: CGPoint(x: cx, y: cy))
        }
    }

    private func drawHoveredLibertyOverlay(
        in context: inout GraphicsContext,
        margin: CGFloat,
        cellSize: CGFloat
    ) {
        guard let pt = hoveredPoint,
              let info = viewModel.displayedBoard.groupPointsAndLiberties(at: pt) else {
            return
        }

        // Highlight hovered group's stones
        let stoneR = cellSize * 0.44
        for s in info.stones {
            let sx = margin + CGFloat(s.x) * cellSize
            let sy = margin + CGFloat(s.y) * cellSize
            let rect = CGRect(x: sx - stoneR, y: sy - stoneR, width: stoneR * 2, height: stoneR * 2)
            context.stroke(Path(ellipseIn: rect), with: .color(.cyan.opacity(0.85)), lineWidth: 1.8)
        }

        // Mark empty liberty intersections
        let libR = max(3.5, cellSize * 0.16)
        for lib in info.liberties {
            let lx = margin + CGFloat(lib.x) * cellSize
            let ly = margin + CGFloat(lib.y) * cellSize
            let rect = CGRect(x: lx - libR, y: ly - libR, width: libR * 2, height: libR * 2)
            context.fill(Path(ellipseIn: rect), with: .color(.cyan.opacity(0.85)))
            context.stroke(Path(ellipseIn: rect), with: .color(.white.opacity(0.9)), lineWidth: 0.8)
        }

        // Draw liberty count badge near hovered stone
        let hx = margin + CGFloat(pt.x) * cellSize
        let hy = margin + CGFloat(pt.y) * cellSize - cellSize * 0.62
        let badgeY = hy < 14 ? (margin + CGFloat(pt.y) * cellSize + cellSize * 0.62) : hy
        let badgeRect = CGRect(x: hx - 20, y: badgeY - 10, width: 40, height: 20)
        context.fill(Path(roundedRect: badgeRect, cornerRadius: 6), with: .color(.black.opacity(0.82)))
        context.stroke(Path(roundedRect: badgeRect, cornerRadius: 6), with: .color(.cyan.opacity(0.75)), lineWidth: 1)
        let label = Text("\(info.liberties.count) 气")
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundColor(.white)
        context.draw(label, at: CGPoint(x: hx, y: badgeY))
    }

    private func drawHoverPreview(in context: inout GraphicsContext, margin: CGFloat, cellSize: CGFloat) {
        guard viewModel.isHumanTurn, let pt = hoveredPoint, viewModel.displayedBoard[pt] == nil else {
            return
        }
        let cx = margin + CGFloat(pt.x) * cellSize
        let cy = margin + CGFloat(pt.y) * cellSize
        let radius = cellSize * 0.45
        let rect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)

        if viewModel.displayedBoard.isLegalMove(at: pt, color: viewModel.activeHumanColor) {
            let previewColor: Color = viewModel.activeHumanColor == .black
                ? .black.opacity(0.38)
                : .white.opacity(0.55)
            context.fill(Path(ellipseIn: rect), with: .color(previewColor))
            if viewModel.activeHumanColor == .white {
                context.stroke(Path(ellipseIn: rect), with: .color(.black.opacity(0.25)), lineWidth: 0.8)
            }
        } else {
            let d = radius * 0.38
            var xPath = Path()
            xPath.move(to: CGPoint(x: cx - d, y: cy - d))
            xPath.addLine(to: CGPoint(x: cx + d, y: cy + d))
            xPath.move(to: CGPoint(x: cx + d, y: cy - d))
            xPath.addLine(to: CGPoint(x: cx - d, y: cy + d))
            context.stroke(xPath, with: .color(.red.opacity(0.7)), lineWidth: 2)
        }
    }
}
