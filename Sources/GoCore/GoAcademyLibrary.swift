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
        AcademyLesson(
            id: "classic-1933-tengen-note",
            category: .classics,
            title: "1933 新布局传奇 · 三三 · 星 · 天元",
            subtitle: "吴清源五段 vs 本因坊秀哉名人",
            content: "年仅 19 岁的吴清源在面对传统日本围棋泰斗本因坊秀哉时，大胆在第一手即占据三三、第三手星位、第五手天元，以“重视速度与中央立体配合”的新布局观念正式拉开现代围棋的序幕。",
            classicGameID: "1933-go-honinbo-tengen"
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
            id: "rule-connect-cut",
            category: .rules,
            title: "连接与分断：虎口、尖顶、扳断",
            subtitle: "棋形的筋与形",
            content: "1.「虎口」：三子围出一口空点，对手跳入即被吃（禁入前要看清气数），连接最稳固。\n2.「尖」与「飞」：斜线小步连接叫小尖，速度较快的是小飞，但要注意可能被对手「跨断」或「挖断」。\n3.「断吃」：对方两个断点未补时，果断扭断往往能分而食之。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5];B[dd];W[ed];B[dc];W[ee];B[cd];W[df];B[cf];W[de];B[ce];W[ec];B[eb];W[fc];B[fb];W[fd])",
            demoStartMove: 6
        ),
        AcademyLesson(
            id: "rule-endgame-yose",
            category: .rules,
            title: "官子技巧与先手后手",
            subtitle: "收官阶段挽回或锁定胜局",
            content: "进入收官阶段（大场与死活已定），要优先抢占「双先官子」（谁先走到都是先手得目），再走「单先手官子」（己方先走后手方必须应，否则损失巨大），最后依次走最大目数的后手官子（常见如边路二路扳粘、一路立、小飞拐）。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5];B[ee];W[ge];B[cc];W[gg];B[cf];W[cg];B[df];W[dg];B[ef];W[fg];B[bg];W[bh];B[ch];W[dh];B[bf];W[bi])",
            demoStartMove: 11
        ),
        AcademyLesson(
            id: "rule-ko-fighting",
            category: .rules,
            title: "劫争艺术与找劫材",
            subtitle: "打赢关键劫争的核心技巧",
            content: "发生打劫时，被提一方不能立刻回提，必须先在别处制造威胁（即「找劫材」）。\n好劫材往往藏在对方大龙的急所、角部二路潜伏的扳/打吃或高目拆边的分断点；当对方不得不应劫时，自己便可回提劫争，通过转换或赢劫取胜。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5];B[cc];W[eb];B[db];W[ed];B[dd];W[fc];B[ec];W[dc];B[gg];W[hg];B[ec];W[cg];B[df];W[dc])",
            demoStartMove: 8
        ),
        AcademyLesson(
            id: "joseki-kobayashi-mini",
            category: .joseki,
            title: "小林流与迷你中国流",
            subtitle: "高效率现代布局骨架",
            content: "1.「小林流」：黑棋以星位+对角小目（或同向小目）配合边路三路拆二，兼顾实地与中腹厚势，常见于高段对抗。\n2.「迷你中国流」：将中国流的边星缩近一格，守空更紧密且便于攻击挂角白棋，可点下方演示直达小林流范型。",
            classicGameID: "study-19x19-kobayashi"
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
            category: .rules,
            title: "对杀与紧气：外气、公气与有眼杀无眼",
            subtitle: "中盘攻防胜负的关键计算",
            content: "两块无眼棋子对杀时：\n1. 先紧对方的「外气」（只有对方有而自己没有的气），切忌过早填自己的气或公气。\n2. 若一方做出一只真眼而另一方无眼（「有眼杀无眼」），有眼方所有公气都归有眼方所有，气数往往压倒性胜出。\n3. 遇到「大眼」对「小眼」（如曲四、刀把五），内气分别为 5 气与 8 气，大眼能反杀小眼。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[对杀紧气演示：先封锁并收紧对手外气，保持己方外气充裕。];B[dc];W[dd];B[ec];W[ed];B[fc];W[fd];B[db];W[de];B[cc];W[ce];B[eb];W[fe];B[gb])",
            demoStartMove: 10
        ),
        AcademyLesson(
            id: "joseki-star-low-pincer",
            category: .joseki,
            title: "星位小飞挂一间低夹定式",
            subtitle: "点三三转换与上边定型",
            content: "星位小飞挂角后被对手一间低夹，现代常见简明应对是直接「点三三」取角：\n1. 挂角方点入三三实惠取角，外侧被夹一子顺势作废或伺机借用。\n2. 夹击方外面立起筑成厚壁并拆向边路。\n3. 若已有配合棋谱想深入了解，也可前往「经典名局」查阅 9 路手筋谱与 19 路名局。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[星位一间低夹点三三简明定型，兼顾实地与厚势。];B[pd];W[nc];B[mc];W[qc];B[qd];W[pc];B[od];W[pb];B[pe];W[qb];B[oe];W[kc];B[qf])",
            demoStartMove: 6
        ),
        AcademyLesson(
            id: "rule-handicap-komi",
            category: .rules,
            title: "让子棋策略与贴目规则",
            subtitle: "不同棋力对抗的平衡法则",
            content: "1.「分先贴目」：棋力相当时黑先走，因先手优势需贴给白方 7.5 目（中国数子法黑需 185 子才胜）。\n2.「让子棋」：棋力相差时黑方在星位预先摆 2–9 子、白方先行且仅贴 0.5 目（和棋白胜）。黑棋应以补强断点、大场拆边为主，不与白棋在局部无理纠缠。",
            classicGameID: "study-19x19-handicap4-defense"
        ),
        AcademyLesson(
            id: "joseki-tsuke-nobashi",
            category: .joseki,
            title: "小目挂角外靠长出定型",
            subtitle: "借外靠筑势与定型取舍",
            content: "面对对手在星位/小目旁的高挂或大飞挂时，贴身「外靠」后随相手扳而「长出」是常见的力战定型：\n1. 外靠方重点在于压缩对手根基并向中腹或边路构筑外势。\n2. 挂角方则利用扳与打吃借势先手安顿边角，可按右侧按钮直达新布局或定式演示。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[高挂外靠定型示范];B[qd];W[oc];B[pf];W[pe];B[qe];W[of];B[qf];W[kc])",
            demoStartMove: 4
        ),
        AcademyLesson(
            id: "rule-sabaki-eyes",
            category: .rules,
            title: "大龙治孤与腾挪整形",
            subtitle: "孤棋先做眼，再谈脱身反击",
            content: "己方大龙深入敌阵陷入包围（孤棋）时：\n1. 「先谋眼形，后图出头」：靠、尖、虎口等先手整形手筋，往往能在几手之内定出两只眼位，或者逼迫对手补棋而借势逃出。\n2. 「弃子整形」：外侧一两子被吃并不可怕，只要换得中央厚实、顺利连回或先手做活即是成功的「腾挪」。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[治孤做眼示范：通过靠压与虎口先手整形，迅速做出两只真眼];B[cc];W[dd];B[dc];W[ed];B[ec];W[fc];B[fd];W[gd];B[fe];W[ge];B[ee];W[fb];B[eb];W[gc];B[db])",
            demoStartMove: 10
        ),
        AcademyLesson(
            id: "rule-eye-shapes",
            category: .rules,
            title: "常见死活基本眼形速查",
            subtitle: "直三、曲三、丁四、刀把五口诀",
            content: "死活计算的高效秘诀就是熟记基本死活形（敌之要点即我之要点）：\n1.「直三」「曲三」：只有3目眼位，先下在正中者赢（「中间一点即死/活」）。\n2.「方四」：2×2四目空腔（除角部特殊曲四外）通常为净死。\n3.「丁四（笠帽四）」「刀把五」「梅花五」：均存在唯一一点真眼分离要点，先抢占交界中心点即可杀棋或做活。",
            classicGameID: "study-9x9-opening-capture"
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
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[小目挂角与简明守角/托退定型];B[qd];W[oc];B[pe];W[od];B[qe];W[kc];B[cd];W[ed];B[dc];W[dd];B[ec];W[fc])",
            demoStartMove: 6
        ),
        AcademyLesson(
            id: "rule-thickness-strategy",
            category: .rules,
            title: "厚势不围空与急所防守",
            subtitle: "攻防兼备的中盘核心思想",
            content: "围棋格言「厚势不围空，莫压厚势」：\n1. 当己方在中腹或边上筑起无断点厚壁时，不要急着缩回墙脚围小空，而是利用厚势去逼攻对手孤棋或向远方大场拆边扩张。\n2. 相反，若己方有未安定薄棋（「孤棋」），必须先补强「形之急所」，切勿贪吃边角小利导致大龙被分断。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[厚壁形成后应主动压迫或占取大场扩张];B[dc];W[fc];B[dd];W[fd];B[de];W[gc];B[fe])",
            demoStartMove: 7
        ),
        AcademyLesson(
            id: "joseki-high-approach-tsuke",
            category: .joseki,
            title: "小目一间高挂上托退定式",
            subtitle: "外势筑壁与角地取舍平衡",
            content: "白方一间高挂小目时，黑方常见的积极应法是「上托」（贴靠挂角子外侧）随后根据对手扳而「退」回守角：\n1. 黑方保住扎实角空并留有边路发展空间。\n2. 白方外侧连成完整墙壁辐射中腹，双方各得其所，是最常用的平衡定式之一。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[小目高挂上托退基础定型];B[qd];W[oc];B[pe];W[od];B[oe];W[nd];B[qe];W[kc])",
            demoStartMove: 6
        ),
        AcademyLesson(
            id: "rule-eye-kill-shapes",
            category: .rules,
            title: "死活聚杀秘诀：直三·曲三·花五",
            subtitle: "点中即死与「先手留后眼」实战判断",
            content: "实战中判断边角大块生死，往往不用从头算到底，记住常见「五形杀棋口诀」即可秒判：\n1.「直三」「曲三」「丁四」：内部三目或丁字形四目只有一个「中心交叉点」可同时隔断两眼，黑先点中即死，白先占中则两眼活。\n2.「刀把五」「梅花五」：内部五目也仅有一个关键中点（花心/刀把节），抢到中点即可将对方分割成无法连成两眼的死形！",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[角部「曲三」聚杀实战要点：黑 1 点入 (1,0) 中点，白即便提子也只剩假眼。]AB[da][db][dc][cd][bd][ad]AW[ab][ac][bc][cc][cb][ca];B[ba];W[aa];B[bb])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "joseki-modern-balance",
            category: .joseki,
            title: "布局大局观：金角银边草肚皮",
            subtitle: "先捞角地与经营外势的速度节奏",
            content: "围棋布局前 20 手最重要的是「效率」与「方向」：\n1.「金角银边草肚皮」：在角上只用 1~2 颗子借助两条边墙就能围出扎实目数，边上需要 3~4 颗子，中腹四面漏风往往只宜利用厚势牵制。\n2. 拆边常说「立二拆三、立三拆四」：两子立墙向外拆三路空间既安稳又有张力，避免重复落子导致效率低下。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[19路现代布局均衡示范：先占角部大场，再根据厚薄方向拆边扩张。];B[pd];W[dd];B[pq];W[dp];B[qo];W[oc];B[pf];W[kc];B[cf];W[fc])",
            demoStartMove: 6
        ),
        AcademyLesson(
            id: "rule-tesuji-clamp-wedge",
            category: .rules,
            title: "实战手筋：二路夹与贴断紧气",
            subtitle: "敌之要点即我之要点，分断联络一举吃通",
            content: "边线攻防中最常出现的分断与联络手段就是「二路夹」与「贴断」：\n1. 当对手在二路企图一路渡过时，简单挡在一路往往会被对手从二路反接回家；\n2. 抢占二路要点夹入（如第 39、40 题），往往能先手把弱子压成单官气，随后再在边线截杀，事半功倍。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[二路夹断演示：黑 1 抢占二路 (3,1) 夹击，白被逼入一路 (2,0) 后黑 3 阻断全吃。]AB[ba][ab][bc][cc][dc][ec]AW[bb][cb][eb][fb][fc][fa];B[db];W[ca];B[da])",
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
            id: "rule-seki",
            category: .rules,
            title: "双活（Seki）：互不能杀的平衡",
            subtitle: "OGS 基础必修：公气与双活点目",
            content: "当黑白双方棋块彼此包围、共用最后几口「公气」，且任何一方先去紧对方的气都会立刻变成自撞送吃时，这种双方都无法吃掉对方的局面就叫做「双活（Seki）」。\n实战要点：\n1. 双活棋块在终局点目时均算作活棋（不需要再落子，也不会被提走）。\n2. 中国规则按子空皆地计算，双活区域的公气双方各得一半（或点目时不填公气）；因此切忌在双活时盲目紧气送死。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[双活（Seki）经典棋形：黑 1 封住外气后，角上黑三子与白棋块共用 (1,1) 与 (2,0) 两口公气，谁先紧气谁就被反吃，因此双方均活。]AB[aa][ab][ba][bd][cd][dd][ed][ec][eb][ea]AW[ac][bc][cc][cb][dc][db][da];B[ad])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "rule-false-eye",
            category: .rules,
            title: "真眼与假眼识别",
            subtitle: "为什么看起来有两只眼还是被杀了？",
            content: "初学者最容易吃亏的是把「假眼」当成真眼：\n1. 真眼要求眼位四周的四个正交点被己方棋子占满的同时，至少 3 个斜角（边上占 2 个、角上占 1 个）也是己方棋子或安全控制。\n2. 如果眼位斜角被对方占领且没有补棋手段，那么构成眼位的己方棋块其实分成互不相连的几块，一旦气紧就会被对手打吃「破眼」。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[假眼破眼演示：白虽在角上看似有眼，但斜角 (1,1) 与 (2,1) 均被黑占，黑 1 扑入 (0,0) 直接破眼提子。]AB[bb][cb][da][db][dc][dd][de][df][cf][bf][af]AW[ba][ca][ab][ac][bc][cc][cd][ce][be][ae][ad];B[aa];W[ba];B[ca])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "rule-connect-and-die",
            category: .rules,
            title: "接不归（Connect-and-Die）",
            subtitle: "看似能连回家，一接反而整块被提",
            content: "「接不归」是围棋中最常用的战术手筋之一：对手棋块处于打吃或撞气状态，虽然表面上有一个断点可以粘连，但如果粘上去，整块棋反而只有 1 口气被我方立刻全部提光。\n判断口诀：先看自己扑入/打吃后对方有几口气；若对手粘接后整体依然只剩 1 口气，就是典型的接不归。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[0.5]C[接不归演示：黑 1 在 (3,0) 打吃，白 2 若在 (2,1) 粘接则会连同五子只剩一口气，被黑 3 一举提光。]AB[aa][ab][ac][bc][cc][dd][ed][ec][eb][ea]AW[ba][bb][ca][db];B[da];W[cb];B[dc])",
            demoStartMove: 0
        ),
        AcademyLesson(
            id: "joseki-9x9-opening",
            category: .joseki,
            title: "9 路小棋盘开局与攻防",
            subtitle: "参考 OGS 9×9 Opening Explorer 实战要点",
            content: "在 9 路快棋中，全局空间只有 81 个交叉点，几乎没有纯粹的「大场」，每一步都直接关系接触战与边角平衡：\n1. 第 1 手最常见于天元（E5）或三四/四四（D5、E4、D4），天元兼顾四方战斗与征子引征，最为积极。\n2. 后手方（白棋）通常在肩冲或小飞应手后迅速占领边角实地，避免被黑棋在中央形成厚势一举压缩。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]C[9 路标准现代开局示范：黑占天元 E5 控制全局，白 D5 贴身针锋相对。];B[ee];W[de];B[df];W[ce];B[dg];W[cf];B[fd];W[ge])",
            demoStartMove: 4
        ),
        AcademyLesson(
            id: "joseki-star-high-pincer",
            category: .joseki,
            title: "星位小飞挂 · 二间高夹定式",
            subtitle: "OGS 定式辞典经典高频变化",
            content: "面对对手星位小飞挂时，二间高夹兼具向中腹取势与压迫挂角白子的双重效果：\n1. 白棋最简明的应对是反点三三或跳出中腹分头治孤；\n2. 黑棋挡在边路获取扎实厚势后，可随时配合拆边或攻逼周边弱棋，节奏明快，适合喜欢主动战斗的棋友。",
            demoSGF: "(;GM[1]FF[4]CA[UTF-8]SZ[19]KM[7.5]C[星位小飞挂二间高夹：黑 3 高夹在 (11,3) 位置，白常见点三三或出头。];B[pd];W[qf];B[nd];W[qc];B[qd];W[pc];B[od];W[rc];B[rd];W[rb])",
            demoStartMove: 4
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
}
