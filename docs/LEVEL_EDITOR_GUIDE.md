# TURN 关卡制作指南

用 Godot 4.6.3 标准版打开项目。本文的 `res://` 指仓库的 `code/`。以下以开发样板说明编辑器操作。正篇的能力开放与剧情节点查[游戏剧情](游戏剧情.md)，Room、Level 与验收规则查[关卡生成规范](LEVEL_GENERATION_STANDARD.md)。

## 启动内部 Demo

在 Godot 项目管理器导入 `code/project.godot`。**F5** 启动当前默认入口 `RelayCircuit`，这是团队内部的四房间 Demo，供制作参考和回归测试。要测试自己的内容，打开目标 Room 或 Level 场景后按 **F6**。共边、跨房标记和首房进度应从完整 Level 测试。

Windows 上也可以双击 `code/Play TURN.cmd` 启动 Demo。启动器在 PATH 中查找 `godot.exe`。首次找不到时，在弹窗中选已解压的 Godot 4.6.3 可执行文件。下次可直接双击启动，想更换引擎时删除本机的 `code/.godot/launcher-path.txt`。

## 第一次试玩四房间样板

Demo 从中庭开始。A/D 或左右键移动，**Z 跳、C 水平冲刺、Tab 切换肉身与灵的控制、X 交互**。按 I 看当前房间、两人的位置和标记，R 重开当前房间，F4 从整关开头重来。按 F8 停止。

先读中庭的记录，按住右键沿地面进入配重间。A 被门挡住时换成 B，从中庭同样向右走。B 把箱子留在踏板上，A 穿门取得印记。继续向右落入下层观察廊，向左越过尖刺就进入终端室。用印记通过门，走到旗帜按 X。接缝和西侧竖井的回程状态见[内部样板拓扑](LEVEL_GENERATION_STANDARD.md#relaycircuit-内部样板拓扑)。

## 试玩与调整角色手感

在中庭找一块平地，依次试轻点 Z、按住一小会再松手、按住 Z 到最高点。松手越早，跳得越低。按住时角色在跳顶附近多留片刻，可以用左右键修正落点。在终端室从一块踏板往上一块跳时，长按 Z。平台边缘稍晚起跳、或落地前稍早按 Z，角色也会响应一次。

向上跳进邻房时，滑屏停顿里按住 Z 的时间会计入这次长按。长按足够后可以在滑屏期间松开，角色恢复运动时会继续向上。

要统一调整 A、B，打开 **文件系统 → components → Player.tscn**，点场景树的 **Player** 根节点，在右侧 Inspector 修改下表参数。保存后切回房间场景，按 **F6** 试玩。每次改一个值，在同一块踏板上比较两次手感。

| 要调什么 | Inspector 参数 | 默认值和效果 |
| --- | --- | --- |
| 地面起步 | Run → Run Up Time | 0.08 秒。减小会更快达到全速，松键和反向制动也更快。 |
| 空中转向 | Run → Air Control | 0.70。增大后，空中按反方向能更快回头。 |
| 角色重力 | Jump → Gravity | 玩家场景当前为 1500 像素/秒²。调高会使下落更快，维持同一起跳速度时跳高会降低。要补回跳高，可再上调同组的 Jump Speed。 |
| 轻点的跳高 | Jump → Jump Release Ratio | 0.50。减小会压低短跳，长按到顶的高度保持原值。 |
| 从边缘走出去再跳 | Jump → Coyote Time | 0.08 秒。增大会延长离台后可补按 Z 的时间。 |
| 落地前提前按跳 | Jump → Jump Buffer Time | 0.10 秒。增大会更早接收下一跳。 |
| 冲刺的镜头轻震 | Dash → Dash Shake Pixels | 默认 2 像素，约 0.10 秒回正。设为 0 可关闭轻震，角色仍按同样的轨迹冲刺。 |

制关时可用实测距离估算空间。以玩家场景当前参数在平地起跳，每秒 60 个物理帧，按住 2／9／40 帧分别上升约 32／80／92 像素。每格 32 像素，两格高的踏板适合练长跳。全速松开方向键约再走 4 像素，窄踏板可据此留出站位。

## 只编辑一间房

**试冲刺与单向踏板。** 在空中按 C，角色立即沿朝向水平冲出，镜头轻震一下，身后留下短暂残影。每个角色各有一次冲刺，落在地面或平台上后恢复。终端室里可以站在亮色踏板正下方按 Z，向上穿过，再落到板面。做自己的关时，从 `res://components/` 把 `OneWayPlatform.tscn` 拖入对应世界即可。

样板的每个方格都是一个独立文件，尺寸为 768 × 384 像素（24 × 12 块）。在 **文件系统 → scenes → rooms** 双击对应文件，编辑后 Ctrl+S，按 F6 只测试这一间。

| 在总图中的位置 | 左列 | 右列 |
| --- | --- | --- |
| 上排 | 中庭 `Atrium.tscn` | 配重间 `Counterweight.tscn` |
| 下排 | 终端室 `Terminal.tscn` | 观察廊 `Gallery.tscn` |

例如，要把配重间的压板往右挪，只打开 Counterweight，选 **Inner → Pad** 移动即可。回到总图时，实例会显示刚才的改动。要移动整间房才打开 **scenes/levels/RelayCircuit.tscn**；四个实例的位置依次为左上 (0,0)、右上 (768,0)、左下 (0,384)、右下 (768,384)。测试越界滑屏请运行总图。

## 用图形界面做自己的房间

1. 左下 **文件系统** 展开 `res://scenes/rooms/`，双击 `RoomTemplate.tscn`。选 **场景 → 场景另存为**，保存为 `Practice.tscn`。点场景树第一行，把 Inspector 的 **Title** 改为“练习间”。Ctrl+S 保存，按 **F6**：应该只打开这个房间。
2. 在场景树展开 **Surface** 与 **Inner**。点世界节点右侧眼睛，让要画的一侧可见，另一侧隐藏。点这一侧的 **Terrain**，底部 TileMap 面板选方块，用画笔左键画，右键擦除。两个世界分别画地面。需要墙只挡 A 时，只在 Surface 的 Terrain 上叠方块。B 会看见浅色轮廓并能穿过该处。
3. 展开 **Entries → Start**，用 W 移动其下 A、B 两个十字标记到各自世界的安全地板上方约 20 像素。这里决定开局或 R 重置的位置。走过邻房边界时角色沿原坐标继续运动。然后展开 **Respawn**，分别拖动 A、B，让它们在掉落或碰到尖刺后回到另一块安全地面。运行时看不到这些十字。演员实例在 Surface/A、Inner/B；它们的 Inspector 可调速度、跳跃、冲刺。
4. 选 **Inner**，从文件系统拖 `scenes/devices/Lever.tscn` 到画布，确认场景树中它直接位于 Inner 下，改名 Handle。右侧 **Flag** 填 `practice_gate`，**Caption** 填“试拉手柄”。再选 **Surface**，拖 `components/Door.tscn`，改名 Gate，让门底贴地，把 **Channel** 填成同一个 `practice_gate`，保持 **Solid When Powered** 关闭。误放可在树中重新拖动父子关系，删除用 Delete。
5. F6，先让 A 试着穿门。Tab 换 B，靠近手柄按 X，再换 A，门应可通过。按 I 确认标记变化，按 R 门应复原。点 **调试 → 可见碰撞形状 / Visible Collision Shapes** 后重新运行可看实体范围。画面中的表侧轮廓与碰撞显示是两回事。
6. 想换成压板谜题：将 Inner 的手柄删去，拖入 **Plate** 和 **Crate**。Plate 的 **Flag** 填原来的标记，**Mode** 选持续，取消 **Accept Player**，**Item Type** 填 box。压板窄矩形覆盖地面上方，箱底贴地，左右留推动空间。用 B 推上去再退开，验证只有箱子留下时门才开。

## 连接房间与创建新 Level

2D 画布上的黄色虚线标出房间的 **Bounds**，左上角显示宽和高。在单个 Room 或拼接后的 Level 都能看到，修改 Bounds 后虚线会自动更新。想暂时隐藏，可选中 Room 根节点，在 Inspector 关闭 **Show Bounds In Editor**。

运行时，左右边缘没有贴邻房间的部分会自动生成隐形墙，A、B 都会被挡住。F6 单测时两边都会封住。要试共边通行，请运行拼接后的 Level。

试玩镜头时，先在中庭按住向右。角色跨过接缝后，两位角色和机关会短暂停住，镜头滑入配重间。暂停期间可提前按 Z 或 C，恢复时会接收按键。想调整节奏，在 Level 场景选根节点，修改 Inspector 中的 **Room Pan Seconds**（镜头滑动，默认 0.28 秒）和 **Room Pause Seconds**（玩法暂停总时长，默认 0.34 秒，设为 0 可关闭暂停）。想改变房内画面范围，选 Room 调整 **Bounds**，再检查相邻开口是否仍然对齐。

1. 分别另存一份地图 `res://resources/RelayCircuit.tres` 和启动场景 `res://scenes/levels/RelayCircuit.tscn`（在文件系统中复制并重命名也可）。双击新的启动场景，点根节点，把新地图从文件系统拖到 Inspector 的 **Map**。打开自己的 Room，在根节点 **Preview Map** 也拖入同一新地图。保存。
2. 在新 Level 的场景树选根节点。移除**副本里的**原样板房间实例，再从文件系统将自己的两个 Room 拖到根节点下。保留原 Room 文件。新地图的 **Layout** 指回这个 Level，**First Room** 选择首房，普通连接的 **Routes** 留空。
3. 例如两间房都从 RoomTemplate 复制，根节点的 **Bounds** 保持模板值（左端 0、宽 768）。在 Level 里将左房 **Position** 设为 (0,0)，右房设为 (768,0)。两房地面画在同一行，边缘留空。按 F6，持续向右，接缝处应直接走过去，再向左走回来。改变房间宽度时同步改 Bounds 和邻房 Position。
4. 上房 Bounds 的底边贴下房顶边，在相同世界 X 坐标留出能容下角色的竖井，下面放安全落脚点。需要往返时，在两侧各自验证踏板间的高差，以及最后一跳是否有实地可落脚。
5. 需要钥匙才能通过时，在路上摆实体 Door，令 Channel 读取 Token 写入的 Level Wide 标记。只有设计明确说明的传送或跨 Level 才放 Portal，并在 Routes 填 Source Room、Exit Id、Target Room、Entry、条件与转场。
6. 打开自己的 Level 启动场景按 F6，即可从新地图的首房玩完整路线。直接 F6 某个 Room 时，之前房间取得的标记为空；验证跨房门锁请从整个 Level 开始。菜单 **项目 → 将项目打包为 ZIP** 可分享可编辑工程，或在仓库根目录运行 `./code/tools/Export-Level.ps1 -Level scenes/levels/RelayCircuit.tscn -OutZip ./Circuit.zip`，收件人解压后导入 project.godot。

更多组件的参数、可复用范围和自动检查命令见 [机关目录](MECHANISM_CATALOG.md) 与 [关卡生成规范](LEVEL_GENERATION_STANDARD.md)。

## 为角色和机关接入音效

1. 在 [音效库](../music/README.md) 按事件查素材。比如起跳用 `character/jumping/takeoff`，手按按钮用 `mechanisms/button/press`。同一事件有多个 WAV 时，记下选定的备选编号。需要实机对比时，在 `test` 分支打开 `res://tests/audio-binging/AudioLab.tscn`，按 **F6** 运行，再按 **M** 打开面板。用同一动作重复比较。
2. 在正式关的 Godot 工程内，把选定 WAV 放到 `code/assets/audio/sfx/<事件路径>/`。导入后，将场景里的 `AudioStreamPlayer2D` 放到机关或发声点，并将 WAV 拖到 **Stream**。界面提示或不需要空间定位的反馈可以用 `AudioStreamPlayer`。
3. 在有效动作发生时播放。起跳和落地分别从物理事件触发。手按按钮在手指接触时播放按下声，回弹时播放释放声。推拉箱子的抓握、受阻和松手有独立的音效，滑动循环只在箱体移动时开启。手动扳拉杆、转动反光镜或棱镜时，可用试听关的单次推拉动作和机关反馈作参考。
4. 单房按 **F6** 检查音量、触发顺序和收尾，再从完整 Level 验证换侧、换房和复位后的表现。滑门之类有动画的机关，应核对声音末段与到位画面。时长、循环和回归命令见 [音效接入指引](../music/for_agent.md)。

定稿源 WAV 归档到 `feature/music` 的 `music/sfx/`。音效试听关和美术测试留在 `test`，对应路径分别是 `code/tests/audio-binging/` 和 `code/tests/art_binding/`。按目录同步的操作见 [音效库说明](../music/README.md#将定稿同步到音乐分支)。

## 旧版 Relay 单场景原型

下面保留旧关的制作方式，适用于 `res://levels/` 下的 Relay 和 LevelTemplate。四房间样板使用上面的 Room 工作流。

1. 在 Godot 项目管理器点 **导入 / Import**，选择 `code/project.godot`，导入并编辑。
2. 在左下角 **文件系统 / FileSystem** 双击 `levels/Relay.tscn`。切到顶部 **2D**。左侧是节点树，中间是关卡，右侧 **Inspector / 检查器** 显示所选节点的参数。
3. 按 **F6** 只玩当前打开的关卡，**F8** 停止。浅色方块是当前角色，金色框是出口。A/D 或左右键移动，Z 跳跃，C 冲刺，Tab 在表世界 A 和里世界 B 之间换人，X 操作近处开关，I 检查，R 重置当前关。旧关中任一角色掉出关卡都会重置两人和机关。
4. 先试一次示例。先让 A 走到虚桥前停下。按 Tab，镜头转到里世界的 B。让 B 向右跳上小平台，靠近开关按 X。再按 Tab 回到等在桥头的 A，走过桥进入出口。

### 从旧模板画一关

1. 打开 `res://levels/LevelTemplate.tscn`，立即用 **场景 → 场景另存为 / Save Scene As** 保存为 `res://levels/MyLevel.tscn`。检查当前标签名再开始编辑。模板本身兼作示例第二关。
2. 点场景树顶层节点，在 Inspector 改 **Level Title**。展开 **Surface** 和 **Inner**，各有自己的 **Terrain**。点世界节点旁的小眼睛，单独显示要画的世界。表地形为暖色，里地形为蓝色。编辑器里的眼睛方便作画，运行时始终从表世界开始。
3. 选中该世界的 **Terrain**，在底部 **TileMap** 面板的图块列表选中方块，选画笔，在中央画布左键绘制，右键擦除。每格 32 × 32，图块已有实体碰撞。想两边都有地面，在两个 Terrain 的相同格子各画一次。保留各层原配的 Tile Set。
4. 分别选 **Surface → A** 和 **Inner → B**，用移动工具（W）设置各自的出生点，脚底略高于所属世界的地面。保留两个节点的名称和父节点。位置用 Inspector 的 **Transform → Position** 微调。调玩家手感可改 **Run Speed / Jump Speed / Gravity**。Y 向下增加，根节点的 **Fall Limit** 应大于关卡最低可玩位置。
5. Ctrl+S 保存，F6 测试出生、跳跃和两侧地形。Tab 把键盘和镜头交给另一位角色。两人始终各自在本世界接受重力和碰撞，空中换人后，之前的角色会继续运动直到落地。

### 放置旧版开关与通路

在场景树先选 **Inner**，再从文件系统把 `components/Switch.tscn` 拖到 2D 画布。检查新实例在树中是否属于 Inner，若不属于，就在树中把它拖到 Inner 节点上。选实例根节点调参数，不需要打开组件文件。按相同方式在 **Surface** 放置 `Door.tscn`，让门的底边贴到地面。

| 组件 | 放置与参数 |
| --- | --- |
| Switch | **Channel** 填 `door_1`，**Reach** 是以像素计的操作距离。放在玩家能靠近处。 |
| Door | **Channel** 同样填 `door_1`。默认 **Solid When Powered** 关闭，通电后门变淡并可以穿过。 |
| Bridge | 放在断口，默认通电时才实心，长度 320 像素。与控制它的开关填同一个 Channel。 |
| Platform | 固定实体平台，适合布置跳跃落脚点。 |
| Exit | 金框是区域触发器。走入当前世界的金框会结束或进入下一关。 |

同一关内，相同 Channel 的所有开关共同翻转一个开/关值，所有对应的门和桥一起响应。不同关卡的通道互相独立，起始均为关闭。要删除机关，选场景树里的实例根节点按 Delete。要复制，选中实例按 Ctrl+D 再拖走。若要另做一套独立机关，给新开关和新门换相同的新名称。

### 调试与验收旧关

- 在 Godot 顶部 **调试 / Debug → 可见碰撞形状 / Visible Collision Shapes** 勾选碰撞显示，再按 F6。两个世界的物理形状都可能出现在调试叠图中，每个角色只与自己世界的实体碰撞。平时游玩可取消勾选。
- 游戏左上显示当前世界，靠近可用开关出现 X 提示。按 **I** 同时查看 A、B 坐标、各机关的名称、通道与实体状态。开关亮起但门没动时，先核对双方的 Channel 和门的 Solid When Powered。
- 验收自己的门：先在表世界碰到关着的门，在里世界拨动开关，切回表世界穿过门；按 R 应回到出生点，门再次挡路。把开关 Reach 调小，重新 F6，确认需要靠得更近。编辑关卡时改本地场景，运行中的 Remote 树供临时检查。

### 旧关串联、打包与回归

1. 保存新关后，打开上一关，选中属于某一世界的 **Exit**，在 **Next Level** 右侧点文件夹，选 `res://levels/MyLevel.tscn`。保存上一关，F6 从上一关走进出口验证。Next Level 留空表示通关。多个出口可选不同目的地。移动或改名目标文件后再检查这个路径。
2. 用同一版本框架的队友可以直接交换 `code/levels/MyLevel.tscn`。有自制图块、组件或素材时，一起提交依赖文件，并保留相对于 `code/` 的路径。建议每人编辑自己的关卡文件。
3. **图形化导出**：Godot 的 **项目 → 将项目打包为 ZIP / Pack Project as ZIP** 可以分享完整可编辑工程。收件人解压，导入其中的 project.godot，再打开目标关卡按 F6。
4. **指定分享包的默认起点**：Windows 下在仓库根目录打开 PowerShell，运行 `./code/tools/Export-Level.ps1 -Level MyLevel.tscn -OutZip ./MyLevel.zip`。选择一个尚不存在的输出文件。包内含工程、其他关卡和素材，以便串关；包内 F5 从指定关卡开始。源工程的入口不变。
5. 团队复测可用 Godot 命令行，在仓库根目录运行 `godot --headless --path code --fixed-fps 60 --script res://tests/playthrough.gd`。若 godot 不在 PATH，用本机 Godot 可执行文件路径替换它。

## 后续接手

关卡保存地形、出生点、机关实例和出口路径。公共组件在 `res://components/`，机制脚本在 `res://scripts/`。美术资源放 `res://assets/art/`，音乐放 `res://assets/music/`。以后添加标题界面，可把标题场景设为项目主场景，再由开始按钮加载首关；关卡仍可 F6 运行。入场动画可放在所属场景的 AnimationPlayer。Tab 是项目设置 **Input Map → turn** 的原型绑定，操作方式可在这里替换；更换后同步更新操作提示。

图块工具参考 [Godot 原生 TileMapLayer](https://docs.godotengine.org/en/4.6/classes/class_tilemaplayer.html)。
