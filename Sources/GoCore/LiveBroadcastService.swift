import Foundation

public struct GoBroadcastChannel: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let region: String
    public let subtitle: String
    public let webURL: URL
    public let rssChannelID: String?

    public init(
        id: String,
        name: String,
        region: String,
        subtitle: String,
        webURL: URL,
        rssChannelID: String? = nil
    ) {
        self.id = id
        self.name = name
        self.region = region
        self.subtitle = subtitle
        self.webURL = webURL
        self.rssChannelID = rssChannelID
    }

    public var rssFeedURL: URL? {
        guard let rssChannelID, !rssChannelID.isEmpty else { return nil }
        return URL(string: "https://www.youtube.com/feeds/videos.xml?channel_id=\(rssChannelID)")
    }
}

public struct GoBroadcastEntry: Identifiable, Hashable, Sendable {
    public let id: String
    public let channelID: String
    public let channelName: String
    public let region: String
    public let title: String
    public let videoURL: URL
    public let thumbnailURL: URL?
    public let publishedAt: Date?

    public init(
        id: String,
        channelID: String,
        channelName: String,
        region: String,
        title: String,
        videoURL: URL,
        thumbnailURL: URL? = nil,
        publishedAt: Date? = nil
    ) {
        self.id = id
        self.channelID = channelID
        self.channelName = channelName
        self.region = region
        self.title = title
        self.videoURL = videoURL
        self.thumbnailURL = thumbnailURL
        self.publishedAt = publishedAt
    }
}

public enum LiveBroadcastError: Error, LocalizedError, Sendable {
    case invalidURL
    case emptySGF
    case networkFailure(String)

    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "请输入有效的 OGS 对局链接（如 https://online-go.com/game/123456）、对局 ID 或 .sgf 网址"
        case .emptySGF:
            return "远程未返回有效的 SGF 棋谱内容"
        case .networkFailure(let reason):
            return "网络请求失败：\(reason)"
        }
    }
}

public enum LiveBroadcastService {
    /// Curated public official YouTube RSS feeds (no login, no API key required).
    public static let officialRSSChannels: [GoBroadcastChannel] = [
        GoBroadcastChannel(
            id: "nihonkiin",
            name: "日本棋院官方",
            region: "日本",
            subtitle: "七大头衔战直播与职业棋手解说",
            webURL: URL(string: "https://www.youtube.com/@nihonkiin_ch/streams")!,
            rssChannelID: "UCl4UWklKYTaUOZAhSJAprWQ"
        ),
        GoBroadcastChannel(
            id: "baduktv",
            name: "韩国 Baduk TV",
            region: "韩国",
            subtitle: "韩国围棋联赛与国际大赛直播",
            webURL: URL(string: "https://www.youtube.com/@BadukTV_official/streams")!,
            rssChannelID: "UC_kyhuCGhgbur6g7NJ_Nrqw"
        ),
        GoBroadcastChannel(
            id: "redmond",
            name: "Michael Redmond 九段",
            region: "英文解说",
            subtitle: "职业九段英文深度讲解",
            webURL: URL(string: "https://www.youtube.com/@michaelredmondsgotv")!,
            rssChannelID: "UCRJyagla1B5cxIfR4i2LdgA"
        ),
        GoBroadcastChannel(
            id: "aga",
            name: "美国围棋协会 AGA",
            region: "北美",
            subtitle: "北美大赛直播与职业讲评",
            webURL: URL(string: "https://www.youtube.com/@USGOWeb/streams")!,
            rssChannelID: "UCR3qjXCiYEokW7bW3HkFzfg"
        )
    ]

    /// Public live stream portals for direct launch (no scraping or auth bypass).
    public static let livePortalChannels: [GoBroadcastChannel] = [
        GoBroadcastChannel(
            id: "foxwq",
            name: "腾讯野狐围棋",
            region: "国内",
            subtitle: "绝艺 AI + 职业棋手直播",
            webURL: URL(string: "https://www.foxwq.com")!
        ),
        GoBroadcastChannel(
            id: "yike",
            name: "弈客围棋直播",
            region: "国内",
            subtitle: "实时棋谱直播与 AI 战报",
            webURL: URL(string: "https://www.yikeweiqi.com")!
        ),
        GoBroadcastChannel(
            id: "bilibili",
            name: "B站围棋直播",
            region: "国内",
            subtitle: "赛事回放与棋手解说直播间",
            webURL: URL(string: "https://search.bilibili.com/live?keyword=%E5%9B%B4%E6%A3%8B")!
        ),
        GoBroadcastChannel(
            id: "twitch",
            name: "Twitch Go 专区",
            region: "国际",
            subtitle: "欧美棋友与赛事实时直播",
            webURL: URL(string: "https://www.twitch.tv/directory/category/go")!
        )
    ]

    /// Fetches and merges recent videos/streams from all official RSS channels.
    public static func fetchAllOfficialFeeds() async -> (entries: [GoBroadcastEntry], failedCount: Int) {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 8
        config.timeoutIntervalForResource = 12
        let session = URLSession(configuration: config)

        return await withTaskGroup(of: (entries: [GoBroadcastEntry], failed: Bool).self) { group in
            for channel in officialRSSChannels {
                guard let url = channel.rssFeedURL else { continue }
                group.addTask {
                    do {
                        var request = URLRequest(url: url)
                        request.setValue("MacGo/1.0", forHTTPHeaderField: "User-Agent")
                        let (data, response) = try await session.data(for: request)
                        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                            return ([], true)
                        }
                        let parsed = parseYouTubeAtomFeed(
                            data: data,
                            channelID: channel.id,
                            channelName: channel.name,
                            region: channel.region
                        )
                        return (parsed, false)
                    } catch {
                        return ([], true)
                    }
                }
            }

            var merged: [GoBroadcastEntry] = []
            var failed = 0
            for await result in group {
                if result.failed {
                    failed += 1
                } else {
                    merged.append(contentsOf: result.entries)
                }
            }
            merged.sort {
                ($0.publishedAt ?? .distantPast) > ($1.publishedAt ?? .distantPast)
            }
            return (merged, failed)
        }
    }

    /// Parses a YouTube Atom XML feed into structured broadcast entries.
    public static func parseYouTubeAtomFeed(
        data: Data,
        channelID: String,
        channelName: String,
        region: String
    ) -> [GoBroadcastEntry] {
        let delegate = YouTubeAtomParserDelegate(
            channelID: channelID,
            channelName: channelName,
            region: region
        )
        let parser = XMLParser(data: data)
        parser.delegate = delegate
        parser.parse()
        return delegate.entries
    }

    /// Resolves an OGS game URL/ID or direct `.sgf` URL into a downloadable SGF URL.
    public static func resolveSGFEndpoint(from rawInput: String) -> (url: URL, ogsGameID: String?)? {
        let trimmed = rawInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        // Pure numeric OGS game ID
        if trimmed.range(of: #"^\d{4,12}$"#, options: .regularExpression) != nil,
           let url = URL(string: "https://online-go.com/api/v1/games/\(trimmed)/sgf") {
            return (url, trimmed)
        }

        // OGS web or API URL: https://online-go.com/game/123456 or /api/v1/games/123456
        if let matchRange = trimmed.range(
            of: #"online-go\.com/(?:game|api/v1/games)/(\d+)"#,
            options: .regularExpression
        ) {
            let matched = String(trimmed[matchRange])
            if let digitsRange = matched.range(of: #"\d+$"#, options: .regularExpression) {
                let gameID = String(matched[digitsRange])
                if let url = URL(string: "https://online-go.com/api/v1/games/\(gameID)/sgf") {
                    return (url, gameID)
                }
            }
        }

        // Direct HTTP(S) SGF link
        if let url = URL(string: trimmed),
           let scheme = url.scheme?.lowercased(),
           (scheme == "http" || scheme == "https"),
           url.pathExtension.lowercased() == "sgf" || trimmed.lowercased().contains("/sgf") {
            return (url, nil)
        }

        return nil
    }

    /// Downloads raw SGF text from a public OGS game or direct `.sgf` URL without authentication.
    public static func fetchRemoteSGF(from rawInput: String) async throws -> (sgf: String, ogsGameID: String?) {
        guard let resolved = resolveSGFEndpoint(from: rawInput) else {
            throw LiveBroadcastError.invalidURL
        }
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 10
        let session = URLSession(configuration: config)

        var request = URLRequest(url: resolved.url)
        request.setValue("MacGo/1.0", forHTTPHeaderField: "User-Agent")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw LiveBroadcastError.networkFailure(error.localizedDescription)
        }

        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw LiveBroadcastError.networkFailure("HTTP \(http.statusCode)")
        }

        guard let text = String(data: data, encoding: .utf8),
              text.contains(";") else {
            throw LiveBroadcastError.emptySGF
        }
        return (text, resolved.ogsGameID)
    }

    /// Extracts a YouTube video ID from standard watch, share, live, or embed URLs.
    public static func youTubeVideoID(from url: URL) -> String? {
        guard let host = url.host?.lowercased() else { return nil }
        if host.contains("youtu.be") {
            let id = url.pathComponents.dropFirst().first
            return id?.isEmpty == false ? id : nil
        }
        guard host.contains("youtube.com") || host.contains("youtube-nocookie.com") else {
            return nil
        }
        if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
           let v = components.queryItems?.first(where: { $0.name == "v" })?.value,
           !v.isEmpty {
            return v
        }
        let parts = url.pathComponents.filter { $0 != "/" }
        if parts.count >= 2 && (parts[0] == "live" || parts[0] == "embed" || parts[0] == "shorts") {
            return parts[1].isEmpty ? nil : parts[1]
        }
        return nil
    }

    /// Resolves a stream or video URL into a reliable in-app WKWebView playback URL.
    /// Uses direct watch URLs (`www.youtube.com` / `m.youtube.com`) because YouTube `/embed/` blocks many streams with Error 152-4 in native WebViews.
    public static func embedPlaybackURL(for url: URL, mobile: Bool = false) -> URL {
        if let videoID = youTubeVideoID(from: url) {
            let host = mobile ? "m.youtube.com" : "www.youtube.com"
            if let watchURL = URL(string: "https://\(host)/watch?v=\(videoID)") {
                return watchURL
            }
        }
        return url
    }
}

private final class YouTubeAtomParserDelegate: NSObject, XMLParserDelegate {
    let channelID: String
    let channelName: String
    let region: String
    var entries: [GoBroadcastEntry] = []

    private var insideEntry = false
    private var currentElement = ""
    private var currentVideoID = ""
    private var currentTitle = ""
    private var currentLink: URL?
    private var currentThumbnail: URL?
    private var currentPublished = ""

    private let isoFractionalFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    private let isoFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    init(channelID: String, channelName: String, region: String) {
        self.channelID = channelID
        self.channelName = channelName
        self.region = region
    }

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:]
    ) {
        currentElement = elementName
        if elementName == "entry" {
            insideEntry = true
            currentVideoID = ""
            currentTitle = ""
            currentLink = nil
            currentThumbnail = nil
            currentPublished = ""
        } else if insideEntry {
            if elementName == "link",
               attributeDict["rel"] == "alternate",
               let href = attributeDict["href"],
               let url = URL(string: href) {
                currentLink = url
            } else if (elementName == "media:thumbnail" || elementName == "thumbnail"),
                      let thumbStr = attributeDict["url"],
                      let thumbURL = URL(string: thumbStr) {
                currentThumbnail = thumbURL
            }
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        guard insideEntry else { return }
        switch currentElement {
        case "yt:videoId", "videoId":
            currentVideoID += string
        case "title":
            currentTitle += string
        case "published":
            currentPublished += string
        default:
            break
        }
    }

    func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?
    ) {
        if elementName == "entry", insideEntry {
            insideEntry = false
            let cleanTitle = currentTitle.trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanID = currentVideoID.trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanPub = currentPublished.trimmingCharacters(in: .whitespacesAndNewlines)
            let date = isoFractionalFormatter.date(from: cleanPub) ?? isoFormatter.date(from: cleanPub)
            let fallbackURL = cleanID.isEmpty ? nil : URL(string: "https://www.youtube.com/watch?v=\(cleanID)")
            if let link = currentLink ?? fallbackURL, !cleanTitle.isEmpty {
                let entryID = "\(channelID)-\(cleanID.isEmpty ? cleanTitle : cleanID)"
                entries.append(
                    GoBroadcastEntry(
                        id: entryID,
                        channelID: channelID,
                        channelName: channelName,
                        region: region,
                        title: cleanTitle,
                        videoURL: link,
                        thumbnailURL: currentThumbnail,
                        publishedAt: date
                    )
                )
            }
        }
        currentElement = ""
    }
}
