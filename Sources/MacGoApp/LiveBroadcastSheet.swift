import GoCore
import SwiftUI
import WebKit

private struct BroadcastPlaybackTarget: Identifiable, Equatable {
    let id: String
    let title: String
    let sourceLabel: String
    let originalURL: URL
    let embedURL: URL

    var isVideoEmbed: Bool {
        embedURL != originalURL
    }

    init(channel: GoBroadcastChannel, mobile: Bool = false) {
        self.id = "channel-\(channel.id)"
        self.title = channel.subtitle
        self.sourceLabel = channel.name
        self.originalURL = channel.webURL
        self.embedURL = LiveBroadcastService.embedPlaybackURL(for: channel.webURL, mobile: mobile)
    }

    init(entry: GoBroadcastEntry, mobile: Bool = false) {
        self.id = "entry-\(entry.id)"
        self.title = entry.title
        self.sourceLabel = entry.channelName
        self.originalURL = entry.videoURL
        self.embedURL = LiveBroadcastService.embedPlaybackURL(for: entry.videoURL, mobile: mobile)
    }
}

struct LiveBroadcastSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif
    @Bindable var viewModel: GameViewModel

    @State private var selectedChannelFilter: String = "全部"
    @State private var remoteSGFInput: String = ""
    @State private var isLoadingRemoteSGF: Bool = false

    @State private var activeTarget: BroadcastPlaybackTarget?
    @State private var preferOriginalPage: Bool = false
    @State private var isWebLoading: Bool = false
    @State private var webErrorText: String?
    @State private var reloadToken: Int = 0

    private var isCompactWidth: Bool {
        #if os(iOS)
        horizontalSizeClass == .compact
        #else
        false
        #endif
    }

    private var filteredEntries: [GoBroadcastEntry] {
        guard selectedChannelFilter != "全部" else { return viewModel.broadcastEntries }
        return viewModel.broadcastEntries.filter { $0.channelName == selectedChannelFilter }
    }

    private static let relativeFormatter: RelativeDateTimeFormatter = {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .short
        return f
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            headerBar

            if let target = activeTarget {
                embeddedPlayerSection(for: target)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    remoteSGFImportSection
                    portalChannelsSection
                    rssFeedSection
                }
                .padding(.vertical, 2)
            }
            #if os(macOS)
            .frame(minHeight: activeTarget == nil ? 360 : 210, maxHeight: activeTarget == nil ? 460 : 260)
            #endif

            HStack {
                if activeTarget == nil {
                    Text("点击任意直播间或官方解说即可在应用内直接观看")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
        }
        .padding(isCompactWidth ? 14 : 20)
        #if os(macOS)
        .frame(width: activeTarget == nil ? 620 : 880)
        .animation(.easeInOut(duration: 0.2), value: activeTarget?.id)
        #endif
        .task {
            if viewModel.broadcastEntries.isEmpty {
                await viewModel.refreshBroadcastFeeds()
            }
        }
    }

    private var headerBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("围棋直播与官方解说")
                    .font(.title3.bold())
                Text("应用内直看 · 免登录 · 实时聚合官方解说、直播间与 OGS 公开棋谱直导")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            Button {
                Task { await viewModel.refreshBroadcastFeeds() }
            } label: {
                if viewModel.isLoadingBroadcasts {
                    ProgressView()
                        .controlSize(.small)
                } else {
                    Label("刷新", systemImage: "arrow.clockwise")
                        .lineLimit(1)
                }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(viewModel.isLoadingBroadcasts)
        }
    }

    @ViewBuilder
    private func embeddedPlayerSection(for target: BroadcastPlaybackTarget) -> some View {
        let currentURL = target.embedURL
        let playerHeight: CGFloat = {
            #if os(macOS)
            return 420
            #else
            return isCompactWidth ? 260 : 360
            #endif
        }()

        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text(target.sourceLabel)
                    .font(.caption2.bold())
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Color.red.opacity(0.16), in: Capsule())
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: true, vertical: false)

                Text(target.title)
                    .font(.caption.bold())
                    .lineLimit(1)

                if isWebLoading {
                    ProgressView()
                        .controlSize(.small)
                }

                Spacer(minLength: 6)

                if target.isVideoEmbed {
                    Button {
                        preferOriginalPage.toggle()
                        webErrorText = nil
                    } label: {
                        Text(preferOriginalPage ? "纯净播放" : "原网页")
                            .font(.caption2.weight(.medium))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                    .help("若部分频道限制嵌入播放，可切换到原网页模式在应用内继续观看")
                }

                Button {
                    webErrorText = nil
                    reloadToken += 1
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
                .help("重新加载")

                Button {
                    openURL(target.originalURL)
                } label: {
                    Image(systemName: "safari")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
                .help("在系统浏览器中打开")

                Button {
                    activeTarget = nil
                    webErrorText = nil
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help("收起播放器")
            }

            if let webErrorText {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                    Text(webErrorText)
                        .font(.caption2)
                        .foregroundStyle(.orange)
                    Spacer()
                    if target.isVideoEmbed && !preferOriginalPage {
                        Button("切到原网页") {
                            preferOriginalPage = true
                            self.webErrorText = nil
                        }
                        .font(.caption2.bold())
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                    }
                }
            }

            EmbeddedBroadcastWebView(
                url: currentURL,
                reloadToken: reloadToken,
                isLoading: $isWebLoading,
                errorText: $webErrorText
            )
            .frame(maxWidth: .infinity)
            .frame(height: playerHeight)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.primary.opacity(0.12), lineWidth: 1)
            )
        }
        .padding(10)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 12))
    }

    private var remoteSGFImportSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("OGS 公开对局 / 远程 SGF 链接直导", systemImage: "link.badge.plus")
                .font(.caption.bold())
                .foregroundStyle(Color.accentColor)

            Text("粘贴 online-go.com/game/数字、纯对局 ID 或公开 .sgf 链接，无需登录即可直接拉取棋谱到 MacGo 棋盘分析。")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                TextField("如 https://online-go.com/game/123456", text: $remoteSGFInput)
                    .textFieldStyle(.roundedBorder)
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .keyboardType(.URL)
                    #endif

                Button {
                    let target = remoteSGFInput
                    isLoadingRemoteSGF = true
                    Task {
                        let ok = await viewModel.loadRemoteSGF(from: target)
                        isLoadingRemoteSGF = false
                        if ok {
                            dismiss()
                        }
                    }
                } label: {
                    if isLoadingRemoteSGF {
                        ProgressView()
                            .controlSize(.small)
                    } else {
                        Text("载入棋盘")
                            .lineLimit(1)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
                .disabled(remoteSGFInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoadingRemoteSGF)
            }
        }
        .padding(12)
        .background(Color.accentColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }

    private var portalChannelsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("国内 / 国际公开直播间（点击在应用内打开）")
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompactWidth ? 2 : 4),
                spacing: 8
            ) {
                ForEach(LiveBroadcastService.livePortalChannels) { channel in
                    let target = BroadcastPlaybackTarget(channel: channel, mobile: isCompactWidth)
                    let isPlaying = activeTarget?.id == target.id
                    Button {
                        selectTarget(target)
                    } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            HStack {
                                Text(channel.name)
                                    .font(.caption.bold())
                                    .lineLimit(1)
                                Spacer(minLength: 2)
                                Image(systemName: isPlaying ? "dot.radiowaves.left.and.right" : "play.tv")
                                    .font(.caption2)
                                    .foregroundStyle(isPlaying ? Color.red : .secondary)
                            }
                            Text(channel.subtitle)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        .padding(9)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            (isPlaying ? Color.accentColor.opacity(0.14) : Color.primary.opacity(0.045)),
                            in: RoundedRectangle(cornerRadius: 10)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(isPlaying ? Color.accentColor.opacity(0.6) : Color.clear, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var rssFeedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("官方频道最新直播与解说（点击直接在应用内播放）")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Spacer()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    filterChip("全部")
                    ForEach(LiveBroadcastService.officialRSSChannels) { ch in
                        filterChip(ch.name)
                    }
                }
            }

            if let err = viewModel.broadcastErrorMessage {
                Text(err)
                    .font(.caption2)
                    .foregroundStyle(.orange)
            }

            if viewModel.isLoadingBroadcasts && filteredEntries.isEmpty {
                HStack(spacing: 8) {
                    ProgressView()
                        .controlSize(.small)
                    Text("正在拉取日本棋院 / Baduk TV / AGA 等官方频道更新...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 16)
            } else if filteredEntries.isEmpty {
                Text("暂无可显示的 RSS 条目，可点击右上角「刷新」或直接点击上方官方直播间入口。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 12)
            } else {
                VStack(spacing: 8) {
                    ForEach(filteredEntries.prefix(24)) { entry in
                        let target = BroadcastPlaybackTarget(entry: entry, mobile: isCompactWidth)
                        let isPlaying = activeTarget?.id == target.id
                        Button {
                            selectTarget(target)
                        } label: {
                            HStack(spacing: 10) {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 6) {
                                        Text(entry.channelName)
                                            .font(.caption2.bold())
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.red.opacity(0.14), in: Capsule())
                                            .foregroundStyle(.red)
                                            .fixedSize(horizontal: true, vertical: false)

                                        if let pub = entry.publishedAt {
                                            Text(Self.relativeFormatter.localizedString(for: pub, relativeTo: Date()))
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }

                                        if isPlaying {
                                            Text("正在播放")
                                                .font(.caption2.bold())
                                                .foregroundStyle(Color.accentColor)
                                        }
                                    }

                                    Text(entry.title)
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(.primary)
                                        .multilineTextAlignment(.leading)
                                        .lineLimit(2)
                                }
                                Spacer(minLength: 4)
                                Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(isPlaying ? Color.accentColor : .red.opacity(0.85))
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                (isPlaying ? Color.accentColor.opacity(0.12) : Color.primary.opacity(0.04)),
                                in: RoundedRectangle(cornerRadius: 10)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(isPlaying ? Color.accentColor.opacity(0.55) : Color.clear, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func selectTarget(_ target: BroadcastPlaybackTarget) {
        preferOriginalPage = false
        webErrorText = nil
        activeTarget = target
        reloadToken += 1
    }

    private func filterChip(_ title: String) -> some View {
        let isSelected = selectedChannelFilter == title
        return Button(title) {
            selectedChannelFilter = title
        }
        .font(.caption2.weight(.semibold))
        .lineLimit(1)
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(isSelected ? Color.accentColor.opacity(0.18) : Color.primary.opacity(0.06), in: Capsule())
        .foregroundStyle(isSelected ? Color.accentColor : .secondary)
        .buttonStyle(.plain)
    }
}

private struct EmbeddedBroadcastWebView {
    let url: URL
    let reloadToken: Int
    @Binding var isLoading: Bool
    @Binding var errorText: String?

    @MainActor
    func makeCoordinator() -> Coordinator {
        Coordinator(isLoading: $isLoading, errorText: $errorText)
    }

    fileprivate static let desktopSafariUserAgent =
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.2 Safari/605.1.15"
    fileprivate static let mobileSafariUserAgent =
        "Mozilla/5.0 (iPhone; CPU iPhone OS 18_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.2 Mobile/15E148 Safari/604.1"

    @MainActor
    fileprivate static func makeConfiguration() -> WKWebViewConfiguration {
        let config = WKWebViewConfiguration()
        #if os(iOS)
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        #endif
        config.allowsAirPlayForMediaPlayback = true
        return config
    }

    @MainActor
    fileprivate static func loadIfNeeded(_ webView: WKWebView, coordinator: Coordinator, url: URL, reloadToken: Int) {
        if coordinator.lastLoadedURL == url && coordinator.lastReloadToken == reloadToken {
            return
        }
        coordinator.lastLoadedURL = url
        coordinator.lastReloadToken = reloadToken
        var request = URLRequest(url: url)
        request.setValue("https://www.youtube.com/", forHTTPHeaderField: "Referer")
        webView.load(request)
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        @Binding var isLoading: Bool
        @Binding var errorText: String?
        var lastLoadedURL: URL?
        var lastReloadToken: Int = -1

        init(isLoading: Binding<Bool>, errorText: Binding<String?>) {
            _isLoading = isLoading
            _errorText = errorText
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            isLoading = true
            errorText = nil
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            isLoading = false
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            isLoading = false
            let nsError = error as NSError
            if nsError.code != NSURLErrorCancelled {
                errorText = "加载失败：\(error.localizedDescription)"
            }
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            isLoading = false
            let nsError = error as NSError
            if nsError.code != NSURLErrorCancelled {
                errorText = "无法连接页面：\(error.localizedDescription)"
            }
        }

        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
                webView.load(URLRequest(url: url))
            }
            return nil
        }
    }
}

#if os(macOS)
extension EmbeddedBroadcastWebView: NSViewRepresentable {
    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero, configuration: Self.makeConfiguration())
        webView.customUserAgent = Self.desktopSafariUserAgent
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        Self.loadIfNeeded(webView, coordinator: context.coordinator, url: url, reloadToken: reloadToken)
        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {
        Self.loadIfNeeded(nsView, coordinator: context.coordinator, url: url, reloadToken: reloadToken)
    }
}
#else
extension EmbeddedBroadcastWebView: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero, configuration: Self.makeConfiguration())
        webView.customUserAgent = Self.mobileSafariUserAgent
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        Self.loadIfNeeded(webView, coordinator: context.coordinator, url: url, reloadToken: reloadToken)
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        Self.loadIfNeeded(uiView, coordinator: context.coordinator, url: url, reloadToken: reloadToken)
    }
}
#endif
