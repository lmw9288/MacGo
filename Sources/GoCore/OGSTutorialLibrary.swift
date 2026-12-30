import Foundation

public struct OGSTutorialBounds: Equatable, Sendable {
    public let top: Int
    public let left: Int
    public let bottom: Int
    public let right: Int

    public init(top: Int, left: Int, bottom: Int, right: Int) {
        self.top = top
        self.left = left
        self.bottom = bottom
        self.right = right
    }
}

public struct OGSTutorialPage: Identifiable, Equatable, Sendable {
    public let id: String
    public let text: String
    public let width: Int
    public let height: Int
    public let initialPlayer: StoneColor
    public let blackStones: [BoardPoint]
    public let whiteStones: [BoardPoint]
    public let bounds: OGSTutorialBounds?
    public let marks: [String: [BoardPoint]]
    /// Accepted move sequences (alternating player / opponent moves in board coords).
    /// Empty sequence means any legal move is accepted (`isWildcard == true`).
    public let correctSequences: [[BoardPoint]]
    public let isWildcard: Bool

    public func makeInitialBoard() -> GoBoard {
        let size = max(width, height)
        var board = GoBoard(size: size)
        for pt in blackStones {
            if pt.x >= 0 && pt.x < size && pt.y >= 0 && pt.y < size {
                board.placeSetupStone(at: pt, color: .black)
            }
        }
        for pt in whiteStones {
            if pt.x >= 0 && pt.x < size && pt.y >= 0 && pt.y < size {
                board.placeSetupStone(at: pt, color: .white)
            }
        }
        return board
    }

    public var firstMoveHints: [BoardPoint] {
        var seen = Set<BoardPoint>()
        var out: [BoardPoint] = []
        for seq in correctSequences {
            if let first = seq.first, seen.insert(first).inserted {
                out.append(first)
            }
        }
        return out
    }
}

public struct OGSTutorialLesson: Identifiable, Equatable, Sendable {
    public let id: String
    public let sectionIndex: Int
    public let code: String
    public let title: String
    public let subtext: String
    public let pages: [OGSTutorialPage]
}

public struct OGSTutorialSection: Identifiable, Equatable, Sendable {
    public let index: Int
    public let rawName: String
    public let displayName: String
    public let lessons: [OGSTutorialLesson]

    public var id: Int { index }

    public var totalPages: Int {
        lessons.reduce(0) { $0 + $1.pages.count }
    }
}

private final class OGSTutorialBundleToken {}

public enum OGSTutorialLibrary {
    public static let sections: [OGSTutorialSection] = loadSections()

    public static var allLessons: [OGSTutorialLesson] {
        sections.flatMap(\.lessons)
    }

    public static var totalPageCount: Int {
        allLessons.reduce(0) { $0 + $1.pages.count }
    }

    private static let localizedSectionNames: [String: String] = [
        "Fundamentals": "基础规则",
        "Basic Principles": "基本原则",
        "Basic Skills": "基本技巧",
        "Beginner Level 1": "入门 1 级",
        "Beginner Level 2": "入门 2 级",
        "Beginner Level 3": "入门 3 级",
        "Beginner Level 4": "入门 4 级"
    ]

    private struct RawFile: Decodable {
        let sections: [RawSection]
    }

    private struct RawSection: Decodable {
        let name: String
        let index: Int
        let lessons: [RawLesson]
    }

    private struct RawLesson: Decodable {
        let id: String
        let code: String
        let title: String
        let subtext: String
        let pages: [RawPage]
    }

    private struct RawPage: Decodable {
        let t: String?
        let w: Int?
        let h: Int?
        let p: String?
        let b: String?
        let wt: String?
        let bnd: [Int]?
        let m: [String: String]?
        let c: [String]?
    }

    private static func findResourceURL() -> URL? {
        if let url = Bundle.main.url(forResource: "ogs_tutorial", withExtension: "json") {
            return url
        }
        let frameworkBundle = Bundle(for: OGSTutorialBundleToken.self)
        if let url = frameworkBundle.url(forResource: "ogs_tutorial", withExtension: "json") {
            return url
        }
        if let url = frameworkBundle.url(forResource: "ogs_tutorial", withExtension: "json", subdirectory: "Resources") {
            return url
        }
        #if SWIFT_PACKAGE
        if let url = Bundle.module.url(forResource: "ogs_tutorial", withExtension: "json") {
            return url
        }
        #endif
        return nil
    }

    private static func decodePoints(_ encoded: String?) -> [BoardPoint] {
        guard let encoded, encoded.count >= 2 else { return [] }
        let scalars = Array(encoded.unicodeScalars)
        var points: [BoardPoint] = []
        points.reserveCapacity(scalars.count / 2)
        let aVal = Int(UnicodeScalar("a").value)
        var i = 0
        while i + 1 < scalars.count {
            let x = Int(scalars[i].value) - aVal
            let y = Int(scalars[i + 1].value) - aVal
            if x >= 0 && x < 25 && y >= 0 && y < 25 {
                points.append(BoardPoint(x: x, y: y))
            }
            i += 2
        }
        return points
    }

    private static func loadSections() -> [OGSTutorialSection] {
        guard let url = findResourceURL(),
              let data = try? Data(contentsOf: url),
              let raw = try? JSONDecoder().decode(RawFile.self, from: data) else {
            return []
        }

        return raw.sections.map { sec in
            let lessons: [OGSTutorialLesson] = sec.lessons.enumerated().map { _, l in
                let pages: [OGSTutorialPage] = l.pages.enumerated().compactMap { pIdx, rp in
                    let w = rp.w ?? 9
                    let h = rp.h ?? 9
                    let rawCorrect = rp.c ?? []
                    let isWildcard = rawCorrect.contains("any")
                    let seqs: [[BoardPoint]] = isWildcard ? [] : rawCorrect.map { decodePoints($0) }.filter { !$0.isEmpty }
                    if !isWildcard && seqs.isEmpty { return nil }

                    let bounds: OGSTutorialBounds?
                    if let b = rp.bnd, b.count == 4 {
                        bounds = OGSTutorialBounds(top: b[0], left: b[1], bottom: b[2], right: b[3])
                    } else {
                        bounds = nil
                    }

                    var marks: [String: [BoardPoint]] = [:]
                    if let m = rp.m {
                        for (k, v) in m {
                            let pts = decodePoints(v)
                            if !pts.isEmpty { marks[k] = pts }
                        }
                    }

                    return OGSTutorialPage(
                        id: "\(l.id)-\(pIdx)",
                        text: rp.t ?? "",
                        width: w,
                        height: h,
                        initialPlayer: rp.p == "w" ? .white : .black,
                        blackStones: decodePoints(rp.b),
                        whiteStones: decodePoints(rp.wt),
                        bounds: bounds,
                        marks: marks,
                        correctSequences: seqs,
                        isWildcard: isWildcard
                    )
                }

                return OGSTutorialLesson(
                    id: l.id,
                    sectionIndex: sec.index,
                    code: l.code,
                    title: l.title,
                    subtext: l.subtext,
                    pages: pages
                )
            }.filter { !$0.pages.isEmpty }

            return OGSTutorialSection(
                index: sec.index,
                rawName: sec.name,
                displayName: localizedSectionNames[sec.name] ?? sec.name,
                lessons: lessons
            )
        }
    }
}
