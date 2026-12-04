import Foundation

public enum SGFError: Error, LocalizedError, Sendable {
    case invalidFormat
    case unsupportedBoardSize(Int)
    case illegalMoveInFile(String)

    public var errorDescription: String? {
        switch self {
        case .invalidFormat: return "无效的 SGF 棋谱格式"
        case .unsupportedBoardSize(let size): return "不支持的棋盘尺寸：\(size)×\(size)"
        case .illegalMoveInFile(let desc): return "棋谱包含非法着法：\(desc)"
        }
    }
}

public struct ParsedSGF: Sendable {
    public let game: GoGame
    public let blackName: String?
    public let whiteName: String?
    public let rootComment: String?
    public let resultText: String?
    public let eventName: String?
    public let dateText: String?
    public let blackRank: String?
    public let whiteRank: String?
    public let markedDeadStones: [BoardPoint]

    public init(
        game: GoGame,
        blackName: String?,
        whiteName: String?,
        rootComment: String?,
        resultText: String?,
        eventName: String? = nil,
        dateText: String? = nil,
        blackRank: String? = nil,
        whiteRank: String? = nil,
        markedDeadStones: [BoardPoint] = []
    ) {
        self.game = game
        self.blackName = blackName
        self.whiteName = whiteName
        self.rootComment = rootComment
        self.resultText = resultText
        self.eventName = eventName
        self.dateText = dateText
        self.blackRank = blackRank
        self.whiteRank = whiteRank
        self.markedDeadStones = markedDeadStones
    }

    public var formattedBlackName: String? {
        Self.formatPlayer(name: blackName, rank: blackRank)
    }

    public var formattedWhiteName: String? {
        Self.formatPlayer(name: whiteName, rank: whiteRank)
    }

    private static func formatPlayer(name: String?, rank: String?) -> String? {
        guard let name, !name.isEmpty else { return nil }
        guard let rank, !rank.isEmpty, !name.contains(rank) else { return name }
        return "\(name) (\(rank))"
    }
}

public enum SGFParser {
    public static func export(
        game: GoGame,
        blackName: String = "黑方",
        whiteName: String = "白方",
        eventName: String? = nil,
        dateText: String? = nil
    ) -> String {
        var parts: [String] = [
            "(;GM[1]FF[4]CA[UTF-8]AP[MacGo:1.0]",
            "SZ[\(game.boardSize.rawValue)]",
            String(format: "KM[%.1f]", game.komi),
            "PB[\(escape(blackName))]",
            "PW[\(escape(whiteName))]"
        ]

        if let eventName, !eventName.isEmpty {
            parts.append("EV[\(escape(eventName))]")
        }
        if let dateText, !dateText.isEmpty {
            parts.append("DT[\(escape(dateText))]")
        }

        if game.handicap > 0 {
            parts.append("HA[\(game.handicap)]")
        }

        let isFinished: Bool
        if case .finished(_, let reason) = game.status {
            parts.append("RE[\(escape(reason))]")
            isFinished = true
        } else {
            isFinished = false
        }
        let isScoring: Bool
        if case .scoring = game.status {
            isScoring = true
        } else {
            isScoring = false
        }

        if let rootComment = game.rootComment, !rootComment.isEmpty {
            parts.append("C[\(escape(rootComment))]")
        }

        if let setup = game.initialSetupBoard {
            var ab: [String] = []
            var aw: [String] = []
            for y in 0..<setup.size {
                for x in 0..<setup.size {
                    let pt = BoardPoint(x: x, y: y)
                    switch setup[pt] {
                    case .black: ab.append("[\(pt.toSGF())]")
                    case .white: aw.append("[\(pt.toSGF())]")
                    case nil: break
                    }
                }
            }
            if !ab.isEmpty { parts.append("AB" + ab.joined()) }
            if !aw.isEmpty { parts.append("AW" + aw.joined()) }
            parts.append("PL[\(game.initialTurn == .black ? "B" : "W")]")
        }

        for record in game.history {
            let colorTag = record.color == .black ? "B" : "W"
            switch record.move {
            case .play(let p):
                parts.append(";\(colorTag)[\(p.toSGF())]")
            case .pass:
                parts.append(";\(colorTag)[]")
            case .resign:
                break
            }
            if let comment = record.comment, !comment.isEmpty {
                parts.append("C[\(escape(comment))]")
            }
        }

        if (isScoring || isFinished), !game.deadStones.isEmpty {
            let marks = game.deadStones.sorted().map { "[\($0.toSGF())]" }.joined()
            parts.append("MA" + marks)
        }

        parts.append(")")
        return parts.joined()
    }

    public static func parse(_ content: String) throws -> GoGame {
        try parseWithMetadata(content).game
    }

    public static func parseWithMetadata(_ content: String) throws -> ParsedSGF {
        let stripped = content
            .replacingOccurrences(of: "\u{FEFF}", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard let openRange = stripped.range(of: #"\(\s*;"#, options: .regularExpression) else {
            throw SGFError.invalidFormat
        }
        let trimmed = String(stripped[openRange.lowerBound...])

        let tokens = extractProperties(from: trimmed)
        guard !tokens.isEmpty else {
            throw SGFError.invalidFormat
        }

        var boardSize: BoardSize = .standard
        var komi: Double = 7.5
        var handicap: Int = 0
        var blackName: String?
        var whiteName: String?
        var rootComment: String?
        var resultText: String?
        var eventName: String?
        var dateText: String?
        var blackRank: String?
        var whiteRank: String?
        var setupBlack: [BoardPoint] = []
        var setupWhite: [BoardPoint] = []
        var markedDeadStones: [BoardPoint] = []
        var initialTurn: StoneColor = .black
        var explicitInitialTurn = false
        var moves: [(StoneColor, Move, String?)] = []

        for (key, value) in tokens {
            switch key {
            case "SZ":
                if let s = Int(value) {
                    guard let parsed = BoardSize(rawValue: s) else {
                        throw SGFError.unsupportedBoardSize(s)
                    }
                    boardSize = parsed
                }
            case "KM":
                if let k = Double(value) {
                    komi = k
                }
            case "HA":
                if let h = Int(value), h >= 2, h <= 9 {
                    handicap = h
                }
            case "PB":
                if !value.isEmpty { blackName = value }
            case "PW":
                if !value.isEmpty { whiteName = value }
            case "BR":
                if !value.isEmpty { blackRank = value }
            case "WR":
                if !value.isEmpty { whiteRank = value }
            case "EV":
                if !value.isEmpty { eventName = value }
            case "DT":
                if !value.isEmpty { dateText = value }
            case "RE":
                if !value.isEmpty { resultText = value }
            case "C":
                let trimmedComment = value.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmedComment.isEmpty {
                    if moves.isEmpty {
                        rootComment = rootComment.map { "\($0)\n\(trimmedComment)" } ?? trimmedComment
                    } else {
                        let lastIdx = moves.count - 1
                        let existing = moves[lastIdx].2
                        moves[lastIdx].2 = existing.map { "\($0)\n\(trimmedComment)" } ?? trimmedComment
                    }
                }
            case "AB":
                if let pt = BoardPoint.fromSGF(value) { setupBlack.append(pt) }
            case "AW":
                if let pt = BoardPoint.fromSGF(value) { setupWhite.append(pt) }
            case "MA":
                if let pt = BoardPoint.fromSGF(value) { markedDeadStones.append(pt) }
            case "PL":
                initialTurn = (value.uppercased() == "W") ? .white : .black
                explicitInitialTurn = true
            case "B":
                if value.isEmpty || value == "tt" {
                    moves.append((.black, .pass, nil))
                } else if let pt = BoardPoint.fromSGF(value) {
                    moves.append((.black, .play(pt), nil))
                }
            case "W":
                if value.isEmpty || value == "tt" {
                    moves.append((.white, .pass, nil))
                } else if let pt = BoardPoint.fromSGF(value) {
                    moves.append((.white, .play(pt), nil))
                }
            default:
                break
            }
        }

        var game = GoGame(boardSize: boardSize, komi: komi, handicap: handicap)
        if !setupBlack.isEmpty || !setupWhite.isEmpty {
            var setupBoard = GoBoard(size: boardSize.rawValue)
            for pt in setupBlack { setupBoard.placeSetupStone(at: pt, color: .black) }
            for pt in setupWhite { setupBoard.placeSetupStone(at: pt, color: .white) }
            let resolvedTurn = explicitInitialTurn ? initialTurn : (handicap >= 2 ? .white : (moves.first?.0 ?? .black))
            game.loadSetupBoard(setupBoard, nextTurn: resolvedTurn)
        }
        game.setComment(rootComment, atMoveIndex: 0)
        for (_, move, comment) in moves {
            do {
                try game.play(move: move)
                if let comment {
                    game.setComment(comment, atMoveIndex: game.history.count)
                }
            } catch {
                throw SGFError.illegalMoveInFile("\(move)")
            }
        }
        return ParsedSGF(
            game: game,
            blackName: blackName,
            whiteName: whiteName,
            rootComment: rootComment,
            resultText: resultText,
            eventName: eventName,
            dateText: dateText,
            blackRank: blackRank,
            whiteRank: whiteRank,
            markedDeadStones: markedDeadStones
        )
    }

    private static func escape(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "]", with: "\\]")
    }

    private static func extractProperties(from sgf: String) -> [(String, String)] {
        var result: [(String, String)] = []
        let chars = Array(sgf)
        var i = 0
        var parenDepth = 0

        while i < chars.count {
            let ch = chars[i]
            if ch == "(" {
                parenDepth += 1
                if parenDepth > 1 {
                    // Skip variation branches beyond main line
                    var depth = 1
                    i += 1
                    while i < chars.count && depth > 0 {
                        if chars[i] == "(" { depth += 1 }
                        else if chars[i] == ")" { depth -= 1 }
                        i += 1
                    }
                    parenDepth -= 1
                    continue
                }
                i += 1
            } else if ch == ")" {
                parenDepth = max(0, parenDepth - 1)
                i += 1
            } else if ch.isLetter && ch.isUppercase {
                var key = ""
                while i < chars.count && chars[i].isLetter && chars[i].isUppercase {
                    key.append(chars[i])
                    i += 1
                }
                while i < chars.count && chars[i].isWhitespace { i += 1 }
                while i < chars.count && chars[i] == "[" {
                    i += 1
                    var val = ""
                    while i < chars.count {
                        if chars[i] == "\\" && i + 1 < chars.count {
                            i += 1
                            val.append(chars[i])
                            i += 1
                        } else if chars[i] == "]" {
                            i += 1
                            break
                        } else {
                            val.append(chars[i])
                            i += 1
                        }
                    }
                    result.append((key, val))
                    while i < chars.count && chars[i].isWhitespace { i += 1 }
                }
            } else {
                i += 1
            }
        }
        return result
    }
}
