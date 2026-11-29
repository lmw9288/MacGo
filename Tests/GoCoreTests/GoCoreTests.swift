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
        // Build a 26+ move game where Black controls almost the entire 9x9 board and White has virtually nothing
        var blackMoves: [BoardPoint] = []
        for y in 1...7 {
            for x in [1, 3, 5, 7] {
                blackMoves.append(BoardPoint(x: x, y: y))
            }
        }
        // Play 18 black stones and white passes to reach >= 26 moves with massive Black lead
        for i in 0..<18 {
            try game.play(move: .play(blackMoves[i]))
            if i < 17 {
                try game.play(move: .pass)
            }
        }
        // Now it's White's turn at move 27, hopelessly behind
        let engine = MCTSGoEngine(difficulty: .beginner)
        let move = try await engine.generateMove(for: game, color: .white)
        XCTAssertEqual(move, .resign)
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
        XCTAssertFalse(ClassicGamesLibrary.all.isEmpty)
        for classic in ClassicGamesLibrary.all {
            let parsed = try SGFParser.parse(classic.sgf)
            XCTAssertEqual(parsed.boardSize, classic.boardSize)
            XCTAssertGreaterThan(parsed.history.count, 10)
            XCTAssertLessThanOrEqual(classic.highlightMove, parsed.history.count)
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

    func testAcademyDemosAndClassicLinksAreValid() throws {
        XCTAssertFalse(GoAcademyLibrary.lessons.isEmpty)
        for lesson in GoAcademyLibrary.lessons {
            if let sgf = lesson.demoSGF {
                let parsed = try SGFParser.parse(sgf)
                XCTAssertGreaterThan(parsed.history.count, 0)
            }
            if let cid = lesson.classicGameID {
                XCTAssertTrue(ClassicGamesLibrary.all.contains(where: { $0.id == cid }))
            }
        }
    }

    func testAllTsumegoPuzzlesHaveValidSetupAndLegalSolutions() throws {
        XCTAssertFalse(TsumegoLibrary.all.isEmpty)
        for puzzle in TsumegoLibrary.all {
            var game = puzzle.initialGame()
            for pt in puzzle.solutionMoves {
                try game.play(move: .play(pt))
            }
        }
    }
}
