import Foundation

public enum OpeningBook {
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
