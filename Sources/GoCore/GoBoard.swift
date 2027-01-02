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

    @inline(__always)
    public func forEachNeighbor(of index: Int, _ body: (Int) -> Void) {
        let x = index % size
        let y = index / size
        if x > 0 { body(index - 1) }
        if x + 1 < size { body(index + 1) }
        if y > 0 { body(index - size) }
        if y + 1 < size { body(index + size) }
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

    /// Fast early-exit stone count and capped liberty count using stack buffers (no heap Array or modulo).
    public func groupSizeAndLibertiesCapped(at startIndex: Int, cap: Int = 4) -> (stones: Int, liberties: Int) {
        guard let color = grid[startIndex] else { return (0, 0) }
        let total = size * size
        precondition(total <= Int(UInt16.max), "Board too large for 16-bit stack indices")

        // bit 0 (0x01) = visited friendly stone; bit 1 (0x02) = counted empty liberty
        return withUnsafeTemporaryAllocation(of: UInt8.self, capacity: total) { flags in
            flags.initialize(repeating: 0)
            return withUnsafeTemporaryAllocation(of: UInt16.self, capacity: total) { stack in
                return grid.withUnsafeBufferPointer { gridPtr in
                    guard let flagsPtr = flags.baseAddress,
                          let stackPtr = stack.baseAddress,
                          let boardPtr = gridPtr.baseAddress else { return (0, 0) }

                    var stoneCount = 0
                    var libCount = 0
                    var sp = 1
                    flagsPtr[startIndex] = 1
                    stackPtr[0] = UInt16(startIndex)

                    @inline(__always)
                    func checkNeighbor(_ nb: Int) -> Bool {
                        if let g = boardPtr[nb] {
                            if g == color && (flagsPtr[nb] & 1) == 0 {
                                flagsPtr[nb] |= 1
                                stackPtr[sp] = UInt16(nb)
                                sp += 1
                            }
                        } else if (flagsPtr[nb] & 2) == 0 {
                            flagsPtr[nb] |= 2
                            libCount += 1
                            if libCount >= cap { return true }
                        }
                        return false
                    }

                    while sp > 0 {
                        sp -= 1
                        let current = Int(stackPtr[sp])
                        stoneCount += 1
                        let y = current / size
                        let x = current - y * size
                        if x > 0, checkNeighbor(current - 1) { return (stoneCount, libCount) }
                        if x + 1 < size, checkNeighbor(current + 1) { return (stoneCount, libCount) }
                        if y > 0, checkNeighbor(current - size) { return (stoneCount, libCount) }
                        if y + 1 < size, checkNeighbor(current + size) { return (stoneCount, libCount) }
                    }
                    return (stoneCount, libCount)
                }
            }
        }
    }

    /// Returns the sole remaining liberty index if the group at `startIndex` has exactly 1 liberty (atari), or `nil` otherwise.
    public func singleLibertyOfAtariGroup(at startIndex: Int) -> Int? {
        guard let color = grid[startIndex] else { return nil }
        let total = size * size
        precondition(total <= Int(UInt16.max), "Board too large for 16-bit stack indices")

        return withUnsafeTemporaryAllocation(of: UInt8.self, capacity: total) { visited in
            visited.initialize(repeating: 0)
            return withUnsafeTemporaryAllocation(of: UInt16.self, capacity: total) { stack in
                return grid.withUnsafeBufferPointer { gridPtr in
                    guard let visitedPtr = visited.baseAddress,
                          let stackPtr = stack.baseAddress,
                          let boardPtr = gridPtr.baseAddress else { return nil }

                    var sp = 1
                    visitedPtr[startIndex] = 1
                    stackPtr[0] = UInt16(startIndex)
                    var singleLib = -1

                    @inline(__always)
                    func checkNeighbor(_ nb: Int) -> Bool {
                        if let g = boardPtr[nb] {
                            if g == color && visitedPtr[nb] == 0 {
                                visitedPtr[nb] = 1
                                stackPtr[sp] = UInt16(nb)
                                sp += 1
                            }
                            return true
                        }
                        if singleLib == -1 {
                            singleLib = nb
                            return true
                        }
                        return singleLib == nb
                    }

                    while sp > 0 {
                        sp -= 1
                        let current = Int(stackPtr[sp])
                        let y = current / size
                        let x = current - y * size
                        if x > 0, !checkNeighbor(current - 1) { return nil }
                        if x + 1 < size, !checkNeighbor(current + 1) { return nil }
                        if y > 0, !checkNeighbor(current - size) { return nil }
                        if y + 1 < size, !checkNeighbor(current + size) { return nil }
                    }
                    return singleLib >= 0 ? singleLib : nil
                }
            }
        }
    }

    /// Computes per-intersection `(stoneCount, cappedLibertyCount)` across the entire board in one linear pass using stack buffers.
    public func computeGroupStats(libertyCap: Int = 4) -> (counts: [Int], liberties: [Int]) {
        let total = size * size
        precondition(total <= Int(UInt16.max), "Board too large for 16-bit stack indices")
        var counts = Array(repeating: 0, count: total)
        var libs = Array(repeating: 0, count: total)

        withUnsafeTemporaryAllocation(of: UInt8.self, capacity: total) { visited in
            visited.initialize(repeating: 0)
            withUnsafeTemporaryAllocation(of: UInt16.self, capacity: total) { libStamp in
                libStamp.initialize(repeating: 0)
                withUnsafeTemporaryAllocation(of: UInt16.self, capacity: total) { stack in
                    withUnsafeTemporaryAllocation(of: UInt16.self, capacity: total) { group in
                        grid.withUnsafeBufferPointer { gridPtr in
                            counts.withUnsafeMutableBufferPointer { countsPtr in
                                libs.withUnsafeMutableBufferPointer { libsPtr in
                                    guard let visitedPtr = visited.baseAddress,
                                          let libStampPtr = libStamp.baseAddress,
                                          let stackPtr = stack.baseAddress,
                                          let groupPtr = group.baseAddress,
                                          let boardPtr = gridPtr.baseAddress,
                                          let outCounts = countsPtr.baseAddress,
                                          let outLibs = libsPtr.baseAddress else { return }

                                    var stamp: UInt16 = 0
                                    for i in 0..<total where visitedPtr[i] == 0 {
                                        guard let color = boardPtr[i] else { continue }
                                        stamp &+= 1
                                        if stamp == 0 {
                                            libStamp.initialize(repeating: 0)
                                            stamp = 1
                                        }

                                        var libCount = 0
                                        var sp = 1
                                        var gp = 0
                                        visitedPtr[i] = 1
                                        stackPtr[0] = UInt16(i)

                                        @inline(__always)
                                        func visitNeighbor(_ nb: Int) {
                                            if let g = boardPtr[nb] {
                                                if g == color && visitedPtr[nb] == 0 {
                                                    visitedPtr[nb] = 1
                                                    stackPtr[sp] = UInt16(nb)
                                                    sp += 1
                                                }
                                            } else if libStampPtr[nb] != stamp {
                                                libStampPtr[nb] = stamp
                                                libCount += 1
                                            }
                                        }

                                        while sp > 0 {
                                            sp -= 1
                                            let curr = Int(stackPtr[sp])
                                            groupPtr[gp] = UInt16(curr)
                                            gp += 1
                                            let cy = curr / size
                                            let cx = curr - cy * size
                                            if cx > 0 { visitNeighbor(curr - 1) }
                                            if cx + 1 < size { visitNeighbor(curr + 1) }
                                            if cy > 0 { visitNeighbor(curr - size) }
                                            if cy + 1 < size { visitNeighbor(curr + size) }
                                        }

                                        let cappedLibs = min(libCount, libertyCap)
                                        for k in 0..<gp {
                                            let s = Int(groupPtr[k])
                                            outCounts[s] = gp
                                            outLibs[s] = cappedLibs
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        return (counts, libs)
    }

    /// Fast boolean liberty check without allocating a Set; O(1) fast path for immediate liberties or isolated stones.
    @inline(__always)
    public func hasAnyLiberty(at startIndex: Int) -> Bool {
        guard let color = grid[startIndex] else { return false }
        let sx = startIndex % size
        let sy = startIndex / size

        var hasSameColorNeighbor = false
        if sx > 0 {
            let g = grid[startIndex - 1]
            if g == nil { return true }
            if g == color { hasSameColorNeighbor = true }
        }
        if sx + 1 < size {
            let g = grid[startIndex + 1]
            if g == nil { return true }
            if g == color { hasSameColorNeighbor = true }
        }
        if sy > 0 {
            let g = grid[startIndex - size]
            if g == nil { return true }
            if g == color { hasSameColorNeighbor = true }
        }
        if sy + 1 < size {
            let g = grid[startIndex + size]
            if g == nil { return true }
            if g == color { hasSameColorNeighbor = true }
        }
        // Single stone with no immediate liberties and no friendly neighbors
        if !hasSameColorNeighbor { return false }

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

    /// Collects connected stone indices without computing or allocating liberty sets.
    private func collectGroupStones(at startIndex: Int, into result: inout [Int]) {
        guard let color = grid[startIndex] else { return }
        let total = size * size
        var visited = Array(repeating: false, count: total)
        var stack: [Int] = [startIndex]
        stack.reserveCapacity(16)
        visited[startIndex] = true

        while let current = stack.popLast() {
            result.append(current)
            let x = current % size
            let y = current / size
            if x > 0 {
                let nb = current - 1
                if grid[nb] == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
            }
            if x + 1 < size {
                let nb = current + 1
                if grid[nb] == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
            }
            if y > 0 {
                let nb = current - size
                if grid[nb] == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
            }
            if y + 1 < size {
                let nb = current + size
                if grid[nb] == color && !visited[nb] { visited[nb] = true; stack.append(nb) }
            }
        }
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
        testBoard.forEachNeighbor(of: idx) { nb in
            guard !capturedAny, testBoard.grid[nb] == opp else { return }
            if !testBoard.hasAnyLiberty(at: nb) {
                capturedAny = true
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
        guard isValid(point) else { throw GoRuleError.outOfBounds }
        let idx = index(for: point)
        guard grid[idx] == nil else { throw GoRuleError.occupied }
        if koPoint == point { throw GoRuleError.koViolation }

        guard let captured = applyMoveIfNotSuicide(at: idx, color: color) else {
            throw GoRuleError.suicide
        }
        return captured
    }

    /// Non-throwing fast-path play used inside MCTS candidate filtering and rollouts.
    @discardableResult
    public mutating func playFast(at idx: Int, color: StoneColor) -> Int? {
        let total = size * size
        guard idx >= 0, idx < total, grid[idx] == nil else { return nil }
        if let ko = koPoint, (ko.y * size + ko.x) == idx { return nil }
        return applyMoveIfNotSuicide(at: idx, color: color)
    }

    private mutating func applyMoveIfNotSuicide(at idx: Int, color: StoneColor) -> Int? {
        grid[idx] = color
        let opp = color.opposite
        let x = idx % size
        let y = idx / size

        // Fast path: if no neighbor is an opponent stone and at least one neighbor is empty,
        // no captures are possible and the stone already has a direct liberty.
        var hasEmpty = false
        var hasOpp = false
        if x > 0 {
            let g = grid[idx - 1]
            if g == nil { hasEmpty = true } else if g == opp { hasOpp = true }
        }
        if x + 1 < size {
            let g = grid[idx + 1]
            if g == nil { hasEmpty = true } else if g == opp { hasOpp = true }
        }
        if y > 0 {
            let g = grid[idx - size]
            if g == nil { hasEmpty = true } else if g == opp { hasOpp = true }
        }
        if y + 1 < size {
            let g = grid[idx + size]
            if g == nil { hasEmpty = true } else if g == opp { hasOpp = true }
        }
        if !hasOpp && hasEmpty {
            koPoint = nil
            return 0
        }

        var capturedIndices: [Int] = []

        if hasOpp {
            if x > 0 {
                let nb = idx - 1
                if grid[nb] == opp && !hasAnyLiberty(at: nb) {
                    collectGroupStones(at: nb, into: &capturedIndices)
                    for cap in capturedIndices { grid[cap] = nil }
                }
            }
            if x + 1 < size {
                let nb = idx + 1
                if grid[nb] == opp && !hasAnyLiberty(at: nb) {
                    let start = capturedIndices.count
                    collectGroupStones(at: nb, into: &capturedIndices)
                    for i in start..<capturedIndices.count { grid[capturedIndices[i]] = nil }
                }
            }
            if y > 0 {
                let nb = idx - size
                if grid[nb] == opp && !hasAnyLiberty(at: nb) {
                    let start = capturedIndices.count
                    collectGroupStones(at: nb, into: &capturedIndices)
                    for i in start..<capturedIndices.count { grid[capturedIndices[i]] = nil }
                }
            }
            if y + 1 < size {
                let nb = idx + size
                if grid[nb] == opp && !hasAnyLiberty(at: nb) {
                    let start = capturedIndices.count
                    collectGroupStones(at: nb, into: &capturedIndices)
                    for i in start..<capturedIndices.count { grid[capturedIndices[i]] = nil }
                }
            }
        }

        if capturedIndices.isEmpty && !hasEmpty && !hasAnyLiberty(at: idx) {
            grid[idx] = nil
            return nil
        }

        if color == .black {
            blackCaptures += capturedIndices.count
        } else {
            whiteCaptures += capturedIndices.count
        }

        if capturedIndices.count == 1 {
            var friendlyOrExtraLiberty = false
            var emptyCount = 0
            if x > 0 {
                let g = grid[idx - 1]
                if g == color { friendlyOrExtraLiberty = true }
                else if g == nil { emptyCount += 1 }
            }
            if !friendlyOrExtraLiberty && x + 1 < size {
                let g = grid[idx + 1]
                if g == color { friendlyOrExtraLiberty = true }
                else if g == nil { emptyCount += 1 }
            }
            if !friendlyOrExtraLiberty && y > 0 {
                let g = grid[idx - size]
                if g == color { friendlyOrExtraLiberty = true }
                else if g == nil { emptyCount += 1 }
            }
            if !friendlyOrExtraLiberty && y + 1 < size {
                let g = grid[idx + size]
                if g == color { friendlyOrExtraLiberty = true }
                else if g == nil { emptyCount += 1 }
            }
            if !friendlyOrExtraLiberty && emptyCount == 1 {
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

    public mutating func placeSetupStone(at point: BoardPoint, color: StoneColor?) {
        guard isValid(point) else { return }
        grid[index(for: point)] = color
    }

    /// Returns all points belonging to groups currently in atari (1 liberty) without per-group Set allocations.
    public func atariPoints() -> Set<BoardPoint> {
        let total = size * size
        var checked = Array(repeating: false, count: total)
        var libStamp = Array(repeating: 0, count: total)
        var stamp = 0
        var stack: [Int] = []
        stack.reserveCapacity(16)
        var group: [Int] = []
        group.reserveCapacity(16)
        var result = Set<BoardPoint>()

        for i in 0..<total where !checked[i] {
            guard let color = grid[i] else { continue }
            stamp += 1
            var libCount = 0
            stack.removeAll(keepingCapacity: true)
            group.removeAll(keepingCapacity: true)
            checked[i] = true
            stack.append(i)

            while let curr = stack.popLast() {
                group.append(curr)
                let cy = curr / size
                let cx = curr - cy * size
                if cx > 0 {
                    let nb = curr - 1
                    if let g = grid[nb] {
                        if g == color && !checked[nb] { checked[nb] = true; stack.append(nb) }
                    } else if libStamp[nb] != stamp {
                        libStamp[nb] = stamp; libCount += 1
                    }
                }
                if cx + 1 < size {
                    let nb = curr + 1
                    if let g = grid[nb] {
                        if g == color && !checked[nb] { checked[nb] = true; stack.append(nb) }
                    } else if libStamp[nb] != stamp {
                        libStamp[nb] = stamp; libCount += 1
                    }
                }
                if cy > 0 {
                    let nb = curr - size
                    if let g = grid[nb] {
                        if g == color && !checked[nb] { checked[nb] = true; stack.append(nb) }
                    } else if libStamp[nb] != stamp {
                        libStamp[nb] = stamp; libCount += 1
                    }
                }
                if cy + 1 < size {
                    let nb = curr + size
                    if let g = grid[nb] {
                        if g == color && !checked[nb] { checked[nb] = true; stack.append(nb) }
                    } else if libStamp[nb] != stamp {
                        libStamp[nb] = stamp; libCount += 1
                    }
                }
            }
            if libCount == 1 {
                for s in group {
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

    @inline(__always)
    public func isTrueEye(at point: BoardPoint, for color: StoneColor) -> Bool {
        guard isValid(point) else { return false }
        let idx = index(for: point)
        return isTrueEye(atIndex: idx, x: point.x, y: point.y, for: color)
    }

    @inline(__always)
    public func isTrueEye(atIndex idx: Int, x: Int, y: Int, for color: StoneColor) -> Bool {
        guard grid[idx] == nil else { return false }
        if x > 0 && grid[idx - 1] != color { return false }
        if x + 1 < size && grid[idx + 1] != color { return false }
        if y > 0 && grid[idx - size] != color { return false }
        if y + 1 < size && grid[idx + size] != color { return false }

        var enemyDiag = 0
        var offBoardDiag = 0
        let opp = color.opposite
        if x > 0 && y > 0 {
            if grid[idx - size - 1] == opp { enemyDiag += 1 }
        } else {
            offBoardDiag += 1
        }
        if x + 1 < size && y > 0 {
            if grid[idx - size + 1] == opp { enemyDiag += 1 }
        } else {
            offBoardDiag += 1
        }
        if x > 0 && y + 1 < size {
            if grid[idx + size - 1] == opp { enemyDiag += 1 }
        } else {
            offBoardDiag += 1
        }
        if x + 1 < size && y + 1 < size {
            if grid[idx + size + 1] == opp { enemyDiag += 1 }
        } else {
            offBoardDiag += 1
        }

        if offBoardDiag > 0 {
            return enemyDiag == 0
        }
        return enemyDiag <= 1
    }

    public func chineseScore(komi: Double, deadStones: Set<BoardPoint> = []) -> ScoreSummary {
        if deadStones.isEmpty {
            return scoreGrid(grid, komi: komi)
        }
        var working = grid
        for dead in deadStones where isValid(dead) {
            working[index(for: dead)] = nil
        }
        return scoreGrid(working, komi: komi)
    }

    private func scoreGrid(_ targetGrid: [StoneColor?], komi: Double) -> ScoreSummary {
        let total = size * size
        var blackScore = 0
        var whiteScore = 0
        var visited = Array(repeating: false, count: total)
        var stack: [Int] = []
        stack.reserveCapacity(32)

        for i in 0..<total {
            if let stone = targetGrid[i] {
                if stone == .black { blackScore += 1 }
                else { whiteScore += 1 }
                continue
            }
            if visited[i] { continue }

            var regionCount = 0
            var touchesBlack = false
            var touchesWhite = false
            stack.removeAll(keepingCapacity: true)
            stack.append(i)
            visited[i] = true

            while let curr = stack.popLast() {
                regionCount += 1
                let cy = curr / size
                let cx = curr - cy * size
                if cx > 0 {
                    let nb = curr - 1
                    if let c = targetGrid[nb] {
                        if c == .black { touchesBlack = true } else { touchesWhite = true }
                    } else if !visited[nb] {
                        visited[nb] = true; stack.append(nb)
                    }
                }
                if cx + 1 < size {
                    let nb = curr + 1
                    if let c = targetGrid[nb] {
                        if c == .black { touchesBlack = true } else { touchesWhite = true }
                    } else if !visited[nb] {
                        visited[nb] = true; stack.append(nb)
                    }
                }
                if cy > 0 {
                    let nb = curr - size
                    if let c = targetGrid[nb] {
                        if c == .black { touchesBlack = true } else { touchesWhite = true }
                    } else if !visited[nb] {
                        visited[nb] = true; stack.append(nb)
                    }
                }
                if cy + 1 < size {
                    let nb = curr + size
                    if let c = targetGrid[nb] {
                        if c == .black { touchesBlack = true } else { touchesWhite = true }
                    } else if !visited[nb] {
                        visited[nb] = true; stack.append(nb)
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

    /// Zero-allocation Chinese area winner check for hot MCTS rollouts.
    public func fastPlayoutWinner(
        komi: Double,
        stamp: inout [UInt32],
        stampGen: inout UInt32,
        stack: inout [Int]
    ) -> StoneColor {
        let total = size * size
        if stampGen == UInt32.max {
            stamp.withUnsafeMutableBufferPointer { buf in
                buf.initialize(repeating: 0)
            }
            stampGen = 1
        } else {
            stampGen += 1
        }
        let mark = stampGen

        var blackScore = 0
        var whiteScore = 0

        for i in 0..<total {
            if let stone = grid[i] {
                if stone == .black { blackScore += 1 }
                else { whiteScore += 1 }
                continue
            }
            if stamp[i] == mark { continue }

            var regionCount = 0
            var touchesBlack = false
            var touchesWhite = false
            stack.removeAll(keepingCapacity: true)
            stack.append(i)
            stamp[i] = mark

            while let curr = stack.popLast() {
                regionCount += 1
                let cy = curr / size
                let cx = curr - cy * size
                if cx > 0 {
                    let nb = curr - 1
                    if let c = grid[nb] {
                        if c == .black { touchesBlack = true } else { touchesWhite = true }
                    } else if stamp[nb] != mark {
                        stamp[nb] = mark; stack.append(nb)
                    }
                }
                if cx + 1 < size {
                    let nb = curr + 1
                    if let c = grid[nb] {
                        if c == .black { touchesBlack = true } else { touchesWhite = true }
                    } else if stamp[nb] != mark {
                        stamp[nb] = mark; stack.append(nb)
                    }
                }
                if cy > 0 {
                    let nb = curr - size
                    if let c = grid[nb] {
                        if c == .black { touchesBlack = true } else { touchesWhite = true }
                    } else if stamp[nb] != mark {
                        stamp[nb] = mark; stack.append(nb)
                    }
                }
                if cy + 1 < size {
                    let nb = curr + size
                    if let c = grid[nb] {
                        if c == .black { touchesBlack = true } else { touchesWhite = true }
                    } else if stamp[nb] != mark {
                        stamp[nb] = mark; stack.append(nb)
                    }
                }
            }

            if touchesBlack && !touchesWhite {
                blackScore += regionCount
            } else if touchesWhite && !touchesBlack {
                whiteScore += regionCount
            }
        }

        return Double(blackScore) > Double(whiteScore) + komi ? .black : .white
    }

    /// Returns per-intersection territory owner (`black` or `white`) for empty/dead points during scoring.
    public func territoryMap(deadStones: Set<BoardPoint> = []) -> [StoneColor?] {
        let total = size * size
        var working = grid
        for dead in deadStones where isValid(dead) {
            working[index(for: dead)] = nil
        }

        var owners = [StoneColor?](repeating: nil, count: total)
        var visited = Array(repeating: false, count: total)
        var stack: [Int] = []
        stack.reserveCapacity(32)
        var region: [Int] = []
        region.reserveCapacity(32)

        for i in 0..<total where working[i] == nil && !visited[i] {
            region.removeAll(keepingCapacity: true)
            var touchesBlack = false
            var touchesWhite = false
            stack.removeAll(keepingCapacity: true)
            stack.append(i)
            visited[i] = true

            while let curr = stack.popLast() {
                region.append(curr)
                let cy = curr / size
                let cx = curr - cy * size
                if cx > 0 {
                    let nb = curr - 1
                    if let c = working[nb] {
                        if c == .black { touchesBlack = true } else { touchesWhite = true }
                    } else if !visited[nb] {
                        visited[nb] = true; stack.append(nb)
                    }
                }
                if cx + 1 < size {
                    let nb = curr + 1
                    if let c = working[nb] {
                        if c == .black { touchesBlack = true } else { touchesWhite = true }
                    } else if !visited[nb] {
                        visited[nb] = true; stack.append(nb)
                    }
                }
                if cy > 0 {
                    let nb = curr - size
                    if let c = working[nb] {
                        if c == .black { touchesBlack = true } else { touchesWhite = true }
                    } else if !visited[nb] {
                        visited[nb] = true; stack.append(nb)
                    }
                }
                if cy + 1 < size {
                    let nb = curr + size
                    if let c = working[nb] {
                        if c == .black { touchesBlack = true } else { touchesWhite = true }
                    } else if !visited[nb] {
                        visited[nb] = true; stack.append(nb)
                    }
                }
            }

            let owner: StoneColor?
            if touchesBlack && !touchesWhite { owner = .black }
            else if touchesWhite && !touchesBlack { owner = .white }
            else { owner = nil }

            if let owner {
                for ptIdx in region { owners[ptIdx] = owner }
            }
        }
        return owners
    }

    /// Fast count of empty orthogonal neighbors around `idx`.
    /// When >= 2, placing a stone at `idx` is guaranteed to leave >= 2 liberties (never self-atari).
    @inline(__always)
    public func emptyNeighborCount(at idx: Int) -> Int {
        var emptyCount = 0
        forEachNeighbor(of: idx) { nb in
            if grid[nb] == nil {
                emptyCount += 1
            }
        }
        return emptyCount
    }

    /// Fast zero-allocation heuristic check inside MCTS rollouts: returns `true` when
    /// playing at `idx` immediately yields >= 2 liberties, connects to a friendly chain,
    /// or captures an adjacent 1-liberty enemy group (avoiding trivial self-atari throws).
    @inline(__always)
    public func hasQuickLibertyOrFriendlySupport(at idx: Int, color: StoneColor) -> Bool {
        var emptyCount = 0
        var hasFriendly = false
        var capturesEnemy = false
        forEachNeighbor(of: idx) { nb in
            if let g = grid[nb] {
                if g == color {
                    hasFriendly = true
                } else if !capturesEnemy, singleLibertyOfAtariGroup(at: nb) != nil {
                    capturesEnemy = true
                }
            } else {
                emptyCount += 1
            }
        }
        return emptyCount >= 2 || capturesEnemy || (emptyCount >= 1 && hasFriendly)
    }

    /// Classifies empty intersections enclosed strictly by `color.opposite` where every bordering
    /// opponent group still has healthy liberties outside the cavity (`libs >= max(4, cavitySize + 2)`):
    /// - `0`: open or contested point (or opponent group is tight on outside liberties)
    /// - `1`: strictly dead small cavity (`<= 6` intersections)
    /// - `2`: sealed medium cavity (`7...10` intersections)
    public func enclosedEnemyCavityTier(for color: StoneColor, groupLibs: [Int]) -> [UInt8] {
        let total = size * size
        var tiers = Array<UInt8>(repeating: 0, count: total)

        withUnsafeTemporaryAllocation(of: UInt8.self, capacity: total) { visited in
            visited.initialize(repeating: 0)
            withUnsafeTemporaryAllocation(of: UInt16.self, capacity: total) { stack in
                withUnsafeTemporaryAllocation(of: UInt16.self, capacity: total) { comp in
                    grid.withUnsafeBufferPointer { gridPtr in
                        groupLibs.withUnsafeBufferPointer { libsPtr in
                            guard let visitedPtr = visited.baseAddress,
                                  let stackPtr = stack.baseAddress,
                                  let compPtr = comp.baseAddress,
                                  let boardPtr = gridPtr.baseAddress,
                                  let groupLibsPtr = libsPtr.baseAddress else { return }

                            for i in 0..<total where boardPtr[i] == nil && visitedPtr[i] == 0 {
                                var sp = 1
                                var cp = 0
                                var touchesFriendly = false
                                var touchesOpp = false
                                var maxFriendlyLibs = 0
                                var minBoundaryLibs = Int.max

                                visitedPtr[i] = 1
                                stackPtr[0] = UInt16(i)

                                @inline(__always)
                                func scanNeighbor(_ nb: Int) {
                                    if let g = boardPtr[nb] {
                                        if g == color {
                                            touchesFriendly = true
                                            let libs = groupLibsPtr[nb]
                                            if libs > maxFriendlyLibs {
                                                maxFriendlyLibs = libs
                                            }
                                        } else {
                                            touchesOpp = true
                                            let libs = groupLibsPtr[nb]
                                            if libs < minBoundaryLibs {
                                                minBoundaryLibs = libs
                                            }
                                        }
                                    } else if visitedPtr[nb] == 0 {
                                        visitedPtr[nb] = 1
                                        stackPtr[sp] = UInt16(nb)
                                        sp += 1
                                    }
                                }

                                while sp > 0 {
                                    sp -= 1
                                    let curr = Int(stackPtr[sp])
                                    compPtr[cp] = UInt16(curr)
                                    cp += 1
                                    let cy = curr / size
                                    let cx = curr - cy * size
                                    if cx > 0 { scanNeighbor(curr - 1) }
                                    if cx + 1 < size { scanNeighbor(curr + 1) }
                                    if cy > 0 { scanNeighbor(curr - size) }
                                    if cy + 1 < size { scanNeighbor(curr + size) }
                                }

                                guard touchesOpp, cp <= 20 else { continue }

                                let tier: UInt8
                                if !touchesFriendly {
                                    guard minBoundaryLibs >= 4 else { continue }
                                    if cp <= 8 || (cp <= 10 && minBoundaryLibs >= 6) {
                                        tier = 1
                                    } else {
                                        tier = 2
                                    }
                                } else {
                                    // Cavity already contains trapped 1-2 liberty friendly dead stones inside solid enemy walls.
                                    guard cp <= 12, maxFriendlyLibs <= 2, minBoundaryLibs >= 5 else { continue }
                                    tier = 1
                                }
                                for k in 0..<cp {
                                    tiers[Int(compPtr[k])] = tier
                                }
                            }
                        }
                    }
                }
            }
        }
        return tiers
    }

    /// Zero-allocation rollout guard: returns `true` when `idx` lies in a small (`<= 6` intersections)
    /// cavity completely surrounded by `color.opposite`, none of the bordering enemy stones are in atari,
    /// and every bordering enemy chain already has at least 2 external liberties (plus >= 4 total liberties).
    public func isInsideSmallDeadEnemyCavity(
        atIndex idx: Int,
        for color: StoneColor,
        cavityStamp: inout [UInt32],
        libStamp: inout [UInt32],
        stamp: inout UInt32,
        extStamp: inout UInt32,
        emptyQueue: inout [Int],
        oppSeeds: inout [Int],
        oppStack: inout [Int]
    ) -> Bool {
        guard grid[idx] == nil else { return false }
        let opp = color.opposite

        // Fast reject: touching a friendly stone or an enemy stone in atari
        var hasAtariOrFriendly = false
        forEachNeighbor(of: idx) { nb in
            guard !hasAtariOrFriendly, let g = grid[nb] else { return }
            if g == color || singleLibertyOfAtariGroup(at: nb) != nil {
                hasAtariOrFriendly = true
            }
        }
        if hasAtariOrFriendly { return false }

        stamp &+= 1
        if stamp == 0 {
            for k in cavityStamp.indices { cavityStamp[k] = 0 }
            stamp = 1
        }
        let curStamp = stamp

        emptyQueue.removeAll(keepingCapacity: true)
        oppSeeds.removeAll(keepingCapacity: true)
        emptyQueue.append(idx)
        cavityStamp[idx] = curStamp

        var touchesFriendly = false
        var head = 0
        while head < emptyQueue.count {
            let curr = emptyQueue[head]
            head += 1
            let cy = curr / size
            let cx = curr - cy * size

            @inline(__always)
            func inspectEmptyAdj(_ nb: Int) {
                if let g = grid[nb] {
                    if g == color {
                        touchesFriendly = true
                    } else {
                        oppSeeds.append(nb)
                    }
                } else if cavityStamp[nb] != curStamp {
                    cavityStamp[nb] = curStamp
                    emptyQueue.append(nb)
                }
            }

            if cx > 0 { inspectEmptyAdj(curr - 1) }
            if !touchesFriendly && cx + 1 < size { inspectEmptyAdj(curr + 1) }
            if !touchesFriendly && cy > 0 { inspectEmptyAdj(curr - size) }
            if !touchesFriendly && cy + 1 < size { inspectEmptyAdj(curr + size) }

            if touchesFriendly || emptyQueue.count > 6 {
                return false
            }
        }

        guard !oppSeeds.isEmpty else { return false }

        for seed in oppSeeds where cavityStamp[seed] != curStamp {
            extStamp &+= 1
            if extStamp == 0 {
                for k in libStamp.indices { libStamp[k] = 0 }
                extStamp = 1
            }
            let curExt = extStamp
            var extLibs = 0
            var internalLibs = 0

            oppStack.removeAll(keepingCapacity: true)
            oppStack.append(seed)
            cavityStamp[seed] = curStamp

            while let curr = oppStack.popLast() {
                let cy = curr / size
                let cx = curr - cy * size

                @inline(__always)
                func inspectChainAdj(_ nb: Int) {
                    if let g = grid[nb] {
                        if g == opp && cavityStamp[nb] != curStamp {
                            cavityStamp[nb] = curStamp
                            oppStack.append(nb)
                        }
                    } else if cavityStamp[nb] == curStamp {
                        if libStamp[nb] != curExt {
                            libStamp[nb] = curExt
                            internalLibs += 1
                        }
                    } else if libStamp[nb] != curExt {
                        libStamp[nb] = curExt
                        extLibs += 1
                    }
                }

                if cx > 0 { inspectChainAdj(curr - 1) }
                if cx + 1 < size { inspectChainAdj(curr + 1) }
                if cy > 0 { inspectChainAdj(curr - size) }
                if cy + 1 < size { inspectChainAdj(curr + size) }

                if extLibs >= 2 && (extLibs + internalLibs >= 4) {
                    break
                }
            }

            if extLibs < 2 || (extLibs + internalLibs < 4) {
                return false
            }
        }

        return true
    }
}
