import Foundation

public enum GTPEngineError: Error, LocalizedError, Sendable {
    case executableNotFound(String)
    case processFailed(String)
    case invalidResponse(String)

    public var errorDescription: String? {
        switch self {
        case .executableNotFound(let path):
            return "未找到 GTP 引擎可执行文件：\(path)"
        case .processFailed(let msg):
            return "GTP 引擎运行失败：\(msg)"
        case .invalidResponse(let resp):
            return "GTP 引擎返回无效响应：\(resp)"
        }
    }
}

public struct GTPPhotoAnalysisResult: Sendable {
    public let scoreText: String?
    public let deadStones: Set<BoardPoint>
    public let continuation: [(color: StoneColor, move: Move)]

    public init(scoreText: String?, deadStones: Set<BoardPoint>, continuation: [(color: StoneColor, move: Move)]) {
        self.scoreText = scoreText
        self.deadStones = deadStones
        self.continuation = continuation
    }
}

public final class GTPEngine: GoEngine, @unchecked Sendable {
    public let executablePath: String
    public let arguments: [String]
    public var name: String {
        URL(fileURLWithPath: executablePath).lastPathComponent
    }

    public static func kataGoOverrideConfig(for difficulty: AIDifficulty) -> String {
        switch difficulty {
        case .beginner:
            return "maxVisits=1,maxPlayouts=1,chosenMoveTemperatureEarly=0.85,chosenMoveTemperature=0.50"
        case .intermediate:
            return "maxVisits=12,maxTime=1.0,chosenMoveTemperatureEarly=0.45,chosenMoveTemperature=0.25"
        case .advanced:
            return "maxVisits=80,maxTime=2.5,chosenMoveTemperatureEarly=0.25,chosenMoveTemperature=0.10"
        }
    }

    public static func kataGoDifficultySummary(for difficulty: AIDifficulty) -> String {
        switch difficulty {
        case .beginner:
            return "KataGo 入门：1 次搜索 + 较高随机性（适合入门/让子练习）"
        case .intermediate:
            return "KataGo 进阶：12 次搜索 + 适度随机性（约业余段位）"
        case .advanced:
            return "KataGo 挑战：80 次搜索（约业余高段～强力对弈）"
        }
    }

    public static func resolvedArguments(
        baseArguments: [String],
        executablePath: String,
        difficulty: AIDifficulty
    ) -> [String] {
        var args = baseArguments
        let isKataGo = URL(fileURLWithPath: executablePath).lastPathComponent.lowercased().contains("katago")
        if isKataGo && !args.contains("-override-config") {
            args.append(contentsOf: ["-override-config", kataGoOverrideConfig(for: difficulty)])
        }
        return args
    }

    public init(executablePath: String, arguments: [String] = []) {
        self.executablePath = executablePath
        self.arguments = arguments
    }

    public func generateMove(for game: GoGame, color: StoneColor) async throws -> Move {
        #if os(macOS)
        let execPath = executablePath
        let args = arguments
        let size = game.boardSize.rawValue
        let komi = game.komi
        let setupCommands = Self.buildSetupAndHistoryCommands(for: game)

        return try await Task.detached(priority: .userInitiated) {
            guard FileManager.default.isExecutableFile(atPath: execPath) else {
                throw GTPEngineError.executableNotFound(execPath)
            }

            let process = Process()
            process.executableURL = URL(fileURLWithPath: execPath)
            process.arguments = args

            let stdinPipe = Pipe()
            let stdoutPipe = Pipe()
            let stderrPipe = Pipe()
            process.standardInput = stdinPipe
            process.standardOutput = stdoutPipe
            process.standardError = stderrPipe

            var commands: [String] = [
                "boardsize \(size)",
                "clear_board",
                String(format: "komi %.1f", komi)
            ]
            commands.append(contentsOf: setupCommands)

            let genColor = color == .black ? "B" : "W"
            commands.append("genmove \(genColor)")
            commands.append("quit")

            let script = commands.joined(separator: "\n") + "\n"

            try process.run()
            if let data = script.data(using: .utf8) {
                stdinPipe.fileHandleForWriting.write(data)
            }
            try? stdinPipe.fileHandleForWriting.close()
            process.waitUntilExit()

            let outData = stdoutPipe.fileHandleForReading.readDataToEndOfFile()
            let output = String(data: outData, encoding: .utf8) ?? ""

            // Parse GTP responses separated by double newlines; genmove is the second-to-last response before quit
            let blocks = output
                .components(separatedBy: "\n\n")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }

            // Find the response for genmove (index = commands.count - 2)
            let genIndex = commands.count - 2
            let responseLine: String
            if genIndex >= 0 && genIndex < blocks.count {
                responseLine = blocks[genIndex]
            } else if let lastSuccess = blocks.dropLast().last {
                responseLine = lastSuccess
            } else {
                let errData = stderrPipe.fileHandleForReading.readDataToEndOfFile()
                let errStr = String(data: errData, encoding: .utf8) ?? ""
                throw GTPEngineError.processFailed(errStr.isEmpty ? "无输出" : errStr)
            }

            if responseLine.hasPrefix("?") {
                throw GTPEngineError.invalidResponse(responseLine)
            }

            let token = responseLine
                .replacingOccurrences(of: "=", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .uppercased()

            if token == "PASS" {
                return .pass
            }
            if token == "RESIGN" {
                return .resign
            }
            guard let point = BoardPoint.fromGTP(token, boardSize: size) else {
                throw GTPEngineError.invalidResponse(responseLine)
            }
            return .play(point)
        }.value
        #else
        throw GTPEngineError.processFailed("iOS 暂不支持外部 GTP 进程，请使用内置 MCTS AI")
        #endif
    }

    /// Runs a single batch GTP session (e.g., KataGo) to evaluate final score/dead stones
    /// and generate up to `maxMoves` continuation moves without reloading weights per move.
    public func analyzeAndContinue(for game: GoGame, maxMoves: Int = 10) async throws -> GTPPhotoAnalysisResult {
        #if os(macOS)
        let execPath = executablePath
        let args = arguments
        let size = game.boardSize.rawValue
        let komi = game.komi
        let startTurn = game.currentTurn
        let limit = max(0, min(10, maxMoves))
        let setupCommands = Self.buildSetupAndHistoryCommands(for: game)

        return try await Task.detached(priority: .userInitiated) {
            guard FileManager.default.isExecutableFile(atPath: execPath) else {
                throw GTPEngineError.executableNotFound(execPath)
            }

            let process = Process()
            process.executableURL = URL(fileURLWithPath: execPath)
            process.arguments = args

            let stdinPipe = Pipe()
            let stdoutPipe = Pipe()
            let stderrPipe = Pipe()
            process.standardInput = stdinPipe
            process.standardOutput = stdoutPipe
            process.standardError = stderrPipe

            var commands: [String] = [
                "boardsize \(size)",
                "clear_board",
                String(format: "komi %.1f", komi)
            ]
            commands.append(contentsOf: setupCommands)

            let deadStatusIdx = commands.count
            commands.append("final_status_list dead")
            let finalScoreIdx = commands.count
            commands.append("final_score")

            let genStartIdx = commands.count
            var turn = startTurn
            var colors: [StoneColor] = []
            for _ in 0..<limit {
                commands.append("genmove \(turn == .black ? "B" : "W")")
                colors.append(turn)
                turn = turn.opposite
            }
            commands.append("quit")

            let script = commands.joined(separator: "\n") + "\n"
            try process.run()
            if let data = script.data(using: .utf8) {
                stdinPipe.fileHandleForWriting.write(data)
            }
            try? stdinPipe.fileHandleForWriting.close()
            process.waitUntilExit()

            let outData = stdoutPipe.fileHandleForReading.readDataToEndOfFile()
            let output = String(data: outData, encoding: .utf8) ?? ""
            let blocks = output
                .components(separatedBy: "\n\n")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }

            var deadStones = Set<BoardPoint>()
            if deadStatusIdx < blocks.count, blocks[deadStatusIdx].hasPrefix("=") {
                let body = blocks[deadStatusIdx].dropFirst().trimmingCharacters(in: .whitespacesAndNewlines)
                for token in body.components(separatedBy: .whitespacesAndNewlines) where !token.isEmpty {
                    if let pt = BoardPoint.fromGTP(token, boardSize: size) {
                        deadStones.insert(pt)
                    }
                }
            }

            var scoreText: String?
            if finalScoreIdx < blocks.count, blocks[finalScoreIdx].hasPrefix("=") {
                let raw = blocks[finalScoreIdx].dropFirst().trimmingCharacters(in: .whitespacesAndNewlines)
                scoreText = Self.formatGTPScore(raw)
            }

            var continuation: [(color: StoneColor, move: Move)] = []
            var consecutivePasses = 0
            for idx in 0..<limit {
                let blockIdx = genStartIdx + idx
                guard blockIdx < blocks.count else { break }
                let block = blocks[blockIdx]
                if block.hasPrefix("?") { break }
                let token = block
                    .replacingOccurrences(of: "=", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .uppercased()
                let move: Move
                if token == "PASS" {
                    move = .pass
                    consecutivePasses += 1
                } else if token == "RESIGN" {
                    break
                } else if let pt = BoardPoint.fromGTP(token, boardSize: size) {
                    move = .play(pt)
                    consecutivePasses = 0
                } else {
                    break
                }
                continuation.append((colors[idx], move))
                if consecutivePasses >= 2 { break }
            }

            return GTPPhotoAnalysisResult(
                scoreText: scoreText,
                deadStones: deadStones,
                continuation: continuation
            )
        }.value
        #else
        throw GTPEngineError.processFailed("iOS 暂不支持外部 GTP 进程")
        #endif
    }

    private static func buildSetupAndHistoryCommands(for game: GoGame) -> [String] {
        let size = game.boardSize.rawValue
        var cmds: [String] = []
        if let setup = game.initialSetupBoard {
            for y in 0..<size {
                for x in 0..<size {
                    let pt = BoardPoint(x: x, y: y)
                    if let color = setup[pt] {
                        cmds.append("play \(color == .black ? "B" : "W") \(pt.toGTP(boardSize: size))")
                    }
                }
            }
        }
        for record in game.history {
            let c = record.color == .black ? "B" : "W"
            switch record.move {
            case .play(let p):
                cmds.append("play \(c) \(p.toGTP(boardSize: size))")
            case .pass:
                cmds.append("play \(c) pass")
            case .resign:
                break
            }
        }
        return cmds
    }

    public static func formatGTPScore(_ raw: String) -> String? {
        let s = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if s == "0" || s == "DRAW" || s == "JIGO" { return "和棋" }
        if s.hasPrefix("B+") {
            let rest = String(s.dropFirst(2))
            if rest == "R" || rest == "RESIGN" { return "黑胜（中盘）" }
            return "黑胜 \(rest) 目"
        }
        if s.hasPrefix("W+") {
            let rest = String(s.dropFirst(2))
            if rest == "R" || rest == "RESIGN" { return "白胜（中盘）" }
            return "白胜 \(rest) 目"
        }
        return nil
    }
}
