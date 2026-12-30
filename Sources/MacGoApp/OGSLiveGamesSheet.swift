import GoCore
import SwiftUI

struct OGSLiveGamesSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: GameViewModel

    @State private var selectedSize: BoardSize? = .standard
    @State private var allGames: [OGSLiveGameSummary] = OGSLiveGamesService.cachedLiveGames()
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?

    private var games: [OGSLiveGameSummary] {
        guard let selectedSize else { return allGames }
        return allGames.filter { $0.boardSize == selectedSize }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 8, height: 8)
                        Text("OGS 实时对局直播")
                            .font(.title3.bold())
                    }
                    Text("免登录 · 原生棋盘实时同步 · 按棋力降序")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    Task { await reload() }
                } label: {
                    if isLoading {
                        ProgressView()
                            .controlSize(.small)
                    } else {
                        Label("刷新", systemImage: "arrow.clockwise")
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .disabled(isLoading)
            }

            Picker("棋盘规格", selection: $selectedSize) {
                Text("全部").tag(BoardSize?.none)
                ForEach(BoardSize.allCases) { size in
                    Text(size.displayName).tag(BoardSize?.some(size))
                }
            }
            .pickerStyle(.segmented)

            if let errorMessage {
                VStack(spacing: 8) {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .multilineTextAlignment(.center)
                    Button("重试") {
                        Task { await reload() }
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            } else if isLoading && games.isEmpty {
                VStack(spacing: 10) {
                    ProgressView()
                    Text("正在连接 online-go.com 获取进行中的对局…")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 220)
            } else if games.isEmpty {
                VStack(spacing: 8) {
                    Text("当前筛选下暂无进行中的公开对局")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Button("刷新列表") {
                        Task { await reload() }
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
                .frame(maxWidth: .infinity, minHeight: 220)
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(games) { game in
                            gameRow(game)
                        }
                    }
                    .padding(.vertical, 2)
                }
                #if os(macOS)
                .frame(minHeight: 340, maxHeight: 440)
                #endif
            }

            HStack {
                Text("点击任意对局即可进入原生棋盘实时观战")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
        }
        .padding(18)
        #if os(macOS)
        .frame(width: 560)
        #endif
        .task {
            await reload()
        }
    }

    private func gameRow(_ game: OGSLiveGameSummary) -> some View {
        let isWatching = viewModel.activeLiveGameID == game.id
        return Button {
            Task {
                await viewModel.watchOGSLiveGame(game)
                dismiss()
            }
        } label: {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("\(game.boardSize.rawValue)×\(game.boardSize.rawValue)")
                            .font(.caption2.bold())
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.green.opacity(0.15), in: Capsule())
                            .foregroundStyle(.green)

                        Text("\(game.moveCount) 手")
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.secondary)

                        if game.isPaused {
                            Text("暂停中")
                                .font(.caption2)
                                .foregroundStyle(.orange)
                        }

                        if isWatching {
                            Text("观战中")
                                .font(.caption2.bold())
                                .padding(.horizontal, 6)
                                .padding(.vertical, 1)
                                .background(Color.accentColor.opacity(0.16), in: Capsule())
                                .foregroundStyle(Color.accentColor)
                        }
                    }

                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color.black)
                            .frame(width: 9, height: 9)
                        Text(game.blackName)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                        Text(game.blackRankText)
                            .font(.caption2.bold())
                            .foregroundStyle(.secondary)

                        Text("vs")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)

                        Circle()
                            .fill(Color.white)
                            .overlay(Circle().stroke(Color.primary.opacity(0.3), lineWidth: 0.7))
                            .frame(width: 9, height: 9)
                        Text(game.whiteName)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                        Text(game.whiteRankText)
                            .font(.caption2.bold())
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer(minLength: 6)

                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                (isWatching ? Color.accentColor.opacity(0.08) : Color.primary.opacity(0.04)),
                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(isWatching ? Color.accentColor.opacity(0.45) : Color.primary.opacity(0.06), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func reload() async {
        isLoading = true
        errorMessage = nil
        do {
            let fetched = try await OGSLiveGamesService.fetchLiveGames(boardSize: nil, limit: 60)
            allGames = fetched
        } catch {
            if allGames.isEmpty {
                errorMessage = error.localizedDescription
            }
        }
        isLoading = false
    }
}
