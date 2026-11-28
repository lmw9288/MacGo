import Foundation

public enum AIDifficulty: String, Codable, CaseIterable, Identifiable, Sendable {
    case beginner = "入门"
    case intermediate = "进阶"
    case advanced = "挑战"

    public var id: String { rawValue }

    public var maxSimulations: Int {
        switch self {
        case .beginner: return 220
        case .intermediate: return 800
        case .advanced: return 2000
        }
    }

    public var timeBudgetSeconds: TimeInterval {
        switch self {
        case .beginner: return 0.35
        case .intermediate: return 0.85
        case .advanced: return 1.65
        }
    }

    public var rolloutDepth: Int {
        switch self {
        case .beginner: return 24
        case .intermediate: return 42
        case .advanced: return 64
        }
    }
}

public struct MoveSuggestion: Equatable, Sendable, Identifiable {
    public var id: Int { rank }
    public let rank: Int
    public let point: BoardPoint
    public let winRate: Double
    public let visits: Int

    public init(rank: Int, point: BoardPoint, winRate: Double, visits: Int) {
        self.rank = rank
        self.point = point
        self.winRate = winRate
        self.visits = visits
    }
}

public protocol GoEngine: Sendable {
    var name: String { get }
    func generateMove(for game: GoGame, color: StoneColor) async throws -> Move
}
