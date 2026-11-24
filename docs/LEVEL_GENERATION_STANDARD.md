# TURN 关卡生成规范

本文以 Godot 4.6.3 和 GDScript 为基准，`res://` 指仓库的 `code/`。从 `res://scenes/rooms/RoomTemplate.tscn` 复制一面，用内部 Demo 的 `res://scenes/levels/RelayCircuit.tscn` 和 `res://resources/RelayCircuit.tres` 参考一关的结构。正篇的叙事阶段和玩家已掌握的能力见[游戏剧情](游戏剧情.md)，区域制作规则和素材规格分别见[世界规则](rules_for_agent.md)与[美术绑定指南](../art/design_for_agent.md)。

## 先写玩家要发现的规则

每个游戏关用一句可验证的话说明玩家要发现或运用的规则，再写清可观察线索、能尝试的动作和预期结果。制作正篇时注明所在阶段与可用能力；承担首次揭示、关键档案或过场时，附对应的剧情关编号和触发条件。剧情编号用于叙事编排，实际房间数量与 Level 分组按布局确定。

## 一关与一面

正篇使用 `floors/01_living`、`02_lab`、`03_storage`、`04_lab_return` 四份独立布局。第四份承载异变实验区和尾声。每层内部按共边设计双向通路，层与层由作者放置的 FloorDoor 和地图配置的 Next Floor 连接。新增正篇房间时从本层起步房另存副本，以继承本层的 Preview Map。

Level 是一张连续的 2D 地图。把 Room 场景作为 Level 根节点的直接子节点摆放。Room 的 Position 加上本地 Bounds 决定其地图矩形；矩形共边且地形留有开口，角色即可沿原速度穿越。可以左右并排、上下堆叠，也可让一个长房间连接几个短房间。每个 Room 仍可独立 F6。两侧地形共用坐标系，图块每格 32 像素。

| 文件 | 作者负责填写的内容 |
| --- | --- |
| `scenes/levels/<Level>.tscn` | 根节点使用 `level_start.gd`，Map 指向本关独有的 TurnLevelMap。 |
| `resources/<Level>.tres` | Layout 指回 Level 场景，First Room 指首房；Recipes 为可选收集规则，Routes 仅登记特殊传送。 |
| `scenes/rooms/<Room>.tscn` | 从模板另存，填写 Title、Preview Map、Fall Limit、Ghost Alpha，绘制地形并摆放组件。多人同时做关可用 `rooms/<Level>/` 子目录。 |
| `scenes/devices/`、`components/` | 前者是新 Room 装置。两代共用后者的 Player、Door、Bridge、Platform；旧 Switch、Exit 配套旧关脚本。 |
| `scripts/rooms/`、`assets/` | 公用行为在脚本中。美术、声音、字体分别放 art、audio、fonts；原图块保留在 assets/tiles。 |

场景文件与机关节点用描述性的 PascalCase，如 Counterweight、Ballast。Room ID 是完整场景路径。机关 ID 是当前房间内唯一的节点名。文本标题可以使用中文；改标题不会改变连接。新关的状态名建议用 `关卡英文简名_含义`，例如 `vault_permit`。本地和关卡标记避免同名，本地值优先读取。

新手作房与 RoomTemplate 默认 32 × 18 格（1024 × 576 像素，16:9），可在根节点的 Size In Tiles 修改宽高。既有四房样板沿用 24 × 12 格。本地 Bounds 从 (0,0) 起算，每个房间单独保存为一个 .tscn；地形、机关和重生点在房间文件里修改，Level 文件负责场景实例的排列。

## Room 场景契约

```text
Room (Node2D, room.gd)
├─ Surface (Node2D)
│  ├─ Terrain (TileMapLayer, Surface.tres)
│  ├─ A (Player 实例，组 room_actors)
│  └─ Shutter、入口物件等
├─ Inner (Node2D)
│  ├─ Terrain (TileMapLayer, Inner.tres)
│  ├─ B (Player 实例，组 room_actors)
│  └─ Ballast、Pad 等
├─ Entries (Node2D)
│  ├─ Start (Node2D) → A、B 两个 Marker2D
│  └─ 自定义入口 → A、B 两个 Marker2D
├─ Respawn (Node2D) → A、B 两个 Marker2D
└─ HUD (CanvasLayer) → Status、Reader/Text、Curtain
```

直接把参与机制的物件放在 Surface 或 Inner 的**第一层子节点**，保留模板的结构和角色组。世界容器保持原点与单位缩放。样板从开局载入肉身 A 和灵 B，各有独立的坐标、速度、碰撞与朝向。Tab 交接输入和镜头，未受控侧仍会落地。整个 Level 复用首房的 A、B。正篇首次出窍的控制门槛依剧情配置，仍需接入。谁穿过边界，谁进入邻房；另一位可继续在原房间运动、操作机关或留在压板上。Tab 将镜头交给该角色所在房间。

角色默认只和所属世界的实体碰撞。表侧默认只显示表物件，里侧显示里物件和表侧的半透明轮廓。轮廓不能自动承重或交互。特殊物件可添加名为 `Rules` 的 Rules.tscn 子节点，按[场景与世界规则](rules_for_agent.md#两侧场景与碰撞)设置覆盖项。物理层 1、2、4 对应表、里、角色。Solid In 作用于地形或物理实体；区域危险物、压力板根据 Usable In 判断受影响者。在表里都能承重的箱子可让 A 站在箱上，由 B 推动；箱子自身仍在所属世界的地形上运动。

## 出口与保存边界

普通接缝用运动方向上的碰撞体前缘检测。进入相邻 Room 时，Level 更新角色所属房间并发出 `room_entered(actor, previous, destination)`。当前受控角色的进入事件驱动 HUD 与镜头切换；另一角色的进入事件仅更新其归属。房间场景常驻，箱子和压板可以继续参与物理。需要监听普通房间进入时，可连接这个信号。

设计跳跃距离时按每次离地最多一次水平冲刺计算。换人、撞墙或经过接缝均不会返还次数，落地或落上可站立的平台才恢复（出生和重生带满次数）。

**房间构图。** Bounds 也决定镜头取景。正常行走时画面限制在当前 Room 内，角色可在画面中段自由移动，接近接缝时会走向屏幕边缘。受控角色越过共边后，镜头默认用 0.28 秒滑入邻房，角色和机关默认暂停 0.34 秒。恢复时保留原有位置、速度与冲刺状态。Tab 换人直接取景目标角色的房间。所有 Room 共用 1× 镜头倍率。若房间宽度或高度小于视口，对应轴居中，超出 Bounds 的区域用深色遮住。F6 单测 Room 可查看此构图，测试滑屏需从 Level 启动。

普通拼接的 Routes 留空。共边并不挖通墙壁，地形应在接缝对齐，或在上下两侧画出可落下／爬出的缺口。仅当设计明确要求传送或切换整关时使用 Portal。特殊通道的一条 TurnRoute 使用六项数据：Source Room、Exit Id、Target Room、Entry、Required Flag、Transition。Exit Id 是源房间 Portal 的节点名；Entry 是目标房间 Entries 中的一组标记。Required Flag 留空即自由通行。进入另一 Level 的入口场景时勾 Next Level，新关重新建立进度。往返需要两条边，同一源出口只配一条。Room 的 Preview Map 仅为 F6 提供默认上下文，同一 Room 可由不同 Level 的映射表复用。

| 事件 | 角色位置 | 机关状态 |
| --- | --- | --- |
| Tab | 各自继续在本世界运动 | 同房间保持 |
| 死亡／越过 Fall Limit | 仅死亡者回本房 Respawn 的对应标记，清空运动 | 默认保持；Crate、Plate、Lever/Token 的 Reset On Death 可选择恢复。持续压板按当前占用重新求值。 |
| 穿过共边 | 两人各自保留世界坐标、速度与朝向 | 所有房间常驻，箱子与压板保持当前状态 | 
| R 重开当前房 | 本房内的角色回 Start，别房角色保留位置 | 本房机关复位，关卡标记保留 |
| F4、进入新 Level、结束进程后重玩 | 回首房 Start | 清除本次 Level 的进度。此版进度在内存中。 |

重生标记仅编辑器可见。放在对应世界有地面、人体不嵌墙且不重叠危险物的位置。入口可以靠门，重生点应落在该面可恢复操作的位置。

## 机关连接

触发者产生布尔标记，条件读取标记，Door/Bridge 等输出消费标记。拉杆、印记、光线接收器可选 Level Wide；持续重量和插槽默认在房间内求值。匹配按标记名，跨世界无需额外连线。给每个实时标记指定一个写入者；多个输入先经 Logic 合成新标记。收集次序、数量及错误策略放在地图的 Recipes。机关参数和可用组合见 [机关目录](MECHANISM_CATALOG.md)。

## RelayCircuit 内部样板拓扑

样板验证跨世界状态联动。B 看见表侧门的轮廓，把箱子短暂推上里侧踏板时，门的轮廓变淡。把箱子留在板上再换回 A，就能通过门口。样板用于制作和回归，正式版从正篇进入。

| 接缝 | 玩家走法 |
| --- | --- |
| 中庭右 ↔ 配重间左 | 两侧地面世界高度均为 352，沿同一地面直接往返 |
| 终端室右 ↔ 观察廊左 | 两侧地面世界高度均为 576；终端室内部的实体门需要印记 |
| 中庭下方与终端室上方（西缺口） | 可从中庭落下。由终端室跳上三级单向踏板，顶面世界高度依次为 512、448、384，最后向左跳上中庭地面。 |
| 配重间下方与观察廊上方（东缺口） | 从印记右侧落入观察廊，可向西进入终端室。 |

配重间的实例参数可直接复核：Inner/Ballast 是箱子，Inner/Pad 接受 `box`、不接受玩家，持续写房间标记 `weight`；Surface/Shutter 通电消失。A 在门后操作 Stamp，将 `seal` 写到关卡范围。离开配重间后箱子仍在板上，终端室的门可读取关卡标记 `seal`。单独 F6 终端室时门默认关闭，需从样板 Level 进入验证解锁。

## 每关提交前的验收

1. 提交一张房间平面图，列出共边开口、地面高度、回程、单向通道和例外传送。确认至少一条完整解法和可能绕过门的路径。剧情关另验首次揭示、关键记录与过场在指定阶段触发。
2. 单独 F6 所有新增 Room。按当前阶段的可用能力测试 A、B 的出生、移动、切换和失败复位。检查撞墙、错误侧交互、未控角色的落点，以及 R 后能否继续。
3. 从仓库根目录运行 `godot --headless --path code --script res://tests/validate_level.gd -- res://resources/<Level>.tres`。检查房间、出口 ID、双入口标记、重生点、标记来源和连接关系上的可达性。几何共边只是结构可达，实际开口、落脚、可跳高度和机关解法需试玩。完全没登记的孤立文件需对照作者的房间清单人工检查。
4. 打开目标 Level 后按 F6，从该关首房实走线索、试验和通关路线。F5 从手作生活区进入。验证按设计应能双向通行的接缝和竖井，检查至少一个未满足条件的尝试或绕路反例，再测死亡、R、F4 的保存边界。
5. 附运行方式、实测结果、尚未验证项及 changelog 条目。样板的输入回放在 `tests/circuit_playthrough.gd`，扩展机关检查在 `tests/room_devices.gd`，旧关回归在 `tests/playthrough.gd`。
