import Foundation

public enum StoneColor: Int, Codable, Sendable, CaseIterable {
    case black = 1
    case white = 2

    public var opposite: StoneColor {
        self == .black ? .white : .black
    }

    public var displayName: String {
        self == .black ? "黑方" : "白方"
    }
}

public enum ColorSelectionOption: String, CaseIterable, Identifiable, Sendable {
    case black = "执黑（先手）"
    case white = "执白（后手）"
    case nigiri = "猜先（定先）"

    public var id: String { rawValue }
}

public struct NigiriOutcome: Equatable, Sendable {
    public let whiteStoneCount: Int
    public let guessedOdd: Bool
    public let challengerGetsBlack: Bool

    public init(whiteStoneCount: Int, guessedOdd: Bool) {
        self.whiteStoneCount = whiteStoneCount
        self.guessedOdd = guessedOdd
        self.challengerGetsBlack = guessedOdd == (whiteStoneCount % 2 == 1)
    }

    public var summaryText: String {
        let isOdd = whiteStoneCount % 2 == 1
        let parityLabel = isOdd ? "单数" : "双数"
        let guessLabel = guessedOdd ? "猜单（1 黑子）" : "猜双（2 黑子）"
        let resultLabel = challengerGetsBlack ? "猜中，执黑先手" : "未中，执白后手"
        return "猜先：白子共 \(whiteStoneCount) 颗（\(parityLabel)），\(guessLabel) → \(resultLabel)"
    }

    public static func draw(guessOdd: Bool? = nil) -> NigiriOutcome {
        let whiteCount = Int.random(in: 5...18)
        let chosenOdd = guessOdd ?? Bool.random()
        return NigiriOutcome(whiteStoneCount: whiteCount, guessedOdd: chosenOdd)
    }
}

public enum BoardSize: Int, Codable, Sendable, CaseIterable, Identifiable {
    case small = 9
    case medium = 13
    case standard = 19

    public var id: Int { rawValue }

    public var displayName: String {
        "\(rawValue)×\(rawValue)"
    }

    public var starPoints: [BoardPoint] {
        switch self {
        case .small:
            return [
                BoardPoint(x: 2, y: 2), BoardPoint(x: 6, y: 2),
                BoardPoint(x: 4, y: 4),
                BoardPoint(x: 2, y: 6), BoardPoint(x: 6, y: 6)
            ]
        case .medium:
            return [
                BoardPoint(x: 3, y: 3), BoardPoint(x: 9, y: 3),
                BoardPoint(x: 6, y: 6),
                BoardPoint(x: 3, y: 9), BoardPoint(x: 9, y: 9)
            ]
        case .standard:
            let coords = [3, 9, 15]
            var points: [BoardPoint] = []
            for y in coords {
                for x in coords {
                    points.append(BoardPoint(x: x, y: y))
                }
            }
            return points
        }
    }
}

public struct BoardPoint: Hashable, Codable, Sendable, Comparable {
    public let x: Int
    public let y: Int

    public init(x: Int, y: Int) {
        self.x = x
        self.y = y
    }

    public static func < (lhs: BoardPoint, rhs: BoardPoint) -> Bool {
        lhs.y == rhs.y ? lhs.x < rhs.x : lhs.y < rhs.y
    }

    private static let gtpLetters = Array("ABCDEFGHJKLMNOPQRST")

    public func toGTP(boardSize: Int) -> String {
        guard x >= 0, x < Self.gtpLetters.count, y >= 0, y < boardSize else {
            return "pass"
        }
        let letter = Self.gtpLetters[x]
        let row = boardSize - y
        return "\(letter)\(row)"
    }

    public static func fromGTP(_ token: String, boardSize: Int) -> BoardPoint? {
        let trimmed = token.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard trimmed.count >= 2, let first = trimmed.first,
              let x = gtpLetters.firstIndex(of: first),
              let row = Int(trimmed.dropFirst()) else {
            return nil
        }
        let y = boardSize - row
        guard x >= 0, x < boardSize, y >= 0, y < boardSize else { return nil }
        return BoardPoint(x: x, y: y)
    }

    public func toSGF() -> String {
        let a = Int(Character("a").asciiValue!)
        guard x >= 0, x < 19, y >= 0, y < 19 else { return "" }
        let cx = Character(UnicodeScalar(a + x)!)
        let cy = Character(UnicodeScalar(a + y)!)
        return "\(cx)\(cy)"
    }

    public static func fromSGF(_ token: String) -> BoardPoint? {
        let chars = Array(token.lowercased())
        guard chars.count == 2,
              let ax = chars[0].asciiValue,
              let ay = chars[1].asciiValue else {
            return nil
        }
        let base = Int(Character("a").asciiValue!)
        let x = Int(ax) - base
        let y = Int(ay) - base
        guard x >= 0, x < 25, y >= 0, y < 25 else { return nil }
        return BoardPoint(x: x, y: y)
    }
}

public enum Move: Equatable, Codable, Sendable {
    case play(BoardPoint)
    case pass
    case resign
}

public struct MoveRecord: Equatable, Codable, Sendable, Identifiable {
    public let id: Int
    public let color: StoneColor
    public let move: Move
    public let capturedCount: Int
    public var comment: String?

    public init(id: Int, color: StoneColor, move: Move, capturedCount: Int, comment: String? = nil) {
        self.id = id
        self.color = color
        self.move = move
        self.capturedCount = capturedCount
        self.comment = comment
    }
}

public enum GoRuleError: Error, LocalizedError, Equatable, Sendable {
    case outOfBounds
    case occupied
    case suicide
    case koViolation
    case gameAlreadyEnded

    public var errorDescription: String? {
        switch self {
        case .outOfBounds: return "落子超出棋盘范围"
        case .occupied: return "该交叉点已有棋子"
        case .suicide: return "禁入点：不可自杀落子"
        case .koViolation: return "打劫禁入：不可立即回提"
        case .gameAlreadyEnded: return "当前对局已结束"
        }
    }
}

public struct ScoreSummary: Equatable, Sendable {
    public let blackStonesAndTerritory: Double
    public let whiteStonesAndTerritory: Double
    public let komi: Double

    public var blackTotal: Double { blackStonesAndTerritory }
    public var whiteTotal: Double { whiteStonesAndTerritory + komi }
    public var margin: Double { abs(blackTotal - whiteTotal) }
    public var winner: StoneColor { blackTotal > whiteTotal ? .black : .white }

    public var formattedResult: String {
        let winText = winner == .black ? "黑胜" : "白胜"
        return String(format: "%@ %.1f 目", winText, margin)
    }
}

public enum GameStatus: Equatable, Sendable {
    case playing
    case scoring
    case finished(winner: StoneColor, reason: String)
}
