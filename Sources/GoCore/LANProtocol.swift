import Foundation

public enum LANPacket: Codable, Equatable, Sendable {
    case hello(name: String)
    case gameStart(boardSize: Int, komi: Double, hostColor: Int, hostName: String)
    case play(x: Int, y: Int, color: Int)
    case pass(color: Int)
    case resign(color: Int)
    case undo(steps: Int)
    case undoRequest(steps: Int, requesterName: String)
    case undoResponse(approved: Bool, steps: Int)
    case enterScoring
    case autoMarkDead(points: [BoardPoint])
    case toggleDeadStone(x: Int, y: Int)
    case resumeFromScoring
    case finalizeScoring
    case ping
}

public enum LANCodec {
    private static let maxBufferBytes = 512 * 1024

    public static func encodeLine(_ packet: LANPacket) throws -> Data {
        var data = try JSONEncoder().encode(packet)
        data.append(0x0A)
        return data
    }

    /// Consumes complete newline-delimited JSON packets from `buffer`, leaving any incomplete tail intact.
    public static func decodeLines(from buffer: inout Data) -> [LANPacket] {
        if buffer.count > maxBufferBytes {
            buffer.removeAll(keepingCapacity: false)
            return []
        }
        var packets: [LANPacket] = []
        let decoder = JSONDecoder()

        while let newlineIndex = buffer.firstIndex(of: 0x0A) {
            let lineData = buffer[buffer.startIndex..<newlineIndex]
            let nextStart = buffer.index(after: newlineIndex)
            buffer.removeSubrange(buffer.startIndex..<nextStart)

            guard !lineData.isEmpty else { continue }
            if let packet = try? decoder.decode(LANPacket.self, from: Data(lineData)) {
                packets.append(packet)
            }
        }
        return packets
    }
}

public enum LANNetworkInfo {
    /// Returns local non-loopback IPv4 addresses (prioritizing Wi-Fi / Ethernet `en*` interfaces).
    public static func localIPv4Addresses() -> [String] {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else {
            return []
        }
        defer { freeifaddrs(ifaddr) }

        var preferred: [String] = []
        var fallback: [String] = []

        var ptr: UnsafeMutablePointer<ifaddrs>? = firstAddr
        while let current = ptr {
            defer { ptr = current.pointee.ifa_next }
            let flags = Int32(current.pointee.ifa_flags)
            guard (flags & IFF_UP) != 0,
                  (flags & IFF_LOOPBACK) == 0,
                  let addr = current.pointee.ifa_addr,
                  addr.pointee.sa_family == UInt8(AF_INET) else {
                continue
            }

            var hostBuffer = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            let result = getnameinfo(
                addr,
                socklen_t(addr.pointee.sa_len),
                &hostBuffer,
                socklen_t(hostBuffer.count),
                nil,
                0,
                NI_NUMERICHOST
            )
            guard result == 0 else { continue }
            let ip = hostBuffer.withUnsafeBufferPointer { buf -> String in
                guard let base = buf.baseAddress else { return "" }
                return String(cString: base)
            }
            guard !ip.isEmpty, !ip.hasPrefix("169.254.") else { continue }

            let name = String(cString: current.pointee.ifa_name)
            if name == "en0" || name == "en1" {
                if !preferred.contains(ip) { preferred.append(ip) }
            } else if !fallback.contains(ip) {
                fallback.append(ip)
            }
        }

        return preferred + fallback
    }
}
