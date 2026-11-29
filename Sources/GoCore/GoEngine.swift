import Foundation

public enum AIDifficulty: String, Codable, CaseIterable, Identifiable, Sendable {
    case beginner = "入门"
    case intermediate = "进阶"
    case advanced = "挑战"

    public var id: String { rawValue }

    public var maxSimulations: Int {
        switch self {
        case .beginner: return 600
        case .intermediate: return 2200
        case .advanced: return 5600
        }
    }

    public var timeBudgetSeconds: TimeInterval {
        switch self {
        case .beginner: return 0.35
        case .intermediate: return 0.90
        case .advanced: return 1.80
        }
    }

    public var rolloutDepth: Int {
        switch self {
        case .beginner: return 32
        case .intermediate: return 48
        case .advanced: return 68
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
