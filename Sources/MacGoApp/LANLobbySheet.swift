import GoCore
import SwiftUI

struct LANLobbySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: GameViewModel

    @State private var manualHostIP: String = ""
    @State private var manualPortText: String = ""
    @State private var copiedAddressBadge: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("内网双人联机（Mac · iPad · iPhone）")
                        .font(.title3.bold())
                    Text("同一 Wi-Fi / 局域网下自动发现，或输入内网 IP 与端口直连")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    statusBannerBox
                    localDeviceBox

                    if viewModel.lanManager.state.isConnected {
                        connectedBox
                    } else {
                        hostRoomBox
                        joinRoomBox
                    }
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
        .padding(20)
        #if os(macOS)
        .frame(width: 540)
        #endif
        .onAppear {
            viewModel.lanManager.refreshLocalIPs()
            if !viewModel.lanManager.state.isConnected {
                viewModel.lanManager.startBrowsing()
            }
        }
    }

    private var statusBannerBox: some View {
        let (title, tint): (String, Color) = {
            switch viewModel.lanManager.state {
            case .idle:
                return ("未联机（可作为房主建房，或加入局域网内设备）", .secondary)
            case .hosting(let port):
                return ("等待加入中 · 监听端口 \(port)", .blue)
            case .connecting(let target):
                return ("正在连接：\(target)...", .orange)
            case .connected(let peer):
                return ("已联机：\(peer)（我方执\(viewModel.lanLocalColor.displayName)）", .green)
            case .failed(let msg):
                return (msg, .red)
            }
        }()

        return HStack(spacing: 8) {
            Circle()
                .fill(tint)
                .frame(width: 9, height: 9)
            Text(title)
                .font(.caption.bold())
                .foregroundStyle(tint == .secondary ? .primary : tint)
            Spacer()
        }
        .padding(10)
        .background(tint.opacity(0.10), in: RoundedRectangle(cornerRadius: 8))
    }

    private var localDeviceBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("本机识别名与局域网 IP")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                TextField("本机名称", text: $viewModel.lanManager.localDeviceName)
                    .textFieldStyle(.roundedBorder)

                Button {
                    viewModel.lanManager.refreshLocalIPs()
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.bordered)
                .help("刷新本机内网 IP")
            }

            if viewModel.lanManager.localIPAddresses.isEmpty {
                Text("未检测到局域网 IPv4（请确认 Mac 与 iPhone 连接同一 Wi-Fi / 局域网）")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                HStack(spacing: 8) {
                    Text("本机内网 IP：\(viewModel.lanManager.localIPAddresses.joined(separator: " / "))")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer()
                    if let primaryIP = viewModel.lanManager.localIPAddresses.first {
                        let copyValue: String = {
                            if case .hosting(let port) = viewModel.lanManager.state {
                                return "\(primaryIP):\(port)"
                            }
                            return primaryIP
                        }()
                        Button(copiedAddressBadge ? "已复制" : "复制地址") {
                            #if os(macOS)
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(copyValue, forType: .string)
                            #else
                            UIPasteboard.general.string = copyValue
                            #endif
                            copiedAddressBadge = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                copiedAddressBadge = false
                            }
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                    }
                }
            }
        }
        .padding(12)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 10))
    }

    private var connectedBox: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("正在与「\(viewModel.lanManager.peerName)」内网对战中")
                .font(.headline)

            if viewModel.lanManager.role == .host {
                Picker("棋盘路数", selection: $viewModel.lanHostPreferredBoardSize) {
                    ForEach(BoardSize.allCases) { size in
                        Text(size.displayName).tag(size)
                    }
                }
                .pickerStyle(.segmented)

                Picker("房主执棋", selection: $viewModel.lanHostColorChoice) {
                    Text("黑棋先手").tag(ColorSelectionOption.black)
                    Text("白棋后手").tag(ColorSelectionOption.white)
                    Text("随机执手").tag(ColorSelectionOption.random)
                }
                .pickerStyle(.segmented)

                if viewModel.lanHostColorChoice == .random {
                    Text("按此设置开局时，将随机分配双方黑白先手")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 10) {
                if viewModel.lanManager.role == .host {
                    Button("按此设置重新开局") {
                        viewModel.startLANMatchAsHost()
                    }
                    .buttonStyle(.borderedProminent)
                }
                Button("断开联机", role: .destructive) {
                    viewModel.disconnectLANMatch()
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(12)
        .background(Color.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
    }

    private var hostRoomBox: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("方式一：创建房间（等待另一台设备加入）")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            Picker("棋盘路数", selection: $viewModel.lanHostPreferredBoardSize) {
                ForEach(BoardSize.allCases) { size in
                    Text(size.displayName).tag(size)
                }
            }
            .pickerStyle(.segmented)

            Picker("房主执棋", selection: $viewModel.lanHostColorChoice) {
                Text("黑棋先手").tag(ColorSelectionOption.black)
                Text("白棋后手").tag(ColorSelectionOption.white)
                Text("随机执手").tag(ColorSelectionOption.random)
            }
            .pickerStyle(.segmented)

            if viewModel.lanHostColorChoice == .random {
                Text("双方连接成功开局时，将随机分配双方黑白先手")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            HStack {
                if case .hosting(let port) = viewModel.lanManager.state {
                    let ipDisplay = viewModel.lanManager.localIPAddresses.first ?? "本机IP"
                    Text("房间已开启：\(ipDisplay):\(port)")
                        .font(.caption.monospaced().bold())
                        .foregroundStyle(Color.accentColor)
                    Spacer()
                    Button("停止建房") {
                        viewModel.lanManager.disconnect(notify: false)
                    }
                    .buttonStyle(.bordered)
                } else {
                    Button {
                        viewModel.lanManager.startHosting()
                    } label: {
                        Label("创建内网房间", systemImage: "antenna.radiowaves.left.and.right")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding(12)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 10))
    }

    private var joinRoomBox: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("方式二：加入同局域网房间")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Button("重新扫描") {
                    viewModel.lanManager.startBrowsing()
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
            }

            if viewModel.lanManager.discoveredRooms.isEmpty {
                Text("暂未扫描到已建房的 Mac/iPhone（请先在另一端点击「创建内网房间」，或直接输入对方内网 IP 与端口）")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.lanManager.discoveredRooms) { room in
                    HStack {
                        Image(systemName: "desktopcomputer.and.iphone")
                            .foregroundStyle(Color.accentColor)
                        Text(room.name)
                            .font(.subheadline.weight(.medium))
                        Spacer()
                        Button("加入对局") {
                            viewModel.lanManager.connect(to: room)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                    }
                    .padding(8)
                    .background(Color.accentColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                }
            }

            Divider()

            Text("IP 直连兜底（输入对方显示的 IP 和端口）：")
                .font(.caption2)
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                TextField("对方 IP (或 IP:端口)", text: $manualHostIP)
                    .textFieldStyle(.roundedBorder)
                    #if os(iOS)
                    .keyboardType(.numbersAndPunctuation)
                    #endif
                    .onChange(of: manualHostIP) { _, newValue in
                        let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                        let parts = trimmed.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: true)
                        if parts.count == 2, UInt16(parts[1]) != nil {
                            manualHostIP = String(parts[0])
                            manualPortText = String(parts[1])
                        }
                    }
                TextField("端口", text: $manualPortText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 82)
                    #if os(iOS)
                    .keyboardType(.numberPad)
                    #endif
                Button("直连") {
                    if let port = UInt16(manualPortText.trimmingCharacters(in: .whitespacesAndNewlines)) {
                        viewModel.lanManager.connect(hostIP: manualHostIP, port: port)
                    }
                }
                .buttonStyle(.bordered)
                .disabled(manualHostIP.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || UInt16(manualPortText.trimmingCharacters(in: .whitespacesAndNewlines)) == nil)
            }
        }
        .padding(12)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 10))
    }
}
