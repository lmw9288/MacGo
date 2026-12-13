import Foundation

public enum AIEngineKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case builtIn = "内置 AI"
    case katago = "KataGo"

    public var id: String { rawValue }
}

public enum AIDifficulty: String, Codable, CaseIterable, Identifiable, Sendable {
    case beginner = "入门"
    case intermediate = "进阶"
    case advanced = "挑战"

    public var id: String { rawValue }

    public var maxSimulations: Int {
        switch self {
        case .beginner: return 650
        case .intermediate: return 2600
        case .advanced: return 7200
        }
    }

    public var timeBudgetSeconds: TimeInterval {
        switch self {
        case .beginner: return 0.35
        case .intermediate: return 1.00
        case .advanced: return 2.00
        }
    }

    public var rolloutDepth: Int {
        switch self {
        case .beginner: return 32
        case .intermediate: return 50
        case .advanced: return 72
        }
    }
}

public enum AIStyle: String, Codable, CaseIterable, Identifiable, Sendable {
    case balanced = "均衡"
    case takemiya = "武宫正树·宇宙流"
    case leesedol = "李世石·乱战流"
    case leechangho = "李昌镐·石佛流"
    case goseigen = "吴清源·新布局"
    case chochikun = "赵治勋·钻地流"
    case niehweiping = "聂卫平·大局流"
    case guli = "古力·大力流"
    case shinjinseo = "申真谞·AI流"
    case kobayashi = "小林光一·地铁流"

    public var id: String { rawValue }

    public var shortName: String {
        switch self {
        case .balanced: return "均衡"
        case .takemiya: return "宇宙流"
        case .leesedol: return "乱战流"
        case .leechangho: return "石佛流"
        case .goseigen: return "新布局"
        case .chochikun: return "钻地流"
        case .niehweiping: return "大局流"
        case .guli: return "大力流"
        case .shinjinseo: return "AI流"
        case .kobayashi: return "地铁流"
        }
    }

    public var summary: String {
        switch self {
        case .balanced: return "攻守均衡，按标准定式与全局计算行棋"
        case .takemiya: return "偏爱星位、三连星与中腹大模样，气势宏大"
        case .leesedol: return "好战敏锐，主动贴身肉搏、打吃反击搅乱局面"
        case .leechangho: return "稳健扎实，重视角部实地、守角与厚实控盘"
        case .goseigen: return "灵动开阔，善用三三、星位与天元追求速度"
        case .chochikun: return "极度重视角边实地，爱点三三与二路潜入，治孤顽强"
        case .niehweiping: return "注重大场、厚势与全局平衡，前瞻性强、不拘小利"
        case .guli: return "棋风刚猛霸气，擅长强硬靠压、分断与力量搏杀"
        case .shinjinseo: return "追求高胜率与局部效率，偏爱点三三与精准搜刮"
        case .kobayashi: return "先捞实地再稳健扩张，讲究目数效率与严密布局"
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
