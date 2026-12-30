import GoCore
import PhotosUI
import SwiftUI
import UIKit

struct CameraPickerView: UIViewControllerRepresentable {
    let onImage: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: CameraPickerView
        init(_ parent: CameraPickerView) { self.parent = parent }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let image = info[.originalImage] as? UIImage {
                parent.onImage(image)
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

struct PhotoBoardSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: GameViewModel

    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showCamera = false
    @State private var sourceImage: UIImage?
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
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    sourceButtons

                    if isRecognizing {
                        VStack(spacing: 12) {
                            ProgressView()
                                .controlSize(.large)
                            Text("正在自动识别棋盘与棋子...")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(36)
                        .frame(maxWidth: .infinity)
                    } else if let board = recognizedBoard {
                        recognizedPreviewSection(board)
                    } else if let img = sourceImage {
                        alignmentSection(img)
                    } else {
                        emptyPrompt
                    }
                }
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
                .padding()
            }
            .navigationTitle("拍照数子 / 续下")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if let ctx = viewModel.pendingPhotoReRecognize {
                    viewModel.pendingPhotoReRecognize = nil
                    if let data = try? Data(contentsOf: ctx.photoURL),
                       let img = UIImage(data: data) {
                        sessionRecordID = ctx.recordID
                        sourceImage = img
                        sourcePhotoJPEGData = data
                        boardSize = ctx.boardSize
                        quad = ctx.quad
                        komi = ctx.komi
                        nextTurn = ctx.nextTurn
                        recognizedBoard = nil
                        isRecognizing = false
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") { dismiss() }
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    if let currentImg = sourceImage, !isRecognizing {
                        Button {
                            if let rotated = BoardPhotoRecognizer.rotated90Clockwise(currentImg) {
                                loadNewImage(rotated, preserveRecordID: true)
                            }
                        } label: {
                            Label("旋转 90°", systemImage: "rotate.right")
                        }
                    }
                    if recognizedBoard != nil {
                        Button("重调角点") {
                            recognizedBoard = nil
                        }
                    }
                }
            }
            .sheet(isPresented: $showCamera) {
                CameraPickerView { image in
                    loadNewImage(image)
                }
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        await MainActor.run {
                            loadNewImage(image)
                        }
                    }
                }
            }
        }
    }

    private var sourceButtons: some View {
        HStack(spacing: 10) {
            Button {
                showCamera = true
            } label: {
                Label("相机拍照", systemImage: "camera")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))

            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                Label("从相册选择", systemImage: "photo.on.rectangle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
    }

    private var emptyPrompt: some View {
        VStack(spacing: 10) {
            Image(systemName: "camera.viewfinder")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("拍摄或选择一张清晰俯拍的围棋棋盘照片")
                .font(.subheadline.bold())
            Text("支持手动微调四角与点击纠错，识别后可直接数子，或加载为主棋盘继续人机/双人对弈并写入历史记录。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
    }

    private func alignmentSection(_ image: UIImage) -> some View {
        VStack(spacing: 10) {
            Text("拖动 4 个蓝色角点对齐棋盘最外圈四个角交叉点")
                .font(.caption)
                .foregroundStyle(.secondary)

            Picker("路数", selection: $boardSize) {
                ForEach(BoardSize.allCases) { size in
                    Text(size.displayName).tag(size)
                }
            }
            .pickerStyle(.segmented)

            QuadAlignmentView(image: image, boardSize: boardSize, quad: $quad)
                .aspectRatio(image.size.width / max(1, image.size.height), contentMode: .fit)
                .frame(maxHeight: UIDevice.current.userInterfaceIdiom == .pad ? 520 : 380)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            HStack(spacing: 10) {
                Button {
                    quad = .defaultCentered
                } label: {
                    Label("重置角点", systemImage: "arrow.uturn.backward")
                }
                .buttonStyle(.bordered)

                Button {
                    let result = BoardPhotoRecognizer.recognize(image: image, quad: quad, boardSize: boardSize)
                    recognizedBoard = result
                    persistRecognizedSnapshot(board: result)
                } label: {
                    Label("识别棋子", systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            .controlSize(.large)
        }
    }

    private func recognizedPreviewSection(_ board: GoBoard) -> some View {
        let eval = board.estimatePosition(komi: komi, nextTurn: nextTurn, simulations: 24)
        let smart = board.smartPhotoScoreSummary(komi: komi, nextTurn: nextTurn)
        let score = smart.summary
        var blackCount = 0
        var whiteCount = 0
        for stone in board.grid {
            if stone == .black { blackCount += 1 }
            else if stone == .white { whiteCount += 1 }
        }

        return VStack(spacing: 12) {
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
                        ? "AI 智能数子（含未封口边界，贴 %.1f 目）：黑 %.1f vs 白 %.1f"
                        : "中国规则数子（贴 %.1f 目）：黑 %.1f vs 白 %.1f",
                    komi, score.blackTotal, score.whiteTotal
                ))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                HStack(spacing: 6) {
                    Label("已自动记入「拍照数子」历史记录", systemImage: "checkmark.circle.fill")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.green)
                    Spacer()
                    Button(copiedSummary ? "已复制" : "复制结果") {
                        let summary = String(
                            format: "【MacGo 拍照数子】%@ · 黑 %d 子 / 白 %d 子 · 贴 %.1f 目：黑 %.1f vs 白 %.1f（%@）",
                            boardSize.displayName, blackCount, whiteCount, komi, score.blackTotal, score.whiteTotal, eval.leadDescription
                        )
                        UIPasteboard.general.string = summary
                        copiedSummary = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            copiedSummary = false
                        }
                    }
                    .font(.caption2)
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                }
                Text("点击棋盘交叉点可快速纠错（空 → 黑 → 白 → 空）")
                    .font(.caption2)
                    .foregroundStyle(.secondary)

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
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))

            if showPhotoOverlay, let img = sourceImage {
                PhotoOverlayPreview(image: img, quad: quad, board: board) { point in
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
                .frame(maxHeight: 340)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                EditableBoardPreview(board: board) { point in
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
                .frame(maxHeight: 340)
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
                Button {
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
                } label: {
                    Label("进入点目数子", systemImage: "square.grid.3x3")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                Button {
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
                } label: {
                    Label("加载棋局续下", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            .controlSize(.large)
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

    private func loadNewImage(_ image: UIImage, preserveRecordID: Bool = false) {
        if !preserveRecordID {
            sessionRecordID = UUID()
        }
        sourceImage = image
        sourcePhotoJPEGData = nil
        recognizedBoard = nil
        isRecognizing = true
        let activeID = sessionRecordID
        Task.detached(priority: .userInitiated) {
            let result = BoardPhotoRecognizer.autoDetectAndRecognize(image: image, preferredBoardSize: nil)
            let jpegData = BoardPhotoRecognizer.compressedJPEGData(from: image)
            await MainActor.run {
                quad = result.quad
                boardSize = result.boardSize
                recognizedBoard = result.board
                sourcePhotoJPEGData = jpegData
                isRecognizing = false
                if sessionRecordID == activeID {
                    persistRecognizedSnapshot(board: result.board)
                }
            }
        }
    }
}

private struct PhotoOverlayPreview: View {
    let image: UIImage
    let quad: BoardQuad
    let board: GoBoard
    let onTap: (BoardPoint) -> Void

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: geo.size.width, height: geo.size.height)

                Canvas { context, size in
                    let n = board.size
                    let transform = quad.homography()
                    for i in 0..<n {
                        let t = n > 1 ? Double(i) / Double(n - 1) : 0.5
                        let p0 = transform.map(u: t, v: 0)
                        let p1 = transform.map(u: t, v: 1)
                        var vp = Path()
                        vp.move(to: CGPoint(x: p0.x * size.width, y: p0.y * size.height))
                        vp.addLine(to: CGPoint(x: p1.x * size.width, y: p1.y * size.height))
                        context.stroke(vp, with: .color(.cyan.opacity(0.55)), lineWidth: 0.9)

                        let q0 = transform.map(u: 0, v: t)
                        let q1 = transform.map(u: 1, v: t)
                        var hp = Path()
                        hp.move(to: CGPoint(x: q0.x * size.width, y: q0.y * size.height))
                        hp.addLine(to: CGPoint(x: q1.x * size.width, y: q1.y * size.height))
                        context.stroke(hp, with: .color(.cyan.opacity(0.55)), lineWidth: 0.9)
                    }

                    for y in 0..<n {
                        let v = n > 1 ? Double(y) / Double(n - 1) : 0.5
                        for x in 0..<n {
                            guard let stone = board[BoardPoint(x: x, y: y)] else { continue }
                            let u = n > 1 ? Double(x) / Double(n - 1) : 0.5
                            let pt = transform.map(u: u, v: v)
                            let cx = pt.x * size.width
                            let cy = pt.y * size.height
                            let r: CGFloat = 4.5
                            let rect = CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)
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

private struct QuadAlignmentView: View {
    let image: UIImage
    let boardSize: BoardSize
    @Binding var quad: BoardQuad
    @State private var activeDragPoint: CGPoint?

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: w, height: h)

                Canvas { context, size in
                    let n = boardSize.rawValue
                    for i in 0..<n {
                        let t = n > 1 ? Double(i) / Double(n - 1) : 0.5
                        let pTop = quad.point(u: t, v: 0)
                        let pBottom = quad.point(u: t, v: 1)
                        var vPath = Path()
                        vPath.move(to: CGPoint(x: pTop.x * size.width, y: pTop.y * size.height))
                        vPath.addLine(to: CGPoint(x: pBottom.x * size.width, y: pBottom.y * size.height))
                        let isEdge = i == 0 || i == n - 1
                        context.stroke(
                            vPath,
                            with: .color(isEdge ? .cyan : .cyan.opacity(0.45)),
                            lineWidth: isEdge ? 2.0 : 0.8
                        )

                        let pLeft = quad.point(u: 0, v: t)
                        let pRight = quad.point(u: 1, v: t)
                        var hPath = Path()
                        hPath.move(to: CGPoint(x: pLeft.x * size.width, y: pLeft.y * size.height))
                        hPath.addLine(to: CGPoint(x: pRight.x * size.width, y: pRight.y * size.height))
                        context.stroke(
                            hPath,
                            with: .color(isEdge ? .cyan : .cyan.opacity(0.45)),
                            lineWidth: isEdge ? 2.0 : 0.8
                        )
                    }
                }
                .allowsHitTesting(false)

                cornerHandle(point: $quad.topLeft, width: w, height: h)
                cornerHandle(point: $quad.topRight, width: w, height: h)
                cornerHandle(point: $quad.bottomRight, width: w, height: h)
                cornerHandle(point: $quad.bottomLeft, width: w, height: h)

                if let dragPt = activeDragPoint {
                    alignmentLoupe(normalizedPoint: dragPt, width: w, height: h)
                        .allowsHitTesting(false)
                }
            }
        }
    }

    private func cornerHandle(point: Binding<CGPoint>, width: CGFloat, height: CGFloat) -> some View {
        Circle()
            .fill(Color.cyan.opacity(0.85))
            .overlay(Circle().stroke(Color.white, lineWidth: 2))
            .frame(width: 24, height: 24)
            .position(x: point.wrappedValue.x * width, y: point.wrappedValue.y * height)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        let nx = max(0.02, min(0.98, value.location.x / max(1, width)))
                        let ny = max(0.02, min(0.98, value.location.y / max(1, height)))
                        let updated = CGPoint(x: nx, y: ny)
                        point.wrappedValue = updated
                        activeDragPoint = updated
                    }
                    .onEnded { _ in
                        activeDragPoint = nil
                    }
            )
    }

    private func alignmentLoupe(normalizedPoint: CGPoint, width: CGFloat, height: CGFloat) -> some View {
        let zoom: CGFloat = 2.8
        let loupeSize: CGFloat = 96
        let cx = normalizedPoint.x * width
        let cy = normalizedPoint.y * height
        let showBelow = normalizedPoint.y < 0.28
        let targetY = showBelow ? min(height - loupeSize / 2 - 6, cy + 78) : max(loupeSize / 2 + 6, cy - 78)
        let targetX = max(loupeSize / 2 + 6, min(width - loupeSize / 2 - 6, cx))

        return ZStack {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(width: width * zoom, height: height * zoom)
                .offset(
                    x: (0.5 - normalizedPoint.x) * width * zoom,
                    y: (0.5 - normalizedPoint.y) * height * zoom
                )
                .frame(width: loupeSize, height: loupeSize)
                .background(Color.black)
                .clipShape(Circle())

            Path { p in
                p.move(to: CGPoint(x: loupeSize / 2 - 14, y: loupeSize / 2))
                p.addLine(to: CGPoint(x: loupeSize / 2 + 14, y: loupeSize / 2))
                p.move(to: CGPoint(x: loupeSize / 2, y: loupeSize / 2 - 14))
                p.addLine(to: CGPoint(x: loupeSize / 2, y: loupeSize / 2 + 14))
            }
            .stroke(Color.cyan, lineWidth: 1.5)
            .frame(width: loupeSize, height: loupeSize)

            Circle()
                .stroke(Color.white, lineWidth: 2.5)
                .overlay(Circle().stroke(Color.cyan, lineWidth: 1))
                .frame(width: loupeSize, height: loupeSize)
        }
        .shadow(color: .black.opacity(0.45), radius: 8, x: 0, y: 4)
        .position(x: targetX, y: targetY)
    }
}

private struct EditableBoardPreview: View {
    let board: GoBoard
    let onTap: (BoardPoint) -> Void

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let margin = side * 0.06
            let cell = (side - margin * 2) / CGFloat(max(1, board.size - 1))

            Canvas { context, _ in
                let rect = CGRect(x: 0, y: 0, width: side, height: side)
                context.fill(Path(roundedRect: rect, cornerRadius: 10), with: .color(Color(red: 0.86, green: 0.69, blue: 0.41)))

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
                SpatialTapGesture()
                    .onEnded { value in
                        let originX = (geo.size.width - side) / 2
                        let originY = (geo.size.height - side) / 2
                        let lx = value.location.x - originX - margin
                        let ly = value.location.y - originY - margin
                        let gx = Int((lx / cell).rounded())
                        let gy = Int((ly / cell).rounded())
                        guard gx >= 0, gx < board.size, gy >= 0, gy < board.size else { return }
                        onTap(BoardPoint(x: gx, y: gy))
                    }
            )
        }
    }
}
