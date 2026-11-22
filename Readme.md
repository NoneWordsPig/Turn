# TURN — Two Worlds, One Reality

TURN 是为 21 天 Game Jam 制作的 2D 横版解谜平台游戏。许衡在一座发生过事故的太空科研站醒来。玩家通过观察地形与机关的异常，逐步发现表里世界的联系，再用这些规则解开沿途的障碍。

## 开发进度

项目使用 Godot 和 GDScript，关卡制作指南以 Godot 4.6.3 标准版为基准。当前可玩内容是四房间开发样板 `RelayCircuit`，用于验证移动、双侧控制、跨世界机关和房间拼接。正篇开场尚在设计阶段。正式版将从正篇进入，四房间样板供团队内部制作与回归使用。

## 运行开发样板

- 在 Godot 导入 `code/project.godot`，按 **F5** 运行默认样板。Windows 上也可以双击 `code/Play TURN.cmd`。
- 按 **A/D** 或方向键移动，**Z** 跳跃，**C** 水平冲刺，**Tab** 交接控制，**X** 交互。**I** 查看状态，**R** 重开当前房间，**F4** 重开样板。
- 在编辑器打开目标 Room 或 Level 场景后，按 **F6** 单独运行。跨房路线和进度请从完整 Level 测试。

## 项目资料

- 游戏玩法、世界设定与验证计划见[游戏设计](docs/game_design.md)。
- Godot 操作、房间拼接与机关配置见[关卡制作指南](docs/LEVEL_EDITOR_GUIDE.md)。
- 角色、机关和场景参考及接入规格见[美术制作与绑定指南](art/design_for_agent.md)。
- 按任务查找文档、模板和测试见[Agent 工作导航](AGENT.md)。
