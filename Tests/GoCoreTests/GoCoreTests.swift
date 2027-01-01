import XCTest
@testable import GoCore

final class GoCoreTests: XCTestCase {
    func testCaptureAndLibertyCount() throws {
        var board = GoBoard(size: 9)
        try board.play(at: BoardPoint(x: 1, y: 0), color: .black)
        try board.play(at: BoardPoint(x: 0, y: 0), color: .white)
        XCTAssertEqual(board.libertyCount(at: BoardPoint(x: 0, y: 0)), 1)

        let captured = try board.play(at: BoardPoint(x: 0, y: 1), color: .black)
        XCTAssertEqual(captured, 1)
        XCTAssertNil(board[BoardPoint(x: 0, y: 0)])
        XCTAssertEqual(board.blackCaptures, 1)
    }

    func testSuicideForbiddenButCapturingMoveAllowed() throws {
        var board = GoBoard(size: 9)
        try board.play(at: BoardPoint(x: 1, y: 0), color: .black)
        try board.play(at: BoardPoint(x: 0, y: 1), color: .black)

        // White playing at (0,0) has 0 liberties and captures nothing -> suicide
        XCTAssertThrowsError(try board.play(at: BoardPoint(x: 0, y: 0), color: .white)) { err in
            XCTAssertEqual(err as? GoRuleError, .suicide)
        }
    }

    func testKoRulePreventsImmediateRecapture() throws {
        var board = GoBoard(size: 9)
        // Setup standard Ko shape around (1,1) / (2,1)
        // Black: (1,0), (0,1), (1,2)
        // White: (2,0), (3,1), (2,2), (1,1)
        try board.play(at: BoardPoint(x: 1, y: 0), color: .black)
        try board.play(at: BoardPoint(x: 2, y: 0), color: .white)
        try board.play(at: BoardPoint(x: 0, y: 1), color: .black)
        try board.play(at: BoardPoint(x: 3, y: 1), color: .white)
        try board.play(at: BoardPoint(x: 1, y: 2), color: .black)
        try board.play(at: BoardPoint(x: 2, y: 2), color: .white)
        try board.play(at: BoardPoint(x: 1, y: 1), color: .white)

        // Black captures (1,1) by playing (2,1)
        let cap = try board.play(at: BoardPoint(x: 2, y: 1), color: .black)
        XCTAssertEqual(cap, 1)
        XCTAssertEqual(board.koPoint, BoardPoint(x: 1, y: 1))

        // White cannot immediately recapture at (1,1)
        XCTAssertThrowsError(try board.play(at: BoardPoint(x: 1, y: 1), color: .white)) { err in
            XCTAssertEqual(err as? GoRuleError, .koViolation)
        }

        // White plays elsewhere, then Black plays elsewhere, now White can recapture
        try board.play(at: BoardPoint(x: 8, y: 8), color: .white)
        try board.play(at: BoardPoint(x: 8, y: 7), color: .black)
        let recap = try board.play(at: BoardPoint(x: 1, y: 1), color: .white)
        XCTAssertEqual(recap, 1)
    }

    func testConsecutivePassEntersScoringAndChineseScore() throws {
        var game = GoGame(boardSize: .small, komi: 7.5)
        // Black surrounds top-left corner (0,0) with (1,0) and (0,1)
        try game.play(move: .play(BoardPoint(x: 1, y: 0)))
        try game.play(move: .pass)
        try game.play(move: .play(BoardPoint(x: 0, y: 1)))
        XCTAssertEqual(game.status, .playing)

        // Two consecutive passes -> scoring
        try game.play(move: .pass)
        try game.play(move: .pass)
        XCTAssertEqual(game.status, .scoring)

        let summary = game.currentScoreSummary()
        // All empty intersections on board touch only black -> black gets 81, white gets 0 + 7.5 komi
        XCTAssertEqual(summary.blackTotal, 81.0)
        XCTAssertEqual(summary.whiteTotal, 7.5)
        XCTAssertEqual(summary.winner, .black)

        game.finalizeScoring()
        if case .finished(let winner, _) = game.status {
            XCTAssertEqual(winner, .black)
        } else {
            XCTFail("Expected finished status")
        }
    }

    func testUndoRestoresBoardAndTurn() throws {
        var game = GoGame(boardSize: .small)
        try game.play(move: .play(BoardPoint(x: 4, y: 4)))
        try game.play(move: .play(BoardPoint(x: 2, y: 2)))
        XCTAssertEqual(game.history.count, 2)
        XCTAssertEqual(game.currentTurn, .black)

        XCTAssertTrue(game.undo(steps: 2))
        XCTAssertEqual(game.history.count, 0)
        XCTAssertEqual(game.currentTurn, .black)
        XCTAssertNil(game.board[BoardPoint(x: 4, y: 4)])
    }

    func testReplaySnapshotsAtEachMoveIndex() throws {
        var game = GoGame(boardSize: .small)
        let p1 = BoardPoint(x: 4, y: 4)
        let p2 = BoardPoint(x: 2, y: 2)
        try game.play(move: .play(p1))
        try game.play(move: .play(p2))

        let s0 = try XCTUnwrap(game.snapshot(atMoveIndex: 0))
        XCTAssertNil(s0.board[p1])
        XCTAssertEqual(s0.currentTurn, .black)

        let s1 = try XCTUnwrap(game.snapshot(atMoveIndex: 1))
        XCTAssertEqual(s1.board[p1], .black)
        XCTAssertNil(s1.board[p2])
        XCTAssertEqual(s1.lastMovePoint, p1)

        let s2 = try XCTUnwrap(game.snapshot(atMoveIndex: 2))
        XCTAssertEqual(s2.board[p1], .black)
        XCTAssertEqual(s2.board[p2], .white)
        XCTAssertEqual(s2.lastMovePoint, p2)
    }

    func testSGFRoundTrip() throws {
        var game = GoGame(boardSize: .small, komi: 7.5)
        try game.play(move: .play(BoardPoint(x: 4, y: 4)))
        try game.play(move: .play(BoardPoint(x: 2, y: 2)))
        try game.play(move: .pass)

        let sgf = SGFParser.export(game: game, blackName: "玩家", whiteName: "AI")
        let parsed = try SGFParser.parse(sgf)

        XCTAssertEqual(parsed.boardSize, .small)
        XCTAssertEqual(parsed.history.count, 3)
        XCTAssertEqual(parsed.board[BoardPoint(x: 4, y: 4)], .black)
        XCTAssertEqual(parsed.board[BoardPoint(x: 2, y: 2)], .white)
        XCTAssertEqual(parsed.history[2].move, .pass)
    }

    func testMCTSGeneratesLegalMoveAndCapturesAtari() async throws {
        var game = GoGame(boardSize: .small)
        // Put white stone at (0,0) in atari by black at (1,0); black to play (0,1) captures!
        try game.play(move: .play(BoardPoint(x: 1, y: 0))) // B
        try game.play(move: .play(BoardPoint(x: 0, y: 0))) // W

        let engine = MCTSGoEngine(difficulty: .beginner)
        let move = try await engine.generateMove(for: game, color: .black)

        switch move {
        case .play(let p):
            XCTAssertTrue(game.board.isLegalMove(at: p, color: .black))
            XCTAssertEqual(p, BoardPoint(x: 0, y: 1))
        case .pass, .resign:
            XCTFail("Expected AI to play a capturing move")
        }
    }

    func testPositionEvaluationDetectsBlackLead() throws {
        var board = GoBoard(size: 9)
        // Give Black a solid corner enclosure and extra stones
        let blackPoints = [
            BoardPoint(x: 2, y: 0), BoardPoint(x: 2, y: 1), BoardPoint(x: 2, y: 2),
            BoardPoint(x: 1, y: 2), BoardPoint(x: 0, y: 2), BoardPoint(x: 4, y: 4),
            BoardPoint(x: 6, y: 6), BoardPoint(x: 6, y: 2)
        ]
        for p in blackPoints {
            try board.play(at: p, color: .black)
        }
        let eval = board.estimatePosition(komi: 7.5, simulations: 20)
        XCTAssertEqual(eval.ownership.count, 81)
        XCTAssertGreaterThan(eval.blackWinRate, 0.50)
        XCTAssertGreaterThan(eval.lead, 0.0)
    }

    func testWinRateIsDeterministicAndDoesNotSawtooth() throws {
        var game = GoGame(boardSize: .standard, komi: 7.5)
        let opening = [
            BoardPoint(x: 3, y: 3), BoardPoint(x: 15, y: 3),
            BoardPoint(x: 15, y: 15), BoardPoint(x: 3, y: 15),
            BoardPoint(x: 9, y: 3), BoardPoint(x: 5, y: 2)
        ]
        var rates: [Double] = []
        for pt in opening {
            try game.play(move: .play(pt))
            let eval = game.board.estimatePosition(komi: game.komi, nextTurn: game.currentTurn)
            rates.append(eval.blackWinRate)
        }
        // Check no huge ply-to-ply sawtooth jumps (> 12%) on balanced opening moves
        for i in 1..<rates.count {
            XCTAssertLessThan(abs(rates[i] - rates[i - 1]), 0.12)
        }
    }

    func testMCTSResignsWhenHopelesslyBehind() async throws {
        var game = GoGame(boardSize: .small, komi: 7.5)
        // Build a 9x9 game where Black controls almost the entire board and White has virtually nothing
        var blackMoves: [BoardPoint] = []
        for y in 1...7 {
            for x in [1, 3, 5, 7] {
                blackMoves.append(BoardPoint(x: x, y: y))
            }
        }
        // Play 18 black stones and white passes (35 moves < 40): should not resign too early
        for i in 0..<18 {
            try game.play(move: .play(blackMoves[i]))
            if i < 17 {
                try game.play(move: .pass)
            }
        }
        let engine = MCTSGoEngine(difficulty: .beginner)
        let earlyMove = try await engine.generateMove(for: game, color: .white)
        XCTAssertNotEqual(earlyMove, .resign)

        // Continue past move 40 with overwhelming Black lead: now White resigns
        try game.play(move: .pass)
        for i in 18..<21 {
            try game.play(move: .play(blackMoves[i]))
            if i < 20 {
                try game.play(move: .pass)
            }
        }
        let lateMove = try await engine.generateMove(for: game, color: .white)
        XCTAssertEqual(lateMove, .resign)
    }

    func testMCTSSuggestsTopLegalMoves() async throws {
        var game = GoGame(boardSize: .small)
        try game.play(move: .play(BoardPoint(x: 4, y: 4)))
        try game.play(move: .play(BoardPoint(x: 2, y: 2)))

        let engine = MCTSGoEngine(difficulty: .intermediate)
        let suggestions = await engine.suggestMoves(for: game, color: .black, count: 3)
        XCTAssertEqual(suggestions.count, 3)
        XCTAssertEqual(suggestions.map(\.rank), [1, 2, 3])
        for s in suggestions {
            XCTAssertTrue(game.board.isLegalMove(at: s.point, color: .black))
        }
    }

    func testHandicapGamePlacesBlackStonesAndWhiteMovesFirst() {
        let game = GoGame(boardSize: .standard, handicap: 4)
        XCTAssertEqual(game.handicap, 4)
        XCTAssertEqual(game.komi, 0.5)
        XCTAssertEqual(game.currentTurn, .white)
        XCTAssertEqual(game.board[BoardPoint(x: 3, y: 3)], .black)
        XCTAssertEqual(game.board[BoardPoint(x: 15, y: 15)], .black)
    }

    func testAtariPointsDetectsSingleLibertyGroup() throws {
        var board = GoBoard(size: 9)
        try board.play(at: BoardPoint(x: 0, y: 0), color: .white)
        try board.play(at: BoardPoint(x: 1, y: 0), color: .black)
        let atari = board.atariPoints()
        XCTAssertTrue(atari.contains(BoardPoint(x: 0, y: 0)))
        XCTAssertFalse(atari.contains(BoardPoint(x: 1, y: 0)))
    }

    func testOpeningBookSuggestsStarPointAndThreeThreeBlock() throws {
        var board = GoBoard(size: 19)
        let emptyBonuses = OpeningBook.josekiBonuses(board: board, color: .black, moveCount: 0)
        XCTAssertGreaterThan(emptyBonuses[BoardPoint(x: 3, y: 3)] ?? 0, 4.0)

        // Black at star point (3,3), White invades 3-3 at (2,2) -> Black should strongly favor blocking at (3,2) or (2,3)
        try board.play(at: BoardPoint(x: 3, y: 3), color: .black)
        try board.play(at: BoardPoint(x: 2, y: 2), color: .white)
        let blockBonuses = OpeningBook.josekiBonuses(board: board, color: .black, moveCount: 2)
        XCTAssertGreaterThan(blockBonuses[BoardPoint(x: 3, y: 2)] ?? 0, 6.0)
        XCTAssertGreaterThan(blockBonuses[BoardPoint(x: 2, y: 3)] ?? 0, 6.0)

        let info = OpeningBook.identifyCurrentJoseki(board: board, lastMove: BoardPoint(x: 2, y: 2), moveCount: 2)
        XCTAssertEqual(info?.title, "星位点三三")

        var fusekiBoard = GoBoard(size: 19)
        try fusekiBoard.play(at: BoardPoint(x: 3, y: 3), color: .black)
        try fusekiBoard.play(at: BoardPoint(x: 9, y: 3), color: .black)
        try fusekiBoard.play(at: BoardPoint(x: 15, y: 3), color: .black)
        let fusekiInfo = OpeningBook.identifyCurrentJoseki(board: fusekiBoard, lastMove: BoardPoint(x: 15, y: 3), moveCount: 5)
        XCTAssertEqual(fusekiInfo?.title, "三连星布局（宇宙流）")
    }

    func testAllClassicGamesParseCleanly() throws {
        XCTAssertGreaterThanOrEqual(ClassicGamesLibrary.all.count, 78)
        let mediumCount = ClassicGamesLibrary.all.filter { $0.boardSize == .medium }.count
        XCTAssertGreaterThanOrEqual(mediumCount, 35)
        for classic in ClassicGamesLibrary.all {
            let parsed = try SGFParser.parse(classic.sgf)
            XCTAssertEqual(parsed.boardSize, classic.boardSize)
            XCTAssertGreaterThan(parsed.history.count, 10)
            XCTAssertLessThanOrEqual(classic.highlightMove, parsed.history.count)
            XCTAssertTrue(classic.sgf.contains("C["), "Missing commentary in \(classic.id)")
        }
    }

    func testAIStyleEnginesGenerateLegalMoves() async throws {
        let game = GoGame(boardSize: .standard)
        for style in AIStyle.allCases {
            let engine = MCTSGoEngine(difficulty: .beginner, style: style)
            let mv = try await engine.generateMove(for: game, color: .black)
            if case .play(let pt) = mv {
                XCTAssertTrue(game.board.isLegalMove(at: pt, color: .black))
            } else {
                XCTFail("Expected legal opening move for style \(style.rawValue)")
            }
        }
    }

    func testAllOGSTutorialLessonsAreValidAndSolvable() throws {
        XCTAssertEqual(OGSTutorialLibrary.sections.count, 7)
        XCTAssertGreaterThanOrEqual(OGSTutorialLibrary.allLessons.count, 200)
        XCTAssertGreaterThanOrEqual(OGSTutorialLibrary.totalPageCount, 2900)
        for lesson in OGSTutorialLibrary.allLessons {
            XCTAssertFalse(lesson.pages.isEmpty, "Lesson \(lesson.id) has no pages")
            for page in lesson.pages {
                if !page.isWildcard {
                    XCTAssertFalse(page.correctSequences.isEmpty, "Page \(page.id) has no solution")
                }
            }
        }
    }

    func testAllTsumegoPuzzlesHaveValidSetupAndLegalSolutions() throws {
        XCTAssertGreaterThanOrEqual(TsumegoLibrary.all.count, 40)
        for puzzle in TsumegoLibrary.all {
            var game = puzzle.initialGame()
            for (idx, pt) in puzzle.fullDemoMoves.enumerated() {
                do {
                    try game.play(move: .play(pt))
                } catch {
                    XCTFail("Solution move failed for \(puzzle.id) step \(idx) at \(pt): \(error)")
                    break
                }
            }
            XCTAssertFalse(puzzle.whySolutionWorks.isEmpty, "Missing whySolutionWorks for \(puzzle.id)")
            XCTAssertFalse(puzzle.whyOthersFail.isEmpty, "Missing whyOthersFail for \(puzzle.id)")
            XCTAssertEqual(puzzle.stepExplanations.count, puzzle.fullDemoMoves.count, "Step explanation count mismatch for \(puzzle.id)")
            XCTAssertFalse(puzzle.wrongBranches.isEmpty, "Missing wrongBranches for \(puzzle.id)")

            for (bIdx, branch) in puzzle.wrongBranches.enumerated() {
                var branchGame = puzzle.initialGame()
                do {
                    try branchGame.play(move: .play(branch.wrongMove))
                } catch {
                    XCTFail("Wrong branch move failed for \(puzzle.id) branch \(bIdx) at \(branch.wrongMove): \(error)")
                    continue
                }
                for (rIdx, refPt) in branch.refutationMoves.enumerated() {
                    do {
                        try branchGame.play(move: .play(refPt))
                    } catch {
                        XCTFail("Refutation move failed for \(puzzle.id) branch \(bIdx) ref \(rIdx) at \(refPt): \(error)")
                        break
                    }
                }
                XCTAssertFalse(branch.explanation.isEmpty)
            }
        }
    }

    func testOpeningBookDetectsKobayashiAndTwoStarFuseki() throws {
        var kobayashi = GoBoard(size: 19)
        try kobayashi.play(at: BoardPoint(x: 15, y: 3), color: .black)
        try kobayashi.play(at: BoardPoint(x: 15, y: 16), color: .black)
        try kobayashi.play(at: BoardPoint(x: 9, y: 15), color: .black)
        let info = OpeningBook.identifyCurrentJoseki(board: kobayashi, lastMove: BoardPoint(x: 9, y: 15), moveCount: 5)
        XCTAssertEqual(info?.title, "小林流布局")

        var twoStars = GoBoard(size: 19)
        try twoStars.play(at: BoardPoint(x: 3, y: 3), color: .black)
        try twoStars.play(at: BoardPoint(x: 15, y: 3), color: .black)
        let twoInfo = OpeningBook.identifyCurrentJoseki(board: twoStars, lastMove: BoardPoint(x: 15, y: 3), moveCount: 3)
        XCTAssertEqual(twoInfo?.title, "二连星布局")
    }

    func testSGFMoveCommentsRoundTrip() throws {
        let sgf = "(;GM[1]FF[4]CA[UTF-8]SZ[9]KM[7.5]RE[B+2.5]C[开局说明];B[ee]C[天元好棋];W[gg]C[守角应对])"
        let parsed = try SGFParser.parseWithMetadata(sgf)
        XCTAssertEqual(parsed.rootComment, "开局说明")
        XCTAssertEqual(parsed.resultText, "B+2.5")
        XCTAssertEqual(parsed.game.history.count, 2)
        XCTAssertEqual(parsed.game.history[0].comment, "天元好棋")
        XCTAssertEqual(parsed.game.history[1].comment, "守角应对")

        let exported = SGFParser.export(game: parsed.game)
        let reparsed = try SGFParser.parseWithMetadata(exported)
        XCTAssertEqual(reparsed.rootComment, "开局说明")
        XCTAssertEqual(reparsed.game.history[0].comment, "天元好棋")
        XCTAssertEqual(reparsed.game.history[1].comment, "守角应对")
    }

    func testBoardPlayFastMatchesPlayCaptureAndKoRules() throws {
        var fast = GoBoard(size: 9)
        var checked = GoBoard(size: 9)

        let moves: [(BoardPoint, StoneColor)] = [
            (BoardPoint(x: 1, y: 0), .black),
            (BoardPoint(x: 2, y: 0), .white),
            (BoardPoint(x: 0, y: 1), .black),
            (BoardPoint(x: 1, y: 1), .white),
            (BoardPoint(x: 0, y: 0), .black)
        ]

        for (pt, color) in moves {
            let capChecked = try? checked.play(at: pt, color: color)
            let capFast = fast.playFast(at: fast.index(for: pt), color: color)
            XCTAssertEqual(capFast, capChecked)
        }
        XCTAssertEqual(fast.grid, checked.grid)
        XCTAssertEqual(fast.koPoint, checked.koPoint)
    }

    func testSGFSetupBoardAndContinuationRoundTrip() throws {
        var setup = GoBoard(size: 9)
        setup.placeSetupStone(at: BoardPoint(x: 2, y: 2), color: .black)
        setup.placeSetupStone(at: BoardPoint(x: 6, y: 6), color: .white)

        var game = GoGame(boardSize: .small, komi: 7.5)
        game.loadSetupBoard(setup, nextTurn: .white)
        try game.play(move: .play(BoardPoint(x: 4, y: 4)))

        let sgf = SGFParser.export(game: game)
        XCTAssertTrue(sgf.contains("AB[cc]"))
        XCTAssertTrue(sgf.contains("AW[gg]"))
        XCTAssertTrue(sgf.contains("PL[W]"))

        let parsed = try SGFParser.parse(sgf)
        XCTAssertEqual(parsed.board[BoardPoint(x: 2, y: 2)], .black)
        XCTAssertEqual(parsed.board[BoardPoint(x: 6, y: 6)], .white)
        XCTAssertEqual(parsed.board[BoardPoint(x: 4, y: 4)], .white)
        XCTAssertEqual(parsed.currentTurn, .black)
    }

    func testLANCodecFramingAndPacketRoundTrip() throws {
        let p1 = LANPacket.gameStart(boardSize: 19, komi: 7.5, hostColor: 1, hostName: "MacBook")
        let p2 = LANPacket.play(x: 3, y: 15, color: 1)
        let p3 = LANPacket.autoMarkDead(points: [BoardPoint(x: 2, y: 2), BoardPoint(x: 5, y: 6)])

        var stream = Data()
        stream.append(try LANCodec.encodeLine(p1))
        let encodedP2 = try LANCodec.encodeLine(p2)
        // Simulate partial frame delivery
        stream.append(encodedP2.prefix(encodedP2.count / 2))
        let firstBatch = LANCodec.decodeLines(from: &stream)
        XCTAssertEqual(firstBatch, [p1])
        XCTAssertFalse(stream.isEmpty)

        stream.append(encodedP2.dropFirst(encodedP2.count / 2))
        stream.append(try LANCodec.encodeLine(p3))
        let secondBatch = LANCodec.decodeLines(from: &stream)
        XCTAssertEqual(secondBatch, [p2, p3])
        XCTAssertTrue(stream.isEmpty)
    }

    func testResignBySpecificColorAttributesCorrectLoserAndWinner() throws {
        var game = GoGame(boardSize: .medium)
        try game.play(move: .play(BoardPoint(x: 3, y: 3))) // Black move 1; now White's turn
        XCTAssertEqual(game.currentTurn, .white)

        // Even though it is currently White's turn, Black resigns:
        try game.resign(by: .black)
        if case .finished(let winner, let reason) = game.status {
            XCTAssertEqual(winner, .white)
            XCTAssertEqual(reason, "黑方认输，白方中盘胜")
        } else {
            XCTFail("Expected game to be finished after resign")
        }
        XCTAssertEqual(game.history.last?.color, .black)
    }

    func testSingleLibertyOfAtariGroupMatchesGroupStats() throws {
        var board = GoBoard(size: 9)
        try board.play(at: BoardPoint(x: 0, y: 0), color: .white)
        try board.play(at: BoardPoint(x: 1, y: 0), color: .black)
        let expectedIdx = board.index(for: BoardPoint(x: 0, y: 1))
        XCTAssertEqual(board.singleLibertyOfAtariGroup(at: board.index(for: BoardPoint(x: 0, y: 0))), expectedIdx)
        XCTAssertNil(board.singleLibertyOfAtariGroup(at: board.index(for: BoardPoint(x: 1, y: 0))))
    }

    func testTsumegoReadableCoordinatesConvertAllZeroBasedPairs() {
        XCTAssertEqual(TsumegoPuzzle.formatReadableCoordinates("点在 (0,2) 或 B7(1,2)"), "点在 A7 或 B7")
        for puzzle in TsumegoLibrary.all {
            XCTAssertFalse(puzzle.readableWhySolutionWorks.contains("(0,"))
            XCTAssertFalse(puzzle.readableWhyOthersFail.contains("(0,"))
        }
    }

    func testColorSelectionOptionResolvesBlackWhiteAndRandom() {
        XCTAssertEqual(ColorSelectionOption.black.resolveColor().color, .black)
        XCTAssertFalse(ColorSelectionOption.black.resolveColor().wasRandom)
        XCTAssertEqual(ColorSelectionOption.white.resolveColor().color, .white)
        XCTAssertFalse(ColorSelectionOption.white.resolveColor().wasRandom)
        let randomResolved = ColorSelectionOption.random.resolveColor()
        XCTAssertTrue(randomResolved.wasRandom)
        XCTAssertTrue(randomResolved.color == .black || randomResolved.color == .white)
    }

    func testOpeningBookDetectsMisalignedAndFacingKomokuFuseki() throws {
        var board = GoBoard(size: 19)
        try board.play(at: BoardPoint(x: 16, y: 3), color: .black)
        try board.play(at: BoardPoint(x: 16, y: 15), color: .black)
        let info = OpeningBook.identifyCurrentJoseki(board: board, lastMove: BoardPoint(x: 16, y: 15), moveCount: 3)
        XCTAssertEqual(info?.title, "错小目布局")

        var facingBoard = GoBoard(size: 19)
        try facingBoard.play(at: BoardPoint(x: 15, y: 2), color: .black)
        try facingBoard.play(at: BoardPoint(x: 15, y: 16), color: .black)
        let facingInfo = OpeningBook.identifyCurrentJoseki(board: facingBoard, lastMove: BoardPoint(x: 15, y: 16), moveCount: 3)
        XCTAssertEqual(facingInfo?.title, "向小目布局")
    }

    func testHandicapGameSGFRoundTripPreservesStonesAndTurn() throws {
        var game = GoGame(boardSize: .standard, komi: 7.5, handicap: 4)
        try game.play(move: .play(BoardPoint(x: 16, y: 15))) // White's first move
        let sgf = SGFParser.export(game: game)
        XCTAssertTrue(sgf.contains("HA[4]"))
        XCTAssertTrue(sgf.contains("AB["))

        let parsed = try SGFParser.parse(sgf)
        XCTAssertEqual(parsed.board[BoardPoint(x: 3, y: 3)], .black)
        XCTAssertEqual(parsed.board[BoardPoint(x: 15, y: 15)], .black)
        XCTAssertEqual(parsed.board[BoardPoint(x: 16, y: 15)], .white)
        XCTAssertEqual(parsed.currentTurn, .black)
    }

    func testSGFImportSupportsHandicapTagWithoutExplicitAB() throws {
        let externalSGF = "(;GM[1]FF[4]SZ[19]HA[3]KM[0.5];W[qd];B[dd])"
        let parsed = try SGFParser.parse(externalSGF)
        XCTAssertEqual(parsed.handicap, 3)
        XCTAssertEqual(parsed.board[BoardPoint(x: 15, y: 3)], .black)
        XCTAssertEqual(parsed.board[BoardPoint(x: 3, y: 15)], .black)
        XCTAssertEqual(parsed.board[BoardPoint(x: 16, y: 3)], .white)
        XCTAssertEqual(parsed.board[BoardPoint(x: 3, y: 3)], .black)
        XCTAssertEqual(parsed.currentTurn, .white)
    }

    func testQuickLibertyHeuristicSkipsSelfAtariUnlessCapturing() throws {
        var board = GoBoard(size: 9)
        // Corner (0,0) surrounded by White at (1,0) and (0,1) with open liberties for White
        try board.play(at: BoardPoint(x: 1, y: 0), color: .white)
        try board.play(at: BoardPoint(x: 0, y: 1), color: .white)
        let cornerIdx = board.index(for: BoardPoint(x: 0, y: 0))
        XCTAssertFalse(board.hasQuickLibertyOrFriendlySupport(at: cornerIdx, color: .black))

        // Once White at (1,0) and (0,1) have no outside liberties (capture allowed) or (1,1) is Black support:
        let openIdx = board.index(for: BoardPoint(x: 4, y: 4))
        XCTAssertTrue(board.hasQuickLibertyOrFriendlySupport(at: openIdx, color: .black))
        XCTAssertGreaterThanOrEqual(ClassicGamesLibrary.all.count, 46)
    }

    func testSGFMetadataExtractsEventDateAndRanks() throws {
        let sgf = "(;GM[1]FF[4]SZ[19]KM[6.5]EV[LG杯世界棋王战]DT[2025-05-01]PB[申真谞]BR[9段]PW[柯洁]WR[9d]RE[B+R];B[qd];W[dd])"
        let parsed = try SGFParser.parseWithMetadata(sgf)
        XCTAssertEqual(parsed.eventName, "LG杯世界棋王战")
        XCTAssertEqual(parsed.dateText, "2025-05-01")
        XCTAssertEqual(parsed.blackRank, "9段")
        XCTAssertEqual(parsed.whiteRank, "9d")
        XCTAssertEqual(parsed.formattedBlackName, "申真谞 (9段)")
        XCTAssertEqual(parsed.formattedWhiteName, "柯洁 (9d)")
        XCTAssertEqual(parsed.resultText, "B+R")
        XCTAssertEqual(parsed.game.history.count, 2)
    }

    func testSGFExportsAndRestoresPhotoScoringDeadStones() throws {
        var setup = GoBoard(size: 9)
        let aliveBlack = BoardPoint(x: 2, y: 2)
        let deadWhite = BoardPoint(x: 6, y: 6)
        setup.placeSetupStone(at: aliveBlack, color: .black)
        setup.placeSetupStone(at: deadWhite, color: .white)

        var game = GoGame(boardSize: .small, komi: 7.5)
        game.loadSetupBoard(setup, nextTurn: .black)
        game.enterScoring()
        game.setDeadStones([deadWhite])

        let sgf = SGFParser.export(
            game: game,
            blackName: "拍照棋局·黑",
            whiteName: "拍照棋局·白",
            eventName: "拍照数子",
            dateText: "2026-12-02"
        )
        XCTAssertTrue(sgf.contains("EV[拍照数子]"))
        XCTAssertTrue(sgf.contains("DT[2026-12-02]"))
        XCTAssertTrue(sgf.contains("MA[\(deadWhite.toSGF())]"))

        let parsed = try SGFParser.parseWithMetadata(sgf)
        XCTAssertEqual(parsed.eventName, "拍照数子")
        XCTAssertEqual(parsed.dateText, "2026-12-02")
        XCTAssertEqual(parsed.markedDeadStones, [deadWhite])

        var restored = parsed.game
        restored.restoreScoring(deadStones: Set(parsed.markedDeadStones))
        if case .scoring = restored.status {
            XCTAssertEqual(restored.deadStones, [deadWhite])
        } else {
            XCTFail("Expected scoring status after restoreScoring")
        }

        let summary = restored.currentScoreSummary()
        restored.restoreFinished(winner: summary.winner, reason: summary.formattedResult, deadStones: Set(parsed.markedDeadStones))
        if case .finished(_, let reason) = restored.status {
            XCTAssertEqual(reason, summary.formattedResult)
            XCTAssertEqual(restored.deadStones, [deadWhite])
        } else {
            XCTFail("Expected finished status after restoreFinished")
        }
    }

    func testBoardPhotoRecognizerDetectsSyntheticWarmWoodAndGlareBlack() throws {
        let size = 9
        let dim = 270
        var bytes = [UInt8](repeating: 0, count: dim * dim * 4)
        for y in 0..<dim {
            for x in 0..<dim {
                let offset = (y * dim + x) * 4
                bytes[offset] = 205
                bytes[offset + 1] = 162
                bytes[offset + 2] = 102
                bytes[offset + 3] = 255
            }
        }
        let quad = BoardQuad(
            topLeft: CGPoint(x: 0.1, y: 0.1),
            topRight: CGPoint(x: 0.9, y: 0.1),
            bottomRight: CGPoint(x: 0.9, y: 0.9),
            bottomLeft: CGPoint(x: 0.1, y: 0.9)
        )
        let transform = quad.homography()
        func paintStone(col: Int, row: Int, black: Bool) {
            let pt = transform.map(u: Double(col) / Double(size - 1), v: Double(row) / Double(size - 1))
            let cx = Int((pt.x * Double(dim)).rounded())
            let cy = Int((pt.y * Double(dim)).rounded())
            for dy in -9...9 {
                for dx in -9...9 where dx * dx + dy * dy <= 81 {
                    let px = cx + dx, py = cy + dy
                    guard px >= 0, px < dim, py >= 0, py < dim else { continue }
                    let off = (py * dim + px) * 4
                    if black {
                        let isGlare = dx > 2 && dy < -2
                        let v: UInt8 = isGlare ? 120 : 28
                        bytes[off] = v; bytes[off + 1] = v; bytes[off + 2] = v
                    } else {
                        bytes[off] = 245; bytes[off + 1] = 236; bytes[off + 2] = 216
                    }
                }
            }
        }
        paintStone(col: 2, row: 2, black: true)
        paintStone(col: 6, row: 6, black: false)

        let cs = CGColorSpace(name: CGColorSpace.sRGB)!
        let ctx = CGContext(data: &bytes, width: dim, height: dim, bitsPerComponent: 8, bytesPerRow: dim * 4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        let cgImage = ctx.makeImage()!
        let recognized = BoardPhotoRecognizer.recognize(cgImage: cgImage, quad: quad, boardSize: .small)
        XCTAssertEqual(recognized[BoardPoint(x: 2, y: 2)], .black)
        XCTAssertEqual(recognized[BoardPoint(x: 6, y: 6)], .white)
        XCTAssertNil(recognized[BoardPoint(x: 4, y: 4)])
    }

    func testEvaluationMatchesChineseScoreOnEnclosedBoardAndScoring() throws {
        var board = GoBoard(size: 9)
        // Build a fully partitioned 9x9 wall: Black owns rows 0..3, White owns rows 5..8, row 4 split neatly
        for x in 0..<9 {
            try board.play(at: BoardPoint(x: x, y: 3), color: .black)
            try board.play(at: BoardPoint(x: x, y: 5), color: .white)
        }
        let score = board.chineseScore(komi: 7.5)
        let eval = board.estimatePosition(komi: 7.5, nextTurn: .black)
        let exact = board.evaluationFromScoring(komi: 7.5)

        XCTAssertEqual(exact.blackEstimate, score.blackTotal, accuracy: 0.001)
        XCTAssertEqual(exact.whiteEstimate, score.whiteTotal, accuracy: 0.001)
        // All empty intersections strictly enclosed on one side match chineseScore closely once walls settle
        XCTAssertEqual(eval.blackEstimate, score.blackTotal, accuracy: 1.5)

        var game = GoGame(boardSize: .small, komi: 7.5)
        try game.play(move: .play(BoardPoint(x: 4, y: 4)))
        try game.resign(by: .black)
        game.reopenForPlay()
        if case .playing = game.status {
            try game.play(move: .play(BoardPoint(x: 2, y: 2)))
        } else {
            XCTFail("Expected reopenForPlay to restore .playing status")
        }
    }

    func testMCTSAvoidsFillingOwnSecureTerritory() async throws {
        var board = GoBoard(size: 9)
        // Solid Black cross dividing the board; top-left 4x4 is Black's secure territory
        for i in 0..<9 {
            try board.placeSetupStone(at: BoardPoint(x: 4, y: i), color: .black)
            try board.placeSetupStone(at: BoardPoint(x: i, y: 4), color: .black)
        }
        // White stones in the bottom-right quadrant to make a contested game
        try board.placeSetupStone(at: BoardPoint(x: 6, y: 6), color: .white)
        try board.placeSetupStone(at: BoardPoint(x: 7, y: 6), color: .white)
        try board.placeSetupStone(at: BoardPoint(x: 6, y: 7), color: .white)

        var game = GoGame(boardSize: .small, komi: 7.5)
        game.loadSetupBoard(board, nextTurn: .black)

        let engine = MCTSGoEngine(difficulty: .beginner, style: .balanced)
        let move = try await engine.generateMove(for: game, color: .black)
        if case .play(let pt) = move {
            XCTAssertFalse(pt.x <= 3 && pt.y <= 3, "AI should not fill its own secure territory at \(pt)")
        }
    }

    func testMCTSAvoidsPointlessFirstLineMoveEarly() async throws {
        var board = GoBoard(size: 9)
        try board.placeSetupStone(at: BoardPoint(x: 4, y: 4), color: .black)
        try board.placeSetupStone(at: BoardPoint(x: 4, y: 5), color: .white)
        try board.placeSetupStone(at: BoardPoint(x: 6, y: 2), color: .white)

        var game = GoGame(boardSize: .small, komi: 7.5)
        game.loadSetupBoard(board, nextTurn: .black)

        let engine = MCTSGoEngine(difficulty: .intermediate, style: .balanced)
        let move = try await engine.generateMove(for: game, color: .black)
        if case .play(let pt) = move {
            let edgeDist = min(pt.x, pt.y, 8 - pt.x, 8 - pt.y)
            XCTAssertGreaterThan(edgeDist, 0, "AI should not play a pointless first-line move at \(pt)")
        }
    }

    func testMCTSAvoidsPointlessPlayInsideCapturedEnemyCavity() async throws {
        // Real 9x9 sequence where Black captures 3 White stones in the top-left corner,
        // leaving a 3-point enclosed cavity at (0,0), (1,0), (0,1) bordered by a solid connected Black wall.
        var game = GoGame(boardSize: .small, komi: 7.5)
        let sequence = [
            BoardPoint(x: 2, y: 0), BoardPoint(x: 0, y: 0),
            BoardPoint(x: 2, y: 1), BoardPoint(x: 1, y: 0),
            BoardPoint(x: 1, y: 1), BoardPoint(x: 0, y: 1),
            BoardPoint(x: 1, y: 2), BoardPoint(x: 6, y: 6),
            BoardPoint(x: 0, y: 2)
        ]
        for pt in sequence {
            try game.play(move: .play(pt))
        }
        XCTAssertEqual(game.history.last?.capturedCount, 3)

        let engine = MCTSGoEngine(difficulty: .beginner, style: .leesedol)
        let move = try await engine.generateMove(for: game, color: .white)
        guard case .play(let pt) = move else {
            XCTFail("Expected White to play in open area rather than \(move)")
            return
        }
        let deadPocket: Set<BoardPoint> = [
            BoardPoint(x: 0, y: 0), BoardPoint(x: 1, y: 0), BoardPoint(x: 0, y: 1)
        ]
        XCTAssertFalse(deadPocket.contains(pt), "AI should not throw stone into Black's captured cavity \(pt)")
    }

    func testMCTSAvoidsLargerEnemyCavityWithDeadStone() async throws {
        var board = GoBoard(size: 9)
        for y in 0...3 {
            try board.placeSetupStone(at: BoardPoint(x: 3, y: y), color: .black)
        }
        for x in 0...2 {
            try board.placeSetupStone(at: BoardPoint(x: x, y: 3), color: .black)
        }
        // One doomed White stone already sitting inside Black's 9-point corner territory
        try board.placeSetupStone(at: BoardPoint(x: 0, y: 0), color: .white)
        // Some White stones elsewhere in open area
        try board.placeSetupStone(at: BoardPoint(x: 6, y: 6), color: .white)
        try board.placeSetupStone(at: BoardPoint(x: 6, y: 5), color: .white)

        var game = GoGame(boardSize: .small, komi: 7.5)
        game.loadSetupBoard(board, nextTurn: .white)

        let engine = MCTSGoEngine(difficulty: .beginner, style: .leesedol)
        let move = try await engine.generateMove(for: game, color: .white)
        if case .play(let pt) = move {
            XCTAssertFalse(pt.x <= 2 && pt.y <= 2, "AI should not keep playing inside Black's enclosed cavity at \(pt)")
        }
    }

    func testBoardPhotoRecognizerHandlesClusteredCoolWhiteStonesAndWoodGlare() throws {
        let size = 9
        let dim = 360
        var bytes = [UInt8](repeating: 0, count: dim * dim * 4)
        for i in 0..<(dim * dim) {
            bytes[i * 4] = 196
            bytes[i * 4 + 1] = 160
            bytes[i * 4 + 2] = 104
            bytes[i * 4 + 3] = 255
        }
        let quad = BoardQuad(
            topLeft: CGPoint(x: 0.1, y: 0.1),
            topRight: CGPoint(x: 0.9, y: 0.1),
            bottomRight: CGPoint(x: 0.9, y: 0.9),
            bottomLeft: CGPoint(x: 0.1, y: 0.9)
        )
        let transform = quad.homography()
        let cs = CGColorSpace(name: CGColorSpace.sRGB)!
        let ctx = CGContext(data: &bytes, width: dim, height: dim, bitsPerComponent: 8, bytesPerRow: dim * 4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!

        func ptCG(_ u: Double, _ v: Double) -> CGPoint {
            let p = transform.map(u: u, v: v)
            return CGPoint(x: p.x * Double(dim), y: (1.0 - p.y) * Double(dim))
        }

        // Paint dark grid lines
        ctx.setStrokeColor(red: 0.14, green: 0.12, blue: 0.10, alpha: 1.0)
        ctx.setLineWidth(1.5)
        for k in 0..<size {
            let t = Double(k) / Double(size - 1)
            ctx.move(to: ptCG(0, t)); ctx.addLine(to: ptCG(1, t)); ctx.strokePath()
            ctx.move(to: ptCG(t, 0)); ctx.addLine(to: ptCG(t, 1)); ctx.strokePath()
        }

        // Glare patch on empty intersection (6, 2): bright washed-out wood (still crosses grid lines!)
        let glareP = ptCG(6.0 / Double(size - 1), 2.0 / Double(size - 1))
        for dy in -14...14 {
            for dx in -14...14 where dx * dx + dy * dy <= 196 {
                let x = Int(glareP.x) + dx
                let y = dim - 1 - (Int(glareP.y) + dy)
                guard x >= 0, x < dim, y >= 0, y < dim else { continue }
                let off = (y * dim + x) * 4
                let l = 0.299 * Double(bytes[off]) + 0.587 * Double(bytes[off + 1]) + 0.114 * Double(bytes[off + 2])
                if l > 120 { // keep dark grid crosshair intact while washing out wood tint
                    bytes[off] = 206
                    bytes[off + 1] = 200
                    bytes[off + 2] = 186
                }
            }
        }

        // Paint a large 4x3 cluster of cool-tinted white stones (b > r, lum ~ 0.80)
        var whiteCluster: [(Int, Int)] = []
        for r in 4...6 {
            for c in 4...7 {
                whiteCluster.append((c, r))
                let p = ptCG(Double(c) / Double(size - 1), Double(r) / Double(size - 1))
                ctx.setFillColor(red: 0.78, green: 0.80, blue: 0.87, alpha: 1.0)
                ctx.fillEllipse(in: CGRect(x: p.x - 13, y: p.y - 13, width: 26, height: 26))
            }
        }
        let cgImage = ctx.makeImage()!
        let recognized = BoardPhotoRecognizer.recognize(cgImage: cgImage, quad: quad, boardSize: .small)
        for (c, r) in whiteCluster {
            XCTAssertEqual(recognized[BoardPoint(x: c, y: r)], .white, "Expected white stone at (\(c), \(r))")
        }
        XCTAssertNil(recognized[BoardPoint(x: 6, y: 2)], "Wood glare with grid crosshair should stay empty")
    }

    func testBoardPhotoRecognizerAutoDetectsTilted19x19Board() throws {
        let dim = 640
        var bytes = [UInt8](repeating: 0, count: dim * dim * 4)
        for i in 0..<(dim * dim) {
            bytes[i * 4] = 165; bytes[i * 4 + 1] = 160; bytes[i * 4 + 2] = 155; bytes[i * 4 + 3] = 255
        }
        let trueQuad = BoardQuad(
            topLeft: CGPoint(x: 0.14, y: 0.14),
            topRight: CGPoint(x: 0.86, y: 0.15),
            bottomRight: CGPoint(x: 0.90, y: 0.86),
            bottomLeft: CGPoint(x: 0.10, y: 0.85)
        )
        let inv = ProjectiveTransform(p00: trueQuad.topLeft, p10: trueQuad.topRight, p11: trueQuad.bottomRight, p01: trueQuad.bottomLeft)
        let cs = CGColorSpace(name: CGColorSpace.sRGB)!
        let ctx = CGContext(data: &bytes, width: dim, height: dim, bitsPerComponent: 8, bytesPerRow: dim * 4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!

        func ptCG(_ u: Double, _ v: Double) -> CGPoint {
            let p = inv.map(u: u, v: v)
            return CGPoint(x: p.x * Double(dim), y: (1.0 - p.y) * Double(dim))
        }

        let bp = CGMutablePath()
        bp.move(to: ptCG(-0.05, -0.05))
        bp.addLine(to: ptCG(1.05, -0.05))
        bp.addLine(to: ptCG(1.05, 1.05))
        bp.addLine(to: ptCG(-0.05, 1.05))
        bp.closeSubpath()
        ctx.setFillColor(red: 0.82, green: 0.67, blue: 0.41, alpha: 1.0)
        ctx.addPath(bp)
        ctx.fillPath()

        ctx.setStrokeColor(red: 0.12, green: 0.10, blue: 0.08, alpha: 1.0)
        ctx.setLineWidth(1.6)
        for k in 0..<19 {
            let t = Double(k) / 18.0
            ctx.move(to: ptCG(0, t)); ctx.addLine(to: ptCG(1, t)); ctx.strokePath()
            ctx.move(to: ptCG(t, 0)); ctx.addLine(to: ptCG(t, 1)); ctx.strokePath()
        }

        let blacks = [(3, 3), (15, 3), (3, 15), (15, 15), (9, 9)]
        let whites = [(16, 3), (16, 4), (3, 16), (4, 16), (10, 10)]
        for (cx, cy) in blacks {
            let p = ptCG(Double(cx) / 18.0, Double(cy) / 18.0)
            ctx.setFillColor(red: 0.08, green: 0.08, blue: 0.09, alpha: 1.0)
            ctx.fillEllipse(in: CGRect(x: p.x - 10, y: p.y - 10, width: 20, height: 20))
        }
        for (cx, cy) in whites {
            let p = ptCG(Double(cx) / 18.0, Double(cy) / 18.0)
            ctx.setFillColor(red: 0.93, green: 0.93, blue: 0.94, alpha: 1.0)
            ctx.fillEllipse(in: CGRect(x: p.x - 10, y: p.y - 10, width: 20, height: 20))
        }

        let cgImage = ctx.makeImage()!
        let res = BoardPhotoRecognizer.autoDetectAndRecognize(cgImage: cgImage, preferredBoardSize: nil)
        XCTAssertEqual(res.boardSize, .standard)
        for (cx, cy) in blacks {
            XCTAssertEqual(res.board[BoardPoint(x: cx, y: cy)], .black)
        }
        for (cx, cy) in whites {
            XCTAssertEqual(res.board[BoardPoint(x: cx, y: cy)], .white)
        }
    }

    func testMCTSAvoidsRunningDoomedStoneIntoLadder() async throws {
        // Real 9x9 ladder setup: Black stone at (2, 2) is in atari from White (2, 1), (1, 2), (3, 2).
        // White also holds (1, 3), so extending to (2, 3) leaves only 2 liberties (3, 3) and (2, 4),
        // running straight into White's ladder-breaking stones at (2, 5) and (4, 4).
        var board = GoBoard(size: 9)
        board.placeSetupStone(at: BoardPoint(x: 2, y: 2), color: .black)
        board.placeSetupStone(at: BoardPoint(x: 2, y: 1), color: .white)
        board.placeSetupStone(at: BoardPoint(x: 1, y: 2), color: .white)
        board.placeSetupStone(at: BoardPoint(x: 3, y: 2), color: .white)
        board.placeSetupStone(at: BoardPoint(x: 1, y: 3), color: .white)
        board.placeSetupStone(at: BoardPoint(x: 2, y: 5), color: .white)
        board.placeSetupStone(at: BoardPoint(x: 4, y: 4), color: .white)
        board.placeSetupStone(at: BoardPoint(x: 6, y: 2), color: .black)
        board.placeSetupStone(at: BoardPoint(x: 6, y: 6), color: .black)

        var game = GoGame(boardSize: .small, komi: 7.5)
        game.loadSetupBoard(board, nextTurn: .black)

        let engine = MCTSGoEngine(difficulty: .intermediate, style: .balanced)
        let move = try await engine.generateMove(for: game, color: .black)
        guard case .play(let pt) = move else {
            XCTFail("Expected legal play move, got \(move)")
            return
        }
        XCTAssertNotEqual(pt, BoardPoint(x: 2, y: 3), "AI should recognize doomed ladder at (2,3) instead of running into it")
    }

    func testSGFImportToleratesBOMAndLeadingText() throws {
        let raw = "\u{FEFF}这是一盘精选棋谱说明：\n  ( ;GM[1]FF[4]SZ[9]KM[6.5]PB[Black]PW[White];B[ee];W[ge])"
        let parsed = try SGFParser.parseWithMetadata(raw)
        XCTAssertEqual(parsed.game.boardSize, .small)
        XCTAssertEqual(parsed.game.komi, 6.5, accuracy: 0.001)
        XCTAssertEqual(parsed.game.history.count, 2)
    }

    func testLiveBroadcastServiceParsesAtomAndResolvesOGSURLs() throws {
        let xml = """
        <?xml version="1.0" encoding="UTF-8"?>
        <feed xmlns:yt="http://www.youtube.com/xml/schemas/2015" xmlns:media="http://search.yahoo.com/mrss/" xmlns="http://www.w3.org/2005/Atom">
          <entry>
            <yt:videoId>wo4KG7CBbDg</yt:videoId>
            <title>呉清源杯世界女子囲碁オープン戦</title>
            <link rel="alternate" href="https://www.youtube.com/watch?v=wo4KG7CBbDg"/>
            <published>2026-12-03T08:57:32+00:00</published>
            <media:group>
              <media:thumbnail url="https://i4.ytimg.com/vi/wo4KG7CBbDg/hqdefault.jpg"/>
            </media:group>
          </entry>
        </feed>
        """
        let entries = LiveBroadcastService.parseYouTubeAtomFeed(
            data: Data(xml.utf8),
            channelID: "nihonkiin",
            channelName: "日本棋院官方",
            region: "日本"
        )
        XCTAssertEqual(entries.count, 1)
        XCTAssertEqual(entries[0].title, "呉清源杯世界女子囲碁オープン戦")
        XCTAssertEqual(entries[0].videoURL.absoluteString, "https://www.youtube.com/watch?v=wo4KG7CBbDg")
        XCTAssertNotNil(entries[0].publishedAt)

        let ogsWeb = LiveBroadcastService.resolveSGFEndpoint(from: "https://online-go.com/game/654321")
        XCTAssertEqual(ogsWeb?.url.absoluteString, "https://online-go.com/api/v1/games/654321/sgf")
        XCTAssertEqual(ogsWeb?.ogsGameID, "654321")

        let ogsID = LiveBroadcastService.resolveSGFEndpoint(from: "654321")
        XCTAssertEqual(ogsID?.url.absoluteString, "https://online-go.com/api/v1/games/654321/sgf")
        XCTAssertEqual(ogsID?.ogsGameID, "654321")

        let directSGF = LiveBroadcastService.resolveSGFEndpoint(from: "https://example.com/matches/final.sgf")
        XCTAssertEqual(directSGF?.url.absoluteString, "https://example.com/matches/final.sgf")
        XCTAssertNil(directSGF?.ogsGameID)

        XCTAssertNil(LiveBroadcastService.resolveSGFEndpoint(from: "hello world"))

        XCTAssertEqual(
            LiveBroadcastService.youTubeVideoID(from: URL(string: "https://www.youtube.com/watch?v=wo4KG7CBbDg")!),
            "wo4KG7CBbDg"
        )
        XCTAssertEqual(
            LiveBroadcastService.youTubeVideoID(from: URL(string: "https://youtu.be/abc123XYZ")!),
            "abc123XYZ"
        )
        XCTAssertEqual(
            LiveBroadcastService.embedPlaybackURL(for: URL(string: "https://youtu.be/wo4KG7CBbDg")!).absoluteString,
            "https://www.youtube.com/watch?v=wo4KG7CBbDg"
        )
        XCTAssertEqual(
            LiveBroadcastService.embedPlaybackURL(for: URL(string: "https://youtu.be/wo4KG7CBbDg")!, mobile: true).absoluteString,
            "https://m.youtube.com/watch?v=wo4KG7CBbDg"
        )
        XCTAssertEqual(
            LiveBroadcastService.embedPlaybackURL(for: URL(string: "https://www.foxwq.com")!).absoluteString,
            "https://www.foxwq.com"
        )
    }

    func testPlayerClockStateByoyomiCountdownResetAndTimeout() {
        var clock = PlayerClockState(preset: .pureByoyomi)
        XCTAssertTrue(clock.isInByoyomi)
        XCTAssertEqual(clock.byoyomiSecondsRemaining, 30)
        XCTAssertEqual(clock.byoyomiPeriodsRemaining, 3)

        for _ in 0..<25 {
            XCTAssertFalse(clock.tick())
        }
        XCTAssertTrue(clock.isUrgent)
        XCTAssertEqual(clock.byoyomiSecondsRemaining, 5)
        XCTAssertEqual(clock.displayText, "读秒 05秒 (3次)")

        clock.resetForMove()
        XCTAssertEqual(clock.byoyomiSecondsRemaining, 30)
        XCTAssertEqual(clock.byoyomiPeriodsRemaining, 3)

        // Exhaust all 3 periods -> timeout on last second of period 1
        for _ in 0..<30 {
            XCTAssertFalse(clock.tick())
        }
        XCTAssertEqual(clock.byoyomiPeriodsRemaining, 2)
        for _ in 0..<30 {
            XCTAssertFalse(clock.tick())
        }
        XCTAssertEqual(clock.byoyomiPeriodsRemaining, 1)
        for _ in 0..<29 {
            XCTAssertFalse(clock.tick())
        }
        XCTAssertTrue(clock.tick())
        XCTAssertEqual(clock.displayText, "已超时")
    }

    func testLANSyncCodecAndMergeBehavior() throws {
        let sharedID = UUID()
        let localOnlyID = UUID()
        let remoteOnlyID = UUID()
        let olderDate = Date(timeIntervalSince1970: 1_700_000_000)
        let newerDate = Date(timeIntervalSince1970: 1_700_001_000)

        let local = SyncSnapshot(
            deviceID: "mac-1",
            deviceName: "Mac",
            generatedAt: olderDate,
            progress: SyncProgress(
                completedLessonIDs: ["l1"],
                solvedPuzzleIDs: ["p1"],
                mistakePuzzleIDs: ["p2", "p3"],
                studiedClassicGameIDs: ["c1"],
                puzzleStreak: 2
            ),
            records: [
                SyncGameRecord(
                    id: sharedID,
                    updatedAt: olderDate,
                    boardSize: .standard,
                    humanColor: .black,
                    opponentName: "AI",
                    moveCount: 10,
                    resultText: "进行中",
                    sgf: "(;SZ[19];B[pd])",
                    photoJPEGData: Data([0xFF, 0xD8, 0xFF])
                ),
                SyncGameRecord(
                    id: localOnlyID,
                    updatedAt: olderDate,
                    boardSize: .small,
                    humanColor: .white,
                    opponentName: "Local",
                    moveCount: 4,
                    resultText: "B+R",
                    sgf: "(;SZ[9];B[ee])"
                )
            ]
        )

        let remote = SyncSnapshot(
            deviceID: "ios-1",
            deviceName: "iPhone",
            generatedAt: newerDate,
            progress: SyncProgress(
                completedLessonIDs: ["l2"],
                solvedPuzzleIDs: ["p2"],
                mistakePuzzleIDs: ["p4"],
                studiedClassicGameIDs: ["c2"],
                puzzleStreak: 5
            ),
            records: [
                SyncGameRecord(
                    id: sharedID,
                    updatedAt: newerDate,
                    boardSize: .standard,
                    humanColor: .black,
                    opponentName: "AI",
                    moveCount: 25,
                    resultText: "W+3.5",
                    sgf: "(;SZ[19];B[pd];W[dp])"
                ),
                SyncGameRecord(
                    id: remoteOnlyID,
                    updatedAt: newerDate,
                    boardSize: .standard,
                    humanColor: .black,
                    opponentName: "Remote",
                    moveCount: 1,
                    resultText: "进行中",
                    sgf: "(;SZ[19];B[dd])"
                )
            ]
        )

        let frame = try LANSyncCodec.encodeFrame(remote)
        var buf = Data(frame)
        let decoded = LANSyncCodec.decodeFrames(from: &buf)
        XCTAssertEqual(decoded.count, 1)
        XCTAssertTrue(buf.isEmpty)
        XCTAssertEqual(decoded.first?.deviceID, "ios-1")

        let merged = LANSyncMerge.merge(local: local, remote: remote)
        XCTAssertEqual(merged.progress.completedLessonIDs, ["l1", "l2"])
        XCTAssertEqual(merged.progress.solvedPuzzleIDs, ["p1", "p2"])
        XCTAssertEqual(merged.progress.mistakePuzzleIDs, ["p3", "p4"])
        XCTAssertEqual(merged.progress.studiedClassicGameIDs, ["c1", "c2"])
        XCTAssertEqual(merged.progress.puzzleStreak, 5)
        XCTAssertEqual(merged.addedRecords, 1)
        XCTAssertEqual(merged.updatedRecords, 1)
        XCTAssertEqual(merged.records.count, 3)

        let mergedShared = merged.records.first { $0.id == sharedID }
        XCTAssertEqual(mergedShared?.moveCount, 25)
        XCTAssertEqual(mergedShared?.photoJPEGData, Data([0xFF, 0xD8, 0xFF]))
    }
}
