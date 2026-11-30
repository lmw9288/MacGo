import Foundation
import GoCore

struct SavedGameRecord: Identifiable, Codable, Equatable {
    let id: UUID
    var updatedAt: Date
    let boardSize: BoardSize
    let humanColor: StoneColor
    let opponentName: String
    var moveCount: Int
    var resultText: String
    var sgf: String
}

@MainActor
@Observable
final class GameHistoryStore {
    private(set) var records: [SavedGameRecord] = []
    private let fileURL: URL
    private let ioQueue = DispatchQueue(label: "com.macgo.history-io", qos: .utility)

    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = appSupport.appendingPathComponent("MacGo", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.fileURL = dir.appendingPathComponent("history.json")
        load()
    }

    func saveOrUpdate(
        id: UUID,
        game: GoGame,
        humanColor: StoneColor,
        opponentName: String
    ) {
        guard !game.history.isEmpty || game.initialSetupBoard != nil else { return }

        let blackName = humanColor == .black ? "玩家" : opponentName
        let whiteName = humanColor == .white ? "玩家" : opponentName
        let sgf = SGFParser.export(game: game, blackName: blackName, whiteName: whiteName)

        let resultText: String
        switch game.status {
        case .playing:
            resultText = "进行中"
        case .scoring:
            resultText = "点目中"
        case .finished(_, let reason):
            resultText = reason
        }

        let record = SavedGameRecord(
            id: id,
            updatedAt: Date(),
            boardSize: game.boardSize,
            humanColor: humanColor,
            opponentName: opponentName,
            moveCount: game.history.count,
            resultText: resultText,
            sgf: sgf
        )

        if let idx = records.firstIndex(where: { $0.id == id }) {
            records[idx] = record
        } else {
            records.insert(record, at: 0)
        }
        records.sort { $0.updatedAt > $1.updatedAt }
        persist()
    }

    func delete(id: UUID) {
        records.removeAll { $0.id == id }
        persist()
    }

    func clearAll() {
        records.removeAll()
        persist()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let decoded = try? decoder.decode([SavedGameRecord].self, from: data) {
            records = decoded.sorted { $0.updatedAt > $1.updatedAt }
        }
    }

    private func persist() {
        let snapshot = records
        let targetURL = fileURL
        ioQueue.async {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            encoder.dateEncodingStrategy = .iso8601
            if let data = try? encoder.encode(snapshot) {
                try? data.write(to: targetURL, options: .atomic)
            }
        }
    }
}
