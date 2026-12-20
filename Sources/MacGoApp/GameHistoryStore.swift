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
    var isPhotoRecord: Bool
    var isScoring: Bool
    var photoFilename: String?
    var photoQuad: BoardQuad?
    var blackName: String?
    var whiteName: String?
    var scoreDetail: String?
    var deadStones: [BoardPoint]
    var gameModeRaw: String?

    init(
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
        gameModeRaw: String? = nil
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
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        boardSize = try container.decode(BoardSize.self, forKey: .boardSize)
        humanColor = try container.decode(StoneColor.self, forKey: .humanColor)
        opponentName = try container.decode(String.self, forKey: .opponentName)
        moveCount = try container.decode(Int.self, forKey: .moveCount)
        resultText = try container.decode(String.self, forKey: .resultText)
        sgf = try container.decode(String.self, forKey: .sgf)
        isPhotoRecord = try container.decodeIfPresent(Bool.self, forKey: .isPhotoRecord) ?? false
        isScoring = try container.decodeIfPresent(Bool.self, forKey: .isScoring) ?? false
        photoFilename = try container.decodeIfPresent(String.self, forKey: .photoFilename)
        photoQuad = try container.decodeIfPresent(BoardQuad.self, forKey: .photoQuad)
        blackName = try container.decodeIfPresent(String.self, forKey: .blackName)
        whiteName = try container.decodeIfPresent(String.self, forKey: .whiteName)
        scoreDetail = try container.decodeIfPresent(String.self, forKey: .scoreDetail)
        deadStones = try container.decodeIfPresent([BoardPoint].self, forKey: .deadStones) ?? []
        gameModeRaw = try container.decodeIfPresent(String.self, forKey: .gameModeRaw)
    }

    var displayTitle: String {
        if isPhotoRecord {
            if let detail = scoreDetail, !detail.isEmpty {
                return "\(opponentName) · \(detail)"
            }
            return "\(opponentName) · \(boardSize.displayName)"
        }
        return "执\(humanColor == .black ? "黑" : "白") vs \(opponentName)"
    }
}

@MainActor
@Observable
final class GameHistoryStore {
    private(set) var records: [SavedGameRecord] = []
    private let fileURL: URL
    private let photosDirectoryURL: URL
    private let ioQueue = DispatchQueue(label: "com.macgo.history-io", qos: .utility)

    var photoRecords: [SavedGameRecord] {
        records.filter(\.isPhotoRecord)
    }

    var regularRecords: [SavedGameRecord] {
        records.filter { !$0.isPhotoRecord }
    }

    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = appSupport.appendingPathComponent("MacGo", isDirectory: true)
        let photosDir = dir.appendingPathComponent("photos", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try? FileManager.default.createDirectory(at: photosDir, withIntermediateDirectories: true)
        self.fileURL = dir.appendingPathComponent("history.json")
        self.photosDirectoryURL = photosDir
        load()
    }

    @discardableResult
    func savePhotoData(_ data: Data, for id: UUID) -> String? {
        let filename = "\(id.uuidString).jpg"
        let targetURL = photosDirectoryURL.appendingPathComponent(filename)
        do {
            try data.write(to: targetURL, options: .atomic)
            return filename
        } catch {
            return nil
        }
    }

    func photoURL(for record: SavedGameRecord) -> URL? {
        guard let filename = record.photoFilename, !filename.isEmpty else { return nil }
        let url = photosDirectoryURL.appendingPathComponent(filename)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    func saveOrUpdate(
        id: UUID,
        game: GoGame,
        humanColor: StoneColor,
        opponentName: String,
        blackName customBlack: String? = nil,
        whiteName customWhite: String? = nil,
        isPhotoRecord: Bool = false,
        photoFilename: String? = nil,
        photoQuad: BoardQuad? = nil,
        gameModeRaw: String? = nil,
        overrideScoreSummary: ScoreSummary? = nil,
        overrideScoreText: String? = nil
    ) {
        guard !game.history.isEmpty || game.initialSetupBoard != nil else { return }

        let blackName = customBlack ?? (humanColor == .black ? "玩家" : opponentName)
        let whiteName = customWhite ?? (humanColor == .white ? "玩家" : opponentName)

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateString = formatter.string(from: Date())

        let isScoringNow: Bool
        let resultText: String
        var scoreDetail: String?

        switch game.status {
        case .playing:
            isScoringNow = false
            resultText = "进行中"
            if isPhotoRecord {
                let blackStones = game.board.grid.reduce(0) { $0 + ($1 == .black ? 1 : 0) }
                let whiteStones = game.board.grid.reduce(0) { $0 + ($1 == .white ? 1 : 0) }
                scoreDetail = "黑 \(blackStones) 子 · 白 \(whiteStones) 子"
            }
        case .scoring:
            isScoringNow = true
            let summary = overrideScoreSummary ?? game.currentScoreSummary()
            scoreDetail = String(format: "黑 %.1f · 白 %.1f", summary.blackTotal, summary.whiteTotal)
            if let overrideScoreText, !overrideScoreText.isEmpty {
                resultText = overrideScoreText
            } else if overrideScoreSummary != nil {
                let diff = abs(summary.blackTotal - summary.whiteTotal)
                if diff < 0.05 {
                    resultText = "和棋"
                } else {
                    resultText = (summary.blackTotal > summary.whiteTotal ? "黑胜 " : "白胜 ") + String(format: "%.1f 目", diff)
                }
            } else {
                resultText = "点目中"
            }
        case .finished(_, let reason):
            isScoringNow = false
            resultText = reason
            if isPhotoRecord || !game.deadStones.isEmpty || reason.contains("目") {
                let summary = game.currentScoreSummary()
                scoreDetail = String(format: "黑 %.1f · 白 %.1f", summary.blackTotal, summary.whiteTotal)
            }
        }

        let eventName: String? = isPhotoRecord ? (isScoringNow || (game.history.isEmpty && resultText != "进行中") ? "拍照数子" : "拍照续下") : nil
        let sgf = SGFParser.export(
            game: game,
            blackName: blackName,
            whiteName: whiteName,
            eventName: eventName,
            dateText: dateString
        )

        let existing = records.first(where: { $0.id == id })
        let resolvedPhotoFilename = photoFilename ?? existing?.photoFilename
        let resolvedPhotoQuad = photoQuad ?? existing?.photoQuad

        let record = SavedGameRecord(
            id: id,
            updatedAt: Date(),
            boardSize: game.boardSize,
            humanColor: humanColor,
            opponentName: opponentName,
            moveCount: game.history.count,
            resultText: resultText,
            sgf: sgf,
            isPhotoRecord: isPhotoRecord,
            isScoring: isScoringNow,
            photoFilename: resolvedPhotoFilename,
            photoQuad: resolvedPhotoQuad,
            blackName: customBlack,
            whiteName: customWhite,
            scoreDetail: scoreDetail,
            deadStones: Array(game.deadStones).sorted(),
            gameModeRaw: gameModeRaw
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
        if let record = records.first(where: { $0.id == id }),
           let filename = record.photoFilename,
           !filename.isEmpty {
            let url = photosDirectoryURL.appendingPathComponent(filename)
            try? FileManager.default.removeItem(at: url)
        }
        records.removeAll { $0.id == id }
        persist()
    }

    func clearAll() {
        for record in records {
            if let filename = record.photoFilename, !filename.isEmpty {
                let url = photosDirectoryURL.appendingPathComponent(filename)
                try? FileManager.default.removeItem(at: url)
            }
        }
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
            Self.writeSnapshot(snapshot, to: targetURL)
        }
    }

    func flushSync() {
        let snapshot = records
        let targetURL = fileURL
        ioQueue.sync {
            Self.writeSnapshot(snapshot, to: targetURL)
        }
    }

    func exportSyncRecords(includePhotos: Bool = true) -> [SyncGameRecord] {
        records.map { rec in
            var jpegData: Data?
            if includePhotos, let url = photoURL(for: rec) {
                jpegData = try? Data(contentsOf: url)
            }
            return SyncGameRecord(
                id: rec.id,
                updatedAt: rec.updatedAt,
                boardSize: rec.boardSize,
                humanColor: rec.humanColor,
                opponentName: rec.opponentName,
                moveCount: rec.moveCount,
                resultText: rec.resultText,
                sgf: rec.sgf,
                isPhotoRecord: rec.isPhotoRecord,
                isScoring: rec.isScoring,
                photoFilename: rec.photoFilename,
                photoQuad: rec.photoQuad,
                blackName: rec.blackName,
                whiteName: rec.whiteName,
                scoreDetail: rec.scoreDetail,
                deadStones: rec.deadStones,
                gameModeRaw: rec.gameModeRaw,
                photoJPEGData: jpegData
            )
        }
    }

    func applyMergedSyncRecords(_ merged: [SyncGameRecord]) {
        var converted: [SavedGameRecord] = []
        converted.reserveCapacity(merged.count)
        for item in merged {
            var resolvedFilename = item.photoFilename
            if let jpegData = item.photoJPEGData {
                let targetFilename = resolvedFilename ?? "\(item.id.uuidString).jpg"
                let targetURL = photosDirectoryURL.appendingPathComponent(targetFilename)
                if !FileManager.default.fileExists(atPath: targetURL.path) {
                    try? jpegData.write(to: targetURL, options: .atomic)
                }
                resolvedFilename = targetFilename
            }
            converted.append(
                SavedGameRecord(
                    id: item.id,
                    updatedAt: item.updatedAt,
                    boardSize: item.boardSize,
                    humanColor: item.humanColor,
                    opponentName: item.opponentName,
                    moveCount: item.moveCount,
                    resultText: item.resultText,
                    sgf: item.sgf,
                    isPhotoRecord: item.isPhotoRecord,
                    isScoring: item.isScoring,
                    photoFilename: resolvedFilename,
                    photoQuad: item.photoQuad,
                    blackName: item.blackName,
                    whiteName: item.whiteName,
                    scoreDetail: item.scoreDetail,
                    deadStones: item.deadStones,
                    gameModeRaw: item.gameModeRaw
                )
            )
        }
        records = converted.sorted { $0.updatedAt > $1.updatedAt }
        persist()
    }

    nonisolated private static func writeSnapshot(_ snapshot: [SavedGameRecord], to targetURL: URL) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(snapshot) {
            try? data.write(to: targetURL, options: .atomic)
        }
    }
}
