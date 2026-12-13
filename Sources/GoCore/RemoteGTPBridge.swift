import Foundation
@preconcurrency import Network
import Observation

public enum RemoteGTPConstants {
    public static let serviceType = "_macgogtp._tcp"
    public static let defaultPort: UInt16 = 47832
}

public struct RemoteGTPMove: Codable, Sendable {
    public let color: String
    public let coord: String

    public init(color: String, coord: String) {
        self.color = color
        self.coord = coord
    }
}

public struct RemoteGTPRequest: Codable, Sendable {
    public let boardSize: Int
    public let komi: Double
    public let handicap: Int
    public let setupBlack: [String]
    public let setupWhite: [String]
    public let moves: [RemoteGTPMove]
    public let genColor: String
    public let difficulty: AIDifficulty

    public init(game: GoGame, color: StoneColor, difficulty: AIDifficulty) {
        let size = game.boardSize.rawValue
        self.boardSize = size
        self.komi = game.komi
        self.handicap = game.handicap

        var blacks: [String] = []
        var whites: [String] = []
        if let setup = game.initialSetupBoard {
            for y in 0..<size {
                for x in 0..<size {
                    let pt = BoardPoint(x: x, y: y)
                    if let c = setup[pt] {
                        let gtp = pt.toGTP(boardSize: size)
                        if c == .black {
                            blacks.append(gtp)
                        } else {
                            whites.append(gtp)
                        }
                    }
                }
            }
        }
        self.setupBlack = blacks
        self.setupWhite = whites
        self.moves = game.history.compactMap { record in
            let c = record.color == .black ? "B" : "W"
            switch record.move {
            case .play(let pt):
                return RemoteGTPMove(color: c, coord: pt.toGTP(boardSize: size))
            case .pass:
                return RemoteGTPMove(color: c, coord: "pass")
            case .resign:
                return nil
            }
        }
        self.genColor = color == .black ? "B" : "W"
        self.difficulty = difficulty
    }
}

public struct RemoteGTPResponse: Codable, Sendable {
    public let ok: Bool
    public let move: String?
    public let error: String?
    public let engineName: String?

    public init(ok: Bool, move: String? = nil, error: String? = nil, engineName: String? = nil) {
        self.ok = ok
        self.move = move
        self.error = error
        self.engineName = engineName
    }
}

private enum RemoteGTPFraming {
    static func encode<T: Encodable>(_ value: T) throws -> Data {
        let payload = try JSONEncoder().encode(value)
        var length = UInt32(payload.count).bigEndian
        var frame = Data(bytes: &length, count: 4)
        frame.append(payload)
        return frame
    }

    static func sendFrame(_ data: Data, on connection: NWConnection) async throws {
        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
            connection.send(content: data, completion: .contentProcessed { err in
                if let err {
                    cont.resume(throwing: err)
                } else {
                    cont.resume(returning: ())
                }
            })
        }
    }

    static func receiveExactly(_ count: Int, on connection: NWConnection) async throws -> Data {
        var buffer = Data()
        while buffer.count < count {
            let remaining = count - buffer.count
            let chunk: Data = try await withCheckedThrowingContinuation { cont in
                connection.receive(minimumIncompleteLength: 1, maximumLength: remaining) { data, _, isComplete, err in
                    if let err {
                        cont.resume(throwing: err)
                        return
                    }
                    if let data, !data.isEmpty {
                        cont.resume(returning: data)
                        return
                    }
                    if isComplete {
                        cont.resume(throwing: GTPEngineError.processFailed("远端 KataGo 连接已关闭"))
                        return
                    }
                    cont.resume(returning: Data())
                }
            }
            if chunk.isEmpty {
                throw GTPEngineError.processFailed("远端 KataGo 未返回数据")
            }
            buffer.append(chunk)
        }
        return buffer
    }

    static func receiveFrame<T: Decodable>(_ type: T.Type, on connection: NWConnection) async throws -> T {
        let lenData = try await receiveExactly(4, on: connection)
        let length = lenData.withUnsafeBytes { $0.load(as: UInt32.self).bigEndian }
        guard length > 0, length < 4 * 1024 * 1024 else {
            throw GTPEngineError.invalidResponse("远端数据包长度异常：\(length)")
        }
        let payload = try await receiveExactly(Int(length), on: connection)
        return try JSONDecoder().decode(T.self, from: payload)
    }
}

public final class RemoteGTPEngine: GoEngine, @unchecked Sendable {
    public let endpoint: NWEndpoint
    public let difficulty: AIDifficulty
    public let serverDisplayName: String
    public var name: String { "KataGo(\(serverDisplayName))" }

    public init(endpoint: NWEndpoint, serverDisplayName: String, difficulty: AIDifficulty) {
        self.endpoint = endpoint
        self.serverDisplayName = serverDisplayName
        self.difficulty = difficulty
    }

    public func generateMove(for game: GoGame, color: StoneColor) async throws -> Move {
        let req = RemoteGTPRequest(game: game, color: color, difficulty: difficulty)
        let frame = try RemoteGTPFraming.encode(req)
        let size = game.boardSize.rawValue
        let endpoint = self.endpoint

        return try await withThrowingTaskGroup(of: Move.self) { group in
            group.addTask {
                let params = NWParameters.tcp
                let connection = NWConnection(to: endpoint, using: params)
                let queue = DispatchQueue(label: "com.macgo.remotegtp.client.\(UUID().uuidString)")

                defer { connection.cancel() }

                try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
                    final class ResumeBox: @unchecked Sendable {
                        var resumed = false
                    }
                    let box = ResumeBox()
                    connection.stateUpdateHandler = { state in
                        guard !box.resumed else { return }
                        switch state {
                        case .ready:
                            box.resumed = true
                            cont.resume(returning: ())
                        case .failed(let err):
                            box.resumed = true
                            cont.resume(throwing: err)
                        case .cancelled:
                            box.resumed = true
                            cont.resume(throwing: GTPEngineError.processFailed("远端 KataGo 连接已取消"))
                        default:
                            break
                        }
                    }
                    connection.start(queue: queue)
                }

                try await RemoteGTPFraming.sendFrame(frame, on: connection)
                let response = try await RemoteGTPFraming.receiveFrame(RemoteGTPResponse.self, on: connection)
                guard response.ok, let rawMove = response.move else {
                    throw GTPEngineError.processFailed(response.error ?? "Mac 端 KataGo 未返回着法")
                }

                let token = rawMove.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
                if token == "PASS" { return .pass }
                if token == "RESIGN" { return .resign }
                if let pt = BoardPoint.fromGTP(token, boardSize: size) {
                    return .play(pt)
                }
                throw GTPEngineError.invalidResponse(rawMove)
            }

            group.addTask {
                try await Task.sleep(for: .seconds(25))
                throw GTPEngineError.processFailed("连接 Mac 端 KataGo 超时，请确认 Mac 端已开启且在同一局域网")
            }

            let first = try await group.next()!
            group.cancelAll()
            return first
        }
    }
}

@MainActor
@Observable
public final class RemoteGTPClient {
    public struct DiscoveredServer: Identifiable, Hashable, Sendable {
        public let id: String
        public let name: String
        public let endpoint: NWEndpoint

        public static func == (lhs: DiscoveredServer, rhs: DiscoveredServer) -> Bool {
            lhs.id == rhs.id && lhs.name == rhs.name
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(id)
            hasher.combine(name)
        }
    }

    public private(set) var discoveredServers: [DiscoveredServer] = []
    public private(set) var isBrowsing: Bool = false

    private var browser: NWBrowser?

    public init() {}

    public func startBrowsing() {
        guard browser == nil else { return }
        let params = NWParameters.tcp
        params.includePeerToPeer = true
        let descriptor = NWBrowser.Descriptor.bonjour(type: RemoteGTPConstants.serviceType, domain: nil)
        let browser = NWBrowser(for: descriptor, using: params)
        browser.stateUpdateHandler = { [weak self] state in
            Task { @MainActor [weak self] in
                guard let self else { return }
                switch state {
                case .ready:
                    self.isBrowsing = true
                case .failed, .cancelled:
                    self.isBrowsing = false
                default:
                    break
                }
            }
        }
        browser.browseResultsChangedHandler = { [weak self] results, _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.discoveredServers = results.compactMap { result in
                    guard case let .service(name, _, _, _) = result.endpoint else { return nil }
                    return DiscoveredServer(id: name, name: name, endpoint: result.endpoint)
                }
                .sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
            }
        }
        self.browser = browser
        browser.start(queue: .main)
    }

    public func stopBrowsing() {
        browser?.cancel()
        browser = nil
        isBrowsing = false
    }

    public func resolvedEndpoint(manualHost: String) -> (endpoint: NWEndpoint, displayName: String)? {
        let trimmed = manualHost.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            let parts = trimmed.split(separator: ":", maxSplits: 1).map(String.init)
            let host = parts[0]
            let port = parts.count > 1 ? (UInt16(parts[1]) ?? RemoteGTPConstants.defaultPort) : RemoteGTPConstants.defaultPort
            if let nwPort = NWEndpoint.Port(rawValue: port) {
                return (NWEndpoint.hostPort(host: NWEndpoint.Host(host), port: nwPort), "\(host):\(port)")
            }
        }
        if let first = discoveredServers.first {
            return (first.endpoint, first.name)
        }
        return nil
    }
}

public struct UnreachableRemoteKataGoEngine: GoEngine {
    public var name: String { "KataGo(未连接)" }
    public init() {}
    public func generateMove(for game: GoGame, color: StoneColor) async throws -> Move {
        throw GTPEngineError.processFailed("未连接到 Mac 端 KataGo：请确认 Mac 已打开 MacGo 且在同一局域网，或先切换回「内置 AI」。")
    }
}

#if os(macOS)
@MainActor
@Observable
public final class RemoteGTPServer {
    public private(set) var isRunning: Bool = false
    public private(set) var port: UInt16 = RemoteGTPConstants.defaultPort
    public private(set) var lastError: String?
    public private(set) var handledRequestCount: Int = 0

    private var listener: NWListener?
    private var configProvider: (@MainActor () -> (executablePath: String, baseArguments: [String]))?

    public init() {}

    public func start(configProvider: @escaping @MainActor () -> (executablePath: String, baseArguments: [String])) {
        self.configProvider = configProvider
        guard listener == nil else { return }

        do {
            let params = NWParameters.tcp
            params.includePeerToPeer = true
            let desiredPort = NWEndpoint.Port(rawValue: RemoteGTPConstants.defaultPort) ?? .any
            let listener = try NWListener(using: params, on: desiredPort)
            let hostName = Host.current().localizedName ?? "Mac"
            listener.service = NWListener.Service(name: "\(hostName) KataGo", type: RemoteGTPConstants.serviceType)
            listener.stateUpdateHandler = { [weak self] state in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    switch state {
                    case .ready:
                        self.isRunning = true
                        self.port = listener.port?.rawValue ?? RemoteGTPConstants.defaultPort
                        self.lastError = nil
                    case .failed(let err):
                        self.isRunning = false
                        self.lastError = err.localizedDescription
                        self.listener = nil
                    case .cancelled:
                        self.isRunning = false
                        self.listener = nil
                    default:
                        break
                    }
                }
            }
            listener.newConnectionHandler = { [weak self] connection in
                Task { @MainActor [weak self] in
                    self?.handleConnection(connection)
                }
            }
            self.listener = listener
            listener.start(queue: .main)
        } catch {
            self.lastError = error.localizedDescription
        }
    }

    public func stop() {
        listener?.cancel()
        listener = nil
        isRunning = false
    }

    private func handleConnection(_ connection: NWConnection) {
        let queue = DispatchQueue(label: "com.macgo.remotegtp.server.\(UUID().uuidString)")
        connection.start(queue: queue)
        Task {
            defer { connection.cancel() }
            do {
                let request = try await RemoteGTPFraming.receiveFrame(RemoteGTPRequest.self, on: connection)
                let response = await self.processRequest(request)
                let frame = try RemoteGTPFraming.encode(response)
                try await RemoteGTPFraming.sendFrame(frame, on: connection)
            } catch {
                let errResp = RemoteGTPResponse(ok: false, error: error.localizedDescription)
                if let frame = try? RemoteGTPFraming.encode(errResp) {
                    try? await RemoteGTPFraming.sendFrame(frame, on: connection)
                }
            }
        }
    }

    private func processRequest(_ request: RemoteGTPRequest) async -> RemoteGTPResponse {
        guard let provider = configProvider else {
            return RemoteGTPResponse(ok: false, error: "Mac 端未配置 KataGo 服务")
        }
        let config = provider()
        guard FileManager.default.isExecutableFile(atPath: config.executablePath) else {
            return RemoteGTPResponse(ok: false, error: "Mac 端未找到可执行文件：\(config.executablePath)")
        }

        guard let boardSize = BoardSize(rawValue: request.boardSize) else {
            return RemoteGTPResponse(ok: false, error: "不支持的棋盘规格：\(request.boardSize)")
        }

        var game = GoGame(boardSize: boardSize, komi: request.komi, handicap: request.handicap)
        if !request.setupBlack.isEmpty || !request.setupWhite.isEmpty {
            var setupBoard = GoBoard(size: boardSize.rawValue)
            for token in request.setupBlack {
                if let pt = BoardPoint.fromGTP(token, boardSize: boardSize.rawValue) {
                    setupBoard.placeSetupStone(at: pt, color: .black)
                }
            }
            for token in request.setupWhite {
                if let pt = BoardPoint.fromGTP(token, boardSize: boardSize.rawValue) {
                    setupBoard.placeSetupStone(at: pt, color: .white)
                }
            }
            let firstColor: StoneColor = request.genColor == "W" ? .white : .black
            game.loadSetupBoard(setupBoard, nextTurn: firstColor)
        }

        for mv in request.moves {
            let color: StoneColor = mv.color == "W" ? .white : .black
            if game.currentTurn != color {
                game.setTurn(color)
            }
            if mv.coord.lowercased() == "pass" {
                try? game.play(move: .pass)
            } else if let pt = BoardPoint.fromGTP(mv.coord, boardSize: boardSize.rawValue) {
                try? game.play(move: .play(pt))
            }
        }

        let targetColor: StoneColor = request.genColor == "W" ? .white : .black
        let args = GTPEngine.resolvedArguments(
            baseArguments: config.baseArguments,
            executablePath: config.executablePath,
            difficulty: request.difficulty
        )
        let engine = GTPEngine(executablePath: config.executablePath, arguments: args)
        do {
            let move = try await engine.generateMove(for: game, color: targetColor)
            handledRequestCount += 1
            let moveStr: String
            switch move {
            case .play(let pt):
                moveStr = pt.toGTP(boardSize: boardSize.rawValue)
            case .pass:
                moveStr = "pass"
            case .resign:
                moveStr = "resign"
            }
            return RemoteGTPResponse(ok: true, move: moveStr, engineName: engine.name)
        } catch {
            return RemoteGTPResponse(ok: false, error: error.localizedDescription)
        }
    }
}
#endif
