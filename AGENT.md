# 《单人同行》 Agent 工作导航

先按任务查阅下面的资料，再到对应场景或脚本核对已有行为。正篇关卡由作者在 `code/floors/` 手工设计。AI 辅助编辑工具、组件、验证和作者明确指定的修改。当前可玩主线在 `code/floors/story/`。独立的培养舱／观察廊原型与 RelayCircuit 可供回归。

## 按任务查文档

| 任务 | 入口 |
| --- | --- |
| 理解玩法、设计状态和验证目标 | [游戏设计](docs/game_design.md) |
| 核对表里视野、碰撞与交互 | [两侧场景与碰撞](docs/LEVEL_GENERATION_STANDARD.md#两侧场景与碰撞)，设定背景见[世界观架构](docs/世界观架构.md) |
| 编排剧情关、首次揭示、记录和过场 | [游戏剧情](docs/游戏剧情.md)、[测试关原画、同步与 Godot 调用](art/cutscenes/shorts/README.md)，站内研究前史见[世界故事线](docs/世界故事线.md) |
| 制作角色、机关或可拼图块，绑定 Godot 中的视觉状态 | [美术制作与绑定 · Agent](art/design_for_agent.md)，整体方向见[美术设计](art/basic_design.md) |
| 在 Godot 编辑器里画房、摆机关、试玩和打包 | [关卡制作指南](docs/LEVEL_EDITOR_GUIDE.md) |
| 设计谜题和楼层递进，搭建 Room 和 Level | [制关规范](docs/LEVEL_GENERATION_STANDARD.md) |
| 查已有机关、Inspector 参数和可组合能力 | [机关目录](docs/MECHANISM_CATALOG.md) |
| 整理制关任务、通关反例与实测结果 | [制关任务与交付清单](docs/LEVEL_GENERATION_STANDARD.md#制关任务与交付清单) |

## 按用途找项目文件

- [docs/](docs/) 保存游戏设计、叙事和制关文档。[art/](art/) 保存角色、机关和场景源素材。
- [code/](code/) 是 Godot 工程根目录，`res://` 从这里起算。[code/assets/](code/assets/) 放运行时资源。[prototype/](prototype/) 保存早期网页原型。
- [code/main_menu/](code/main_menu/) 保存标题、暂停、设置和楼层存档逻辑。正篇的保存与入口规则见[出口与保存边界](docs/LEVEL_GENERATION_STANDARD.md#出口与保存边界)。
- 从 [RoomTemplate.tscn](code/scenes/rooms/RoomTemplate.tscn) 开始制作单房。用 [RelayCircuit.tscn](code/scenes/levels/RelayCircuit.tscn) 和 [RelayCircuit.tres](code/resources/RelayCircuit.tres) 参考总图与地图配置。
- 在 [code/scenes/devices/](code/scenes/devices/)、[code/components/](code/components/) 查可放入关卡的组件，在 [code/scripts/rooms/](code/scripts/rooms/) 查 Room、Level 与机关行为。旧版单场景原型在 [code/levels/](code/levels/)。
- [code/tests/](code/tests/) 包含结构校验、手感、四房间路线及机关回归。[code/tools/](code/tools/) 包含 Windows 启动和工程打包脚本。

## 开始一个制关任务

1. 从 [GameSession](code/main_menu/game_session.gd) 找到游戏入口，按目标总图的实例坐标核对邻房和路线。用[制关规范](docs/LEVEL_GENERATION_STANDARD.md#先写玩家要发现的规则)梳理首次观察、解法和反例，剧情任务再查[剧情关设计](docs/游戏剧情.md#三剧情关设计)。
2. 用[机关目录](docs/MECHANISM_CATALOG.md)核对可用组件，按[关卡制作指南](docs/LEVEL_EDITOR_GUIDE.md)在 Godot 画地形、接线和拼房。
3. 单房和总图用 **F6** 试玩，**F5** 打开跨层过场预览，按 **Esc** 进入标题后可检查正篇。测试命令和结果记录见[每关提交前的验收](docs/LEVEL_GENERATION_STANDARD.md#每关提交前的验收)。
