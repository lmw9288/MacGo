import Foundation
@preconcurrency import Network
import Observation
#if canImport(UIKit)
import UIKit
#endif

@MainActor
@Observable
public final class LANMatchManager {
    public enum Role: Equatable, Sendable {
        case none
        case host
        case guest
    }

    public enum ConnectionState: Equatable, Sendable {
        case idle
        case hosting(port: UInt16)
        case connecting(String)
        case connected(peerName: String)
        case failed(String)

        public var isConnected: Bool {
            if case .connected = self { return true }
            return false
        }
    }

    public struct DiscoveredRoom: Identifiable, Hashable, Sendable {
        public let id: String
        public let name: String
        let endpoint: NWEndpoint

        public static func == (lhs: DiscoveredRoom, rhs: DiscoveredRoom) -> Bool {
            lhs.id == rhs.id && lhs.name == rhs.name
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(id)
            hasher.combine(name)
        }
    }

    public private(set) var role: Role = .none
    public private(set) var state: ConnectionState = .idle
    public private(set) var discoveredRooms: [DiscoveredRoom] = []
    public private(set) var localIPAddresses: [String] = []
    public private(set) var peerName: String = "局域网对手"
    public private(set) var isBrowsing: Bool = false

    public var localDeviceName: String

    public var onPacketReceived: (@MainActor (LANPacket) -> Void)?
    public var onPeerConnected: (@MainActor (String) -> Void)?
    public var onDisconnected: (@MainActor (String?) -> Void)?

    private var listener: NWListener?
    private var browser: NWBrowser?
    private var connection: NWConnection?
    private var receiveBuffer = Data()
    private let networkQueue = DispatchQueue(label: "com.macgo.lan", qos: .userInitiated)

    public init() {
        #if os(macOS)
        self.localDeviceName = Host.current().localizedName ?? ProcessInfo.processInfo.hostName
        #elseif canImport(UIKit)
        self.localDeviceName = UIDevice.current.name
        #else
        self.localDeviceName = ProcessInfo.processInfo.hostName
        #endif
        refreshLocalIPs()
    }

    public func refreshLocalIPs() {
        localIPAddresses = LANNetworkInfo.localIPv4Addresses()
    }

    public func startHosting(roomName: String? = nil) {
        stopConnectionOnly()
        stopHosting()
        stopBrowsing()
        refreshLocalIPs()

        let advertisedName = (roomName?.trimmingCharacters(in: .whitespacesAndNewlines)).flatMap {
            $0.isEmpty ? nil : $0
        } ?? localDeviceName
        self.localDeviceName = advertisedName
        self.role = .host

        do {
            let params = NWParameters.tcp
            params.includePeerToPeer = true
            let listener = try NWListener(using: params)
            listener.service = NWListener.Service(name: advertisedName, type: "_macgo._tcp")

            listener.stateUpdateHandler = { [weak self] newState in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    switch newState {
                    case .ready:
                        let port = self.listener?.port?.rawValue ?? 0
                        if !self.state.isConnected {
                            self.state = .hosting(port: port)
                        }
                    case .failed(let err):
                        self.state = .failed("创建房间失败：\(err.localizedDescription)")
                        self.stopHosting()
                    case .cancelled:
                        if case .hosting = self.state {
                            self.state = .idle
                        }
                    default:
                        break
                    }
                }
            }

            listener.newConnectionHandler = { [weak self] incoming in
                Task { @MainActor [weak self] in
                    self?.acceptIncomingConnection(incoming)
                }
            }

            self.listener = listener
            listener.start(queue: networkQueue)
        } catch {
            self.role = .none
            self.state = .failed("无法启动内网监听：\(error.localizedDescription)")
        }
    }

    public func startBrowsing() {
        stopBrowsing()
        refreshLocalIPs()

        let params = NWParameters.tcp
        params.includePeerToPeer = true
        let descriptor = NWBrowser.Descriptor.bonjour(type: "_macgo._tcp", domain: nil)
        let browser = NWBrowser(for: descriptor, using: params)

        browser.stateUpdateHandler = { [weak self] newState in
            Task { @MainActor [weak self] in
                guard let self else { return }
                switch newState {
                case .ready:
                    self.isBrowsing = true
                case .failed:
                    self.isBrowsing = false
                case .cancelled:
                    self.isBrowsing = false
                default:
                    break
                }
            }
        }

        browser.browseResultsChangedHandler = { [weak self] results, _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                var rooms: [DiscoveredRoom] = []
                for result in results {
                    if case .service(let name, _, _, _) = result.endpoint {
                        // Hide our own active Bonjour advertisement when hosting on the same device
                        if case .hosting = self.state, name == self.localDeviceName { continue }
                        rooms.append(
                            DiscoveredRoom(
                                id: "\(name)-\(String(describing: result.endpoint))",
                                name: name,
                                endpoint: result.endpoint
                            )
                        )
                    }
                }
                rooms.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
                self.discoveredRooms = rooms
            }
        }

        self.browser = browser
        browser.start(queue: networkQueue)
    }

    public func stopBrowsing() {
        browser?.cancel()
        browser = nil
        isBrowsing = false
        discoveredRooms = []
    }

    public func connect(to room: DiscoveredRoom) {
        stopHosting()
        stopConnectionOnly()
        role = .guest
        peerName = room.name
        state = .connecting(room.name)
        let conn = NWConnection(to: room.endpoint, using: tcpParameters())
        configureAndStart(conn, displayTarget: room.name)
    }

    public func connect(hostIP: String, port: UInt16) {
        let trimmedHost = hostIP.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedHost.isEmpty, let nwPort = NWEndpoint.Port(rawValue: port) else {
            state = .failed("请输入有效的内网 IP 和端口号")
            return
        }
        stopHosting()
        stopConnectionOnly()
        role = .guest
        peerName = trimmedHost
        state = .connecting("\(trimmedHost):\(port)")
        let endpoint = NWEndpoint.hostPort(host: NWEndpoint.Host(trimmedHost), port: nwPort)
        let conn = NWConnection(to: endpoint, using: tcpParameters())
        configureAndStart(conn, displayTarget: "\(trimmedHost):\(port)")
    }

    public func send(_ packet: LANPacket) {
        guard let connection else { return }
        guard let data = try? LANCodec.encodeLine(packet) else { return }
        connection.send(content: data, completion: .contentProcessed { [weak self] error in
            if let error {
                Task { @MainActor [weak self] in
                    self?.handleDisconnect(reason: "发送失败：\(error.localizedDescription)")
                }
            }
        })
    }

    public func disconnect(notify: Bool = true) {
        stopHosting()
        stopBrowsing()
        stopConnectionOnly()
        let wasConnected = state.isConnected
        role = .none
        state = .idle
        if notify && wasConnected {
            onDisconnected?(nil)
        }
    }

    // MARK: - Private

    private func tcpParameters() -> NWParameters {
        let params = NWParameters.tcp
        params.includePeerToPeer = true
        return params
    }

    private func stopHosting() {
        listener?.cancel()
        listener = nil
    }

    private func stopConnectionOnly() {
        connection?.cancel()
        connection = nil
        receiveBuffer.removeAll(keepingCapacity: false)
    }

    private func acceptIncomingConnection(_ incoming: NWConnection) {
        stopConnectionOnly()
        stopHosting()
        stopBrowsing()
        configureAndStart(incoming, displayTarget: "局域网玩家")
    }

    private func configureAndStart(_ conn: NWConnection, displayTarget: String) {
        self.connection = conn
        self.receiveBuffer.removeAll(keepingCapacity: false)

        conn.stateUpdateHandler = { [weak self] newState in
            Task { @MainActor [weak self] in
                guard let self, self.connection === conn else { return }
                switch newState {
                case .ready:
                    self.state = .connected(peerName: self.peerName)
                    self.send(.hello(name: self.localDeviceName))
                    self.onPeerConnected?(self.peerName)
                    self.receiveNext(on: conn)
                case .waiting(let err):
                    if !self.state.isConnected {
                        self.state = .connecting("\(displayTarget) (\(err.localizedDescription))")
                    }
                case .failed(let err):
                    self.handleDisconnect(reason: "连接中断：\(err.localizedDescription)")
                case .cancelled:
                    break
                default:
                    break
                }
            }
        }
        conn.start(queue: networkQueue)
    }

    private func receiveNext(on conn: NWConnection) {
        conn.receive(minimumIncompleteLength: 1, maximumLength: 65536) { [weak self] content, _, isComplete, error in
            Task { @MainActor [weak self] in
                guard let self, self.connection === conn else { return }
                if let content, !content.isEmpty {
                    self.receiveBuffer.append(content)
                    let packets = LANCodec.decodeLines(from: &self.receiveBuffer)
                    for packet in packets {
                        if case .hello(let name) = packet {
                            self.peerName = name
                            self.state = .connected(peerName: name)
                        }
                        self.onPacketReceived?(packet)
                    }
                }
                if isComplete || error != nil {
                    self.handleDisconnect(reason: error?.localizedDescription ?? "对方已断开联机")
                } else {
                    self.receiveNext(on: conn)
                }
            }
        }
    }

    public func updatePeerName(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        peerName = trimmed
        if state.isConnected {
            state = .connected(peerName: trimmed)
        }
    }

    private func handleDisconnect(reason: String) {
        let wasActive = state != .idle
        stopHosting()
        stopConnectionOnly()
        role = .none
        state = .failed(reason)
        if wasActive {
            onDisconnected?(reason)
        }
    }
}
