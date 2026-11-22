# TURN — Two Worlds, One Reality

TURN 是为 21 天 Game Jam 制作的 2D 横版解谜平台游戏。许衡在一座发生过事故的太空科研站醒来。玩家通过观察地形与机关的异常，逐步发现表里世界的联系，再用这些规则解开沿途的障碍。

## 开发进度

项目使用 Godot 和 GDScript，关卡制作指南以 Godot 4.6.3 标准版为基准。当前可从生活区培养舱走到二层观察廊，取得 E-07 转运标签。四房间开发样板 RelayCircuit 保留独立入口，供团队制作与回归使用。

## 运行游戏

- 在 Godot 导入 `code/project.godot`，按 **F5** 从生活区开始。Windows 上也可以双击 `code/Play TURN.cmd`。
- 按 **A/D** 或方向键移动，**S/↓** 按住下蹲，**Z** 跳跃，**C** 水平冲刺，**Tab** 交接控制，**X** 交互。**R** 重试当前房间，**F4** 从当前关卡组开头重来。样板中按 **I** 查看状态。
- 在编辑器打开目标 Room 或 Level 场景后，按 **F6** 单独运行。打开 [RelayCircuit](code/scenes/levels/RelayCircuit.tscn) 后按 F6 可玩原四房间。

## 项目资料

- 游戏玩法、世界设定与验证计划见[游戏设计](docs/game_design.md)。
- Godot 操作、房间拼接与机关配置见[关卡制作指南](docs/LEVEL_EDITOR_GUIDE.md)。
- 角色、机关和场景参考及接入规格见[美术制作与绑定指南](art/design_for_agent.md)。
- 按任务查找文档、模板和测试见[Agent 工作导航](AGENT.md)。
