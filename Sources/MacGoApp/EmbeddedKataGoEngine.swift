import Foundation
import GoCore

#if os(iOS) && canImport(KataGoBridge)
import KataGoBridge

private final class EmbeddedKataGoRuntime: @unchecked Sendable {
    static let shared = EmbeddedKataGoRuntime()

    private let lock = NSLock()
    private var handle: OpaquePointer?

    private init() {}

    static var modelPath: String? {
        Bundle.main.path(forResource: "katago_b6c96", ofType: "txt.gz")
    }

    private func ensureHandle() throws -> OpaquePointer {
        lock.lock()
        defer { lock.unlock() }

        if let handle {
            return handle
        }
        guard let modelPath = Self.modelPath else {
            throw GTPEngineError.executableNotFound("katago_b6c96.txt.gz")
        }

        var errBuf = [CChar](repeating: 0, count: 512)
        let threads = max(1, min(4, ProcessInfo.processInfo.processorCount / 2))
        guard let created = katago_create_engine(modelPath, Int32(threads), &errBuf, Int32(errBuf.count)) else {
            let msg = String(cString: errBuf)
            throw GTPEngineError.processFailed(msg.isEmpty ? "无法初始化内置 KataGo 引擎" : msg)
        }
        self.handle = created
        return created
    }

    private struct BoardBuffers {
        let size: Int32
        let setupX: [Int32]
        let setupY: [Int32]
        let setupColor: [Int32]
        let histX: [Int32]
        let histY: [Int32]
        let histColor: [Int32]
    }

    private func makeBoardBuffers(for game: GoGame) -> BoardBuffers {
        let size = game.boardSize.rawValue
        var setupX: [Int32] = []
        var setupY: [Int32] = []
        var setupColor: [Int32] = []
        if let setup = game.initialSetupBoard {
            for y in 0..<size {
                for x in 0..<size {
                    let pt = BoardPoint(x: x, y: y)
                    if let c = setup[pt] {
                        setupX.append(Int32(x))
                        setupY.append(Int32(y))
                        setupColor.append(c == .white ? 2 : 1)
                    }
                }
            }
        }

        var histX: [Int32] = []
        var histY: [Int32] = []
        var histColor: [Int32] = []
        for record in game.history {
            let c: Int32 = record.color == .white ? 2 : 1
            switch record.move {
            case .play(let pt):
                histX.append(Int32(pt.x))
                histY.append(Int32(pt.y))
                histColor.append(c)
            case .pass:
                histX.append(-1)
                histY.append(-1)
                histColor.append(c)
            case .resign:
                break
            }
        }

        return BoardBuffers(
            size: Int32(size),
            setupX: setupX,
            setupY: setupY,
            setupColor: setupColor,
            histX: histX,
            histY: histY,
            histColor: histColor
        )
    }

    func generateMove(for game: GoGame, color: StoneColor, difficulty: AIDifficulty) throws -> Move {
        let handle = try ensureHandle()
        let buf = makeBoardBuffers(for: game)

        let (visits, playouts, maxTime, tempEarly, tempLate): (Int32, Int32, Double, Double, Double) = {
            switch difficulty {
            case .beginner:
                return (1, 1, 1.0, 0.85, 0.50)
            case .intermediate:
                return (12, 0, 1.5, 0.45, 0.25)
            case .advanced:
                return (60, 0, 3.0, 0.25, 0.10)
            }
        }()

        var outX: Int32 = -1
        var outY: Int32 = -1
        var errBuf = [CChar](repeating: 0, count: 512)

        let rc = buf.setupX.withUnsafeBufferPointer { sxPtr in
            buf.setupY.withUnsafeBufferPointer { syPtr in
                buf.setupColor.withUnsafeBufferPointer { scPtr in
                    buf.histX.withUnsafeBufferPointer { hxPtr in
                        buf.histY.withUnsafeBufferPointer { hyPtr in
                            buf.histColor.withUnsafeBufferPointer { hcPtr in
                                katago_genmove(
                                    handle,
                                    buf.size,
                                    game.komi,
                                    sxPtr.baseAddress,
                                    syPtr.baseAddress,
                                    scPtr.baseAddress,
                                    Int32(buf.setupX.count),
                                    hxPtr.baseAddress,
                                    hyPtr.baseAddress,
                                    hcPtr.baseAddress,
                                    Int32(buf.histX.count),
                                    color == .white ? 2 : 1,
                                    visits,
                                    playouts,
                                    maxTime,
                                    tempEarly,
                                    tempLate,
                                    &outX,
                                    &outY,
                                    &errBuf,
                                    Int32(errBuf.count)
                                )
                            }
                        }
                    }
                }
            }
        }

        switch rc {
        case 0:
            return .play(BoardPoint(x: Int(outX), y: Int(outY)))
        case 1:
            return .pass
        case 2:
            return .resign
        default:
            let msg = String(cString: errBuf)
            throw GTPEngineError.processFailed(msg.isEmpty ? "KataGo 计算失败" : msg)
        }
    }

    func analyzeAndContinue(for game: GoGame, maxMoves: Int) throws -> GTPPhotoAnalysisResult {
        let handle = try ensureHandle()
        let buf = makeBoardBuffers(for: game)
        let sizeInt = Int(buf.size)
        let deadCapacity = sizeInt * sizeInt
        let contLimit = max(0, min(20, maxMoves))

        var whiteLead: Double = 0.0
        var deadX = [Int32](repeating: 0, count: deadCapacity)
        var deadY = [Int32](repeating: 0, count: deadCapacity)
        var deadCount: Int32 = 0
        var contX = [Int32](repeating: -1, count: max(1, contLimit))
        var contY = [Int32](repeating: -1, count: max(1, contLimit))
        var contColor = [Int32](repeating: 1, count: max(1, contLimit))
        var contCount: Int32 = 0
        var errBuf = [CChar](repeating: 0, count: 512)

        let rc = buf.setupX.withUnsafeBufferPointer { sxPtr in
            buf.setupY.withUnsafeBufferPointer { syPtr in
                buf.setupColor.withUnsafeBufferPointer { scPtr in
                    buf.histX.withUnsafeBufferPointer { hxPtr in
                        buf.histY.withUnsafeBufferPointer { hyPtr in
                            buf.histColor.withUnsafeBufferPointer { hcPtr in
                                deadX.withUnsafeMutableBufferPointer { dxPtr in
                                    deadY.withUnsafeMutableBufferPointer { dyPtr in
                                        contX.withUnsafeMutableBufferPointer { cxPtr in
                                            contY.withUnsafeMutableBufferPointer { cyPtr in
                                                contColor.withUnsafeMutableBufferPointer { ccPtr in
                                                    katago_analyze_and_continue(
                                                        handle,
                                                        buf.size,
                                                        game.komi,
                                                        sxPtr.baseAddress,
                                                        syPtr.baseAddress,
                                                        scPtr.baseAddress,
                                                        Int32(buf.setupX.count),
                                                        hxPtr.baseAddress,
                                                        hyPtr.baseAddress,
                                                        hcPtr.baseAddress,
                                                        Int32(buf.histX.count),
                                                        game.currentTurn == .white ? 2 : 1,
                                                        36,
                                                        Int32(contLimit),
                                                        &whiteLead,
                                                        dxPtr.baseAddress,
                                                        dyPtr.baseAddress,
                                                        Int32(deadCapacity),
                                                        &deadCount,
                                                        contLimit > 0 ? cxPtr.baseAddress : nil,
                                                        contLimit > 0 ? cyPtr.baseAddress : nil,
                                                        contLimit > 0 ? ccPtr.baseAddress : nil,
                                                        &contCount,
                                                        &errBuf,
                                                        Int32(errBuf.count)
                                                    )
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        guard rc == 0 else {
            let msg = String(cString: errBuf)
            throw GTPEngineError.processFailed(msg.isEmpty ? "KataGo 死活分析失败" : msg)
        }

        var deadStones = Set<BoardPoint>()
        for i in 0..<Int(deadCount) {
            deadStones.insert(BoardPoint(x: Int(deadX[i]), y: Int(deadY[i])))
        }

        let scoreText: String
        if abs(whiteLead) < 0.05 {
            scoreText = "和棋"
        } else if whiteLead > 0 {
            scoreText = String(format: "白胜 %.1f 目", whiteLead)
        } else {
            scoreText = String(format: "黑胜 %.1f 目", -whiteLead)
        }

        var continuation: [(color: StoneColor, move: Move)] = []
        for i in 0..<Int(contCount) {
            let color: StoneColor = contColor[i] == 2 ? .white : .black
            let x = Int(contX[i])
            let y = Int(contY[i])
            let move: Move = (x < 0 || y < 0) ? .pass : .play(BoardPoint(x: x, y: y))
            continuation.append((color, move))
        }

        return GTPPhotoAnalysisResult(
            scoreText: scoreText,
            deadStones: deadStones,
            continuation: continuation
        )
    }
}

final class EmbeddedKataGoEngine: GoEngine, @unchecked Sendable {
    let difficulty: AIDifficulty
    var name: String { "KataGo(离线)" }

    static var isAvailable: Bool {
        EmbeddedKataGoRuntime.modelPath != nil
    }

    init(difficulty: AIDifficulty) {
        self.difficulty = difficulty
    }

    func generateMove(for game: GoGame, color: StoneColor) async throws -> Move {
        let difficulty = self.difficulty
        return try await Task.detached(priority: .userInitiated) {
            try EmbeddedKataGoRuntime.shared.generateMove(for: game, color: color, difficulty: difficulty)
        }.value
    }

    func analyzeAndContinue(for game: GoGame, maxMoves: Int) async throws -> GTPPhotoAnalysisResult {
        try await Task.detached(priority: .userInitiated) {
            try EmbeddedKataGoRuntime.shared.analyzeAndContinue(for: game, maxMoves: maxMoves)
        }.value
    }
}
#endif
