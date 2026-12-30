import Foundation

public struct OGSLiveGameSummary: Identifiable, Hashable, Sendable {
    public let id: Int
    public let name: String
    public let boardSize: BoardSize
    public let moveCount: Int
    public let blackName: String
    public let blackRankText: String
    public let blackRankValue: Double
    public let whiteName: String
    public let whiteRankText: String
    public let whiteRankValue: Double
    public let isPaused: Bool

    public init(
        id: Int,
        name: String,
        boardSize: BoardSize,
        moveCount: Int,
        blackName: String,
        blackRankText: String,
        blackRankValue: Double,
        whiteName: String,
        whiteRankText: String,
        whiteRankValue: Double,
        isPaused: Bool
    ) {
        self.id = id
        self.name = name
        self.boardSize = boardSize
        self.moveCount = moveCount
        self.blackName = blackName
        self.blackRankText = blackRankText
        self.blackRankValue = blackRankValue
        self.whiteName = whiteName
        self.whiteRankText = whiteRankText
        self.whiteRankValue = whiteRankValue
        self.isPaused = isPaused
    }
}

public struct OGSLiveGameDetail: Sendable {
    public let id: Int
    public let game: GoGame
    public let blackName: String
    public let whiteName: String
    public let outcome: String?
    public let isEnded: Bool
}

public enum OGSLiveGamesError: Error, LocalizedError, Sendable {
    case connectionFailed(String)
    case invalidResponse
    case unsupportedBoardSize(Int)

    public var errorDescription: String? {
        switch self {
        case .connectionFailed(let msg):
            return "连接 OGS 直播失败：\(msg)"
        case .invalidResponse:
            return "OGS 返回数据格式异常"
        case .unsupportedBoardSize(let size):
            return "暂不支持 \(size)×\(size) 棋盘规格"
        }
    }
}

public enum OGSLiveGamesService {
    private static let socketURL = URL(string: "wss://online-go.com/socket.io/?EIO=4&transport=websocket")!

    private static let sharedSession: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 8
        config.timeoutIntervalForResource = 12
        config.httpMaximumConnectionsPerHost = 4
        return URLSession(configuration: config)
    }()

    private static let cacheLock = NSLock()
    private nonisolated(unsafe) static var _cachedLiveGames: [OGSLiveGameSummary] = []

    public static func cachedLiveGames(boardSize: BoardSize? = nil) -> [OGSLiveGameSummary] {
        cacheLock.lock()
        let snapshot = _cachedLiveGames
        cacheLock.unlock()
        guard let boardSize else { return snapshot }
        return snapshot.filter { $0.boardSize == boardSize }
    }

    private static func updateCachedLiveGames(_ list: [OGSLiveGameSummary]) {
        cacheLock.lock()
        _cachedLiveGames = list
        cacheLock.unlock()
    }

    public static func formatRank(_ rawRank: Double, isProfessional: Bool) -> String {
        if isProfessional {
            let pDan = max(1, Int((rawRank - 38.0).rounded()))
            return "\(pDan)P"
        }
        if rawRank >= 30.0 {
            let dan = max(1, Int(floor(rawRank - 29.0)))
            return "\(dan)D"
        }
        let kyu = max(1, min(30, Int(ceil(30.0 - rawRank))))
        return "\(kyu)K"
    }

    public static func fetchLiveGames(boardSize: BoardSize? = nil, limit: Int = 30) async throws -> [OGSLiveGameSummary] {
        let whereDict: [String: Any]
        if let boardSize {
            whereDict = ["width": boardSize.rawValue, "height": boardSize.rawValue]
        } else {
            whereDict = [:]
        }
        let payloadObj: [Any] = [
            "gamelist/query",
            [
                "list": "live",
                "sort_by": "rank",
                "where": whereDict,
                "from": 0,
                "limit": limit
            ] as [String: Any]
        ]
        let payloadData = try JSONSerialization.data(withJSONObject: payloadObj)
        let queryPacket = "421" + (String(data: payloadData, encoding: .utf8) ?? "")

        let task = sharedSession.webSocketTask(with: socketURL)
        task.resume()

        defer {
            task.cancel(with: .normalClosure, reason: nil)
        }

        let fetched = try await withThrowingTaskGroup(of: [OGSLiveGameSummary].self) { group in
            group.addTask {
                var sentQuery = false
                while true {
                    let message = try await task.receive()
                    guard case .string(let text) = message else { continue }
                    if text.hasPrefix("0{") {
                        try await task.send(.string("40"))
                    } else if text.hasPrefix("40"), !sentQuery {
                        sentQuery = true
                        try await task.send(.string(queryPacket))
                    } else if text.hasPrefix("431") {
                        let jsonPart = String(text.dropFirst(3))
                        return parseLiveListPacket(jsonPart)
                    } else if text == "2" {
                        try await task.send(.string("3"))
                    }
                }
            }
            group.addTask {
                try await Task.sleep(for: .seconds(8))
                throw OGSLiveGamesError.connectionFailed("请求超时，请检查网络连接")
            }
            let result = try await group.next()!
            group.cancelAll()
            return result
        }
        if boardSize == nil && !fetched.isEmpty {
            updateCachedLiveGames(fetched)
        }
        return fetched
    }

    public static func parseLiveListPacket(_ jsonString: String) -> [OGSLiveGameSummary] {
        guard let data = jsonString.data(using: .utf8),
              let arr = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]],
              let root = arr.first,
              let results = root["results"] as? [[String: Any]] else {
            return []
        }

        return results.compactMap { item in
            guard let id = item["id"] as? Int,
                  let width = item["width"] as? Int,
                  let height = item["height"] as? Int,
                  width == height,
                  let size = BoardSize(rawValue: width) else {
                return nil
            }
            let isPrivate = item["private"] as? Bool ?? false
            if isPrivate { return nil }

            let name = (item["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let moveNumber = item["move_number"] as? Int ?? 0
            let isPaused = item["paused"] as? Bool ?? false

            let blackObj = item["black"] as? [String: Any]
            let whiteObj = item["white"] as? [String: Any]

            let bName = (blackObj?["username"] as? String) ?? "黑方"
            let bRank = (blackObj?["rank"] as? Double) ?? 20.0
            let bPro = (blackObj?["professional"] as? Bool) ?? false

            let wName = (whiteObj?["username"] as? String) ?? "白方"
            let wRank = (whiteObj?["rank"] as? Double) ?? 20.0
            let wPro = (whiteObj?["professional"] as? Bool) ?? false

            return OGSLiveGameSummary(
                id: id,
                name: name.isEmpty ? "OGS 实时对局 #\(id)" : name,
                boardSize: size,
                moveCount: moveNumber,
                blackName: bName,
                blackRankText: formatRank(bRank, isProfessional: bPro),
                blackRankValue: bRank,
                whiteName: wName,
                whiteRankText: formatRank(wRank, isProfessional: wPro),
                whiteRankValue: wRank,
                isPaused: isPaused
            )
        }
    }

    public static func fetchGameDetail(id: Int) async throws -> OGSLiveGameDetail {
        guard let url = URL(string: "https://online-go.com/api/v1/games/\(id)") else {
            throw OGSLiveGamesError.invalidResponse
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 10
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await sharedSession.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw OGSLiveGamesError.connectionFailed("HTTP \((response as? HTTPURLResponse)?.statusCode ?? -1)")
        }
        return try parseGameDetail(data: data, fallbackID: id)
    }

    public static func parseGameDetail(data: Data, fallbackID: Int) throws -> OGSLiveGameDetail {
        guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let gd = root["gamedata"] as? [String: Any] else {
            throw OGSLiveGamesError.invalidResponse
        }
        let width = (gd["width"] as? Int) ?? (root["width"] as? Int) ?? 19
        guard let boardSize = BoardSize(rawValue: width) else {
            throw OGSLiveGamesError.unsupportedBoardSize(width)
        }

        let komi = (gd["komi"] as? Double) ?? (root["komi"] as? Double) ?? 6.5
        let handicap = (gd["handicap"] as? Int) ?? (root["handicap"] as? Int) ?? 0
        let initialPlayerRaw = (gd["initial_player"] as? String) ?? "black"
        let firstColor: StoneColor = initialPlayerRaw == "white" ? .white : .black

        var game = GoGame(boardSize: boardSize, komi: komi, handicap: 0)

        if let initState = gd["initial_state"] as? [String: Any] {
            let blacks = parseInitialCoords(initState["black"] as? String ?? "", size: width)
            let whites = parseInitialCoords(initState["white"] as? String ?? "", size: width)
            if !blacks.isEmpty || !whites.isEmpty {
                var board = GoBoard(size: width)
                for pt in blacks { board.placeSetupStone(at: pt, color: .black) }
                for pt in whites { board.placeSetupStone(at: pt, color: .white) }
                game.loadSetupBoard(board, nextTurn: firstColor)
            } else if handicap >= 2 {
                game = GoGame(boardSize: boardSize, komi: komi, handicap: handicap)
            }
        } else if handicap >= 2 {
            game = GoGame(boardSize: boardSize, komi: komi, handicap: handicap)
        }

        if let moves = gd["moves"] as? [[Any]] {
            for item in moves {
                guard item.count >= 2,
                      let x = (item[0] as? NSNumber)?.intValue,
                      let y = (item[1] as? NSNumber)?.intValue else {
                    continue
                }
                if x < 0 || y < 0 {
                    try? game.play(move: .pass)
                } else if x < width && y < width {
                    try? game.play(move: .play(BoardPoint(x: x, y: y)))
                }
            }
        }

        let players = root["players"] as? [String: Any]
        let bObj = players?["black"] as? [String: Any]
        let wObj = players?["white"] as? [String: Any]
        let bName = (bObj?["username"] as? String) ?? "黑方"
        let bRank = formatRank((bObj?["ranking"] as? Double) ?? (root["black_player_rank"] as? Double) ?? 20.0, isProfessional: (bObj?["professional"] as? Bool) ?? false)
        let wName = (wObj?["username"] as? String) ?? "白方"
        let wRank = formatRank((wObj?["ranking"] as? Double) ?? (root["white_player_rank"] as? Double) ?? 20.0, isProfessional: (wObj?["professional"] as? Bool) ?? false)

        let outcomeRaw = (root["outcome"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        let isEnded = (root["ended"] as? String) != nil && !(root["ended"] as? String ?? "").isEmpty

        return OGSLiveGameDetail(
            id: (root["id"] as? Int) ?? fallbackID,
            game: game,
            blackName: "\(bName) (\(bRank))",
            whiteName: "\(wName) (\(wRank))",
            outcome: (outcomeRaw?.isEmpty == false) ? outcomeRaw : nil,
            isEnded: isEnded
        )
    }

    private static func parseInitialCoords(_ raw: String, size: Int) -> [BoardPoint] {
        let chars = Array(raw.lowercased())
        var result: [BoardPoint] = []
        var i = 0
        while i + 1 < chars.count {
            guard let xVal = chars[i].asciiValue,
                  let yVal = chars[i + 1].asciiValue,
                  xVal >= 97, yVal >= 97 else {
                i += 2
                continue
            }
            let x = Int(xVal - 97)
            let y = Int(yVal - 97)
            if x >= 0 && x < size && y >= 0 && y < size {
                result.append(BoardPoint(x: x, y: y))
            }
            i += 2
        }
        return result
    }
}
