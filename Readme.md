# 《单人同行》 I take two

《单人同行》 是为 21 天 Game Jam 制作的 2D 横版解谜平台游戏。许衡在一座发生过事故的太空科研站醒来。玩家通过观察地形与机关的异常，逐步发现表里世界的联系，再用这些规则解开沿途的障碍。

## 开发进度

项目使用 Godot 4.6.3 和 GDScript。正篇四个阶段与十间剧情房在 `code/floors/story/`，各层的 Chapter 场景可独立启动。普通房间按共边拼接，跨层门由作者放置。原培养舱与观察廊、RelayCircuit 样板可独立运行供参考。

## 运行游戏

- 在 Godot 导入 `code/project.godot`，按 **F5** 打开标题界面，新建游戏从生活区独立培养室开始，按剧情推进至登艇口。Windows 上也可以双击 `code/Play TURN.cmd`。三个存档位在进入楼层时自动保存。
- 双击 `code/Edit TURN.cmd` 打开生活区手作总图。初次制关可跟着[手搭第一层练习](docs/LEVEL_EDITOR_GUIDE.md#从空房手搭第一层)画两间房并测试往返。
- 按 **A/D** 或方向键移动，**S/↓** 按住下蹲，**Z** 跳跃，**C** 水平冲刺，**Tab** 交接控制，**X** 交互。**R** 重试当前房间，**F4** 从当前关卡组开头重来。样板中按 **I** 查看状态。
- 手柄用左摇杆横移、**A** 跳、**B** 冲刺、**X** 交互、**RB** 下蹲、**LB** 交接控制。正篇按 **Esc / Start** 暂停。
- 在编辑器打开目标 Room 或 Level 场景后，按 **F6** 单独运行。打开 [RelayCircuit](code/scenes/levels/RelayCircuit.tscn) 后按 F6 可玩原四房间。

## 项目资料

- 游戏玩法与验证计划见[游戏设计](docs/game_design.md)，设定与研究背景见[世界观架构](docs/世界观架构.md)。
- 正篇流程、剧情关、游戏内文稿与过场分镜见[游戏剧情](docs/游戏剧情.md)，前传小说见[世界故事线](docs/世界故事线.md)。
- 谜题设计、两侧规则、房间结构与验收见[制关规范](docs/LEVEL_GENERATION_STANDARD.md)。Godot 操作见[关卡制作指南](docs/LEVEL_EDITOR_GUIDE.md)，组件参数见[机关目录](docs/MECHANISM_CATALOG.md)。
- 角色、机关和场景参考及接入规格见[美术制作与绑定指南](art/design_for_agent.md)。
- 按任务查找文档、模板和测试见[Agent 工作导航](AGENT.md)。
