import Foundation

public enum OGSTutorialChapter: String, CaseIterable, Identifiable, Sendable {
    case fundamentals = "1. 规则基础"
    case lifeAndDeath = "2. 眼与死活"
    case basicSkills = "3. 吃子技巧"
    case capturingRaces = "4. 对杀与紧气"
    case shapeAndPrinciples = "5. 棋形与原则"
    case openingAndEndgame = "6. 布局与收官"

    public var id: String { rawValue }

    public var subtitle: String {
        switch self {
        case .fundamentals: return "气、提子、禁入点、连接与劫"
        case .lifeAndDeath: return "一眼与两眼、真假眼与杀角"
        case .basicSkills: return "边线打吃、征子、枷吃、双打吃与倒扑"
        case .capturingRaces: return "对杀紧气与眼杀无眼"
        case .shapeAndPrinciples: return "虎口、连接、好形与分断"
        case .openingAndEndgame: return "金角银边、守角与官子收束"
        }
    }

    public var icon: String {
        switch self {
        case .fundamentals: return "1.circle.fill"
        case .lifeAndDeath: return "eye.fill"
        case .basicSkills: return "bolt.fill"
        case .capturingRaces: return "flag.2.crossed.fill"
        case .shapeAndPrinciples: return "square.grid.3x3.fill"
        case .openingAndEndgame: return "checkmark.seal.fill"
        }
    }
}

public enum OGSTutorialGoal: Equatable, Sendable {
    case capture(minStones: Int)
    case matchSolution
}

public struct OGSTutorialLesson: Identifiable, Equatable, Sendable {
    public let id: String
    public let chapter: OGSTutorialChapter
    public let code: String
    public let title: String
    public let boardSize: Int
    public let prompt: String
    public let hint: String
    public let successMessage: String
    public let blackStones: [BoardPoint]
    public let whiteStones: [BoardPoint]
    public let solutions: [BoardPoint]
    public let markers: [BoardPoint]
    public let goal: OGSTutorialGoal

    public init(
        id: String,
        chapter: OGSTutorialChapter,
        code: String,
        title: String,
        boardSize: Int,
        prompt: String,
        hint: String,
        successMessage: String,
        blackStones: [BoardPoint],
        whiteStones: [BoardPoint],
        solutions: [BoardPoint],
        markers: [BoardPoint] = [],
        goal: OGSTutorialGoal = .matchSolution
    ) {
        self.id = id
        self.chapter = chapter
        self.code = code
        self.title = title
        self.boardSize = boardSize
        self.prompt = prompt
        self.hint = hint
        self.successMessage = successMessage
        self.blackStones = blackStones
        self.whiteStones = whiteStones
        self.solutions = solutions
        self.markers = markers
        self.goal = goal
    }

    public func makeInitialBoard() -> GoBoard {
        var board = GoBoard(size: boardSize)
        for pt in blackStones {
            board.placeSetupStone(at: pt, color: .black)
        }
        for pt in whiteStones {
            board.placeSetupStone(at: pt, color: .white)
        }
        return board
    }
}

public enum OGSTutorialLibrary {
    private static func p(_ x: Int, _ y: Int) -> BoardPoint {
        BoardPoint(x: x, y: y)
    }

    public static func lessons(in chapter: OGSTutorialChapter) -> [OGSTutorialLesson] {
        all.filter { $0.chapter == chapter }
    }

    public static let all: [OGSTutorialLesson] = [
        // MARK: - 1. 规则基础 (Fundamentals)
        OGSTutorialLesson(
            id: "ogs-1-1-liberties",
            chapter: .fundamentals,
            code: "1.1",
            title: "气与提子",
            boardSize: 5,
            prompt: "棋子上下左右相邻的空点叫「气」。白子只剩最后一口气，请黑棋落子提掉它。",
            hint: "落子在白子右侧的空点，封住它最后一口气。",
            successMessage: "漂亮！填满最后一口气后，白子立即被提走并移出棋盘。",
            blackStones: [p(2, 1), p(1, 2), p(2, 3)],
            whiteStones: [p(2, 2)],
            solutions: [p(3, 2)],
            markers: [p(3, 2)],
            goal: .capture(minStones: 1)
        ),
        OGSTutorialLesson(
            id: "ogs-1-2-edge-capture",
            chapter: .fundamentals,
            code: "1.2",
            title: "利用边角提子",
            boardSize: 5,
            prompt: "边角上的棋子天生少气，只需 2～3 子就能围吃。请提掉角上的白子。",
            hint: "角部白子只有上方和左侧两条线相邻，封住最后一口气即可。",
            successMessage: "正确！角上只有两口气，边上只有三口气，是吃子效率最高的地方。",
            blackStones: [p(3, 0)],
            whiteStones: [p(4, 0)],
            solutions: [p(4, 1)],
            markers: [p(4, 1)],
            goal: .capture(minStones: 1)
        ),
        OGSTutorialLesson(
            id: "ogs-1-3-no-suicide",
            chapter: .fundamentals,
            code: "1.3",
            title: "禁入点与反提",
            boardSize: 5,
            prompt: "通常不能把子下到没气的位置（自杀），但如果同时能提掉对方棋子就完全合法！请落子中心提掉 4 颗白子。",
            hint: "直接落子在白子包围圈正中心的空点，四颗白子将同时归零。",
            successMessage: "太棒了！提子优先级高于禁入点规则，这一手看似自杀，实则合法并一次提走 4 颗白子。",
            blackStones: [p(2, 0), p(3, 1), p(1, 1), p(0, 2), p(1, 3), p(2, 4), p(3, 3), p(4, 2)],
            whiteStones: [p(2, 1), p(1, 2), p(2, 3), p(3, 2)],
            solutions: [p(2, 2)],
            markers: [p(2, 2)],
            goal: .capture(minStones: 4)
        ),
        OGSTutorialLesson(
            id: "ogs-1-4-connect",
            chapter: .fundamentals,
            code: "1.4",
            title: "连接与防断",
            boardSize: 5,
            prompt: "相连的棋子共享气数。两颗黑子斜着摆放存在断点，请补一手将它们连成一体。",
            hint: "在两颗黑子之间的交叉点粘住即可。",
            successMessage: "很好！连接后两颗黑子变成一个整体，白棋再也无法分断吃子。",
            blackStones: [p(1, 2), p(2, 1), p(2, 3)],
            whiteStones: [p(1, 1), p(3, 1), p(3, 2)],
            solutions: [p(2, 2)],
            markers: [p(2, 2)],
            goal: .matchSolution
        ),
        OGSTutorialLesson(
            id: "ogs-1-5-ko",
            chapter: .fundamentals,
            code: "1.5",
            title: "打劫（Ko）",
            boardSize: 5,
            prompt: "这种互相只差一口气、可以来回提子的形状叫「劫」。请黑棋先提掉白子（规则规定白方不能立刻回提）。",
            hint: "下在黑棋三子围住的中心左侧空点，提走那颗孤立白子。",
            successMessage: "成功提劫！按照劫规则，白方必须先在别处「找劫材」，下一手才能考虑回提。",
            blackStones: [p(1, 2), p(2, 1), p(2, 3)],
            whiteStones: [p(2, 2), p(3, 1), p(3, 3), p(4, 2)],
            solutions: [p(3, 2)],
            markers: [p(3, 2)],
            goal: .capture(minStones: 1)
        ),

        // MARK: - 2. 眼与死活 (Eyes & Life/Death)
        OGSTutorialLesson(
            id: "ogs-2-1-one-eye",
            chapter: .lifeAndDeath,
            code: "2.1",
            title: "一眼不能活",
            boardSize: 7,
            prompt: "一块棋必须做出「两只真眼」才能永久存活。白棋目前只有一只眼，请从外侧紧气并准备点杀。",
            hint: "白棋只剩唯一一口外气，直接填上即可整块提走。",
            successMessage: "干得好！只有一只眼的棋群，对方填满外气后就可以直接扑进去提光。",
            blackStones: [
                p(0, 2), p(1, 2), p(2, 2), p(2, 1), p(2, 0),
                p(3, 0), p(3, 1)
            ],
            whiteStones: [p(0, 1), p(1, 1), p(1, 0)],
            solutions: [p(0, 0)],
            goal: .capture(minStones: 3)
        ),
        OGSTutorialLesson(
            id: "ogs-2-2-make-two-eyes",
            chapter: .lifeAndDeath,
            code: "2.2",
            title: "做出两只真眼",
            boardSize: 7,
            prompt: "黑棋被白棋包围在角上，请在内部关键点落子，把空间隔成两只独立的真眼。",
            hint: "落子在中间的分隔点，让白棋无论下左边还是右边都无法一次提光。",
            successMessage: "活棋成功！有了两只真眼，白棋在任何一只眼里落子都会变成禁入点。",
            blackStones: [
                p(0, 1), p(1, 1), p(2, 1), p(3, 1), p(3, 0)
            ],
            whiteStones: [
                p(0, 2), p(1, 2), p(2, 2), p(3, 2), p(4, 2), p(4, 1), p(4, 0)
            ],
            solutions: [p(1, 0)],
            markers: [p(1, 0)],
            goal: .matchSolution
        ),
        OGSTutorialLesson(
            id: "ogs-2-3-false-eye",
            chapter: .lifeAndDeath,
            code: "2.3",
            title: "识破假眼",
            boardSize: 7,
            prompt: "如果眼位的斜角被对手控制且无法粘住，就是「假眼」。请黑棋落子打吃白子，把假眼彻底破掉。",
            hint: "紧住角边白子的外气，白子只要不自杀就只能眼看假眼崩塌。",
            successMessage: "准确！一旦斜角断掉，所谓的「眼」只是等待被提子的断点。",
            blackStones: [p(0, 2), p(1, 2), p(2, 1), p(2, 0), p(3, 1)],
            whiteStones: [p(0, 1), p(1, 0), p(1, 1)],
            solutions: [p(0, 0)],
            goal: .capture(minStones: 3)
        ),
        OGSTutorialLesson(
            id: "ogs-2-4-vital-point-three",
            chapter: .lifeAndDeath,
            code: "2.4",
            title: "直三点杀（我的要点即敌之要点）",
            boardSize: 7,
            prompt: "角上连续三个空点叫「直三」。黑棋先手时，占住正中那个要点就能净杀白棋！",
            hint: "占住中间的空点，让白棋无论挡哪边都做不出两眼。",
            successMessage: "经典杀招！「敌之要点即我之要点」，占住中点后白棋再无活路。",
            blackStones: [p(0, 2), p(1, 2), p(2, 2), p(3, 2), p(3, 1), p(3, 0)],
            whiteStones: [p(0, 1), p(1, 1), p(2, 1)],
            solutions: [p(1, 0)],
            markers: [p(1, 0)],
            goal: .matchSolution
        ),

        // MARK: - 3. 吃子技巧 (Basic Skills)
        OGSTutorialLesson(
            id: "ogs-3-1-atari-to-edge",
            chapter: .basicSkills,
            code: "3.1",
            title: "往边线打吃",
            boardSize: 9,
            prompt: "打吃时要把对方赶向棋盘边线（死亡线），而不是赶向开阔的中央。请做出正确的打吃。",
            hint: "从白子上方封口，迫使它只能往底线逃跑。",
            successMessage: "正确！往中央打吃对方气会越来越长，往边线赶才容易形成绝境。",
            blackStones: [p(3, 2), p(5, 2)],
            whiteStones: [p(4, 2)],
            solutions: [p(4, 3)],
            goal: .matchSolution
        ),
        OGSTutorialLesson(
            id: "ogs-3-2-ladder",
            chapter: .basicSkills,
            code: "3.2",
            title: "征子（Ladder）",
            boardSize: 9,
            prompt: "通过连续不断的打吃，像楼梯一样把对方赶向边线叫「征子」。请下出继续征子的那一步。",
            hint: "让白子始终只剩一口气，不能给它长出两口气的机会。",
            successMessage: "漂亮！征子成立时，对方不管怎么跑都只能多送一颗子。",
            blackStones: [p(2, 3), p(3, 4), p(4, 3), p(2, 2)],
            whiteStones: [p(3, 3), p(3, 2)],
            solutions: [p(4, 2)],
            goal: .matchSolution
        ),
        OGSTutorialLesson(
            id: "ogs-3-3-net",
            chapter: .basicSkills,
            code: "3.3",
            title: "枷吃（Net）",
            boardSize: 9,
            prompt: "不用紧贴打吃，只需隔一格在斜上方罩住，让白子往哪跑都跑不掉，这叫「枷吃」。",
            hint: "看白子往上逃跑的交叉出口，虚罩在斜上方。",
            successMessage: "太帅了！枷吃是围棋里最优雅的吃子技巧之一，即使征子不利也常能用枷吃解决。",
            blackStones: [p(3, 4), p(4, 3), p(5, 5)],
            whiteStones: [p(4, 4)],
            solutions: [p(3, 5), p(5, 4)],
            goal: .matchSolution
        ),
        OGSTutorialLesson(
            id: "ogs-3-4-double-atari",
            chapter: .basicSkills,
            code: "3.4",
            title: "双打吃（Double Atari）",
            boardSize: 9,
            prompt: "一石二鸟！请落下一子，同时让两颗白子都只剩最后一口气。",
            hint: "找到同时紧住两颗白子气口的交叉点。",
            successMessage: "精彩的双打吃！白棋最多只能救活一颗，另一颗必死无疑。",
            blackStones: [p(2, 4), p(4, 2), p(5, 4), p(4, 5)],
            whiteStones: [p(3, 4), p(4, 3)],
            solutions: [p(3, 3)],
            markers: [p(3, 3)],
            goal: .matchSolution
        ),
        OGSTutorialLesson(
            id: "ogs-3-5-snapback",
            chapter: .basicSkills,
            code: "3.5",
            title: "扑与紧气（倒扑起手）",
            boardSize: 9,
            prompt: "从内侧紧气把白棋压缩到只剩一口气！请落子在白棋 L 形的缺口处。",
            hint: "落在白棋三子内弯处的交叉点，白棋瞬间只剩最后一口气。",
            successMessage: "精准！白棋被压成一口气，无论是否挣扎都已陷入绝境。",
            blackStones: [
                p(2, 3), p(2, 4), p(3, 2), p(4, 2), p(5, 3), p(5, 4), p(4, 5)
            ],
            whiteStones: [p(3, 3), p(3, 4), p(4, 3)],
            solutions: [p(4, 4)],
            markers: [p(4, 4)],
            goal: .matchSolution
        ),

        // MARK: - 4. 对杀与紧气 (Capturing Races)
        OGSTutorialLesson(
            id: "ogs-4-1-outside-liberty",
            chapter: .capturingRaces,
            code: "4.1",
            title: "对杀先紧外气",
            boardSize: 9,
            prompt: "黑白两块棋互相咬住对杀时，优先紧对方的外气。请直接提掉左侧白棋。",
            hint: "白子只剩最后一口外气，直接填上结束对杀。",
            successMessage: "赢下对杀！只要比对手快一步紧完气，自己再危险也能死里逃生。",
            blackStones: [p(1, 3), p(2, 2), p(2, 4), p(3, 2), p(4, 3)],
            whiteStones: [p(2, 3), p(3, 3), p(3, 4)],
            solutions: [p(4, 4)],
            goal: .matchSolution
        ),
        OGSTutorialLesson(
            id: "ogs-4-2-race-win",
            chapter: .capturingRaces,
            code: "4.2",
            title: "紧气提子赢得对杀",
            boardSize: 9,
            prompt: "双方气数很紧，轮到黑棋先手。请找出能立刻提子、彻底化解危机的关键一手。",
            hint: "观察白子哪一块只剩最后一口气。",
            successMessage: "干净利落！提掉白子后黑棋气数瞬间暴涨，对杀完胜。",
            blackStones: [p(1, 2), p(2, 1), p(2, 3), p(4, 2), p(4, 4)],
            whiteStones: [p(2, 2), p(3, 2), p(3, 3), p(3, 4)],
            solutions: [p(3, 1)],
            goal: .matchSolution
        ),
        OGSTutorialLesson(
            id: "ogs-4-3-eye-wins-race",
            chapter: .capturingRaces,
            code: "4.3",
            title: "有眼杀无眼",
            boardSize: 9,
            prompt: "对杀中「一只眼」的价值非常巨大：它逼对方必须先填完外气。请黑棋稳稳紧住白棋外气。",
            hint: "紧住白棋最外侧那口气即可。",
            successMessage: "正确！在紧气对杀里，有眼的一方往往能稳赢无眼的一方。",
            blackStones: [p(0, 1), p(1, 0), p(1, 1), p(2, 1), p(3, 1), p(3, 0)],
            whiteStones: [p(0, 2), p(1, 2), p(2, 2), p(3, 2), p(4, 1)],
            solutions: [p(4, 0)],
            goal: .matchSolution
        ),

        // MARK: - 5. 棋形与原则 (Basic Principles)
        OGSTutorialLesson(
            id: "ogs-5-1-tiger-mouth",
            chapter: .shapeAndPrinciples,
            code: "5.1",
            title: "虎口（Tiger's Mouth）",
            boardSize: 9,
            prompt: "三颗子围成一个开口叫「虎口」，对手不敢轻易闯入。请黑棋补成虎口守住断点。",
            hint: "在斜向缺口处补上一子，形成结实的三角虎口。",
            successMessage: "好形！虎口既结实又省手数，是守住要点和防断的常用棋形。",
            blackStones: [p(3, 4), p(4, 3), p(5, 4)],
            whiteStones: [p(4, 5), p(3, 5)],
            solutions: [p(4, 4)],
            markers: [p(4, 4)],
            goal: .matchSolution
        ),
        OGSTutorialLesson(
            id: "ogs-5-2-bamboo-joint",
            chapter: .shapeAndPrinciples,
            code: "5.2",
            title: "竹节形与连接",
            boardSize: 9,
            prompt: "两对小跳对齐组成的「竹节形」通常很难切断，但对手紧逼时要及时加固。请黑棋连回中腹。",
            hint: "补住两块黑棋之间的连接点。",
            successMessage: "连接牢固！保持棋形弹性与连通，比盲目冲锋更重要。",
            blackStones: [p(2, 3), p(2, 4), p(4, 3), p(4, 4)],
            whiteStones: [p(3, 5), p(3, 2)],
            solutions: [p(3, 3), p(3, 4)],
            goal: .matchSolution
        ),
        OGSTutorialLesson(
            id: "ogs-5-3-avoid-empty-triangle",
            chapter: .shapeAndPrinciples,
            code: "5.3",
            title: "好形扩张（避免愚形）",
            boardSize: 9,
            prompt: "三颗子挤成实心L形叫「愚形空三角」，效率低下。面对白子，请用更舒展的「飞/跳」扩大势力。",
            hint: "不要紧贴己方两子挤成三角，往前一步小飞或跳出去。",
            successMessage: "舒展的好形！下围棋尽量让每颗棋子都发挥最大效率，少走愚形。",
            blackStones: [p(2, 2), p(2, 3)],
            whiteStones: [p(5, 3)],
            solutions: [p(3, 4), p(4, 3), p(4, 2)],
            goal: .matchSolution
        ),
        OGSTutorialLesson(
            id: "ogs-5-4-cut",
            chapter: .shapeAndPrinciples,
            code: "5.4",
            title: "果断切断（Cut）",
            boardSize: 9,
            prompt: "白棋两子斜向摆放留有明显断点。请黑棋一刀切开，把白棋分成两块各自为战！",
            hint: "直接落在两颗白子的交叉断点上。",
            successMessage: "漂亮的分断！切开对手后，可以同时攻击两块孤棋获取主动权。",
            blackStones: [p(3, 4), p(4, 3)],
            whiteStones: [p(3, 3), p(4, 4)],
            solutions: [p(3, 2), p(4, 2), p(2, 3), p(2, 4)],
            goal: .matchSolution
        ),

        // MARK: - 6. 布局与收官 (Opening & Endgame)
        OGSTutorialLesson(
            id: "ogs-6-1-corner-first",
            chapter: .openingAndEndgame,
            code: "6.1",
            title: "金角银边草肚皮",
            boardSize: 9,
            prompt: "开局空盘时，角部围地效率最高，其次是边，中央最难围地。请占领右下角的星位。",
            hint: "在 9×9 棋盘上，星位是距离两条边各 3 线的交叉点。",
            successMessage: "开局教科书！角部只需少量棋子就能借助两条边线快速围出大块实地。",
            blackStones: [p(2, 2)],
            whiteStones: [p(6, 2)],
            solutions: [p(6, 6), p(2, 6)],
            markers: [p(6, 6)],
            goal: .matchSolution
        ),
        OGSTutorialLesson(
            id: "ogs-6-2-enclose-corner",
            chapter: .openingAndEndgame,
            code: "6.2",
            title: "守角围地",
            boardSize: 9,
            prompt: "占了角以后，再下一手把角部开口封住叫「守角」。请完成左下角小飞守角。",
            hint: "在角部黑子斜向延展一格，封住通往边线的缺口。",
            successMessage: "稳健！守角后角地基本落袋为安，对手很难轻易打入破坏。",
            blackStones: [p(2, 6)],
            whiteStones: [p(6, 2), p(6, 6)],
            solutions: [p(3, 4), p(4, 5), p(1, 4)],
            goal: .matchSolution
        ),
        OGSTutorialLesson(
            id: "ogs-6-3-endgame-boundary",
            chapter: .openingAndEndgame,
            code: "6.3",
            title: "官子收束（边界收空）",
            boardSize: 9,
            prompt: "到了终局前，每一目边界都要仔细收束。请黑棋挡在最关键的边界点，防止白棋继续侵入黑地。",
            hint: "在黑白边界的唯一缺口处拦住白棋。",
            successMessage: "收官精准！双方都觉得无利可图时连续「虚着（Pass）」，就可以进入点目数子阶段。",
            blackStones: [
                p(3, 0), p(3, 1), p(3, 2), p(3, 3), p(3, 4), p(3, 6), p(3, 7), p(3, 8)
            ],
            whiteStones: [
                p(4, 0), p(4, 1), p(4, 2), p(4, 3), p(4, 4), p(4, 6), p(4, 7), p(4, 8)
            ],
            solutions: [p(3, 5)],
            markers: [p(3, 5)],
            goal: .matchSolution
        )
    ]
}
