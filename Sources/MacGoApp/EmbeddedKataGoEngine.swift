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

    func generateMove(for game: GoGame, color: StoneColor, difficulty: AIDifficulty) throws -> Move {
        let handle = try ensureHandle()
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

        let rc = setupX.withUnsafeBufferPointer { sxPtr in
            setupY.withUnsafeBufferPointer { syPtr in
                setupColor.withUnsafeBufferPointer { scPtr in
                    histX.withUnsafeBufferPointer { hxPtr in
                        histY.withUnsafeBufferPointer { hyPtr in
                            histColor.withUnsafeBufferPointer { hcPtr in
                                katago_genmove(
                                    handle,
                                    Int32(size),
                                    game.komi,
                                    sxPtr.baseAddress,
                                    syPtr.baseAddress,
                                    scPtr.baseAddress,
                                    Int32(setupX.count),
                                    hxPtr.baseAddress,
                                    hyPtr.baseAddress,
                                    hcPtr.baseAddress,
                                    Int32(histX.count),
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
}
#endif
