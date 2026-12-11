import Foundation

public enum AcademyCategory: String, CaseIterable, Identifiable, Sendable {
    case beginner = "从零开始"
    case tactics = "吃子与手筋"
    case joseki = "布局与定式"
    case puzzles = "死活闯关"
    case classics = "名局精解"
    case appGuide = "软件操作"

    public var id: String { rawValue }
}

public struct AcademyQuiz: Equatable, Sendable {
    public let question: String
    public let options: [String]
    public let correctIndex: Int
    public let explanation: String

    public init(question: String, options: [String], correctIndex: Int, explanation: String) {
        self.question = question
        self.options = options
        self.correctIndex = correctIndex
        self.explanation = explanation
    }
}

public struct RealGameRef: Equatable, Sendable {
    public let title: String
    public let detail: String
    public let classicGameID: String?
    public let jumpMove: Int?

    public init(title: String, detail: String, classicGameID: String? = nil, jumpMove: Int? = nil) {
        self.title = title
        self.detail = detail
        self.classicGameID = classicGameID
        self.jumpMove = jumpMove
    }
}

public struct AcademyLesson: Identifiable, Equatable, Sendable {
    public let id: String
    public let category: AcademyCategory
    public let stepNumber: Int?
    public let levelBadge: String?
    public let title: String
    public let subtitle: String
    public let content: String
    public let keyTakeaways: [String]
    public let demoSGF: String?
    public let demoStartMove: Int?
    public let classicGameID: String?
    public let practicePuzzleID: String?
    public let quickQuiz: AcademyQuiz?
    public let realGameRefs: [RealGameRef]

    public init(
        id: String,
        category: AcademyCategory,
        stepNumber: Int? = nil,
        levelBadge: String? = nil,
        title: String,
        subtitle: String,
        content: String,
        keyTakeaways: [String] = [],
        demoSGF: String? = nil,
        demoStartMove: Int? = nil,
        classicGameID: String? = nil,
        practicePuzzleID: String? = nil,
        quickQuiz: AcademyQuiz? = nil,
        realGameRefs: [RealGameRef] = []
    ) {
        self.id = id
        self.category = category
        self.stepNumber = stepNumber
        self.levelBadge = levelBadge
        self.title = title
        self.subtitle = subtitle
        self.content = content
        self.keyTakeaways = keyTakeaways
        self.demoSGF = demoSGF
        self.demoStartMove = demoStartMove
        self.classicGameID = classicGameID
        self.practicePuzzleID = practicePuzzleID
        self.quickQuiz = quickQuiz
        self.realGameRefs = realGameRefs
    }
}

public enum GoAcademyLibrary {
    public static let lessons: [AcademyLesson] = [
        // MARK: - 1. 从零开始（参考 OGS Learn to Play Go 渐进课程）
        AcademyLesson(
            id: "rule-board-liberties-intro",
            category: .beginner,
            stepNumber: 1,
            levelBadge: "零基础",
            title: "认识棋盘、落子与棋子的「气」",
            subtitle: "第 1 课：从第一颗棋子开始",
            content: "围棋由黑先白后交替落子在棋盘线的「交叉点」上（不是格子里）。棋子直线紧邻的空交叉点称为「气」。因为边界不同，一颗棋子在中腹有 4 口气，在边线上只有 3 口气，而在角落里只有 2 口气。",
            keyTakeaways: [
                "落子在线条交叉点，黑棋先走、白棋后走",
                "中腹一子 4 气、边上一子 3 气、角上一子 2 气",
                "同色棋子直线相连后共用所有气，气越长越安全"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[第 1 课：中腹、边线与角部的「气」对比。]PB[黑方教学]PW[白方教学];B[ee]C[黑 1 落在天元 E5：四周有 4 个紧邻交叉点，因此拥有 4 口气。];W[ea]C[白 2 落在边线 E9：紧贴棋盘边缘，只剩左、右、下 3 口气。];B[aa]C[黑 3 落在角部 A9：受两条边线限制，只剩右、下 2 口气。];W[fe]C[白 4 贴在黑 1 右侧 F5：黑白相邻各少 1 气（黑 1 剩 3 气，白 4 也有 3 气）。])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "一颗单独落在棋盘最角落（A1）的棋子，一共有几口气？",
                options: ["2 口气", "3 口气", "4 口气"],
                correctIndex: 0,
                explanation: "角上只有两条邻边可以伸出气，因此一子在角上只有 2 口气（边上 3 气，中腹 4 气）。"
            )
        ),
        AcademyLesson(
            id: "rule-liberties-capture",
            category: .beginner,
            stepNumber: 2,
            levelBadge: "零基础",
            title: "叫吃与提子（吃掉对方的棋）",
            subtitle: "第 2 课：围棋最核心的胜负动作",
            content: "当一块棋只剩最后 1 口气时称为「叫吃（打吃）」，MacGo 会用橙色圆圈提醒你。只要把对方棋块的所有气都堵死（气数降为 0），就可以把这些棋子从棋盘上提走。",
            keyTakeaways: [
                "对方只剩 1 口气就是「叫吃」，再堵最后一口气即可提子",
                "相连的整块棋只要没气了就会被一起提走",
                "自己被叫吃时，可以往空位长气或反提对方来救活"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[叫吃与提子演示：堵住对方最后 1 口气即可提走。]PB[黑方教学]PW[白方教学];B[ba]C[黑 1 占 B9，控制角部入口。];W[aa]C[白 2 落子角部 A9，此时白棋只剩 A8 最后 1 口气（已被「叫吃」）。];B[ab]C[黑 3 堵住 A8 最后一口气，白棋气数为 0，立刻被从棋盘提走！])",
            demoStartMove: 0,
            practicePuzzleID: "tsumego-1-capture-corner",
            quickQuiz: AcademyQuiz(
                question: "对方一块棋还剩最后 1 口气时称为什么？",
                options: ["叫吃（打吃）", "打劫", "双活"],
                correctIndex: 0,
                explanation: "只剩 1 口气叫做「叫吃/打吃」，再把这最后 1 口气堵住就能提走对方整块棋。"
            )
        ),
        AcademyLesson(
            id: "rule-connect-cut",
            category: .beginner,
            stepNumber: 3,
            levelBadge: "零基础",
            title: "连接、长气与切断",
            subtitle: "第 3 课：团结起来才不会被分而歼之",
            content: "实战中孤立的单子容易被逐个击破，因此要把己方棋子「连」成一块共享气数；反过来，切断对手两块棋的联络（「分断」）往往是进攻的起点。最常见的连接手筋包括粘、虎口与双。",
            keyTakeaways: [
                "「粘」是最结实的连接，「虎口」既连接又防切断",
                "被叫吃时优先考虑「长出」或「粘接」来增加气数",
                "看到对手棋形有斜角断点时，可观察能否直接冲断"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[连接与切断演示：用「虎口」稳稳连成一片。]PB[黑方教学]PW[白方教学];B[dd]C[黑 1 占 D6。];W[de]C[白 2 在 D5 贴靠施压。];B[ee]C[黑 3 在 E5 托，形成斜角联络。];W[ef]C[白 4 在 E4 扳，试图阻断黑棋向右发展。];B[fd]C[黑 5 占 F6，形成隔一路的虎口雏形。];W[ce]C[白 6 在 C5 虎视眈眈，瞄准黑棋 E6 断点。];B[ed]C[黑 7 落子 E6「虎口」连接！三颗黑子稳稳连成一块，白棋无法分断。])",
            demoStartMove: 0,
            practicePuzzleID: "tsumego-18-cut-and-capture"
        ),
        AcademyLesson(
            id: "rule-suicide",
            category: .beginner,
            stepNumber: 4,
            levelBadge: "零基础",
            title: "禁入点（禁止自杀）与提子优先",
            subtitle: "第 4 课：不能白白送死，但提子例外",
            content: "如果落子后己方棋块气数为 0，且没有提掉对方任何棋子，这个位置就是「禁入点」，规则禁止落子（MacGo 悬停会提示红叉）。但若这手棋恰好能把对方整块棋的气堵光并提掉，则是合法的「提子优先」。",
            keyTakeaways: [
                "落子后自己没气且吃不到对手 = 禁入点（禁止自杀）",
                "落子后能立刻提掉对手棋子腾出气 = 合法（提子优先）"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[禁入点与提子优先演示：左上角 A9 被黑两子围死，白不可落子自杀；右上角 J9 虽看似无气，但黑落子能提掉白两子，属于合法「提子优先」。]PB[黑方教学]PW[白方教学]AB[ba][ab][ga][hb][ic]AW[ha][ib];B[ia]C[黑 1 落子 J9！虽然自身看似没气，但恰好把白 H9、J8 两子气数归零，规则「提子优先」允许合法提掉白棋。];W[ee]C[反观左上角 A9 已被黑 B9、A8 围死，白方若落子 A9 既无气又提不到黑棋，属于禁止落子的「禁入点」。])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "某个空点落子后己方没有气，但如果能立刻提掉对方棋子，这手棋合法吗？",
                options: ["合法（提子优先）", "不合法（算禁入点）"],
                correctIndex: 0,
                explanation: "规则遵循「提子优先」：只要落子后能吃掉对方棋子从而腾出气来，就不是自杀禁入点。"
            )
        ),
        AcademyLesson(
            id: "rule-ko",
            category: .beginner,
            stepNumber: 5,
            levelBadge: "零基础",
            title: "打劫（Ko）规则",
            subtitle: "第 5 课：防止无限来回提子",
            content: "双方可以互相单子反提的棋形称为「劫」。为了防止对局无限循环，规则规定：一方提劫后，对方不能在下一手立刻回提，必须先在棋盘其他地方走一手（「寻劫材」），之后才能把劫提回来。",
            keyTakeaways: [
                "提劫后，对手不能「立即回提」同一个点",
                "想回提必须先走一手「劫材」逼对手应一手，再回来提劫"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[打劫规则演示：黑 1 提劫后，白不能立刻回提，必须先在别处寻劫材。]PB[黑方教学]PW[白方教学]AB[db][dd][ec]AW[cb][cd][bc][dc];B[cc]C[黑 1 在 C7 提劫吃掉白一子！此时白方禁止立即原位回提 D7。];W[gg]C[白 2 只能先在别处 G3 落子「寻劫材」，等待黑方应对。];B[gf]C[黑 3 应劫补棋后，打劫的禁手限制随之解除。];W[dc]C[白 4 终于可以合法在 D7 回提！这就是围棋的「打劫」循环规则。])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "打劫时，黑棋刚刚提掉白一子，白棋下一手可以立刻原位回提吗？",
                options: ["不可以，必须先在别处走一手寻劫材", "可以，随时直接回提"],
                correctIndex: 0,
                explanation: "为防止无限循环，提劫后对方不能立刻回提，必须先在棋盘其他地方走一手「劫材」。"
            )
        ),
        AcademyLesson(
            id: "rule-eyes",
            category: .beginner,
            stepNumber: 6,
            levelBadge: "零基础",
            title: "真眼与活棋（两眼活）",
            subtitle: "第 6 课：为什么两只真眼永远杀不死",
            content: "被己方棋子完全围住、且斜角也稳固控制的单个空点称为「真眼」。一块棋只要拥有两只独立的真眼，对手永远无法同时堵死两只眼（因为每只眼都是对手的禁入点），这块棋就成了打不死的「活棋」。",
            keyTakeaways: [
                "只有 1 只眼最终会被对手填满外气后扑杀",
                "拥有 2 只独立真眼，对手永远无法同时填满，彻底做活"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[两眼活棋演示：角上已有 1 只真眼，再补一手做出第 2 只真眼。]AB[ab][ba][bb][cb][da]AW[ac][bc][cc][dc][ec][eb][ea];B[db]C[黑 1 在 D8 补强防断，角上立刻形成 A9 与 C9 两只独立真眼，白棋永远无法同时堵死！])",
            demoStartMove: 0,
            practicePuzzleID: "tsumego-5-make-two-eyes",
            quickQuiz: AcademyQuiz(
                question: "一块棋最少需要几只独立的「真眼」才能成为杀不死的活棋？",
                options: ["1 只", "2 只", "3 只"],
                correctIndex: 1,
                explanation: "拥有 2 只独立真眼后，对手永远无法一手同时堵死两只眼，每一步点眼都是禁入点，因此彻底做活。"
            )
        ),
        AcademyLesson(
            id: "rule-seki",
            category: .beginner,
            stepNumber: 7,
            levelBadge: "零基础",
            title: "双活（Seki）：互不能杀的平衡",
            subtitle: "第 7 课：公气与双活点目",
            content: "当黑白双方棋块彼此包围、共用最后几口「公气」，且任何一方先去紧对方的气都会立刻变成自撞送吃时，这种双方都无法吃掉对方的局面就叫做「双活（Seki）」。终局时双活棋块均算作活棋。",
            keyTakeaways: [
                "双方共用最后几口公气，谁先紧气谁被反杀",
                "终局点目时双活双方都是活棋，切忌画蛇添足去紧气"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[双活（Seki）经典棋形：黑 1 封住外气后，角上黑三子与白棋块共用 B8 与 C9 两口公气，谁先紧气谁就被反吃，因此双方均活。]AB[aa][ab][ba][bd][cd][dd][ed][ec][eb][ea]AW[ac][bc][cc][cb][dc][db][da];B[ad]C[黑 1 在 A6 封住白棋最后一口外气！现在双方共用 B8 与 C9 两口公气，谁先紧气都会自撞剩 1 气而被对方反提，形成「双活」。])",
            demoStartMove: 0,
            practicePuzzleID: "tsumego-58-corner-seki-avoid-ko"
        ),
        AcademyLesson(
            id: "rule-pass-scoring",
            category: .beginner,
            stepNumber: 8,
            levelBadge: "零基础",
            title: "虚着、终局与中国规则数子",
            subtitle: "第 8 课：一盘棋怎么结束、怎么算谁赢",
            content: "当双方都认为没有可争之空或可下之子时，可点击「虚着」（停一手）。连续两手虚着即进入「终局点目」。MacGo 采用中国规则数子法（黑贴 7.5 目）：活子数 + 围住的空点，加上白方贴目后多者获胜。",
            keyTakeaways: [
                "双方连续两手「虚着」即进入终局点目",
                "中国规则：子空皆地，分先黑贴 7.5 目（让子局贴 0.5 目）"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[终局数子示意：黑稳围左侧、白稳围右侧，收完最后边界后即可连续虚着进入数子。]AB[da][db][dc][dd][de][df][dg][dh][di]AW[fa][fb][fc][fd][fe][ff][fg][fh][fi];B[ee]C[黑 1 占中路边界要点 E5。];W[ef]C[白 2 在 E4 挡住完成双方边界划分！此时棋盘已无争点，双方连续「虚着」即可点目算胜负。])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "棋局进行中，双方连续几手选择「虚着」（停一手）会正式进入终局点目？",
                options: ["连续 1 手", "连续 2 手", "连续 3 手"],
                correctIndex: 1,
                explanation: "当黑白双方连续两手均选择虚着（都同意棋盘无处可争），对局即进入终局点目阶段。"
            )
        ),
        AcademyLesson(
            id: "rule-basic-shapes",
            category: .beginner,
            stepNumber: 9,
            levelBadge: "零基础",
            title: "棋盘基本步法：跳、飞、尖、扳",
            subtitle: "第 9 课：看懂棋书与解说里的常用术语",
            content: "掌握基本步法术语能让你立刻看懂职业解说：\n•「长」：紧贴己方棋子往旁直线延伸。\n•「跳」：隔一个空位直线前进（单关跳），既快又有弹力。\n•「小飞」：象棋「马步」日字形前进，兼顾效率与联络。\n•「尖」：紧贴己方棋子的斜角行棋，联络极其稳固。",
            keyTakeaways: [
                "「长 / 尖」重在稳固联络与长气",
                "「跳 / 小飞」重在兼顾扩张速度与防断"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[基本步法演示：依次认识单关跳、小飞、扳与小尖。];B[cc]C[黑 1 占 C7（三三位置）。];W[gg]C[白 2 占右下角 G3。];B[ec]C[黑 3 落在 E7，与 C7 直线隔一格，称为「单关跳」。];W[ge]C[白 4 从 G3 跳到 G5，同样是单关跳扩张。];B[gd]C[黑 5 落在 G6，与 E7 呈日字对角，称为「小飞」。];W[fd]C[白 6 在 F6 贴靠黑子试探。];B[fe]C[黑 7 紧贴白子斜角挡住，称为「扳」，压制白棋出头！];W[ce]C[白 8 在左侧 C5 占边。];B[dd]C[黑 9 落在 D6，紧贴 C7 斜角称为「小尖」，稳固连接。])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "类似中国象棋里「马走日」的斜线步法，在围棋中称为什么？",
                options: ["小飞", "小尖", "单关跳"],
                correctIndex: 0,
                explanation: "「日」字对角叫小飞；直线隔一格叫单关跳；斜邻一格叫小尖。"
            )
        ),
        AcademyLesson(
            id: "rule-first-9x9-game",
            category: .beginner,
            stepNumber: 10,
            levelBadge: "零基础",
            title: "如何下完人生第一盘 9 路围棋",
            subtitle: "第 10 课：从开局到终局的完整实战节奏",
            content: "学完规则后，建议先用 9×9 小棋盘与入门 AI 对弈：\n1. 开局前 4 手先占天元或 3-3/3-4 角部大场。\n2. 中盘多观察自己棋块的气数与断点，遇到橙色「叫吃」提示及时长气或连接。\n3. 边界都划分清楚后，双方连续「虚着」即可点目看胜负。",
            keyTakeaways: [
                "先角后边再中腹，保持棋块连成一片",
                "少下无意义的「自己撞气」，随时留意叫吃"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[9路完整实战示范：占角 -> 接触战 -> 定型边界。];B[ee]C[黑 1 先占天元 E5，辐射全局。];W[cc]C[白 2 占左上角 C7，抢占实地。];B[ge]C[黑 3 在右侧 G5 占领大场。];W[cg]C[白 4 守住左下角 C3。];B[ce]C[黑 5 靠入 C5，展开左侧接触战。];W[de]C[白 6 扳住抵抗。];B[dd]C[黑 7 反扳争夺主动权。];W[cd]C[白 8 粘住护角。];B[df]C[黑 9 顺势下长，稳定中间阵地。];W[cf]C[白 10 挡住左下边空。];B[dg]C[黑 11 继续压迫延伸边界。];W[ec]C[白 12 抢占上边 E7，完成初期定型。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "rule-bad-shapes-intro",
            category: .beginner,
            stepNumber: 11,
            levelBadge: "零基础",
            title: "避开坏棋形：空三角与自紧气",
            subtitle: "第 11 课：为什么老手说「愚形三角不要下」",
            content: "初学者常在不知不觉中走出三颗棋子呈 L 形的「空三角」（第四个角空着但没有对方棋子），它既不增加眼位也只长很少的气，效率极低；另外，自己把己方棋块的气填紧（「撞气」）也非常危险。",
            keyTakeaways: [
                "没有被对手逼迫时，尽量不走「空三角」",
                "保护自己棋块的外气，不要轻易自己撞气"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[愚形三角警示：避免无谓撞出低效的「空三角」。];B[dd]C[黑 1 占 D6。];W[ed]C[白 2 贴靠。];B[de]C[黑 3 粘住后，与 D6、E5 的白子对峙。];W[ee]C[白 4 长出，继续施压。];B[ec]C[黑 5 试图从上方扳压。];W[dc]C[白 6 反扳挡住。];B[cc]C[黑 7 在此形成了效率较低的 L 形「空三角」，未增加眼位且气数有限。];W[db]C[白 8 顺势抢占二路要点，黑棋外势尽失。])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "三颗己方棋子连成 L 形且内角没有对方棋子逼迫，这种低效棋形通常称为什么？",
                options: ["空三角（愚形）", "虎口", "双活"],
                correctIndex: 0,
                explanation: "空三角浪费了一手棋的效率，气数和眼位收益都很低，实战应尽量避免。"
            )
        ),
        AcademyLesson(
            id: "rule-19x19-transition",
            category: .beginner,
            stepNumber: 12,
            levelBadge: "入门",
            title: "19 路大棋盘上手指南",
            subtitle: "第 12 课：从 9 路小棋盘迈向标准 19 路",
            content: "19 路棋盘共有 361 个交叉点，比 9 路宽广得多。下 19 路时记住三大原则：\n1. 先占四个空角（星位 4-4 或小目 3-4），不要一上来就下在宽阔的中腹。\n2. 局部定型后及时「脱先」去抢占别处大场，不要在一角纠缠到底。\n3. 遇到弱棋记得「拆二/拆三」建立根基。",
            keyTakeaways: [
                "前 10 手围绕四个角和边路大场展开",
                "学会「脱先」换取全局更大价值"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[19 路标准开局节奏：先占四角，再挂角与拆边扩张。];B[pd]C[黑 1 先占右上星位 Q16。];W[dp]C[白 2 占左下星位 D4。];B[pp]C[黑 3 占右下星位 Q4。];W[dd]C[白 4 占左上星位 D16，四角各有所属。];B[fq]C[黑 5 小飞挂左下角，展开角部攻防。];W[cn]C[白 6 顺势向左边一间高跳守角兼拆边。];B[qf]C[黑 7 转身守住右上角并扩张右侧。];W[nc]C[白 8 小飞挂入右上，试探黑棋方向。];B[jd]C[黑 9 上边拆边呼应，抢占大场。])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "19 路棋盘开局阶段，最优先抢占的位置通常是哪里？",
                options: ["四个角部（星位或小目）", "天元正中心", "一路边角"],
                correctIndex: 0,
                explanation: "金角银边草肚皮，19 路开局应优先抢占效率最高的四个角部。"
            )
        ),

        // MARK: - 2. 吃子与手筋（OGS Basics & Puzzles 进阶）
        AcademyLesson(
            id: "rule-false-eye",
            category: .tactics,
            stepNumber: 1,
            levelBadge: "入门",
            title: "真眼与假眼识别",
            subtitle: "为什么看起来有两只眼还是被杀了？",
            content: "初学者最容易吃亏的是把「假眼」当成真眼：真眼要求眼位斜角也由己方控制（边上占 2 个、角上占 1 个）。如果斜角被对方占领且没有补棋手段，构成眼位的棋块其实互不相连，气紧时会被对手直接「破眼」。",
            keyTakeaways: [
                "中腹真眼至少占 3 个斜角，边上至少 2 个，角上必须占 1 个",
                "斜角失守的眼位通常是假眼，气紧时可直接扑入破眼"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[假眼破眼演示：斜角被占时眼位随时可能变成「假眼」，被对手扑入提子。]AB[bb][cb][cc][bc][ca][ad]AW[ab][ba];B[ac]C[黑 1 在 A7 堵住！现在 A9 看似被白两子围住，但斜角 B8 已被黑占，A8 与 B9 互不相连！];W[gg]C[白 2 若脱先下别处，角上两子已成各自仅剩 1 气的「假眼」。];B[aa]C[黑 3 直接落子 A9，同时提走 A8、B9 两颗白子！])",
            demoStartMove: 0,
            practicePuzzleID: "tsumego-8-throw-in-false-eye"
        ),
        AcademyLesson(
            id: "rule-snapback-double-atari",
            category: .tactics,
            stepNumber: 2,
            levelBadge: "入门",
            title: "双打吃与扑（倒扑）",
            subtitle: "一子两用的经典吃子手筋",
            content: "「双打吃」指落下一子后同时使对方的两块棋各剩 1 口气，对方只能救一块而必丢另一块。「扑」则是主动送入对方虎口让对方提掉，使对方提子后形成只剩 1 气的棋形，从而立刻反提回来，称为「倒扑」。",
            keyTakeaways: [
                "双打吃：一手棋同时叫吃两块对手棋，必得其一",
                "倒扑：主动送吃 1 子逼对手自紧气，再反提整块"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[「倒扑」手筋演示：黑主动扑入白棋虎口送吃一子，诱使白提子后只剩 1 口气，再立刻反提整块白棋。]PB[黑方教学]PW[白方教学]AB[da][db][dc][cc][bc][ad][bd]AW[aa][ab][bb][cb][ac];B[ba]C[黑 1 主动扑入 B9 送吃！表面看是送死，实则逼迫白棋自紧气。];W[ca]C[白 2 提掉黑 1（C9），但提子后整块白棋 6 子却只剩 B9 最后一口气！];B[ba]C[黑 3 再次落子 B9，一举反提白方整块 6 子！这就是「倒扑」。])",
            demoStartMove: 0,
            practicePuzzleID: "tsumego-2-double-atari"
        ),
        AcademyLesson(
            id: "rule-connect-and-die",
            category: .tactics,
            stepNumber: 3,
            levelBadge: "入门",
            title: "接不归（Connect-and-Die）",
            subtitle: "看似能连回家，一接反而整块被提",
            content: "「接不归」是围棋中最常用的战术手筋之一：对手棋块处于打吃或撞气状态，虽然表面上有一个断点可以粘连，但如果粘上去，整块棋反而只有 1 口气被我方立刻全部提光。",
            keyTakeaways: [
                "判断口诀：对手粘接后如果整体依然只剩 1 口气，就是接不归",
                "防守时先数清粘上后有几口气，避免盲目粘接整块送死"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[接不归演示：黑 1 打吃后，白若粘接则整块只剩一口气，被黑一举提光。]AB[aa][ab][ac][bc][cc][dd][ed][ec][eb][ea]AW[ba][bb][ca][db];B[da]C[黑 1 在 D9 打吃白棋 C9 与 B9 两子！];W[cb]C[白 2 若贪图在 C8 粘接连回 D8，整块 4 颗白子反而只剩 D7 最后 1 口气！];B[dc]C[黑 3 在 D7 落子，一举提走 4 颗白子！这就是「接不归」。])",
            demoStartMove: 0,
            practicePuzzleID: "tsumego-9-connect-and-die"
        ),
        AcademyLesson(
            id: "rule-ladder-net",
            category: .tactics,
            stepNumber: 4,
            levelBadge: "入门",
            title: "征子（扭羊头）与枷吃",
            subtitle: "最常用的追杀吃子手筋",
            content: "「征子」是连续叫吃对方，逼迫对方沿着斜线逃跑直到撞上棋盘边线被全歼；「枷吃」则是从上方虚罩住对方一子，使其无论往哪边长气都会被吃。当征子前方有对方接应子（「引征」）时，往往改用枷吃。",
            keyTakeaways: [
                "征子前先沿 45° 斜线看清前方有没有对方的「引征」",
                "征子不利时，考虑退一步用「枷吃」封锁去路"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[征子（扭羊头）完整演示：黑棋连续斜线叫吃白棋，一路追赶至边角全歼。]PB[黑方教学]PW[白方教学]AB[cd][dc][ce]AW[dd];B[ed]C[黑 1 在 E6 叫吃白 D6，迫使白棋只能往 E5 方向逃跑。];W[de]C[白 2 被迫长出。];B[df]C[黑 3 紧接着从上方叫吃！];W[ee]C[白 4 再次被迫逃跑，气数始终只有 2 气。];B[fe]C[黑 5 继续扭羊头叫吃！];W[ef]C[白 6 往右下逃窜。];B[eg]C[黑 7 追击叫吃！];W[ff]C[白 8 长出，但前方就是边线。];B[gf]C[黑 9 紧逼叫吃！];W[fg]C[白 10 逃出。];B[fh]C[黑 11 叫吃。];W[gg]C[白 12 长出。];B[hg]C[黑 13 叫吃。];W[gh]C[白 14 逃跑。];B[gi]C[黑 15 叫吃。];W[hh]C[白 16 逃跑。];B[ih]C[黑 17 叫吃！];W[hi]C[白 18 逃到边线已无路可走，整条大龙只剩 J1 一口气。];B[ii]C[黑 19 在 J1 落子，一举全歼 10 颗白棋！])",
            demoStartMove: 0,
            practicePuzzleID: "tsumego-4-net"
        ),
        AcademyLesson(
            id: "tactic-corner-side-center",
            category: .joseki,
            stepNumber: 5,
            levelBadge: "入门",
            title: "金角银边草肚皮（开局效率）",
            subtitle: "为什么开局总是先占角、再占边？",
            content: "在角部围空可以借用两条棋盘边线作天然屏障，只需很少棋子就能围出扎实目数；边线只能借用一条边；而中腹四面漏风，最难围空。因此开局口诀是「金角银边草肚皮」。",
            keyTakeaways: [
                "开局前 4 手优先占四个空角（星位 4-4 或小目 3-4）",
                "角占完后再往边路拆边或挂角，最后才经营中腹"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[金角银边草肚皮：对比角部、边路与中腹围空效率的差异。];B[cc]C[黑 1 占左上角 C7（三三）：角上借两条边线，只需少量棋子就能稳围一角（「金角」）。];W[gc]C[白 2 占右上角 G7：同样抢占效率最高的角部。];B[ce]C[黑 3 占左边三路 C5：边路只能借一条边线围空，效率次之（「银边」）。];W[ge]C[白 4 占右边三路 G5：同样在边路扩张。];B[ee]C[黑 5 落子天元 E5：中腹四面漏风最难围空，通常只用于配合周边作战（「草肚皮」）。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "rule-handicap",
            category: .beginner,
            stepNumber: 6,
            levelBadge: "入门",
            title: "让子棋与贴目规则",
            subtitle: "不同水平如何公平对弈",
            content: "双方棋力有差距时，弱方执黑先在星位摆上 2～9 颗让子，之后由白方先手行棋。由于黑方开局已占先机，让子局通常采用黑贴 0.5 目（仅防止和棋），而不贴 7.5 目。在「新对局」中可直接设置让子数。",
            keyTakeaways: [
                "让子局由黑方先在星位摆子，白棋走第 1 手",
                "让子局一般黑贴 0.5 目，分先对局黑贴 7.5 目"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]HA[4]C[让四子局演示：黑棋先在四个星位摆好让子，由白棋先走第 1 手。]AB[cc][gc][cg][gg];W[ee]C[让子局由白 1 先下！白占天元 E5 试图挑起全局战斗。];B[ce]C[黑 2 稳稳在 C5 巩固左侧两颗让子联络。];W[ge]C[白 3 向右侧 G5 扩张，试探黑棋方向。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "tactic-atari-capture-patterns",
            category: .tactics,
            stepNumber: 7,
            levelBadge: "入门",
            title: "门吃与抱吃（关门打狗）",
            subtitle: "利用己方厚壁将对手赶向死路",
            content: "叫吃对方时一定要看清方向！「抱吃」是把对方往自己有接应子的一侧逼；「门吃」则是用一子封住出口，形成一道门把对手困在里面。往错误方向叫吃只会帮对方长出气来逃跑。",
            keyTakeaways: [
                "打吃前先想一步：对方长出后有几口气？",
                "永远把对手往己方棋子多、或往棋盘边线方向赶"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[门吃方向演示：把白两子往己方厚壁方向赶，一举关门吃光。]AB[cd][dc][ce][cf][df][fe][fd]AW[dd][de];B[ed]C[黑 1 在 E6 叫吃！故意把白棋赶向己方 C5-C4-D4 的厚壁方向。];W[ee]C[白 2 被迫往 E5 逃跑，但前方已被黑 F5、F6 彻底堵住门户，只剩 1 口气！];B[ef]C[黑 3 在 E4 落子「关门」，一举提走 3 颗白子！])",
            demoStartMove: 0,
            practicePuzzleID: "tsumego-12-tiger-mouth-kill"
        ),
        AcademyLesson(
            id: "tactic-monkey-jump-connect",
            category: .tactics,
            stepNumber: 8,
            levelBadge: "入门",
            title: "边路渡过与阻渡（一路联络）",
            subtitle: "二路行棋时隐藏的一路地下通道",
            content: "当两块棋在边线二路互相对峙时，一路往往藏着「渡过」联系的通道。攻方可以通过一路扳或二路夹来「阻渡」切断；守方则要看准时机先手渡过连通。",
            keyTakeaways: [
                "边线二路缺口多留意一路能否「渡过」",
                "阻渡时常用尖或夹直接占据联络要点"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[边路阻渡演示：白试图从二路渡过联络，黑精确卡点切断。]AB[cc][dc][ec][fc][bb][gb]AW[cb][fb];W[db]C[白 1 二路尖渡，企图从边路地下通道连回左侧白子。];B[eb]C[黑 2 直接在二路阻渡！顶住白棋联系的咽喉。];W[da]C[白 3 被迫继续往一路潜行渡过。];B[ea]C[黑 4 一路立下彻底断死通道，白两块棋被一分为二！])",
            demoStartMove: 0,
            practicePuzzleID: "tsumego-7-connect-under"
        ),
        AcademyLesson(
            id: "tactic-squeeze-tesuji",
            category: .tactics,
            stepNumber: 9,
            levelBadge: "进阶",
            title: "滚打包收（弃子整形与聚杀）",
            subtitle: "连环扑打将对手逼成愚形一举吞并",
            content: "「滚打包收」是中盘最爽快的连续手筋之一：先弃子扑入缩小对方眼位或迫使其撞气，随后借先手连续打吃，把对方厚重棋块拧成一团无眼愚形并一举收网。",
            keyTakeaways: [
                "利用先手打吃连续紧气，逼对方撞成愚形",
                "哪怕外侧先弃 1～2 子，只要能整块围杀或大获外势都极划算"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[滚打包收手筋演示：黑利用先手切入迫使白棋撞气，随后一举全吃。]AB[be][cf][ef][fe][cd][dd][fd][fc][eb][db][cc]AW[ce][de][ed][ec];B[ee]C[黑 1 在 E5 挖断并同时叫吃！白棋两侧棋块同时只剩 1 口气。];W[df]C[白 2 被迫在 D6 长出接应上方两子，却自己撞成只有 1 口气的愚形！];B[dg]C[黑 3 在 D7 紧气收网，一举提走 3 颗白子！])",
            demoStartMove: 0,
            practicePuzzleID: "tsumego-14-squeeze-atari"
        ),
        AcademyLesson(
            id: "tactic-wedge-clamp",
            category: .tactics,
            stepNumber: 10,
            levelBadge: "进阶",
            title: "高级吃子手筋：挖与夹",
            subtitle: "钻入对手虎口与象步间隙的犀利手段",
            content: "当对手棋形呈「象步（田字）」或斜角空当连接时，直接塞入空档称为「挖」，常能制造双打吃或反吃一侧；「夹」则是隔空贴近对手薄弱断点，使其首尾难顾。",
            keyTakeaways: [
                "见到对方「小尖」或「虎口」外气极紧时，优先算一算「挖」",
                "「挖」后往往伴随着打吃与倒扑的组合"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[「挖」的手筋演示：黑 1 挖入白棋一间与小尖的薄弱间隙，令白首尾难顾。]AB[cd][gd][dc][fc]AW[dd][fd][ec];B[ed]C[黑 1 在 E5 狠狠「挖」入！白三块子全部被割裂且各自只剩 1 口气。];W[df]C[白 2 只能救回左侧 D5 一子。];B[eb]C[黑 3 果断提吃下方 E3 白子，成功分断并获利！])",
            demoStartMove: 0,
            practicePuzzleID: "tsumego-10-wedge"
        ),
        AcademyLesson(
            id: "tactic-monkey-jump-yose",
            category: .tactics,
            stepNumber: 11,
            levelBadge: "进阶",
            title: "收官利器：大猿伸腿（一路大飞）",
            subtitle: "官子阶段一口气搜刮近 10 目的经典手筋",
            content: "当己方在边线二路有强援、而对方一路至二路边空尚未封口时，从二路直接跳入一路（形如大马步/大飞）称为「大猿伸腿」。若对方挡住，我方可借先手反退或连回，搜刮大量边空。",
            keyTakeaways: [
                "二路强子向一路跳出，是官子阶段常见的大目先手",
                "使用前需确认己方二路援兵够厚，不会被直接切断"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[13]KM[7.5]C[大猿伸腿收官演示：白借助左侧厚势，在官子阶段从二三路直接大飞跳入一路搜刮黑空。]AB[hc][gc][hb][ha]AW[dc][dd];W[fa]C[白 1 「大猿伸腿」直接跳入一路 F13！深度掏空黑棋角地。];B[fb]C[黑 2 在二路 F12 扳住，试图阻断白子退路。];W[eb]C[白 3 反手一扳借势联络！同时瞄准角上断开。];B[ga]C[黑 4 被迫一路退回护角。];W[ea]C[白 5 冷静一路黏住连回，先手搜刮了黑棋数目实地！])",
            demoStartMove: 0,
            practicePuzzleID: "tsumego-60-monkey-jump-capture"
        ),
        AcademyLesson(
            id: "tactic-golden-chicken",
            category: .tactics,
            stepNumber: 12,
            levelBadge: "进阶",
            title: "绝杀手筋：金鸡独立",
            subtitle: "一子一路立下，令两侧同时成为禁入点",
            content: "「金鸡独立」是边角杀棋与对杀的著名妙手：在一路（或二路）冷静立下一子后，左右两边恰好都只剩 1 口气，对方无论是左边还是右边落子都变成自杀禁入点，从而一举稳杀或延长己方气数。",
            keyTakeaways: [
                "左右两侧均不入气，常见于角部对杀与做眼",
                "算气时多留意一路「立」能否制造双禁入点"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[金鸡独立演示：黑 1 在一路冷静立下，使左边成为白棋禁入点（不入气）。]AB[ac][bc][bb][cd][dc][db]AW[ab][cc][cb][da];B[ba]C[黑 1 在 B9 一路立下「金鸡独立」！白若从 A9 打吃即成自杀禁入点。];W[ca]C[白 2 无法从左边紧气，只能无奈在 C9 试图连回。];B[aa]C[黑 3 顺势在 A9 提吃白 A8 一子，彻底做活并反杀！])",
            demoStartMove: 0,
            practicePuzzleID: "tsumego-47-golden-chicken",
            quickQuiz: AcademyQuiz(
                question: "「金鸡独立」手筋最神奇的效果是什么？",
                options: ["使左右两边同时变成对手的禁入点（不入气）", "强制进入打劫", "直接让子"],
                correctIndex: 0,
                explanation: "金鸡独立立下后，两侧同时不入气，对手无法紧气或连接。"
            )
        ),
        AcademyLesson(
            id: "tactic-under-the-stones",
            category: .tactics,
            stepNumber: 13,
            levelBadge: "进阶",
            title: "起死回生：倒脱靴",
            subtitle: "被提子后在原本空腔内立刻反打吃回",
            content: "「倒脱靴」是死活与对杀中最华丽的逆转手筋：故意让己方一串棋子被对方提掉，但对方提子后反而落入己方外围包围圈且只剩 2 口气以下，我方立刻在刚刚被提空的区域再扑入反杀。",
            keyTakeaways: [
                "外围包围圈牢固时，即使内里数子被提也不必放弃",
                "提掉后留下的空腔往往正适合我方回扑缩气"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[倒脱靴经典演示：角上黑三子看似被提，但黑利用被提后的空腔回扑，反杀整块白棋。]AB[ba][ca][da][eb][ec][dc][cc][bc][ac][fc][gb][ga]AW[aa][ab][bb][cb][db][fb][fa];W[ea]C[白 1 提掉黑方角上 3 子，但白右侧三子本身也只剩 D9 一口气。];B[da]C[黑 2 立刻在刚被提空的 D9 回扑提掉白 3 子！];W[ca]C[白 3 试图在 C9 阻渡紧气，反而陷入只剩 1 气的绝境。];B[ba]C[黑 4 在 B9 落子，把角部白 6 子全部反提吃光！这就是「倒脱靴」。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "tactic-turtle-head",
            category: .tactics,
            stepNumber: 14,
            levelBadge: "进阶",
            title: "封锁手筋：乌龟不出头",
            subtitle: "连续压迫出头，将对手闷成愚形",
            content: "当对手孤棋企图向中腹逃跑时，反复在对方棋头上连续压迫扳住，像把乌龟按回壳里一样不让它出头，己方则借此筑起铜墙铁壁辐射全局。",
            keyTakeaways: [
                "对孤棋要守住「出头急所」，不让其轻松跳向中央",
                "压迫过程中注意己方外侧断点"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[乌龟不出头演示：黑棋连续压住白棋出头方向，将对手闷在低位并筑起外势。];B[dd]C[黑 1 占 D6。];W[ed]C[白 2 贴靠。];B[de]C[黑 3 长出。];W[ee]C[白 4 跟着长出争夺中央。];B[df]C[黑 5 稳健长厚。];W[ef]C[白 6 试图继续出头。];B[fe]C[黑 7 扳头反击！开始压制白棋。];W[fd]C[白 8 扭断抵抗。];B[ge]C[黑 9 压住白棋头部！不让白棋向右上扩张。];W[gd]C[白 10 被迫二路退缩。];B[ff]C[黑 11 抱吃封锁，把白棋彻底按成「乌龟不出头」！])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "tactic-big-head-ghost",
            category: .tactics,
            stepNumber: 15,
            levelBadge: "进阶",
            title: "边角杀招：大头鬼",
            subtitle: "先扑后封，将大块角棋压成假眼",
            content: "角部面对对方看似宽敞的做眼空间时，先在二路或一路扑入压缩眼位，待对方提子后立刻封锁外侧，逼迫对方形成假眼无气之形，俗称「大头鬼」。",
            keyTakeaways: [
                "角部看似能做两眼时，先试算「扑入破眼」",
                "逼对手在局部形成撞气愚形即可破除第二只眼"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[大头鬼演示：黑在角部连续紧缩眼位，把白棋逼成只有一口气的「大头鬼」愚形。]AB[ab][ac][bc][cc][dc][eb][fb][fa]AW[bb][cb][db][ea];B[ca]C[黑 1 先在 C9 扑入破眼要点！直接割裂白棋空间。];W[ba]C[白 2 被迫在 B9 连回防止被分断。];B[da]C[黑 3 在 D9 紧气叫吃！白棋 5 颗子挤成一团大头愚形，只剩最后 1 口气。];W[gg]C[白 4 无气可延，只能无奈脱先。];B[aa]C[黑 5 在 A9 落子，一举提走 5 颗白子！])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "tactic-extend-liberties",
            category: .tactics,
            stepNumber: 16,
            levelBadge: "进阶",
            title: "对杀秘诀：边角延气手筋",
            subtitle: "对杀刚好差一气时怎么多抢一口气？",
            content: "两块无眼棋对杀只差 1 气时，不要直接紧外气，先看己方边角有没有「一路扳」、「扑入借气」或「大伸腿」能多延出 1 口气，往往能化腐朽为神奇、反快一气吃掉对方。",
            keyTakeaways: [
                "对杀数气落后 1 气时，先找己方能否在边角「延气」",
                "先手扑或扳常能无中生有延出关键 1 气"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[对杀延气演示：黑角两子原本只有 2 气，通过一路立下延气并反吃白棋。]AB[ab][bb][ae][bd][cd][dc][db][ea]AW[ac][bc][cc][cb][da];B[ba]C[黑 1 在 B9 一路立下延气！同时暗中紧住白棋气数。];W[ca]C[白 2 试图从 C9 紧黑气，但白大块自身外气已被黑封死，只剩 1 口气！];B[ad]C[黑 3 在 A6 紧气收网，一举提走 6 颗白子，反快一气获胜！])",
            demoStartMove: 0,
            practicePuzzleID: "tsumego-50-liberty-race-stand",
            quickQuiz: AcademyQuiz(
                question: "双方无眼对杀且己方刚好少 1 口气时，最优先应该寻找什么手段？",
                options: ["边角延气或有眼杀无眼", "直接紧公气", "连续虚着"],
                correctIndex: 0,
                explanation: "差一气时优先找一路扳、立、扑等「延气」手筋或做出一只眼。"
            )
        ),
        AcademyLesson(
            id: "tactic-l-group-bent-six",
            category: .tactics,
            stepNumber: 17,
            levelBadge: "进阶",
            title: "角部死活之王：板六",
            subtitle: "2×3 六目矩形角空的经典点杀与做活",
            content: "角部围出 2×3 共六目空位称为「板六」。若无外气，攻方从二路正中（2-2/2-3 交界）点入后通常会形成「净死」或「打劫」；若守方多出一口外气，则往往能净活。熟记板六变化是中盘角部杀棋的基础。",
            keyTakeaways: [
                "无外气角部板六，先点入二路中心点是核心急所",
                "角上多一口外气，往往直接决定板六是死是活"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[角部「板六」攻防：黑先在二路中心点下即可分隔两眼，稳健活棋。]AW[ac][bc][cb][db][ea];B[ba]C[黑 1 抢占一路 2-1 要点，把左半边与右半边彻底隔出两份空间！];W[ca]C[白 2 从右边 C9 扑入试图破眼。];B[bb]C[黑 3 在 B8 挡住做活左边眼位！];W[da]C[白 4 再点 D9 也无济于事。];B[aa]C[黑 5 补在 A9，清晰做出 A8 与 D9 两只真眼，稳稳净活！])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "攻打角部「板六」时，第一手最常瞄准哪里？",
                options: ["二路中心急所", "一路最角落", "中腹远端"],
                correctIndex: 0,
                explanation: "二路中心点能同时破坏两只眼位的分离，是板六点杀的经典急所。"
            )
        ),
        AcademyLesson(
            id: "tactic-eternal-ko-double-ko",
            category: .tactics,
            stepNumber: 18,
            levelBadge: "进阶",
            title: "盘角曲四与特殊劫形",
            subtitle: "为什么终局时「盘角曲四」常常算净死？",
            content: "在角部围出曲尺形四目时，只要外侧没有公气且没有足够劫材，待全局收官完毕后，攻方可以随时把所有劫材消光再开劫，使守方「劫尽棋亡」，因此中国/日韩规则通常直接判外气紧光的盘角曲四为净死。",
            keyTakeaways: [
                "外气未紧光的曲四还能通过外气延缓，未必立即净死",
                "收官阶段要格外留意角部是否藏着「盘角曲四」"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[盘角曲四点杀意识：黑 1 占据角部要点，测试白棋眼位与劫争。]AB[da][db][dc][cd][bd][ad]AW[aa][ab][ac][bc][cc][ca];B[ba]C[黑 1 点在 B9（2-1 要点）破坏白棋两眼形状！];W[bb]C[白 2 在 B8 挡住抵抗，局部进入劫争结构。];B[cb]C[黑 3 在 C8 紧气，若全局黑棋无外气隐患且劫材足够，终局即判白棋净死！])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "tactic-invasion-vs-reduction",
            category: .tactics,
            stepNumber: 19,
            levelBadge: "进阶",
            title: "中盘战略：打入 vs 浅削",
            subtitle: "面对对手大模样，什么时候钻进去、什么时候在外面抹？",
            content: "当对手围出大片潜在地域（模样）时，有两种破空策略：\n1.「打入」：直接落入三路或四路深处就地做活或分断。\n2.「浅削」：在五线/六线肩冲或飞压，把大空压缩成小空，同时自己在外围保持安全。",
            keyTakeaways: [
                "自己周围强、对方模样有薄味时可果断「打入」",
                "对方外势铁厚时，优先在五线「浅削」避免送死"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[浅削示范：面对黑棋右侧大模样，白在五线肩冲浅削，安全破空。];B[pd]C[黑 1 占右上星位。];W[dd]C[白 2 占左上星位。];B[pp]C[黑 3 占右下星位，酝酿右侧大模样。];W[dp]C[白 4 占左下星位。];B[pj]C[黑 5 在右星阵中拆边，张开大片潜在模样。];W[nj]C[白 6 不直接深入三路硬杀，而是在五线 O10 「肩冲浅削」，安全压缩黑空！])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "对方大模样外围厚实、我方没有援兵时，破空更稳妥的手段通常是？",
                options: ["五线附近「浅削」", "直接点入三路最深处硬杀"],
                correctIndex: 0,
                explanation: "对方厚实且无援兵时深打入容易被全歼，采用五线肩冲或飞压浅削更稳健。"
            )
        ),
        AcademyLesson(
            id: "tactic-sacrifice-tenuki",
            category: .tactics,
            stepNumber: 20,
            levelBadge: "进阶",
            title: "弃子战术与先手转换",
            subtitle: "舍小就大，用两三颗废子换取全局主动权",
            content: "高段棋手与初学者最大的区别之一就是「懂得弃子」。当局部几颗残子已经价值不大、强行逃跑会拖累全局时，主动弃掉残子让对手去吃，自己顺势把外侧走厚并抢占别处大场（先手转换），往往一举确立优势。",
            keyTakeaways: [
                "残子被围且逃出价值小于大场时，果断弃子",
                "弃子的核心是换取「先手」与外围「厚势」"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[弃子转换示范：白舍弃角部两子残子换取外围厚实，并抢先占领左侧大场。];B[pd]C[黑 1 占右上星位。];W[qf]C[白 2 小飞挂角。];B[nd]C[黑 3 一间高夹施压。];W[qc]C[白 4 点三三取角试探。];B[qd]C[黑 5 外侧挡住。];W[pc]C[白 6 长出试图分断。];B[od]C[黑 7 粘住保持厚实。];W[pb]C[白 8 爬过连回。];B[nc]C[黑 9 稳稳连成外围铁壁。];W[dj]C[白 10 果断脱先占领左侧大场！舍小就大完成先手转换。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "tactic-double-hane",
            category: .tactics,
            stepNumber: 21,
            levelBadge: "进阶",
            title: "连扳与扭断反击",
            subtitle: "紧逼对手棋形的紧凑强手",
            content: "接触战中，紧贴对手棋子扳一手后，若对手继续长或反扳，己方紧接着再扳一手称为「连扳」。连扳步调极紧凑，能迅速压迫对手气数，但使用前需看清自己背后断点的征子关系。",
            keyTakeaways: [
                "连扳前先确认己方背后断点被断后能否弃子或征吃",
                "被对手连扳时，优先观察能否直接扭断反击"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[连扳手筋演示：黑连续扳住白棋头部，步调紧凑有力。];B[dd]C[黑 1 占 D6。];W[de]C[白 2 贴靠。];B[ee]C[黑 3 第一扳！];W[ed]C[白 4 长出反击。];B[fe]C[黑 5 第二扳！形成紧凑连扳，压制白棋出头。];W[fd]C[白 6 试图反抗。];B[ec]C[黑 7 顺势断吃或补强断点，掌握主动！])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "tactic-cross-cut-rule",
            category: .tactics,
            stepNumber: 22,
            levelBadge: "入门",
            title: "棋谚：扭十字长一方",
            subtitle: "黑白交叉相断时的第一选择",
            content: "当黑白两颗棋子在局部形成「扭十字」互相分断的贴身肉搏时，棋谚说「扭十字长一方」——切忌盲目两边乱打吃自撞气，而是先选择重要的一侧冷静长出一子，立刻增加己方气数并向对手施压。",
            keyTakeaways: [
                "遇到扭十字，先数清楚双方四块棋各自有几口气",
                "优先往重要方向或己方援兵侧冷静「长出」"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[扭十字长一方演示：形成十字交叉后，黑冷静往左侧长出一子增气。];B[dd]C[黑 1 占 D6。];W[ed]C[白 2 靠在 E6。];B[ee]C[黑 3 扳在 E5。];W[de]C[白 4 扭断在 D5，局部形成「扭十字」！];B[ce]C[黑 5 遵循棋谚「扭十字长一方」，冷静在 C5 长出增气并施压！])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "局部形成「扭十字」互相分断时，棋谚推荐的第一反应是？",
                options: ["长一方（冷静长出增气）", "两头都去打吃"],
                correctIndex: 0,
                explanation: "扭十字时乱打吃往往会帮对手长气或撞出断点，先「长一方」最稳健有力。"
            )
        ),
        AcademyLesson(
            id: "tactic-two-stone-edge",
            category: .tactics,
            stepNumber: 23,
            levelBadge: "入门",
            title: "棋谚：二子头必扳",
            subtitle: "压制对手并排两子出头的必争要点",
            content: "当对手两颗棋子并排连成一线往前伸展时，从顶头斜着挡住称为「扳在二子头上」。这手棋既能大幅压缩对手两子的气数，又能顺势把自己的棋形走厚，是中盘接触战的高频好手。",
            keyTakeaways: [
                "看到对手两子并排直冲时，优先考虑「扳头」",
                "三子头一般不轻易扳，以免被反断；二子头必扳"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[二子头必扳演示：白两子并排伸出，黑果断扳在二子头上压制。];B[dc]C[黑 1 占 D7。];W[dd]C[白 2 靠在 D6。];B[cc]C[黑 3 守角立住。];W[ed]C[白 4 长出，与 D6 形成并排二子！];B[fd]C[黑 5 遵循「二子头必扳」，果断扳在 F6 二子头上压制对手！])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "tactic-bamboo-joint",
            category: .tactics,
            stepNumber: 24,
            levelBadge: "入门",
            title: "最强联络形：竹节（双连接）",
            subtitle: "为什么说竹节是最结实、永远断不开的连接？",
            content: "两对并排间隔一路的棋子组成「竹节形」，中间隔着两个交叉点。只要外围没有特殊紧气威胁，对手无论冲入哪一个空点，己方只需补另一侧即可稳稳连成一片，完全不怕分断。",
            keyTakeaways: [
                "竹节形兼顾了连接可靠性与向边/中腹的弹性",
                "进攻时不要贸然冲入完整竹节中间送吃"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[竹节连接示范：黑四子组成「竹节形」，白棋即使强行冲入也无法分断。]AB[dd][fd][de][fe]AW[dc][fc][df][ff];W[ed]C[白 1 强行冲入黑棋竹节中间的 E6 试图分断。];B[ee]C[黑 2 只需冷静补在另一侧 E5，竹节立刻连成铁板一块！])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "以下哪种棋形在没有外气极紧的情况下，几乎永远不会被对手分断？",
                options: ["竹节形（双连接）", "空三角", "孤单二间跳"],
                correctIndex: 0,
                explanation: "竹节形有两处互相掩护的联络通道，堵一侧另一侧必连。"
            )
        ),

        // MARK: - 3. 布局与定式
        AcademyLesson(
            id: "joseki-33",
            category: .joseki,
            title: "星位点三三定式",
            subtitle: "现代 AI 最常用的实地与外势转换",
            content: "当对方占星位（4-4）时，直接点入角部三三（3-3）抢占角地。这是 AlphaGo 普及后最常见的高频定式：\n• 触发与基本手顺：白点三三（R17）后，黑通常向宽阔方向挡（Q17），白爬、黑扳、白退、黑虎或立下，白再爬一手先手活角。\n• 核心分歧：黑第 6 手若先连扳（二段扳）再粘，外势更厚但留给白棋二路扳粘或角部劫争余味；单退则简明无味。\n• 常见误区：挡的方向切忌挡在窄小或无援军的一侧，否则等于帮对手把外势朝错方向筑厚。\n• 定型得失：白方拿到约 10 余目干净角空，黑方获得面向边腹的厚实外势并掌握先手（AI 评估基本两分）。",
            keyTakeaways: [
                "挡的方向是第一要务：优先挡在己方空间更宽、或有援军配合的一侧",
                "单退简明厚实，连扳（二段扳）更积极但会留下局部劫争余味",
                "白取约 10 余目角空，黑得外势与先手，全盘大体两分"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[黑方]PW[白方]C[星位点三三标准定型：黑占星位 Q16，白直接点三三 R17 抢占角地。];B[pd]C[黑 1 占右上星位 Q16。];W[qc]C[白 2 直接点三三（R17），试探黑棋挡的方向。];B[qd]C[黑 3 阻挡方向决定外势朝向（此处挡向右边，顺势往上边发展外势）。];W[pc]C[白 4 爬进角部准备做活。];B[oc]C[黑 5 连扳扩张外势。];W[ob]C[白 6 必须先扳一手扩大眼位，若直接退缩则角空太小。];B[nc]C[黑 7 简明退，外侧不留断点；若改在 Q18 二段扳则更激烈但会留劫味。];W[nb]C[白 8 爬过先手活角（或直接在 P18 粘/立）。];B[mc]C[黑 9 长出筑壁，至此定型：白得角空，黑得厚势与上边发展权。])",
            demoStartMove: 0,
            realGameRefs: [
                RealGameRef(title: "大师杯决赛 · 武宫正树 vs 赵治勋", detail: "2015 年，白第 12 手直接点三三抢角破宇宙流", classicGameID: "2015-takemiya-cho", jumpMove: 12),
                RealGameRef(title: "力战对决 · 古力 vs 周睿羊", detail: "2015 年，开局星位点三三转换定型", classicGameID: "2015-guli-zhouruiyang", jumpMove: 10)
            ]
        ),
        AcademyLesson(
            id: "joseki-knight-approach",
            category: .joseki,
            title: "星位小飞挂 · 单关守角 / 尖顶",
            subtitle: "最基础的角部攻防与 AI 时代取舍",
            content: "对方占星位后，己方在（3-6）或（6-3）位置「小飞挂角」施压，守方主要有三类稳健应手：\n• 1. 一间跳 / 单关守角（如 R14 挂后黑跳 P17 或 O16）：步调舒展，兼顾守角与边路扩张，是现代 AI 最常推荐的简明下法。\n• 2. 二路/三路「尖顶」（如 O16 尖顶）：强硬顶住挂角子，随后立下护角，角地扎实但外侧略显重复。\n• 3.「一间低夹」或「外靠」：主动挑起战斗，适合己方外围有援军配合时采用。\n• 常见误区：角上尚未安定且周围无援兵时，切忌盲目深夹，否则反被对手点三三或分断两块。",
            keyTakeaways: [
                "一间跳/单关应法步调轻快，AI 时代最受青睐",
                "尖顶护角实地最稳，但容易让对手轻松拆边",
                "夹击前先看边上是否有己方接应子，无援兵宜稳守"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[黑方]PW[白方]C[星位小飞挂基础定型：白小飞挂后，黑一间跳守角兼顾边路发展。];B[pd]C[黑 1 占星位 Q16。];W[nc]C[白 2 小飞挂角（O17），试探黑棋应法。];B[pf]C[黑 3 单关跳/小飞守角方向（Q14），保住角空并准备向右边扩张；白常见在 K17 拆三安定。];W[kc]C[白 4 拆边安定（立二拆三标准距离），双方和平两分。])",
            demoStartMove: 0,
            realGameRefs: [
                RealGameRef(title: "Master 60 连胜 · 柯洁之战", detail: "2017 年，前 7 手出现星位小飞挂单关守角", classicGameID: "2017-master-kejie", jumpMove: 7),
                RealGameRef(title: "梦百合杯决赛 · 芈昱廷 vs 古力", detail: "2013 年，第 1–7 手星位小飞挂应手", classicGameID: "2013-miyuting-guli", jumpMove: 7)
            ]
        ),
        AcademyLesson(
            id: "joseki-komoku-shimari",
            category: .joseki,
            title: "小目无忧角（小飞守角）",
            subtitle: "固若金汤的守角棋形与攻防意义",
            content: "先占三四「小目」（如 R16），再以小飞补一手守角（O16），称为「无忧角」：\n• 为什么叫无忧角：两子小飞配合把角部三三与边角入口守得严丝合缝，对手几乎没有直接点三三或强行打入做活的余地。\n• 核心优势：不仅能稳拿 15 目左右的扎实角空，还能辐射两条边线，中盘治孤时也有极强后盾。\n• 常见误区：无忧角极度厚实，对方常会从外侧肩冲（如 O14）或远距离拆边限制，己方切勿在无忧角旁再重复补废棋。",
            keyTakeaways: [
                "「小目 + 小飞守角」构成无忧角，几乎无惧直接点三三",
                "角部已完全安定后，应把精力投入另一侧大场或夹击对方",
                "面对对手肩冲限制时，可利用无忧角厚味顺势反击"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[黑方]PW[白方]C[小目无忧角示范：黑占小目后小飞守角，角地固若金汤。];B[qd]C[黑 1 占右上小目（R16）。];W[dd]C[白 2 占左上星位。];B[od]C[黑 3 在 O16 小飞守角，形成著名的「无忧角」，对手难以直接入侵角部。])",
            demoStartMove: 0,
            realGameRefs: [
                RealGameRef(title: "御城棋名局 · 耳赤之局", detail: "1846 年，本因坊秀策第 5–7 手摆出小目无忧角", classicGameID: "1846-ear-reddening", jumpMove: 7)
            ]
        ),
        AcademyLesson(
            id: "joseki-sanrensei",
            category: .joseki,
            title: "三连星布局（宇宙流）",
            subtitle: "武宫正树的宏大模样构思与 AI 时代应对",
            content: "黑棋连占同一边两角星位与边星（例如 R16、R10、R4），形成声势浩大的三连星（武宫正树九段代表的「宇宙流」）：\n• 核心思路：用三颗高效率四线子把整条右翼与中腹连成一片，逼迫对手深水炸弹般打入，再借攻击大龙顺势围出中腹巨空。\n• AI 时代的考验：现代 AI 对付三连星常早早点入两角三三掏空实地，或者直接打入边星旁边的三路拆边要点。\n• 实战要点：构筑三连星时不要死守边空，要随时准备「弃边取中腹」或用镇头封锁对手出头。",
            keyTakeaways: [
                "三连星重在「攻击筑势、借攻围空」，切忌缩在四线死围边空",
                "面对 AI 式早点三三，需果断利用外势向中腹扩张或镇头",
                "适合喜欢大局观、对攻与中腹战斗的棋手"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[黑方]PW[白方]C[三连星布局示范：黑连占右翼两角星位与边星，张开中腹大模样。];B[pd]C[黑 1 占右上星位 Q16。];W[dd]C[白 2 占左上星位 D16。];B[pp]C[黑 3 占右下星位 Q4，与右上形成二连星。];W[dp]C[白 4 占左下星位 D4。];B[pj]C[黑 5 占据右侧边星（Q10），三连星阵型正式成型，面向中腹张开大模样。])",
            demoStartMove: 0,
            realGameRefs: [
                RealGameRef(title: "人机大战第五局 · AlphaGo vs 李世石", detail: "2016 年，李世石执白/黑布局阶段展开右翼模样对抗", classicGameID: "2016-alphago-lee-g5", jumpMove: 15),
                RealGameRef(title: "力战对决 · 古力 vs 周睿羊", detail: "2015 年，前 9 手快速成型三连星模样", classicGameID: "2015-guli-zhouruiyang", jumpMove: 9)
            ]
        ),
        AcademyLesson(
            id: "joseki-double-wing",
            category: .joseki,
            title: "星位双飞燕",
            subtitle: "两侧夹逼星位的强力布局与反击手法",
            content: "白棋在黑星位两侧同时走小飞挂（如 O17 与 R14），形如燕子展翼，称为「双飞燕」，专门压迫孤零零的星位一子：\n• 黑棋核心应对（不可退缩）：若黑棋在三路简单小飞退缩，会被白两翼彻底压成低位愚形。正确应法主要有二：一是直接「点三三」（R17）抢角取实利；二是果断从一侧「靠出 / 跨断」展开乱战。\n• 点三三定型：黑点三三后，白通常挡在宽阔侧（Q16），黑爬、扳、做活角部，白外侧虽然厚实，但黑棋稳捞角空且化解了被两面夹攻的危机。",
            keyTakeaways: [
                "遇到双飞燕切忌一味退缩，否则角地尽失且外围被压扁",
                "最简明实用的反击是直接点三三（R17）稳拿角空",
                "若周围黑棋厚实，也可选择靠出分断白棋两翼"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[黑方]PW[白方]C[星位双飞燕应对示范：白两翼小飞挂夹逼，黑点三三简明破局。];B[pd]C[黑 1 占星位 Q16。];W[nc]C[白 2 左侧小飞挂。];B[dd]C[黑 3 占左上星位 D16。];W[qf]C[白 4 右侧再小飞挂，形成「双飞燕」夹逼黑角。];B[qc]C[黑 5 果断在三三（R17）点入抢角，化解两面受攻的困境。];W[qd]C[白 6 外挡取势。];B[pc]C[黑 7 爬过做活角部。];W[rc]C[白 8 扳阻渡，随后双方在角部活棋与外势间完成转换。])",
            demoStartMove: 0,
            realGameRefs: [
                RealGameRef(title: "人机破冰之战 · 樊麾 vs AlphaGo", detail: "2015 年，前 16 手星位遭遇双飞燕夹逼", classicGameID: "2015-fanhui-alphago", jumpMove: 16),
                RealGameRef(title: "Master 60 连胜 · 杨鼎新之战", detail: "2017 年，布局阶段出现星位双飞燕", classicGameID: "2017-master-yangdingxin", jumpMove: 21)
            ]
        ),
        AcademyLesson(
            id: "joseki-komoku-totui",
            category: .joseki,
            title: "小目小飞挂 · 托退定式",
            subtitle: "和平安定的边角分寸与避坑要点",
            content: "白小飞挂小目（O17）后，黑在白子下方「上托」（P15），白扳（O16）后黑「退」（R15），是最经典的小目基础定式：\n• 为什么白不能在 P16 直接切断：白 4 若强行在 P16 断，因外围缺乏接应、白棋气紧，反而会被黑棋抱吃或打吃崩溃。\n• 常见分歧与后续：黑 5 退后，白通常在「立二拆三」位置（如 K17）拆边安定。黑棋获得约 10 目以上扎实角空，白棋在外围与上边取得发展。\n• 变体提醒：若黑棋不想被白轻松拆边，第 5 手也可考虑先在外侧打吃或走连压，但新手期先掌握简明托退最为稳妥。",
            keyTakeaways: [
                "托退手顺为「小飞挂 → 上托 → 扳 → 退」，各得角空与边路",
                "白棋扳后切忌强行切断气紧的黑子，需拆边补强",
                "定型后白外势有 K17 拆边配合，黑角部扎实但注意二路余味"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[黑方]PW[白方]C[小目托退定式示范：和平稳健、攻守分寸极佳的基础定式。];B[qd]C[黑 1 占小目 R16。];W[oc]C[白 2 小飞挂角（P17）。];B[pe]C[黑 3 在 Q15 上托反击，准备先手护角。];W[od]C[白 4 贴住上扳（P16），强硬扩张外侧。];B[qe]C[黑 5 在 R15 简明退，稳稳守住角空且外侧无断点。];W[kc]C[白 6 遵循「立二拆三」拆到 L17 安定，双方各自满意。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "joseki-chinese-fuseki",
            category: .joseki,
            title: "中国流布局",
            subtitle: "兼具边空与攻击的经典阵型（高/低中国流）",
            content: "一角星位、一角小目，中间在边路落子呼应（如 R16、R4、R10/Q9），称为中国流，由中国棋手在 20 世纪 60 年代发扬光大：\n• 高中国流 vs 低中国流：边星落在四线（R10）偏重中腹与模样；落在三线（Q9）则更注重右侧实地。\n• 核心战略：既能快速围出右翼大空，又在白棋打入或挂角时拥有现成援兵，可随时展开猛烈夹击。\n• AI 时代演变：尽管现代 AI 更偏爱早点三三与直接挂角，但掌握中国流的「星位+小目+边星呼应」原则，能大幅提升大局方向感。",
            keyTakeaways: [
                "「星位 + 小目 + 边路呼应」构成中国流，攻守兼备",
                "高中国流重中腹大模样，低中国流重边路实地",
                "对手一旦挂角或浅削，立刻借边星援兵展开夹击"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]PB[黑方]PW[白方]C[中国流布局示范：星位、小目与边星三点呼应，围空与攻击兼备。];B[pd]C[黑 1 占右上星位 Q16。];W[dd]C[白 2 占左上星位 D16。];B[qp]C[黑 3 占右下小目（R4），朝向右侧边路呼应。];W[dp]C[白 4 占左下星位 D4。];B[qj]C[黑 5 落子 R10（若落在 Q9 则为「低中国流」），中国流阵型完成。])",
            demoStartMove: 0,
            realGameRefs: [
                RealGameRef(title: "Master 60 连胜 · 连笑之战", detail: "2017 年，开局阶段走出了中国流呼应阵型", classicGameID: "2017-master-lianxiao", jumpMove: 12)
            ]
        ),

        // MARK: - 3. 名局精解
        AcademyLesson(
            id: "classic-ear-reddening-note",
            category: .classics,
            title: "1846 耳赤之局 · 第 127 手耳赤妙手",
            subtitle: "本因坊秀策 vs 井上幻庵因硕",
            content: "白方幻庵因硕使用独门“大斜飞刀”在右下角一度取得优势。行至第 127 手，年仅 17 岁的秀策于中腹弈出一手看似平凡却兼顾削减白棋模样、厚实己方并瞄准上下两翼的绝妙好手。观战的医生发现因硕双耳瞬间涨红，敏锐察觉到全局已逆转，最终黑胜 2 目。",
            classicGameID: "1846-ear-reddening"
        ),
        AcademyLesson(
            id: "classic-alphago-g4-note",
            category: .classics,
            title: "2016 人机大战第四局 · 第 78 手神之一手",
            subtitle: "AlphaGo vs 李世石九段",
            content: "前 77 手 AlphaGo 在中腹筑起庞大黑势看似稳操胜券。第 78 手李世石弈出中腹「挖」的惊天妙手，利用黑棋自身气紧与断点缺陷，瞬间撕开黑空并造成 AlphaGo 计算盲区（随后 AlphaGo 连续失误），成就人类棋手在五番棋中的唯一胜局。",
            classicGameID: "2016-alphago-lee-g4"
        ),
        AcademyLesson(
            id: "classic-alphago-g2-note",
            category: .classics,
            title: "2016 人机大战第二局 · 第 37 手五路肩冲",
            subtitle: "AlphaGo vs 李世石九段",
            content: "第 37 手 AlphaGo 在右路五路高位下出「肩冲」，彻底打破“四线以上难成空、高位不可轻率肩冲”的人类传统观念。这手棋兼顾了外势限制与中腹潜力，事后被职业棋界公认为 AI 时代大局观革命的标志。",
            classicGameID: "2016-alphago-lee-g2"
        ),
        AcademyLesson(
            id: "classic-master-kejie-note",
            category: .classics,
            title: "2017 Master 60 连胜 · 早点三三转换",
            subtitle: "Master vs 柯洁九段",
            content: "Master 在 60 连胜期间反复示范「序盘早早点三三」的全新理念：不惧外势、先拿实惠角空并灵活转身，彻底改变了此后全世界职业棋手的开局下法。",
            classicGameID: "2017-master-kejie"
        ),
        AcademyLesson(
            id: "classic-alphago-g1-note",
            category: .classics,
            title: "2016 人机大战第一局 · 第 102 手胜负手",
            subtitle: "李世石九段 vs AlphaGo",
            content: "首局李世石执黑在右上与下边展开激烈战斗，第 102 手 AlphaGo 在右路弈出强硬打入并稳健转换，展现了远超当时人类预期的全局算路与官子判断。",
            classicGameID: "2016-alphago-lee-g1"
        ),
        AcademyLesson(
            id: "classic-takemiya-cho-note",
            category: .classics,
            title: "2015 大师杯决赛 · 宇宙流 vs 治勋",
            subtitle: "武宫正树九段 vs 赵治勋九段",
            content: "两位风格截然相反的传奇大师再度交锋：武宫正树照例经营中腹大模样，赵治勋则深入腹地精妙治孤，最终以 5 目半险胜，堪称外势与实地对抗的教科书。",
            classicGameID: "2015-takemiya-cho"
        ),
        AcademyLesson(
            id: "classic-miyuting-guli-note",
            category: .classics,
            title: "2013 梦百合杯决赛 · 新锐与霸主",
            subtitle: "芈昱廷九段 vs 古力九段",
            content: "17 岁的芈昱廷在世界大赛决赛中与古力展开正面屠龙对攻，中盘计算精准狠辣，展现了中国新一代棋手强大的局部力量。",
            classicGameID: "2013-miyuting-guli"
        ),
        AcademyLesson(
            id: "classic-1933-tengen-note",
            category: .classics,
            title: "1933 新布局传奇 · 三三 · 星 · 天元",
            subtitle: "吴清源五段 vs 本因坊秀哉名人",
            content: "年仅 19 岁的吴清源在面对传统日本围棋泰斗本因坊秀哉时，大胆在第一手即占据三三、第三手星位、第五手天元，以“重视速度与中央立体配合”的新布局观念正式拉开现代围棋的序幕。",
            classicGameID: "1933-go-honinbo-tengen"
        ),
        AcademyLesson(
            id: "classic-alphago-g3-note",
            category: .classics,
            title: "2016 人机大战第三局 · 复杂劫争与全局控制",
            subtitle: "李世石九段 vs AlphaGo",
            content: "面对 0:2 落后的绝境，李世石第三局开局就主动挑起大转换与激战，但 AlphaGo 在右下与左上的大规模对杀及最后关键打劫中展现出了滴水不漏的计算深度，提前锁定五番棋胜局。",
            classicGameID: "2016-alphago-lee-g3"
        ),
        AcademyLesson(
            id: "classic-alphago-g5-note",
            category: .classics,
            title: "2016 人机大战第五局 · 惊心动魄的官子决战",
            subtitle: "李世石九段 vs AlphaGo",
            content: "收官之战双方战至细微官子阶段。李世石中盘一度领先，AlphaGo 则依靠对细微损益的精准判断逐步追回局面，在官子阶段展现出惊人的稳定性。",
            classicGameID: "2016-alphago-lee-g5"
        ),
        AcademyLesson(
            id: "classic-fanhui-note",
            category: .classics,
            title: "2015 破冰之战 · AI 首胜职业棋手",
            subtitle: "樊麾二段 vs AlphaGo",
            content: "历史上第一次有计算机程序在分先慢棋中零封人类职业棋手，尽管当时版本尚未达到超一流棋力，但已展现出稳健的局势判断与大局把控。",
            classicGameID: "2015-fanhui-alphago"
        ),
        AcademyLesson(
            id: "classic-master-guli-note",
            category: .classics,
            title: "2017 Master 60 连胜 · 飞刀与全局厚薄",
            subtitle: "Master vs 古力九段",
            content: "力战派代表古力试图以强烈攻击打破 AI 节奏，Master 则在局部看似吃亏处灵活转身，充分体现了“全局胜率优先于局部目数”的现代 AI 思维。",
            classicGameID: "2017-master-guli"
        ),
        AcademyLesson(
            id: "classic-master-iyama-note",
            category: .classics,
            title: "2017 Master 60 连胜 · 日本第一人的挑战",
            subtitle: "井山裕太九段 vs Master",
            content: "日本七冠王井山裕太以擅长的中盘厚味和战斗迎战 Master，双方在右下至中腹展开连环攻防，最终 Master 以精准的转换拿下胜利。",
            classicGameID: "2017-master-iyama"
        ),
        AcademyLesson(
            id: "classic-guli-zhouruiyang-note",
            category: .classics,
            title: "2015 春兰杯决赛 · 巅峰内战对决",
            subtitle: "古力九段 vs 周睿羊九段",
            content: "中国两位世界冠军在决赛舞台正面交锋，中盘战斗跌宕起伏、劫争不断，是研习现代人类顶尖棋手计算力与心理博弈的佳作。",
            classicGameID: "2015-guli-zhouruiyang"
        ),

        // MARK: - 4. 软件操作
        AcademyLesson(
            id: "guide-play-coach",
            category: .appGuide,
            title: "对弈与 AI 指导",
            subtitle: "开局、棋风与推荐落点",
            content: "点击「新对局」可选择 9×9 / 13×13 / 19×19 棋盘、人机或双人对战、让 2～9 子，以及 5 种 AI 名人棋风。开启「AI 指导（推荐落点）」后，棋盘会标出 1（绿）、2、3（蓝）三个最佳推荐点及胜率。"
        ),
        AcademyLesson(
            id: "guide-analysis-tools",
            category: .appGuide,
            title: "看气、叫吃与形势判断",
            subtitle: "实时辅助学棋工具",
            content: "1.「悬停看气数」：鼠标停在任意棋子上即可高亮整块棋、标出所有气眼并显示剩余气数。\n2.「叫吃提醒」：仅剩 1 口气的棋块会用橙色圈高亮警示。\n3.「形势判断」：显示黑白胜率条、目数差与棋盘势力分布方块。"
        ),
        AcademyLesson(
            id: "guide-replay-history",
            category: .appGuide,
            title: "复盘、自动演播与历史记录",
            subtitle: "随时回顾与续下",
            content: "棋盘下方进度条支持拖动回溯、← / → 方向键单步复盘、▶ 自动演播（1x / 2x 倍速）和一键跳转「关键手」，上方同步显示整盘胜率曲线。在任意历史手数点击「从此步续下」即可接管局面继续对弈；「历史对局」会自动保存每一盘棋，也支持导入/导出/分享 SGF 棋谱。"
        ),
        AcademyLesson(
            id: "tactic-connect-cut-shapes",
            category: .tactics,
            title: "连接与分断：虎口、尖顶、扳断",
            subtitle: "棋形的筋与形",
            content: "1.「虎口」：三子围出一口空点，对手跳入即被吃（禁入前要看清气数），连接最稳固。\n2.「尖」与「飞」：斜线小步连接叫小尖，速度较快的是小飞，但要注意可能被对手「跨断」或「挖断」。\n3.「断吃」：对方两个断点未补时，果断扭断往往能分而食之。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[连接与分断演示：示范如何利用小尖、粘与扭断建立稳固棋形。];B[dd]C[黑 1 占 D6。];W[ed]C[白 2 贴靠。];B[dc]C[黑 3 冷静退守连接。];W[ee]C[白 4 长出。];B[cd]C[黑 5 构成坚固厚壁。];W[df]C[白 6 飞压试探断点。];B[cf]C[黑 7 扳住反击。];W[de]C[白 8 冲断黑棋！];B[ce]C[黑 9 反打稳稳接住。];W[ec]C[白 10 跳入试探。];B[eb]C[黑 11 挡住。];W[fc]C[白 12 长出。];B[fb]C[黑 13 扳紧。];W[fd]C[白 14 补强自身断点完成定型。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "rule-endgame-yose",
            category: .tactics,
            title: "官子技巧与先手后手",
            subtitle: "收官阶段挽回或锁定胜局",
            content: "进入收官阶段（大场与死活已定），要优先抢占「双先官子」（谁先走到都是先手得目），再走「单先手官子」（己方先走后手方必须应，否则损失巨大），最后依次走最大目数的后手官子（常见如边路二路扳粘、一路立、小飞拐）。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[官子先手后手演示：示范双先、单先手二路扳粘在收官阶段的目数价值。]AB[ee][cc][cf][df][ef]AW[ge][gg][cg][dg][fg];B[bg]C[黑 1 抢先在 B3 二路扳！若白不应，黑将直接破光左下白空。];W[bh]C[白 2 被迫在 B2 挡住，落为后手应招。];B[ch]C[黑 3 继续先手打吃/立下搜刮边空！];W[dh]C[白 4 不得不在 D2 挡住补棋。];B[bf]C[黑 5 稳稳在 B4 粘住，先手便宜了多目实地！];W[bi]C[白 6 补在 B1 彻底收净边空。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "rule-ko-fighting",
            category: .tactics,
            title: "劫争艺术与找劫材",
            subtitle: "打赢关键劫争的核心技巧",
            content: "发生打劫时，被提一方不能立刻回提，必须先在别处制造威胁（即「找劫材」）。\n好劫材往往藏在对方大龙的急所、角部二路潜伏的扳/打吃或高目拆边的分断点；当对方不得不应劫时，自己便可回提劫争，通过转换或赢劫取胜。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[劫争与找劫材演示：黑提劫后白不能立刻回提，必须先在别处制造威胁（找劫材）。]AB[cd][de][dc][gc][hc][hb][bc][bd]AW[dd][ee][ec][fd][gb][hd][ic][ib][ia][fc][ab][ac];B[ed]C[黑 1 在 E6 提吃白 D6 一子，形成「打劫」！];W[gd]C[白 2 按规则不能立刻回提 D6，于是先在右下 G6 叫吃黑三子「找劫材」！];B[ha]C[黑 3 无法承受三子被吃，只得在 H9 应劫做活。];W[dd]C[白 4 借此机会在 D6 成功回提，把劫争主动权夺回手中！];B[bb]C[黑 5 立刻在左上 B8 叫吃白两子，寻找下一手反击劫材！])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "joseki-kobayashi-mini",
            category: .joseki,
            title: "小林流与迷你中国流",
            subtitle: "高效率现代布局骨架",
            content: "1.「小林流」：黑棋以星位+对角小目（或同向小目）配合边路三路拆二，兼顾实地与中腹厚势，常见于高段对抗。\n2.「迷你中国流」：将中国流的边星缩近一格，守空更紧密且便于攻击挂角白棋，可点下方演示直达小林流范型。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[小林流布局示范：星位、小目配合边路三路拆二，兼顾实地与厚势。];B[pd]C[黑 1 占右上星位 Q16。];W[dd]C[白 2 占左上星位 D16。];B[pq]C[黑 3 占右下小目 Q3（与右上星位配合）。];W[dp]C[白 4 占左下星位 D4。];B[oq]C[黑 5 守角或拆边，构建「小林流」下边基础。];W[nc]C[白 6 小飞挂右上角。];B[pj]C[黑 7 占右侧边星 Q10 呼应，小林流阵势成型！];W[qc]C[白 8 点三三抢角。];B[qd]C[黑 9 挡在右侧，与 Q10 配合筑势。];W[pc]C[白 10 爬进角部活角。];B[od]C[黑 11 长出保持外侧完整厚势。])",
            demoStartMove: 0,
            realGameRefs: [
                RealGameRef(title: "经典布局 · 小林流实战研究", detail: "标准小林流开局与后续三三点入应对", classicGameID: "study-19x19-kobayashi", jumpMove: 15)
            ]
        ),
        AcademyLesson(
            id: "guide-photo-touch",
            category: .appGuide,
            title: "拍照数子与手机十字准星落子",
            subtitle: "实体棋盘识别与 19 路精准触控",
            content: "1.「拍照 / 识图数子」：支持直接拍摄或从相册/文件选取棋盘照片，自动识别 9/13/19 路及黑白子，可微调纠错后直接「进入点目数子」或「加载棋局续下」，棋局均会记入历史记录。\n2.「iPhone 准星落子」：在手机棋盘上按住并滑动手指会显示贯通全盘的青色十字准星与轻微震动刻度，松手落子不遮挡；也可开启「防手滑」二次确认。"
        ),
        AcademyLesson(
            id: "rule-liberty-race",
            category: .tactics,
            title: "对杀与紧气：外气、公气与有眼杀无眼",
            subtitle: "中盘攻防胜负的关键计算",
            content: "两块无眼棋子对杀时：\n1. 先紧对方的「外气」（只有对方有而自己没有的气），切忌过早填自己的气或公气。\n2. 若一方做出一只真眼而另一方无眼（「有眼杀无眼」），有眼方所有公气都归有眼方所有，气数往往压倒性胜出。\n3. 遇到「大眼」对「小眼」（如曲四、刀把五），内气分别为 5 气与 8 气，大眼能反杀小眼。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[对杀紧气与「有眼杀无眼」演示：黑左下角有 1 只真眼 A9，白棋无眼；黑先紧白外气即可全吃。]AB[ba][ab][ca][da][db][dc][cc][bc][ac][ec][ed][dd][cd][bd][ad][hb][gb][gc][gd][ge][gf][ff][ef][df][cf][bf][af]AW[fa][fb][fc][fd][fe][ee][de][ce][be][ae][ga];B[ha]C[黑 1 先紧白棋外气 H9！切忌过早填公气。];W[eb]C[白 2 填公气 E8 试图叫吃黑棋，但黑棋角上仍有 A9 一只真眼，白自己反而只剩最后 1 气！];B[ea]C[黑 3 在 E9 落子，一举提走 12 颗白子！「有眼杀无眼」公气全归有眼方。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "joseki-star-low-pincer",
            category: .joseki,
            title: "星位小飞挂一间低夹定式",
            subtitle: "点三三转换、大飞压迫与避坑要点",
            content: "星位小飞挂角（O17）后被对手一间低夹（N17），现代最简明的应对是直接「点三三」（R17）：\n• 转换逻辑：白点入三三实惠取角，外侧被夹一子（O17）顺势作废但仍留有借用余味；黑外侧立起（P16）筑成厚壁并向左边拆边。\n• 另一路变化：若外围已有接应，白也可不点三三，改向三路/四路斜飞（O15）进入「妖刀定式」强行作战。\n• 避坑要点：白点三三做活后，黑若外侧尚未彻底连稳，需视左边配置及时在 L17 一带补强防打入。",
            keyTakeaways: [
                "被一间低夹后，点三三（R17）是最简明实用的转换下法",
                "外侧被夹一子并非白送，中盘常留有靠压或引征余味",
                "想积极作战时可改走 O15 斜飞，进入复杂的「妖刀」系列"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[星位一间低夹点三三简明定型：白取角地，黑筑外势后拆边。];B[pd]C[黑 1 占右上星位 Q16。];W[nc]C[白 2 小飞挂角。];B[mc]C[黑 3 一间低夹，严厉压缩白棋边路空间。];W[qc]C[白 4 果断反点三三（R17），舍外取角。];B[qd]C[黑 5 外挡，顺势与上边构筑厚壁。];W[pc]C[白 6 爬过扩大角部眼位。];B[od]C[黑 7 顺势连回外侧一子，厚势极佳。];W[pb]C[白 8 扳/爬扩大角空。];B[pe]C[黑 9 稳健长出保持厚实。];W[qb]C[白 10 虎/爬活角。];B[oe]C[黑 11 补强外侧断点，不给白棋反断借用。];W[kc]C[白 12 抢先在上边拆边扩展（也可由黑先手拆边或他投）。];B[qf]C[黑 13 转身巩固右侧阵地，全局步调流畅。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "joseki-tsuke-nobashi",
            category: .joseki,
            title: "小目挂角外靠长出定型",
            subtitle: "借外靠筑势与定型取舍",
            content: "面对对手在星位/小目旁的高挂或大飞挂时，贴身「外靠」后随相手扳而「长出」是常见的力战定型：\n1. 外靠方重点在于压缩对手根基并向中腹或边路构筑外势。\n2. 挂角方则利用扳与打吃借势先手安顿边角，可按右侧按钮直达新布局或定式演示。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[高挂外靠定型示范：黑外靠施压，双方长出定型。];B[qd]C[黑 1 占右上小目 R16。];W[oc]C[白 2 小飞挂角 P17。];B[pf]C[黑 3 小飞/跳夹或补强右侧，白伺机靠压。];W[pe]C[白 4 靠在 Q15 试探黑棋。];B[qe]C[黑 5 扳住反击护角。];W[of]C[白 6 外侧长出保持出头。];B[qf]C[黑 7 顺势长出筑厚，稳稳保住右侧与角空。];W[kc]C[白 8 拆边安定，完成定型。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "rule-sabaki-eyes",
            category: .tactics,
            title: "大龙治孤与腾挪整形",
            subtitle: "孤棋先做眼，再谈脱身反击",
            content: "己方大龙深入敌阵陷入包围（孤棋）时：\n1. 「先谋眼形，后图出头」：靠、尖、虎口等先手整形手筋，往往能在几手之内定出两只眼位，或者逼迫对手补棋而借势逃出。\n2. 「弃子整形」：外侧一两子被吃并不可怕，只要换得中央厚实、顺利连回或先手做活即是成功的「腾挪」。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[治孤做眼示范：通过靠压与虎口先手整形，迅速做出两只真眼。];B[cc]C[黑 1 占左上。];W[dd]C[白 2 贴靠。];B[dc]C[黑 3 扳住。];W[ed]C[白 4 长出。];B[ec]C[黑 5 连扳。];W[fc]C[白 6 夹击分断。];B[fd]C[黑 7 断吃反击。];W[gd]C[白 8 长出施压。];B[fe]C[黑 9 压迫整形。];W[ge]C[白 10 挡住。];B[ee]C[黑 11 粘住构成厚壁。];W[fb]C[白 12 抢占二路试图破眼。];B[eb]C[黑 13 冷静挡住做眼！];W[gc]C[白 14 补棋连回。];B[db]C[黑 15 虎口做活！先谋眼形再图外围。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "rule-eye-shapes",
            category: .tactics,
            title: "常见死活基本眼形速查",
            subtitle: "直三、曲三、丁四、刀把五口诀",
            content: "死活计算的高效秘诀就是熟记基本死活形（敌之要点即我之要点）：\n1.「直三」「曲三」：只有3目眼位，先下在正中者赢（「中间一点即死/活」）。\n2.「方四」：2×2四目空腔（除角部特殊曲四外）通常为净死。\n3.「丁四（笠帽四）」「刀把五」「梅花五」：均存在唯一一点真眼分离要点，先抢占交界中心点即可杀棋或做活。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[「直三」死活要点演示：3 目直空眼位，攻方只要抢先点在正中即死。]AB[ac][bc][cc][dc][eb][ea]AW[ab][bb][cb][db][da];B[ba]C[黑 1 直接点在直三正中 B9（「敌之要点即我之要点」）！白棋被分割，无法同时做出两只眼。];W[aa]C[白 2 试图在 A9 叫吃黑棋，但整个白块只剩 C9 最后一口气！];B[ca]C[黑 3 在 C9 落子，一举提走 6 颗白子！直三被点中正中即为净死。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "guide-diagnosis-variation",
            category: .appGuide,
            title: "AI 复盘诊断、试下分支与 SGF 笔记",
            subtitle: "像职业棋手一样高效研究棋谱",
            content: "1.「整盘诊断」：在底部复盘条点击「诊断」，一键生成全盘胜负转折 Top 5 报告，点击任一转折手直接跳转分析。\n2.「试下分支」：看棋谱时点「试下」即可在任意局面自由拆解变化图；研究完随时点「回到原谱」无缝归位，不破坏原谱记录。\n3.「手写笔记」：点击「笔记」可为当前手撰写心得并导出至 SGF `C[...]` 注释字段永久保存。"
        ),
        AcademyLesson(
            id: "guide-sgf-clipboard-photo",
            category: .appGuide,
            title: "剪贴板快导棋谱与胜率条交互",
            subtitle: "无缝衔接对弈平台与复盘分析",
            content: "1.「剪贴板一键导入/复制」：从外部网页或微信复制 SGF 文本后，可在「更多 / 菜单 → 从剪贴板粘贴 SGF」直接打开；在历史棋谱中也可搜索对手并一键复制 SGF。\n2.「点击/拖动胜率曲线」：用鼠标或手指直接拖动复盘条或状态栏的胜率趋势线，即可平滑定位任意转折手。"
        ),
        AcademyLesson(
            id: "guide-lan-walkthrough-guess",
            category: .appGuide,
            title: "内网双人联机、死活全演练与猜一手",
            subtitle: "Mac ↔ iPhone 局域网对弈与高阶复盘",
            content: "1.「内网双人联机」：Mac 与 iPhone 连入同一 Wi-Fi 后点击「内网联机」，一端建房、另一端自动发现列表点击加入（或直接输入 IP:端口），支持实时落子、AI 提示辅助、协同标死子点目与认输确认防护。\n2.「死活过程演练与误区反击」：做死活题时可点击「完整演练」查看逐手原理，或点击「常见误区反击」看下错后对手如何反杀。\n3.「猜一手考眼力」：复盘经典名局或历史对局时点「猜一手」，按步盲猜下一手并与原谱实时对答案。"
        ),
        AcademyLesson(
            id: "joseki-komoku-low-approach",
            category: .joseki,
            title: "小目高挂与低挂基础选择",
            subtitle: "重视角地实利还是边路外势？",
            content: "针对对手占小目后的挂角选择：\n1.「小飞挂」：步调稳健，逼迫对手在尖顶、一间高跳或小飞守角中作取舍。\n2.「一间高挂」：偏重外势与向中腹/边路发展，常与上托或下托定型配合使用，下方演示棋谱展示了经典对角高挂变化。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[小目挂角与简明托退定型：兼顾角地实利与边路发展。];B[qd]C[黑 1 占右上小目 R16。];W[oc]C[白 2 小飞挂角 P17。];B[pe]C[黑 3 上托反击（Q15）。];W[od]C[白 4 上扳（P16）。];B[qe]C[黑 5 简明退回守角（R15）。];W[kc]C[白 6 拆三安定（L17），右上定型完毕。];B[cd]C[黑 7 占左上小目 C16。];W[ed]C[白 8 对左上小目一间高挂（E16）。];B[dc]C[黑 9 上托/尖顶护角（D17）。];W[dd]C[白 10 扳住争夺外势。];B[ec]C[黑 11 退回连稳角地。];W[fc]C[白 12 外侧长出/爬过定型，双方各得其所。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "rule-thickness-strategy",
            category: .tactics,
            title: "厚势不围空与急所防守",
            subtitle: "攻防兼备的中盘核心思想",
            content: "围棋格言「厚势不围空，莫压厚势」：\n1. 当己方在中腹或边上筑起无断点厚壁时，不要急着缩回墙脚围小空，而是利用厚势去逼攻对手孤棋或向远方大场拆边扩张。\n2. 相反，若己方有未安定薄棋（「孤棋」），必须先补强「形之急所」，切勿贪吃边角小利导致大龙被分断。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[厚势不围空示范：黑筑起铁壁后，主动向中央与右侧宽阔地带推进辐射。];B[dc]C[黑 1 占 D7。];W[fc]C[白 2 占 F7。];B[dd]C[黑 3 长出。];W[fd]C[白 4 跟着长出。];B[de]C[黑 5 连成无断点厚壁！];W[gc]C[白 6 退守边角实地。];B[fe]C[黑 7 不缩回墙脚围小空，而是向中腹 F5 跳出，发挥厚势辐射全局的威力！])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "joseki-high-approach-tsuke",
            category: .joseki,
            title: "小目一间高挂上托退定式",
            subtitle: "外势筑壁与角地取舍平衡",
            content: "白方一间高挂小目时，黑方常见的积极应法是「上托」（贴靠挂角子外侧）随后根据对手扳而「退」回守角：\n1. 黑方保住扎实角空并留有边路发展空间。\n2. 白方外侧连成完整墙壁辐射中腹，双方各得其所，是最常用的平衡定式之一。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[小目高挂上托退基础定型：稳守角地并保留边路空间。];B[qd]C[黑 1 占右上小目 R16。];W[oc]C[白 2 挂角 P17。];B[pe]C[黑 3 上托（Q15）贴靠白子。];W[od]C[白 4 上扳（P16）。];B[oe]C[黑 5 强硬反扳/断，试探白棋应法。];W[nd]C[白 6 贴住长出，外侧成壁。];B[qe]C[黑 7 退回补角，角地极其扎实。];W[kc]C[白 8 拆边安定，双方平稳过渡。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "rule-eye-kill-shapes",
            category: .tactics,
            title: "死活聚杀秘诀：直三·曲三·花五",
            subtitle: "点中即死与「先手留后眼」实战判断",
            content: "实战中判断边角大块生死，往往不用从头算到底，记住常见「五形杀棋口诀」即可秒判：\n1.「直三」「曲三」「丁四」：内部三目或丁字形四目只有一个「中心交叉点」可同时隔断两眼，黑先点中即死，白先占中则两眼活。\n2.「刀把五」「梅花五」：内部五目也仅有一个关键中点（花心/刀把节），抢到中点即可将对方分割成无法连成两眼的死形！",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[角部「曲三」聚杀实战要点：黑 1 点入 B9 中点，白即便提子也只剩假眼。]AB[da][db][dc][cd][bd][ad]AW[ab][ac][bc][cc][cb][ca];B[ba]C[黑 1 点在曲三交界正中 B9！强行破除两眼分离。];W[aa]C[白 2 若在 A9 试图做眼并紧气，但整块白棋外气已绝。];B[bb]C[黑 3 在 B8 落子，一举提走全部 7 颗白子！])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "joseki-modern-balance",
            category: .joseki,
            title: "布局大局观：金角银边草肚皮",
            subtitle: "先捞角地与经营外势的速度节奏",
            content: "围棋布局前 20 手最重要的是「效率」与「方向」：\n1.「金角银边草肚皮」：在角上只用 1~2 颗子借助两条边墙就能围出扎实目数，边上需要 3~4 颗子，中腹四面漏风往往只宜利用厚势牵制。\n2. 拆边常说「立二拆三、立三拆四」：两子立墙向外拆三路空间既安稳又有张力，避免重复落子导致效率低下。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[19路现代布局均衡示范：先占角部大场，再根据厚薄方向拆边扩张。];B[pd]C[黑 1 占右上星位。];W[dd]C[白 2 占左上星位。];B[pq]C[黑 3 占右下小目。];W[dp]C[白 4 占左下星位。];B[qo]C[黑 5 小飞守住右下角（无忧角/高守）。];W[oc]C[白 6 小飞挂入右上角。];B[pf]C[黑 7 单关守角兼顾右侧扩张。];W[kc]C[白 8 立二拆三，在上边安定。];B[cf]C[黑 9 挂入左下/左边大场。];W[fc]C[白 10 守住左上角并兼顾上边呼应。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "rule-tesuji-clamp-wedge",
            category: .tactics,
            title: "实战手筋：二路夹与贴断紧气",
            subtitle: "敌之要点即我之要点，分断联络一举吃通",
            content: "边线攻防中最常出现的分断与联络手段就是「二路夹」与「贴断」：\n1. 当对手在二路企图一路渡过时，简单挡在一路往往会被对手从二路反接回家；\n2. 抢占二路要点夹入（如第 39、40 题），往往能先手把弱子压成单官气，随后再在边线截杀，事半功倍。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[二路夹断演示：黑 1 抢占二路 D8 夹击，白被逼入一路 C9 后黑 3 阻断全吃。]AB[ba][ab][bc][cc][dc][ec]AW[bb][cb][eb][fb][fc][fa];B[db]C[黑 1 抢占二路 D8 夹入！同时切断白棋联络通道。];W[ca]C[白 2 被迫在一路 C9 试图强行渡过连接。];B[da]C[黑 3 在一路 D9 果断立下阻断！白棋两子瞬间只剩 1 口气无路可逃。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "guide-snapshot-jump",
            category: .appGuide,
            title: "高效复盘：10 手快进、诊断与局面截图",
            subtitle: "长棋谱定位与一键分享讨论全攻略",
            content: "1.「-10 / +10 快速步进」：赏析 200 手以上名局或职业谱时，可点复盘条上的「-10」「+10」或直接拖动胜率曲线直达目标手数。\n2.「AI 诊断报告」：自动统计双方大失误（胜率跌幅 ≥ 6%）手数、平均每手波动以及前 5 大转折点，点击条目即可跳转。\n3.「复制高清局面图（截盘）」：随时在菜单或复盘条点「截盘」，即可生成带坐标、手数与局势说明的高清棋盘 PNG 到剪贴板，方便发微信/飞书交流。",
            demoSGF: nil
        ),
        AcademyLesson(
            id: "joseki-9x9-opening",
            category: .joseki,
            title: "9 路小棋盘开局与攻防",
            subtitle: "参考 OGS 9×9 Opening Explorer 实战要点",
            content: "在 9 路快棋中，全局空间只有 81 个交叉点，几乎没有纯粹的「大场」，每一步都直接关系接触战与边角平衡：\n1. 第 1 手最常见于天元（E5）或三四/四四（D5、E4、D4），天元兼顾四方战斗与征子引征，最为积极。\n2. 后手方（白棋）通常在肩冲或小飞应手后迅速占领边角实地，避免被黑棋在中央形成厚势一举压缩。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[9 路标准现代开局示范：黑占天元 E5 控制全局，白 D5 贴身针锋相对。];B[ee]C[黑 1 抢占天元 E5！在 9 路小棋盘上，天元可同时兼顾四面八方与引征。];W[de]C[白 2 立刻在 D5 贴靠，避免黑棋在中央轻易成势。];B[df]C[黑 3 扳在 D4 展开接触战。];W[ce]C[白 4 退守 C5 守住左侧边空。];B[dg]C[黑 5 冷静长出保持气数。];W[cf]C[白 6 稳稳守住左侧实地。];B[fd]C[黑 7 转身向右上 F6 大场扩张！];W[ge]C[白 8 靠压限制黑棋右侧发展。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "joseki-star-high-pincer",
            category: .joseki,
            title: "星位小飞挂 · 二间高夹定式",
            subtitle: "OGS 定式辞典高频变化：取势与点三三平衡",
            content: "面对对手星位小飞挂（R14）时，黑采用「二间高夹」（O16）兼具向中腹取势与压迫挂角白子的双重效果：\n• 白棋两大主流应对：1. 直接点三三（R17）抢占角地，与黑外势转换；2. 向中腹跳出或斜飞，形成双方分头奔跑的中盘对攻。\n• 黑棋核心要点：白点三三后，黑外侧挡住（Q16/P16）连成铁壁，随后视右侧或上边价值选择先手大场。\n• 避坑提醒：高夹位置偏高，黑三路边空相对较薄，定型后若白在边路潜入需注意联络。",
            keyTakeaways: [
                "二间高夹兼顾中腹外势与压迫白棋，步调比低夹更立体",
                "白棋最简明的是点三三活角，黑得外侧厚势",
                "高夹后黑三路底线略空，需留意后续边路打入余味"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[星位小飞挂二间高夹示范：白 O17 小飞挂，黑 L16 二间高夹，白点三三活角。];B[pd]C[黑 1 占右上星位 Q16。];W[nc]C[白 2 小飞挂角（O17）。];B[kd]C[黑 3 二间高夹（L16），兼顾中腹外势与压迫白棋。];W[qc]C[白 4 点三三（R17），直接抢占角地。];B[qd]C[黑 5 外挡（R16），顺势朝右侧构筑厚势。];W[pc]C[白 6 爬过扩大角部空间。];B[od]C[黑 7 粘住保持外侧完整厚壁。];W[rc]C[白 8 扳阻渡（S17）扩大眼位。];B[rd]C[黑 9 挡住（S16）保持先手权。];W[rb]C[白 10 粘住做活角部，黑棋获得面向中腹与上边的雄厚外势。])",
            demoStartMove: 0,
            realGameRefs: [
                RealGameRef(title: "人机大战第一局 · 李世石 vs AlphaGo", detail: "2016 年，第 2–18 手出现星位小飞挂二间高夹", classicGameID: "2016-alphago-lee-g1", jumpMove: 18),
                RealGameRef(title: "日本棋圣战 · 山下敬吾 vs 井山裕太", detail: "2015 年，第 4–18 手星位二间高夹展开激战", classicGameID: "2015-yamashita-iyama", jumpMove: 18)
            ]
        ),
        AcademyLesson(
            id: "joseki-star-one-space-high",
            category: .joseki,
            stepNumber: 10,
            levelBadge: "进阶",
            title: "星位小飞挂 · 一间高夹",
            subtitle: "更紧凑的夹击逼迫，迅速展开边路战斗",
            content: "相比二间高夹，一间高夹（O16 夹击 R14/O17）距离挂角子更近，压迫感极强：\n• 触发与抉择：白棋在原地几乎无法简单做活，通常有两个方向——要么果断反点三三（R17）舍子取角，要么在二路小飞/跳出中腹展开激烈对攻。\n• 方向注意：只有当己方外侧援军充足、或不怕对方点三三后筑厚时才走一间高夹；若自身薄弱容易反被白棋分断。",
            keyTakeaways: [
                "一间高夹压迫更紧，迫使挂角方必须在点三三与出头间表态",
                "夹击前需确认周边子力配合，避免自己变成被分断的孤棋"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[星位小飞挂一间高夹：压迫紧凑，双方围绕角空与出头展开攻防。];B[pd]C[黑 1 占右上星位 Q16。];W[nc]C[白 2 小飞挂角（O17）。];B[ld]C[黑 3 一间高夹（M16）紧凑施压。];W[qc]C[白 4 果断反点三三（R17）舍子取角。];B[qd]C[黑 5 外挡护边。];W[pc]C[白 6 爬进角部准备做活。];B[od]C[黑 7 粘住外侧断点，筑成铁壁。];W[rc]C[白 8 扳住活角，双方完成角空与厚势转换。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "joseki-takamoku-mokuhazushi",
            category: .joseki,
            stepNumber: 11,
            levelBadge: "进阶",
            title: "高目与目外开局构思",
            subtitle: "星位与小目之外的立体取势下法",
            content: "「高目」（4-5）侧重于迅速张开中腹外势，适合与同侧星位配合；「目外」（3-5）则兼顾边路拆边与向中央发展，历史上许多大斜千变定式都源自目外。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[高目与目外开局示范：右上高目取势，左下目外兼顾边空。];B[oe]C[黑 1 占右上高目（4-5，P15），偏重中腹与上边外势。];W[dd]C[白 2 占左上星位 D16。];B[pp]C[黑 3 占右下星位 Q4。];W[co]C[白 4 占左下目外（3-5，C5），兼顾左边拆边与角部变化。];B[qf]C[黑 5 小飞守住右上大模样。];W[ec]C[白 6 守住左上角，双方布局步调各异。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "joseki-corner-enclosures",
            category: .joseki,
            stepNumber: 12,
            levelBadge: "入门",
            title: "守角比较：无忧角 vs 星位单关守角",
            subtitle: "占角之后怎么巩固才最有效率？",
            content: "「小飞守角（无忧角）」把小目角空守得滴水不漏；而星位「单关守角」或「大飞守角」虽然三三位置仍留有余地，但能更远地辐射边路与中腹。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[守角比较：右上星位单关守角，左下小目小飞守角。];B[pd]C[黑 1 占右上星位。];W[dd]C[白 2 占左上星位。];B[nc]C[黑 3 单关守角（O17）！虽然三三仍有余味，但对上边辐射极广。];W[fc]C[白 4 对上边拆边限制。];B[qp]C[黑 5 占右下星位。];W[dp]C[白 6 占左下星位。];B[qo]C[黑 7 右下星位单关守角，贯彻取势步调。];W[fq]C[白 8 左下星位小飞守角（F3），角空最扎实。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "joseki-invasion-two-space",
            category: .joseki,
            stepNumber: 13,
            levelBadge: "进阶",
            title: "拆二被打入的基础应对",
            subtitle: "三路拆二并不是绝对安全，如何防打入？",
            content: "三路「立二拆三」通常稳固，但若是单子「拆二」，对方直接从中间打入时，守方需要根据周围厚薄选择靠压一方弃掉另一边，或尖顶强硬分断反击。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[拆二打入演示：白在上边 F17-J17 拆二，黑直接从正中 H17 打入破空。];B[pd]C[黑 1 占右上星位。];W[dd]C[白 2 占左上星位。];B[pp]C[黑 3 占右下星位。];W[fc]C[白 4 在上边 F17 守角。];B[dp]C[黑 5 占左下星位。];W[ic]C[白 6 从 F17 向右「拆二」到 J17（中间隔两格）。];B[hc]C[黑 7 直接打入拆二正中 H17！试探白棋从哪一侧压迫。];W[hd]C[白 8 在 H16 镇头压住，优先封锁黑棋向中腹出头。];B[gc]C[黑 9 向左侧 G17 靠出联络。];W[gd]C[白 10 跟着在 G16 贴住保持外势完整。];B[hb]C[黑 11 在 H18 虎/爬过做活，成功破除白棋拆二实地！])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "joseki-star-large-knight",
            category: .joseki,
            stepNumber: 14,
            levelBadge: "入门",
            title: "星位小飞挂 · 大飞应与一间跳",
            subtitle: "稳健取势、不给对手简单借用的现代定式",
            content: "被对方星位小飞挂时，除了尖顶与夹击外，用「一间跳」或「大飞守角」是 AI 时代的常见选择，步调舒展且不易被对手在局部占到便宜。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[星位小飞挂大飞应示范：白 O17 小飞挂，黑 R14 大飞应，轻快守角。];B[pd]C[黑 1 占右上星位 Q16。];W[nc]C[白 2 小飞挂角（O17）。];B[qf]C[黑 3 大飞应（R14）稳健护角并扩张右翼，不给白棋简单借用。];W[kc]C[白 4 上边立二拆三（L17）安定，双方和平两分。])",
            demoStartMove: 0,
            realGameRefs: [
                RealGameRef(title: "人机大战第四局 · 神之一手", detail: "2016 年，第 2–10 手出现星位小飞挂大飞应", classicGameID: "2016-alphago-lee-g4", jumpMove: 10),
                RealGameRef(title: "人机大战第一局 · 历史首战", detail: "2016 年，开局前 6 手同样采用星位大飞应", classicGameID: "2016-alphago-lee-g1", jumpMove: 6)
            ]
        ),
        AcademyLesson(
            id: "joseki-komoku-large-knight",
            category: .joseki,
            stepNumber: 15,
            levelBadge: "进阶",
            title: "小目大飞挂 · 尖顶与托退",
            subtitle: "比小飞挂更轻快的外围试探",
            content: "白棋用大飞挂小目，旨在保持轻灵姿态随时向边路或中央转身。黑棋最简明的是尖顶后守角，或贴身靠压展开反攻。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[小目大飞挂角演示：白 M17 大飞挂，黑 P16 尖顶稳健应对。];B[qd]C[黑 1 占右上小目 R16。];W[lc]C[白 2 大飞挂角（M17），姿态轻灵。];B[od]C[黑 3 在 P16 尖顶反击，稳固角地并压迫白子。];W[pe]C[白 4 借势向中腹/右侧试探靠压。];B[qe]C[黑 5 冷静扳住护角。];W[pf]C[白 6 长出向中腹取势，双方各自满意。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "joseki-33-timing",
            category: .joseki,
            stepNumber: 16,
            levelBadge: "进阶",
            title: "点三三的时机选择",
            subtitle: "什么时候点三三赚，什么时候会帮对手筑厚？",
            content: "虽然 AI 喜欢早早点三三，但并非任何局面都能无脑点入：\n• 什么时候点三三最赚：对手周围相对空旷、或己方外围有子可以消减对手厚势时，点三三不仅实惠拿角，还能顺带破坏对手模样。\n• 什么时候千万别乱点：当对手外围本来就厚实、点三三等于免费帮对手把外势筑成面向宽阔大模样的「铁壁」时，应先挂角、肩冲或打入侵消，保留三三作为后续手段。",
            keyTakeaways: [
                "点三三会送给对手外势，务必观察外势是否正中对手下怀",
                "对手大模样已成形时，先侵消或挂角比直接点三三更明智"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[点三三时机示范：在有外围子力呼应的配置下抢占角地实惠。];B[pd]C[黑 1 占右上星位 Q16。];W[dp]C[白 2 占左下星位 D4。];B[pp]C[黑 3 占右下星位 Q4。];W[dd]C[白 4 占左上星位 D16。];B[qf]C[黑 5 先在右侧小飞/拆边布势，准备构筑右侧大模样。];W[qc]C[白 6 趁黑外侧尚未封锁直接点三三，抢占角空。];B[qd]C[黑 7 挡在右侧，配合 R14 巩固右翼。];W[pc]C[白 8 爬过扩大角部眼位。];B[od]C[黑 9 稳健长出（或扳），保持外势完整。];W[nb]C[白 10 活角，因黑右侧已有 R14 一子，白棋成功限制了黑棋的厚势效率。])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "对方在星位附近外势本来就很强时，直接点三三容易带来什么风险？",
                options: ["帮对方把外势走得更厚，辐射整个中腹或大模样", "必定被直接吃掉角部", "会立刻输掉贴目"],
                correctIndex: 0,
                explanation: "点三三会让守方在外侧走厚，若对方周边正好需要厚势扩张大模样，需谨慎选择时机。"
            )
        ),
        AcademyLesson(
            id: "joseki-magic-sword-intro",
            category: .joseki,
            stepNumber: 17,
            levelBadge: "进阶",
            title: "星位一间低夹 · 妖刀定式入门",
            subtitle: "三大难解定式之一：星位斜飞反击骨架",
            content: "星位小飞挂被一间低夹后，白棋不点三三而向三路或四路斜飞（O15）出头，便进入著名的「妖刀定式」系列（与大雪崩、大斜并称三大难解定式）：\n• 核心意图：白斜飞同时瞄准黑角部三三与外侧分断，迫使黑棋表态。\n• 常见转换：黑若守角（如 R14 拆/守），白可反点三三或借弃子筑起外势；若双方贴身扭断，则迅速演变为全盘大转换。\n• 避坑提醒：未算清周围征子前，双方都不宜轻易强行切断对方。",
            keyTakeaways: [
                "星位一间低夹后白 O15 斜飞，即开启「妖刀定式」战役",
                "核心思路是借局部纠缠完成实地与外势的动态转换"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[妖刀定式起手骨架：白 O15 斜飞反击，展开经典局部战役。];B[pd]C[黑 1 占右上星位 Q16。];W[nc]C[白 2 小飞挂角（O17）。];B[mc]C[黑 3 一间低夹（N17）施压。];W[ne]C[白 4 不点三三而选择 O15 斜飞，正式进入「妖刀定式」框架。];B[qf]C[黑 5 占据右侧要津并防备白棋夹攻。];W[qc]C[白 6 趁机反点三三抢角，与黑外势转换。];B[qd]C[黑 7 外挡护边。];W[pc]C[白 8 爬过做活角部，保留外侧余味。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "joseki-two-star-direction",
            category: .joseki,
            stepNumber: 18,
            levelBadge: "入门",
            title: "二连星布局与夹击方向",
            subtitle: "两角同占星位时，如何利用宽阔的一侧？",
            content: "黑棋在同一边连占两个星位形成「二连星」时，白棋若小飞挂角，黑棋通常选择从己方另一颗星位配合的一侧「夹击」或「飞压」，把对手逼向窄小方向或借势扩张右翼模样。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[二连星方向选择：黑 5 边星配合，白挂角后黑从宽阔方向夹击。];B[pd]C[黑 1 占右上星位。];W[dd]C[白 2 占左上星位。];B[pp]C[黑 3 占右下星位，构成「二连星」。];W[dp]C[白 4 占左下星位。];B[pj]C[黑 5 在右星阵拆边，把右侧张成大模样。];W[qf]C[白 6 小飞挂入右上角，试图破坏黑二连星阵势。];B[nd]C[黑 7 从上边宽阔侧夹击！逼白棋往窄处走或与己方右阵抗衡。])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "己方同一条边上有两个星位配合时，对手挂角我方通常优先从哪一侧阻挡或夹击？",
                options: ["有己方援兵配合、空间更宽阔的一侧", "完全相反的空角侧"],
                correctIndex: 0,
                explanation: "布局讲究「方向」，优先把对手往己方势力范围或窄小方向压缩，与己方援兵形成呼应。"
            ),
            realGameRefs: [
                RealGameRef(title: "人机大战第一局 · 历史首战", detail: "2016 年，李世石/AlphaGo 开局即采用二连星配置", classicGameID: "2016-alphago-lee-g1", jumpMove: 6),
                RealGameRef(title: "Master 60 连胜 · 柯洁之战", detail: "2017 年，前 4 手摆出二连星布局", classicGameID: "2017-master-kejie", jumpMove: 8)
            ]
        ),
        AcademyLesson(
            id: "joseki-misaligned-komoku",
            category: .joseki,
            stepNumber: 19,
            levelBadge: "入门",
            title: "错小目经典平衡布局",
            subtitle: "攻守兼备、最耐玩的传统布局结构",
            content: "两角小目朝不同方向摆放称为「错小目」（如右上面向右侧、左下指向上方）。它不像二连星那样偏重模样，而是能灵活地向四个方向守角、挂角或拆边，适合稳健平衡型棋手。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[错小目布局示范：黑右上与左下小目方向错开，随后稳健守角。];B[qd]C[黑 1 占右上小目（面向上边）。];W[dd]C[白 2 占左上星位。];B[cp]C[黑 3 占左下小目（面向左边），形成攻守兼备的「错小目」。];W[pp]C[白 4 占右下星位。];B[oc]C[黑 5 右上小飞守角（无忧角），角空滴水不漏。];W[dp]C[白 6 立刻挂入左下角。];B[eq]C[黑 7 一间低夹/小飞应手，灵活展开下边战役。])",
            demoStartMove: 0,
            realGameRefs: [
                RealGameRef(title: "御城棋名局 · 耳赤之局", detail: "1846 年，秀策前 5 手构成经典错小目开局", classicGameID: "1846-ear-reddening", jumpMove: 5),
                RealGameRef(title: "Master 60 连胜 · 井山裕太之战", detail: "2017 年，井山裕太同样采用错小目开局", classicGameID: "2017-master-iyama", jumpMove: 13)
            ]
        ),
        AcademyLesson(
            id: "joseki-two-space-low-pincer",
            category: .joseki,
            stepNumber: 20,
            levelBadge: "进阶",
            title: "星位小飞挂 · 二间低夹",
            subtitle: "既压迫挂角白子又兼顾边路实地的夹击",
            content: "相比一间低夹，二间低夹位置更宽，既能限制白棋向边路拆边，自身也留有充足眼位空间；白棋常以点三三或跳出中腹应对。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[星位二间低夹示范：白 O17 小飞挂，黑 L17 二间低夹后白点三三活角。];B[pd]C[黑 1 占右上星位 Q16。];W[nc]C[白 2 小飞挂角（O17）。];B[kc]C[黑 3 二间低夹（L17），既限制白棋拆边又自身留足眼位空间。];W[qc]C[白 4 点三三（R17）稳健抢角。];B[qd]C[黑 5 外挡（R16）取势。];W[pc]C[白 6 爬过扩大角部眼位。];B[od]C[黑 7 粘住连成厚壁。];W[nb]C[白 8 爬/立在角边活棋，黑外势厚实。])",
            demoStartMove: 0,
            realGameRefs: [
                RealGameRef(title: "Master 60 连胜 · 党毅飞之战", detail: "2017 年，第 4–8 手出现星位二间低夹定型", classicGameID: "2017-master-dangyifei", jumpMove: 8)
            ]
        ),
        AcademyLesson(
            id: "joseki-aftermath-aji",
            category: .joseki,
            stepNumber: 21,
            levelBadge: "进阶",
            title: "定式之后的「余味」与补棋时机",
            subtitle: "定式走完并不代表局部彻底结束",
            content: "很多初学者背完定式后就以为局部万事大吉，其实不少定式还留有隐蔽的断点、打吃或征子「余味」。中盘时要学会观察这些余味，既可当成极佳的「劫材」，也要防备对手利用余味反击。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[定式余味示范：白补角后黑外侧厚实，仍保留对边路薄味的利用。];B[pd]C[黑 1 占右上星位。];W[qc]C[白 2 直接点三三。];B[qd]C[黑 3 挡住。];W[pc]C[白 4 长出。];B[oc]C[黑 5 扳住！];W[ob]C[白 6 扳角争先。];B[nc]C[黑 7 长出保持压迫。];W[nb]C[白 8 跟着扳。];B[mc]C[黑 9 稳健长出筑壁。];W[pb]C[白 10 退回补角活棋。];B[nd]C[黑 11 粘住补强！此时外侧铁厚，且将来在 P18/M18 一带仍留有搜刮或劫材「余味」。])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "围棋术语中，局部定式结束后依然潜藏的断点、打吃等可利用手段称为什么？",
                options: ["余味（Aji）", "双活", "禁入点"],
                correctIndex: 0,
                explanation: "潜藏在棋形里的未来利用价值统称为「余味」，既可做劫材也能伺机突袭。"
            )
        ),
        AcademyLesson(
            id: "joseki-avalanche-small",
            category: .joseki,
            stepNumber: 22,
            levelBadge: "进阶",
            title: "小目一间高挂 · 小雪崩定式（传统 20 手）",
            subtitle: "分歧点抉择、避坑禁手与黑白两分定型",
            content: "黑占小目 Q3、白一间高挂 Q5，黑 R5 托、白 Q4 扳、黑 R4 退，随后白 P3 三路小飞压迫：\n• 触发标志：黑 7 在 Q6 上扳，即正式进入「小雪崩定式」；白 8 在三三 R3 断并叫吃是必然应手。\n• 核心分歧（第 13 手）：白 12 粘在 O4 后，传统走法黑 13 在 O3 左边打吃白 6 一子，随后双方交换至白 20（Q7）提掉黑 7 定型；现代 AI 则建议改在 P6 靠（见下一课）。\n• 常见陷阱：黑 13 切忌贪吃在 S4 下立——看似吃掉角部白棋，实则白棋征子有利，黑棋外围反遭崩盘。\n• 定型得失：传统 20 手完成后黑白势均力敌，黑棋优势在向左下方发展，白棋优势在向上方中腹发展。",
            keyTakeaways: [
                "黑 7（Q6）扳是进入小雪崩的标志，白 8（R3）断叫吃为必然",
                "关键分歧第 13 手：传统 O3 打吃两分，切忌在 S4 贪吃中白征子陷阱",
                "传统 20 手定型后，黑向左扩张、白向上发展，需结合全盘配置判断"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[小雪崩定式（传统 20 手完整手顺）：右下角黑占小目 Q3，白一间高挂 Q5 展开。];B[pq]C[黑 1 占小目 Q3。];W[po]C[白 2 一间高挂 Q5，向黑棋小目施压。];B[qo]C[黑 3 在 R5 上托反击。];W[pp]C[白 4 在 Q4 上扳争夺外势。];B[qp]C[黑 5 在 R4 简明退，构成基础结构。];W[oq]C[白 6 在 P3 三路飞压；若改在 P4 四路压则进入「大雪崩」。];B[pn]C[黑 7 在 Q6 上扳，正式进入「小雪崩定式」。];W[qq]C[白 8 在三三 R3 断、叫吃，是唯一必然的强硬应手。];B[pr]C[黑 9 在 Q2 提/打吃，保住下边联络。];W[rq]C[白 10 在 S3 粘住或打吃，维持角部棋筋。];B[or]C[黑 11 在 P2 长出稳固下边气数。];W[np]C[白 12 在 O4 粘补强。接下来黑 13 是核心分歧点：传统走 O3 打吃，AI 新解走 P6 靠。];B[nq]C[黑 13 走传统下法：在 O3 左边打吃白 6 一子。];W[qn]C[白 14 反断 R6，若怯懦退让会遭黑棋滚打包收。];B[op]C[黑 15 在 P4 提子消解断点。];W[oo]C[白 16 在 P5 长出保持外围联系。];B[no]C[黑 17 在 O5 扳头压迫白棋。];W[on]C[白 18 在 P6 长出反击。];B[mp]C[黑 19 在 N4 守住下边通道。];W[pm]C[白 20 在 Q7 提掉黑 7 一子，传统小雪崩至此定型：黑白势均力敌。])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "在传统小雪崩定式中，白 12（O4）粘之后，黑 13 为何不宜直接下在 S4 试图吃掉角部白棋？",
                options: ["白棋外围征子有利，黑棋会反遭崩盘", "白棋可以直接在角上做活两眼", "黑棋角部会变成双活"],
                correctIndex: 0,
                explanation: "黑 13 若下在 S4，表面看能吃角，但外围白棋征子有利，实战黑棋反而损失惨重。"
            )
        ),
        AcademyLesson(
            id: "joseki-avalanche-ai",
            category: .joseki,
            stepNumber: 23,
            levelBadge: "进阶",
            title: "小目一间高挂 · 小雪崩 AI 新解",
            subtitle: "黑 13 靠压（P6）至白 38 飞的现代 38 手定式",
            content: "千百年来传统小雪崩止步于第 20 手，但现代 AI（以绝艺、KataGo 等为代表）发掘出全新的第 13 手下法：\n• 新手要点（黑 13 靠 P6）：黑 13 不再在 O3 打吃，而是改在上方 P6 靠压，白 14 在 O5「双」是仅有的一手（白 14 绝不可下在 O2，否则黑滚打可吃光白棋）。\n• 手顺攻防：白 22（O7）跳夹攻击黑两子后，黑 23 在 Q8 反靠借力，一路交换至黑 37（L6）、白 38（K4）飞为止。\n• 必补禁区：黑 37（L6）绝对不能省！若黑 37 脱先，白棋在此尖顶，黑棋胜率会立即暴跌至约 40%。\n• AI 评估：走完 38 手新定式，黑棋既稳得角部实地又在外围筑起势力，白下方实地偏少且棋型较薄，黑方胜率约 55%。",
            keyTakeaways: [
                "黑 13 改在 P6 靠是 AI 时代标志性新手，白 14 必须 O5「双」",
                "白 14 忌下 O2，否则遭黑棋滚打包收全灭",
                "第 37 手 L6 必须补强防止白尖，定型后黑棋胜率约 55%"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[小雪崩 AI 新解（38 手完整定型）：黑 13 改在 P6 靠，突破传统 20 手框架。];B[pq]C[黑 1 占小目 Q3。];W[po]C[白 2 一间高挂 Q5。];B[qo]C[黑 3 上托。];W[pp]C[白 4 上扳。];B[qp]C[黑 5 退。];W[oq]C[白 6 三路飞压，准备进入小雪崩。];B[pn]C[黑 7 上扳，进入小雪崩定式。];W[qq]C[白 8 断并叫吃。];B[pr]C[黑 9 应。];W[rq]C[白 10 粘。];B[or]C[黑 11 长出增气。];W[np]C[白 12 粘补强。];B[on]C[AI 推荐新手！黑 13 放弃传统 O3 打吃，改在上方 P6 靠压借用。];W[no]C[白 14 在 O5「双」是仅有的一手。绝不可下在 O2，否则黑棋滚打可将白棋一网打尽。];B[rp]C[黑 15 在 S4 挡住角部并叫吃白棋。];W[qn]C[白 16 反断 R6 争气。];B[rn]C[黑 17 长出紧气。];W[qm]C[白 18 继续长出对攻。];B[rm]C[黑 19 扳住压迫。];W[ql]C[白 20 长出。];B[rr]C[黑 21 在 S2 紧气收角，先捞实地。];W[nm]C[白 22 在 O7 跳夹，攻击黑 7 与黑 13 两子。];B[pl]C[AI 推荐：黑 23 在 Q8 反靠借力腾挪。];W[pm]C[白 24 扳住。];B[om]C[黑 25 断吃/反击。];W[ol]C[白 26 打吃。];B[nl]C[黑 27 逃出并反制。];W[pk]C[白 28 在 Q9 提子。];B[nn]C[黑 29 粘住联络。];W[nk]C[白 30 跳出限制黑棋。];B[mm]C[黑 31 巩固中腹棋形。];W[lo]C[白 32 跳出争气。];B[mk]C[黑 33 飞压。];W[nj]C[白 34 长出。];B[mj]C[黑 35 扳。];W[ni]C[白 36 长出。];B[kn]C[关键一手！黑 37（L6）绝对不能省。若此时脱先，白棋在此尖顶，黑方胜率会瞬间降到 40%。];W[jp]C[白 38 在 K4 飞出，AI 推荐的小雪崩新定式至此完成：黑取角地兼得外势，黑方胜率约 55%。])",
            demoStartMove: 0,
            quickQuiz: AcademyQuiz(
                question: "在小雪崩 AI 新解中，黑 13 在 P6 靠之后，白 14 若误下在 O2 会导致什么后果？",
                options: ["黑棋利用滚打包收几乎吃光白棋", "白棋可以轻松先手活角", "双方形成无胜负的劫争"],
                correctIndex: 0,
                explanation: "白 14 只有 O5「双」一手棋；若贪图下在 O2，黑棋滚打紧气后可把白棋全数吃掉。"
            )
        ),
        AcademyLesson(
            id: "joseki-avalanche-large",
            category: .joseki,
            stepNumber: 24,
            levelBadge: "进阶",
            title: "小目一间高挂 · 大雪崩与内拐",
            subtitle: "三大难解定式之一：外拐吃亏与吴清源内拐革命",
            content: "大雪崩定式变化极为繁复，与妖刀定式、大斜定式并称「围棋三大难解定式」：\n• 何时进入大雪崩：白 6 不在三路小飞压，而是直接在四路 P4 压迫，即进入变化多达数百种的大雪崩。\n• 传统外拐的隐患：AlphaGo（黄士杰博士公开分析）指出传统大雪崩外拐下法黑棋普遍吃亏——连被强迫走大雪崩时，AlphaGo 也更倾向在二路单长减损，而非传统二路拐。\n• 吴清源内拐革命：吴清源大师开创「大雪崩内拐」（P3），先在三路果断拐下稳固角部根基与气数，化繁为简并规避外围征子陷阱。AlphaGo 同样认为一般情况下「内拐」优于「外拐」（如 Master 实战第 29 局对芈昱廷等特殊局面除外）。",
            keyTakeaways: [
                "大雪崩与妖刀、大斜并称「三大难解定式」，白 6 四路压引发",
                "AlphaGo 认为传统大雪崩黑棋吃亏，一般局面内拐优于外拐",
                "吴清源「内拐」先护角与保气，有效化解外围征子牵制"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[大雪崩与内拐示范：白 6 四路压进入大雪崩，黑 7 果断内拐稳固角部。];B[pq]C[黑 1 占小目 Q3。];W[po]C[白 2 一间高挂 Q5。];B[qo]C[黑 3 上托。];W[pp]C[白 4 上扳。];B[qp]C[黑 5 退。];W[op]C[白 6 直接在四路 P4 压，正式进入「大雪崩定式」。];B[oq]C[吴清源开创的「大雪崩内拐」（P3）！相比容易受征子牵制的传统外拐，内拐先稳固角空与气数，在 AI 时代仍评价很高。];W[oo]C[白 8 在 P5 长出保持联络与厚味。];B[qq]C[黑 9 在 R3 拐下护住角部实地，先立于不败之地。];W[no]C[白 10 在 O5 跳/虎出头，双方各自成势并保留中盘攻防余地。])",
            demoStartMove: 0,
            realGameRefs: [
                RealGameRef(title: "第一期日本最强决定战 · 吴清源 vs 本因坊秀格", detail: "1957 年 2 月，吴清源执黑第 37 手首创「大雪崩内拐」震动棋坛")
            ]
        ),
        AcademyLesson(
            id: "joseki-taisha",
            category: .joseki,
            stepNumber: 25,
            levelBadge: "进阶",
            title: "大斜千古定式（大斜挂）",
            subtitle: "三大难解定式之一：征子决定一切的千古名型",
            content: "「大斜定式」常由小目或目外被「大斜挂」（如黑小目 R17、白高挂 Q15）引发，与大雪崩、妖刀并称「三大难解定式」，素有「大斜千变」之称：\n• 触发手顺：白高挂后黑外靠（R15），白扳（Q14）、黑连扳（R16），双方在三线与四线互相靠扭，谁也无法轻易脱先。\n• 核心铁律（先看征子）：选择大斜前，必须先算清外围是否有己方「引征」接应子！同一手棋在征子有利时大胜，征子不利时则可能一举崩溃。\n• 避坑与简明化：若己方局势领先或征子不利，挂角方/守方均可通过简明退让或改走托退避开大斜混战。",
            keyTakeaways: [
                "大斜战斗极度依赖周边引征与征子关系，落子前必先数征子",
                "双方在三、四线互相靠扭切断，局部往往演变为全盘转换",
                "局势领先或征子不利时，可改走简明定型避开大斜混战"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[大斜定式核心骨架：白大斜挂后黑上托连扳，双方展开边角扭断转换。];B[qc]C[黑 1 占三三/角部基点（亦可从 R16 小目+小飞演变）。];W[pe]C[白 2 高挂施压（Q15）。];B[qe]C[黑 3 贴靠反击（R15）。];W[pf]C[白 4 上扳强硬出头。];B[qd]C[黑 5 补住角部并瞄准反断，大斜复杂变化由此展开。];W[oe]C[白 6 退补厚外侧，避免直接被黑切断。];B[nc]C[黑 7 拆边/逼迫，保留角部与边路后续变化。])",
            demoStartMove: 0,
            realGameRefs: [
                RealGameRef(title: "韩国围棋联赛 · 李昌镐 vs 李世石", detail: "2005 年，右上角大斜定式激战成为经典名局")
            ]
        ),
        AcademyLesson(
            id: "joseki-mi-flying-dagger",
            category: .joseki,
            stepNumber: 26,
            levelBadge: "进阶",
            title: "星位点三三 · 芈氏飞刀",
            subtitle: "AI 时代最具代表性的大型复杂定式",
            content: "「芈氏飞刀」由世界冠军芈昱廷九段在职业大赛中频繁使用，并经 AI 深度拆解完善，是当代职业棋坛最炙手可热的大型定式：\n• 触发标志：黑占星位（D4）、白点三三（C3），黑挡（C4）、白爬（D3）后，黑棋不在 D2 单退，而是果断反扳连扭并紧气。\n• 关键一尖（「飞刀」本体）：黑棋在边路反断紧气后，沿四线/五线伸出一手兼顾封锁与气数的关键尖顶/长出，使局部变成 20 余手以上的巨大转换。\n• 避坑提醒：芈氏飞刀每一手气数都卡在 1 气之间，哪怕次序错一手都会导致角上或边上大龙被对杀反吃，必须算清全部气数再启用。",
            keyTakeaways: [
                "芈氏飞刀由星位点三三后连扳反断紧气引发",
                "定式常常持续 20 余手以上，每手气数紧迫不容半点次序失误",
                "双方各自在角空与外势/边路之间达成动态平衡"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[芈氏飞刀核心骨架：左下角星位点三三后连环反断紧气，展开现代 AI 级大型定式。];B[dp]C[黑 1 占左下星位 D4。];W[cq]C[白 2 点三三（C3）。];B[cp]C[黑 3 外挡（C4）。];W[dq]C[白 4 爬进角部（D3）。];B[fq]C[黑 5 放弃常规连扳，在 F3 反夹紧气，拉开芈氏飞刀序幕。];W[fr]C[白 6 二路扳（F2）争气。];B[gr]C[黑 7 强硬反扳（G2）。];W[eq]C[白 8 断（E3）反击，局部进入激战。];B[fp]C[黑 9 打吃（F4）收紧白气。];W[ep]C[白 10 粘住抗衡。];B[eo]C[黑 11 长出（E5）继续施压。];W[do]C[白 12 扳头（D5）争先。];B[cn]C[黑 13 跳/尖封锁外侧，双方围绕左下角展开大型转换定型。])",
            demoStartMove: 0,
            realGameRefs: [
                RealGameRef(title: "Master 60 连胜 · 井山裕太之战", detail: "2017 年，点三三后出现反夹紧气战斗转换", classicGameID: "2017-master-iyama", jumpMove: 40),
                RealGameRef(title: "力战对决 · 古力 vs 周睿羊", detail: "2015 年，左下角点三三后展开连环反断对攻", classicGameID: "2015-guli-zhouruiyang", jumpMove: 35)
            ]
        ),
        AcademyLesson(
            id: "joseki-muramasa-yoto",
            category: .joseki,
            stepNumber: 27,
            levelBadge: "进阶",
            title: "小目一间高挂 · 村正妖刀",
            subtitle: "三大难解定式之一：小目高挂二间高夹激战型",
            content: "黑占小目（R16）被白一间高挂（Q14）后，黑采用二间高夹（O16），因后续变化极其复杂且极易一方崩溃，被称为「村正妖刀」：\n• 挂角方三大应对分支：1.「大飞」（R17，兼顾角部做活与外围腾挪）；2.「一间跳」向中腹逃出；3. 直接「托退」反击。\n• 避坑关键：夹击方（黑）在白大飞进角后，切忌在角部无理硬挡被白切断，应先稳住外侧断点（如 P16 贴住或 O15 补强），再决定弃取方向。",
            keyTakeaways: [
                "「小目一间高挂 + 二间高夹」即进入经典的村正妖刀战役",
                "白棋大飞（R17）兼顾抢角与外侧借用，是最具弹性的应法",
                "黑棋应对时务必看清外侧断点，防止被白棋反断全灭"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[村正妖刀示范：黑小目 R16，白一间高挂，黑二间高夹后白大飞腾挪。];B[qd]C[黑 1 占小目 R16。];W[pf]C[白 2 一间高挂（Q14）。];B[nd]C[黑 3 二间高夹（O16），正式进入「村正妖刀」战斗格局。];W[nc]C[白 4 试探靠压上边（O17）。];B[mc]C[黑 5 强硬扳下反击。];W[oc]C[白 6 长出/贴住制造断点。];B[ne]C[黑 7 粘补外侧断点（O15），防白反断。];W[qc]C[白 8 大飞进角（R17）兼顾做活与外侧借用，双方展开复杂定型。])",
            demoStartMove: 0,
            realGameRefs: [
                RealGameRef(title: "Master 60 连胜 · 陈耀烨之战", detail: "2016 年第 55 局，Master 面对人类妖刀定式展现全新大局观", classicGameID: "2016-master-chenyaoye", jumpMove: 20)
            ]
        ),
        AcademyLesson(
            id: "joseki-takamoku-tsuke",
            category: .joseki,
            stepNumber: 28,
            levelBadge: "入门",
            title: "高目外靠与内靠定式",
            subtitle: "4-5 高目取势后的常见边角定型",
            content: "高目（4-5）重视外势与边腹配合，当对方小飞挂或三三入侵时：\n1. 「外靠」或「内靠」能迅速定型，把高目一子转化为外围厚壁或边路实地。\n2. 高目守角常配合小飞或单关，保留随时向中腹扩张的弹性。",
            keyTakeaways: [
                "高目重外势，定型时忌在角部被动受攻",
                "借靠压连成外势墙壁后，可顺势向宽阔边路拆边"
            ],
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[高目基础定型示范：黑高目 4-5，白小飞挂后黑外靠连压取势。];B[pe]C[黑 1 占高目 Q15（4-5）。];W[oc]C[白 2 小飞挂角 P17。];B[od]C[黑 3 贴身内靠/托（P16）反击！];W[nc]C[白 4 上扳争先。];B[nd]C[黑 5 跟着长出压迫白棋。];W[mc]C[白 6 退缩安定，保住上边根基。];B[qf]C[黑 7 巩固右侧角空，外势与实地兼得。])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "guide-ogs-live-import",
            category: .appGuide,
            title: "联动 OGS 公开棋库与赛事直播",
            subtitle: "免登录导入 OGS 棋谱、学习与官方频道解说",
            content: "MacGo 已内置免登录的公开资源聚合：\n1. 点击首页「赛事直播 / 解说」即可查看日本棋院、韩国 Baduk TV、AGA 与 Michael Redmond 九段的最新官方视频解说（基于公开 RSS）。\n2. 复制任意 Online-Go.com 对局链接（如 https://online-go.com/game/123456）或纯对局 ID，粘贴到 MacGo 即可直接载入原生棋盘，配合 AI 选点、胜率走势与猜一手功能深度研习。",
            demoSGF: nil
        )
    ]

    public struct CurriculumStage: Identifiable, Equatable, Sendable {
        public let id: String
        public let stageNumber: Int
        public let title: String
        public let levelRange: String
        public let summary: String
        public let lessonIDs: [String]
    }

    public static let lessonsByID: [String: AcademyLesson] = Dictionary(
        uniqueKeysWithValues: lessons.map { ($0.id, $0) }
    )

    public static var curriculumLessons: [AcademyLesson] {
        curriculumStages.flatMap { stage in
            stage.lessonIDs.compactMap { lessonsByID[$0] }
        }
    }

    public static let curriculumStages: [CurriculumStage] = [
        CurriculumStage(
            id: "stage-1-basics",
            stageNumber: 1,
            title: "第一阶段 · 零基础入门与基本步法",
            levelRange: "零基础 – 20K",
            summary: "掌握棋子气数、叫吃提子、打劫与两眼活棋，能独立下完 9 路并过渡到 19 路。",
            lessonIDs: [
                "rule-board-liberties-intro",
                "rule-liberties-capture",
                "rule-connect-cut",
                "rule-suicide",
                "rule-ko",
                "rule-eyes",
                "rule-seki",
                "rule-pass-scoring",
                "rule-basic-shapes",
                "rule-bad-shapes-intro",
                "rule-first-9x9-game",
                "joseki-9x9-opening",
                "rule-19x19-transition"
            ]
        ),
        CurriculumStage(
            id: "stage-2-capture-tesuji",
            stageNumber: 2,
            title: "第二阶段 · 吃子战术与常用手筋",
            levelRange: "20K – 12K",
            summary: "从门吃抱吃起步，掌握双打吃、倒扑、接不归、征子枷吃与常用联络手筋。",
            lessonIDs: [
                "tactic-atari-capture-patterns",
                "rule-snapback-double-atari",
                "rule-connect-and-die",
                "rule-ladder-net",
                "tactic-connect-cut-shapes",
                "tactic-bamboo-joint",
                "tactic-cross-cut-rule",
                "tactic-two-stone-edge",
                "tactic-double-hane",
                "tactic-wedge-clamp",
                "tactic-monkey-jump-connect"
            ]
        ),
        CurriculumStage(
            id: "stage-3-life-death",
            stageNumber: 3,
            title: "第三阶段 · 死活要诀与对杀攻防",
            levelRange: "12K – 6K",
            summary: "识别真假眼，掌握直三/曲三/板六聚杀、对杀延气与滚打包收/金鸡独立等手筋。",
            lessonIDs: [
                "rule-false-eye",
                "rule-eye-shapes",
                "rule-eye-kill-shapes",
                "tactic-l-group-bent-six",
                "rule-liberty-race",
                "tactic-extend-liberties",
                "tactic-squeeze-tesuji",
                "tactic-golden-chicken",
                "tactic-under-the-stones",
                "tactic-big-head-ghost",
                "tactic-turtle-head"
            ]
        ),
        CurriculumStage(
            id: "stage-4-fuseki-joseki",
            stageNumber: 4,
            title: "第四阶段 · 19 路布局框架与基础常型",
            levelRange: "10K – 2K",
            summary: "掌握金角银边草肚皮、基本挂角守角、点三三基础及大局拆边方向（大型定式见「定式专题」）。",
            lessonIDs: [
                "tactic-corner-side-center",
                "joseki-corner-enclosures",
                "joseki-knight-approach",
                "joseki-33",
                "joseki-33-timing",
                "joseki-komoku-totui",
                "joseki-two-star-direction",
                "joseki-misaligned-komoku",
                "joseki-chinese-fuseki",
                "joseki-aftermath-aji"
            ]
        ),
        CurriculumStage(
            id: "stage-5-middlegame-endgame",
            stageNumber: 5,
            title: "第五阶段 · 中盘战略、治孤与官子",
            levelRange: "5K – 业余段位",
            summary: "学会厚势运用、孤棋腾挪、打入浅削判断与官子先手后手收束。",
            lessonIDs: [
                "rule-thickness-strategy",
                "rule-sabaki-eyes",
                "tactic-invasion-vs-reduction",
                "joseki-invasion-two-space",
                "tactic-sacrifice-tenuki",
                "rule-ko-fighting",
                "rule-endgame-yose",
                "tactic-monkey-jump-yose"
            ]
        )
    ]
}
