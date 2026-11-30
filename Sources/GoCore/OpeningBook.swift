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
    /// Identifies the active opening fuseki or corner joseki pattern for display during play/replay.
    public static func identifyCurrentJoseki(
        board: GoBoard,
        lastMove: BoardPoint?,
        moveCount: Int
    ) -> JosekiInfo? {
        let size = board.size
        guard moveCount > 0, moveCount <= (size == 19 ? 48 : (size == 13 ? 32 : 16)) else {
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

        if size == 13, moveCount <= 12 {
            if let last = lastMove, last == BoardPoint(x: 6, y: 6) {
                return JosekiInfo(
                    title: "十三路天元开局",
                    description: "十三路盘中抢占中心天元，兼具取势与呼应边角的能力。"
                )
            }
        }

        // Check whole-board Fuseki on 19x19 first if moveCount <= 16
        if size == 19, moveCount <= 16, let fuseki = identifyWholeBoardFuseki(board: board) {
            // Only return corner joseki if a real multi-stone corner joseki (priority >= 170 with last-move match) just happened
            if let corner = identifyCornerJoseki(board: board, lastMove: lastMove, size: size),
               corner.priority >= 170 {
                return corner.info
            }
            return fuseki
        }

        return identifyCornerJoseki(board: board, lastMove: lastMove, size: size)?.info
    }

    private static func identifyWholeBoardFuseki(board: GoBoard) -> JosekiInfo? {
        // 1. Check Sanrensei (three star points along one side) on any of the 4 sides
        let sides: [[BoardPoint]] = [
            [BoardPoint(x: 3, y: 3), BoardPoint(x: 9, y: 3), BoardPoint(x: 15, y: 3)],
            [BoardPoint(x: 3, y: 15), BoardPoint(x: 9, y: 15), BoardPoint(x: 15, y: 15)],
            [BoardPoint(x: 3, y: 3), BoardPoint(x: 3, y: 9), BoardPoint(x: 3, y: 15)],
            [BoardPoint(x: 15, y: 3), BoardPoint(x: 15, y: 9), BoardPoint(x: 15, y: 15)]
        ]
        for side in sides {
            if let c = board[side[0]], board[side[1]] == c, board[side[2]] == c {
                return JosekiInfo(
                    title: "三连星布局（宇宙流）",
                    description: "\(c.displayName)连占边角三颗星位，构筑宏大模样，志在经营中腹外势。"
                )
            }
        }

        // 2. Check Chinese Fuseki / Mini-Chinese / Kobayashi along all 8 symmetries
        let size = board.size
        let cornerTransforms: [(Int, Int) -> BoardPoint] = [
            { x, y in BoardPoint(x: x, y: y) },
            { x, y in BoardPoint(x: size - 1 - x, y: y) },
            { x, y in BoardPoint(x: x, y: size - 1 - y) },
            { x, y in BoardPoint(x: size - 1 - x, y: size - 1 - y) }
        ]
        for t in cornerTransforms {
            for swapXY in [false, true] {
                func p(_ a: Int, _ b: Int) -> BoardPoint { swapXY ? t(b, a) : t(a, b) }
                if let c = board[p(15, 3)], (board[p(15, 16)] == c || board[p(16, 15)] == c) {
                    if board[p(16, 10)] == c || board[p(16, 9)] == c || board[p(15, 10)] == c {
                        return JosekiInfo(
                            title: "中国流 / 迷你中国流布局",
                            description: "\(c.displayName)以星位、小目配合三路高位边星筑阵，兼顾实利、守空与攻防主动权。"
                        )
                    }
                    if board[p(9, 15)] == c || board[p(9, 16)] == c || board[p(10, 15)] == c || board[p(10, 16)] == c {
                        return JosekiInfo(
                            title: "小林流布局",
                            description: "\(c.displayName)以星位配对角小目加边路三/四路大拆，构筑实地与厚势均衡的现代阵型。"
                        )
                    }
                }
            }
        }

        // 3. Check Two-Star Fuseki (二连星)
        let twoStars: [(BoardPoint, BoardPoint)] = [
            (BoardPoint(x: 3, y: 3), BoardPoint(x: 15, y: 3)),
            (BoardPoint(x: 3, y: 15), BoardPoint(x: 15, y: 15)),
            (BoardPoint(x: 3, y: 3), BoardPoint(x: 3, y: 15)),
            (BoardPoint(x: 15, y: 3), BoardPoint(x: 15, y: 15))
        ]
        for (s1, s2) in twoStars {
            if let c = board[s1], board[s2] == c {
                return JosekiInfo(
                    title: "二连星布局",
                    description: "\(c.displayName)连占同边两角星位，行棋速度快、方向灵活，适合随时挂角或分投。"
                )
            }
        }

        // 4. Check Facing Komoku (向小目) & Misaligned Komoku (错小目)
        for t in cornerTransforms {
            for swapXY in [false, true] {
                func p(_ a: Int, _ b: Int) -> BoardPoint { swapXY ? t(b, a) : t(a, b) }
                if let c = board[p(16, 3)], board[p(16, 15)] == c {
                    return JosekiInfo(
                        title: "错小目布局",
                        description: "\(c.displayName)分占两角错向小目，攻防均衡且利于边路双翼扩张，现代与经典棋手均爱用。"
                    )
                }
                if let c = board[p(15, 2)], board[p(15, 16)] == c {
                    return JosekiInfo(
                        title: "向小目布局",
                        description: "\(c.displayName)两侧小目相对呼应，极度重视边路方向配合与急所先手。"
                    )
                }
            }
        }

        return nil
    }

    private static func identifyCornerJoseki(
        board: GoBoard,
        lastMove: BoardPoint?,
        size: Int
    ) -> (priority: Int, info: JosekiInfo)? {
        let cornerTransforms: [(Int, Int) -> BoardPoint] = [
            { dx, dy in BoardPoint(x: dx, y: dy) },
            { dx, dy in BoardPoint(x: size - 1 - dx, y: dy) },
            { dx, dy in BoardPoint(x: dx, y: size - 1 - dy) },
            { dx, dy in BoardPoint(x: size - 1 - dx, y: size - 1 - dy) }
        ]

        let span = min(9, size / 2 + 1)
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
                        if board.isValid(p) {
                            if board[p] != nil { cornerCount += 1 }
                            if lastMove == p { inCornerLast = true }
                        }
                    }
                }
                guard cornerCount > 0 else { continue }

                // 1. Star Point (3,3) patterns
                if let star = board[pt(3, 3)] {
                    let opp = star.opposite

                    // 3-3 invasion
                    if board[pt(2, 2)] == opp {
                        if board[pt(3, 2)] == star && board[pt(2, 3)] == opp {
                            recordMatch(92, "星位点三三定式", "入侵方深入三三夺取角地，守方外挡连扳取厚势，属于实地与外势的经典转换。", touchesLast: inCornerLast)
                        } else {
                            recordMatch(86, "星位点三三", "直接点入星位下方三三抢占角空，守方通常选择外挡并借势走厚。", touchesLast: inCornerLast)
                        }
                    }

                    // Double wing (双飞燕)
                    if board[pt(5, 2)] == opp && board[pt(2, 5)] == opp {
                        recordMatch(90, "星位双飞燕", "两侧同时小飞挂逼迫星位一子，守方常点入三三或跨出反击，局面变化极富张力。", touchesLast: inCornerLast)
                    }

                    // Knight's approach (5,2)
                    if board[pt(5, 2)] == opp {
                        if board[pt(2, 5)] == star {
                            recordMatch(84, "星位小飞挂·单关守角", "面对小飞挂角，守方一间跳（单关）稳健护角，双方步调均衡。", touchesLast: inCornerLast)
                        } else if board[pt(4, 2)] == star {
                            recordMatch(84, "星位小飞挂·尖顶定式", "守方二路尖顶强硬顶住挂角一子，常接续跳起或拆边展开紧凑战斗。", touchesLast: inCornerLast)
                        } else if board[pt(5, 3)] == star {
                            recordMatch(84, "星位小飞挂·外靠定式", "守方外靠贴身紧逼，意在压低挂角方或借势筑起外势。", touchesLast: inCornerLast)
                        } else if size >= 13, board[pt(7, 2)] == star {
                            recordMatch(82, "星位小飞挂·一间低夹", "守方以一间低夹反攻挂角一子，局部常演变为分投或点三三定式。", touchesLast: inCornerLast)
                        } else if size >= 13, board[pt(8, 3)] == star {
                            recordMatch(82, "星位小飞挂·二间高夹", "守方二间高夹兼顾外势与反击，现代 AI 对局中十分常见。", touchesLast: inCornerLast)
                        } else {
                            recordMatch(72, "星位小飞挂", "经典挂角手筋，向角部星位施压并试探对方选择守角、尖顶还是夹击。", touchesLast: inCornerLast)
                        }
                    }

                    // One-space high approach (5,3)
                    if board[pt(5, 3)] == opp {
                        if board[pt(4, 3)] == star {
                            recordMatch(83, "星位一间高挂·托退/靠", "面对一间高挂，守方内靠反击，局部常演变成定型转换。", touchesLast: inCornerLast)
                        } else {
                            recordMatch(73, "星位一间高挂", "注重外势与中央联络的高挂手段，常见应手为二路托过或跳守角。", touchesLast: inCornerLast)
                        }
                    }

                    // Large knight's approach (6,2)
                    if board[pt(6, 2)] == opp {
                        recordMatch(71, "星位大飞挂", "步调轻灵的大飞挂角，不急于贴身肉搏，留有后续点三三或拆边的余地。", touchesLast: inCornerLast)
                    }
                }

                // 2. Komoku (2,3) patterns
                if let komoku = board[pt(2, 3)] {
                    let opp = komoku.opposite
                    if board[pt(4, 2)] == komoku {
                        recordMatch(78, "小目小飞守角（无忧角）", "俗称“无忧角”，角部防守极度稳固，对手几乎没有直接入侵手段。", touchesLast: inCornerLast)
                    } else if board[pt(5, 2)] == komoku {
                        recordMatch(76, "小目大飞守角", "大飞守角兼顾角地与边路发展，棋形轻快开阔。", touchesLast: inCornerLast)
                    } else if board[pt(2, 5)] == komoku {
                        recordMatch(75, "小目单关守角", "一间跳稳健守角，着重角部实地与边路呼应。", touchesLast: inCornerLast)
                    } else if board[pt(4, 2)] == opp {
                        if board[pt(2, 4)] == komoku {
                            recordMatch(83, "小目小飞挂·托退定式", "小目最经典的平和定式之一，守方三路托或四路压后各自安顿。", touchesLast: inCornerLast)
                        } else if size >= 13, board[pt(6, 2)] == komoku {
                            recordMatch(81, "小目小飞挂·一间低夹", "小目强硬夹击，直接针对挂角一子展开攻防。", touchesLast: inCornerLast)
                        } else {
                            recordMatch(71, "小目小飞挂", "针对小目的标准小飞挂角，常见应手为小飞应、托退或夹击。", touchesLast: inCornerLast)
                        }
                    } else if board[pt(4, 3)] == opp {
                        recordMatch(72, "小目一间高挂", "对小目实施一间高挂，容易引发妖刀定式或大斜定式等复杂变化。", touchesLast: inCornerLast)
                    } else if board[pt(5, 3)] == opp {
                        recordMatch(70, "小目大飞挂", "高效率大飞挂角，注重外围发展与轻灵转身。", touchesLast: inCornerLast)
                    }
                }

                // 3. Takamoku (3,4) & Mokuhazushi (2,4)
                if board[pt(3, 4)] != nil && cornerCount <= 2 {
                    recordMatch(45, "高目布局", "四五高目偏重外势与中腹发展，配合边星易形成厚实模样。", touchesLast: inCornerLast)
                }
                if board[pt(2, 4)] != nil && cornerCount <= 2 {
                    recordMatch(44, "目外布局", "三五目外兼顾边路发展与灵活转换，常配合小目或高目呼应。", touchesLast: inCornerLast)
                }

                // 4. Basic single-stone corner occupation
                if cornerCount == 1 {
                    if board[pt(3, 3)] != nil {
                        recordMatch(40, "星位占角", "四四星位兼顾实地与外势，向两边和中腹发展的弹性最大。", touchesLast: inCornerLast)
                    } else if board[pt(2, 3)] != nil {
                        recordMatch(38, "小目占角", "三四小目偏重角部实地，后续常配合小飞或大飞守角。", touchesLast: inCornerLast)
                    } else if board[pt(2, 2)] != nil {
                        recordMatch(36, "三三占角", "直接占据三三稳拿角空，步调扎实，吴清源新布局时代起备受重视。", touchesLast: inCornerLast)
                    }
                }
            }
        }

        return bestMatch
    }

    /// Returns bonus prior scores for legal opening/joseki moves on the current board.
    /// Works across 9x9, 13x13, and 19x19 by evaluating each of the 4 corners symmetrically.
    public static func josekiBonuses(board: GoBoard, color: StoneColor, moveCount: Int) -> [BoardPoint: Double] {
        let size = board.size
        guard moveCount < (size == 19 ? 28 : (size == 13 ? 18 : 10)) else {
            return [:]
        }

        var bonuses: [BoardPoint: Double] = [:]

        if size == 9 {
            addNineByNineOpenings(board: board, moveCount: moveCount, into: &bonuses)
            return bonuses
        }

        let opp = color.opposite
        let span = min(8, size / 2)

        for cornerIdx in 0..<4 {
            let flipX = (cornerIdx & 1) != 0
            let flipY = (cornerIdx & 2) != 0

            var cornerStones = 0
            for dy in 0..<span {
                let by = flipY ? (size - 1 - dy) : dy
                for dx in 0..<span {
                    let bx = flipX ? (size - 1 - dx) : dx
                    if board[BoardPoint(x: bx, y: by)] != nil {
                        cornerStones += 1
                    }
                }
            }

            // 1. Empty corner: check both sym orientations once
            if cornerStones == 0 {
                @inline(__always)
                func rawPt(_ dx: Int, _ dy: Int) -> BoardPoint {
                    BoardPoint(x: flipX ? (size - 1 - dx) : dx, y: flipY ? (size - 1 - dy) : dy)
                }
                addBonus(rawPt(3, 3), 5.6, board: board, color: color, into: &bonuses)
                addBonus(rawPt(2, 3), 5.0, board: board, color: color, into: &bonuses)
                addBonus(rawPt(3, 2), 5.0, board: board, color: color, into: &bonuses)
                continue
            }

            for transposed in [false, true] {
                @inline(__always)
                func pt(_ a: Int, _ b: Int) -> BoardPoint {
                    let dx = transposed ? b : a
                    let dy = transposed ? a : b
                    return BoardPoint(x: flipX ? (size - 1 - dx) : dx, y: flipY ? (size - 1 - dy) : dy)
                }

                // 2. Single stone at Star Point (3,3)
                if cornerStones == 1, let c = board[pt(3, 3)] {
                    if c == color {
                        addBonus(pt(5, 2), 3.8, board: board, color: color, into: &bonuses)
                        addBonus(pt(2, 5), 3.8, board: board, color: color, into: &bonuses)
                    } else {
                        addBonus(pt(5, 2), 5.8, board: board, color: color, into: &bonuses)
                        addBonus(pt(2, 5), 5.8, board: board, color: color, into: &bonuses)
                        addBonus(pt(5, 3), 4.8, board: board, color: color, into: &bonuses)
                        addBonus(pt(2, 2), 4.8, board: board, color: color, into: &bonuses)
                    }
                }

                // 3. Single stone at Komoku (2,3)
                if cornerStones == 1, board[pt(2, 3)] == color {
                    addBonus(pt(4, 2), 5.0, board: board, color: color, into: &bonuses)
                    addBonus(pt(5, 2), 4.4, board: board, color: color, into: &bonuses)
                    addBonus(pt(2, 5), 4.0, board: board, color: color, into: &bonuses)
                }
                if cornerStones == 1, board[pt(2, 3)] == opp {
                    addBonus(pt(4, 2), 5.4, board: board, color: color, into: &bonuses)
                    addBonus(pt(4, 3), 4.6, board: board, color: color, into: &bonuses)
                    addBonus(pt(2, 5), 4.8, board: board, color: color, into: &bonuses)
                }

                // 4. Star point (3,3) approached by knight's move (5,2)
                if board[pt(3, 3)] == color && board[pt(5, 2)] == opp && cornerStones == 2 {
                    addBonus(pt(2, 5), 6.2, board: board, color: color, into: &bonuses)
                    addBonus(pt(4, 2), 5.8, board: board, color: color, into: &bonuses)
                    addBonus(pt(5, 3), 5.4, board: board, color: color, into: &bonuses)
                    if size >= 13 {
                        addBonus(pt(7, 2), 5.1, board: board, color: color, into: &bonuses)
                        addBonus(pt(8, 3), 4.9, board: board, color: color, into: &bonuses)
                    }
                }

                // 5. Komoku (2,3) approached at (4,2)
                if board[pt(2, 3)] == color && board[pt(4, 2)] == opp && cornerStones == 2 {
                    addBonus(pt(2, 4), 5.8, board: board, color: color, into: &bonuses)
                    addBonus(pt(6, 2), 5.2, board: board, color: color, into: &bonuses)
                    if size >= 13 {
                        addBonus(pt(7, 3), 4.8, board: board, color: color, into: &bonuses)
                    }
                }

                // 6. 3-3 invasion under Star Point
                if board[pt(3, 3)] == color && board[pt(2, 2)] == opp {
                    if board[pt(3, 2)] == nil && board[pt(2, 3)] == nil {
                        addBonus(pt(3, 2), 7.5, board: board, color: color, into: &bonuses)
                        addBonus(pt(2, 3), 7.5, board: board, color: color, into: &bonuses)
                    } else if board[pt(3, 2)] == color && board[pt(2, 3)] == opp {
                        addBonus(pt(4, 2), 6.8, board: board, color: color, into: &bonuses)
                    }
                }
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
            bonuses[BoardPoint(x: 4, y: 4)] = 6.5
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
