import Foundation

public enum AcademyCategory: String, CaseIterable, Identifiable, Sendable {
    case rules = "规则与术语"
    case joseki = "定式详解"
    case puzzles = "死活闯关"
    case classics = "名局精解"
    case appGuide = "软件操作"

    public var id: String { rawValue }
}

public struct AcademyLesson: Identifiable, Equatable, Sendable {
    public let id: String
    public let category: AcademyCategory
    public let title: String
    public let subtitle: String
    public let content: String
    public let demoSGF: String?
    public let demoStartMove: Int?
    public let classicGameID: String?

    public init(
        id: String,
        category: AcademyCategory,
        title: String,
        subtitle: String,
        content: String,
        demoSGF: String? = nil,
        demoStartMove: Int? = nil,
        classicGameID: String? = nil
    ) {
        self.id = id
        self.category = category
        self.title = title
        self.subtitle = subtitle
        self.content = content
        self.demoSGF = demoSGF
        self.demoStartMove = demoStartMove
        self.classicGameID = classicGameID
    }
}

public enum GoAcademyLibrary {
    public static let lessons: [AcademyLesson] = [
        // MARK: - 1. 规则与术语
        AcademyLesson(
            id: "rule-liberties-capture",
            category: .rules,
            title: "气与提子",
            subtitle: "围棋最核心的生存法则",
            content: "棋子在棋盘上与它直线紧邻的空交叉点称为「气」。相连的同色棋子共享所有气。当一块棋的气全部被对方堵死（气数为 0）时，这块棋就会被「提子」移出棋盘。当一块棋只剩 1 口气时称为「叫吃（打吃）」，MacGo 会用橙色圆圈提醒你。",
            demoSGF: "(;GM[1]FF[4]SZ[9]KM[7.5]PB[黑方教学]PW[白方教学];B[ba];W[aa];B[ab])",
            demoStartMove: 3
        ),
        AcademyLesson(
            id: "rule-suicide",
            category: .rules,
            title: "禁入点（禁止自杀）",
            subtitle: "不能白白送掉自己的棋",
            content: "如果落子后己方棋块气数为 0，且没有提掉对方的任何棋子，这个位置就是「禁入点」，规则不允许落子（悬停时会显示红色叉号）。但如果你落子后能立刻提掉对方棋子从而腾出气来，则是合法的「提子优先」。",
            demoSGF: "(;GM[1]FF[4]SZ[9]KM[7.5]PB[黑方教学]PW[白方教学];B[ba];W[ee];B[ab])",
            demoStartMove: 3
        ),
        AcademyLesson(
            id: "rule-ko",
            category: .rules,
            title: "打劫（Ko）规则",
            subtitle: "防止无限循环提子",
            content: "双方可以互相单子反提的棋形称为「劫」。为了防止双方无限来回提子，规则规定：一方提劫后，对方**不能立即回提**，必须先在棋盘其他地方走一手（「寻劫材」），之后才能把劫提回来。",
            demoSGF: "(;GM[1]FF[4]SZ[9]KM[7.5]PB[黑方教学]PW[白方教学];B[eb];W[fb];B[dc];W[gc];B[ed];W[fd];B[ec];W[fc])",
            demoStartMove: 7
        ),
        AcademyLesson(
            id: "rule-eyes",
            category: .rules,
            title: "真眼与活棋（两眼活）",
            subtitle: "为什么两只真眼永远杀不死",
            content: "被己方棋子完全围住的单个空点称为「眼」。如果一只眼的对角线也牢牢掌握在己方手中，就是「真眼」。一块棋只要拥有**两只独立的真眼**，对方就永远无法同时堵死两只眼（每手都会触发禁入点），这块棋就成为打不死的「活棋」。"
        ),
        AcademyLesson(
            id: "rule-pass-scoring",
            category: .rules,
            title: "虚着与终局点目（中国规则）",
            subtitle: "怎么判断终局与算胜负",
            content: "棋局收官完毕、双方认为没有可争之处时，可点击「虚着」（停一手）。当双方**连续两手虚着**，即进入「终局点目」阶段。MacGo 采用中国规则数子法（分先黑贴 7.5 目，让子局黑贴 0.5 目）：计算双方活子数加上围住的空交叉点数，白方再加上贴目，多者获胜。"
        ),
        AcademyLesson(
            id: "rule-ladder-net",
            category: .rules,
            title: "征子（扭羊头）与枷吃",
            subtitle: "最常用的追杀吃子手筋",
            content: "「征子」是连续叫吃对方，逼迫对方只能沿着单一斜线逃跑直到撞上棋盘边线或己方接应子（引征）被全歼。「枷吃」则是从上方虚罩住对方一子，使其无论往哪边长气都会被吃。当征子不利（对方有引征）时，往往改用枷吃。",
            demoSGF: "(;GM[1]FF[4]SZ[9]KM[7.5]PB[黑方教学]PW[白方教学];B[dd];W[de];B[ee];W[df];B[ef];W[dg];B[eg])",
            demoStartMove: 7
        ),
        AcademyLesson(
            id: "rule-snapback-double-atari",
            category: .rules,
            title: "双打吃与扑（倒扑）",
            subtitle: "一子两用的经典战术",
            content: "「双打吃」指落下一子后同时使对方的两块棋各剩 1 口气，对方只能救一块而必丢另一块。「扑」则是主动送入对方虎口让对方提掉，使对方提子后形成自紧气（剩 1 气）的棋形，从而立刻反提回来，称为「倒扑」。",
            demoSGF: "(;GM[1]FF[4]SZ[9]KM[7.5]PB[黑方教学]PW[白方教学];B[cc];W[dc];B[cd];W[dd];B[be];W[ed];B[de];W[ce];B[df])",
            demoStartMove: 8
        ),
        AcademyLesson(
            id: "rule-handicap",
            category: .rules,
            title: "让子棋与贴目规则",
            subtitle: "不同水平如何公平对弈",
            content: "双方棋力有差距时，弱方执黑先在星位摆上 2～9 颗让子，之后由白方先手行棋。由于黑方开局已占先机，让子局通常采用黑贴 0.5 目（仅防止和棋），而不贴 7.5 目。在「新对局」中可直接设置让子数。"
        ),

        // MARK: - 2. 定式详解
        AcademyLesson(
            id: "joseki-33",
            category: .joseki,
            title: "星位点三三定式",
            subtitle: "现代 AI 最常用的实地与外势转换",
            content: "当对方占星位（4-4）时，直接点入角部三三（3-3）抢占角地。守方通常选择外挡并连扳走厚外势，入侵方则在角上做活。结果是入侵方拿到约 10 余目角空，守方获得面向边腹的厚实外势。",
            demoSGF: "(;GM[1]FF[4]SZ[19]KM[7.5]PB[黑方]PW[白方];B[pd];W[qc];B[qd];W[pc];B[oc];W[ob];B[nc];W[nb];B[mc])",
            demoStartMove: 5
        ),
        AcademyLesson(
            id: "joseki-knight-approach",
            category: .joseki,
            title: "星位小飞挂 · 单关守角 / 尖顶",
            subtitle: "最基础的角部攻防",
            content: "对方占星位后，己方在（3-6）或（6-3）位置「小飞挂角」施压。守方若想稳健护角，可一间跳「单关守角」；若想强硬反击，可走二路「尖顶」或「外靠」，也可采用「一间低夹」展开战斗。",
            demoSGF: "(;GM[1]FF[4]SZ[19]KM[7.5]PB[黑方]PW[白方];B[pd];W[nc];B[pf])",
            demoStartMove: 3
        ),
        AcademyLesson(
            id: "joseki-komoku-shimari",
            category: .joseki,
            title: "小目无忧角（小飞守角）",
            subtitle: "固若金汤的守角棋形",
            content: "先占三四「小目」，再以小飞补一手守角，称为「无忧角」。这个角部非常坚固，对手几乎没有直接入侵点三三的手段，常用来确立稳健的实地基础。",
            demoSGF: "(;GM[1]FF[4]SZ[19]KM[7.5]PB[黑方]PW[白方];B[qd];W[dd];B[od])",
            demoStartMove: 3
        ),
        AcademyLesson(
            id: "joseki-sanrensei",
            category: .joseki,
            title: "三连星布局（宇宙流）",
            subtitle: "武宫正树的宏大模样构思",
            content: "黑棋连占同一边两角星位与边星（例如 R16、R10、R4），形成声势浩大的三连星，旨在借边路厚势向中腹发展成大模样，非常适合喜欢大局观与中腹对攻的棋手。",
            demoSGF: "(;GM[1]FF[4]SZ[19]KM[7.5]PB[黑方]PW[白方];B[pd];W[dd];B[pp];W[dp];B[pj])",
            demoStartMove: 5
        ),
        AcademyLesson(
            id: "joseki-double-wing",
            category: .joseki,
            title: "星位双飞燕",
            subtitle: "两侧夹逼星位的强力布局",
            content: "白棋在黑星位两侧同时走小飞挂（如 N17 与 R14），形成「双飞燕」阵势，压迫角上孤子。黑棋通常点入三三抢占角空，或跨出强硬分断反击。",
            demoSGF: "(;GM[1]FF[4]SZ[19]KM[7.5]PB[黑方]PW[白方];B[pd];W[nc];B[dd];W[qf];B[qc];W[qd];B[pc];W[rc])",
            demoStartMove: 4
        ),
        AcademyLesson(
            id: "joseki-komoku-totui",
            category: .joseki,
            title: "小目小飞挂 · 托退定式",
            subtitle: "和平安定的边角分寸",
            content: "白小飞挂小目后，黑在白子下方二路/三路托，白扳后黑退（或压），双方各得角空与边路发展，是最常见也最稳健的小目基础定式。",
            demoSGF: "(;GM[1]FF[4]SZ[19]KM[7.5]PB[黑方]PW[白方];B[qd];W[oc];B[pe];W[od];B[qe])",
            demoStartMove: 5
        ),
        AcademyLesson(
            id: "joseki-chinese-fuseki",
            category: .joseki,
            title: "中国流布局",
            subtitle: "兼具边空与攻击的经典阵型",
            content: "一角星位、一角小目，中间在边路四线或三线落子呼应（如 R16、R10/Q9、Q4），称为中国流。它既能快速围出右侧大空，又能随时对打入之敌展开猛烈攻势。",
            demoSGF: "(;GM[1]FF[4]SZ[19]KM[7.5]PB[黑方]PW[白方];B[pd];W[dd];B[qp];W[dp];B[qj])",
            demoStartMove: 5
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
            content: "棋盘下方进度条支持拖动回溯、← / → 方向键单步复盘、▶ 自动演播（1x / 2x 倍速），上方同步显示整盘胜率曲线。在任意历史手数点击「从此步续下」即可接管局面继续对弈；「历史对局」会自动保存每一盘棋，也支持导入/导出 SGF 棋谱。"
        )
    ]
}
