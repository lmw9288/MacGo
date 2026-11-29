import Foundation

public struct TsumegoPuzzle: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let difficulty: String
    public let goal: String
    public let hint: String
    public let blackStones: [BoardPoint]
    public let whiteStones: [BoardPoint]
    /// Alternating moves starting with Black: [B1, W1, B2, ...]
    public let solutionMoves: [BoardPoint]

    public init(
        id: String,
        title: String,
        difficulty: String,
        goal: String,
        hint: String,
        blackStones: [BoardPoint],
        whiteStones: [BoardPoint],
        solutionMoves: [BoardPoint]
    ) {
        self.id = id
        self.title = title
        self.difficulty = difficulty
        self.goal = goal
        self.hint = hint
        self.blackStones = blackStones
        self.whiteStones = whiteStones
        self.solutionMoves = solutionMoves
    }

    public func initialGame() -> GoGame {
        var game = GoGame(boardSize: .small, komi: 7.5)
        // Place setup stones directly via a custom helper or alternating? Use GoBoard setup!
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
            hint: "白角只剩最后两口气，从外侧紧气还是直接叫吃？",
            blackStones: [BoardPoint(x: 1, y: 0), BoardPoint(x: 2, y: 1)],
            whiteStones: [BoardPoint(x: 0, y: 0), BoardPoint(x: 0, y: 1), BoardPoint(x: 1, y: 1)],
            solutionMoves: [BoardPoint(x: 0, y: 2)]
        ),
        TsumegoPuzzle(
            id: "tsumego-2-double-atari",
            title: "第 2 题 · 双打吃",
            difficulty: "入门",
            goal: "黑先吃子",
            hint: "找一个同时让两块白棋都只剩 1 口气的交叉点。",
            blackStones: [
                BoardPoint(x: 2, y: 2), BoardPoint(x: 4, y: 2),
                BoardPoint(x: 3, y: 4), BoardPoint(x: 1, y: 3)
            ],
            whiteStones: [
                BoardPoint(x: 2, y: 3), BoardPoint(x: 4, y: 3),
                BoardPoint(x: 3, y: 1)
            ],
            solutionMoves: [BoardPoint(x: 3, y: 3)]
        ),
        TsumegoPuzzle(
            id: "tsumego-3-snapback",
            title: "第 3 题 · 倒扑",
            difficulty: "入门",
            goal: "黑先吃白",
            hint: "先送一子让白棋提掉，再反提白棋整块！",
            blackStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 1, y: 3),
                BoardPoint(x: 0, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 0, y: 0), BoardPoint(x: 1, y: 1),
                BoardPoint(x: 1, y: 2)
            ],
            solutionMoves: [BoardPoint(x: 0, y: 1)]
        ),
        TsumegoPuzzle(
            id: "tsumego-4-net",
            title: "第 4 题 · 枷吃（门吃）",
            difficulty: "入门",
            goal: "黑先吃白",
            hint: "从上方虚罩一子，白棋往哪边都逃不掉。",
            blackStones: [
                BoardPoint(x: 2, y: 3), BoardPoint(x: 4, y: 3),
                BoardPoint(x: 3, y: 5)
            ],
            whiteStones: [
                BoardPoint(x: 3, y: 3), BoardPoint(x: 3, y: 4)
            ],
            solutionMoves: [BoardPoint(x: 3, y: 2)]
        ),
        TsumegoPuzzle(
            id: "tsumego-5-make-two-eyes",
            title: "第 5 题 · 点眼做活（直三）",
            difficulty: "入门",
            goal: "黑先做活",
            hint: "直三的要点在正中间！",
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
            solutionMoves: [BoardPoint(x: 2, y: 0)]
        ),
        TsumegoPuzzle(
            id: "tsumego-6-kill-three",
            title: "第 6 题 · 破眼杀棋（直三点杀）",
            difficulty: "进阶",
            goal: "黑先杀白",
            hint: "敌之要点即我之要点，抢占直三正中！",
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
            solutionMoves: [BoardPoint(x: 2, y: 0)]
        ),
        TsumegoPuzzle(
            id: "tsumego-7-connect-under",
            title: "第 7 题 · 一路渡过联络",
            difficulty: "进阶",
            goal: "黑先联络",
            hint: "从一路小尖或扳渡过，把两块黑棋连成一片。",
            blackStones: [
                BoardPoint(x: 1, y: 1), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 4, y: 1), BoardPoint(x: 5, y: 1)
            ],
            whiteStones: [
                BoardPoint(x: 3, y: 1), BoardPoint(x: 2, y: 2),
                BoardPoint(x: 3, y: 2), BoardPoint(x: 4, y: 2)
            ],
            solutionMoves: [BoardPoint(x: 3, y: 0)]
        ),
        TsumegoPuzzle(
            id: "tsumego-8-throw-in-false-eye",
            title: "第 8 题 · 扑破假眼",
            difficulty: "进阶",
            goal: "黑先破眼",
            hint: "在角部一路打入或扑，让白棋的角眼变成假眼。",
            blackStones: [
                BoardPoint(x: 2, y: 0), BoardPoint(x: 2, y: 1),
                BoardPoint(x: 1, y: 2), BoardPoint(x: 0, y: 2)
            ],
            whiteStones: [
                BoardPoint(x: 1, y: 0), BoardPoint(x: 1, y: 1),
                BoardPoint(x: 0, y: 1)
            ],
            solutionMoves: [BoardPoint(x: 0, y: 0)]
        )
    ]
}
