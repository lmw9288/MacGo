import GoCore
import SwiftUI
#if os(macOS)
import AppKit
#elseif os(iOS)
import UIKit
#endif

struct GoBoardView: View {
    let viewModel: GameViewModel
    var isInteractive: Bool = true
    @State private var hoveredPoint: BoardPoint?
    #if os(iOS)
    @State private var isTouchDragging = false
    @State private var selectionFeedback = UISelectionFeedbackGenerator()
    @State private var zoomScale: CGFloat = 1.0
    @State private var gestureScale: CGFloat = 1.0
    @State private var panOffset: CGSize = .zero
    @State private var gesturePanOffset: CGSize = .zero
    @State private var isPanning = false
    #endif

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
                }
                .drawingGroup()
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .allowsHitTesting(false)

                Canvas { context, _ in
                    drawStones(in: &context, boardCount: size, margin: margin, cellSize: cellSize)
                    if viewModel.showAtariAlert {
                        drawAtariOverlay(in: &context, margin: margin, cellSize: cellSize)
                    }
                    if let koPt = viewModel.displayedBoard.koPoint {
                        drawKoMarker(in: &context, point: koPt, margin: margin, cellSize: cellSize)
                    }
                    if !viewModel.isReviewing {
                        switch viewModel.game.status {
                        case .scoring:
                            drawScoringTerritoryOverlay(in: &context, boardCount: size, margin: margin, cellSize: cellSize)
                        case .finished(_, let reason) where !viewModel.game.deadStones.isEmpty || reason.contains("目"):
                            drawScoringTerritoryOverlay(in: &context, boardCount: size, margin: margin, cellSize: cellSize)
                        default:
                            break
                        }
                    }
                    if viewModel.showEvaluation, let eval = viewModel.currentEvaluation {
                        drawEvaluationOverlay(in: &context, evaluation: eval, boardCount: size, margin: margin, cellSize: cellSize)
                    }
                    if viewModel.showHints, viewModel.isHumanTurn, !viewModel.currentHints.isEmpty {
                        drawHintsOverlay(in: &context, hints: viewModel.currentHints, margin: margin, cellSize: cellSize)
                    }
                    if let pending = viewModel.pendingConfirmPoint, viewModel.confirmBeforePlay {
                        drawPendingConfirm(in: &context, point: pending, margin: margin, cellSize: cellSize)
                    }
                    if let hintPt = viewModel.puzzleHintPoint {
                        drawPuzzleHint(in: &context, point: hintPt, margin: margin, cellSize: cellSize)
                    }
                    if let wrongPt = viewModel.puzzleWrongPoint {
                        drawPuzzleWrongMarker(in: &context, point: wrongPt, margin: margin, cellSize: cellSize)
                    }
                    if let guessPt = viewModel.guessFeedbackPoint {
                        drawGuessFeedback(in: &context, point: guessPt, margin: margin, cellSize: cellSize)
                    }
                }
                .drawingGroup()
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .allowsHitTesting(false)

                Canvas { context, _ in
                    if viewModel.showLibertyOverlay {
                        drawHoveredLibertyOverlay(in: &context, margin: margin, cellSize: cellSize)
                    }
                    drawHoverPreview(in: &context, margin: margin, cellSize: cellSize)
                }
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .frame(width: boardLength, height: boardLength)
            #if os(macOS)
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
            .allowsHitTesting(isInteractive)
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
            #else
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .local)
                    .onChanged { value in
                        let zoomed = zoomScale > 1.02
                        if zoomed {
                            let dragDist = hypot(value.translation.width, value.translation.height)
                            if dragDist > 10 || isPanning {
                                isPanning = true
                                isTouchDragging = false
                                hoveredPoint = nil
                                let totalScale = min(2.6, max(1.0, zoomScale * gestureScale))
                                let maxOff = boardLength * (totalScale - 1) / 2
                                gesturePanOffset = CGSize(
                                    width: max(-maxOff, min(maxOff, panOffset.width + value.translation.width * totalScale)) - panOffset.width,
                                    height: max(-maxOff, min(maxOff, panOffset.height + value.translation.height * totalScale)) - panOffset.height
                                )
                                return
                            }
                        }

                        let pt = nearestPoint(to: value.location, boardCount: size, margin: margin, cellSize: cellSize)
                        if !isTouchDragging {
                            isTouchDragging = true
                            selectionFeedback.prepare()
                        }
                        if pt != hoveredPoint {
                            hoveredPoint = pt
                            if pt != nil {
                                selectionFeedback.selectionChanged()
                            }
                        }
                    }
                    .onEnded { value in
                        if isPanning {
                            let totalScale = min(2.6, max(1.0, zoomScale * gestureScale))
                            let maxOff = boardLength * (totalScale - 1) / 2
                            panOffset = CGSize(
                                width: max(-maxOff, min(maxOff, panOffset.width + gesturePanOffset.width)),
                                height: max(-maxOff, min(maxOff, panOffset.height + gesturePanOffset.height))
                            )
                            gesturePanOffset = .zero
                            isPanning = false
                            isTouchDragging = false
                            hoveredPoint = nil
                            return
                        }

                        let pt = nearestPoint(to: value.location, boardCount: size, margin: margin, cellSize: cellSize) ?? hoveredPoint
                        isTouchDragging = false
                        hoveredPoint = nil
                        guard let pt else { return }
                        if !viewModel.isReviewing, case .scoring = viewModel.game.status {
                            viewModel.toggleDeadStone(at: pt)
                        } else {
                            viewModel.playHuman(at: pt)
                        }
                    }
            )
            .simultaneousGesture(
                MagnifyGesture()
                    .onChanged { value in
                        gestureScale = value.magnification
                        isTouchDragging = false
                        hoveredPoint = nil
                    }
                    .onEnded { value in
                        let nextScale = min(2.6, max(1.0, zoomScale * value.magnification))
                        withAnimation(.easeOut(duration: 0.16)) {
                            zoomScale = nextScale <= 1.05 ? 1.0 : nextScale
                            gestureScale = 1.0
                            if zoomScale <= 1.0 {
                                panOffset = .zero
                                gesturePanOffset = .zero
                            } else {
                                let maxOff = boardLength * (zoomScale - 1) / 2
                                panOffset = CGSize(
                                    width: max(-maxOff, min(maxOff, panOffset.width)),
                                    height: max(-maxOff, min(maxOff, panOffset.height))
                                )
                            }
                        }
                    }
            )
            .scaleEffect(min(2.6, max(1.0, zoomScale * gestureScale)))
            .offset(
                x: panOffset.width + gesturePanOffset.width,
                y: panOffset.height + gesturePanOffset.height
            )
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
            .overlay(alignment: .topTrailing) {
                if zoomScale > 1.05 {
                    Button {
                        withAnimation(.easeOut(duration: 0.18)) {
                            zoomScale = 1.0
                            gestureScale = 1.0
                            panOffset = .zero
                            gesturePanOffset = .zero
                        }
                    } label: {
                        Label(String(format: "%.1fx 还原", zoomScale), systemImage: "arrow.down.right.and.arrow.up.left")
                            .font(.caption2.bold())
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background(.ultraThinMaterial, in: Capsule())
                            .shadow(radius: 4)
                    }
                    .buttonStyle(.plain)
                    .padding(10)
                }
            }
            .allowsHitTesting(isInteractive)
            #endif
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
        case .slate: return Color.white.opacity(0.68)
        }
    }

    private var grainLineColor: Color {
        switch viewModel.boardTheme {
        case .kaya: return Color(red: 0.62, green: 0.43, blue: 0.21).opacity(0.08)
        case .bamboo: return Color(red: 0.28, green: 0.40, blue: 0.20).opacity(0.07)
        case .slate: return Color.white.opacity(0.03)
        }
    }

    private func drawPendingConfirm(in context: inout GraphicsContext, point: BoardPoint, margin: CGFloat, cellSize: CGFloat) {
        let cx = margin + CGFloat(point.x) * cellSize
        let cy = margin + CGFloat(point.y) * cellSize
        let radius = cellSize * 0.46
        let rect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)
        let outerRect = rect.insetBy(dx: -3, dy: -3)
        let previewColor: Color = viewModel.activeHumanColor == .black ? .black.opacity(0.65) : .white.opacity(0.82)
        context.fill(Path(ellipseIn: rect), with: .color(previewColor))
        context.stroke(Path(ellipseIn: rect), with: .color(.green), lineWidth: 2.5)
        context.stroke(Path(ellipseIn: outerRect), with: .color(.green.opacity(0.45)), style: StrokeStyle(lineWidth: 1.4, dash: [4, 3]))

        let gtp = point.toGTP(boardSize: viewModel.displayedBoard.size)
        let boardSpan = margin * 2 + cellSize * CGFloat(max(1, viewModel.displayedBoard.size - 1))
        let pillCenterX = min(max(cx, 40), max(40, boardSpan - 40))
        let pillY = cy > cellSize * 2.0 ? (cy - cellSize * 0.95) : (cy + cellSize * 0.95)
        let pillRect = CGRect(x: pillCenterX - 34, y: pillY - 9, width: 68, height: 18)
        context.fill(Path(roundedRect: pillRect, cornerRadius: 5), with: .color(.green.opacity(0.9)))
        let text = Text("\(gtp) 确认")
            .font(.system(size: 10, weight: .bold, design: .rounded))
            .foregroundColor(.white)
        context.draw(text, at: CGPoint(x: pillCenterX, y: pillY))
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
        let grainColor = grainLineColor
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
        let showNumbers = viewModel.showMoveNumbers || viewModel.activePuzzle != nil
        let minVisibleNum = (viewModel.showRecentMovesOnly && viewModel.activePuzzle == nil) ? max(1, viewModel.displayedMoveIndex - 9) : 1
        let isLive = !viewModel.isReviewing
        let deadStones = viewModel.game.deadStones
        let shadowDx = cellSize * 0.04
        let shadowDy = cellSize * 0.06

        let blackAliveGrad = Gradient(colors: [Color(white: 0.34), Color(white: 0.11), Color(white: 0.04)])
        let blackDeadGrad = Gradient(colors: [Color(white: 0.34).opacity(0.42), Color(white: 0.11).opacity(0.42), Color(white: 0.04).opacity(0.42)])
        let whiteAliveGrad = Gradient(colors: [Color.white, Color(white: 0.93), Color(white: 0.80)])
        let whiteDeadGrad = Gradient(colors: [Color.white.opacity(0.42), Color(white: 0.93).opacity(0.42), Color(white: 0.80).opacity(0.42)])

        for y in 0..<boardCount {
            for x in 0..<boardCount {
                let pt = BoardPoint(x: x, y: y)
                guard let color = board[pt] else { continue }
                let cx = margin + CGFloat(x) * cellSize
                let cy = margin + CGFloat(y) * cellSize
                let isDead = isLive && deadStones.contains(pt)

                let rect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)
                let shadowRect = rect.offsetBy(dx: shadowDx, dy: shadowDy)
                context.fill(Path(ellipseIn: shadowRect), with: .color(.black.opacity(isDead ? 0.12 : 0.34)))

                if color == .black {
                    context.fill(
                        Path(ellipseIn: rect),
                        with: .radialGradient(
                            isDead ? blackDeadGrad : blackAliveGrad,
                            center: CGPoint(x: cx - radius * 0.32, y: cy - radius * 0.32),
                            startRadius: radius * 0.05,
                            endRadius: radius * 1.15
                        )
                    )
                    if !isDead {
                        let sheenRect = CGRect(
                            x: cx - radius * 0.56,
                            y: cy - radius * 0.56,
                            width: radius * 0.54,
                            height: radius * 0.36
                        )
                        context.fill(
                            Path(ellipseIn: sheenRect),
                            with: .color(.white.opacity(0.085))
                        )
                    }
                } else {
                    context.fill(
                        Path(ellipseIn: rect),
                        with: .radialGradient(
                            isDead ? whiteDeadGrad : whiteAliveGrad,
                            center: CGPoint(x: cx - radius * 0.3, y: cy - radius * 0.3),
                            startRadius: radius * 0.05,
                            endRadius: radius * 1.15
                        )
                    )
                    context.stroke(Path(ellipseIn: rect), with: .color(.black.opacity(isDead ? 0.08 : 0.22)), lineWidth: 0.75)
                }

                if isDead {
                    let d = radius * 0.45
                    var cross = Path()
                    cross.move(to: CGPoint(x: cx - d, y: cy - d))
                    cross.addLine(to: CGPoint(x: cx + d, y: cy + d))
                    cross.move(to: CGPoint(x: cx + d, y: cy - d))
                    cross.addLine(to: CGPoint(x: cx - d, y: cy + d))
                    context.stroke(cross, with: .color(.red.opacity(0.85)), lineWidth: 2)
                } else if showNumbers,
                          let num = moveNums[board.index(for: pt)],
                          num >= minVisibleNum {
                    let isLast = (lastPt == pt)
                    if isLast {
                        let outerRingRadius = radius * 0.80
                        let outerRect = CGRect(x: cx - outerRingRadius, y: cy - outerRingRadius, width: outerRingRadius * 2, height: outerRingRadius * 2)
                        context.stroke(
                            Path(ellipseIn: outerRect),
                            with: .color(color == .black ? Color.orange.opacity(0.92) : Color.red.opacity(0.85)),
                            lineWidth: max(1.3, cellSize * 0.05)
                        )
                    }
                    let numColor: Color = isLast
                        ? (color == .black ? Color.orange : Color.red)
                        : (color == .black ? .white.opacity(0.92) : .black.opacity(0.85))
                    let fontSize = max(8, cellSize * 0.34)
                    let text = Text("\(num)").font(.system(size: fontSize, weight: isLast ? .bold : .semibold, design: .rounded)).foregroundColor(numColor)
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

    private func drawScoringTerritoryOverlay(
        in context: inout GraphicsContext,
        boardCount: Int,
        margin: CGFloat,
        cellSize: CGFloat
    ) {
        let owners = viewModel.game.board.territoryMap(deadStones: viewModel.game.deadStones)
        let side = max(6, cellSize * 0.34)
        for y in 0..<boardCount {
            for x in 0..<boardCount {
                let idx = y * boardCount + x
                guard idx < owners.count, let owner = owners[idx] else { continue }
                let cx = margin + CGFloat(x) * cellSize
                let cy = margin + CGFloat(y) * cellSize
                let rect = CGRect(x: cx - side / 2, y: cy - side / 2, width: side, height: side)
                let path = Path(roundedRect: rect, cornerRadius: side * 0.22)
                if owner == .black {
                    context.fill(path, with: .color(.black.opacity(0.72)))
                    context.stroke(path, with: .color(.white.opacity(0.55)), lineWidth: 0.8)
                } else {
                    context.fill(path, with: .color(.white.opacity(0.88)))
                    context.stroke(path, with: .color(.black.opacity(0.45)), lineWidth: 0.8)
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
            let radius = cellSize * (hint.rank == 1 ? 0.44 : 0.39)
            let rect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)
            let badgeColor: Color = hint.rank == 1
                ? Color(red: 0.16, green: 0.78, blue: 0.42)
                : Color(red: 0.14, green: 0.56, blue: 0.92)

            context.fill(Path(ellipseIn: rect), with: .color(badgeColor.opacity(hint.rank == 1 ? 0.30 : 0.20)))
            context.stroke(Path(ellipseIn: rect), with: .color(badgeColor.opacity(0.95)), lineWidth: hint.rank == 1 ? 2.4 : 1.8)

            if cellSize >= 20 {
                let rankSize = max(8, cellSize * 0.29)
                let pctSize = max(7, cellSize * 0.21)
                let pct = Int((hint.winRate * 100).rounded())
                let rankLabel = Text("\(hint.rank)")
                    .font(.system(size: rankSize, weight: .bold, design: .rounded))
                    .foregroundColor(badgeColor)
                let pctLabel = Text("\(pct)%")
                    .font(.system(size: pctSize, weight: .semibold, design: .rounded))
                    .foregroundColor(badgeColor.opacity(0.92))
                context.draw(rankLabel, at: CGPoint(x: cx, y: cy - radius * 0.24))
                context.draw(pctLabel, at: CGPoint(x: cx, y: cy + radius * 0.32))
            } else {
                let fontSize = max(9, cellSize * 0.36)
                let label = Text("\(hint.rank)")
                    .font(.system(size: fontSize, weight: .bold, design: .rounded))
                    .foregroundColor(badgeColor)
                context.draw(label, at: CGPoint(x: cx, y: cy))
            }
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

    private func drawPuzzleHint(in context: inout GraphicsContext, point: BoardPoint, margin: CGFloat, cellSize: CGFloat) {
        let cx = margin + CGFloat(point.x) * cellSize
        let cy = margin + CGFloat(point.y) * cellSize
        let radius = cellSize * 0.43
        let rect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)
        context.fill(Path(ellipseIn: rect), with: .color(Color.green.opacity(0.20)))
        context.stroke(Path(ellipseIn: rect), with: .color(Color.orange.opacity(0.95)), style: StrokeStyle(lineWidth: 2.5, dash: [4, 3]))
        if viewModel.displayedBoard[point] == nil {
            let label = Text("★")
                .font(.system(size: max(10, cellSize * 0.42), weight: .bold))
                .foregroundColor(.orange)
            context.draw(label, at: CGPoint(x: cx, y: cy))
        }
    }

    private func drawPuzzleWrongMarker(in context: inout GraphicsContext, point: BoardPoint, margin: CGFloat, cellSize: CGFloat) {
        let cx = margin + CGFloat(point.x) * cellSize
        let cy = margin + CGFloat(point.y) * cellSize
        let radius = cellSize * 0.46
        let rect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)
        context.stroke(Path(ellipseIn: rect), with: .color(Color.red.opacity(0.92)), lineWidth: 2.4)
    }

    private func drawGuessFeedback(in context: inout GraphicsContext, point: BoardPoint, margin: CGFloat, cellSize: CGFloat) {
        let cx = margin + CGFloat(point.x) * cellSize
        let cy = margin + CGFloat(point.y) * cellSize
        let radius = cellSize * 0.48
        let rect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)
        context.stroke(Path(ellipseIn: rect), with: .color(Color.purple.opacity(0.95)), lineWidth: 2.5)
    }

    private func drawKoMarker(in context: inout GraphicsContext, point: BoardPoint, margin: CGFloat, cellSize: CGFloat) {
        let cx = margin + CGFloat(point.x) * cellSize
        let cy = margin + CGFloat(point.y) * cellSize
        let side = max(10, cellSize * 0.46)
        let rect = CGRect(x: cx - side / 2, y: cy - side / 2, width: side, height: side)
        let rounded = Path(roundedRect: rect, cornerRadius: max(2, side * 0.16))
        context.fill(rounded, with: .color(Color.red.opacity(0.14)))
        context.stroke(rounded, with: .color(Color.red.opacity(0.85)), style: StrokeStyle(lineWidth: 1.6, dash: [3, 2]))
        let label = Text("劫")
            .font(.system(size: max(8, cellSize * 0.30), weight: .bold))
            .foregroundColor(.red.opacity(0.9))
        context.draw(label, at: CGPoint(x: cx, y: cy))
    }

    private func drawHoverPreview(in context: inout GraphicsContext, margin: CGFloat, cellSize: CGFloat) {
        guard viewModel.canInteractOnBoard, let pt = hoveredPoint, viewModel.displayedBoard[pt] == nil else {
            return
        }
        let cx = margin + CGFloat(pt.x) * cellSize
        let cy = margin + CGFloat(pt.y) * cellSize

        #if os(iOS)
        // Edge-to-edge crosshair guide lines while sliding finger so the finger never obscures row/col
        let boardMax = margin * 2 + CGFloat(max(1, viewModel.displayedBoard.size - 1)) * cellSize
        var cross = Path()
        cross.move(to: CGPoint(x: 0, y: cy))
        cross.addLine(to: CGPoint(x: boardMax, y: cy))
        cross.move(to: CGPoint(x: cx, y: 0))
        cross.addLine(to: CGPoint(x: cx, y: boardMax))
        context.stroke(cross, with: .color(.cyan.opacity(0.65)), lineWidth: 1.2)

        if isTouchDragging {
            let gtp = pt.toGTP(boardSize: viewModel.displayedBoard.size)
            let pillX = min(max(cx, 26), boardMax - 26)
            let pillY = cy > cellSize * 2.2 ? (cy - cellSize * 1.45) : (cy + cellSize * 1.45)
            let pillRect = CGRect(x: pillX - 20, y: pillY - 10, width: 40, height: 20)
            context.fill(Path(roundedRect: pillRect, cornerRadius: 6), with: .color(.black.opacity(0.80)))
            context.stroke(Path(roundedRect: pillRect, cornerRadius: 6), with: .color(.cyan.opacity(0.85)), lineWidth: 1)
            let coordText = Text(gtp)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
            context.draw(coordText, at: CGPoint(x: pillX, y: pillY))
        }
        #endif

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

@MainActor
enum BoardSnapshotExporter {
    static func copyBoardImageToClipboard(viewModel: GameViewModel) -> Bool {
        let card = VStack(spacing: 10) {
            GoBoardView(viewModel: viewModel, isInteractive: false)
                .frame(width: 680, height: 680)

            HStack {
                Text("MacGo 围棋")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                Text("·")
                    .foregroundStyle(.secondary)
                Text("\(viewModel.game.boardSize.displayName) · 第 \(viewModel.displayedMoveIndex) 手")
                    .font(.system(size: 14, weight: .medium, design: .monospaced))
                    .foregroundStyle(.secondary)
                if let last = viewModel.displayedLastMoveLabel {
                    Text("· \(last)")
                        .font(.system(size: 14, weight: .medium, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if let eval = viewModel.currentEvaluation {
                    Text(eval.leadDescription)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.accentColor)
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 6)
        }
        .padding(16)
        .frame(width: 712)
        .background(Color(white: 0.96))

        let renderer = ImageRenderer(content: card)
        renderer.scale = 2.0
        #if os(macOS)
        guard let image = renderer.nsImage else { return false }
        NSPasteboard.general.clearContents()
        return NSPasteboard.general.writeObjects([image])
        #else
        guard let image = renderer.uiImage else { return false }
        UIPasteboard.general.image = image
        return true
        #endif
    }
}
