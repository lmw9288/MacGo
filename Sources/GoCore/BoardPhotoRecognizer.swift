import CoreGraphics
import Foundation

public struct BoardQuad: Equatable, Sendable {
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
        for y in 3..<(cb.height - 3) {
            for x in 3..<(cb.width - 3) {
                let c = grayCB[y * cb.width + x]
                let rh = min(grayCB[y * cb.width + (x - 2)] - c, grayCB[y * cb.width + (x + 2)] - c)
                let rv = min(grayCB[(y - 2) * cb.width + x] - c, grayCB[(y + 2) * cb.width + x] - c)
                if rh > 0.025 { ridgeH[y * cb.width + x] = min(0.22, rh) }
                if rv > 0.025 { ridgeV[y * cb.width + x] = min(0.22, rv) }
            }
        }

        let (bx0, bx1, by0, by1) = detectCoarseBBox(cb: cb, grayCB: grayCB, ridgeH: ridgeH, ridgeV: ridgeV)

        var colProf = [Double](repeating: 0, count: bx1 - bx0 + 1)
        var rowProf = [Double](repeating: 0, count: by1 - by0 + 1)
        for y in by0...by1 {
            for x in bx0...bx1 {
                colProf[x - bx0] += ridgeH[y * cb.width + x]
                rowProf[y - by0] += ridgeV[y * cb.width + x]
            }
        }

        let sizesToTest = preferredBoardSize.map { [$0] } ?? BoardSize.allCases
        var bestSize: BoardSize = preferredBoardSize ?? .standard
        var bestScore = -1.0
        var xL = bx0, xR = bx1, yT = by0, yB = by1

        for candidate in sizesToTest {
            let rx = fit1DGrid(colProf, lineCount: candidate.rawValue)
            let ry = fit1DGrid(rowProf, lineCount: candidate.rawValue)
            let total = rx.score + ry.score
            if total > bestScore {
                bestScore = total
                bestSize = candidate
                xL = bx0 + rx.start
                xR = bx0 + rx.end
                yT = by0 + ry.start
                yB = by0 + ry.end
            }
        }

        let (yTL, yTR) = refineHorizontalEdge(xStart: xL, xEnd: xR, yBase: yT, width: cb.width, height: cb.height, ridgeV: ridgeV)
        let (yBL, yBR) = refineHorizontalEdge(xStart: xL, xEnd: xR, yBase: yB, width: cb.width, height: cb.height, ridgeV: ridgeV)
        let (xTL, xBL) = refineVerticalEdge(yStart: yT, yEnd: yB, xBase: xL, width: cb.width, height: cb.height, ridgeH: ridgeH)
        let (xTR, xBR) = refineVerticalEdge(yStart: yT, yEnd: yB, xBase: xR, width: cb.width, height: cb.height, ridgeH: ridgeH)

        let topP1 = CGPoint(x: Double(xL), y: yTL), topP2 = CGPoint(x: Double(xR), y: yTR)
        let botP1 = CGPoint(x: Double(xL), y: yBL), botP2 = CGPoint(x: Double(xR), y: yBR)
        let leftP1 = CGPoint(x: xTL, y: Double(yT)), leftP2 = CGPoint(x: xBL, y: Double(yB))
        let rightP1 = CGPoint(x: xTR, y: Double(yT)), rightP2 = CGPoint(x: xBR, y: Double(yB))

        func norm(_ pt: CGPoint) -> CGPoint {
            CGPoint(x: pt.x / Double(cb.width), y: pt.y / Double(cb.height))
        }

        let refinedQuad = BoardQuad(
            topLeft: norm(intersectLines(topP1, topP2, leftP1, leftP2)),
            topRight: norm(intersectLines(topP1, topP2, rightP1, rightP2)),
            bottomRight: norm(intersectLines(botP1, botP2, rightP1, rightP2)),
            bottomLeft: norm(intersectLines(botP1, botP2, leftP1, leftP2))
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

        let pad = 2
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

    // MARK: - Stage 2 & 3: Grid Fitting & 4-Edge Perspective Refinement

    private static func fit1DGrid(_ prof: [Double], lineCount: Int) -> (start: Int, end: Int, score: Double) {
        let m = prof.count
        guard m > 20, lineCount > 1 else { return (0, max(1, m - 1), 0.0) }

        var bs = 0, be = m - 1, best = -1.0
        let maxM = Int(Double(m) * 0.22)
        for s in 2...max(3, maxM) {
            for e in (m - max(3, maxM))..<(m - 2) {
                let span = Double(e - s)
                guard span > Double(m) * 0.55 else { continue }
                let step = span / Double(lineCount - 1)
                var sum = 0.0, p0 = 0.0, pLast = 0.0
                for k in 0..<lineCount {
                    let pos = Int((Double(s) + Double(k) * step).rounded())
                    let v = max(prof[pos], 0.65 * max(prof[pos - 1], prof[pos + 1]))
                    if k == 0 { p0 = v }
                    if k == lineCount - 1 { pLast = v }
                    sum += v
                }
                let avg = (sum + min(p0, pLast) * 2.5) / Double(lineCount)
                if avg > best {
                    best = avg
                    bs = s
                    be = e
                }
            }
        }
        return (bs, be, best)
    }

    private static func refineHorizontalEdge(
        xStart: Int,
        xEnd: Int,
        yBase: Int,
        width: Int,
        height: Int,
        ridgeV: [Double]
    ) -> (yLeft: Double, yRight: Double) {
        var bestL = 0, bestR = 0, bestSum = -1.0
        let steps = 60
        for dL in -10...10 {
            for dR in -10...10 where abs(dL - dR) <= 14 {
                var s = 0.0
                for i in 0...steps {
                    let t = Double(i) / Double(steps)
                    let x = Int((Double(xStart) + t * Double(xEnd - xStart)).rounded())
                    let y = Int((Double(yBase + dL) + t * Double(dR - dL)).rounded())
                    if x >= 1 && x < width - 1 && y >= 1 && y < height - 1 {
                        s += max(ridgeV[y * width + x], 0.5 * max(ridgeV[(y - 1) * width + x], ridgeV[(y + 1) * width + x]))
                    }
                }
                if s > bestSum {
                    bestSum = s
                    bestL = dL
                    bestR = dR
                }
            }
        }
        return (Double(yBase + bestL), Double(yBase + bestR))
    }

    private static func refineVerticalEdge(
        yStart: Int,
        yEnd: Int,
        xBase: Int,
        width: Int,
        height: Int,
        ridgeH: [Double]
    ) -> (xTop: Double, xBot: Double) {
        var bestT = 0, bestB = 0, bestSum = -1.0
        let steps = 60
        for dT in -10...10 {
            for dB in -10...10 where abs(dT - dB) <= 14 {
                var s = 0.0
                for i in 0...steps {
                    let t = Double(i) / Double(steps)
                    let y = Int((Double(yStart) + t * Double(yEnd - yStart)).rounded())
                    let x = Int((Double(xBase + dT) + t * Double(dB - dT)).rounded())
                    if x >= 1 && x < width - 1 && y >= 1 && y < height - 1 {
                        s += max(ridgeH[y * width + x], 0.5 * max(ridgeH[y * width + (x - 1)], ridgeH[y * width + (x + 1)]))
                    }
                }
                if s > bestSum {
                    bestSum = s
                    bestT = dT
                    bestB = dB
                }
            }
        }
        return (Double(xBase + bestT), Double(xBase + bestB))
    }

    private static func intersectLines(_ p1: CGPoint, _ p2: CGPoint, _ p3: CGPoint, _ p4: CGPoint) -> CGPoint {
        let a1 = Double(p2.y - p1.y), b1 = Double(p1.x - p2.x), c1 = a1 * Double(p1.x) + b1 * Double(p1.y)
        let a2 = Double(p4.y - p3.y), b2 = Double(p3.x - p4.x), c2 = a2 * Double(p3.x) + b2 * Double(p3.y)
        let den = a1 * b2 - a2 * b1
        guard abs(den) > 1e-6 else { return p1 }
        return CGPoint(x: (b2 * c1 - b1 * c2) / den, y: (a1 * c2 - a2 * c1) / den)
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
                    lum25: cCount > 0 ? lums[cCount / 4] : 0.5,
                    lum50: cCount > 0 ? lums[mid] : 0.5,
                    lum75: cCount > 0 ? lums[(cCount * 3) / 4] : 0.5,
                    chroma50: cCount > 0 ? chromas[mid] : 0.0,
                    warmth50: cCount > 0 ? warmths[mid] : 0.0
                )
                gridStats.append(stats)
            }
        }

        let midSamples = gridStats.filter { $0.lum50 > 0.24 && $0.lum50 < 0.84 }
        let bgPool = midSamples.isEmpty ? gridStats : midSamples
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
                        let ns = gridStats[ny * n + nx]
                        if ns.lum50 > 0.24 && ns.lum50 < 0.84 {
                            localRs.append(ns.r50)
                            localGs.append(ns.g50)
                            localBs.append(ns.b50)
                            localLums.append(ns.lum50)
                            localChromas.append(ns.chroma50)
                            localWarmths.append(ns.warmth50)
                        }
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

                let isGlareBlackStone = s.lum25 < min(0.22, localBgLum - 0.24) && s.lum50 < localBgLum - 0.14
                let isDarkStone = (s.lum75 < min(0.35, localBgLum - 0.15) || s.lum50 < min(0.28, localBgLum - 0.18) || isGlareBlackStone)
                    && s.chroma50 < 0.24
                    && abs(s.warmth50) < max(0.18, abs(localBgWarmth) * 0.75)

                let whiteWarmthLimit = max(0.12, abs(localBgWarmth) * 0.72)
                let whiteChromaLimit = max(0.16, min(0.24, localBgChroma + 0.03))
                let isNeutralBright = s.lum50 > max(0.56, localBgLum + 0.06) && s.chroma50 < whiteChromaLimit
                let isWhiteStone = (isNeutralBright || s.lum50 > max(0.66, localBgLum + 0.10) || (s.lum25 > 0.64 && rgbDistFromLocalBg > 0.14))
                    && s.chroma50 < whiteChromaLimit
                    && abs(s.warmth50) < whiteWarmthLimit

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
