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
}

public enum SGFParser {
    public static func export(game: GoGame, blackName: String = "黑方", whiteName: String = "白方") -> String {
        var parts: [String] = [
            "(;GM[1]FF[4]CA[UTF-8]AP[MacGo:1.0]",
            "SZ[\(game.boardSize.rawValue)]",
            String(format: "KM[%.1f]", game.komi),
            "PB[\(escape(blackName))]",
            "PW[\(escape(whiteName))]"
        ]

        if case .finished(_, let reason) = game.status {
            parts.append("RE[\(escape(reason))]")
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
        }

        parts.append(")")
        return parts.joined()
    }

    public static func parse(_ content: String) throws -> GoGame {
        try parseWithMetadata(content).game
    }

    public static func parseWithMetadata(_ content: String) throws -> ParsedSGF {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.contains("(;") else {
            throw SGFError.invalidFormat
        }

        let tokens = extractProperties(from: trimmed)
        guard !tokens.isEmpty else {
            throw SGFError.invalidFormat
        }

        var boardSize: BoardSize = .standard
        var komi: Double = 7.5
        var blackName: String?
        var whiteName: String?
        var moves: [(StoneColor, Move)] = []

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
            case "PB":
                if !value.isEmpty { blackName = value }
            case "PW":
                if !value.isEmpty { whiteName = value }
            case "B":
                if value.isEmpty || value == "tt" {
                    moves.append((.black, .pass))
                } else if let pt = BoardPoint.fromSGF(value) {
                    moves.append((.black, .play(pt)))
                }
            case "W":
                if value.isEmpty || value == "tt" {
                    moves.append((.white, .pass))
                } else if let pt = BoardPoint.fromSGF(value) {
                    moves.append((.white, .play(pt)))
                }
            default:
                break
            }
        }

        var game = GoGame(boardSize: boardSize, komi: komi)
        for (_, move) in moves {
            do {
                try game.play(move: move)
            } catch {
                throw SGFError.illegalMoveInFile("\(move)")
            }
        }
        return ParsedSGF(game: game, blackName: blackName, whiteName: whiteName)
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
