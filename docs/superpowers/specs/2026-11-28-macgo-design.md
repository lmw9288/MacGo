# MacGo — macOS 围棋人机对战应用设计文档

## 1. 目标与范围
构建一款原生 macOS 围棋桌面应用 `MacGo`，支持开箱即用的人机对战体验，兼顾棋盘质感、完整围棋规则与可扩展的 AI 引擎架构。

### 核心功能
- **棋盘规格**：支持 9×9、13×13、19×19。
- **完整规则**：提子、气数计算、禁入点（禁止自杀手）、打劫（Ko 禁止立即回提）、虚着（Pass）、连续两手虚着终局、认输。
- **终局点目**：中国规则数子法（黑贴 7.5 目），终局后支持点击棋盘死子切换生死状态并实时重算胜负。
- **人机对战 AI**：
  - 统一 `GoEngine` 异步协议。
  - **内置纯 Swift AI**：基于蒙特卡洛树搜索（MCTS）与围棋启发式（吃子、叫吃逃生、真眼保护、星位/角部倾向、局部邻近搜索），提供 3 档难度（入门 / 进阶 / 挑战）。
  - **外部 GTP 引擎预留**：支持配置本地 KataGo / GNU Go 可执行文件路径与参数，通过标准 GTP（Go Text Protocol）通信。
- **对局辅助与棋谱**：
  - 悬停半透明落子预览、最新一手标记、手数显示开关、坐标显示开关、落子木质敲击音效开关。
  - 悔棋（人机模式下自动回退至玩家上一手）、新对局配置（棋盘大小、玩家执黑/执白、AI 难度/引擎选择）。
  - SGF 棋谱导入与导出（使用 macOS 原生文件面板）。

---

## 2. 技术架构

采用 Swift Package Manager（Swift 6 / macOS 14+）组织为两个清晰解耦的 Target：

### 2.1 `GoCore`（纯 Swift 逻辑与测试库）
不依赖 SwiftUI / AppKit，便于独立进行 `swift test` 单元测试：
- `BoardTypes.swift`：`StoneColor`（`.black` / `.white`）、`BoardSize`（9 / 13 / 19）、`BoardPoint`（行/列坐标及 GTP/SGF 坐标转换）、`Move`（`.play(BoardPoint)` / `.pass` / `.resign`）。
- `GoBoard.swift`：不可变/值语义棋盘状态，包含：
  - 连通块（Group）与气（Liberties）的 BFS/DFS 计算
  - 落子合法性校验（空点、提子优先于自杀检查、劫争点 Ko point 检查）
  - Zobrist / 棋盘状态哈希与提子计数
  - 中国规则数子法终局点目（支持死子标记集合）
- `GoGame.swift`：对局状态机（当前轮次、手数历史、状态快照栈用于悔棋、连续虚着计数、终局/认输结果）。
- `GoEngine.swift`：异步对弈引擎协议 `protocol GoEngine: Sendable` 及 `AIDifficulty` 配置。
- `MCTSGoEngine.swift`：内置 MCTS + 启发式围棋 AI（UCB1 选择、启发式 Rollout 策略、时间/模拟次数预算控制）。
- `GTPEngine.swift`：基于 `Process` + `Pipe` 的标准 GTP v2 外部引擎适配器（`boardsize`、`clear_board`、`komi`、`play`、`genmove`、`quit`）。
- `SGFParser.swift`：SGF 棋谱解析与序列化（支持 `SZ`、`KM`、`PB`、`PW`、`RE`、`B[..]`、`W[..]` 及标准主分支着法）。

### 2.2 `MacGoApp`（SwiftUI macOS 原生界面）
- `MacGoApp.swift`：`@main` 入口、`NSApplication` 激活策略（支持直接运行或打包为 `.app`）、菜单栏快捷键（新对局、悔棋、导入/导出 SGF）。
- `GameViewModel.swift`：`@MainActor @Observable` 状态管理，协调玩家落子、后台 `Task` 调用 `GoEngine`、AI 思考状态、终局点目死子切换、音效触发。
- `GoBoardView.swift`：基于 SwiftUI `Canvas` + 交互手势的高质感棋盘视图：
  - 温润榧木/竹木渐变底色与细微木纹纹理
  - 精确网格线、星位（天元及边角星位）、可选 A-T / 1-19 坐标（跳过 I）
  - 立体黑白棋子（径向渐变 + 投影）、最新一手标记、手数标注、悬停半透明预览子、劫争禁入提示
- `SidebarView.swift`：右侧控制面板（黑/白双方卡片、提子数、当前手数与轮次、AI 思考动画、虚着/悔棋/认输/新对局按钮、显示与音效开关、SGF 导入导出、GTP 引擎设置入口）。
- `NewGameSheet.swift` & `SettingsSheet.swift`：新建对局弹窗与外部 GTP 引擎配置弹窗。
- `SoundEffectPlayer.swift`：使用 `AVAudioEngine` 合成清脆的木质落子敲击声（无需外部音频资源文件，零依赖）。

---

## 3. 错误处理与边界情况
- **非法落子**：落子到已有棋子、自杀点或劫争禁入点时，界面给予轻微视觉反馈并忽略，不破坏对局状态。
- **AI 并发安全**：玩家操作与 AI 异步思考通过 `moveGeneration` 代次令牌（token）同步，若玩家在 AI 思考过程中点击“悔棋”或“新对局”，旧 AI 任务结果将被自动丢弃，不会错位落子。
- **GTP 引擎异常**：外部引擎启动失败、超时或返回非法着法时，给出清晰错误提示并可一键回退到内置 AI。
- **SGF 解析容错**：忽略未知 SGF 属性，遇到非法坐标跳过或提示格式错误。

---

## 4. 验证策略
1. `swift test`：覆盖 `GoCore` 的棋盘气数计算、提子、自杀手禁止、打劫 Ko 规则、连续虚着终局、中国规则点目、SGF 往返解析、MCTS AI 在 9×9/19×19 下合法落子与吃子响应。
2. `swift build`：编译 `MacGoApp` 无警告/错误，并生成可双击运行的 `MacGo.app` 包。
