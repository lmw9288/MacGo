import CoreGraphics
import Foundation

public struct BoardQuad: Codable, Equatable, Sendable {
    public var topLeft: CGPoint
    public var topRight: CGPoint
    public var bottomRight: CGPoint
    public var bottomLeft: CGPoint

    public init(topLeft: CGPoint, topRight: CGPoint, bottomRight: CGPoint, bottomLeft: CGPoint) {
        self.topLeft = topLeft
        self.topRight = topRight
        self.bottomRight = bottomRight
        self.bottomLeft = bottomLeft
    }

    public static let defaultCentered = BoardQuad(
        topLeft: CGPoint(x: 0.10, y: 0.16),
        topRight: CGPoint(x: 0.90, y: 0.16),
        bottomRight: CGPoint(x: 0.90, y: 0.84),
        bottomLeft: CGPoint(x: 0.10, y: 0.84)
    )

    public func homography() -> ProjectiveTransform {
        ProjectiveTransform(
            p00: topLeft,
            p10: topRight,
            p11: bottomRight,
            p01: bottomLeft
        )
    }

    public func point(u: Double, v: Double) -> CGPoint {
        homography().map(u: u, v: v)
    }
}

public struct ProjectiveTransform: Sendable {
    private let a: Double, b: Double, c: Double
    private let d: Double, e: Double, f: Double
    private let g: Double, h: Double

    public init(p00: CGPoint, p10: CGPoint, p11: CGPoint, p01: CGPoint) {
        let x0 = Double(p00.x), y0 = Double(p00.y)
        let x1 = Double(p10.x), y1 = Double(p10.y)
        let x2 = Double(p11.x), y2 = Double(p11.y)
        let x3 = Double(p01.x), y3 = Double(p01.y)

        let dx1 = x1 - x2
        let dx2 = x3 - x2
        let dx3 = x0 - x1 + x2 - x3
        let dy1 = y1 - y2
        let dy2 = y3 - y2
        let dy3 = y0 - y1 + y2 - y3

        let denom = dx1 * dy2 - dx2 * dy1
        if abs(denom) < 1e-9 {
            self.g = 0
            self.h = 0
            self.a = x1 - x0
            self.b = x3 - x0
            self.c = x0
            self.d = y1 - y0
            self.e = y3 - y0
            self.f = y0
        } else {
            let gVal = (dx3 * dy2 - dx2 * dy3) / denom
            let hVal = (dx1 * dy3 - dx3 * dy1) / denom
            self.g = gVal
            self.h = hVal
            self.a = x1 - x0 + gVal * x1
            self.b = x3 - x0 + hVal * x3
            self.c = x0
            self.d = y1 - y0 + gVal * y1
            self.e = y3 - y0 + hVal * y3
            self.f = y0
        }
    }

    public func map(u: Double, v: Double) -> CGPoint {
        let w = g * u + h * v + 1.0
        guard abs(w) > 1e-9 else { return CGPoint(x: c, y: f) }
        let x = (a * u + b * v + c) / w
        let y = (d * u + e * v + f) / w
        return CGPoint(x: x, y: y)
    }
}

public enum BoardPhotoRecognizer {
    private struct PixelBuffer {
        let width: Int
        let height: Int
        let bytes: [UInt8]

        func rgb(x: Int, y: Int) -> (r: Double, g: Double, b: Double) {
            let cx = max(0, min(width - 1, x))
            let cy = max(0, min(height - 1, y))
            let idx = (cy * width + cx) * 4
            return (
                Double(bytes[idx]) / 255.0,
                Double(bytes[idx + 1]) / 255.0,
                Double(bytes[idx + 2]) / 255.0
            )
        }

        func lum(x: Int, y: Int) -> Double {
            let (r, g, b) = rgb(x: x, y: y)
            return 0.299 * r + 0.587 * g + 0.114 * b
        }
    }

    public static func autoDetectAndRecognize(
        cgImage: CGImage,
        preferredBoardSize: BoardSize? = nil
    ) -> (quad: BoardQuad, boardSize: BoardSize, board: GoBoard) {
        guard let cb = makePixelBuffer(from: cgImage, maxDimension: 480),
              let fullBuffer = makePixelBuffer(from: cgImage, maxDimension: 900)
        else {
            let fallbackSize = preferredBoardSize ?? .standard
            return (.defaultCentered, fallbackSize, GoBoard(size: fallbackSize.rawValue))
        }

        var grayCB = [Double](repeating: 0.5, count: cb.width * cb.height)
        for y in 0..<cb.height {
            for x in 0..<cb.width {
                grayCB[y * cb.width + x] = cb.lum(x: x, y: y)
            }
        }

        var ridgeH = [Double](repeating: 0, count: cb.width * cb.height)
        var ridgeV = [Double](repeating: 0, count: cb.width * cb.height)
        for y in 4..<(cb.height - 4) {
            for x in 4..<(cb.width - 4) {
                let c = grayCB[y * cb.width + x]
                let lx0 = grayCB[y * cb.width + (x - 2)]
                let lx1 = grayCB[y * cb.width + (x + 2)]
                let lx0Near = grayCB[y * cb.width + (x - 1)]
                let lx1Near = grayCB[y * cb.width + (x + 1)]
                let lx0Far = grayCB[y * cb.width + (x - 3)]
                let lx1Far = grayCB[y * cb.width + (x + 3)]
                let rh = min(lx0 - c, lx1 - c)
                if rh > 0.025 && min(lx0Far, lx1Far) > 0.26 && max(lx0Near, lx1Near) > 0.24 {
                    let cL = cb.rgb(x: x - 3, y: y)
                    let cR = cb.rgb(x: x + 3, y: y)
                    let sideColorDiff = abs(cL.r - cR.r) + abs(cL.g - cR.g) + abs(cL.b - cR.b)
                    let balancePenalty = sideColorDiff > 0.22 ? 0.12 : (abs(lx0 - lx1) > 0.20 ? 0.35 : 1.0)
                    ridgeH[y * cb.width + x] = min(0.18, rh) * balancePenalty
                }
                let ly0 = grayCB[(y - 2) * cb.width + x]
                let ly1 = grayCB[(y + 2) * cb.width + x]
                let ly0Near = grayCB[(y - 1) * cb.width + x]
                let ly1Near = grayCB[(y + 1) * cb.width + x]
                let ly0Far = grayCB[(y - 3) * cb.width + x]
                let ly1Far = grayCB[(y + 3) * cb.width + x]
                let rv = min(ly0 - c, ly1 - c)
                if rv > 0.025 && min(ly0Far, ly1Far) > 0.26 && max(ly0Near, ly1Near) > 0.24 {
                    let cT = cb.rgb(x: x, y: y - 3)
                    let cB = cb.rgb(x: x, y: y + 3)
                    let sideColorDiff = abs(cT.r - cB.r) + abs(cT.g - cB.g) + abs(cT.b - cB.b)
                    let balancePenalty = sideColorDiff > 0.22 ? 0.12 : (abs(ly0 - ly1) > 0.20 ? 0.35 : 1.0)
                    ridgeV[y * cb.width + x] = min(0.18, rv) * balancePenalty
                }
            }
        }

        let (bx0, bx1, by0, by1) = detectCoarseBBox(cb: cb, grayCB: grayCB, ridgeH: ridgeH, ridgeV: ridgeV)
        let woodCore = detectWoodCoreBBox(cb: cb, grayCB: grayCB)
        let effX0 = woodCore.map { max(bx0, $0.x0) } ?? bx0
        let effX1 = woodCore.map { min(bx1, $0.x1) } ?? bx1
        let effY0 = woodCore.map { max(by0, $0.y0) } ?? by0
        let effY1 = woodCore.map { min(by1, $0.y1) } ?? by1
        let useEff = (effX1 - effX0) > cb.width / 4 && (effY1 - effY0) > cb.height / 4
        let fitX0 = useEff ? effX0 : bx0
        let fitX1 = useEff ? effX1 : bx1
        let fitY0 = useEff ? effY0 : by0
        let fitY1 = useEff ? effY1 : by1

        func makeColProfile(yStart: Int, yEnd: Int) -> [Double] {
            var prof = [Double](repeating: 0, count: fitX1 - fitX0 + 1)
            guard yEnd >= yStart else { return prof }
            for y in yStart...yEnd {
                let rowOff = y * cb.width
                for x in fitX0...fitX1 {
                    prof[x - fitX0] += ridgeH[rowOff + x]
                }
            }
            return prof
        }

        func makeRowProfile(xStart: Int, xEnd: Int) -> [Double] {
            var prof = [Double](repeating: 0, count: fitY1 - fitY0 + 1)
            guard xEnd >= xStart else { return prof }
            for y in fitY0...fitY1 {
                let rowOff = y * cb.width
                for x in xStart...xEnd {
                    prof[y - fitY0] += ridgeV[rowOff + x]
                }
            }
            return prof
        }

        let bw = max(1, fitX1 - fitX0)
        let bh = max(1, fitY1 - fitY0)
        let colProfFull = makeColProfile(yStart: fitY0 + Int(Double(bh) * 0.10), yEnd: fitY0 + Int(Double(bh) * 0.90))
        let colProfTop = makeColProfile(yStart: fitY0 + Int(Double(bh) * 0.14), yEnd: fitY0 + Int(Double(bh) * 0.46))
        let colProfBot = makeColProfile(yStart: fitY0 + Int(Double(bh) * 0.54), yEnd: fitY0 + Int(Double(bh) * 0.86))

        let rowProfFull = makeRowProfile(xStart: fitX0 + Int(Double(bw) * 0.10), xEnd: fitX0 + Int(Double(bw) * 0.90))
        let rowProfLeft = makeRowProfile(xStart: fitX0 + Int(Double(bw) * 0.14), xEnd: fitX0 + Int(Double(bw) * 0.46))
        let rowProfRight = makeRowProfile(xStart: fitX0 + Int(Double(bw) * 0.54), xEnd: fitX0 + Int(Double(bw) * 0.86))

        let sizesToTest = preferredBoardSize.map { [$0] } ?? BoardSize.allCases
        var bestSize: BoardSize = preferredBoardSize ?? .standard
        var bestJointScore = -Double.infinity
        var bestPixelQuad = BoardQuad.defaultCentered

        for candidate in sizesToTest {
            let n = candidate.rawValue
            let fullX = fit1DGrid(colProfFull, lineCount: n)
            let topX = fit1DGrid(colProfTop, lineCount: n)
            let botX = fit1DGrid(colProfBot, lineCount: n)

            let fullY = fit1DGrid(rowProfFull, lineCount: n)
            let leftY = fit1DGrid(rowProfLeft, lineCount: n)
            let rightY = fit1DGrid(rowProfRight, lineCount: n)

            let useStripX = abs((topX.end - topX.start) - (botX.end - botX.start)) < max(10, bw / 8)
                && abs(((topX.start + topX.end) / 2) - ((botX.start + botX.end) / 2)) < max(8, bw / 14)
            let xTL0 = Double(fitX0 + (useStripX ? topX.start : fullX.start))
            let xTR0 = Double(fitX0 + (useStripX ? topX.end : fullX.end))
            let xBL0 = Double(fitX0 + (useStripX ? botX.start : fullX.start))
            let xBR0 = Double(fitX0 + (useStripX ? botX.end : fullX.end))

            let useStripY = abs((leftY.end - leftY.start) - (rightY.end - rightY.start)) < max(10, bh / 8)
                && abs(((leftY.start + leftY.end) / 2) - ((rightY.start + rightY.end) / 2)) < max(8, bh / 14)
            let yTL0 = Double(fitY0 + (useStripY ? leftY.start : fullY.start))
            let yBL0 = Double(fitY0 + (useStripY ? leftY.end : fullY.end))
            let yTR0 = Double(fitY0 + (useStripY ? rightY.start : fullY.start))
            let yBR0 = Double(fitY0 + (useStripY ? rightY.end : fullY.end))

            let initialPixelQuad = BoardQuad(
                topLeft: CGPoint(x: xTL0, y: yTL0),
                topRight: CGPoint(x: xTR0, y: yTR0),
                bottomRight: CGPoint(x: xBR0, y: yBR0),
                bottomLeft: CGPoint(x: xBL0, y: yBL0)
            )

            var (refinedPixelQuad, score) = refineQuadJointly(
                initial: initialPixelQuad,
                boardSize: n,
                width: cb.width,
                height: cb.height,
                boardWidth: Double(bw),
                boardHeight: Double(bh),
                ridgeH: ridgeH,
                ridgeV: ridgeV
            )

            // Also try a board-bbox-inset seed so foreshortened or slightly tilted grids
            // whose 1D strip projections missed an outer line still refine cleanly.
            let insetY = Double(bh) * 0.07
            let insetX = Double(bw) * 0.07
            let altSeed = BoardQuad(
                topLeft: CGPoint(x: Double(fitX0) + insetX, y: Double(fitY0) + insetY),
                topRight: CGPoint(x: Double(fitX1) - insetX, y: Double(fitY0) + insetY),
                bottomRight: CGPoint(x: Double(fitX1) - insetX, y: Double(fitY1) - insetY),
                bottomLeft: CGPoint(x: Double(fitX0) + insetX, y: Double(fitY1) - insetY)
            )
            let (altRefined, altScore) = refineQuadJointly(
                initial: altSeed,
                boardSize: n,
                width: cb.width,
                height: cb.height,
                boardWidth: Double(bw),
                boardHeight: Double(bh),
                ridgeH: ridgeH,
                ridgeV: ridgeV
            )
            if altScore > score {
                score = altScore
                refinedPixelQuad = altRefined
            }

            if let wc = woodCore {
                let wcW = Double(max(1, wc.x1 - wc.x0))
                let wcH = Double(max(1, wc.y1 - wc.y0))
                let wcSeed = BoardQuad(
                    topLeft: CGPoint(x: Double(wc.x0) + wcW * 0.06, y: Double(wc.y0) + wcH * 0.06),
                    topRight: CGPoint(x: Double(wc.x1) - wcW * 0.06, y: Double(wc.y0) + wcH * 0.06),
                    bottomRight: CGPoint(x: Double(wc.x1) - wcW * 0.06, y: Double(wc.y1) - wcH * 0.06),
                    bottomLeft: CGPoint(x: Double(wc.x0) + wcW * 0.06, y: Double(wc.y1) - wcH * 0.06)
                )
                let (wcRefined, wcScore) = refineQuadJointly(
                    initial: wcSeed,
                    boardSize: n,
                    width: cb.width,
                    height: cb.height,
                    boardWidth: wcW,
                    boardHeight: wcH,
                    ridgeH: ridgeH,
                    ridgeV: ridgeV
                )
                if wcScore > score {
                    score = wcScore
                    refinedPixelQuad = wcRefined
                }
            }

            if let wc = woodCore {
                let minX = Double(wc.x0) + 1.0
                let maxX = Double(wc.x1) - 1.0
                let minY = Double(wc.y0) + 1.0
                let maxY = Double(wc.y1) - 1.0
                func clampToWood(_ pt: CGPoint) -> CGPoint {
                    CGPoint(
                        x: max(minX, min(maxX, pt.x)),
                        y: max(minY, min(maxY, pt.y))
                    )
                }
                refinedPixelQuad = BoardQuad(
                    topLeft: clampToWood(refinedPixelQuad.topLeft),
                    topRight: clampToWood(refinedPixelQuad.topRight),
                    bottomRight: clampToWood(refinedPixelQuad.bottomRight),
                    bottomLeft: clampToWood(refinedPixelQuad.bottomLeft)
                )
            }

            let spanW = max(refinedPixelQuad.topRight.x - refinedPixelQuad.topLeft.x, refinedPixelQuad.bottomRight.x - refinedPixelQuad.bottomLeft.x)
            let spanH = max(refinedPixelQuad.bottomLeft.y - refinedPixelQuad.topLeft.y, refinedPixelQuad.bottomRight.y - refinedPixelQuad.topRight.y)
            let sizeCovX = min(1.0, Double(spanW) / max(1.0, Double(bw) * 0.68))
            let sizeCovY = min(1.0, Double(spanH) / max(1.0, Double(bh) * 0.68))
            let sizeScore = score * pow(sizeCovX * sizeCovY, 1.5)

            if sizeScore > bestJointScore {
                bestJointScore = sizeScore
                bestSize = candidate
                bestPixelQuad = refinedPixelQuad
            }
        }

        func norm(_ pt: CGPoint) -> CGPoint {
            CGPoint(
                x: max(0.01, min(0.99, pt.x / Double(cb.width))),
                y: max(0.01, min(0.99, pt.y / Double(cb.height)))
            )
        }

        let refinedQuad = BoardQuad(
            topLeft: norm(bestPixelQuad.topLeft),
            topRight: norm(bestPixelQuad.topRight),
            bottomRight: norm(bestPixelQuad.bottomRight),
            bottomLeft: norm(bestPixelQuad.bottomLeft)
        )

        let board = recognize(buffer: fullBuffer, quad: refinedQuad, boardSize: bestSize)
        return (refinedQuad, bestSize, board)
    }

    public static func recognize(cgImage: CGImage, quad: BoardQuad, boardSize: BoardSize) -> GoBoard {
        guard let buffer = makePixelBuffer(from: cgImage, maxDimension: 900) else {
            return GoBoard(size: boardSize.rawValue)
        }
        return recognize(buffer: buffer, quad: quad, boardSize: boardSize)
    }

    // MARK: - Stage 1: Morphological Coarse Board Detection

    private static func detectCoarseBBox(
        cb: PixelBuffer,
        grayCB: [Double],
        ridgeH: [Double],
        ridgeV: [Double]
    ) -> (x0: Int, x1: Int, y0: Int, y1: Int) {
        let cell = 10
        let gw = cb.width / cell
        let gh = cb.height / cell
        guard gw > 4, gh > 4 else { return (0, cb.width - 1, 0, cb.height - 1) }

        var mask = [Bool](repeating: false, count: gw * gh)
        for gy in 0..<gh {
            for gx in 0..<gw {
                var rV = 0, rH = 0, darkS = 0, whiteS = 0, warmW = 0
                let x0 = gx * cell
                let y0 = gy * cell
                for y in (y0 + 1)..<min(cb.height - 2, y0 + cell - 1) {
                    for x in (x0 + 1)..<min(cb.width - 2, x0 + cell - 1) {
                        let (r, g, b) = cb.rgb(x: x, y: y)
                        let l = grayCB[y * cb.width + x]
                        let ch = max(r, max(g, b)) - min(r, min(g, b))
                        if ridgeV[y * cb.width + x] > 0.035 { rV += 1 }
                        if ridgeH[y * cb.width + x] > 0.035 { rH += 1 }
                        if (r - b) > 0.20 && r > g && g > b && l > 0.25 { warmW += 1 }
                        if l < 0.20 && ch < 0.14 { darkS += 1 }
                        if l > 0.80 && ch < 0.12 { whiteS += 1 }
                    }
                }
                let area = Double((cell - 2) * (cell - 2))
                mask[gy * gw + gx] = (rV >= 2 && rH >= 2)
                    || (Double(warmW) > area * 0.40)
                    || (Double(darkS + whiteS) > area * 0.35 && (rV + rH) >= 1)
            }
        }

        var closed = mask
        for gy in 1..<(gh - 1) {
            for gx in 1..<(gw - 1) where !mask[gy * gw + gx] {
                var n = 0
                for dy in -1...1 {
                    for dx in -1...1 where mask[(gy + dy) * gw + (gx + dx)] { n += 1 }
                }
                if n >= 5 { closed[gy * gw + gx] = true }
            }
        }

        var eroded = [Bool](repeating: false, count: gw * gh)
        for gy in 1..<(gh - 1) {
            for gx in 1..<(gw - 1) where closed[gy * gw + gx] {
                var n = 0
                for dy in -1...1 {
                    for dx in -1...1 where closed[(gy + dy) * gw + (gx + dx)] { n += 1 }
                }
                if n >= 7 { eroded[gy * gw + gx] = true }
            }
        }

        var opened = eroded
        for gy in 1..<(gh - 1) {
            for gx in 1..<(gw - 1) where !eroded[gy * gw + gx] {
                var n = 0
                for dy in -1...1 {
                    for dx in -1...1 where eroded[(gy + dy) * gw + (gx + dx)] { n += 1 }
                }
                if n >= 1 { opened[gy * gw + gx] = true }
            }
        }

        var visited = [Bool](repeating: false, count: gw * gh)
        var bestComp: [(Int, Int)] = []
        for y in 0..<gh {
            for x in 0..<gw where opened[y * gw + x] && !visited[y * gw + x] {
                var comp: [(Int, Int)] = []
                var queue = [(x, y)]
                visited[y * gw + x] = true
                while !queue.isEmpty {
                    let (cx, cy) = queue.removeLast()
                    comp.append((cx, cy))
                    for (dx, dy) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
                        let nx = cx + dx, ny = cy + dy
                        if nx >= 0 && nx < gw && ny >= 0 && ny < gh
                            && opened[ny * gw + nx] && !visited[ny * gw + nx] {
                            visited[ny * gw + nx] = true
                            queue.append((nx, ny))
                        }
                    }
                }
                if comp.count > bestComp.count {
                    bestComp = comp
                }
            }
        }

        guard bestComp.count >= 16 else {
            return (0, cb.width - 1, 0, cb.height - 1)
        }

        let pad = 1
        let minBX = max(0, (bestComp.map(\.0).min() ?? 0) - pad)
        let maxBX = min(gw - 1, (bestComp.map(\.0).max() ?? gw - 1) + pad)
        let minBY = max(0, (bestComp.map(\.1).min() ?? 0) - pad)
        let maxBY = min(gh - 1, (bestComp.map(\.1).max() ?? gh - 1) + pad)

        let bx0 = minBX * cell
        let bx1 = min(cb.width - 1, (maxBX + 1) * cell)
        let by0 = minBY * cell
        let by1 = min(cb.height - 1, (maxBY + 1) * cell)
        return (bx0, bx1, by0, by1)
    }

    private static func detectWoodCoreBBox(
        cb: PixelBuffer,
        grayCB: [Double]
    ) -> (x0: Int, x1: Int, y0: Int, y1: Int)? {
        let cell = 10
        let gw = cb.width / cell
        let gh = cb.height / cell
        guard gw > 4, gh > 4 else { return nil }

        var mask = [Bool](repeating: false, count: gw * gh)
        for gy in 0..<gh {
            for gx in 0..<gw {
                var warmOrStone = 0
                let x0 = gx * cell
                let y0 = gy * cell
                for y in (y0 + 1)..<min(cb.height - 2, y0 + cell - 1) {
                    for x in (x0 + 1)..<min(cb.width - 2, x0 + cell - 1) {
                        let (r, g, b) = cb.rgb(x: x, y: y)
                        let l = grayCB[y * cb.width + x]
                        let ch = max(r, max(g, b)) - min(r, min(g, b))
                        // Yellow/tan Go board wood (excludes grey/white sheets and red/blue covers)
                        let isWood = (r - b) > 0.14 && (g - b) > 0.08 && r > g && (r - g) < 0.22 && l > 0.32 && l < 0.88
                        let isDarkStone = l < 0.16 && ch < 0.12
                        if isWood || isDarkStone {
                            warmOrStone += 1
                        }
                    }
                }
                let area = Double((cell - 2) * (cell - 2))
                mask[gy * gw + gx] = Double(warmOrStone) > area * 0.45
            }
        }

        // Erode slightly so thin background edges don't bridge into the board, then keep largest component
        var eroded = [Bool](repeating: false, count: gw * gh)
        for gy in 1..<(gh - 1) {
            for gx in 1..<(gw - 1) where mask[gy * gw + gx] {
                var n = 0
                for dy in -1...1 {
                    for dx in -1...1 where mask[(gy + dy) * gw + (gx + dx)] { n += 1 }
                }
                if n >= 6 { eroded[gy * gw + gx] = true }
            }
        }

        var visited = [Bool](repeating: false, count: gw * gh)
        var bestComp: [(Int, Int)] = []
        for y in 0..<gh {
            for x in 0..<gw where eroded[y * gw + x] && !visited[y * gw + x] {
                var comp: [(Int, Int)] = []
                var queue = [(x, y)]
                visited[y * gw + x] = true
                while !queue.isEmpty {
                    let (cx, cy) = queue.removeLast()
                    comp.append((cx, cy))
                    for (dx, dy) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
                        let nx = cx + dx, ny = cy + dy
                        if nx >= 0 && nx < gw && ny >= 0 && ny < gh
                            && eroded[ny * gw + nx] && !visited[ny * gw + nx] {
                            visited[ny * gw + nx] = true
                            queue.append((nx, ny))
                        }
                    }
                }
                if comp.count > bestComp.count {
                    bestComp = comp
                }
            }
        }

        guard bestComp.count >= 25 else { return nil }
        let minBX = max(0, (bestComp.map(\.0).min() ?? 0) - 1)
        let maxBX = min(gw - 1, (bestComp.map(\.0).max() ?? gw - 1) + 1)
        let minBY = max(0, (bestComp.map(\.1).min() ?? 0) - 1)
        let maxBY = min(gh - 1, (bestComp.map(\.1).max() ?? gh - 1) + 1)
        return (minBX * cell, min(cb.width - 1, (maxBX + 1) * cell), minBY * cell, min(cb.height - 1, (maxBY + 1) * cell))
    }

    // MARK: - Stage 2 & 3: Grid Fitting & Joint Perspective Refinement

    private static func fit1DGrid(_ prof: [Double], lineCount: Int) -> (start: Int, end: Int, score: Double) {
        let m = prof.count
        guard m > 20, lineCount > 1 else { return (0, max(1, m - 1), 0.0) }

        var bs = 0, be = m - 1, best = -Double.infinity
        let maxM = Int(Double(m) * 0.24)
        for s in 2...max(3, maxM) {
            for e in (m - max(3, maxM))..<(m - 2) {
                let span = Double(e - s)
                guard span > Double(m) * 0.50 else { continue }
                let step = span / Double(lineCount - 1)
                guard step >= 4.0 else { continue }
                var sumLine = 0.0, sumMid = 0.0, p0 = 0.0, pLast = 0.0
                for k in 0..<lineCount {
                    let pos = Int((Double(s) + Double(k) * step).rounded())
                    let v = max(prof[pos], 0.72 * max(prof[pos - 1], prof[pos + 1]))
                    if k == 0 { p0 = v }
                    if k == lineCount - 1 { pLast = v }
                    sumLine += v
                    if k + 1 < lineCount {
                        let mid = Int((Double(s) + (Double(k) + 0.5) * step).rounded())
                        sumMid += prof[mid]
                    }
                }
                let meanLine = sumLine / Double(lineCount)
                let meanMid = sumMid / Double(lineCount - 1)
                let contrast = (meanLine - 0.72 * meanMid) + (min(p0, pLast) * 1.1) / Double(lineCount)
                if contrast > best {
                    best = contrast
                    bs = s
                    be = e
                }
            }
        }
        return (bs, be, best)
    }

    private static func refineQuadJointly(
        initial: BoardQuad,
        boardSize n: Int,
        width: Int,
        height: Int,
        boardWidth: Double,
        boardHeight: Double,
        ridgeH: [Double],
        ridgeV: [Double]
    ) -> (quad: BoardQuad, score: Double) {
        let sampleCount = 16

        func lineScore(p0: CGPoint, p1: CGPoint, grid: [Double], isHorizontal: Bool) -> Double {
            var total = 0.0
            for i in 0..<sampleCount {
                let t = 0.06 + (0.88 * Double(i)) / Double(sampleCount - 1)
                let x = Int((Double(p0.x) + t * Double(p1.x - p0.x)).rounded())
                let y = Int((Double(p0.y) + t * Double(p1.y - p0.y)).rounded())
                guard x >= 1, x < width - 1, y >= 1, y < height - 1 else { continue }
                let idx = y * width + x
                if isHorizontal {
                    total += max(grid[idx], 0.5 * max(grid[idx - width], grid[idx + width]))
                } else {
                    total += max(grid[idx], 0.5 * max(grid[idx - 1], grid[idx + 1]))
                }
            }
            return total / Double(sampleCount)
        }

        func evaluate(_ q: BoardQuad) -> Double {
            let transform = ProjectiveTransform(p00: q.topLeft, p10: q.topRight, p11: q.bottomRight, p01: q.bottomLeft)
            var hLineSum = 0.0, hMidSum = 0.0
            var vLineSum = 0.0, vMidSum = 0.0
            var hHits = 0, vHits = 0
            var hValues = [Double]()
            var vValues = [Double]()
            hValues.reserveCapacity(n)
            vValues.reserveCapacity(n)

            for k in 0..<n {
                let t = n > 1 ? Double(k) / Double(n - 1) : 0.5
                let hp0 = transform.map(u: 0, v: t)
                let hp1 = transform.map(u: 1, v: t)
                let hs = lineScore(p0: hp0, p1: hp1, grid: ridgeV, isHorizontal: true)
                hLineSum += hs
                hValues.append(hs)

                let vp0 = transform.map(u: t, v: 0)
                let vp1 = transform.map(u: t, v: 1)
                let vs = lineScore(p0: vp0, p1: vp1, grid: ridgeH, isHorizontal: false)
                vLineSum += vs
                vValues.append(vs)

                if k + 1 < n {
                    let tm = (Double(k) + 0.5) / Double(n - 1)
                    let hm0 = transform.map(u: 0, v: tm)
                    let hm1 = transform.map(u: 1, v: tm)
                    hMidSum += lineScore(p0: hm0, p1: hm1, grid: ridgeV, isHorizontal: true)

                    let vm0 = transform.map(u: tm, v: 0)
                    let vm1 = transform.map(u: tm, v: 1)
                    vMidSum += lineScore(p0: vm0, p1: vm1, grid: ridgeH, isHorizontal: false)
                }
            }

            let hMean = hLineSum / Double(n)
            let vMean = vLineSum / Double(n)
            let hMidMean = hMidSum / Double(max(1, n - 1))
            let vMidMean = vMidSum / Double(max(1, n - 1))

            for hs in hValues where hs > max(0.015, hMean * 0.45) { hHits += 1 }
            for vs in vValues where vs > max(0.015, vMean * 0.45) { vHits += 1 }
            let hitRatio = Double(hHits + vHits) / Double(2 * n)

            let stepT = n > 1 ? 1.0 / Double(n - 1) : 0.1
            let outTop = lineScore(p0: transform.map(u: 0, v: -stepT), p1: transform.map(u: 1, v: -stepT), grid: ridgeV, isHorizontal: true)
            let outBot = lineScore(p0: transform.map(u: 0, v: 1.0 + stepT), p1: transform.map(u: 1, v: 1.0 + stepT), grid: ridgeV, isHorizontal: true)
            let outLeft = lineScore(p0: transform.map(u: -stepT, v: 0), p1: transform.map(u: -stepT, v: 1), grid: ridgeH, isHorizontal: false)
            let outRight = lineScore(p0: transform.map(u: 1.0 + stepT, v: 0), p1: transform.map(u: 1.0 + stepT, v: 1), grid: ridgeH, isHorizontal: false)
            let outsideLinePenalty = 0.55 * (max(0.0, outTop - hMidMean) + max(0.0, outBot - hMidMean) + max(0.0, outLeft - vMidMean) + max(0.0, outRight - vMidMean))

            let edgeMinH = min(hValues.first ?? 0, hValues.last ?? 0)
            let edgeMinV = min(vValues.first ?? 0, vValues.last ?? 0)

            let contrast = (hMean - 0.72 * hMidMean) + (vMean - 0.72 * vMidMean)
            let spanW = max(q.topRight.x - q.topLeft.x, q.bottomRight.x - q.bottomLeft.x)
            let spanH = max(q.bottomLeft.y - q.topLeft.y, q.bottomRight.y - q.topRight.y)
            let covX = min(1.0, Double(spanW) / max(1.0, boardWidth * 0.78))
            let covY = min(1.0, Double(spanH) / max(1.0, boardHeight * 0.78))
            let covFactor = 0.84 + 0.16 * covX * covY

            // Geometric regularizer: real Go boards are near-square and opposite edges stay parallel
            // under normal handheld perspective.
            let topLen = max(1.0, Double(hypot(q.topRight.x - q.topLeft.x, q.topRight.y - q.topLeft.y)))
            let botLen = max(1.0, Double(hypot(q.bottomRight.x - q.bottomLeft.x, q.bottomRight.y - q.bottomLeft.y)))
            let leftLen = max(1.0, Double(hypot(q.bottomLeft.x - q.topLeft.x, q.bottomLeft.y - q.topLeft.y)))
            let rightLen = max(1.0, Double(hypot(q.bottomRight.x - q.topRight.x, q.bottomRight.y - q.topRight.y)))
            let avgW = 0.5 * (topLen + botLen)
            let avgH = 0.5 * (leftLen + rightLen)
            let aspect = max(avgW / avgH, avgH / avgW)
            let aspectPenalty = aspect > 1.24 ? 1.0 / (1.0 + 3.0 * (aspect - 1.24)) : 1.0

            let horizSkew = abs(Double(q.topRight.y - q.topLeft.y) - Double(q.bottomRight.y - q.bottomLeft.y)) / avgW
            let vertSkew = abs(Double(q.bottomLeft.x - q.topLeft.x) - Double(q.bottomRight.x - q.topRight.x)) / avgH
            let skewExcess = max(0.0, horizSkew - 0.06) + max(0.0, vertSkew - 0.06)
            let skewPenalty = 1.0 / (1.0 + 10.0 * skewExcess)

            let rawScore = contrast + 0.025 * hitRatio + 0.08 * (edgeMinH + edgeMinV) - outsideLinePenalty
            return max(0.0, rawScore) * covFactor * aspectPenalty * skewPenalty
        }

        var current = initial
        var bestScore = evaluate(current)

        func runCoordinatePass(steps: [Double]) {
            for step in steps {
                var improved = true
                var passes = 0
                while improved && passes < 6 {
                    improved = false
                    passes += 1
                    for cornerIdx in 0..<4 {
                        for axis in 0..<2 {
                            for dir in [-step, step] {
                                var trial = current
                                switch (cornerIdx, axis) {
                                case (0, 0): trial.topLeft.x += dir
                                case (0, 1): trial.topLeft.y += dir
                                case (1, 0): trial.topRight.x += dir
                                case (1, 1): trial.topRight.y += dir
                                case (2, 0): trial.bottomRight.x += dir
                                case (2, 1): trial.bottomRight.y += dir
                                case (3, 0): trial.bottomLeft.x += dir
                                default: trial.bottomLeft.y += dir
                                }
                                let topSpan = trial.topRight.x - trial.topLeft.x
                                let botSpan = trial.bottomRight.x - trial.bottomLeft.x
                                let leftSpan = trial.bottomLeft.y - trial.topLeft.y
                                let rightSpan = trial.bottomRight.y - trial.topRight.y
                                guard topSpan > 40, botSpan > 40, leftSpan > 40, rightSpan > 40 else { continue }

                                let sc = evaluate(trial)
                                if sc > bestScore {
                                    bestScore = sc
                                    current = trial
                                    improved = true
                                }
                            }
                        }
                    }
                }
            }
        }

        // First fit coarse perspective corners, then test whole-grid / outer-edge cell shifts
        // so foreshortened outer rows snap cleanly, then finish with sub-pixel fine alignment.
        runCoordinatePass(steps: [12.0, 5.0])

        for _ in 0..<2 {
            var edgeChanged = false
            for factor in [1.0, 0.5] {
                for axis in 0..<2 {
                    let curH = max(40.0, hypot(current.bottomLeft.x - current.topLeft.x, current.bottomLeft.y - current.topLeft.y))
                    let curW = max(40.0, hypot(current.topRight.x - current.topLeft.x, current.topRight.y - current.topLeft.y))
                    let delta = ((axis == 0 ? curW : curH) / Double(max(1, n - 1))) * factor
                    for dir in [-delta, delta] {
                        var trial = current
                        if axis == 0 {
                            trial.topLeft.x += dir; trial.topRight.x += dir
                            trial.bottomRight.x += dir; trial.bottomLeft.x += dir
                        } else {
                            trial.topLeft.y += dir; trial.topRight.y += dir
                            trial.bottomRight.y += dir; trial.bottomLeft.y += dir
                        }
                        let sc = evaluate(trial)
                        if sc > bestScore {
                            bestScore = sc
                            current = trial
                            edgeChanged = true
                        }
                    }
                }
            }
            for factor in [1.25, 1.0, 0.75, 0.5] {
                for edgeIdx in 0..<4 {
                    let curH = max(40.0, hypot(current.bottomLeft.x - current.topLeft.x, current.bottomLeft.y - current.topLeft.y))
                    let curW = max(40.0, hypot(current.topRight.x - current.topLeft.x, current.topRight.y - current.topLeft.y))
                    let curCell = (edgeIdx < 2 ? curH : curW) / Double(max(1, n - 1))
                    let delta = curCell * factor
                    for dir in [-delta, delta] {
                        for oppFactor in [0.0, 0.4] {
                            var trial = current
                            let oppDelta = dir * oppFactor
                            switch edgeIdx {
                            case 0:
                                trial.topLeft.y += dir; trial.topRight.y += dir
                                trial.bottomLeft.y += oppDelta; trial.bottomRight.y += oppDelta
                            case 1:
                                trial.bottomLeft.y += dir; trial.bottomRight.y += dir
                                trial.topLeft.y += oppDelta; trial.topRight.y += oppDelta
                            case 2:
                                trial.topLeft.x += dir; trial.bottomLeft.x += dir
                                trial.topRight.x += oppDelta; trial.bottomRight.x += oppDelta
                            default:
                                trial.topRight.x += dir; trial.bottomRight.x += dir
                                trial.topLeft.x += oppDelta; trial.bottomLeft.x += oppDelta
                            }
                            let topSpan = trial.topRight.x - trial.topLeft.x
                            let botSpan = trial.bottomRight.x - trial.bottomLeft.x
                            let leftSpan = trial.bottomLeft.y - trial.topLeft.y
                            let rightSpan = trial.bottomRight.y - trial.topRight.y
                            guard topSpan > 40, botSpan > 40, leftSpan > 40, rightSpan > 40 else { continue }
                            let sc = evaluate(trial)
                            if sc > bestScore {
                                bestScore = sc
                                current = trial
                                edgeChanged = true
                            }
                        }
                    }
                }
            }
            if !edgeChanged { break }
        }

        runCoordinatePass(steps: [5.0, 2.0, 1.0])

        return (current, bestScore)
    }

    // MARK: - Stage 4: Stone Classification

    private static func recognize(buffer: PixelBuffer, quad: BoardQuad, boardSize: BoardSize) -> GoBoard {
        var board = GoBoard(size: boardSize.rawValue)
        let n = boardSize.rawValue
        let transform = quad.homography()
        let approxWidth = hypot(
            (quad.topRight.x - quad.topLeft.x) * Double(buffer.width),
            (quad.topRight.y - quad.topLeft.y) * Double(buffer.height)
        )
        let sampleRadius = max(3, min(14, Int(approxWidth / Double(max(1, n - 1)) * 0.22)))

        struct IntersectionStats {
            let r50: Double
            let g50: Double
            let b50: Double
            let lum10: Double
            let lum25: Double
            let lum50: Double
            let lum75: Double
            let chroma50: Double
            let warmth50: Double
        }

        var gridStats = [IntersectionStats]()
        gridStats.reserveCapacity(n * n)

        for row in 0..<n {
            let v = n > 1 ? Double(row) / Double(n - 1) : 0.5
            for col in 0..<n {
                let u = n > 1 ? Double(col) / Double(n - 1) : 0.5
                let pt = transform.map(u: u, v: v)
                let cx = Int((pt.x * Double(buffer.width)).rounded())
                let cy = Int((pt.y * Double(buffer.height)).rounded())

                var rs: [Double] = [], gs: [Double] = [], bs: [Double] = []
                var lums: [Double] = [], chromas: [Double] = [], warmths: [Double] = []
                let cap = (sampleRadius * 2 + 1) * (sampleRadius * 2 + 1)
                rs.reserveCapacity(cap); gs.reserveCapacity(cap); bs.reserveCapacity(cap)
                lums.reserveCapacity(cap); chromas.reserveCapacity(cap); warmths.reserveCapacity(cap)

                for dy in -sampleRadius...sampleRadius {
                    for dx in -sampleRadius...sampleRadius where dx * dx + dy * dy <= sampleRadius * sampleRadius {
                        let (r, g, b) = buffer.rgb(x: cx + dx, y: cy + dy)
                        let lum = 0.299 * r + 0.587 * g + 0.114 * b
                        let chroma = max(r, max(g, b)) - min(r, min(g, b))
                        rs.append(r); gs.append(g); bs.append(b)
                        lums.append(lum); chromas.append(chroma); warmths.append(r - b)
                    }
                }

                rs.sort(); gs.sort(); bs.sort()
                lums.sort(); chromas.sort(); warmths.sort()
                let cCount = lums.count
                let mid = cCount / 2
                let stats = IntersectionStats(
                    r50: cCount > 0 ? rs[mid] : 0.5,
                    g50: cCount > 0 ? gs[mid] : 0.5,
                    b50: cCount > 0 ? bs[mid] : 0.5,
                    lum10: cCount > 0 ? lums[cCount / 10] : 0.5,
                    lum25: cCount > 0 ? lums[cCount / 4] : 0.5,
                    lum50: cCount > 0 ? lums[mid] : 0.5,
                    lum75: cCount > 0 ? lums[(cCount * 3) / 4] : 0.5,
                    chroma50: cCount > 0 ? chromas[mid] : 0.0,
                    warmth50: cCount > 0 ? warmths[mid] : 0.0
                )
                gridStats.append(stats)
            }
        }

        // Isolate true empty-board intersections so clusters of white/black stones never contaminate local background.
        let sortedChromas = gridStats.map(\.chroma50).sorted()
        let sortedWarmths = gridStats.map(\.warmth50).sorted()
        let p75Chroma = sortedChromas.isEmpty ? 0.0 : sortedChromas[(sortedChromas.count * 3) / 4]
        let p75Warmth = sortedWarmths.isEmpty ? 0.0 : sortedWarmths[(sortedWarmths.count * 3) / 4]
        let isWarmWoodBoard = p75Warmth >= 0.09
        let isChromaticBoard = p75Chroma >= 0.11
        let bgChromaFloor = max(0.09, p75Chroma * 0.45)
        let bgWarmthFloor = max(0.06, p75Warmth * 0.35)

        var isBgCandidate = [Bool](repeating: false, count: gridStats.count)
        for (i, s) in gridStats.enumerated() {
            if isWarmWoodBoard {
                isBgCandidate[i] = s.lum50 > 0.24 && s.lum50 < 0.86
                    && s.chroma50 >= bgChromaFloor
                    && s.warmth50 >= bgWarmthFloor
            } else if isChromaticBoard {
                isBgCandidate[i] = s.lum50 > 0.24 && s.lum50 < 0.86 && s.chroma50 >= bgChromaFloor
            } else {
                isBgCandidate[i] = s.lum50 > 0.28 && s.lum50 < 0.78
            }
        }

        var bgPool = gridStats.enumerated().compactMap { isBgCandidate[$0.offset] ? $0.element : nil }
        if bgPool.count < 4 {
            for (i, s) in gridStats.enumerated() {
                if isWarmWoodBoard {
                    isBgCandidate[i] = s.lum50 > 0.24 && s.lum50 < 0.82 && s.warmth50 > 0.04
                } else {
                    isBgCandidate[i] = s.lum50 > 0.24 && s.lum50 < 0.78
                }
            }
            bgPool = gridStats.enumerated().compactMap { isBgCandidate[$0.offset] ? $0.element : nil }
        }
        if bgPool.isEmpty {
            bgPool = gridStats
        }

        let bgR = bgPool.map(\.r50).sorted()[bgPool.count / 2]
        let bgG = bgPool.map(\.g50).sorted()[bgPool.count / 2]
        let bgB = bgPool.map(\.b50).sorted()[bgPool.count / 2]
        let globalBgLum = 0.299 * bgR + 0.587 * bgG + 0.114 * bgB
        let globalBgChroma = bgPool.map(\.chroma50).sorted()[bgPool.count / 2]
        let globalBgWarmth = bgPool.map(\.warmth50).sorted()[bgPool.count / 2]

        for row in 0..<n {
            for col in 0..<n {
                let idx = row * n + col
                let s = gridStats[idx]

                var localRs: [Double] = [], localGs: [Double] = [], localBs: [Double] = []
                var localLums: [Double] = [], localChromas: [Double] = [], localWarmths: [Double] = []
                for ny in max(0, row - 2)...min(n - 1, row + 2) {
                    for nx in max(0, col - 2)...min(n - 1, col + 2) {
                        let nIdx = ny * n + nx
                        guard isBgCandidate[nIdx] else { continue }
                        let ns = gridStats[nIdx]
                        localRs.append(ns.r50)
                        localGs.append(ns.g50)
                        localBs.append(ns.b50)
                        localLums.append(ns.lum50)
                        localChromas.append(ns.chroma50)
                        localWarmths.append(ns.warmth50)
                    }
                }
                let localCount = localLums.count
                let localMid = localCount / 2
                let localBgR = localCount > 0 ? localRs.sorted()[localMid] : bgR
                let localBgG = localCount > 0 ? localGs.sorted()[localMid] : bgG
                let localBgB = localCount > 0 ? localBs.sorted()[localMid] : bgB
                let localBgLum = localCount > 0 ? localLums.sorted()[localMid] : globalBgLum
                let localBgChroma = localCount > 0 ? localChromas.sorted()[localMid] : globalBgChroma
                let localBgWarmth = localCount > 0 ? localWarmths.sorted()[localMid] : globalBgWarmth

                let rgbDistFromLocalBg = hypot(hypot(s.r50 - localBgR, s.g50 - localBgG), s.b50 - localBgB)
                let point = BoardPoint(x: col, y: row)

                let isGlareBlackStone = s.lum25 < min(0.24, localBgLum - 0.22)
                    && s.lum50 < max(0.36, localBgLum - 0.14)
                    && s.chroma50 < max(0.18, localBgChroma * 0.78)
                let isNormalBlackStone = (s.lum75 < min(0.36, localBgLum - 0.14) || s.lum50 < min(0.28, localBgLum - 0.18))
                    && s.chroma50 < 0.24
                let notEmptyStarPoint = s.lum75 < max(0.52, localBgLum - 0.05) && s.lum50 < max(0.42, localBgLum - 0.10)
                var isOffCenterBlackStone = false
                if s.lum25 < min(0.24, localBgLum - 0.20) {
                    let shift = max(3, sampleRadius)
                    let offsets = [(shift, 0), (-shift, 0), (0, shift), (0, -shift)]
                    let pt = transform.map(
                        u: n > 1 ? Double(col) / Double(n - 1) : 0.5,
                        v: n > 1 ? Double(row) / Double(n - 1) : 0.5
                    )
                    let baseX = Int((pt.x * Double(buffer.width)).rounded())
                    let baseY = Int((pt.y * Double(buffer.height)).rounded())
                    let subR = max(2, sampleRadius * 2 / 3)
                    for (ox, oy) in offsets {
                        var subLums: [Double] = []
                        var subChromas: [Double] = []
                        for dy in -subR...subR {
                            for dx in -subR...subR where dx * dx + dy * dy <= subR * subR {
                                let (r, g, b) = buffer.rgb(x: baseX + ox + dx, y: baseY + oy + dy)
                                subLums.append(0.299 * r + 0.587 * g + 0.114 * b)
                                subChromas.append(max(r, max(g, b)) - min(r, min(g, b)))
                            }
                        }
                        subLums.sort()
                        subChromas.sort()
                        let m = subLums.count / 2
                        if !subLums.isEmpty
                            && subLums[m] < min(0.24, localBgLum - 0.24)
                            && subChromas[m] < 0.16 {
                            isOffCenterBlackStone = true
                            break
                        }
                    }
                }
                let isDarkStone = ((isNormalBlackStone || isGlareBlackStone)
                    && notEmptyStarPoint
                    && abs(s.warmth50) < max(0.18, abs(localBgWarmth) * 0.75))
                    || isOffCenterBlackStone

                let hasGridCrosshair = (s.lum10 < 0.38 || (s.lum10 < 0.44 && s.warmth50 > 0.04))
                    && (s.lum75 - s.lum10) > 0.32
                let isWhiteStone: Bool
                if localBgChroma >= 0.06 {
                    let whiteChromaLimit = max(0.14, min(0.24, localBgChroma * 0.70))
                    let whiteWarmthLimit = max(0.14, abs(localBgWarmth) * 0.72)
                    let warmthDrop = localBgWarmth - s.warmth50
                    let brighterNeutral = s.lum50 > max(0.64, localBgLum + 0.04) && s.chroma50 < whiteChromaLimit
                    let colorSeparatedWhite = s.lum50 > max(0.40, localBgLum - 0.16)
                        && s.lum25 > 0.34
                        && s.chroma50 < min(0.14, max(0.09, localBgChroma * 0.62))
                        && (rgbDistFromLocalBg > 0.11 || warmthDrop > 0.08)
                    let brightEdgeWhite = s.lum75 > max(0.74, localBgLum + 0.08)
                        && s.lum25 > 0.50
                        && s.chroma50 < whiteChromaLimit
                    isWhiteStone = !isDarkStone
                        && !hasGridCrosshair
                        && (brighterNeutral || colorSeparatedWhite || brightEdgeWhite)
                        && abs(s.warmth50) < whiteWarmthLimit
                } else {
                    isWhiteStone = !isDarkStone
                        && !hasGridCrosshair
                        && s.lum50 > max(0.74, localBgLum + 0.10)
                        && s.lum25 > 0.58
                        && s.chroma50 < 0.14
                }

                if isDarkStone {
                    board.placeSetupStone(at: point, color: .black)
                } else if isWhiteStone {
                    board.placeSetupStone(at: point, color: .white)
                }
            }
        }

        return board
    }

    private static func makePixelBuffer(from cgImage: CGImage, maxDimension: CGFloat) -> PixelBuffer? {
        let srcW = Double(cgImage.width)
        let srcH = Double(cgImage.height)
        guard srcW > 0, srcH > 0 else { return nil }
        let scale = min(1.0, Double(maxDimension) / max(srcW, srcH))
        let w = max(1, Int((srcW * scale).rounded()))
        let h = max(1, Int((srcH * scale).rounded()))

        var bytes = [UInt8](repeating: 0, count: w * h * 4)
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let ctx = CGContext(
                data: &bytes,
                width: w,
                height: h,
                bitsPerComponent: 8,
                bytesPerRow: w * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              )
        else {
            return nil
        }

        ctx.interpolationQuality = .high
        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: w, height: h))
        return PixelBuffer(width: w, height: h, bytes: bytes)
    }
}
