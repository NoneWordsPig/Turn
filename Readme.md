# 《单人同行》 I take two

《单人同行》 是为 21 天 Game Jam 制作的 2D 横版解谜平台游戏。许衡在一座发生过事故的太空科研站醒来。玩家通过观察地形与机关的异常，逐步发现表里世界的联系，再用这些规则解开沿途的障碍。

## 开发进度

项目使用 Godot 4.6.3 和 GDScript。四层机制主线共 80 间手作房。剧情版及仓库检修支线保存在 `code/floors/story/`，各层的 Chapter 场景可独立启动。普通房间按共边拼接，跨层门由作者放置。原培养舱与观察廊、RelayCircuit 样板可独立运行供参考。

## 运行游戏

- 在 Godot 导入 `code/project.godot`，按 **F5** 或双击 Windows 的 `code/Play TURN.cmd`，循环播放《迟到的手》《空着的身份栏》《03:00:00》，共 10 镜、50 秒，含逐镜字幕和环境声。按 **空格** 暂停或继续，**← / →** 前后逐镜，**E** 默认跳段，**Esc** 返回标题。底栏显示当前分镜和段内时间。[原画索引、字幕、同步与调用说明](art/cutscenes/shorts/README.md)
- 从标题新建游戏进入生活区，依次通过实验区、仓库区和异变实验区。三个存档位在进入楼层时自动保存。[按游玩顺序查看 80 间房](docs/COURSE_ROOMS.md)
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
