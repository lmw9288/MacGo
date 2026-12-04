import Foundation

public struct PuzzleWrongBranch: Equatable, Sendable {
    public let wrongMove: BoardPoint
    public let label: String
    /// Alternating moves starting with Black's wrong move: [wrongMove, W1, ...] or just refutation moves starting with White `[W1, ...]`.
    /// Note: `refutationMoves` stores only the opponent/continuation moves AFTER `wrongMove` has been played.
    public let refutationMoves: [BoardPoint]
    public let explanation: String

    public init(
        wrongMove: BoardPoint,
        label: String,
        refutationMoves: [BoardPoint],
        explanation: String
    ) {
        self.wrongMove = wrongMove
        self.label = label
        self.refutationMoves = refutationMoves
        self.explanation = explanation
    }
}

public struct TsumegoPuzzle: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let difficulty: String
    public let goal: String
    public let hint: String
    public let blackStones: [BoardPoint]
    public let whiteStones: [BoardPoint]
    /// Alternating moves required to pass the puzzle starting with Black: [B1, W1, B2, ...]
    public let solutionMoves: [BoardPoint]
    /// Optional continuation moves played after `solutionMoves` during full demonstration to show the final capture/outcome.
    public let followupMoves: [BoardPoint]
    /// 1-to-1 Chinese explanation for every move in `solutionMoves + followupMoves`.
    public let stepExplanations: [String]
    /// Clear summary explaining why the winning move achieves the goal.
    public let whySolutionWorks: String
    /// Summary explaining why nearby alternative moves fail.
    public let whyOthersFail: String
    /// Concrete common wrong moves and their board refutations.
    public let wrongBranches: [PuzzleWrongBranch]

    public var fullDemoMoves: [BoardPoint] {
        solutionMoves + followupMoves
    }

    public var readableHint: String { Self.formatReadableCoordinates(hint) }
    public var readableWhySolutionWorks: String { Self.formatReadableCoordinates(whySolutionWorks) }
    public var readableWhyOthersFail: String { Self.formatReadableCoordinates(whyOthersFail) }
    public var readableStepExplanations: [String] {
        stepExplanations.map { Self.formatReadableCoordinates($0) }
    }
    public var readableWrongBranches: [PuzzleWrongBranch] {
        wrongBranches.map { branch in
            PuzzleWrongBranch(
                wrongMove: branch.wrongMove,
                label: Self.formatReadableCoordinates(branch.label),
                refutationMoves: branch.refutationMoves,
                explanation: Self.formatReadableCoordinates(branch.explanation)
            )
        }
    }

    /// Replaces internal `(x,y)` indices (or `A7(0,2)` pairs) with board GTP coordinates such as `A7` so text matches the board grid.
    public static func formatReadableCoordinates(_ text: String, boardSize: Int = 9) -> String {
        guard !text.isEmpty else { return text }
        let pattern = #"([A-HJ-T]\d{1,2}\s*)?\(\s*([0-9]{1,2})\s*,\s*([0-9]{1,2})\s*\)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return text }
        let ns = text as NSString
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
        guard !matches.isEmpty else { return text }

        let result = NSMutableString(string: text)
        for match in matches.reversed() {
            guard match.numberOfRanges >= 4 else { continue }
            let xStr = ns.substring(with: match.range(at: 2))
            let yStr = ns.substring(with: match.range(at: 3))
            guard let x = Int(xStr), let y = Int(yStr),
                  x >= 0, x < boardSize, y >= 0, y < boardSize else { continue }
            let gtp = BoardPoint(x: x, y: y).toGTP(boardSize: boardSize)
            result.replaceCharacters(in: match.range, with: gtp)
        }
        return String(result)
    }

    public init(
        id: String,
        title: String,
        difficulty: String,
        goal: String,
        hint: String,
        blackStones: [BoardPoint],
        whiteStones: [BoardPoint],
        solutionMoves: [BoardPoint],
        followupMoves: [BoardPoint] = [],
        stepExplanations: [String] = [],
        whySolutionWorks: String = "",
        whyOthersFail: String = "",
        wrongBranches: [PuzzleWrongBranch] = []
    ) {
        self.id = id
        self.title = title
        self.difficulty = difficulty
        self.goal = goal
        self.hint = hint
        self.blackStones = blackStones
        self.whiteStones = whiteStones
        self.solutionMoves = solutionMoves
        self.followupMoves = followupMoves
        self.stepExplanations = stepExplanations
        self.whySolutionWorks = whySolutionWorks
        self.whyOthersFail = whyOthersFail
        self.wrongBranches = wrongBranches
    }

    public func initialGame() -> GoGame {
        var game = GoGame(boardSize: .small, komi: 7.5)
        var board = GoBoard(size: 9)
        for p in blackStones {
            board.placeSetupStone(at: p, color: .black)
        }
        for p in whiteStones {
            board.placeSetupStone(at: p, color: .white)
        }
        game.loadSetupBoard(board, nextTurn: .black)
        return game
    }
}

public enum TsumegoLibrary {
    public static let all: [TsumegoPuzzle] = [
        TsumegoPuzzle(
            id: "tsumego-1-capture-corner",
            title: "第 1 题 · 角部紧气吃子",
            difficulty: "入门",
            goal: "黑先吃白",
            hint: "白角只剩最后两口气，关键是封住边路大口而不是从内侧叫吃。",
            blackStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 1, y: 3)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1)
            ],
            solutionMoves: [BoardPoint(x: 0, y: 2)],
            followupMoves: [],
            stepExplanations: [
                "黑 1 抢先扳在边线一路，直接封死白角沿左边冲出的通道；此时白角仅剩 B3 一口内气，已无法延气。"
            ],
            whySolutionWorks: "白角原本只剩边路 A7(0,2) 与内侧 B7(1,2) 两口气。黑下在 (0,2) 堵住边路出口后，白棋即使再补 (1,2) 也会因四周早已被黑子围死而气数为零（禁入自杀），直接净死。",
            whyOthersFail: "若黑棋错从右侧 B7(1,2) 叫吃，白棋就能立刻向下长出在 (0,2) 逃出角部并获得多口气。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 1, y: 2),
                    label: "若从右侧叫吃 (1,2)",
                    refutationMoves: [BoardPoint(x: 0, y: 2)],
                    explanation: "黑若错下在 (1,2)，白棋立刻长在 (0,2) 突出重围，白块从 1 气瞬间增至 2 气以上并沿边路逃生。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-2-double-atari",
            title: "第 2 题 · 双打吃",
            difficulty: "入门",
            goal: "黑先吃子",
            hint: "找一个同时让左右两块白棋都只剩 1 口气的交叉点。",
            blackStones: [
                BoardPoint(x: 2, y: 2), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 3, y: 4), BoardPoint(x: 1, y: 3)
            ],
            whiteStones: [
                BoardPoint(x: 2, y: 3), BoardPoint(x: 4, y: 3),
                BoardPoint(x: 3, y: 1)
            ],
            solutionMoves: [BoardPoint(x: 3, y: 3)],
            followupMoves: [BoardPoint(x: 2, y: 4), BoardPoint(x: 5, y: 3)],
            stepExplanations: [
                "黑 1 切入两子中间双打吃：左白 (2,3) 仅剩下方 1 气，右白 (4,3) 仅剩右侧 1 气！",
                "白 2 被迫向左下方长出逃跑左子。",
                "黑 3 顺势紧死右侧白棋的最后一口气，将右子打死（若白保右则黑左吃）。"
            ],
            whySolutionWorks: "(3,3) 正好是左右两块单子白棋共同的虎口断点。一子落下同时把两块白棋逼入「只剩 1 口气」的状态，白棋一手只能救一边，必被黑吃掉另一边。",
            whyOthersFail: "若黑棋只从外侧单打左边 (2,4) 或右边 (5,3)，白棋只需往中间 (3,3) 一粘就把两子连成一个大整体，两气以上安然逃脱。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 2, y: 4),
                    label: "若只打吃左子 (2,4)",
                    refutationMoves: [BoardPoint(x: 3, y: 3)],
                    explanation: "黑若只在 (2,4) 单打吃左白，白棋立刻在 (3,3) 连回三子变成厚实整体，黑棋一无所获。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-3-snapback",
            title: "第 3 题 · 并紧双块吃白",
            difficulty: "入门",
            goal: "黑先吃白",
            hint: "寻找两块白棋共用的最后一口气眼，一击同时提光！",
            blackStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 1, y: 3),
                BoardPoint(x: 0, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 1, y: 1),
                BoardPoint(x: 1, y: 2)
            ],
            solutionMoves: [BoardPoint(x: 0, y: 1)],
            followupMoves: [],
            stepExplanations: [
                "黑 1 投入边线 (0,1)，既接通左下黑壁，又同时提死角上 1 个白子和中间 2 个白子。"
            ],
            whySolutionWorks: "上方白一子与右侧白二子被黑墙团团封锁，两者共同依赖 (0,1) 这最后一口气；同时黑 (1,0) 自身也只剩 (2,0) 一口气！黑抢占 (0,1) 直接将三颗白子同时提净，一举解除自身危机。",
            whyOthersFail: "注意黑墙右侧的 (1,0) 仅剩 (2,0) 最后一口气！若黑棋走错去下外围如 (0,3)，白棋只要立刻在 (2,0) 叫吃并提掉黑 (1,0)，整个白块瞬间脱险反杀。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 0, y: 3),
                    label: "若随手退在外侧 (0,3)",
                    refutationMoves: [BoardPoint(x: 2, y: 0)],
                    explanation: "黑若错失 (0,1) 先手提子而改走 (0,3)，白棋立即扑打在 (2,0) 提吃黑棋仅剩一气的 (1,0)！角边白棋瞬间打通外围全部活出。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-4-net",
            title: "第 4 题 · 枷吃（门吃）",
            difficulty: "入门",
            goal: "黑先吃白",
            hint: "不直接贴身打吃，从上方虚罩一子成「门」字型把白棋关住。",
            blackStones: [
                BoardPoint(x: 2, y: 3), BoardPoint(x: 4, y: 3),
                BoardPoint(x: 3, y: 5)
            ],
            whiteStones: [
                BoardPoint(x: 3, y: 3), BoardPoint(x: 3, y: 4)
            ],
            solutionMoves: [BoardPoint(x: 3, y: 2)],
            followupMoves: [BoardPoint(x: 2, y: 2), BoardPoint(x: 1, y: 2)],
            stepExplanations: [
                "黑 1 凌空虚罩在正上方 (3,2)，形成铜墙铁壁般的「门吃（枷吃）」形状！",
                "白 2 若强行向左冲出斜切 (2,2)，寻找逃生口……",
                "黑 3 只需稳稳向左侧扳压封锁 (1,2)，白棋依然被困在黑子包围圈内气尽被吃！"
            ],
            whySolutionWorks: "白棋原本靠正上方一口通道往外逃生，黑棋不随手贴身打吃，而是在远一格的 (3,2) 下出「枷（门吃）」，不管白棋从左侧 (2,2) 还是右侧 (4,2) 冲断，黑棋都能从容贴身挡住后将其装进袋子。",
            whyOthersFail: "如果黑棋急于从左边 (2,2) 或右边 (4,2) 贴住打吃，白棋就能直接冲到正上方 (3,2) 并大摇大摆地向外逃出生天。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 2, y: 2),
                    label: "若随手冲下 (2,2)",
                    refutationMoves: [BoardPoint(x: 3, y: 2)],
                    explanation: "黑若直接下在 (2,2)，白棋立刻长在正上方 (3,2) 突出重围，白龙气数充足彻底逃生。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-5-make-two-eyes",
            title: "第 5 题 · 点眼做活（直三）",
            difficulty: "入门",
            goal: "黑先做活",
            hint: "黑棋内部恰好是一排三目空（直三），核心口诀：「直三要点在中间」。",
            blackStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 0, y: 1),
                BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 3, y: 1), BoardPoint(x: 4, y: 1),
                BoardPoint(x: 4, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 3, y: 2),
                BoardPoint(x: 4, y: 2), BoardPoint(x: 5, y: 1),
                BoardPoint(x: 5, y: 0)
            ],
            solutionMoves: [BoardPoint(x: 2, y: 0)],
            followupMoves: [],
            stepExplanations: [
                "黑 1 抢占直三正中点 (2,0)，把原先相连的三目空一分为二：左眼 (1,0) 和右眼 (3,0)，白棋永远无法同时填满两只真眼！"
            ],
            whySolutionWorks: "围棋中两只互不相连的真眼即可保证大龙绝对安全。三目一字空（直三）只有抢先占领中心点 (2,0)，才能把左右两格 (1,0) 和 (3,0) 隔离成两只独立真眼（白下左黑可提、白下右黑亦可防）。",
            whyOthersFail: "若黑棋错下在一侧的 (1,0) 或 (3,0)，白棋只需占住中腹要点 (2,0)，黑棋内部就只剩一口独眼而全军覆没。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 1, y: 0),
                    label: "若错下在一侧 (1,0)",
                    refutationMoves: [BoardPoint(x: 2, y: 0)],
                    explanation: "黑若自填 (1,0)，白棋立即点入正中 (2,0)！此时黑棋内部仅剩 (3,0) 一口唯一气眼，白棋再补 (3,0) 就能全歼黑龙。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-6-kill-three",
            title: "第 6 题 · 破眼杀棋（直三点杀）",
            difficulty: "进阶",
            goal: "黑先杀白",
            hint: "敌之要点即我之要点：白棋要是走正中就活，黑棋先抢占正中就死！",
            blackStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 3, y: 2),
                BoardPoint(x: 4, y: 2), BoardPoint(x: 5, y: 1),
                BoardPoint(x: 5, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 0, y: 1),
                BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 3, y: 1), BoardPoint(x: 4, y: 1),
                BoardPoint(x: 4, y: 0)
            ],
            solutionMoves: [BoardPoint(x: 2, y: 0)],
            followupMoves: [BoardPoint(x: 1, y: 0), BoardPoint(x: 3, y: 0)],
            stepExplanations: [
                "黑 1 点入白棋直三中心 (2,0)，彻底剥夺白棋把空间分成两只真眼的机会。",
                "白 2 即便试图从左侧 (1,0) 叫吃并提掉黑 1……",
                "此时已到黑方手数，黑 3 只要先手再扑在 (3,0)（或等白提后再点回 (2,0) 聚杀），白棋总空间终究不足做出两眼，全块必死！"
            ],
            whySolutionWorks: "围棋「敌之要点即我之要点」：白棋做活唯一点在 (2,0)，黑棋抢先占住此处后，无论白棋从 (1,0) 还是 (3,0) 试图挣扎提吃黑子，白棋整块最终都会收缩成只剩 1 个内部真眼。",
            whyOthersFail: "若黑棋点在偏左的 (1,0) 或偏右的 (3,0)，等于帮白棋缩小眼位边界，白棋在正中 (2,0) 叫吃提子后便轻松活出。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 1, y: 0),
                    label: "若点在偏左 (1,0)",
                    refutationMoves: [BoardPoint(x: 2, y: 0)],
                    explanation: "黑若点在 (1,0)，白棋立刻在 (2,0) 打吃黑 1，白方不仅提子且顺势坐拥 (3,0) 真眼加左侧空间，两眼活棋！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-7-connect-under",
            title: "第 7 题 · 一路渡过联络",
            difficulty: "进阶",
            goal: "黑先联络",
            hint: "上方二路已被白子挡住，只能利用一路空隙偷偷「渡过」。",
            blackStones: [
                BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 4, y: 1), BoardPoint(x: 5, y: 1)
            ],
            whiteStones: [
                BoardPoint(x: 3, y: 1), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 2)
            ],
            solutionMoves: [BoardPoint(x: 3, y: 0)],
            followupMoves: [],
            stepExplanations: [
                "黑 1 从一路正下方 (3,0) 稳稳托过并紧盯白棋 (3,1) 断点：因为黑棋左右皆有二路友军接应（见合渡过），白棋已无法从一路扳断。"
            ],
            whySolutionWorks: "(3,0) 处于左右两块黑棋正下方「飞/尖渡过」的交汇点。黑占据 (3,0) 后直接威胁 (2,0) 和 (4,0) 两个一路连回接口，白棋顶住左边黑连右边、挡住右边黑连左边，两块黑棋必定联络成功并反包白子。",
            whyOthersFail: "若黑棋试图从左边 (2,0) 或右边 (4,0) 爬过，白棋就能抢先阻渡在中间关键点 (3,0)，彻底切断黑棋上下左右联络。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 2, y: 0),
                    label: "若错下左侧 (2,0)",
                    refutationMoves: [BoardPoint(x: 3, y: 0)],
                    explanation: "黑若先走左侧 (2,0)，白棋立刻从上方长出在一路 (3,0) 强行挡住，两块黑棋彻底被分断成孤棋！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-8-throw-in-false-eye",
            title: "第 8 题 · 扑破假眼",
            difficulty: "进阶",
            goal: "黑先破眼",
            hint: "白角看似有一只角眼 (0,0)，但在角点直接「扑」或吃掉，能将它彻底破坏。",
            blackStones: [
                BoardPoint(x: 2, y: 0), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 1, y: 2), BoardPoint(x: 0, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 1, y: 1),
                BoardPoint(x: 0, y: 1)
            ],
            solutionMoves: [BoardPoint(x: 0, y: 0)],
            followupMoves: [],
            stepExplanations: [
                "黑 1 直接点杀角点 (0,0)！白棋四面全被黑墙封死，落子同时归零三颗白棋的最后一口气并全数提光。"
            ],
            whySolutionWorks: "白棋外气已被黑墙紧完，角点 (0,0) 是白三子的最后一口气（同时是唯一的眼位）。棋规允许吃子时不计自杀，因此黑落子 (0,0) 立即将整块白角提清。",
            whyOthersFail: "若黑棋先退到外侧无关紧要的位置（如 (3,0)），白棋有机会趁机在 (2,2) 挤断黑棋竹节连接形，在外围制造劫材或反扑借用。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 3, y: 0),
                    label: "若随手退在外围 (3,0)",
                    refutationMoves: [BoardPoint(x: 2, y: 2)],
                    explanation: "若黑不立刻在 (0,0) 提吃净尽，白棋可趁机楔入 (2,2) 冲击黑壁薄弱接口，制造不必要的外部纠缠。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-9-connect-and-die",
            title: "第 9 题 · 扑与接不归",
            difficulty: "进阶",
            goal: "黑先吃白（三手）",
            hint: "先主动送死一子在 (1,0) 叫吃，迫使白棋在角底提子自紧一口气！",
            blackStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 1), BoardPoint(x: 3, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1),
                BoardPoint(x: 2, y: 1), BoardPoint(x: 2, y: 0)
            ],
            solutionMoves: [
                BoardPoint(x: 1, y: 0),
                BoardPoint(x: 0, y: 0),
                BoardPoint(x: 1, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1（扑）：黑棋主动投入白方嘴里的 (1,0)，把整块白棋打成只剩 (0,0) 一口气！",
                "白 2 被迫在角底 (0,0) 粘接或保气……（此时四颗白子合体却也只有 (1,0) 这 1 口气了！）。",
                "黑 3（接不归回吃）：因为刚才不是单个白子的劫争，黑棋直接在 (1,0)（若是白提黑1后的回提点）反吃整块 5 颗白子！"
            ],
            whySolutionWorks: "这就是经典的「接不归（倒扑）」手筋！关键在于白棋原本有 (1,0) 和 (0,0) 两口相连的内气，黑先在 (1,0)「扑」入一子，白棋只要敢提吃或连在 (0,0)，整条大龙依然只剩刚刚被空出来的 (1,0) 一口气；并且白提吃时已有相连友子，不构成打劫，黑棋立刻回提全歼！",
            whyOthersFail: "若黑棋误先下在角底 (0,0)，因为 (0,0) 四邻全是白子且白棋还有 (1,0) 气，黑在 (0,0) 属于禁入自杀；而若黑退在外侧 (0,3)，白棋直接占领 (1,0) 即成两眼活棋！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 0, y: 3),
                    label: "若误退外围 (0,3)",
                    refutationMoves: [BoardPoint(x: 1, y: 0)],
                    explanation: "黑若未在 (1,0) 扑杀而走外侧 (0,3)，白棋立刻在 (1,0) 一接，白角内部同时拥有 (0,0) 与连成两眼空间，完全做活！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-10-wedge",
            title: "第 10 题 · 挖吃分断",
            difficulty: "进阶",
            goal: "黑先吃子",
            hint: "直接挤入白棋象步连接的腰眼处 (3,2)，既断开白棋又能抓吃一侧。",
            blackStones: [
                BoardPoint(x: 2, y: 1), BoardPoint(x: 4, y: 1),
                BoardPoint(x: 2, y: 3), BoardPoint(x: 4, y: 3)
            ],
            whiteStones: [
                BoardPoint(x: 2, y: 2), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 3, y: 1)
            ],
            solutionMoves: [BoardPoint(x: 3, y: 2)],
            followupMoves: [BoardPoint(x: 3, y: 0), BoardPoint(x: 3, y: 3)],
            stepExplanations: [
                "黑 1 强硬「挖」在 (3,2) 咽喉处！上方白子 (3,1) 只剩 (3,0) 一口气（叫吃），同时左右 (2,2)/(4,2) 也被彻底切开。",
                "白 2 只好拼命向顶部 (3,0) 长气逃跑，此时左右两只白子均受黑子威胁。",
                "黑 3 可借虎口下方 (3,3) 连回左右黑块并彻底做厚自身，锁定攻杀优势！"
            ],
            whySolutionWorks: "对方呈虎口/小尖形状且两边有黑子夹击时，中间交叉点 (3,2) 就是唯一能同时实现「打吃白头 (3,1)」和「切断三白子联络」的挖吃急所。",
            whyOthersFail: "若黑棋先在 (3,3) 温和连回己方，白棋只要补在 (3,2) 就把三颗白子完美连成一片铁壁。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 3, y: 3),
                    label: "若只求稳妥先连 (3,3)",
                    refutationMoves: [BoardPoint(x: 3, y: 2)],
                    explanation: "黑若缓手接在 (3,3)，白棋顺势粘在 (3,2) 就彻底补断，三颗白子联络如铁。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-11-clamp-eye",
            title: "第 11 题 · 一路点杀",
            difficulty: "进阶",
            goal: "黑先杀白",
            hint: "观察角内空闲的 (1,0) 与 (2,0) 两目，点在谁能让另一边变成假眼？",
            blackStones: [
                BoardPoint(x: 4, y: 0), BoardPoint(x: 4, y: 1),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 1, y: 2), BoardPoint(x: 0, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 3, y: 0), BoardPoint(x: 3, y: 1),
                BoardPoint(x: 2, y: 1), BoardPoint(x: 0, y: 1)
            ],
            solutionMoves: [BoardPoint(x: 1, y: 0)],
            followupMoves: [BoardPoint(x: 2, y: 0), BoardPoint(x: 0, y: 0)],
            stepExplanations: [
                "黑 1 点在边线 (1,0)，直接切断左角白 (0,1) 与大块白棋的连系，使 (0,1) 陷入 1 口气危险！",
                "白 2 若强行在 (2,0) 叫吃黑 1……",
                "黑 3 直接抢占角底 (0,0) 提吃白一子 (0,1)！角部彻底被破，白棋大块沦为仅剩 1 眼（或死棋）。"
            ],
            whySolutionWorks: "白棋角上有 (0,1) 单子和右边大块分立两边，若黑不下在 (1,0) 点杀，白在 (1,0) 一团就能做出两眼；黑先点在 (1,0) 后，白左子 (0,1) 孤立无援，不论白补 (2,0) 还是 (0,0)，都只能做成一口独眼。",
            whyOthersFail: "若黑先占 (2,0)，白棋只要下在 (1,0) 提/挡，角底 (0,0) 与 (1,1) 之间就形成两只分立真眼。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 2, y: 0),
                    label: "若错点右侧 (2,0)",
                    refutationMoves: [BoardPoint(x: 1, y: 0)],
                    explanation: "黑若点 (2,0)，白在 (1,0) 顺势连回左子并紧邻空眼 (0,0) 与 (1,1)，两眼瞬间成活！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-12-tiger-mouth-kill",
            title: "第 12 题 · 扑破双活",
            difficulty: "入门",
            goal: "黑先紧气",
            hint: "白棋角上两子在 (1,0) 与 (0,1) 有眼位雏形，抢占上方要害点紧死。",
            blackStones: [
                BoardPoint(x: 2, y: 0), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 0, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 1, y: 1)
            ],
            solutionMoves: [BoardPoint(x: 1, y: 0)],
            followupMoves: [BoardPoint(x: 0, y: 3), BoardPoint(x: 0, y: 1)],
            stepExplanations: [
                "黑 1 抢先在一路 (1,0) 断吃，角上 (0,0) 与内部 (1,1) 两块白棋瞬间只剩唯一的公共气 (0,1)，且白棋无法自填 (0,1)（否则全块零气自杀）！",
                "白 2 既无法在角内延气，只能被迫脱先或在外围 (0,3) 试应手。",
                "黑 3 随时落子 (0,1) 即可将角内两颗白子一并提净！"
            ],
            whySolutionWorks: "白棋原本依赖 (1,0) 与 (0,1) 两个连接点作做眼空间。黑下 (1,0) 后，(0,0) 与 (1,1) 均只剩 (0,1) 一口气——白棋若自己下 (0,1) 属于禁手自杀，只得任由黑棋提吃。",
            whyOthersFail: "若黑棋缓下外围如 (0,3)，白棋抢先在 (1,0) 连回成三子，就能多出内部变化并尝试继续向外冲击。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 0, y: 3),
                    label: "若随手走外围 (0,3)",
                    refutationMoves: [BoardPoint(x: 1, y: 0)],
                    explanation: "黑若在外围脱先，白棋立刻在 (1,0) 抱团连成一整块，彻底消除了被黑棋分断双叫吃的弱点。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-13-corner-hane",
            title: "第 13 题 · 角部尖死",
            difficulty: "进阶",
            goal: "黑先杀白",
            hint: "利用角部二路一路的狭小空间，点在正中让白棋缩成一团死棋。",
            blackStones: [
                BoardPoint(x: 3, y: 0), BoardPoint(x: 3, y: 1),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 0, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 2, y: 0), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 1, y: 1), BoardPoint(x: 0, y: 1)
            ],
            solutionMoves: [BoardPoint(x: 1, y: 0)],
            followupMoves: [],
            stepExplanations: [
                "黑 1 稳稳点进二目角空的右半侧 (1,0)，使白棋四子被紧成仅剩 (0,0) 一口气的死团！"
            ],
            whySolutionWorks: "白角被黑外墙全部包围，内部仅存 (0,0) 和 (1,0) 两点空间（直二）。黑抢占 (1,0) 后，白四子立刻只剩 (0,0) 最后一口气；白若敢下 (0,0) 自填最后一口气即违法自杀，而黑棋下一手可直接提清。",
            whyOthersFail: "若黑棋先投入角底 (0,0)，白棋只要粘住 (1,0) 就能一口提吃黑子！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 0, y: 0),
                    label: "若抢投角底 (0,0)",
                    refutationMoves: [BoardPoint(x: 1, y: 0)],
                    explanation: "黑若先扑进角底 (0,0)，白棋在 (1,0) 轻松提吃黑 1，白棋瞬间活出两眼空！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-14-squeeze-atari",
            title: "第 14 题 · 边线倒打吃",
            difficulty: "入门",
            goal: "黑先吃白",
            hint: "白棋只剩最后两口气且紧靠边线，找准直接把白棋往黑墙壁撞的叫吃点。",
            blackStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 1, y: 1),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 1)
            ],
            whiteStones: [
                BoardPoint(x: 2, y: 1), BoardPoint(x: 3, y: 1), BoardPoint(x: 3, y: 0)
            ],
            solutionMoves: [BoardPoint(x: 2, y: 0)],
            followupMoves: [BoardPoint(x: 4, y: 0), BoardPoint(x: 5, y: 0)],
            stepExplanations: [
                "黑 1 在 (2,0) 贴靠己方 (1,0) 叫吃！白棋三子被往右侧死胡同挤压，只剩 (4,0) 最后一口气。",
                "白 2 即便在一路 (4,0) 长出延气，外侧仍立刻被黑壁和边线挡住，只剩 (5,0) 一口气！",
                "黑 3 顺手在 (5,0) 关门补最后一气，将四颗白子一网打尽全部提净！"
            ],
            whySolutionWorks: "白棋三子只剩左侧 (2,0) 与右侧 (4,0) 两口气。黑选 (2,0) 叫吃借靠左侧己方 (1,0) 墙壁把白往更窄的右方压迫，白无论怎么逃都跳不出“只有 1 口气”的滚打包收陷阱。",
            whyOthersFail: "若黑棋脱先走外围（如 (1,3)），白棋一旦从一路 (4,0) 长出逃生，就会向外多延出气来并冲破包围。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 1, y: 3),
                    label: "若外围脱先走 (1,3)",
                    refutationMoves: [BoardPoint(x: 4, y: 0)],
                    explanation: "黑若没在 (2,0) 及时叫吃，白棋立刻从右侧 (4,0) 一路长出逃跑，气数立刻变宽并威胁反扑！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-15-make-eyes-big-four",
            title: "第 15 题 · 曲四做活",
            difficulty: "进阶",
            goal: "黑先做活",
            hint: "边角空间恰好四目连成弯折状，点在中央转折处立刻做出两只真眼。",
            blackStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 1, y: 0),
                BoardPoint(x: 2, y: 0), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 1, y: 2), BoardPoint(x: 0, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 3, y: 0), BoardPoint(x: 3, y: 1),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 2, y: 3), BoardPoint(x: 1, y: 3), BoardPoint(x: 0, y: 3)
            ],
            solutionMoves: [BoardPoint(x: 1, y: 1)],
            followupMoves: [],
            stepExplanations: [
                "黑 1 稳稳补在拐点 (1,1)，将原本相连的四目弯角彻底分成左眼 (0,1) 和下/外侧……等，把 (0,1) 与 (0,2) 前黑壁隔出一只角眼，并保留另一只真眼位（或看成 2 个互不相连眼腔），黑棋彻底做活！"
            ],
            whySolutionWorks: "(1,1) 正好是角内空域的连接枢纽。黑占 (1,1) 后把左侧 (0,1) 单独围成一只真眼，同时连接好上边和下边黑子确保没有断点。",
            whyOthersFail: "如果黑棋随便走在了左侧 (0,1)，白棋立刻点入关键节点 (1,1)，黑棋立刻变成只剩一口眼位的大死块。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 0, y: 1),
                    label: "若错填 (0,1)",
                    refutationMoves: [BoardPoint(x: 1, y: 1)],
                    explanation: "黑若下在 (0,1) 阻塞角点，白棋直接走 (1,1) 破眼，黑棋因断点和空间不足而被杀。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-16-bulky-five",
            title: "第 16 题 · 梅花五点杀",
            difficulty: "进阶",
            goal: "黑先杀白",
            hint: "白棋内部呈梅花五眼位（中腹十字五空），找准最中心急所一举破眼。",
            blackStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 1, y: 1), BoardPoint(x: 1, y: 2),
                BoardPoint(x: 1, y: 3), BoardPoint(x: 2, y: 3), BoardPoint(x: 2, y: 4),
                BoardPoint(x: 3, y: 4), BoardPoint(x: 4, y: 4), BoardPoint(x: 5, y: 4),
                BoardPoint(x: 6, y: 4), BoardPoint(x: 6, y: 3), BoardPoint(x: 7, y: 3),
                BoardPoint(x: 7, y: 2), BoardPoint(x: 7, y: 1), BoardPoint(x: 7, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 2, y: 0), BoardPoint(x: 3, y: 0), BoardPoint(x: 5, y: 0), BoardPoint(x: 6, y: 0),
                BoardPoint(x: 2, y: 1), BoardPoint(x: 6, y: 1),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 3, y: 2), BoardPoint(x: 5, y: 2), BoardPoint(x: 6, y: 2),
                BoardPoint(x: 3, y: 3), BoardPoint(x: 4, y: 3), BoardPoint(x: 5, y: 3)
            ],
            solutionMoves: [BoardPoint(x: 4, y: 1)],
            followupMoves: [BoardPoint(x: 4, y: 0), BoardPoint(x: 3, y: 1)],
            stepExplanations: [
                "黑 1 点入「梅花五」的正中心 (4,1)，瞬间摧毁白棋分割两眼的核心交界点！",
                "白 2 试图从上方 (4,0) 叫吃并分割出左右两只小眼……",
                "黑 3 只要再顺势扑在左翼 (3,1) 连结成曲二死形（哪怕最终被提光也只留一团单眼），白大龙终究只剩 1 眼，净死！"
            ],
            whySolutionWorks: "围棋经典死活形「梅花五」（1 个中心连接 4 个翼点）是先下中腹中心者赢：黑点中 (4,1) 后，把原本一圈相连的大空彻底卡在咽喉，白棋最多只能靠提掉黑子换回 4 目「方四/花四」独眼。",
            whyOthersFail: "若黑棋点在四周翼点如 (4,0) 或 (3,1)，白棋立刻自己占领正中心 (4,1)，四面八方瞬间隔成至少两只独立真眼，活棋无疑！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 4, y: 0),
                    label: "若误点上方翼点 (4,0)",
                    refutationMoves: [BoardPoint(x: 4, y: 1)],
                    explanation: "黑若下在偏角 (4,0)，白棋反手一子站稳正中心 (4,1) 叫吃黑 1，白棋四周围满独立真眼直接活棋！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-17-sword-handle-five",
            title: "第 17 题 · 角部刀把五杀棋",
            difficulty: "进阶",
            goal: "黑先杀白",
            hint: "白角五空呈刀把状，先点掉连接角落单眼与内腔的关键交界点 (1,0)。",
            blackStones: [
                BoardPoint(x: 4, y: 0), BoardPoint(x: 3, y: 1), BoardPoint(x: 3, y: 2),
                BoardPoint(x: 2, y: 3), BoardPoint(x: 1, y: 3), BoardPoint(x: 0, y: 3)
            ],
            whiteStones: [
                BoardPoint(x: 3, y: 0), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 0, y: 2)
            ],
            solutionMoves: [BoardPoint(x: 1, y: 0)],
            followupMoves: [BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1)],
            stepExplanations: [
                "黑 1 点在「刀把五」唯一致命交汇点 (1,0)，直接阻止白棋将最左一路单格与右边空域隔成两眼！",
                "白 2 试图在左侧 (0,1) 撑出眼位……",
                "黑 3 跟进补在 (1,1)，让白即便以后提掉黑棋两子也只能还原成一个没有两眼的「曲三/聚二」死形。"
            ],
            whySolutionWorks: "刀把五的死活精髓就是 (1,0) 这个把柄枢纽：如果白棋走到 (1,0)，左边立刻独立出一只眼 (0,0)，右边还有宽敞眼位做活；黑棋抢先点杀 (1,0) 并配合 (1,1) 连紧，白角必成单眼死棋。",
            whyOthersFail: "若黑棋点在正中下方 (1,1) 或角底 (0,0)，白棋只要抢先下出 (1,0) 立下分隔，就立刻做活！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 1, y: 1),
                    label: "若错点下方 (1,1)",
                    refutationMoves: [BoardPoint(x: 1, y: 0)],
                    explanation: "黑若下在 (1,1)，白棋立刻在 (1,0) 叫吃兼分割眼位：右侧 (2,0) 是一只眼，左侧 (0,0)+(0,1) 又是一只眼，白棋直接做活！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-18-cut-and-capture",
            title: "第 18 题 · 分断吃三子连环",
            difficulty: "进阶",
            goal: "黑先吃白三子",
            hint: "切记先切断联络再收气！直接从外侧叫吃会让白棋借左子连回逃生。",
            blackStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 2, y: 0), BoardPoint(x: 4, y: 0),
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 4, y: 1),
                BoardPoint(x: 2, y: 3), BoardPoint(x: 3, y: 3), BoardPoint(x: 4, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 2), BoardPoint(x: 3, y: 2)
            ],
            solutionMoves: [
                BoardPoint(x: 2, y: 1),
                BoardPoint(x: 3, y: 1),
                BoardPoint(x: 3, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 坚定断在 (2,1)！一举隔断左侧白一子 (1,1) 与中间两白子的联络，同时把白二子打成仅剩 1 口气 (3,1)。",
                "白 2 唯一的出路只剩下向上长出 (3,1)……",
                "黑 3 最后关门打吃在顶路 (3,0)，白三子气数为零全部提光！"
            ],
            whySolutionWorks: "关键在于分辨「先断后收」的先后手次序：黑 1 下 (2,1) 时自己早已背靠 (2,0) 友军安全无比，既断死白联络又先手叫吃白二子；白棋被迫走 (3,1) 延出一口边路死气后，正好撞进黑 3 (3,0) 的关门大口。",
            whyOthersFail: "若黑棋弄反次序，先走右侧的 (3,1) 打吃，白棋立刻在 (2,1) 粘住并连回 (1,1) 这只外围救援，顺势从左路逃出！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 3, y: 1),
                    label: "若误先打右侧 (3,1)",
                    refutationMoves: [BoardPoint(x: 2, y: 1)],
                    explanation: "黑若先走 (3,1)，白棋立刻在 (2,1) 连回左边的 (1,1) 白子，瞬间从左侧 (0,1) 逃出生天，黑棋打吃全部落空！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-19-double-atari-corner",
            title: "第 19 题 · 角部切断双叫吃",
            difficulty: "入门",
            goal: "黑先全歼角白",
            hint: "直接挤断两块白棋在 (1,1)，白棋若在角点联络会因自身没气而成为禁入点。",
            blackStones: [
                BoardPoint(x: 3, y: 0), BoardPoint(x: 3, y: 1),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 0, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 0),
                BoardPoint(x: 2, y: 0), BoardPoint(x: 2, y: 1)
            ],
            solutionMoves: [BoardPoint(x: 1, y: 1)],
            followupMoves: [],
            stepExplanations: [
                "黑 1 一手「挤断」在 (1,1)，把白棋一劈为二：左白 (0,1) 只剩 (0,0) 一口气，右白三子也只剩 (0,0) 一口气；白在 (0,0) 自杀禁入，双双毙命！"
            ],
            whySolutionWorks: "黑棋下 (1,1) 连接己方下墙同时把两块白棋全部逼入「仅剩 (0,0) 1 口气」；最致命的是如果白棋下 (0,0) 连起两块白子，整块大白也恰好零口气（自杀规则禁止落子），黑下轮随意提哪块都行。",
            whyOthersFail: "若黑棋先贪心直接下在角底 (0,0)，会因提吃不了谁且自身只有 (0,0) 没气而直接违法（或若外气有别处则让白先接回 (1,1) 活棋）。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 4, y: 2),
                    label: "若忽略角内缓走外侧 (4,2)",
                    refutationMoves: [BoardPoint(x: 1, y: 1)],
                    explanation: "黑若未在 (1,1) 挤断，白棋自己粘回 (1,1) 后整块连成铁板一块，还坐拥 (0,0) 眼位。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-20-net-squeeze-side",
            title: "第 20 题 · 二路封锁滚打吃四子",
            difficulty: "进阶",
            goal: "黑先吃白四子",
            hint: "白棋左侧有二路逃路！先在 (1,1) 稳稳挡住退路，再追吃右下死角。",
            blackStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 1, y: 0), BoardPoint(x: 2, y: 0), BoardPoint(x: 3, y: 0),
                BoardPoint(x: 4, y: 1), BoardPoint(x: 4, y: 2), BoardPoint(x: 3, y: 3),
                BoardPoint(x: 1, y: 2), BoardPoint(x: 1, y: 3), BoardPoint(x: 2, y: 4), BoardPoint(x: 3, y: 4)
            ],
            whiteStones: [
                BoardPoint(x: 2, y: 1), BoardPoint(x: 3, y: 1), BoardPoint(x: 3, y: 2)
            ],
            solutionMoves: [
                BoardPoint(x: 1, y: 1),
                BoardPoint(x: 2, y: 2),
                BoardPoint(x: 2, y: 3)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 抢占左侧咽喉 (1,1) 封住白棋去路，把白三子打成仅剩下方 (2,2) 一口气！",
                "白 2 只得向下逃往 (2,2)，但黑棋下方的口袋早已备好……",
                "黑 3 最后收紧 (2,3) 的最后一口气，将四颗白子一网打尽！"
            ],
            whySolutionWorks: "面对两口气的孤棋，追杀的第一原则是「往己方厚实死角赶，绝不让对方往开阔边路跑」。黑先封死左路 (1,1) 后，白棋下逃 (2,2) 纯粹是撞墙送死，最终只剩 1 气被吃。",
            whyOthersFail: "若黑棋先从下方 (2,2) 打吃，白棋只要往左路 (1,1) 逃出就能长出多口气并沿左边一路扬长而去！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 2, y: 2),
                    label: "若错从下方打吃 (2,2)",
                    refutationMoves: [BoardPoint(x: 1, y: 1)],
                    explanation: "黑若从下面打吃，白棋立刻向左逸出在 (1,1)，再接向空旷左方 (0,1)，全军逃脱！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-21-tiger-mouth-seal",
            title: "第 21 题 · 中腹封锁紧气杀",
            difficulty: "进阶",
            goal: "黑先擒获白龙",
            hint: "白三子下方有冲出通道，先封锁下方虎口 (3,4)，再追杀右侧死胡同。",
            blackStones: [
                BoardPoint(x: 2, y: 3), BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 5, y: 2), BoardPoint(x: 6, y: 2), BoardPoint(x: 7, y: 3),
                BoardPoint(x: 6, y: 4), BoardPoint(x: 5, y: 4), BoardPoint(x: 4, y: 5),
                BoardPoint(x: 2, y: 4), BoardPoint(x: 2, y: 5)
            ],
            whiteStones: [
                BoardPoint(x: 3, y: 3), BoardPoint(x: 4, y: 3), BoardPoint(x: 4, y: 4)
            ],
            solutionMoves: [
                BoardPoint(x: 3, y: 4),
                BoardPoint(x: 5, y: 3),
                BoardPoint(x: 6, y: 3)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 稳稳卡在下方出路 (3,4) 接通左侧友子，白三子瞬间只剩右侧 (5,3) 一口气！",
                "白 2 只好向右钻进死胡同 (5,3) 延一口气……",
                "黑 3 顺势堵住最右方口子 (6,3)，四颗白子气数为零全部提光！"
            ],
            whySolutionWorks: "这是「封锁去路再追杀」的经典演练：左侧下方是宽广天地（有 (3,5)->(3,6) 大路），右侧却是黑铁壁环伺的 1 气死巷，因此先关大门 (3,4) 就决定了白棋全灭的命运。",
            whyOthersFail: "如果黑先去塞右侧 (5,3)，白棋立刻从下方 (3,4) 冲出到中腹天地，逃生成功。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 5, y: 3),
                    label: "若错封右侧死巷 (5,3)",
                    refutationMoves: [BoardPoint(x: 3, y: 4)],
                    explanation: "黑若塞在右侧 (5,3)，白棋立刻向下冲破虎口占据 (3,4)，顺势与 (3,5) 连出大空间逃生！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-22-t-four-nakade",
            title: "第 22 题 · 笠帽四（丁四）点杀",
            difficulty: "入门",
            goal: "黑先杀白",
            hint: "白棋边路形成“丁”字形四目空腔（笠帽四），点在正中三叉路口 (2,0) 即可破眼。",
            blackStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 0, y: 3), BoardPoint(x: 1, y: 3),
                BoardPoint(x: 2, y: 3), BoardPoint(x: 3, y: 3), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 5, y: 1), BoardPoint(x: 5, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1),
                BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2), BoardPoint(x: 3, y: 2),
                BoardPoint(x: 3, y: 1), BoardPoint(x: 4, y: 1), BoardPoint(x: 4, y: 0)
            ],
            solutionMoves: [BoardPoint(x: 2, y: 0)],
            followupMoves: [BoardPoint(x: 1, y: 0), BoardPoint(x: 2, y: 1)],
            stepExplanations: [
                "黑 1 点入「丁四」三岔口中心 (2,0)，把白棋四个空点的交叉枢纽直接卡死。",
                "白 2 即便尝试向左下 (1,0) 叫吃，黑只需再长在 (2,1) 连成曲三/直三……",
                "白棋今后即便提光黑子也只剩不可分立两眼的「直三/曲三」独眼死形！"
            ],
            whySolutionWorks: "丁四（像一顶笠帽）的 4 个空点共享同一个中心枢纽 (2,0)。谁先占领这个中心点谁就控住了 3 个分支方向：白占则 3 个角瞬间分裂成三只互不连接的眼（必活）；黑占则三岔路口塌陷，白棋永远凑不出两只眼。",
            whyOthersFail: "若黑点在旁边任一个角如 (1,0)、(3,0) 或 (2,1)，白棋立刻回占中腹枢纽 (2,0) 即两眼成活！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 2, y: 1),
                    label: "若错点下方底座 (2,1)",
                    refutationMoves: [BoardPoint(x: 2, y: 0)],
                    explanation: "黑若错点底角 (2,1)，白棋抢先站在中枢纽带 (2,0)！左空 (1,0) 与右空 (3,0) 瞬间分裂成两只真眼，白棋大活！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-23-side-block-capture",
            title: "第 23 题 · 边线封逃全吃四子",
            difficulty: "进阶",
            goal: "黑先吃白四子",
            hint: "白棋左侧二路仍有通道！务必先立起拦断去路 (1,1)，再紧追至死角。",
            blackStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 1, y: 0), BoardPoint(x: 2, y: 0), BoardPoint(x: 3, y: 1),
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 3), BoardPoint(x: 2, y: 3), BoardPoint(x: 3, y: 3),
                BoardPoint(x: 4, y: 1), BoardPoint(x: 4, y: 3), BoardPoint(x: 5, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2), BoardPoint(x: 2, y: 1)
            ],
            solutionMoves: [
                BoardPoint(x: 1, y: 1),
                BoardPoint(x: 3, y: 2),
                BoardPoint(x: 4, y: 2)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 在左侧 (1,1) 连同上壁挡断白棋唯一的逃生通道，把白棋打吃成 1 气！",
                "白 2 唯一的动作只有向右钻入 (3,2) 挣扎延出 1 口气……",
                "黑 3 紧跟一步填死最后一口气 (4,2)，白棋四子悉数被提！"
            ],
            whySolutionWorks: "左侧 (0,1) 外面是一路大空（多气逃区），右侧 (4,2) 却早已有三面黑子围成的口袋陷阱。先打阻断白往左跑，白只剩向右进袋一途。",
            whyOthersFail: "若黑反方向打吃在 (3,2)，白棋轻松向左侧 (1,1) 突围出头，借 (0,1) 连出大龙！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 3, y: 2),
                    label: "若错从右侧 (3,2) 打吃",
                    refutationMoves: [BoardPoint(x: 1, y: 1)],
                    explanation: "黑若打错方向下在 (3,2)，白棋立刻长在 (1,1) 再通往 (0,1) 边路空域，黑棋扑空！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-24-corner-clamp-capture",
            title: "第 24 题 · 角部断吃连环追杀",
            difficulty: "进阶",
            goal: "黑先全歼角白",
            hint: "若直接从上路打吃会被白棋连接；先断在二二要点 (2,1)，再步步紧逼角底！",
            blackStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 1), BoardPoint(x: 3, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 0)
            ],
            solutionMoves: [
                BoardPoint(x: 2, y: 1),
                BoardPoint(x: 1, y: 0),
                BoardPoint(x: 0, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 下出断打在 (2,1)，既连牢黑外围又叫吃白角单子 (2,0)！",
                "白 2 被迫在一路 (1,0) 把两侧白子连成一个整体，却导致整条大白只剩角底最后一口气 (0,0)！",
                "黑 3 扑入角底 (0,0)，一举全歼整块四子白棋！"
            ],
            whySolutionWorks: "利用边角空间狭小的特点，黑 1 先从内部 (2,1) 切开，逼迫白棋不得不在仅 1 路的位置自行「撞气连回」，正好把整块白棋挤到最后只剩 (0,0) 一口气而被收光。",
            whyOthersFail: "若黑棋弄错顺序，先随手投入一路的 (1,0) 叫吃，因为白二子外围还有 (2,1) 口气，白棋只要往角落 (0,0) 提吃黑 1 就立刻稳住两眼空间活棋！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 1, y: 0),
                    label: "若错先扑入 (1,0)",
                    refutationMoves: [BoardPoint(x: 0, y: 0)],
                    explanation: "黑若误先扑在 (1,0)，白棋直接在 (0,0) 提吃黑 1，白棋外侧还保有 (2,1) 气眼，反做两眼活棋！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-25-bent-three-kill",
            title: "第 25 题 · 边路曲三点杀",
            difficulty: "入门",
            goal: "黑先杀白",
            hint: "白棋内部只围出三目曲尺空（曲三），直接点在弯折中心点 (2,0) 即可破眼！",
            blackStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 0, y: 3), BoardPoint(x: 1, y: 3),
                BoardPoint(x: 2, y: 3), BoardPoint(x: 3, y: 3), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 4, y: 1), BoardPoint(x: 4, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1),
                BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2), BoardPoint(x: 3, y: 2),
                BoardPoint(x: 3, y: 1), BoardPoint(x: 3, y: 0)
            ],
            solutionMoves: [BoardPoint(x: 2, y: 0)],
            followupMoves: [BoardPoint(x: 1, y: 0), BoardPoint(x: 2, y: 1)],
            stepExplanations: [
                "黑 1 点在「曲三」弯折正中间的中心点 (2,0)，把三目曲尺空直接击穿！",
                "白 2 即便叫吃试图提掉黑子 (1,0)……",
                "黑 3 只要再顺势补回或点杀内腔，白即便将来全提黑子也只余一口独立死眼。"
            ],
            whySolutionWorks: "「曲三」（三个L形相连的空点）与「直三」完全同构：因为中间点 (2,0) 同时邻接左边 (1,0) 与下面 (2,1) 两处，黑点中它，剩余两格互不连通且无法同时扩大成两眼，白棋必死。",
            whyOthersFail: "若黑错点在两翼 (1,0) 或 (2,1)，白棋立刻补正中间 (2,0)，其余两目立即各自变成一只真眼而活棋。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 1, y: 0),
                    label: "若点在左翼 (1,0)",
                    refutationMoves: [BoardPoint(x: 2, y: 0)],
                    explanation: "黑若下在 (1,0)，白在 (2,0) 顺势一补兼叫吃，马上稳稳形成两只分立真眼活棋！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-26-mutual-atari-capture",
            title: "第 26 题 · 紧气对杀解危提子",
            difficulty: "入门",
            goal: "黑先救子并吃白",
            hint: "双方棋筋都仅剩最后一口气，冷静找到共享气眼 (3,3) 一口提通！",
            blackStones: [
                BoardPoint(x: 2, y: 2), BoardPoint(x: 2, y: 3),
                BoardPoint(x: 3, y: 1), BoardPoint(x: 4, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 1, y: 2), BoardPoint(x: 1, y: 3),
                BoardPoint(x: 2, y: 1), BoardPoint(x: 3, y: 2),
                BoardPoint(x: 1, y: 4), BoardPoint(x: 2, y: 4), BoardPoint(x: 3, y: 4)
            ],
            solutionMoves: [BoardPoint(x: 3, y: 3)],
            followupMoves: [],
            stepExplanations: [
                "黑 1 精准落子在 (3,3)！不仅瞬间帮险象环生的左边黑二子延出大把气，同时反提掉只剩 1 气的白方棋筋 (3,2)！"
            ],
            whySolutionWorks: "当己方棋子处于叫吃状态（仅剩 1 口气）且找不到普通长出大口时，第一反应就是扫视周围围住自己的敌人棋块——谁也只剩最后一口气，提掉那颗「棋筋」就能瞬间起死回生！",
            whyOthersFail: "若黑棋无视自身危机而走在外侧如 (4,3)，白棋只需下在 (3,3) 就能直接提掉黑方两颗核心子！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 4, y: 3),
                    label: "若缓手走在外围 (4,3)",
                    refutationMoves: [BoardPoint(x: 3, y: 3)],
                    explanation: "黑若缓了一步下在 (4,3)，白棋立刻下进 (3,3) 提死黑棋二子，自己彻底连成一片！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-27-center-squeeze-three",
            title: "第 27 题 · 中腹滚打包收三手",
            difficulty: "进阶",
            goal: "黑先吃白四子",
            hint: "白棋下方尚有出路！先顶住虎口封锁去路 (3,5)，再向右侧死角连续收气吃净。",
            blackStones: [
                BoardPoint(x: 2, y: 3), BoardPoint(x: 2, y: 4),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 5, y: 2), BoardPoint(x: 6, y: 3),
                BoardPoint(x: 5, y: 4), BoardPoint(x: 4, y: 5), BoardPoint(x: 2, y: 5)
            ],
            whiteStones: [
                BoardPoint(x: 3, y: 3), BoardPoint(x: 3, y: 4), BoardPoint(x: 4, y: 4)
            ],
            solutionMoves: [
                BoardPoint(x: 3, y: 5),
                BoardPoint(x: 4, y: 3),
                BoardPoint(x: 5, y: 3)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 稳步堵在下方出逃口 (3,5)，将白棋三条退路彻底焊死，同时打吃成 1 气！",
                "白 2 只得钻入右上方孤口袋 (4,3) 苟延一口气……",
                "黑 3 紧跟一口填死 (5,3) 收完最后一气，全部四颗白子落袋为安！"
            ],
            whySolutionWorks: "追杀中腹逃子时「堵其必经之路，赶往己壁之内」。黑先占 (3,5) 直接连接两侧黑子封口，使白棋向 (4,3) 伸腿正好自投罗网。",
            whyOthersFail: "若黑反过来先打右侧 (4,3)，白棋只要往开阔下方 (3,5) 一冲就顺利突破黑阵外围！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 4, y: 3),
                    label: "若错从右侧 (4,3) 叫吃",
                    refutationMoves: [BoardPoint(x: 3, y: 5)],
                    explanation: "黑若打错方向下在 (4,3)，白棋正中下怀，直接向下大跨步冲出 (3,5)，逃往左下广阔地带！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-28-straight-three-edge",
            title: "第 28 题 · 边路直三点杀要点",
            difficulty: "入门",
            goal: "黑先杀白",
            hint: "白棋一路三空呈一字排开（直三），抢先点在正中间 (2,0) 即可令白棋死棋。",
            blackStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 2), BoardPoint(x: 5, y: 1), BoardPoint(x: 5, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1),
                BoardPoint(x: 2, y: 1), BoardPoint(x: 3, y: 1), BoardPoint(x: 4, y: 1), BoardPoint(x: 4, y: 0)
            ],
            solutionMoves: [BoardPoint(x: 2, y: 0)],
            followupMoves: [BoardPoint(x: 1, y: 0), BoardPoint(x: 3, y: 0)],
            stepExplanations: [
                "黑 1 点入「直三」中心位置 (2,0)，让白棋无法将其一分为二做出两眼。",
                "白 2 即便勉强从左 (1,0) 扑吃……",
                "黑 3 继续紧塞右边 (3,0)，白块最终终将被收缩成只余单眼或零气死棋。"
            ],
            whySolutionWorks: "边路直三中心 (2,0) 是一切做眼变化的总机关。黑棋先手占住 (2,0) 就保证该局部白棋最多只有 1 个不可分隔的独眼，彻底断绝生存希望。",
            whyOthersFail: "若黑棋先走边侧 (1,0) 或 (3,0)，白棋只要回补中心 (2,0) 提吃，就立刻坐稳两只真眼活棋！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 1, y: 0),
                    label: "若错点边位 (1,0)",
                    refutationMoves: [BoardPoint(x: 2, y: 0)],
                    explanation: "黑若下在偏边 (1,0)，白棋瞬间占领正中 (2,0) 提掉黑 1 并围成两只独立大眼做活！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-29-edge-make-two-eyes",
            title: "第 29 题 · 角部直三一子做活",
            difficulty: "入门",
            goal: "黑先做活",
            hint: "黑棋角部只有一路三目空间，唯有立刻补在中心 (1,0) 将三目一分为二方能两眼做活。",
            blackStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 3, y: 1), BoardPoint(x: 3, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 1), BoardPoint(x: 4, y: 0)
            ],
            solutionMoves: [BoardPoint(x: 1, y: 0)],
            followupMoves: [],
            stepExplanations: [
                "黑 1 站稳三空中心点 (1,0)，在角内瞬间划分出左眼 (0,0) 与右眼 (2,0) 两只完全独立的真眼，永立不败之地！"
            ],
            whySolutionWorks: "黑棋在角上只有一路的 3 格空隙 (0,0)、(1,0)、(2,0)，只要落子正中 (1,0)，左右各自保留 1 口白方永远填不进去（填即自杀）的独立真眼，成功净活！",
            whyOthersFail: "若黑随手自填偏角如 (0,0) 或 (2,0)，不仅白白浪费了 1 只眼位，还会引来白棋立刻点杀中心 (1,0) 导致团灭！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 0, y: 0),
                    label: "若错填角底 (0,0)",
                    refutationMoves: [BoardPoint(x: 1, y: 0)],
                    explanation: "黑若自己先填住角点 (0,0)，等于帮白棋紧了眼，白棋立刻点进中心 (1,0) 叫吃，黑棋只剩 (2,0) 单气，全军覆没！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-30-final-cut-capture",
            title: "第 30 题 · 综合收官断吃五子",
            difficulty: "进阶",
            goal: "黑先全吃白五子",
            hint: "综合运用断逃与收气技巧：先在 (1,3) 封死白棋左下出路，再一路追吃顶部死角！",
            blackStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 4, y: 2), BoardPoint(x: 3, y: 3), BoardPoint(x: 2, y: 4),
                BoardPoint(x: 1, y: 4), BoardPoint(x: 0, y: 4), BoardPoint(x: 2, y: 0),
                BoardPoint(x: 4, y: 0), BoardPoint(x: 4, y: 1)
            ],
            whiteStones: [
                BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2), BoardPoint(x: 2, y: 3), BoardPoint(x: 3, y: 2)
            ],
            solutionMoves: [
                BoardPoint(x: 1, y: 3),
                BoardPoint(x: 3, y: 1),
                BoardPoint(x: 3, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 截断在左下方出口 (1,3)，将白四子逼至只剩上方一条死胡同 (3,1) 1 口气！",
                "白 2 无奈只能往正上方 (3,1) 挣扎延出 1 口气……",
                "黑 3 在顶部一路 (3,0) 轻松关门全提五颗白子，干净利落！"
            ],
            whySolutionWorks: "观察白棋的四面围困程度：左侧 (1,3) 通往空旷的 (0,3) 边路外空；上方 (3,1) 的尽头却是左右两边早有 (2,0)、(4,0) 把守的绝路。故黑必先锁左下出路 (1,3)。",
            whyOthersFail: "若黑棋不查就打上方 (3,1)，白棋从左下 (1,3) 越狱而出，通往 (0,3) 即豁然开朗！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 3, y: 1),
                    label: "若先堵上方 (3,1)",
                    refutationMoves: [BoardPoint(x: 1, y: 3)],
                    explanation: "黑若打在上方 (3,1)，白棋立刻长向左下突破口 (1,3)，顺势通向左侧边路 (0,3) 逃之夭夭！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-31-corner-clip-three",
            title: "第 31 题 · 边角二路三空破眼",
            difficulty: "入门",
            goal: "黑先杀白",
            hint: "白子上方一路只剩三点连续空间，抢占正中心 (1,0) 即可彻底破眼！",
            blackStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 1), BoardPoint(x: 3, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 1)
            ],
            solutionMoves: [BoardPoint(x: 1, y: 0)],
            followupMoves: [BoardPoint(x: 0, y: 0), BoardPoint(x: 2, y: 0)],
            stepExplanations: [
                "黑 1 点入角上一路三空的中心 (1,0)，使白方无法靠一子拆成两眼。",
                "白 2 哪怕试图扑入角点 (0,0) 叫吃……",
                "黑 3 只要再顺手紧住 (2,0) 就能全歼角白（此局甚至只需在白扑后全提或继续收紧即可）。"
            ],
            whySolutionWorks: "直三点中原则在无角外围支撑时依然铁律无误：白三子上面只有 (0,0)、(1,0)、(2,0) 三口气眼，黑先点中 (1,0) 使白棋最多剩下一个眼洞，最终难逃一死。",
            whyOthersFail: "若黑点在角落 (0,0) 或右侧 (2,0)，白棋只要占位中心 (1,0) 即立即做活！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 0, y: 0),
                    label: "若错占角底 (0,0)",
                    refutationMoves: [BoardPoint(x: 1, y: 0)],
                    explanation: "黑若点在 (0,0)，白棋立刻占位正中 (1,0) 吃住或分隔出 (2,0) 眼位，白棋瞬间做出两眼活棋！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-32-bent-three-live",
            title: "第 32 题 · 曲三中心点活棋",
            difficulty: "入门",
            goal: "黑先做活",
            hint: "黑棋内部仅余弯折三目（曲三），果断抢占转折急所 (2,0) 即成两只真眼。",
            blackStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1),
                BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2), BoardPoint(x: 3, y: 2),
                BoardPoint(x: 3, y: 1), BoardPoint(x: 3, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 0, y: 3), BoardPoint(x: 1, y: 3),
                BoardPoint(x: 2, y: 3), BoardPoint(x: 3, y: 3), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 4, y: 1), BoardPoint(x: 4, y: 0)
            ],
            solutionMoves: [BoardPoint(x: 2, y: 0)],
            followupMoves: [],
            stepExplanations: [
                "黑 1 补在三目弯折转角正中 (2,0)，立刻将左翼 (1,0) 和内侧 (2,1) 隔成两只完全独立的真眼，黑棋做活！"
            ],
            whySolutionWorks: "曲三内空呈 L 型 3 格，中心转折处 (2,0) 同时邻接另外两格。黑抢占此点，两格彼此孤立变成两只铁眼。",
            whyOthersFail: "若黑误填在 (1,0) 或 (2,1) 任何一翼，白棋立即点死中心 (2,0) 让黑棋死于单眼！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 1, y: 0),
                    label: "若错自填左翼 (1,0)",
                    refutationMoves: [BoardPoint(x: 2, y: 0)],
                    explanation: "黑若错填一侧 (1,0)，白棋立即占入中心要点 (2,0) 叫吃，黑只剩 (2,1) 单眼而被全部杀光！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-33-relay-double-capture",
            title: "第 33 题 · 接力追杀吃四子",
            difficulty: "进阶",
            goal: "黑先全吃白四子",
            hint: "白棋左侧尚有逃生口！必须先在 (1,2) 拦断左边去路，再向顶部死角紧气吃净。",
            blackStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 0, y: 3),
                BoardPoint(x: 1, y: 1), BoardPoint(x: 1, y: 3),
                BoardPoint(x: 2, y: 0), BoardPoint(x: 2, y: 1), BoardPoint(x: 2, y: 3),
                BoardPoint(x: 3, y: 3), BoardPoint(x: 4, y: 0), BoardPoint(x: 4, y: 1),
                BoardPoint(x: 4, y: 3), BoardPoint(x: 5, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 2, y: 2), BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 2)
            ],
            solutionMoves: [
                BoardPoint(x: 1, y: 2),
                BoardPoint(x: 3, y: 1),
                BoardPoint(x: 3, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 稳站左侧 (1,2) 连紧上下黑子并封锁白棋左逃生口，同时叫吃白三子！",
                "白 2 唯一的出路只剩上方口袋 (3,1) 延出最后一口边气……",
                "黑 3 毫不迟疑直接关门顶死 (3,0)，全歼白棋四子！"
            ],
            whySolutionWorks: "左侧 (0,2) 畅通无阻，上方 (3,0) 两侧早已布下天罗地网。打吃必须先封活路（1,2）赶向死路（3,1->3,0）。",
            whyOthersFail: "若黑误打上方 (3,1)，白直接左冲 (1,2) 逃进 (0,2) 广阔边空！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 3, y: 1),
                    label: "若错封上方 (3,1)",
                    refutationMoves: [BoardPoint(x: 1, y: 2)],
                    explanation: "黑若先把 (3,1) 封死，白棋立即向左长在 (1,2) 接通 (0,2) 外空逃出！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-34-left-edge-make-eyes",
            title: "第 34 题 · 左边一路直三做活",
            difficulty: "入门",
            goal: "黑先做活",
            hint: "黑棋贴在左边界只有三目连空，抢在中间 (0,1) 点下立刻分出两只真眼。",
            blackStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 1, y: 1), BoardPoint(x: 1, y: 2),
                BoardPoint(x: 1, y: 3), BoardPoint(x: 0, y: 3)
            ],
            whiteStones: [
                BoardPoint(x: 2, y: 0), BoardPoint(x: 2, y: 1), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 2, y: 3), BoardPoint(x: 1, y: 4), BoardPoint(x: 0, y: 4)
            ],
            solutionMoves: [BoardPoint(x: 0, y: 1)],
            followupMoves: [],
            stepExplanations: [
                "黑 1 点在左边界直三正中 (0,1)，一瞬间劈出角底 (0,0) 与下方 (0,2) 两只独立真眼，做活！"
            ],
            whySolutionWorks: "贴着左边缘的竖直三格 (0,0)、(0,1)、(0,2) 和上边横向直三性质完全一致：占据正中 (0,1) 后两头各自成为独立的 1 目真眼。",
            whyOthersFail: "若黑自填 (0,0) 或 (0,2)，白棋立即占住正中 (0,1) 破眼杀全块！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 0, y: 0),
                    label: "若错占角点 (0,0)",
                    refutationMoves: [BoardPoint(x: 0, y: 1)],
                    explanation: "黑若自己填死 (0,0)，白棋马上站在直三中心 (0,1) 破眼并叫吃，黑大龙瞬间仅剩 1 气惨死！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-35-counter-capture-rescue",
            title: "第 35 题 · 提吃一子化解危机",
            difficulty: "入门",
            goal: "黑先救出两子",
            hint: "下方被围的黑两子看似只剩 1 口气，但上方白一子 (5,3) 也仅剩共享气眼 (5,4)！",
            blackStones: [
                BoardPoint(x: 4, y: 3), BoardPoint(x: 5, y: 2), BoardPoint(x: 6, y: 3),
                BoardPoint(x: 5, y: 5), BoardPoint(x: 6, y: 5)
            ],
            whiteStones: [
                BoardPoint(x: 4, y: 4), BoardPoint(x: 4, y: 5), BoardPoint(x: 5, y: 6),
                BoardPoint(x: 6, y: 6), BoardPoint(x: 7, y: 5), BoardPoint(x: 6, y: 4),
                BoardPoint(x: 5, y: 3)
            ],
            solutionMoves: [BoardPoint(x: 5, y: 4)],
            followupMoves: [],
            stepExplanations: [
                "黑 1 果断在 (5,4) 反提吃掉上方白一子 (5,3)！不仅瞬间保住了两颗黑子，而且彻底贯通成为一片完整活棋。"
            ],
            whySolutionWorks: "双方各自有一块仅剩 1 口气（都在 (5,4)）的棋筋，形成「互相打吃」。因为轮到黑先下，黑抢先占位 (5,4) 把对方白子提走，自己的气口瞬间暴增且上下贯通。",
            whyOthersFail: "如果黑不走 (5,4) 而贪图别处 (如 7,4)，白棋只要下在 (5,4) 就能轻松提吃黑二子并把白子连牢！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 7, y: 4),
                    label: "若脱先走外侧 (7,4)",
                    refutationMoves: [BoardPoint(x: 5, y: 4)],
                    explanation: "黑若未能在 (5,4) 反提，白棋立刻落子 (5,4) 提吃下面两颗黑子并瞬间连牢自己大块！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-36-corner-edge-chase",
            title: "第 36 题 · 边角三手拦断追杀",
            difficulty: "进阶",
            goal: "黑先全吃白四子",
            hint: "白棋左上仍有逃生口，先在二路要点 (2,0) 迎头封锁，再连续紧气赶入死角。",
            blackStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 1, y: 1), BoardPoint(x: 1, y: 2),
                BoardPoint(x: 2, y: 3), BoardPoint(x: 3, y: 3), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 5, y: 1), BoardPoint(x: 4, y: 0), BoardPoint(x: 3, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 2, y: 1), BoardPoint(x: 2, y: 2), BoardPoint(x: 3, y: 2)
            ],
            solutionMoves: [
                BoardPoint(x: 2, y: 0),
                BoardPoint(x: 3, y: 1),
                BoardPoint(x: 4, y: 1)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 在顶部一路 (2,0) 迎头拦截并连回右墙 (3,0)，把白三子打成只剩右侧 (3,1) 1 气！",
                "白 2 只得向右长出一子到 (3,1) 试图挣扎……",
                "黑 3 稳步贴进最后死角 (4,1) 紧完最后一气，白四子全军覆没！"
            ],
            whySolutionWorks: "观察局面：左侧 (2,0) 连通了左角开阔空间 (1,0)->(0,1)；而右侧 (3,1) 的唯一延伸点 (4,1) 正处于 (4,0)、(5,1)、(4,2) 三面黑子合围的口袋底部！所以必然先挡左再闷右。",
            whyOthersFail: "若黑棋先打在右侧 (3,1)，白棋只要冲上 (2,0) 就直接连通左路宽阔边界成功大逃亡！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 3, y: 1),
                    label: "若错封右侧 (3,1)",
                    refutationMoves: [BoardPoint(x: 2, y: 0)],
                    explanation: "黑若打在右侧 (3,1)，白棋立刻长出在顶部 (2,0) 奔向左边宽阔海阔天空，黑棋无功而返！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-37-bent-three-corner",
            title: "第 37 题 · 盘角曲三聚杀",
            difficulty: "进阶",
            goal: "黑先杀白（盘角曲三）",
            hint: "白棋在左上角围出「曲三」三目空间，黑必须抢先点入弯折中心要害 (1,0)！",
            blackStones: [
                BoardPoint(x: 3, y: 0), BoardPoint(x: 3, y: 1), BoardPoint(x: 3, y: 2),
                BoardPoint(x: 2, y: 3), BoardPoint(x: 1, y: 3), BoardPoint(x: 0, y: 3)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 2, y: 1), BoardPoint(x: 2, y: 0)
            ],
            solutionMoves: [
                BoardPoint(x: 1, y: 0),
                BoardPoint(x: 0, y: 0),
                BoardPoint(x: 1, y: 1)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 果断点入「曲三」正中心要害 (1,0)！这是破坏白棋一分为二做两眼的唯一急所。",
                "白 2 只得在角顶 (0,0) 提吃黑 1，但此时角内只剩 (1,0) 与 (1,1) 两点相连，还不是两眼……",
                "黑 3 继续紧追点入 (1,1)！白整块大棋只剩最后一气 (1,0)，再也做不出两只真眼，白棋全死。"
            ],
            whySolutionWorks: "围棋经典杀棋口诀「直三曲三，点中即死」。弯折三目空间的中心点 (1,0) 同时紧邻两端 (0,0) 与 (1,1)，一旦黑 1 占位，白棋即便提子也无法将眼位分割为两只独立真眼。",
            whyOthersFail: "若黑先点在角落边缘 (1,1) 或 (0,0)，白棋只要反占中心要点 (1,0) 就能瞬间将左右隔断，做出 (0,0) 与 (1,1) 两只铁真眼活棋！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 1, y: 1),
                    label: "若错点下侧 (1,1)",
                    refutationMoves: [BoardPoint(x: 1, y: 0)],
                    explanation: "黑若错点 (1,1)，白棋立刻在要害 (1,0) 提吃黑子！角内 (0,0) 与 (1,1) 隔成两只真眼，白棋圆满做活。"
                ),
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 0, y: 0),
                    label: "若错点角顶 (0,0)",
                    refutationMoves: [BoardPoint(x: 1, y: 0)],
                    explanation: "黑若盲目爬在角顶 (0,0)，白棋抢占中心 (1,0) 提吃并将空间切为两半，同样轻松做出两眼！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-38-cross-five-kill",
            title: "第 38 题 · 梅花五中点聚杀",
            difficulty: "进阶",
            goal: "黑先杀白（梅花五）",
            hint: "白棋在上方围成对称的十字「梅花五」空位，黑必须一眼看穿正中心要点 (4,1)！",
            blackStones: [
                BoardPoint(x: 2, y: 0), BoardPoint(x: 1, y: 1), BoardPoint(x: 1, y: 2),
                BoardPoint(x: 2, y: 3), BoardPoint(x: 3, y: 4), BoardPoint(x: 4, y: 4),
                BoardPoint(x: 5, y: 4), BoardPoint(x: 6, y: 3), BoardPoint(x: 7, y: 2),
                BoardPoint(x: 7, y: 1), BoardPoint(x: 6, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 3, y: 0), BoardPoint(x: 5, y: 0),
                BoardPoint(x: 2, y: 1), BoardPoint(x: 6, y: 1),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 3, y: 2), BoardPoint(x: 5, y: 2), BoardPoint(x: 6, y: 2),
                BoardPoint(x: 3, y: 3), BoardPoint(x: 4, y: 3), BoardPoint(x: 5, y: 3)
            ],
            solutionMoves: [BoardPoint(x: 4, y: 1)],
            followupMoves: [],
            stepExplanations: [
                "黑 1 稳稳点在「梅花五」花心正中 (4,1)！将白棋四片边角全数隔绝，白棋即便将来提掉黑 1，内空也会立刻还原成不可成活的直三/方四，难逃聚杀。"
            ],
            whySolutionWorks: "「梅花五」四个花瓣相互孤立，唯一连通全局做眼的交叉点就是正中心「花心」 (4,1)。黑占花心后，四个孤瓣全都是假眼或单气口，白棋无论怎么收气都变不成两眼。",
            whyOthersFail: "若黑误点顶边 (4,0) 或旁瓣 (3,1)，白棋立刻反占中心花心 (4,1) 提吃或稳守，内部立刻分化出多只独立真眼，白大龙原地做活！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 4, y: 0),
                    label: "若错点上瓣 (4,0)",
                    refutationMoves: [BoardPoint(x: 4, y: 1)],
                    explanation: "黑若落于外瓣 (4,0)，白棋立刻占据花心 (4,1) 打吃并坐镇中枢，其余各瓣分别成眼，白棋轻松两眼活棋！"
                ),
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 3, y: 1),
                    label: "若错点左瓣 (3,1)",
                    refutationMoves: [BoardPoint(x: 4, y: 1)],
                    explanation: "白棋反点正中心 (4,1) 一举筑牢中枢，左右与上下真眼同时成形，黑棋攻击彻底失败。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-39-edge-clamp-break",
            title: "第 39 题 · 二路夹击断渡反吃",
            difficulty: "进阶",
            goal: "黑先分断吃白三子",
            hint: "白棋想借一路/二路连通，黑 1 二路直接夹住 (3,1)，把左边白二子逼进死胡同！",
            blackStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 2),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 4, y: 1), BoardPoint(x: 5, y: 1), BoardPoint(x: 5, y: 2), BoardPoint(x: 5, y: 0)
            ],
            solutionMoves: [
                BoardPoint(x: 3, y: 1),
                BoardPoint(x: 2, y: 0),
                BoardPoint(x: 3, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 冷静在二路 (3,1) 夹入！直接连通上方黑墙，同时把左边白两子打成只剩一路 (2,0) 一口气的危险状态。",
                "白 2 只好扑在一线 (2,0) 试图挣扎并向右侧白棋爬回联络……",
                "黑 3 毫不犹豫在一线 (3,0) 阻断紧气！左边白三子瞬间无气全部被提吃！"
            ],
            whySolutionWorks: "左侧 (1,0) 黑子已如铁钉般把退路封死，左边白两子气数极为紧迫。黑 1 在 (3,1) 夹断兼打吃，先手把白方赶向没有眼位和外援的死线 (2,0)->(3,0)，一举净吃。",
            whyOthersFail: "若黑贪快先挡在一线 (2,0) 或 (3,0)，白棋只要从二路要点 (3,1) 接通左右大块，立刻气数充沛并反吃黑棋挡在边线的孤子！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 2, y: 0),
                    label: "若错挡一路 (2,0)",
                    refutationMoves: [BoardPoint(x: 3, y: 1)],
                    explanation: "黑若退缩在 (2,0)，白棋直接二路 (3,1) 粘接连通左右大龙！不仅气数大涨，还把黑 (2,0) 反包在一路打吃！"
                ),
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 3, y: 0),
                    label: "若只堵一路 (3,0)",
                    refutationMoves: [BoardPoint(x: 3, y: 1)],
                    explanation: "白棋从二路 (3,1) 稳稳粘连成整块，边上零星黑子毫无威胁，白棋平安回家。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-40-sticky-cut-capture",
            title: "第 40 题 · 二路贴断一路扑杀",
            difficulty: "进阶",
            goal: "黑先分断全吃白棋筋",
            hint: "中间两颗白子虽有右侧外援呼应，但外气已被封死，黑 1 二路贴断 (5,1) 再一线截杀！",
            blackStones: [
                BoardPoint(x: 2, y: 0), BoardPoint(x: 3, y: 0),
                BoardPoint(x: 2, y: 1), BoardPoint(x: 3, y: 1),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 3),
                BoardPoint(x: 5, y: 2), BoardPoint(x: 5, y: 3), BoardPoint(x: 6, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 4, y: 1), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 6, y: 0), BoardPoint(x: 7, y: 1)
            ],
            solutionMoves: [
                BoardPoint(x: 5, y: 1),
                BoardPoint(x: 4, y: 0),
                BoardPoint(x: 5, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 贴入关键二路断点 (5,1)！直接连通下方黑阵，使白两子右侧去路完全断绝，仅剩顶部 (4,0) 最后一气。",
                "白 2 只好向边线 (4,0) 扳出求生，企图从一线 (5,0) 连回右边白子……",
                "黑 3 果断落在一线 (5,0) 反打！因为黑 (5,1) 已牢牢站稳作为后盾，黑 3 瞬间扑死并提吃整块白三子！"
            ],
            whySolutionWorks: "棋理核心「敌之要点即我之要点」：(5,1) 既是白棋连通右侧的关键，也是黑棋切断并借用下方 (5,2) 发起扑杀的唯一桥梁。先占 (5,1) 后再于一线 (5,0) 收气，节奏严丝合缝。",
            whyOthersFail: "若黑贪图先挡一线 (4,0) 或先扑 (5,0)，白棋都会立刻反抢二路要害 (5,1)，不仅连成整块大棋，还瞬间反吃黑子顺利脱险！",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 4, y: 0),
                    label: "若错堵顶部 (4,0)",
                    refutationMoves: [BoardPoint(x: 5, y: 1)],
                    explanation: "黑若先走 (4,0)，白棋立刻虎出二路要害 (5,1) 并接应右侧大块，两翼展开轻松突围！"
                ),
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 5, y: 0),
                    label: "若盲扑一线 (5,0)",
                    refutationMoves: [BoardPoint(x: 5, y: 1)],
                    explanation: "缺少二路 (5,1) 支援时盲扑 (5,0) 是白送一子：白棋在 (5,1) 直接提吃黑子并彻底连成铜墙铁壁！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-41-edge-clamp-capture",
            title: "第 41 题 · 边线夹吃阻渡",
            difficulty: "入门",
            goal: "黑先分断并吃掉白棋",
            hint: "白子企图向右侧边线逃跑，黑 1 抢占二路 (3,1) 夹断，把它赶向没有退路的一线！",
            blackStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 1, y: 1), BoardPoint(x: 1, y: 2),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 5, y: 2), BoardPoint(x: 6, y: 1)
            ],
            whiteStones: [
                BoardPoint(x: 2, y: 1), BoardPoint(x: 5, y: 1), BoardPoint(x: 5, y: 0)
            ],
            solutionMoves: [
                BoardPoint(x: 3, y: 1),
                BoardPoint(x: 2, y: 0),
                BoardPoint(x: 3, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 在二路 (3,1) 夹入叫吃！左边白棋只剩一线 (2,0) 一口气。",
                "白 2 被迫爬向一线 (2,0) 试图逃生。",
                "黑 3 果断在一线 (3,0) 挡住收气，白二子全部被提吃！"
            ],
            whySolutionWorks: "左侧 (1,0) 黑子已经封死退路，黑 1 二路夹吃顺势连接上方厚壁，再在一线收气即可净吃。",
            whyOthersFail: "若黑先走一线 (2,0)，白棋从二路要点 (3,1) 冲出就能顺利连接右侧援兵。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 2, y: 0),
                    label: "若先堵一线 (2,0)",
                    refutationMoves: [BoardPoint(x: 3, y: 1)],
                    explanation: "白棋立刻从 (3,1) 虎出逃跑，成功与右侧接应。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-42-straight-three-live",
            title: "第 42 题 · 角部直三做活",
            difficulty: "入门",
            goal: "黑先在角部做出两眼活棋",
            hint: "角部形成「直三」三目空位，只需点中正中要点即可一分为二形成两只真眼！",
            blackStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 3, y: 1), BoardPoint(x: 3, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 2), BoardPoint(x: 4, y: 1), BoardPoint(x: 4, y: 0)
            ],
            solutionMoves: [
                BoardPoint(x: 1, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 占领直三正中要点 (1,0)！角上瞬间隔出 (0,0) 与 (2,0) 两只独立真眼，彻底活棋。"
            ],
            whySolutionWorks: "「直三」是死活最基本眼形，正中一点是双方必争的「眼形急所」，黑先占中即活。",
            whyOthersFail: "若黑错下在 (0,0) 或 (2,0) 自己填眼，白棋反点 (1,0) 立刻聚杀黑棋。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 0, y: 0),
                    label: "若错填 (0,0)",
                    refutationMoves: [BoardPoint(x: 1, y: 0)],
                    explanation: "白棋反点 (1,0) 破眼，黑棋只剩假眼净死。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-43-straight-three-kill",
            title: "第 43 题 · 角部直三点杀",
            difficulty: "入门",
            goal: "黑先点杀角部白棋",
            hint: "敌之要点即我之要点！抢在白棋之前点中角部「直三」的正中心 (1,0)。",
            blackStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 2), BoardPoint(x: 4, y: 1), BoardPoint(x: 4, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 3, y: 1), BoardPoint(x: 3, y: 0)
            ],
            solutionMoves: [
                BoardPoint(x: 1, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 直接点入直三正中 (1,0)！白棋无法同时做出两只真眼，整块角棋净死。"
            ],
            whySolutionWorks: "三目直三只有唯一中心点 (1,0) 能把眼位分隔成两只眼，黑先点中即杀。",
            whyOthersFail: "若黑点错在一侧 (0,0) 或 (2,0)，白棋顺势占领 (1,0) 就能做出两只真眼。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 0, y: 0),
                    label: "若错点边角 (0,0)",
                    refutationMoves: [BoardPoint(x: 1, y: 0)],
                    explanation: "白棋立即占中 (1,0) 活棋。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-44-tiger-mouth-poke",
            title: "第 44 题 · 破除第二只眼",
            difficulty: "入门",
            goal: "黑先杀白",
            hint: "白棋看似有两个空位，其实斜角已被黑控，黑 1 占据二路要点 (1,1) 直接破眼！",
            blackStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 2), BoardPoint(x: 4, y: 1), BoardPoint(x: 5, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 0), BoardPoint(x: 2, y: 0),
                BoardPoint(x: 2, y: 1), BoardPoint(x: 3, y: 0), BoardPoint(x: 3, y: 1)
            ],
            solutionMoves: [
                BoardPoint(x: 1, y: 1)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 打吃破眼在 (1,1)！顺势连回上方黑壁，白 (0,1) 与角部瞬间沦为假眼无法做活。"
            ],
            whySolutionWorks: "(1,1) 是角部假眼的关键连接点，黑 1 抢占后白棋无法在角上形成两只真眼。",
            whyOthersFail: "若黑走 (4,0)，白棋占领 (1,1) 连成一片轻松做活。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 4, y: 0),
                    label: "若错走外围 (4,0)",
                    refutationMoves: [BoardPoint(x: 1, y: 1)],
                    explanation: "白棋稳稳在 (1,1) 粘连，角上眼位充足。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-45-edge-double-atari",
            title: "第 45 题 · 边线双打吃",
            difficulty: "入门",
            goal: "黑先一子双打吃白棋",
            hint: "白两颗子在二路各自只剩 2 口气，黑 1 落入中间 (4,1) 同时叫吃两子！",
            blackStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 2, y: 1), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 2), BoardPoint(x: 5, y: 2),
                BoardPoint(x: 6, y: 2), BoardPoint(x: 6, y: 1), BoardPoint(x: 6, y: 0),
                BoardPoint(x: 4, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 3, y: 1), BoardPoint(x: 5, y: 1)
            ],
            solutionMoves: [
                BoardPoint(x: 4, y: 1),
                BoardPoint(x: 3, y: 0),
                BoardPoint(x: 5, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 抢占中枢 (4,1)！同时把左右两颗白子叫吃，白棋顾此失彼。",
                "白 2 只能先在一线 (3,0) 救回左侧一子。",
                "黑 3 在 (5,0) 轻松提吃右侧白子！"
            ],
            whySolutionWorks: "经典的「双打吃」手筋：一子同时使两块敌棋只剩 1 口气，对方最多只能救出一块。",
            whyOthersFail: "若黑先堵一侧 (3,0)，白棋占领 (4,1) 连成一片并轻松做活。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 3, y: 0),
                    label: "若只堵一侧 (3,0)",
                    refutationMoves: [BoardPoint(x: 4, y: 1)],
                    explanation: "白棋在 (4,1) 稳稳连成一块，黑棋一无所获。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-46-net-gate",
            title: "第 46 题 · 门吃（枷吃封锁）",
            difficulty: "进阶",
            goal: "黑先用门吃吃掉白一子",
            hint: "白棋一子想要往右下方逃跑，不要紧贴打吃，退一步在 (4,4) 虚罩「门吃」！",
            blackStones: [
                BoardPoint(x: 2, y: 3), BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 5, y: 3), BoardPoint(x: 3, y: 5), BoardPoint(x: 2, y: 4)
            ],
            whiteStones: [
                BoardPoint(x: 3, y: 3)
            ],
            solutionMoves: [
                BoardPoint(x: 4, y: 4),
                BoardPoint(x: 4, y: 3),
                BoardPoint(x: 3, y: 4)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 冷静在 (4,4) 罩住出口！「门吃」封锁了白棋所有冲出方向。",
                "白 2 试图向 (4,3) 冲出。",
                "黑 3 顺势在 (3,4) 堵死最后一口气，将白二子全部提掉！"
            ],
            whySolutionWorks: "当对手气数较紧且周边有黑子接应时，「门吃/枷吃」比直接贴身打吃更严厉，不给对手长气反打的机会。",
            whyOthersFail: "若黑直接贴身打吃 (4,3)，白棋往 (3,4) 长出并冲破缺口逃生。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 4, y: 3),
                    label: "若错直接打吃 (4,3)",
                    refutationMoves: [BoardPoint(x: 3, y: 4)],
                    explanation: "白棋长出 (3,4) 并瞄准 (4,4) 冲出，黑棋难以封锁。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-47-golden-chicken",
            title: "第 47 题 · 金鸡独立手筋",
            difficulty: "进阶",
            goal: "黑先全吃边线白棋",
            hint: "黑 1 一路 (1,0) 提子后，顺势形成紧逼之势，把白棋赶入死角！",
            blackStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 3, y: 1), BoardPoint(x: 4, y: 1), BoardPoint(x: 5, y: 1),
                BoardPoint(x: 5, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 2, y: 0)
            ],
            solutionMoves: [
                BoardPoint(x: 1, y: 0),
                BoardPoint(x: 3, y: 0),
                BoardPoint(x: 4, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 果断立在 (1,0) 提掉角子，同时叫吃右侧白子。",
                "白 2 只能向一线 (3,0) 逃跑。",
                "黑 3 在 (4,0) 封死最后一口气，白棋全灭！"
            ],
            whySolutionWorks: "一线 (1,0) 是双方气数的咽喉要点，黑先立下提子兼紧气，白棋无路可逃。",
            whyOthersFail: "若黑先走 (3,0)，白棋在 (1,0) 粘连两子轻松做出两眼。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 4, y: 0),
                    label: "若错走右侧 (4,0)",
                    refutationMoves: [BoardPoint(x: 1, y: 0)],
                    explanation: "白棋占领 (1,0) 粘连，角上眼位充足。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-48-corner-hane-live",
            title: "第 48 题 · 角部一路立做活",
            difficulty: "进阶",
            goal: "黑先做出两只真眼",
            hint: "角部垂直三空位，抢占中间 (0,1) 立刻隔出两只独立真眼！",
            blackStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 2, y: 0),
                BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 1, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 3, y: 0), BoardPoint(x: 3, y: 1), BoardPoint(x: 3, y: 2),
                BoardPoint(x: 3, y: 3), BoardPoint(x: 2, y: 3), BoardPoint(x: 1, y: 3), BoardPoint(x: 0, y: 3)
            ],
            solutionMoves: [
                BoardPoint(x: 0, y: 1)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 占领一路要点 (0,1)！角上瞬间形成 (0,0) 与 (0,2) 两只真眼，净活。"
            ],
            whySolutionWorks: "竖直方向的边角直三同样遵循「占中即活」原则，(0,1) 将空位一分为二。",
            whyOthersFail: "若黑错走 (0,2)，白棋反点 (0,1) 破眼杀棋。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 0, y: 2),
                    label: "若错补 (0,2)",
                    refutationMoves: [BoardPoint(x: 0, y: 1)],
                    explanation: "白棋反点 (0,1)，黑棋只剩假眼。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-49-bulky-five-kill",
            title: "第 49 题 · 梅花五点杀",
            difficulty: "进阶",
            goal: "黑先点杀边线「梅花五」",
            hint: "白棋内部是五目十字形「梅花五」，点中正中心「花心」即可一招致命！",
            blackStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 0),
                BoardPoint(x: 5, y: 0), BoardPoint(x: 6, y: 1), BoardPoint(x: 6, y: 2),
                BoardPoint(x: 5, y: 3), BoardPoint(x: 4, y: 3), BoardPoint(x: 4, y: 4),
                BoardPoint(x: 3, y: 4), BoardPoint(x: 2, y: 4), BoardPoint(x: 2, y: 3), BoardPoint(x: 1, y: 3)
            ],
            whiteStones: [
                BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 0), BoardPoint(x: 4, y: 0),
                BoardPoint(x: 5, y: 1), BoardPoint(x: 5, y: 2), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 3, y: 3), BoardPoint(x: 2, y: 2), BoardPoint(x: 1, y: 2)
            ],
            solutionMoves: [
                BoardPoint(x: 3, y: 1)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 稳稳点中花心 (3,1)！白棋四面受阻，无法再分成两只真眼，整块大龙净死。"
            ],
            whySolutionWorks: "「梅花五」五目大眼只有唯一的中心枢纽 (3,1)，黑先点中即彻底断绝两眼可能。",
            whyOthersFail: "若黑点错在任意外瓣 (3,0) 等位置，白棋反占中心 (3,1) 立刻做出两只真眼。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 3, y: 0),
                    label: "若错点外瓣 (3,0)",
                    refutationMoves: [BoardPoint(x: 3, y: 1)],
                    explanation: "白棋立即占领花心 (3,1) 坐镇中枢，两眼活棋。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-50-liberty-race-stand",
            title: "第 50 题 · 对杀一路立延气",
            difficulty: "进阶",
            goal: "黑先对杀胜出",
            hint: "黑块原本只剩 1 口气，但先在一线 (1,0) 立下延气，立刻反快一气吃光白大块！",
            blackStones: [
                BoardPoint(x: 1, y: 1), BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 5, y: 0), BoardPoint(x: 5, y: 1),
                BoardPoint(x: 5, y: 2), BoardPoint(x: 4, y: 3)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 0, y: 2), BoardPoint(x: 0, y: 3),
                BoardPoint(x: 1, y: 3), BoardPoint(x: 2, y: 3), BoardPoint(x: 3, y: 3),
                BoardPoint(x: 4, y: 2), BoardPoint(x: 4, y: 1), BoardPoint(x: 4, y: 0),
                BoardPoint(x: 2, y: 1), BoardPoint(x: 3, y: 1)
            ],
            solutionMoves: [
                BoardPoint(x: 1, y: 0),
                BoardPoint(x: 2, y: 0),
                BoardPoint(x: 3, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 冷静在 (1,0) 一路立下延气！黑棋瞬间拥有 (0,0) 与 (2,0) 两口气。",
                "白 2 被迫在 (2,0) 紧气，但白块自身只剩最后一气 (3,0)。",
                "黑 3 落于 (3,0)，一举提光白大块！"
            ],
            whySolutionWorks: "对杀时不仅要数对方外气，更要看己方一线「立」能否延出多口气：黑 1 立下既长自己气又缩白气。",
            whyOthersFail: "若黑错走 (2,0)，白棋直接占领 (1,0) 反紧黑气，黑棋反而先死。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 2, y: 0),
                    label: "若错紧 (2,0)",
                    refutationMoves: [BoardPoint(x: 1, y: 0)],
                    explanation: "白棋反打 (1,0)，黑棋气紧反被白吃。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-51-t-four-kill",
            title: "第 51 题 · 丁四点杀",
            difficulty: "入门",
            goal: "黑先点杀边线「丁四」",
            hint: "白棋内部是「丁」字形四目空腔，抢占三叉交汇中心 (3,1) 即可一举杀棋！",
            blackStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 0),
                BoardPoint(x: 5, y: 0), BoardPoint(x: 6, y: 1), BoardPoint(x: 6, y: 2),
                BoardPoint(x: 5, y: 2), BoardPoint(x: 5, y: 3), BoardPoint(x: 4, y: 4),
                BoardPoint(x: 3, y: 4), BoardPoint(x: 2, y: 4), BoardPoint(x: 1, y: 3), BoardPoint(x: 1, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 0), BoardPoint(x: 3, y: 0),
                BoardPoint(x: 4, y: 0), BoardPoint(x: 5, y: 1), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 2, y: 3), BoardPoint(x: 3, y: 3), BoardPoint(x: 4, y: 3)
            ],
            solutionMoves: [
                BoardPoint(x: 3, y: 1)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 稳稳点中「丁四」的中心枢纽 (3,1)！白棋无法再隔出两只独立真眼，净死。"
            ],
            whySolutionWorks: "「丁四」与「梅花五」相同，只有一个交汇中点 (3,1)，黑先点中即彻底破眼。",
            whyOthersFail: "若黑点在侧翼 (2,1) 或 (4,1)，白棋反占 (3,1) 立刻两眼活棋。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 2, y: 1),
                    label: "若错点侧翼 (2,1)",
                    refutationMoves: [BoardPoint(x: 3, y: 1)],
                    explanation: "白棋立即占中 (3,1) 形成两眼。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-52-knife-five-kill",
            title: "第 52 题 · 刀把五点杀",
            difficulty: "进阶",
            goal: "黑先点杀「刀把五」",
            hint: "白棋内部呈「刀把五」五目大眼，找准刀把与刀身的交界要点 (3,1) 点杀！",
            blackStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 0),
                BoardPoint(x: 5, y: 0), BoardPoint(x: 6, y: 1), BoardPoint(x: 6, y: 2),
                BoardPoint(x: 5, y: 2), BoardPoint(x: 5, y: 3), BoardPoint(x: 4, y: 4),
                BoardPoint(x: 3, y: 4), BoardPoint(x: 2, y: 4), BoardPoint(x: 1, y: 4), BoardPoint(x: 0, y: 3)
            ],
            whiteStones: [
                BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 0), BoardPoint(x: 3, y: 0),
                BoardPoint(x: 4, y: 0), BoardPoint(x: 5, y: 1), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 1, y: 2), BoardPoint(x: 1, y: 3), BoardPoint(x: 2, y: 3),
                BoardPoint(x: 3, y: 3), BoardPoint(x: 4, y: 3)
            ],
            solutionMoves: [
                BoardPoint(x: 3, y: 1)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 点中刀把五唯一要点 (3,1)！白棋四处漏风，再也做不出两只独立真眼。"
            ],
            whySolutionWorks: "刀把五的中心要点就在 (3,1)，黑先占中即彻底断绝两眼。",
            whyOthersFail: "若黑错点 (4,1)，白棋立刻占领 (3,1) 做成两眼活棋。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 4, y: 1),
                    label: "若错点右侧 (4,1)",
                    refutationMoves: [BoardPoint(x: 3, y: 1)],
                    explanation: "白棋立刻占中 (3,1) 活棋。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-53-side-connect-and-die",
            title: "第 53 题 · 边线接不归",
            difficulty: "入门",
            goal: "黑先利用接不归吃白五子",
            hint: "黑 1 先在一路 (4,0) 打吃，白若在 (3,1) 粘接，整块棋反而只剩 1 口气！",
            blackStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 1, y: 1), BoardPoint(x: 1, y: 2),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 3),
                BoardPoint(x: 5, y: 3), BoardPoint(x: 5, y: 2), BoardPoint(x: 5, y: 1), BoardPoint(x: 5, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 2, y: 0), BoardPoint(x: 2, y: 1), BoardPoint(x: 3, y: 0), BoardPoint(x: 4, y: 1)
            ],
            solutionMoves: [
                BoardPoint(x: 4, y: 0),
                BoardPoint(x: 3, y: 1),
                BoardPoint(x: 4, y: 2)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 一路 (4,0) 打吃！左侧白三子只剩 (3,1) 最后一口气。",
                "白 2 勉强在 (3,1) 粘连成五子，却发现整块只剩 (4,2) 一口气！",
                "黑 3 在 (4,2) 一举提光白五子！"
            ],
            whySolutionWorks: "典型的「接不归」战术：打吃后对方即使粘接，整体气数依然只有 1 口气。",
            whyOthersFail: "若黑先走 (3,1)，白棋占 (4,0) 轻松连回并保住两口气。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 3, y: 1),
                    label: "若错走 (3,1)",
                    refutationMoves: [BoardPoint(x: 4, y: 0)],
                    explanation: "白棋在 (4,0) 稳稳连回，黑棋无法吃子。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-54-corner-snapback",
            title: "第 54 题 · 角部倒扑提四子",
            difficulty: "入门",
            goal: "黑先用倒扑吃掉角部白棋",
            hint: "白四子只剩 (0,0) 与 (1,0) 两口气，黑 1 故意送入 (1,0) 让白提，随后立刻反提！",
            blackStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 1), BoardPoint(x: 3, y: 0), BoardPoint(x: 4, y: 1), BoardPoint(x: 5, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 1), BoardPoint(x: 2, y: 0)
            ],
            solutionMoves: [
                BoardPoint(x: 1, y: 0),
                BoardPoint(x: 0, y: 0),
                BoardPoint(x: 1, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 主动扑入 (1,0) 叫吃！",
                "白 2 被迫在 (0,0) 提掉黑一子，但白五子整体只剩 (1,0) 一口气！",
                "黑 3 立刻在 (1,0) 反提全部白棋，因为同时提多子，不受打劫限制！"
            ],
            whySolutionWorks: "主动送吃 1 子逼迫对手提子后只剩 1 口气，再瞬间反提多子，这就是「倒扑」。",
            whyOthersFail: "若不扑入而随意走在外围 (4,0)，白棋只需补在 (1,0) 即可轻松做活。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 4, y: 0),
                    label: "若错缓手 (4,0)",
                    refutationMoves: [BoardPoint(x: 1, y: 0)],
                    explanation: "白棋稳稳补在 (1,0)，角上两眼活棋。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-55-side-false-eye-kill",
            title: "第 55 题 · 边线破除假眼",
            difficulty: "入门",
            goal: "黑先打吃破除白棋假眼",
            hint: "白棋左右两块在一路 (3,0) 处断气相连，黑 1 直接在 (3,0) 提吃破眼！",
            blackStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 1, y: 1), BoardPoint(x: 1, y: 2),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 5, y: 2), BoardPoint(x: 6, y: 2), BoardPoint(x: 7, y: 1), BoardPoint(x: 7, y: 0), BoardPoint(x: 4, y: 1)
            ],
            whiteStones: [
                BoardPoint(x: 2, y: 1), BoardPoint(x: 2, y: 0), BoardPoint(x: 3, y: 1),
                BoardPoint(x: 4, y: 0), BoardPoint(x: 5, y: 0), BoardPoint(x: 5, y: 1)
            ],
            solutionMoves: [
                BoardPoint(x: 3, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 一路打吃在 (3,0)！直接提光左侧白三子并把整个角边彻底破眼。"
            ],
            whySolutionWorks: "(3,0) 是左右白棋联络的唯一咽喉，黑先占领不仅提吃三子，还使右侧只剩假眼。",
            whyOthersFail: "若黑先走 (6,0)，白棋占 (3,0) 连成完整大块两眼活棋。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 6, y: 0),
                    label: "若错走右侧 (6,0)",
                    refutationMoves: [BoardPoint(x: 3, y: 0)],
                    explanation: "白棋在 (3,0) 稳稳连成一片并做活。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-56-second-line-hane-liberty",
            title: "第 56 题 · 二路阻断紧气",
            difficulty: "进阶",
            goal: "黑先抢占要点吃白大块",
            hint: "黑 1 直接挡在 (2,0) 叫吃白子，不给白棋在边线长气连接的机会！",
            blackStones: [
                BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 1), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 6, y: 0), BoardPoint(x: 6, y: 1),
                BoardPoint(x: 6, y: 2), BoardPoint(x: 5, y: 2), BoardPoint(x: 4, y: 3)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2),
                BoardPoint(x: 2, y: 3), BoardPoint(x: 3, y: 3), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 4, y: 1), BoardPoint(x: 4, y: 0), BoardPoint(x: 5, y: 1),
                BoardPoint(x: 5, y: 0), BoardPoint(x: 3, y: 1)
            ],
            solutionMoves: [
                BoardPoint(x: 2, y: 0),
                BoardPoint(x: 1, y: 0),
                BoardPoint(x: 3, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 抢占一路要点 (2,0)！直接把右侧白大块打成只剩 (3,0) 一口气。",
                "白 2 只好尝试从左侧 (1,0) 紧气反击，但慢了一拍。",
                "黑 3 落于 (3,0)，一举提光白大块！"
            ],
            whySolutionWorks: "对杀只差一步时，抢占既能连接自己又能直接叫吃对方的急所 (2,0) 是致胜关键。",
            whyOthersFail: "若黑先退缩在 (1,0)，白棋占 (2,0) 反紧黑气，黑棋反而气紧被吃。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 1, y: 0),
                    label: "若错退 (1,0)",
                    refutationMoves: [BoardPoint(x: 2, y: 0)],
                    explanation: "白棋占领 (2,0) 延出气来并反吃黑棋。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-57-first-line-clamp-connect",
            title: "第 57 题 · 一路夹渡过联络",
            difficulty: "进阶",
            goal: "黑先让左右两块黑棋渡过连通",
            hint: "黑两块棋隔在二路，黑 1 在一路 (3,0) 夹击，左右必能连回家！",
            blackStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 1, y: 1), BoardPoint(x: 1, y: 2),
                BoardPoint(x: 4, y: 1), BoardPoint(x: 4, y: 2), BoardPoint(x: 5, y: 2), BoardPoint(x: 0, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 2, y: 1), BoardPoint(x: 3, y: 1), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 0, y: 1), BoardPoint(x: 5, y: 1)
            ],
            solutionMoves: [
                BoardPoint(x: 3, y: 0),
                BoardPoint(x: 2, y: 0),
                BoardPoint(x: 4, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 轻灵在一线 (3,0) 夹渡！同时瞄准左右两条联络通道。",
                "白 2 试图从 (2,0) 阻断黑棋左侧联络。",
                "黑 3 顺势在 (4,0) 粘连，稳稳渡过回家！"
            ],
            whySolutionWorks: "边线渡过常用「一路尖/夹」制造见合联络点，白棋堵一头则另一头必通。",
            whyOthersFail: "若黑贪快先走 (2,0)，白棋直接在 (3,0) 阻断即可切断黑棋。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 2, y: 0),
                    label: "若错走 (2,0)",
                    refutationMoves: [BoardPoint(x: 3, y: 0)],
                    explanation: "白棋在 (3,0) 冷静挡住，黑棋左右无法连通。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-58-corner-seki-avoid-ko",
            title: "第 58 题 · 角部封口成双活",
            difficulty: "进阶",
            goal: "黑先封住外气形成双活",
            hint: "角上黑三子与白大块共用两口公气，黑 1 只需在 (0,3) 封住最后外气即成双活！",
            blackStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 0),
                BoardPoint(x: 1, y: 3), BoardPoint(x: 2, y: 3), BoardPoint(x: 3, y: 3),
                BoardPoint(x: 4, y: 3), BoardPoint(x: 4, y: 2), BoardPoint(x: 4, y: 1), BoardPoint(x: 4, y: 0)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 2, y: 1), BoardPoint(x: 3, y: 2), BoardPoint(x: 3, y: 1), BoardPoint(x: 3, y: 0)
            ],
            solutionMoves: [
                BoardPoint(x: 0, y: 3)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 在 (0,3) 稳稳封住白棋最后一口外气！双方共用 (1,1) 与 (2,0) 两口公气，谁先紧气谁被反吃，形成双活！"
            ],
            whySolutionWorks: "封住白棋外气后，白无法从外侧紧气也无法自撞公气，角上黑三子安全双活。",
            whyOthersFail: "若黑误入公气 (1,1)，白棋立刻在 (2,0) 提光黑角三子。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 1, y: 1),
                    label: "若错填公气 (1,1)",
                    refutationMoves: [BoardPoint(x: 2, y: 0)],
                    explanation: "白棋在 (2,0) 立刻提光角上黑三子！"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-59-squeeze-three",
            title: "第 59 题 · 滚打包收先手",
            difficulty: "进阶",
            goal: "黑先利用边角扑打收网",
            hint: "黑 1 先在一线 (1,0) 扑入，不给白棋在角部轻松做眼的机会！",
            blackStones: [
                BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 2), BoardPoint(x: 4, y: 3),
                BoardPoint(x: 4, y: 4), BoardPoint(x: 2, y: 4)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 2), BoardPoint(x: 1, y: 2), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 3), BoardPoint(x: 2, y: 3), BoardPoint(x: 1, y: 3)
            ],
            solutionMoves: [
                BoardPoint(x: 1, y: 0),
                BoardPoint(x: 2, y: 0),
                BoardPoint(x: 3, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 抢占一线 (1,0) 先手压缩白棋边角空间。",
                "白 2 试图在 (2,0) 阻挡。",
                "黑 3 顺势在 (3,0) 延展并持续外围施压。"
            ],
            whySolutionWorks: "先抢占一线急所压缩空间，后续可配合外围打吃继续紧逼。",
            whyOthersFail: "若黑先走 (3,0)，白棋抢占 (1,0) 轻松扩大眼位。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 3, y: 0),
                    label: "若错走右侧 (3,0)",
                    refutationMoves: [BoardPoint(x: 1, y: 0)],
                    explanation: "白棋占领 (1,0) 后边角空间宽敞。"
                )
            ]
        ),
        TsumegoPuzzle(
            id: "tsumego-60-monkey-jump-capture",
            title: "第 60 题 · 大猿伸腿收官手筋",
            difficulty: "进阶",
            goal: "黑先深入一路先手搜刮并联络",
            hint: "己方右侧二路有强援，黑 1 从 (3,0) 一路大飞跳入，白挡则黑轻松连回！",
            blackStones: [
                BoardPoint(x: 5, y: 1), BoardPoint(x: 5, y: 2),
                BoardPoint(x: 5, y: 3), BoardPoint(x: 6, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 2, y: 1), BoardPoint(x: 2, y: 2), BoardPoint(x: 2, y: 3),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 3, y: 3), BoardPoint(x: 3, y: 1)
            ],
            solutionMoves: [
                BoardPoint(x: 3, y: 0),
                BoardPoint(x: 2, y: 0),
                BoardPoint(x: 4, y: 0)
            ],
            followupMoves: [],
            stepExplanations: [
                "黑 1 施展「大猿伸腿」深入一路 (3,0)！",
                "白 2 只好在 (2,0) 挡住防止黑棋继续往左搜刮。",
                "黑 3 冷静在 (4,0) 虎住连回右侧强援，大获全胜！"
            ],
            whySolutionWorks: "二路有强援时，一路「大猿伸腿」能先手深入对方边空数路并安然连回，是收官阶段极高效率的手筋。",
            whyOthersFail: "若黑只在 (4,0) 退缩爬行，白棋在 (3,0) 挡住即可多守住数目边空。",
            wrongBranches: [
                PuzzleWrongBranch(
                    wrongMove: BoardPoint(x: 4, y: 0),
                    label: "若保守退在 (4,0)",
                    refutationMoves: [BoardPoint(x: 3, y: 0)],
                    explanation: "白棋直接在 (3,0) 挡住，白白损失了大量一路边空。"
                )
            ]
        )
    ]
}
