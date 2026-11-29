import Foundation

public struct GoBoard: Equatable, Sendable {
    public let size: Int
    public private(set) var grid: [StoneColor?]
    public private(set) var koPoint: BoardPoint?
    public private(set) var blackCaptures: Int = 0
    public private(set) var whiteCaptures: Int = 0

    public init(size: Int) {
        self.size = size
        self.grid = Array(repeating: nil, count: size * size)
    }

    @inline(__always)
    public func index(for point: BoardPoint) -> Int {
        point.y * size + point.x
    }

    @inline(__always)
    public func point(for index: Int) -> BoardPoint {
        BoardPoint(x: index % size, y: index / size)
    }

    @inline(__always)
    public func isValid(_ point: BoardPoint) -> Bool {
        point.x >= 0 && point.x < size && point.y >= 0 && point.y < size
    }

    public subscript(point: BoardPoint) -> StoneColor? {
        guard isValid(point) else { return nil }
        return grid[index(for: point)]
    }

    public func neighbors(of index: Int) -> [Int] {
        let x = index % size
        let y = index / size
        var result: [Int] = []
        result.reserveCapacity(4)
        if x > 0 { result.append(index - 1) }
        if x + 1 < size { result.append(index + 1) }
        if y > 0 { result.append(index - size) }
        if y + 1 < size { result.append(index + size) }
        return result
    }

    public func groupAndLiberties(at startIndex: Int) -> (stones: [Int], liberties: Set<Int>) {
        guard let color = grid[startIndex] else { return ([], []) }
        let total = size * size
        var visited = Array(repeating: false, count: total)
        var libSeen = Array(repeating: false, count: total)
        var stones: [Int] = []
        stones.reserveCapacity(16)
        var liberties = Set<Int>()
        var stack: [Int] = [startIndex]
        stack.reserveCapacity(16)
        visited[startIndex] = true

        while let current = stack.popLast() {
            stones.append(current)
            let x = current % size
            let y = current / size

            if x > 0 {
                let nb = current - 1
                if let nbColor = grid[nb] {
                    if nbColor == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
                } else if !libSeen[nb] {
                    libSeen[nb] = true; liberties.insert(nb)
                }
            }
            if x + 1 < size {
                let nb = current + 1
                if let nbColor = grid[nb] {
                    if nbColor == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
                } else if !libSeen[nb] {
                    libSeen[nb] = true; liberties.insert(nb)
                }
            }
            if y > 0 {
                let nb = current - size
                if let nbColor = grid[nb] {
                    if nbColor == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
                } else if !libSeen[nb] {
                    libSeen[nb] = true; liberties.insert(nb)
                }
            }
            if y + 1 < size {
                let nb = current + size
                if let nbColor = grid[nb] {
                    if nbColor == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
                } else if !libSeen[nb] {
                    libSeen[nb] = true; liberties.insert(nb)
                }
            }
        }
        return (stones, liberties)
    }

    /// Fast boolean liberty check without allocating a Set.
    @inline(__always)
    public func hasAnyLiberty(at startIndex: Int) -> Bool {
        guard let color = grid[startIndex] else { return false }
        let total = size * size
        var visited = Array(repeating: false, count: total)
        var stack: [Int] = [startIndex]
        stack.reserveCapacity(16)
        visited[startIndex] = true

        while let current = stack.popLast() {
            let x = current % size
            let y = current / size
            if x > 0 {
                let nb = current - 1
                if grid[nb] == nil { return true }
                if grid[nb] == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
            }
            if x + 1 < size {
                let nb = current + 1
                if grid[nb] == nil { return true }
                if grid[nb] == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
            }
            if y > 0 {
                let nb = current - size
                if grid[nb] == nil { return true }
                if grid[nb] == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
            }
            if y + 1 < size {
                let nb = current + size
                if grid[nb] == nil { return true }
                if grid[nb] == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
            }
        }
        return false
    }

    public func libertyCount(at point: BoardPoint) -> Int {
        guard isValid(point) else { return 0 }
        return groupAndLiberties(at: index(for: point)).liberties.count
    }

    public func groupPointsAndLiberties(at point: BoardPoint) -> (stones: [BoardPoint], liberties: [BoardPoint])? {
        guard isValid(point) else { return nil }
        let idx = index(for: point)
        guard grid[idx] != nil else { return nil }
        let (stoneIndices, libIndices) = groupAndLiberties(at: idx)
        return (
            stoneIndices.map { self.point(for: $0) },
            libIndices.map { self.point(for: $0) }
        )
    }

    public func isLegalMove(at point: BoardPoint, color: StoneColor) -> Bool {
        validateMove(at: point, color: color) == nil
    }

    public func validateMove(at point: BoardPoint, color: StoneColor) -> GoRuleError? {
        guard isValid(point) else { return .outOfBounds }
        let idx = index(for: point)
        guard grid[idx] == nil else { return .occupied }
        if koPoint == point { return .koViolation }

        var testBoard = self
        testBoard.grid[idx] = color

        let opp = color.opposite
        var capturedAny = false
        for nb in testBoard.neighbors(of: idx) where testBoard.grid[nb] == opp {
            if !testBoard.hasAnyLiberty(at: nb) {
                capturedAny = true
                break
            }
        }

        if !capturedAny {
            if !testBoard.hasAnyLiberty(at: idx) {
                return .suicide
            }
        }
        return nil
    }

    @discardableResult
    public mutating func play(at point: BoardPoint, color: StoneColor) throws -> Int {
        if let err = validateMove(at: point, color: color) {
            throw err
        }
        let idx = index(for: point)
        grid[idx] = color

        let opp = color.opposite
        var capturedIndices: [Int] = []
        var checked = Set<Int>()

        for nb in neighbors(of: idx) where grid[nb] == opp && !checked.contains(nb) {
            let (group, libs) = groupAndLiberties(at: nb)
            for s in group { checked.insert(s) }
            if libs.isEmpty {
                capturedIndices.append(contentsOf: group)
            }
        }

        for cap in capturedIndices {
            grid[cap] = nil
        }

        if color == .black {
            blackCaptures += capturedIndices.count
        } else {
            whiteCaptures += capturedIndices.count
        }

        if capturedIndices.count == 1 {
            let (selfGroup, selfLibs) = groupAndLiberties(at: idx)
            if selfGroup.count == 1 && selfLibs.count == 1 {
                koPoint = self.point(for: capturedIndices[0])
            } else {
                koPoint = nil
            }
        } else {
            koPoint = nil
        }

        return capturedIndices.count
    }

    public mutating func clearKo() {
        koPoint = nil
    }

    public mutating func placeHandicapStone(at point: BoardPoint) {
        guard isValid(point) else { return }
        grid[index(for: point)] = .black
    }

    public mutating func placeSetupStone(at point: BoardPoint, color: StoneColor) {
        guard isValid(point) else { return }
        grid[index(for: point)] = color
    }

    /// Returns all points belonging to groups currently in atari (1 liberty).
    public func atariPoints() -> Set<BoardPoint> {
        let total = size * size
        var checked = Array(repeating: false, count: total)
        var result = Set<BoardPoint>()
        for i in 0..<total where grid[i] != nil && !checked[i] {
            let (stones, libs) = groupAndLiberties(at: i)
            for s in stones { checked[s] = true }
            if libs.count == 1 {
                for s in stones {
                    result.insert(point(for: s))
                }
            }
        }
        return result
    }

    public func legalMoves(for color: StoneColor) -> [BoardPoint] {
        var moves: [BoardPoint] = []
        moves.reserveCapacity(size * size / 2)
        for i in 0..<(size * size) where grid[i] == nil {
            let p = point(for: i)
            if isLegalMove(at: p, color: color) {
                moves.append(p)
            }
        }
        return moves
    }

    public func isTrueEye(at point: BoardPoint, for color: StoneColor) -> Bool {
        guard isValid(point) else { return false }
        let idx = index(for: point)
        guard grid[idx] == nil else { return false }
        for nb in neighbors(of: idx) {
            if grid[nb] != color { return false }
        }
        var enemyDiag = 0
        var offBoardDiag = 0
        for dx in [-1, 1] {
            for dy in [-1, 1] {
                let diag = BoardPoint(x: point.x + dx, y: point.y + dy)
                if !isValid(diag) {
                    offBoardDiag += 1
                } else if grid[index(for: diag)] == color.opposite {
                    enemyDiag += 1
                }
            }
        }
        if offBoardDiag > 0 {
            return enemyDiag == 0
        }
        return enemyDiag <= 1
    }

    public func chineseScore(komi: Double, deadStones: Set<BoardPoint> = []) -> ScoreSummary {
        var working = grid
        for dead in deadStones where isValid(dead) {
            working[index(for: dead)] = nil
        }

        var blackScore = 0
        var whiteScore = 0
        var visited = Array(repeating: false, count: size * size)

        for i in 0..<(size * size) {
            if let stone = working[i] {
                if stone == .black { blackScore += 1 }
                else { whiteScore += 1 }
                continue
            }
            if visited[i] { continue }

            var regionCount = 0
            var touchesBlack = false
            var touchesWhite = false
            var stack = [i]
            visited[i] = true

            while let curr = stack.popLast() {
                regionCount += 1
                for nb in neighbors(of: curr) {
                    if let c = working[nb] {
                        if c == .black { touchesBlack = true }
                        else { touchesWhite = true }
                    } else if !visited[nb] {
                        visited[nb] = true
                        stack.append(nb)
                    }
                }
            }

            if touchesBlack && !touchesWhite {
                blackScore += regionCount
            } else if touchesWhite && !touchesBlack {
                whiteScore += regionCount
            }
        }

        return ScoreSummary(
            blackStonesAndTerritory: Double(blackScore),
            whiteStonesAndTerritory: Double(whiteScore),
            komi: komi
        )
    }
}
