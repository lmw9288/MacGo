import GoCore
import SwiftUI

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
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("围棋直播与官方解说")
                        .font(.title3.bold())
                    Text("免登录 · 免授权 · 实时聚合棋院官方解说、直播间入口与 OGS 公开棋谱直导")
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

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    remoteSGFImportSection
                    portalChannelsSection
                    rssFeedSection
                }
                .padding(.vertical, 2)
            }
            #if os(macOS)
            .frame(minHeight: 360, maxHeight: 460)
            #endif

            HStack {
                Spacer()
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
        }
        .padding(isCompactWidth ? 14 : 20)
        #if os(macOS)
        .frame(width: 600)
        #endif
        .task {
            if viewModel.broadcastEntries.isEmpty {
                await viewModel.refreshBroadcastFeeds()
            }
        }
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
            Text("国内 / 国际公开直播间直达")
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: isCompactWidth ? 2 : 4),
                spacing: 8
            ) {
                ForEach(LiveBroadcastService.livePortalChannels) { channel in
                    Button {
                        openURL(channel.webURL)
                    } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            HStack {
                                Text(channel.name)
                                    .font(.caption.bold())
                                    .lineLimit(1)
                                Spacer(minLength: 2)
                                Image(systemName: "arrow.up.right.square")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Text(channel.subtitle)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        .padding(9)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var rssFeedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("官方频道最新直播与解说（YouTube 公开 RSS）")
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
                        Button {
                            openURL(entry.videoURL)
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
                                    }

                                    Text(entry.title)
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(.primary)
                                        .multilineTextAlignment(.leading)
                                        .lineLimit(2)
                                }
                                Spacer(minLength: 4)
                                Image(systemName: "play.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(.red.opacity(0.85))
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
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
