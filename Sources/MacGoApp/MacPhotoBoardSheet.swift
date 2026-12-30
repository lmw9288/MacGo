#if os(macOS)
import AppKit
import GoCore
import SwiftUI
import UniformTypeIdentifiers

struct MacPhotoBoardSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: GameViewModel

    @State private var sourceImage: NSImage?
    @State private var sourceCGImage: CGImage?
    @State private var sourcePhotoJPEGData: Data?
    @State private var boardSize: BoardSize = .standard
    @State private var quad: BoardQuad = .defaultCentered
    @State private var recognizedBoard: GoBoard?
    @State private var isRecognizing: Bool = false
    @State private var showPhotoOverlay: Bool = false
    @State private var nextTurn: StoneColor = .black
    @State private var komi: Double = 7.5
    @State private var sessionRecordID: UUID = UUID()
    @State private var copiedSummary: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("识图数子 / 续下")
                    .font(.title3.bold())
                Spacer()
                if let cg = sourceCGImage, !isRecognizing {
                    Button {
                        if let rotatedCG = Self.rotated90ClockwiseCG(cg) {
                            let rotatedNS = NSImage(cgImage: rotatedCG, size: NSSize(width: rotatedCG.width, height: rotatedCG.height))
                            loadImage(rotatedNS, preserveRecordID: true)
                        }
                    } label: {
                        Label("旋转 90°", systemImage: "rotate.right")
                    }
                }
                if recognizedBoard != nil {
                    Button("重调角点") { recognizedBoard = nil }
                }
                Button("选择图片...") { pickImage() }
                    .buttonStyle(.borderedProminent)
            }

            if isRecognizing {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("正在自动识别棋盘路数与黑白棋子...")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 340)
            } else if let board = recognizedBoard {
                recognizedSection(board)
            } else if let img = sourceImage {
                alignmentSection(img)
            } else {
                emptyPrompt
            }

            HStack {
                Spacer()
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
        }
        .padding(20)
        .frame(width: 560)
        .onAppear {
            if let ctx = viewModel.pendingPhotoReRecognize {
                viewModel.pendingPhotoReRecognize = nil
                if let img = NSImage(contentsOf: ctx.photoURL) {
                    sessionRecordID = ctx.recordID
                    sourceImage = img
                    sourceCGImage = img.cgImage(forProposedRect: nil, context: nil, hints: nil)
                    sourcePhotoJPEGData = try? Data(contentsOf: ctx.photoURL)
                    boardSize = ctx.boardSize
                    quad = ctx.quad
                    komi = ctx.komi
                    nextTurn = ctx.nextTurn
                    recognizedBoard = nil
                    isRecognizing = false
                }
            }
        }
    }

    private var emptyPrompt: some View {
        VStack(spacing: 10) {
            Image(systemName: "photo.badge.checkmark")
                .font(.system(size: 42))
                .foregroundStyle(.secondary)
            Text("选择或拖入一张围棋棋盘照片（JPG / PNG / HEIC）")
                .font(.headline)
            Text("自动识别 9/13/19 路棋盘并判定黑白子，可直接进入点目数子，或在棋局基础上续下并记入历史记录。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("选择棋盘图片...") { pickImage() }
                .buttonStyle(.borderedProminent)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, minHeight: 340)
        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .onDrop(of: [.image, .fileURL], isTargeted: nil) { providers in
            guard let provider = providers.first else { return false }
            _ = provider.loadObject(ofClass: URL.self) { url, _ in
                if let url, let img = NSImage(contentsOf: url) {
                    DispatchQueue.main.async { loadImage(img) }
                }
            }
            return true
        }
    }

    private func alignmentSection(_ image: NSImage) -> some View {
        let imgRatio = image.size.width / max(1, image.size.height)
        return VStack(spacing: 10) {
            HStack(spacing: 10) {
                Text("拖动 4 个蓝色角点对齐最外圈交叉点")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Picker("路数", selection: $boardSize) {
                    ForEach(BoardSize.allCases) { size in
                        Text(size.displayName).tag(size)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 190)
            }

            MacQuadAlignmentView(image: image, boardSize: boardSize, quad: $quad)
                .aspectRatio(imgRatio, contentMode: .fit)
                .frame(maxHeight: 360)
                .clipShape(RoundedRectangle(cornerRadius: 10))

            HStack(spacing: 10) {
                Button("重置角点") {
                    quad = .defaultCentered
                }
                .buttonStyle(.bordered)

                Button("重新识别棋子") {
                    if let cg = sourceCGImage {
                        let result = BoardPhotoRecognizer.recognize(cgImage: cg, quad: quad, boardSize: boardSize)
                        recognizedBoard = result
                        persistRecognizedSnapshot(board: result)
                    }
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    private func recognizedSection(_ board: GoBoard) -> some View {
        let eval = board.estimatePosition(komi: komi, nextTurn: nextTurn, simulations: 24)
        let smart = board.smartPhotoScoreSummary(komi: komi, nextTurn: nextTurn)
        let score = smart.summary
        let blackCount = board.grid.filter { $0 == .black }.count
        let whiteCount = board.grid.filter { $0 == .white }.count

        return VStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("\(boardSize.displayName) · 黑 \(blackCount) 子 · 白 \(whiteCount) 子")
                        .font(.caption.bold())
                    Spacer()
                    Text(eval.leadDescription)
                        .font(.caption.bold())
                        .foregroundStyle(Color.accentColor)
                }
                Text(String(
                    format: smart.isAIEstimated
                        ? "AI 智能数子（含未封口边界，贴 %.1f 目）：黑 %.1f vs 白 %.1f · 点击交叉点可微调"
                        : "中国规则数子（贴 %.1f 目）：黑 %.1f vs 白 %.1f · 点击交叉点可微调（空→黑→白）",
                    komi, score.blackTotal, score.whiteTotal
                ))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    Label("已自动记入「拍照数子」历史记录", systemImage: "checkmark.circle.fill")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.green)
                    Spacer()
                    Button(copiedSummary ? "已复制" : "复制结果") {
                        let summary = String(
                            format: "【MacGo 拍照数子】%@ · 黑 %d 子 / 白 %d 子 · 贴 %.1f 目：黑 %.1f vs 白 %.1f（%@）",
                            boardSize.displayName, blackCount, whiteCount, komi, score.blackTotal, score.whiteTotal, eval.leadDescription
                        )
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(summary, forType: .string)
                        copiedSummary = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            copiedSummary = false
                        }
                    }
                    .font(.caption2)
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                }

                if sourceImage != nil {
                    HStack {
                        Toggle("查看原图识别网格", isOn: $showPhotoOverlay)
                            .font(.caption)
                        if showPhotoOverlay {
                            Text("绿点 = 黑子 · 红点 = 白子")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .padding(10)
            .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))

            if showPhotoOverlay, let img = sourceImage {
                MacPhotoOverlayPreview(image: img, quad: quad, board: board) { point in
                    var updated = board
                    let nextStone: StoneColor?
                    switch updated[point] {
                    case nil: nextStone = .black
                    case .black: nextStone = .white
                    case .white: nextStone = nil
                    }
                    updated.placeSetupStone(at: point, color: nextStone)
                    recognizedBoard = updated
                    persistRecognizedSnapshot(board: updated)
                }
                .aspectRatio(img.size.width / max(1, img.size.height), contentMode: .fit)
                .frame(maxHeight: 320)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                MacEditableBoardPreview(board: board) { point in
                    var updated = board
                    let nextStone: StoneColor?
                    switch updated[point] {
                    case nil: nextStone = .black
                    case .black: nextStone = .white
                    case .white: nextStone = nil
                    }
                    updated.placeSetupStone(at: point, color: nextStone)
                    recognizedBoard = updated
                    persistRecognizedSnapshot(board: updated)
                }
                .aspectRatio(1, contentMode: .fit)
                .frame(maxHeight: 320)
            }

            HStack {
                Picker("下一手", selection: $nextTurn) {
                    Text("黑先").tag(StoneColor.black)
                    Text("白先").tag(StoneColor.white)
                }
                .pickerStyle(.segmented)

                Picker("贴目", selection: $komi) {
                    Text("7.5 目").tag(7.5)
                    Text("6.5 目").tag(6.5)
                    Text("0.5 目").tag(0.5)
                }
                .pickerStyle(.segmented)
            }
            .onChange(of: nextTurn) { _, _ in
                if let current = recognizedBoard { persistRecognizedSnapshot(board: current) }
            }
            .onChange(of: komi) { _, _ in
                if let current = recognizedBoard { persistRecognizedSnapshot(board: current) }
            }

            HStack(spacing: 10) {
                Button("进入点目数子") {
                    viewModel.loadPhotoBoard(
                        board,
                        size: boardSize,
                        komi: komi,
                        nextTurn: nextTurn,
                        enterScoringImmediately: true,
                        photoJPEGData: sourcePhotoJPEGData,
                        photoQuad: quad,
                        recordID: sessionRecordID
                    )
                    dismiss()
                }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity)

                Button("加载棋局续下") {
                    viewModel.loadPhotoBoard(
                        board,
                        size: boardSize,
                        komi: komi,
                        nextTurn: nextTurn,
                        enterScoringImmediately: false,
                        photoJPEGData: sourcePhotoJPEGData,
                        photoQuad: quad,
                        recordID: sessionRecordID
                    )
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func persistRecognizedSnapshot(board: GoBoard) {
        viewModel.savePhotoRecognitionRecord(
            recordID: sessionRecordID,
            board: board,
            size: boardSize,
            komi: komi,
            nextTurn: nextTurn,
            photoJPEGData: sourcePhotoJPEGData,
            photoQuad: quad
        )
    }

    private func pickImage() {
        let panel = NSOpenPanel()
        panel.title = "选择棋盘照片"
        panel.allowedContentTypes = [.image]
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url, let img = NSImage(contentsOf: url) else { return }
        loadImage(img)
    }

    private func loadImage(_ image: NSImage, preserveRecordID: Bool = false) {
        guard let uprightCG = Self.makeUprightCGImage(from: image, maxDimension: 1400) else { return }
        let uprightNS = NSImage(cgImage: uprightCG, size: NSSize(width: uprightCG.width, height: uprightCG.height))
        if !preserveRecordID {
            sessionRecordID = UUID()
        }
        sourceImage = uprightNS
        sourceCGImage = uprightCG
        sourcePhotoJPEGData = Self.makeCompressedJPEGData(from: uprightCG, maxDimension: 1200)
        recognizedBoard = nil
        isRecognizing = true
        let activeID = sessionRecordID

        Task.detached(priority: .userInitiated) {
            let res = BoardPhotoRecognizer.autoDetectAndRecognize(cgImage: uprightCG, preferredBoardSize: nil)
            await MainActor.run {
                quad = res.quad
                boardSize = res.boardSize
                recognizedBoard = res.board
                isRecognizing = false
                if sessionRecordID == activeID {
                    persistRecognizedSnapshot(board: res.board)
                }
            }
        }
    }

    private static func rotated90ClockwiseCG(_ cg: CGImage) -> CGImage? {
        let dstW = cg.height
        let dstH = cg.width
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let ctx = CGContext(
                data: nil,
                width: dstW,
                height: dstH,
                bitsPerComponent: 8,
                bytesPerRow: dstW * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              ) else { return nil }
        ctx.translateBy(x: CGFloat(dstW) / 2, y: CGFloat(dstH) / 2)
        ctx.rotate(by: -.pi / 2)
        ctx.draw(cg, in: CGRect(x: -CGFloat(cg.width) / 2, y: -CGFloat(cg.height) / 2, width: CGFloat(cg.width), height: CGFloat(cg.height)))
        return ctx.makeImage()
    }

    private static func makeUprightCGImage(from image: NSImage, maxDimension: CGFloat) -> CGImage? {
        let size = image.size
        guard size.width > 0, size.height > 0 else { return nil }
        let scale = min(1.0, maxDimension / max(size.width, size.height))
        let dstW = max(1, Int((size.width * scale).rounded()))
        let dstH = max(1, Int((size.height * scale).rounded()))
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let ctx = CGContext(
                data: nil,
                width: dstW,
                height: dstH,
                bitsPerComponent: 8,
                bytesPerRow: dstW * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              ) else {
            return image.cgImage(forProposedRect: nil, context: nil, hints: nil)
        }
        let rep = NSGraphicsContext(cgContext: ctx, flipped: false)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = rep
        image.draw(in: CGRect(x: 0, y: 0, width: dstW, height: dstH), from: .zero, operation: .copy, fraction: 1.0)
        NSGraphicsContext.restoreGraphicsState()
        return ctx.makeImage()
    }

    private static func makeCompressedJPEGData(from cgImage: CGImage, maxDimension: CGFloat) -> Data? {
        let w = CGFloat(cgImage.width)
        let h = CGFloat(cgImage.height)
        guard w > 0, h > 0 else { return nil }
        let scale = min(1.0, maxDimension / max(w, h))
        let dstW = max(1, Int((w * scale).rounded()))
        let dstH = max(1, Int((h * scale).rounded()))
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: nil,
            width: dstW,
            height: dstH,
            bitsPerComponent: 8,
            bytesPerRow: dstW * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return NSBitmapImageRep(cgImage: cgImage).representation(using: .jpeg, properties: [.compressionFactor: 0.8])
        }
        ctx.interpolationQuality = .high
        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: dstW, height: dstH))
        guard let resized = ctx.makeImage() else { return nil }
        return NSBitmapImageRep(cgImage: resized).representation(using: .jpeg, properties: [.compressionFactor: 0.8])
    }
}

private struct MacQuadAlignmentView: View {
    let image: NSImage
    let boardSize: BoardSize
    @Binding var quad: BoardQuad

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: w, height: h)

                Canvas { context, size in
                    let n = boardSize.rawValue
                    let transform = quad.homography()
                    for i in 0..<n {
                        let t = n > 1 ? Double(i) / Double(n - 1) : 0.5
                        let isEdge = i == 0 || i == n - 1
                        let p0 = transform.map(u: t, v: 0), p1 = transform.map(u: t, v: 1)
                        var vp = Path()
                        vp.move(to: CGPoint(x: p0.x * size.width, y: p0.y * size.height))
                        vp.addLine(to: CGPoint(x: p1.x * size.width, y: p1.y * size.height))
                        context.stroke(vp, with: .color(isEdge ? .cyan : .cyan.opacity(0.45)), lineWidth: isEdge ? 2.0 : 0.8)

                        let q0 = transform.map(u: 0, v: t), q1 = transform.map(u: 1, v: t)
                        var hp = Path()
                        hp.move(to: CGPoint(x: q0.x * size.width, y: q0.y * size.height))
                        hp.addLine(to: CGPoint(x: q1.x * size.width, y: q1.y * size.height))
                        context.stroke(hp, with: .color(isEdge ? .cyan : .cyan.opacity(0.45)), lineWidth: isEdge ? 2.0 : 0.8)
                    }
                }
                .allowsHitTesting(false)

                handle($quad.topLeft, w, h)
                handle($quad.topRight, w, h)
                handle($quad.bottomRight, w, h)
                handle($quad.bottomLeft, w, h)
            }
        }
    }

    private func handle(_ pt: Binding<CGPoint>, _ w: CGFloat, _ h: CGFloat) -> some View {
        Circle()
            .fill(Color.cyan.opacity(0.85))
            .overlay(Circle().stroke(Color.white, lineWidth: 2))
            .frame(width: 18, height: 18)
            .position(x: pt.wrappedValue.x * w, y: pt.wrappedValue.y * h)
            .gesture(
                DragGesture().onChanged { val in
                    pt.wrappedValue = CGPoint(
                        x: max(0.02, min(0.98, val.location.x / max(1, w))),
                        y: max(0.02, min(0.98, val.location.y / max(1, h)))
                    )
                }
            )
    }
}

private struct MacPhotoOverlayPreview: View {
    let image: NSImage
    let quad: BoardQuad
    let board: GoBoard
    let onTap: (BoardPoint) -> Void

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: geo.size.width, height: geo.size.height)

                Canvas { context, size in
                    let n = board.size
                    let transform = quad.homography()
                    for i in 0..<n {
                        let t = n > 1 ? Double(i) / Double(n - 1) : 0.5
                        let p0 = transform.map(u: t, v: 0), p1 = transform.map(u: t, v: 1)
                        var vp = Path()
                        vp.move(to: CGPoint(x: p0.x * size.width, y: p0.y * size.height))
                        vp.addLine(to: CGPoint(x: p1.x * size.width, y: p1.y * size.height))
                        context.stroke(vp, with: .color(.cyan.opacity(0.6)), lineWidth: 1.0)

                        let q0 = transform.map(u: 0, v: t), q1 = transform.map(u: 1, v: t)
                        var hp = Path()
                        hp.move(to: CGPoint(x: q0.x * size.width, y: q0.y * size.height))
                        hp.addLine(to: CGPoint(x: q1.x * size.width, y: q1.y * size.height))
                        context.stroke(hp, with: .color(.cyan.opacity(0.6)), lineWidth: 1.0)
                    }
                    for y in 0..<n {
                        let v = n > 1 ? Double(y) / Double(n - 1) : 0.5
                        for x in 0..<n {
                            guard let stone = board[BoardPoint(x: x, y: y)] else { continue }
                            let u = n > 1 ? Double(x) / Double(n - 1) : 0.5
                            let pt = transform.map(u: u, v: v)
                            let r: CGFloat = 4.5
                            let rect = CGRect(x: pt.x * size.width - r, y: pt.y * size.height - r, width: r * 2, height: r * 2)
                            context.fill(Path(ellipseIn: rect), with: .color(stone == .black ? .green : .red))
                        }
                    }
                }
                .allowsHitTesting(false)
            }
            .contentShape(Rectangle())
            .gesture(
                SpatialTapGesture()
                    .onEnded { value in
                        let n = board.size
                        let transform = quad.homography()
                        var bestPoint: BoardPoint?
                        var bestDist = CGFloat.greatestFiniteMagnitude
                        for y in 0..<n {
                            let v = n > 1 ? Double(y) / Double(n - 1) : 0.5
                            for x in 0..<n {
                                let u = n > 1 ? Double(x) / Double(n - 1) : 0.5
                                let mapped = transform.map(u: u, v: v)
                                let cx = mapped.x * geo.size.width
                                let cy = mapped.y * geo.size.height
                                let d = hypot(value.location.x - cx, value.location.y - cy)
                                if d < bestDist {
                                    bestDist = d
                                    bestPoint = BoardPoint(x: x, y: y)
                                }
                            }
                        }
                        let maxHit = max(14, min(geo.size.width, geo.size.height) / CGFloat(max(1, n - 1)) * 0.65)
                        if let bestPoint, bestDist <= maxHit {
                            onTap(bestPoint)
                        }
                    }
            )
        }
    }
}

private struct MacEditableBoardPreview: View {
    let board: GoBoard
    let onTap: (BoardPoint) -> Void

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let margin = side * 0.06
            let cell = (side - margin * 2) / CGFloat(max(1, board.size - 1))

            Canvas { context, _ in
                context.fill(Path(roundedRect: CGRect(x: 0, y: 0, width: side, height: side), cornerRadius: 10),
                             with: .color(Color(red: 0.86, green: 0.69, blue: 0.41)))
                for i in 0..<board.size {
                    let offset = margin + CGFloat(i) * cell
                    var v = Path()
                    v.move(to: CGPoint(x: offset, y: margin))
                    v.addLine(to: CGPoint(x: offset, y: side - margin))
                    context.stroke(v, with: .color(.black.opacity(0.7)), lineWidth: 0.8)

                    var h = Path()
                    h.move(to: CGPoint(x: margin, y: offset))
                    h.addLine(to: CGPoint(x: side - margin, y: offset))
                    context.stroke(h, with: .color(.black.opacity(0.7)), lineWidth: 0.8)
                }
                for y in 0..<board.size {
                    for x in 0..<board.size {
                        guard let stone = board[BoardPoint(x: x, y: y)] else { continue }
                        let cx = margin + CGFloat(x) * cell
                        let cy = margin + CGFloat(y) * cell
                        let r = cell * 0.44
                        let oval = CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)
                        context.fill(Path(ellipseIn: oval), with: .color(stone == .black ? .black : .white))
                        if stone == .white {
                            context.stroke(Path(ellipseIn: oval), with: .color(.black.opacity(0.35)), lineWidth: 0.8)
                        }
                    }
                }
            }
            .frame(width: side, height: side)
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
            .gesture(
                SpatialTapGesture().onEnded { value in
                    let ox = (geo.size.width - side) / 2, oy = (geo.size.height - side) / 2
                    let gx = Int(((value.location.x - ox - margin) / cell).rounded())
                    let gy = Int(((value.location.y - oy - margin) / cell).rounded())
                    guard gx >= 0, gx < board.size, gy >= 0, gy < board.size else { return }
                    onTap(BoardPoint(x: gx, y: gy))
                }
            )
        }
    }
}
#endif
