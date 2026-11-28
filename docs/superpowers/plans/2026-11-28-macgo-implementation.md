# MacGo Implementation Plan

**Goal:** Build `MacGo`, a native macOS SwiftUI Go (Weiqi) app supporting human vs. built-in MCTS AI (with external GTP engine support), 9×9 / 13×13 / 19×19 boards, Chinese rules scoring, and SGF import/export.

**Architecture:** SwiftPM package with `GoCore` (pure Swift rules, MCTS AI, GTP client, SGF parser) + `GoCoreTests` (XCTest/Testing) + `MacGoApp` (SwiftUI macOS app).

**Tech Stack:** Swift 6, SwiftUI, AppKit (`NSApplication`, `NSOpenPanel`, `NSSavePanel`), `AVFoundation` (`AVAudioEngine` synthesized wood clack).

## Tasks
1. **Scaffold SwiftPM & `BoardTypes.swift`** — `Package.swift` (macOS 14+, `GoCore`, `MacGoApp`, `GoCoreTests`), `StoneColor`, `BoardSize`, `BoardPoint`, `Move`, `GameResult`, `GoError`.
2. **`GoBoard.swift` & `GoGame.swift`** — Liberties, captures, suicide prevention, Ko detection, Zobrist/board state hash, Chinese rules area scoring with dead-stone toggling, undo stack, consecutive pass termination.
3. **AI & Interop (`GoEngine.swift`, `MCTSGoEngine.swift`, `GTPEngine.swift`, `SGFParser.swift`)** — Async `GoEngine` protocol, UCB1 MCTS with tactical/eye-protection/capture heuristics, GTP v2 `Process` adapter, SGF parser & serializer.
4. **`GoCoreTests`** — Unit tests for captures, suicide, Ko, pass/scoring, SGF round-trip, and MCTS legal move/capture behavior.
5. **`MacGoApp` UI & Audio** — `SoundEffectPlayer`, `GameViewModel`, `GoBoardView` (Canvas wood board, 3D stones, hover preview, last-move marker, coordinates, move numbers), `SidebarView`, `NewGameSheet`, `SettingsSheet`, `MacGoApp`.
6. **Build, Test & Bundle `.app`** — Run `swift test`, `swift build -c release`, create `MacGo.app` bundle with `Info.plist`, and verify launch.
