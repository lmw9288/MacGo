import Foundation

public struct JosekiInfo: Equatable, Sendable {
    public let title: String
    public let description: String

    public init(title: String, description: String) {
        self.title = title
        self.description = description
    }
}

public enum OpeningBook {
    /// Identifies the active opening or corner joseki pattern for display during play/replay.
    public static func identifyCurrentJoseki(
        board: GoBoard,
        lastMove: BoardPoint?,
        moveCount: Int
    ) -> JosekiInfo? {
        let size = board.size
        guard moveCount > 0, moveCount <= (size == 19 ? 40 : (size == 13 ? 28 : 14)) else {
            return nil
        }

        if size == 9 {
            if let last = lastMove, last == BoardPoint(x: 4, y: 4) {
                return JosekiInfo(
                    title: "九路天元开局",
                    description: "占据九路盘正中天元，辐射四方，适合主动引导全盘战斗。"
                )
            }
            if let last = lastMove, BoardSize.small.starPoints.contains(last) {
                return JosekiInfo(
                    title: "九路星位占角",
                    description: "在九路盘三三/星位先占要津，兼顾角空与向中腹出头。"
                )
            }
            return nil
        }

        let cornerTransforms: [(Int, Int) -> BoardPoint] = [
            { dx, dy in BoardPoint(x: dx, y: dy) },
            { dx, dy in BoardPoint(x: size - 1 - dx, y: dy) },
            { dx, dy in BoardPoint(x: dx, y: size - 1 - dy) },
            { dx, dy in BoardPoint(x: size - 1 - dx, y: size - 1 - dy) }
        ]

        let span = min(8, size / 2)
        var bestMatch: (priority: Int, info: JosekiInfo)?

        func recordMatch(_ priority: Int, _ title: String, _ desc: String, touchesLast: Bool) {
            let effectivePriority = touchesLast ? priority + 100 : priority
            if bestMatch == nil || effectivePriority > bestMatch!.priority {
                bestMatch = (effectivePriority, JosekiInfo(title: title, description: desc))
            }
        }

        for transform in cornerTransforms {
            for transposed in [false, true] {
                func pt(_ a: Int, _ b: Int) -> BoardPoint {
                    transposed ? transform(b, a) : transform(a, b)
                }

                var inCornerLast = false
                var cornerCount = 0
                for a in 0..<span {
                    for b in 0..<span {
                        let p = pt(a, b)
                        if board[p] != nil { cornerCount += 1 }
                        if lastMove == p { inCornerLast = true }
                    }
                }
                guard cornerCount > 0 else { continue }

                // 1. 3-3 Invasion under Star Point
                if let star = board[pt(3, 3)], let inv = board[pt(2, 2)], star != inv {
                    if board[pt(3, 2)] == star && board[pt(2, 3)] == inv {
                        recordMatch(
                            90,
                            "星位点三三定式",
                            "入侵方深入三三夺取角地，守方外挡连扳取厚势，属于实地与外势的经典转换。",
                            touchesLast: inCornerLast
                        )
                    } else {
                        recordMatch(
                            85,
                            "星位点三三",
                            "直接点入星位下方三三抢占角空，守方通常选择外挡并借势走厚。",
                            touchesLast: inCornerLast
                        )
                    }
                }

                // 2. Star Point + Knight's Approach (5,2)
                if let star = board[pt(3, 3)], let app = board[pt(5, 2)], star != app {
                    if board[pt(2, 5)] == star {
                        recordMatch(
                            82,
                            "星位小飞挂·单关守角",
                            "面对小飞挂角，守方一间跳（单关）稳健护角，双方步调均衡。",
                            touchesLast: inCornerLast
                        )
                    } else if board[pt(4, 2)] == star {
                        recordMatch(
                            82,
                            "星位小飞挂·尖顶定式",
                            "守方二路尖顶强硬顶住挂角一子，常接续跳起或拆边展开紧凑战斗。",
                            touchesLast: inCornerLast
                        )
                    } else if board[pt(5, 3)] == star {
                        recordMatch(
                            82,
                            "星位小飞挂·外靠定式",
                            "守方外靠贴身紧逼，意在压低挂角方或借势筑起外势。",
                            touchesLast: inCornerLast
                        )
                    } else if size >= 13, board[pt(7, 2)] == star {
                        recordMatch(
                            80,
                            "星位小飞挂·一间低夹",
                            "守方以一间低夹反攻挂角一子，局部常演变为分投或点三三定式。",
                            touchesLast: inCornerLast
                        )
                    } else {
                        recordMatch(
                            72,
                            "星位小飞挂",
                            "经典挂角手筋，向角部星位施压并试探对方选择守角、尖顶还是夹击。",
                            touchesLast: inCornerLast
                        )
                    }
                }

                // 3. Komoku (2,3) enclosures & approach
                if let komoku = board[pt(2, 3)] {
                    if board[pt(4, 2)] == komoku {
                        recordMatch(
                            75,
                            "小目小飞守角（无忧角）",
                            "俗称“无忧角”，角部防守极度稳固，对手几乎没有直接入侵手段。",
                            touchesLast: inCornerLast
                        )
                    } else if board[pt(5, 2)] == komoku {
                        recordMatch(
                            74,
                            "小目大飞守角",
                            "大飞守角兼顾角地与边路发展，棋形轻快开阔。",
                            touchesLast: inCornerLast
                        )
                    } else if let opp = board[pt(4, 2)], opp != komoku {
                        recordMatch(
                            70,
                            "小目小飞挂",
                            "针对小目的标准小飞挂角，常见应手为小飞应、二间高夹或托退定式。",
                            touchesLast: inCornerLast
                        )
                    }
                }

                // 4. Basic corner occupation
                if cornerCount == 1 {
                    if board[pt(3, 3)] != nil {
                        recordMatch(
                            40,
                            "星位占角",
                            "四四星位兼顾实地与外势，向两边和中腹发展的弹性最大。",
                            touchesLast: inCornerLast
                        )
                    } else if board[pt(2, 3)] != nil {
                        recordMatch(
                            38,
                            "小目占角",
                            "三四小目偏重角部实地，后续常配合小飞或大飞守角。",
                            touchesLast: inCornerLast
                        )
                    }
                }
            }
        }

        return bestMatch?.info
    }
    /// Returns bonus prior scores for legal opening/joseki moves on the current board.
    /// Works across 9x9, 13x13, and 19x19 by evaluating each of the 4 corners symmetrically.
    public static func josekiBonuses(board: GoBoard, color: StoneColor, moveCount: Int) -> [BoardPoint: Double] {
        let size = board.size
        guard moveCount < (size == 19 ? 24 : (size == 13 ? 16 : 10)) else {
            return [:]
        }

        var bonuses: [BoardPoint: Double] = [:]

        if size == 9 {
            addNineByNineOpenings(board: board, moveCount: moveCount, into: &bonuses)
            return bonuses
        }

        // Evaluate all 4 corners in canonical local coordinates (0..6, 0..6) from corner (0,0)
        // Corner transforms: (dx, dy) -> board (x, y)
        let cornerTransforms: [(Int, Int) -> BoardPoint] = [
            { dx, dy in BoardPoint(x: dx, y: dy) },
            { dx, dy in BoardPoint(x: size - 1 - dx, y: dy) },
            { dx, dy in BoardPoint(x: dx, y: size - 1 - dy) },
            { dx, dy in BoardPoint(x: size - 1 - dx, y: size - 1 - dy) }
        ]

        let opp = color.opposite
        let span = min(7, size / 2)

        for transform in cornerTransforms {
            // Check both orientations (normal and transposed dx<->dy) for 8-fold symmetry
            for transposed in [false, true] {
                func pt(_ a: Int, _ b: Int) -> BoardPoint {
                    transposed ? transform(b, a) : transform(a, b)
                }

                // Count stones in this corner quadrant
                var cornerStones = 0
                for a in 0..<span {
                    for b in 0..<span {
                        if board[pt(a, b)] != nil { cornerStones += 1 }
                    }
                }

                // 1. Empty corner: favor Star Point (3,3) and Komoku (2,3) / (3,2)
                if cornerStones == 0 {
                    addBonus(pt(3, 3), 5.5, board: board, color: color, into: &bonuses)
                    addBonus(pt(2, 3), 4.8, board: board, color: color, into: &bonuses)
                    continue
                }

                // 2. Single stone in corner at Star Point (3,3)
                if cornerStones == 1, let c = board[pt(3, 3)] {
                    if c == color {
                        // Our star point -> enclosure (shimari) or nearby extension
                        addBonus(pt(5, 2), 3.6, board: board, color: color, into: &bonuses)
                        addBonus(pt(2, 5), 3.6, board: board, color: color, into: &bonuses)
                    } else {
                        // Opponent star point -> knight's approach (kakari) or 3-3 invasion
                        addBonus(pt(5, 2), 5.8, board: board, color: color, into: &bonuses)
                        addBonus(pt(2, 5), 5.8, board: board, color: color, into: &bonuses)
                        addBonus(pt(2, 2), 4.6, board: board, color: color, into: &bonuses)
                    }
                }

                // 3. Single stone in corner at Komoku (2,3)
                if cornerStones == 1, board[pt(2, 3)] == color {
                    // Knight's enclosure (4,2) or large knight's enclosure (5,2)
                    addBonus(pt(4, 2), 4.8, board: board, color: color, into: &bonuses)
                    addBonus(pt(5, 2), 4.2, board: board, color: color, into: &bonuses)
                }
                if cornerStones == 1, board[pt(2, 3)] == opp {
                    // Approach opponent Komoku at (4,2) or (2,5)
                    addBonus(pt(4, 2), 5.2, board: board, color: color, into: &bonuses)
                    addBonus(pt(2, 5), 5.0, board: board, color: color, into: &bonuses)
                }

                // 4. Star point (3,3) approached by knight's move (5,2)
                if board[pt(3, 3)] == color && board[pt(5, 2)] == opp && cornerStones == 2 {
                    // Standard responses: knight's defense (2,5), kick (4,2), attach-pull (5,3), or one-space pincer (7,2)
                    addBonus(pt(2, 5), 6.2, board: board, color: color, into: &bonuses)
                    addBonus(pt(4, 2), 5.8, board: board, color: color, into: &bonuses)
                    addBonus(pt(5, 3), 5.4, board: board, color: color, into: &bonuses)
                    if size >= 13 {
                        addBonus(pt(7, 2), 5.0, board: board, color: color, into: &bonuses)
                    }
                }

                // 5. 3-3 invasion under Star Point: our (3,3) vs opponent (2,2)
                if board[pt(3, 3)] == color && board[pt(2, 2)] == opp {
                    // Block at (3,2) or (2,3)
                    if board[pt(3, 2)] == nil && board[pt(2, 3)] == nil {
                        addBonus(pt(3, 2), 7.5, board: board, color: color, into: &bonuses)
                        addBonus(pt(2, 3), 7.5, board: board, color: color, into: &bonuses)
                    } else if board[pt(3, 2)] == color && board[pt(2, 3)] == opp {
                        // Extend / hane along 4th line (4,2)
                        addBonus(pt(4, 2), 6.8, board: board, color: color, into: &bonuses)
                    }
                }

                // 6. Opponent blocked 3-3 invasion: our (2,2) vs opp (3,3) & (3,2)
                if board[pt(2, 2)] == color && board[pt(3, 3)] == opp && board[pt(3, 2)] == opp {
                    if board[pt(2, 3)] == nil {
                        addBonus(pt(2, 3), 7.2, board: board, color: color, into: &bonuses)
                    }
                }
            }
        }

        return bonuses
    }

    private static func addNineByNineOpenings(board: GoBoard, moveCount: Int, into bonuses: inout [BoardPoint: Double]) {
        if moveCount == 0 {
            bonuses[BoardPoint(x: 4, y: 4)] = 6.5 // Tengen
            bonuses[BoardPoint(x: 2, y: 2)] = 5.0
            bonuses[BoardPoint(x: 6, y: 2)] = 5.0
            bonuses[BoardPoint(x: 2, y: 6)] = 5.0
            bonuses[BoardPoint(x: 6, y: 6)] = 5.0
        } else if moveCount < 6 {
            let keyPoints = [
                BoardPoint(x: 4, y: 4),
                BoardPoint(x: 2, y: 2), BoardPoint(x: 6, y: 2),
                BoardPoint(x: 2, y: 6), BoardPoint(x: 6, y: 6),
                BoardPoint(x: 4, y: 2), BoardPoint(x: 2, y: 4),
                BoardPoint(x: 6, y: 4), BoardPoint(x: 4, y: 6)
            ]
            for pt in keyPoints where board[pt] == nil {
                bonuses[pt, default: 0] += 3.2
            }
        }
    }

    private static func addBonus(
        _ pt: BoardPoint,
        _ value: Double,
        board: GoBoard,
        color: StoneColor,
        into bonuses: inout [BoardPoint: Double]
    ) {
        guard board.isValid(pt), board[pt] == nil else { return }
        bonuses[pt] = max(bonuses[pt] ?? 0, value)
    }
}
