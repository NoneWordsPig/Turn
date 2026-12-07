# 《单人同行》项目文件指南

从仓库根目录打开 [`code/project.godot`](code/project.godot)。Godot 的 `res://` 从 `code/` 起算，本文链接以仓库根目录为准。玩法和操作键见[项目首页](Readme.md)。

## 启动、制关与试玩

| 要做的事 | 从这里开始 |
| --- | --- |
| 从标题体验机制主线 | Godot 按 **F5**，或在 Windows 运行 [`Play TURN.cmd`](code/Play%20TURN.cmd)。标题由 [`MainMenu.tscn`](code/main_menu/MainMenu.tscn) 提供，新游戏由 [`GameSession`](code/main_menu/game_session.gd) 启动生活区。 |
| 从指定房间走正式流程 | 运行 [`Test.cmd`](code/Test.cmd)，在标题选「关卡选择」和存档位。存档跟随肉身换房。继续游戏从存档房间的入口开始。 |
| 编辑楼层或验证一次改动 | 运行 [`Edit TURN.cmd`](code/Edit%20TURN.cmd) 打开生活区总图。也可在编辑器打开目标 Room、Level 或 Chapter，按 **F6** 使用临时进度试玩。单房检查机关，整层检查接缝和跨房联动，标题入口检查过场与存档。 |
| 新建房间或查设备接法 | 用 [`RoomTemplate.tscn`](code/scenes/rooms/RoomTemplate.tscn) 起步。机关在 [`code/scenes/devices/`](code/scenes/devices/)，搭图示例见 [`RelayCircuit.tscn`](code/scenes/levels/RelayCircuit.tscn) 和 [`RelayCircuit.tres`](code/resources/RelayCircuit.tres)。 |

## 楼层、房间与运行入口

主线总图 `.tscn` 摆放房间实例和坐标，同名 `.tres` 配置首房、换层目标及本层规则。房间的正式归属以总图中实际挂载的实例为准。查看房名、游玩顺序、侧路和回访连接时，用[机制路线房间索引](docs/COURSE_ROOMS.md)。

| 阶段 | 主线总图 | 地图配置 | 剧情版章节 |
| --- | --- | --- | --- |
| 生活区 | [`Living.tscn`](code/floors/01_living/Living.tscn) | [`Living.tres`](code/floors/01_living/Living.tres) | [`living/Chapter.tscn`](code/floors/story/living/Chapter.tscn) |
| 实验区 | [`Lab.tscn`](code/floors/02_lab/Lab.tscn) | [`Lab.tres`](code/floors/02_lab/Lab.tres) | [`lab/Chapter.tscn`](code/floors/story/lab/Chapter.tscn) |
| 仓库区 | [`Storage.tscn`](code/floors/03_storage/Storage.tscn) | [`Storage.tres`](code/floors/03_storage/Storage.tres) | [`storage/Chapter.tscn`](code/floors/story/storage/Chapter.tscn) |
| 异变实验区 | [`LabReturn.tscn`](code/floors/04_lab_return/LabReturn.tscn) | [`LabReturn.tres`](code/floors/04_lab_return/LabReturn.tres) | [`return_lab/Chapter.tscn`](code/floors/story/return_lab/Chapter.tscn) |

新游戏走机制主线，已有剧情版存档仍可载入原章节。剧情版还保有独立的仓库检修房；每章的 `Map.tres` 与场景同目录。四层的主线和剧情版目前共用各区的 `Score.tres` 曲单，文件位于 `code/floors/story/<区>/`。

主线前三层使用 [`FloorDoor.tscn`](code/scenes/devices/FloorDoor.tscn) 换层，由 [`CourseMemory.tscn`](code/floors/story/CourseMemory.tscn) 播放跨层短片。第四层从 [`LabReturn17.tscn`](code/floors/04_lab_return/LabReturn17.tscn) 内的登艇门触发片尾。《落幕》由两条路线共用的 [`Memory.tscn`](code/floors/story/Memory.tscn) 播放。

## 目录怎么用

| 目录 | 内容 |
| --- | --- |
| [`docs/`](docs/) | 玩法设计、剧情、关卡规范、房间索引与评审记录。 |
| [`art/`](art/) | 角色原帧、机关状态图、地形图块、界面图和过场源素材。角色目录沿用 `chatactors/`。 |
| [`music/`](music/) | 楼层与片尾曲、角色和机关的音效备选，以及音效生成工具。 |
| [`code/assets/`](code/assets/) | Godot 使用的美术、音乐、音效、视频、字体与 TileSet。 |
| [`code/floors/`](code/floors/) | 机制主线、剧情版、楼层曲单和过场播放器。 |
| [`code/main_menu/`](code/main_menu/) · [`code/interface/`](code/interface/) | 标题、暂停、设置、按键绑定和读档在前者。纸页阅读、黑场淡入淡出等公共界面在后者。 |
| [`code/scenes/`](code/scenes/) · [`code/scripts/`](code/scripts/) | Room 样板、关卡示例、可摆放机关及独立叙事场景在前者。角色行为与美术绑定，以及 Room、Level、镜头、机关与双侧规则在后者。 |
| [`code/components/`](code/components/) · [`code/resources/`](code/resources/) | 角色等通用组件、旧样板积木及 RelayCircuit 地图配置。 |
| [`code/addons/turn_rooms/`](code/addons/turn_rooms/) | Godot 编辑器内的制关工具与地块细节配置。 |
| [`code/tests/`](code/tests/) · [`code/tools/`](code/tools/) | 自动回归、测试场景与素材样例，以及启动、同步和打包工具。 |
| [`prototype/`](prototype/) · [`code/levels/`](code/levels/) | 早期网页原型和旧版 Godot 单场景样板。 |

版本变更见[更新日志](changelog.md)。早期制关草稿保存在 [`draft_prompt.md`](draft_prompt.md) 和 [`docs/skill.txt`](docs/skill.txt)，现行规则见[制关规范](docs/LEVEL_GENERATION_STANDARD.md)。

## 素材从哪里改

| 内容 | 制作与同步 | 游戏中的位置 |
| --- | --- | --- |
| 角色、机关、地形、标题图 | 从 `art/chatactors/`、`art/items/`、`art/scenes/` 或 `art/main_menu/` 修改。Windows 的 [`Sync-PixelArt.ps1`](code/tools/Sync-PixelArt.ps1) 更新图集并调用 [`pack_motion_art.py`](code/tools/pack_motion_art.py)。后者也会更新脚本所列的机关音效。 | `code/assets/art/`、`code/assets/audio/sfx/mechanisms/` |
| 剧情背景、角色 WAV 和 BGM | 源文件在 `art/story_backgrounds/`、`music/sfx/character/`、`music/bgm/`。[`sync_story_media.py`](code/tools/sync_story_media.py) 同步这些文件，也同步跨层短片和剧情版静帧。 | `code/assets/art/story/`、`code/assets/audio/sfx/character/`、`code/assets/audio/bgm/` |
| 三段跨层短片 | 在 [`art/cutscenes/shorts/`](art/cutscenes/shorts/README.md) 改分镜或原帧；用同目录的 `render.py` 重导，再运行 [`sync_cutscene_art.py`](code/tools/sync_cutscene_art.py)。 | `code/assets/narrative/shorts/` 中的 `storyboard.json` 和三部 OGV |
| 开场与《落幕》 | 开场原片为 [`art/开场.mp4`](art/开场.mp4)。片尾从 [`art/落幕.mp4`](art/落幕.mp4) 按[片尾说明](docs/游戏剧情.md#五片尾落幕)转成 OGV。片尾曲在 [`music/bgm/片尾曲/`](music/bgm/片尾曲/)，由 `sync_story_media.py` 复制。 | `code/assets/narrative/opening_eyes.ogv`、`code/assets/narrative/ending.ogv`、`code/assets/audio/bgm/ending/` |
| 房间纸页 | 先对照[文稿全文](docs/可收集文稿.md)和[编号数据](art/cutscenes/shorts/records.json)，再改对应房间里的 [`Record.tscn`](code/scenes/devices/Record.tscn) 实例。 | 房间 `.tscn` 内的 `flag`、`caption`、`body` 等实例字段 |

更新源文件后，检查同步脚本改了哪些运行资源，再在 Godot 中试玩。提交场景或资源时，一并核对关联的 `.gd.uid` 和 `.import`。本机导入缓存和启动器选中的 Godot 路径在 `code/.godot/`，个人存档、设置和键位在 Godot 的 `user://`。

## 设计文档与回归入口

| 任务 | 参考资料 |
| --- | --- |
| 查核心玩法与世界设定 | [游戏设计](docs/game_design.md) · [世界观架构](docs/世界观架构.md) · [前传《寂静标定》](docs/世界故事线.md) |
| 编排剧情和阅读档案 | [剧情关与过场](docs/游戏剧情.md) · [可收集文稿](docs/可收集文稿.md) · [剧情背景的源图位置](art/story_backgrounds/README.md) |
| 设计或制作关卡 | [制关规范](docs/LEVEL_GENERATION_STANDARD.md) · [Godot 制作指南](docs/LEVEL_EDITOR_GUIDE.md) · [机关目录](docs/MECHANISM_CATALOG.md) |
| 查改造提案与之前的评审 | [机关扩展](docs/MECHANISM_EXPANSION.md) · [机关逐房计划](docs/MECHANISM_ROOM_PLAN.md) · [80 房阶段的质量评审](docs/COURSE_QUALITY_REVIEW.md) |
| 制作与验收美术 | [美术设计](art/basic_design.md) · [美术接入规范](art/design_for_agent.md) · [主线贴图对齐回归](code/tests/course_art_alignment.gd) · [旧美术绑定测试房](code/tests/art_binding/README.md) |
| 找曲目、选音和接入 | [音乐与音效源库](music/README.md) · [音频接入指引](music/for_agent.md) · [AudioLab 历史试听关](code/tests/audio-binging/README.md) |
| 预览与重导短片 | [跨层短片制作说明](art/cutscenes/shorts/README.md) · [独立预览场景](code/floors/story/CutscenePreview.tscn) · [早期分镜资料](art/cutscenes/README.md) |

首次使用时先在 Godot 打开工程完成导入。以下命令从仓库根目录运行，`godot` 可换成本机的 Godot 可执行文件。

```powershell
# 按改动范围选择测试。结构检查的最后一个参数可换成目标楼层的地图配置。
godot --headless --path code --script res://tests/validate_level.gd -- res://resources/RelayCircuit.tres
godot --headless --path code --fixed-fps 60 --script res://tests/course_rooms.gd
godot --headless --path code --fixed-fps 60 --script res://tests/campaign_playthrough.gd
godot --headless --path code --fixed-fps 60 --script res://tests/main_menu.gd
python -B code/tools/sync_cutscene_art.py --check
```

`course_rooms.gd` 验机制主线与片尾自然播放，`campaign_playthrough.gd` 回放剧情版至登艇并检查跳过片尾，`main_menu.gd` 覆盖标题、输入和读档。按机关选择更多测试时查 [`code/tests/`](code/tests/) 和[制关验收说明](docs/LEVEL_GENERATION_STANDARD.md#每关提交前的验收)。

结构检查目前会漏认部分主线机关的输出标记，例如水槽写入的 `cooled`。贴图对齐回归也仍在检查旧路线的六处火池，现行总图挂载四处。核对这两项结果时，以目标房间和走测为准。旧音效测试 AudioLab 和旧美术测试 ArtBindingDemo 的兼容情况见各自的说明。

需要分享一个可继续编辑的关卡时，用 [`Export-Level.ps1`](code/tools/Export-Level.ps1) 指定目标 `.tscn` 和新 ZIP。它打包整个 `code/` 工程，并只在压缩包内将入口改为所选场景。
