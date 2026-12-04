import GoCore
import SwiftUI
import WebKit

private struct BroadcastPlaybackTarget: Identifiable, Equatable {
    let id: String
    let title: String
    let sourceLabel: String
    let originalURL: URL
    let playbackURL: URL

    init(entry: GoBroadcastEntry, mobile: Bool = false) {
        self.id = "entry-\(entry.id)"
        self.title = entry.title
        self.sourceLabel = entry.channelName
        self.originalURL = entry.videoURL
        self.playbackURL = LiveBroadcastService.embedPlaybackURL(for: entry.videoURL, mobile: mobile)
    }
}

struct LiveBroadcastSheet: View {
    @Environment(\.dismiss) private var dismiss
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif
    @Bindable var viewModel: GameViewModel

    @State private var selectedChannelFilter: String = "中文解说"
    @State private var remoteSGFInput: String = ""
    @State private var isLoadingRemoteSGF: Bool = false

    @State private var activeTarget: BroadcastPlaybackTarget?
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
        if selectedChannelFilter == "全部" {
            return viewModel.broadcastEntries
        }
        if selectedChannelFilter == "中文解说" {
            return viewModel.broadcastEntries.filter { $0.region == "中文" }
        }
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
            } else if viewModel.isLoadingBroadcasts {
                loadingVideoPlaceholder
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    rssFeedSection
                    remoteSGFImportSection
                }
                .padding(.vertical, 2)
            }
            #if os(macOS)
            .frame(minHeight: 190, maxHeight: 240)
            #endif

            HStack {
                Text("打开即播：中文围棋解说（笑说围棋 / 佳泓 / 围棋学堂）及日韩官方赛事")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer()
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
        }
        .padding(isCompactWidth ? 14 : 20)
        #if os(macOS)
        .frame(width: 880)
        #endif
        .task {
            if viewModel.broadcastEntries.isEmpty {
                await viewModel.refreshBroadcastFeeds()
            }
            if activeTarget == nil, let initial = preferredInitialEntry(from: viewModel.broadcastEntries) {
                selectEntry(initial)
            }
        }
    }

    private var headerBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("围棋直播与官方视频解说")
                    .font(.title3.bold())
                Text("免登录应用内直看 · 自动播放最新赛事直播与职业棋手讲棋视频")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            Button {
                Task {
                    await viewModel.refreshBroadcastFeeds()
                    if activeTarget == nil, let initial = preferredInitialEntry(from: viewModel.broadcastEntries) {
                        selectEntry(initial)
                    }
                }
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

    private var loadingVideoPlaceholder: some View {
        VStack(spacing: 10) {
            ProgressView()
            Text("正在加载最新围棋直播与官方解说视频...")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: isCompactWidth ? 220 : 380)
        .background(Color.black.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
    }

    @ViewBuilder
    private func embeddedPlayerSection(for target: BroadcastPlaybackTarget) -> some View {
        let playerHeight: CGFloat = {
            #if os(macOS)
            return 410
            #else
            return isCompactWidth ? 240 : 350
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

                Button {
                    webErrorText = nil
                    reloadToken += 1
                } label: {
                    Label("重新加载", systemImage: "arrow.clockwise")
                        .font(.caption2)
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
            }

            if let webErrorText {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                    Text(webErrorText)
                        .font(.caption2)
                        .foregroundStyle(.orange)
                    Spacer()
                }
            }

            EmbeddedBroadcastWebView(
                url: target.playbackURL,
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

    private var rssFeedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("切换直播与解说视频")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Spacer()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    filterChip("中文解说")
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

            if filteredEntries.isEmpty && !viewModel.isLoadingBroadcasts {
                Text("暂未获取到视频更新，请检查网络后点击右上角「刷新」。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 12)
            } else {
                VStack(spacing: 6) {
                    ForEach(filteredEntries.prefix(24)) { entry in
                        let isPlaying = activeTarget?.id == "entry-\(entry.id)"
                        Button {
                            selectEntry(entry)
                        } label: {
                            HStack(spacing: 10) {
                                VStack(alignment: .leading, spacing: 3) {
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
                                Image(systemName: isPlaying ? "speaker.wave.2.fill" : "play.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(isPlaying ? Color.accentColor : .red.opacity(0.85))
                            }
                            .padding(9)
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

    private var remoteSGFImportSection: some View {
        HStack(spacing: 8) {
            Label("OGS / SGF 直导", systemImage: "link.badge.plus")
                .font(.caption2.bold())
                .foregroundStyle(Color.accentColor)
                .fixedSize(horizontal: true, vertical: false)

            TextField("粘贴 online-go.com/game/数字 或 .sgf 链接", text: $remoteSGFInput)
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
        .padding(10)
        .background(Color.accentColor.opacity(0.07), in: RoundedRectangle(cornerRadius: 10))
    }

    private func preferredInitialEntry(from entries: [GoBroadcastEntry]) -> GoBroadcastEntry? {
        let chineseEntries = entries.filter { $0.region == "中文" }
        let pool = chineseEntries.isEmpty ? entries : chineseEntries
        return pool.first { entry in
            let lower = entry.title.lowercased()
            return lower.contains("live") || entry.title.contains("生中계") || entry.title.contains("ライブ") || entry.title.contains("直播")
        } ?? pool.first
    }

    private func selectEntry(_ entry: GoBroadcastEntry) {
        webErrorText = nil
        activeTarget = BroadcastPlaybackTarget(entry: entry, mobile: isCompactWidth)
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

    fileprivate static let desktopSafariUserAgent =
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.2 Safari/605.1.15"
    fileprivate static let mobileSafariUserAgent =
        "Mozilla/5.0 (iPhone; CPU iPhone OS 18_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.2 Mobile/15E148 Safari/604.1"

    @MainActor
    func makeCoordinator() -> Coordinator {
        Coordinator(isLoading: $isLoading, errorText: $errorText)
    }

    @MainActor
    fileprivate static func makeConfiguration() -> WKWebViewConfiguration {
        let config = WKWebViewConfiguration()
        #if os(iOS)
        config.allowsInlineMediaPlayback = true
        #endif
        config.mediaTypesRequiringUserActionForPlayback = []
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
        webView.load(URLRequest(url: url))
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
                errorText = "无法连接视频：\(error.localizedDescription)"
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
