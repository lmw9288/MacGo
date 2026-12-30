import AppKit
import SwiftUI

final class MacGoAppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

@main
struct MacGoApp: App {
    @NSApplicationDelegateAdaptor(MacGoAppDelegate.self) private var appDelegate
    @State private var viewModel = GameViewModel()

    init() {
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    var body: some Scene {
        WindowGroup("MacGo 围棋") {
            Group {
                if viewModel.isShowingHome {
                    HomeHubView(
                        viewModel: viewModel,
                        onOpenPhotoBoard: { viewModel.showPhotoBoardSheet = true },
                        onImportSGF: { viewModel.importSGF() }
                    )
                } else {
                    HStack(spacing: 0) {
                        VStack(spacing: 10) {
                            GoBoardView(viewModel: viewModel)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)

                            ReplayBarView(viewModel: viewModel)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(nsColor: .windowBackgroundColor))

                        Divider()

                        SidebarView(viewModel: viewModel)
                    }
                }
            }
            .frame(minWidth: 900, minHeight: 660)
            .sheet(isPresented: $viewModel.showNewGameSheet) {
                NewGameSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showSettingsSheet) {
                GTPSettingsSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showHistorySheet) {
                GameHistorySheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showClassicGamesSheet) {
                ClassicGamesSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showPuzzlesSheet) {
                TsumegoPuzzlesSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showOGSTutorialSheet) {
                OGSTutorialSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showPhotoBoardSheet) {
                MacPhotoBoardSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showLANLobbySheet) {
                LANLobbySheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showOGSLiveSheet) {
                OGSLiveGamesSheet(viewModel: viewModel)
            }
            .alert(
                "悔棋请求",
                isPresented: Binding(
                    get: { viewModel.pendingUndoApproval != nil },
                    set: { if !$0 { viewModel.respondToUndoApproval(approved: false) } }
                ),
                presenting: viewModel.pendingUndoApproval
            ) { _ in
                Button("同意") {
                    viewModel.respondToUndoApproval(approved: true)
                }
                Button("拒绝", role: .cancel) {
                    viewModel.respondToUndoApproval(approved: false)
                }
            } message: { prompt in
                Text(prompt.message)
            }
            .alert(
                "悔棋结果",
                isPresented: Binding(
                    get: { viewModel.undoResultNotice != nil },
                    set: { if !$0 { viewModel.undoResultNotice = nil } }
                )
            ) {
                Button("知道了", role: .cancel) {
                    viewModel.undoResultNotice = nil
                }
            } message: {
                Text(viewModel.undoResultNotice ?? "")
            }
            .onKeyPress(.leftArrow) {
                guard !viewModel.isShowingHome else { return .ignored }
                viewModel.stepBackward()
                return .handled
            }
            .onKeyPress(.rightArrow) {
                guard !viewModel.isShowingHome else { return .ignored }
                viewModel.stepForward()
                return .handled
            }
            .onKeyPress(.space) {
                guard !viewModel.isShowingHome, !viewModel.game.history.isEmpty else { return .ignored }
                viewModel.toggleAutoPlay()
                return .handled
            }
        }
        .defaultSize(width: 1040, height: 740)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("返回玄关首页") {
                    viewModel.isShowingHome = true
                }
                .keyboardShortcut("h", modifiers: [.command, .shift])

                Button("新建对局...") {
                    viewModel.showNewGameSheet = true
                }
                .keyboardShortcut("n", modifiers: .command)

                Divider()

                Button("导入 SGF 棋谱...") {
                    viewModel.importSGF()
                }
                .keyboardShortcut("o", modifiers: .command)

                Button("导出 SGF 棋谱...") {
                    viewModel.exportSGF()
                }
                .keyboardShortcut("s", modifiers: .command)

                Divider()

                Button("从剪贴板粘贴 SGF") {
                    viewModel.importSGFFromClipboard()
                }
                .keyboardShortcut("v", modifiers: [.command, .shift])

                Button("复制当前 SGF") {
                    viewModel.copySGFToClipboard()
                }
                .keyboardShortcut("c", modifiers: [.command, .shift])

                Button("拍照数子 / 识图...") {
                    viewModel.showPhotoBoardSheet = true
                }
                .keyboardShortcut("p", modifiers: .command)

                Button("内网双人联机...") {
                    viewModel.showLANLobbySheet = true
                }
                .keyboardShortcut("l", modifiers: .command)
            }

            CommandGroup(after: .undoRedo) {
                Button("悔棋") {
                    viewModel.undoMove()
                }
                .keyboardShortcut("z", modifiers: .command)
                .disabled(!viewModel.game.canUndo)

                Divider()

                Button("复盘上一步") {
                    viewModel.stepBackward()
                }
                .keyboardShortcut("[", modifiers: .command)
                .disabled(viewModel.displayedMoveIndex == 0)

                Button("复盘下一步") {
                    viewModel.stepForward()
                }
                .keyboardShortcut("]", modifiers: .command)
                .disabled(viewModel.displayedMoveIndex >= viewModel.game.history.count)

                Button("后退 10 手") {
                    viewModel.stepBackward(by: 10)
                }
                .keyboardShortcut("[", modifiers: [.command, .option])
                .disabled(viewModel.displayedMoveIndex == 0)

                Button("前进 10 手") {
                    viewModel.stepForward(by: 10)
                }
                .keyboardShortcut("]", modifiers: [.command, .option])
                .disabled(viewModel.displayedMoveIndex >= viewModel.game.history.count)

                Button("复制高清局面图") {
                    viewModel.copyBoardSnapshotToClipboard()
                }
                .keyboardShortcut("i", modifiers: [.command, .shift])

                Button("跳至胜负关键手") {
                    viewModel.jumpToBiggestSwingMove()
                }
                .keyboardShortcut("k", modifiers: .command)
                .disabled(viewModel.game.history.count < 2)

                Divider()

                Button("显示 / 隐藏手数") {
                    viewModel.showMoveNumbers.toggle()
                }
                .keyboardShortcut("m", modifiers: [.command, .shift])

                Button("显示 / 隐藏局势评估") {
                    viewModel.showEvaluation.toggle()
                }
                .keyboardShortcut("e", modifiers: [.command, .shift])
            }
        }
    }
}
