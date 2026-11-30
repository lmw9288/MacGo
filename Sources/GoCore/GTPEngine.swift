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

public final class GTPEngine: GoEngine, @unchecked Sendable {
    public let executablePath: String
    public let arguments: [String]
    public var name: String {
        URL(fileURLWithPath: executablePath).lastPathComponent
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
        let history = game.history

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

            for record in history {
                let c = record.color == .black ? "B" : "W"
                switch record.move {
                case .play(let p):
                    commands.append("play \(c) \(p.toGTP(boardSize: size))")
                case .pass:
                    commands.append("play \(c) pass")
                case .resign:
                    break
                }
            }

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
}
