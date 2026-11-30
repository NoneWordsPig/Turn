# 《单人同行》 关卡生成规范

本文以 Godot 4.6.3 和 GDScript 为基准，`res://` 指仓库的 `code/`。从 `res://scenes/rooms/RoomTemplate.tscn` 复制一面，用内部 Demo 的 `res://scenes/levels/RelayCircuit.tscn` 和 `res://resources/RelayCircuit.tres` 参考一关的结构。正篇的叙事阶段和玩家已掌握的能力见[游戏剧情](游戏剧情.md)，区域制作规则和素材规格分别见[世界规则](rules_for_agent.md)与[美术绑定指南](../art/design_for_agent.md)。

## 先写玩家要发现的规则

每个游戏关用一句可验证的话说明玩家要发现或运用的规则，再写清可观察线索、能尝试的动作和预期结果。制作正篇时注明所在阶段与可用能力；承担首次揭示、关键档案或过场时，附对应的剧情关编号和触发条件。剧情编号用于叙事编排，实际房间数量与 Level 分组按布局确定。

## 一关与一面

当前可玩正篇采用 `floors/story/{living,lab,storage,return_lab}/Chapter.tscn`，各层的 `Map.tres` 声明首房、切换条件及 Next Floor。十间剧情房共边拼接，跨层交互播放分镜并进入配置的下一层。手作起步模板仍在 `floors/01_living` 至 `04_lab_return`，可复制模板继续编辑。

F5 启动 `res://main_menu/MainMenu.tscn`。新建游戏进入生活区手作房，再依次进入实验区、仓库区和异变实验区。继续与载入使用存档里的楼层总图路径，由总图按 Map / First Room 初始化双角色与首房。添加可存档的正篇楼层时，在 `res://main_menu/game_session.gd` 的 `FLOOR_NAMES` 登记总图和显示名称，跨层连接仍配置在地图的 Next Floor 或跨 Level Route。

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

直接把参与机制的物件放在 Surface 或 Inner 的**第一层子节点**，保留模板的结构和角色组。世界容器保持原点与单位缩放。样板从开局载入肉身 A 和灵 B，各有独立的坐标、速度、碰撞与朝向。Tab 交接输入和镜头，未受控侧仍会落地。整个 Level 复用首房的 A、B。RelayCircuit 等独立联调样板分别追踪两人，允许一人留在原房间压板。机制主线中，A 越界时会把同处原房的 B 带到目标房的 Entries/Start/B。B 可独自探路，A 保持原位。

**剧情版同行。** 首次出窍在茶水间读工单并对镜后开放，灵从肉身的位置出发。房内换侧保留各自位置和碰撞，表侧呈现肉身和表侧实体，里侧可以看见肉身留在原位的轮廓。共享滑台在两侧各呈现本侧外壳。四张正篇总图为水平共边，只有受控角色能发起换房。领路者跨缝后保留动量，另一位落到新房来向一侧的 `Entries/West/A、B` 或 `Entries/East/A、B`。折返同理。配置特殊通道时使用目标入口的一对标记。给两个落点各留一块本侧安全实地，避开门叶、箱体、坑和移动危险区。压板要持续承重时用箱体留重。

角色默认只和所属世界的实体碰撞。表侧默认只显示表物件，里侧显示里物件和表侧的半透明轮廓。轮廓不能自动承重或交互。特殊物件可添加名为 `Rules` 的 Rules.tscn 子节点，按[场景与世界规则](rules_for_agent.md#两侧场景与碰撞)设置覆盖项。物理层 1、2、4 对应表、里、角色。Solid In 作用于地形或物理实体；区域危险物、压力板根据 Usable In 判断受影响者。在表里都能承重的箱子可让 A 站在箱上，由 B 推动；箱子自身仍在所属世界的地形上运动。

## 出口与保存边界

普通接缝用运动方向上的碰撞体前缘检测。进入相邻 Room 时，Level 更新角色所属房间并发出 `room_entered(actor, previous, destination)`。当前受控角色的进入事件驱动 HUD 与镜头切换；另一角色的进入事件仅更新其归属。房间场景常驻，箱子和压板可以继续参与物理。需要监听普通房间进入时，可连接这个信号。

设计跳跃距离时按每次离地最多一次水平冲刺计算。换人、撞墙或经过接缝均不会返还次数，落地或落上可站立的平台才恢复（出生和重生带满次数）。

**房间构图。** Bounds 也决定镜头取景。正常行走时画面限制在当前 Room 内，角色可在画面中段自由移动，接近接缝时会走向屏幕边缘。受控角色越过共边后，镜头默认用 0.28 秒滑入邻房，角色和机关默认暂停 0.34 秒。恢复时保留原有位置、速度与冲刺状态。Tab 换人直接取景目标角色的房间。所有 Room 共用 1× 镜头倍率。若房间宽度或高度小于视口，对应轴居中，超出 Bounds 的区域用深色遮住。F6 单测 Room 可查看此构图，测试滑屏需从 Level 启动。

普通拼接的 Routes 留空。共边并不挖通墙壁，地形应在接缝对齐，或在上下两侧画出可落下／爬出的缺口。仅当设计明确要求传送或切换整关时使用 Portal。特殊通道的一条 TurnRoute 使用六项数据：Source Room、Exit Id、Target Room、Entry、Required Flag、Transition。Exit Id 是源房间 Portal 的节点名；Entry 是目标房间 Entries 中的一组标记。Required Flag 留空即自由通行。进入另一 Level 的入口场景时勾 Next Level，新关重新建立进度。往返需要两条边，同一源出口只配一条。Room 的 Preview Map 仅为 F6 提供默认上下文，同一 Room 可由不同 Level 的映射表复用。

| 事件 | 角色位置 | 机关状态 |
| --- | --- | --- |
| Tab | 各自继续在本世界运动 | 同房间保持 |
| 死亡／越过 Fall Limit | 画面渐暗至全黑时，仅死亡者回本房 Respawn 的对应标记并清空运动；黑场停留后渐亮 | 默认保持；Crate、Plate、Lever/Token 的 Reset On Death 可选择恢复。持续压板按当前占用重新求值。 |
| 穿过共边 | 正篇两人同行，领路者保留动量，同行者在来向入口落脚。独立样板分别追踪角色 | 所有房间常驻，箱子与压板保持当前状态 |
| R 重开当前房 | 本房内的角色回 Start，别房角色保留位置 | 本房机关复位，关卡标记保留 |
| F4 重开当前 Level | 回本层首房 Start | 清除本层机关、标记和临时记录，保留磁盘上的楼层检查点 |
| 进入正篇新楼层 | 由目标 Level 初始化首房 Start | 新楼层建立初始状态，并将总图路径写到当前存档位 |
| 继续游戏／载入游戏 | 回存档楼层的首房 Start | 按该层初始状态重建机关；层内走位、机关和临时标记在本次游玩中保存在内存 |

只有从标题进入的正篇会更新存档。直接 F6 试玩总图、单房或旧样板使用临时进度。存档文件为 `user://slot_1.cfg` 至 `slot_3.cfg`，设置保存在 `user://settings.cfg`。存档在目标 Level 成功初始化后写入；写入失败可从暂停菜单重试。

重生标记仅编辑器可见。放在对应世界有地面、人体不嵌墙且不重叠危险物的位置。入口可以靠门，重生点应落在该面可恢复操作的位置。

## 机关连接

触发者产生布尔标记，条件读取标记，Door/Bridge 等输出消费标记。拉杆、印记、光线接收器可选 Level Wide；持续重量和插槽默认在房间内求值。匹配按标记名，跨世界无需额外连线。给每个实时标记指定一个写入者；多个输入先经 Logic 合成新标记。收集次序、数量及错误策略放在地图的 Recipes。机关参数和可用组合见 [机关目录](MECHANISM_CATALOG.md)。

## 音效触发与验收

有音效反馈的动作和机关应记录事件 ID、备选编号、发声对象、触发条件和可听侧。循环声还需记录停止条件。源 WAV 在 `music/sfx/`，正式关使用导入到 `code/assets/audio/sfx/` 的副本。接入步骤见 [关卡制作指南](LEVEL_EDITOR_GUIDE.md#为角色和机关接入音效)，事件和时长查 [音效接入指引](../music/for_agent.md)。

- **单次事件。** 按成功执行的动作、实际碰撞或状态变化触发。验收时分别试短按、长按、无效操作和状态反向，确认一次有效变化只播一次。跨侧联动时分别核对操作件声和响应机关声，门桥的声音跟随通路实际变动。
- **动画时长。** 滑门、伸缩桥和按钮按当前动画帧数与帧率核对时长。滑门 6 帧、20 FPS 时用 300 毫秒的声音。机关中途反向时，结束旧的过渡声并启动新方向的声音。
- **持续事件。** 受力、移动、通电或预警时，根据实际状态开始或结束循环。加载、回房和复位时先对齐机关状态，再更新播放。验收时检查在离场、死亡或重开后，上一状态的循环声是否已经清理。
- **实机范围。** 单房验角色动作与机关反馈，从完整 Level 验换侧和跨房。需要对照已定稿音效时，用 `test` 分支的八房间 `AudioLab` 和它的回归脚本。

## RelayCircuit 内部样板拓扑

样板验证跨世界状态联动。B 看见表侧门的轮廓，把箱子短暂推上里侧踏板时，门的轮廓变淡。把箱子留在板上再换回 A，就能通过门口。此参考关可在编辑器按 F6 独立运行。正篇使用四个剧情总图，各层的出口在满足条件后播放分镜，最后按本层 Map 的 Next Floor 前往下一总图。

| 接缝 | 玩家走法 |
| --- | --- |
| 中庭右 ↔ 配重间左 | 两侧地面世界高度均为 352，沿同一地面直接往返 |
| 终端室右 ↔ 观察廊左 | 两侧地面世界高度均为 576；终端门需要印记与校准光束同时有效 |
| 中庭下方与终端室上方（西缺口） | 可从中庭落下。由终端室跳上三级单向踏板，顶面世界高度依次为 512、448、384，最后向左跳上中庭地面。 |
| 配重间下方与观察廊上方（东缺口） | 从印记右侧落入观察廊，可向西进入终端室。 |

配重间的实例参数可直接复核：Inner/Ballast 是箱子，Inner/Pad 接受 `box`、不接受玩家，持续写房间标记 `weight`；Surface/Shutter 通电消失。A 在门后操作 Stamp，将 `seal` 写到关卡范围。B 在取得印记后才可转动棱镜，将光束送入右方接收器并持续写入全关标记 `calibrated`。终端的 Logic 同时检查 `seal` 和 `calibrated`，输出 `ready` 驱动门与结算点。Recipe / Collector 就地显示两项进度。观察廊里侧拉杆可接通表侧检修桥并解除地刺，东井另有弹簧。取得印记后，里侧可用终端检修通道返回中庭。单独 F6 终端室时门默认关闭，需从样板 Level 进入验证解锁。

## 每关提交前的验收

正篇回归从独立培养室开始，真实移动和交互走到登艇口。运行 `godot --headless --path code --fixed-fps 60 --script res://tests/campaign_playthrough.gd`。结构检查对四个 `res://floors/story/<楼层>/Map.tres` 分别运行 validate_level。

1. 提交一张房间平面图，列出共边开口、地面高度、回程、单向通道和例外传送。确认至少一条完整解法和可能绕过门的路径。剧情关另验首次揭示、关键记录与过场在指定阶段触发。
2. 单独 F6 所有新增 Room。按当前阶段的可用能力测试 A、B 的出生、移动、切换和失败复位。检查撞墙、错误侧交互、未控角色的落点，以及 R 后能否继续。
3. 从仓库根目录运行 `godot --headless --path code --script res://tests/validate_level.gd -- res://resources/<Level>.tres`。检查房间、出口 ID、双入口标记、重生点、标记来源和连接关系上的可达性。几何共边只是结构可达，实际开口、落脚、可跳高度和机关解法需试玩。完全没登记的孤立文件需对照作者的房间清单人工检查。
4. 打开目标 Level 后按 F6，从该关首房实走线索、试验和通关路线。F5 从标题进入正篇；验证跨层时经过 FloorDoor，回标题后用原存档载入目标层首房。验证按设计应能双向通行的接缝和竖井，检查至少一个未满足条件的尝试或绕路反例，再测死亡、R、F4 的保存边界。
5. 有音效变更时，按[音效触发与验收](#音效触发与验收)检查实际触发、动画收尾和循环停止，附上选用的事件 ID 和备选编号。
6. 附运行方式、实测结果、尚未验证项及 changelog 条目。样板的输入回放在 `tests/circuit_playthrough.gd`，扩展机关检查在 `tests/room_devices.gd`，旧关回归在 `tests/playthrough.gd`。
