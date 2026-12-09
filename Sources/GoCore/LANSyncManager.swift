import Foundation
@preconcurrency import Network
import Observation
#if canImport(UIKit)
import UIKit
#endif

public struct SyncGameRecord: Codable, Equatable, Sendable {
    public let id: UUID
    public var updatedAt: Date
    public let boardSize: BoardSize
    public let humanColor: StoneColor
    public let opponentName: String
    public var moveCount: Int
    public var resultText: String
    public var sgf: String
    public var isPhotoRecord: Bool
    public var isScoring: Bool
    public var photoFilename: String?
    public var photoQuad: BoardQuad?
    public var blackName: String?
    public var whiteName: String?
    public var scoreDetail: String?
    public var deadStones: [BoardPoint]
    public var gameModeRaw: String?
    public var photoJPEGData: Data?

    public init(
        id: UUID,
        updatedAt: Date,
        boardSize: BoardSize,
        humanColor: StoneColor,
        opponentName: String,
        moveCount: Int,
        resultText: String,
        sgf: String,
        isPhotoRecord: Bool = false,
        isScoring: Bool = false,
        photoFilename: String? = nil,
        photoQuad: BoardQuad? = nil,
        blackName: String? = nil,
        whiteName: String? = nil,
        scoreDetail: String? = nil,
        deadStones: [BoardPoint] = [],
        gameModeRaw: String? = nil,
        photoJPEGData: Data? = nil
    ) {
        self.id = id
        self.updatedAt = updatedAt
        self.boardSize = boardSize
        self.humanColor = humanColor
        self.opponentName = opponentName
        self.moveCount = moveCount
        self.resultText = resultText
        self.sgf = sgf
        self.isPhotoRecord = isPhotoRecord
        self.isScoring = isScoring
        self.photoFilename = photoFilename
        self.photoQuad = photoQuad
        self.blackName = blackName
        self.whiteName = whiteName
        self.scoreDetail = scoreDetail
        self.deadStones = deadStones
        self.gameModeRaw = gameModeRaw
        self.photoJPEGData = photoJPEGData
    }
}

public struct SyncProgress: Codable, Equatable, Sendable {
    public var completedLessonIDs: [String]
    public var solvedPuzzleIDs: [String]
    public var mistakePuzzleIDs: [String]
    public var studiedClassicGameIDs: [String]
    public var puzzleStreak: Int

    public init(
        completedLessonIDs: [String] = [],
        solvedPuzzleIDs: [String] = [],
        mistakePuzzleIDs: [String] = [],
        studiedClassicGameIDs: [String] = [],
        puzzleStreak: Int = 0
    ) {
        self.completedLessonIDs = completedLessonIDs
        self.solvedPuzzleIDs = solvedPuzzleIDs
        self.mistakePuzzleIDs = mistakePuzzleIDs
        self.studiedClassicGameIDs = studiedClassicGameIDs
        self.puzzleStreak = puzzleStreak
    }
}

public struct SyncSnapshot: Codable, Equatable, Sendable {
    public let deviceID: String
    public let deviceName: String
    public let generatedAt: Date
    public var progress: SyncProgress
    public var records: [SyncGameRecord]

    public init(
        deviceID: String,
        deviceName: String,
        generatedAt: Date = Date(),
        progress: SyncProgress,
        records: [SyncGameRecord]
    ) {
        self.deviceID = deviceID
        self.deviceName = deviceName
        self.generatedAt = generatedAt
        self.progress = progress
        self.records = records
    }
}

public enum LANSyncCodec {
    private static let maxPayloadBytes = 32 * 1024 * 1024

    public static func encodeFrame(_ snapshot: SyncSnapshot) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let jsonData = try encoder.encode(snapshot)
        var frame = Data(capacity: 4 + jsonData.count)
        var length = UInt32(jsonData.count).bigEndian
        withUnsafeBytes(of: &length) { frame.append(contentsOf: $0) }
        frame.append(jsonData)
        return frame
    }

    public static func decodeFrames(from buffer: inout Data) -> [SyncSnapshot] {
        var results: [SyncSnapshot] = []
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        while buffer.count >= 4 {
            let lengthBytes = buffer.prefix(4)
            let length = lengthBytes.reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
            if length == 0 || length > UInt32(maxPayloadBytes) {
                buffer.removeAll(keepingCapacity: false)
                break
            }
            let totalNeeded = 4 + Int(length)
            guard buffer.count >= totalNeeded else { break }

            let payload = buffer.subdata(in: 4..<totalNeeded)
            buffer.removeSubrange(0..<totalNeeded)
            if let snapshot = try? decoder.decode(SyncSnapshot.self, from: payload) {
                results.append(snapshot)
            }
        }
        return results
    }
}

public struct LANSyncMergeResult: Equatable, Sendable {
    public let progress: SyncProgress
    public let records: [SyncGameRecord]
    public let addedRecords: Int
    public let updatedRecords: Int
}

public enum LANSyncMerge {
    public static func merge(local: SyncSnapshot, remote: SyncSnapshot) -> LANSyncMergeResult {
        let mergedLessons = Array(Set(local.progress.completedLessonIDs).union(remote.progress.completedLessonIDs)).sorted()
        let mergedSolvedSet = Set(local.progress.solvedPuzzleIDs).union(remote.progress.solvedPuzzleIDs)
        let mergedMistakes = Array(Set(local.progress.mistakePuzzleIDs).union(remote.progress.mistakePuzzleIDs).subtracting(mergedSolvedSet)).sorted()
        let mergedClassics = Array(Set(local.progress.studiedClassicGameIDs).union(remote.progress.studiedClassicGameIDs)).sorted()
        let mergedStreak = max(local.progress.puzzleStreak, remote.progress.puzzleStreak)

        let progress = SyncProgress(
            completedLessonIDs: mergedLessons,
            solvedPuzzleIDs: Array(mergedSolvedSet).sorted(),
            mistakePuzzleIDs: mergedMistakes,
            studiedClassicGameIDs: mergedClassics,
            puzzleStreak: mergedStreak
        )

        var byID: [UUID: SyncGameRecord] = [:]
        var added = 0
        var updated = 0

        for rec in local.records {
            byID[rec.id] = rec
        }

        for remoteRec in remote.records {
            if var existing = byID[remoteRec.id] {
                if remoteRec.updatedAt > existing.updatedAt {
                    var winner = remoteRec
                    if winner.photoJPEGData == nil {
                        winner.photoJPEGData = existing.photoJPEGData
                    }
                    byID[remoteRec.id] = winner
                    updated += 1
                } else if existing.photoJPEGData == nil, let remotePhoto = remoteRec.photoJPEGData {
                    existing.photoJPEGData = remotePhoto
                    byID[remoteRec.id] = existing
                    updated += 1
                }
            } else {
                byID[remoteRec.id] = remoteRec
                added += 1
            }
        }

        let sortedRecords = byID.values.sorted { $0.updatedAt > $1.updatedAt }
        return LANSyncMergeResult(
            progress: progress,
            records: sortedRecords,
            addedRecords: added,
            updatedRecords: updated
        )
    }
}

@MainActor
@Observable
public final class LANSyncManager {
    public struct DiscoveredPeer: Identifiable, Hashable, Sendable {
        public let id: String
        public let name: String
        let endpoint: NWEndpoint

        public static func == (lhs: DiscoveredPeer, rhs: DiscoveredPeer) -> Bool {
            lhs.id == rhs.id && lhs.name == rhs.name
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(id)
            hasher.combine(name)
        }
    }

    public static let serviceType = "_macgosync._tcp"

    public var autoSyncEnabled: Bool {
        didSet {
            UserDefaults.standard.set(autoSyncEnabled, forKey: "MacGo.LANSyncEnabled")
            if autoSyncEnabled {
                start()
            } else {
                stop()
            }
        }
    }

    public private(set) var isRunning = false
    public private(set) var isSyncing = false
    public private(set) var discoveredPeers: [DiscoveredPeer] = []
    public private(set) var lastSyncDate: Date?
    public private(set) var lastSyncSummary: String?

    public let localDeviceID: String
    public let localDeviceName: String

    public var snapshotProvider: (@MainActor () -> SyncSnapshot)?
    public var onApplyRemoteSnapshot: (@MainActor (SyncSnapshot) -> LANSyncMergeResult?)?

    private var listener: NWListener?
    private var browser: NWBrowser?
    private var lastAutoSyncByPeer: [String: Date] = [:]
    private var debounceTask: Task<Void, Never>?
    private let networkQueue = DispatchQueue(label: "com.macgo.lansync", qos: .utility)

    public init() {
        if let saved = UserDefaults.standard.string(forKey: "MacGo.SyncDeviceID"), !saved.isEmpty {
            self.localDeviceID = saved
        } else {
            let created = UUID().uuidString
            UserDefaults.standard.set(created, forKey: "MacGo.SyncDeviceID")
            self.localDeviceID = created
        }

        #if os(macOS)
        self.localDeviceName = Host.current().localizedName ?? ProcessInfo.processInfo.hostName
        #elseif canImport(UIKit)
        self.localDeviceName = UIDevice.current.name
        #else
        self.localDeviceName = ProcessInfo.processInfo.hostName
        #endif

        self.autoSyncEnabled = UserDefaults.standard.object(forKey: "MacGo.LANSyncEnabled") as? Bool ?? true
    }

    public func start() {
        guard autoSyncEnabled, !isRunning else { return }
        startListener()
        startBrowser()
        isRunning = true
    }

    public func stop() {
        debounceTask?.cancel()
        debounceTask = nil
        listener?.cancel()
        listener = nil
        browser?.cancel()
        browser = nil
        discoveredPeers = []
        isRunning = false
        isSyncing = false
    }

    public func notifyLocalDataChanged() {
        guard autoSyncEnabled, !discoveredPeers.isEmpty else { return }
        debounceTask?.cancel()
        debounceTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            guard !Task.isCancelled, let self else { return }
            self.syncWithAllPeers(force: true)
        }
    }

    public func syncNow() {
        if !isRunning {
            start()
        }
        syncWithAllPeers(force: true)
    }

    private func startListener() {
        do {
            let params = NWParameters.tcp
            params.includePeerToPeer = true
            let newListener = try NWListener(using: params)
            let serviceName = "\(localDeviceName)#\(localDeviceID.prefix(6))"
            newListener.service = NWListener.Service(name: serviceName, type: Self.serviceType)
            newListener.newConnectionHandler = { [weak self] conn in
                Task { @MainActor [weak self] in
                    self?.handleIncomingConnection(conn)
                }
            }
            newListener.start(queue: networkQueue)
            self.listener = newListener
        } catch {
            lastSyncSummary = "同步监听启动失败"
        }
    }

    private func startBrowser() {
        let params = NWParameters.tcp
        params.includePeerToPeer = true
        let newBrowser = NWBrowser(for: .bonjour(type: Self.serviceType, domain: nil), using: params)
        let ownSuffix = "#\(localDeviceID.prefix(6))"

        newBrowser.browseResultsChangedHandler = { [weak self] results, _ in
            let peers: [DiscoveredPeer] = results.compactMap { result in
                guard case let .service(name, _, _, _) = result.endpoint else { return nil }
                guard !name.hasSuffix(ownSuffix) else { return nil }
                let displayName = name.components(separatedBy: "#").first ?? name
                return DiscoveredPeer(id: name, name: displayName, endpoint: result.endpoint)
            }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }

            Task { @MainActor [weak self] in
                guard let self else { return }
                self.discoveredPeers = peers
                self.syncWithAllPeers(force: false)
            }
        }
        newBrowser.start(queue: networkQueue)
        self.browser = newBrowser
    }

    private func syncWithAllPeers(force: Bool) {
        let now = Date()
        for peer in discoveredPeers {
            if !force, let last = lastAutoSyncByPeer[peer.id], now.timeIntervalSince(last) < 25 {
                continue
            }
            lastAutoSyncByPeer[peer.id] = now
            sync(with: peer)
        }
    }

    private func sync(with peer: DiscoveredPeer) {
        guard let snapshot = snapshotProvider?() else { return }
        isSyncing = true

        let params = NWParameters.tcp
        params.includePeerToPeer = true
        let conn = NWConnection(to: peer.endpoint, using: params)

        conn.stateUpdateHandler = { [weak self] state in
            switch state {
            case .ready:
                guard let frame = try? LANSyncCodec.encodeFrame(snapshot) else {
                    conn.cancel()
                    return
                }
                conn.send(content: frame, completion: .contentProcessed { _ in })
                Self.receiveLoop(on: conn, bufferBox: SyncBufferBox()) { [weak self] remoteSnapshot in
                    Task { @MainActor [weak self] in
                        guard let self else { return }
                        if remoteSnapshot.deviceID != self.localDeviceID {
                            let result = self.onApplyRemoteSnapshot?(remoteSnapshot)
                            self.recordSyncSuccess(peerName: remoteSnapshot.deviceName, result: result)
                        }
                        self.isSyncing = false
                        conn.cancel()
                    }
                } onFailure: { [weak self] in
                    Task { @MainActor [weak self] in
                        self?.isSyncing = false
                        conn.cancel()
                    }
                }
            case .failed, .cancelled:
                Task { @MainActor [weak self] in
                    self?.isSyncing = false
                }
            default:
                break
            }
        }
        conn.start(queue: networkQueue)
    }

    private func handleIncomingConnection(_ conn: NWConnection) {
        conn.stateUpdateHandler = { [weak self] state in
            if case .ready = state {
                Self.receiveLoop(on: conn, bufferBox: SyncBufferBox()) { [weak self] remoteSnapshot in
                    Task { @MainActor [weak self] in
                        guard let self else { return }
                        guard remoteSnapshot.deviceID != self.localDeviceID else {
                            conn.cancel()
                            return
                        }
                        let result = self.onApplyRemoteSnapshot?(remoteSnapshot)
                        self.recordSyncSuccess(peerName: remoteSnapshot.deviceName, result: result)

                        if let reply = self.snapshotProvider?(),
                           let frame = try? LANSyncCodec.encodeFrame(reply) {
                            conn.send(content: frame, completion: .contentProcessed { _ in
                                conn.cancel()
                            })
                        } else {
                            conn.cancel()
                        }
                    }
                } onFailure: {
                    conn.cancel()
                }
            }
        }
        conn.start(queue: networkQueue)
    }

    private final class SyncBufferBox: @unchecked Sendable {
        var data = Data()
    }

    private func recordSyncSuccess(peerName: String, result: LANSyncMergeResult?) {
        lastSyncDate = Date()
        if let result, result.addedRecords > 0 || result.updatedRecords > 0 {
            lastSyncSummary = "已与 \(peerName) 同步（+\(result.addedRecords) / 更新 \(result.updatedRecords)）"
        } else {
            lastSyncSummary = "已与 \(peerName) 同步"
        }
    }

    private nonisolated static func receiveLoop(
        on conn: NWConnection,
        bufferBox: SyncBufferBox,
        onSnapshot: @escaping @Sendable (SyncSnapshot) -> Void,
        onFailure: @escaping @Sendable () -> Void
    ) {
        conn.receive(minimumIncompleteLength: 1, maximumLength: 256 * 1024) { data, _, isComplete, error in
            if let data, !data.isEmpty {
                bufferBox.data.append(data)
                let frames = LANSyncCodec.decodeFrames(from: &bufferBox.data)
                if let first = frames.first {
                    onSnapshot(first)
                    return
                }
            }
            if error != nil || isComplete {
                onFailure()
                return
            }
            receiveLoop(on: conn, bufferBox: bufferBox, onSnapshot: onSnapshot, onFailure: onFailure)
        }
    }
}
