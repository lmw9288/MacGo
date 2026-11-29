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
            HStack(spacing: 0) {
                VStack(spacing: 10) {
                    GoBoardView(viewModel: viewModel)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                    ReplayBarView(viewModel: viewModel)
                }
                .padding(18)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(nsColor: .windowBackgroundColor))

                Divider()

                SidebarView(viewModel: viewModel)
            }
            .frame(minWidth: 860, minHeight: 660)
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
            .sheet(isPresented: $viewModel.showAcademySheet) {
                GoAcademySheet(viewModel: viewModel)
            }
            .onKeyPress(.leftArrow) {
                viewModel.stepBackward()
                return .handled
            }
            .onKeyPress(.rightArrow) {
                viewModel.stepForward()
                return .handled
            }
        }
        .defaultSize(width: 1000, height: 720)
        .commands {
            CommandGroup(replacing: .newItem) {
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
            }
        }
    }
}
