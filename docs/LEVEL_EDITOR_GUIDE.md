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

模板里的 **Backdrop → Wall / Details** 可以分别画背景墙与透明挂饰，**InnerBackdrop** 放灵体一侧的背景。编辑器的格位、切侧预览和图集位置见[用拼件画普通房间](../art/design_for_agent.md#用拼件画普通房间)。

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

## 旧版 Relay 单场景原型

用 F6 打开 `res://levels/Relay.tscn` 试玩单场景版本。另存 `LevelTemplate.tscn` 可以继续制作旧关。每个世界用自己的 Terrain 与出生位置，根节点的 Fall Limit 应低于最低落脚处（Y 向下增加）。掉出关卡会重置两名角色和机关。

- 在一个世界放 Switch，另一个世界放 Door 或 Bridge，填写相同的 Channel。同通道的所有开关共同翻转状态。Door 默认通电放行，Bridge 默认通电承重。用 Reach 调整交互距离。
- Exit 的 Next Level 指向下一关，留空即结束。分享单关时一并带上依赖资源；指定启动关的打包示例为 `./code/tools/Export-Level.ps1 -Level MyLevel.tscn -OutZip ./MyLevel.zip`。
- 用 **调试 → 可见碰撞形状** 和 **I** 检查通道与实体状态，从关门、换侧拨动、回到表侧通行，一直试到按 R 复位。旧版回归命令为 `godot --headless --path code --fixed-fps 60 --script res://tests/playthrough.gd`。

图块工具参考 [Godot 原生 TileMapLayer](https://docs.godotengine.org/en/4.6/classes/class_tilemaplayer.html)。
