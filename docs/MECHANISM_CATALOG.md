# 《单人同行》 机关目录

本目录以 Room 为运行环境。`devices/` 指 `res://scenes/devices/`，`components/` 指共用组件目录。**样板**表示独立联调参考关 `RelayCircuit` 的路线实际用到，**组件**表示已有可配置实现，**组合**表示用多个现成组件实现，**计划**表示尚无对应行为。更换画面时保留逻辑使用的节点、组和脚本接口。

机关画笔、接线操作和随做练习见[关卡制作指南](LEVEL_EDITOR_GUIDE.md)。标记范围、接缝和实测流程见[制关规范](LEVEL_GENERATION_STANDARD.md)。

新增 13 项的机制、现有代码接入点和验收条件见[新增机关设计与实现参考](MECHANISM_EXPANSION.md)。按地图找用法和待绘部件见[逐房分配与美术清单](MECHANISM_ROOM_PLAN.md)。

| 机关 / 实现状态 | 操作与可观察结果 | Inspector 配置 | 所属世界、跨世界与跨房 |
| --- | --- | --- | --- |
| 活塞 / Piston | 通电沿指定方向推出整数格，断电缩回。可推人、推箱，遇到阻挡整组停住 | Direction、Travel Tiles、Speed、Channel | 移动头是实体，杆身表示行程。支持同侧挂载地刺 |
| 电梯 / Elevator | 与活塞共用直线运动、载人和遇阻处理，默认向上 | Direction、Travel Tiles、Speed、Channel | 两格宽的平台，可正接或反接 |
| 侦测器 / Detector | 角色进入无阻挡区域发信号，可包含箱子、隐藏图像、保持输出或只发一帧 | Size In Tiles、Accept Crates、Show Texture、Mode、Required Flag、Flag、Level Wide | 画笔可拖出矩形，默认只感应所属侧，可接其他触发器作为前置 |
| FloorDoor / 换层门 | 当前可控角色走进门框，直接进入下一层首房 | 楼层地图的 Next Floor 指向目标总图，门的原点贴地 | 拖到 Surface 或 Inner 的直接子节点，默认对所属侧生效。层内普通房间靠共边往返 |
| Portal / 显式特殊通道 | 靠近按 X，通过连接表检查后切房 | Caption、Reach；目标、入口、条件、淡入淡出在 Routes | 直接放入 Surface 或 Inner，默认仅该侧使用；特殊连接可读全关标记。普通房间通过共边自动往返 |
| Record / 样板 | 靠近交互，打开标题与正文，再按一次关闭 | Caption、Body、Pause Reading、Reach | 默认同侧，Rules 可改；文本内容随场景保存 |
| Lever、Button / 组件 | 拉杆在角色发力帧翻转标记；一次按钮在手指触键时置真，Token 用于拾取印记 | Flag、Level Wide、Kind、Reach | 可驱动另一侧；Level Wide 可被其他房间读取 |
| Plate / 样板 | 角色或指定类型箱子占用，写入标记。持续模式离开即释放，一次模式保持，翻转模式每次压下翻转 | Flag、Mode、Accept Player、Item Type | 两侧对象可经 Usable In 筛选；写入本房实时状态 |
| Door、Bridge、Platform / 样板或组件 | Door、Bridge 根据标记开闭实体；Platform 是固定落脚面 | 使用 `components/`；Channel、Solid When Powered，后者仅限门桥 | Solid In 决定谁碰得到；门桥可读本房或全关标记。将门或桥放在墙面或地面位置即可局部改变地形 |
| Crate / 样板 | 从侧面持续移动推动，上表面可站立，可保持压板 | Item Type、Push Speed；Rules 的 Solid In、Usable In | 默认所属世界。可把同一箱体配置为 B 推、A 搭乘，组件测试覆盖。离房后位置保持，R 可复位 |
| 尖刺 / Spikes | 本世界角色碰到刺尖附近的伤害区即在本房重生 | Direction、Travel、Period、Disabled By | 四向画笔可贴地、墙、顶。Travel 非零时沿设定坐标往复。可挂在同侧活塞或电梯上 |
| 钥匙＋锁 / 样板 | Token 将 Flag 置真；Door 或有条件出口读取它 | 不同钥匙用不同 Flag。多钥匙锁用 Logic 或 Recipe 汇总 | Token 可选 Level Wide；样板通行印记跨两个 Room 生效，不消耗 |
| 顺序、无序、计数收集 / 组件 | 拾取各有唯一 ID 的 Token。TurnRecipe 与全关标记计算输出，重复操作不重复计数 | Map/Recipes 中配置 Items、Output、Mode、Needed、Wrong Order；Collector 放在房中用 Output 显示进度 | 任一侧可收集，Token 均开 Level Wide。按序模式支持忽略错误或清空本组已有进度；计数模式在清单中任取 N 个 |
| 指定位置摆放 / 组合 | 多个 Plate 作插槽，各自只接受一种 Item Type。Logic 取各槽输出的 AND | Accept Player 关、持续模式、各槽不同 Flag；Logic 的 Inputs 与 Output | 同房可跨两侧；搬离即撤销。唯一性由作者设计箱子类型和槽位保证 |
| 激光发射器、反光镜、分光棱镜、激光接收器 | 金色铰链可按交互旋转，灰色固定镜引导光路。棱镜保留直射并增加反射 | Direction、Slash、Adjustable、Beam Range、Project To Inner、Cross Room、Neighbor Feed | 表侧光源默认在两侧分别发射。地形、箱子、镜子按光束所在侧求交。开启 Cross Room 后光束可以穿过两房的实际共边开口。在同一方向重遇同一镜面时终止该回路 |
| 跨世界环境映射 / 组合 | 表侧水位开关或数量收集输出 `filled`，里侧 Spikes 的 Disabled By 读它，危险区域熄灭 | 触发量来自 Recipe；表现先用区域透明度 | 可跨世界、跨房。组件测试用光线输入验证同一熄灭接口；没有流体模拟 |
| 弹簧、梯子、楼梯 | 普通弹簧接触后弹起。竖井弹簧可设为站稳后按跳跃发射。梯子按住跳跃上行，松开可下降 | Style、Lift Speed、Press To Launch、Ladder Tiles | 梯子的绘制与感应区一起按格延长。跨房梯子在共边两侧各放一段 |
| 逻辑组合 | 全部满足、任一满足或至少 N 个输入满足时输出 | Inputs、Output、Condition、Minimum Active | 输入可取反。实时压板、光线与保持式侦测器可组合，例如三项里任选两项 |
| 失效平台 / FadingPlatform | 首次踩到顶面后倒数，离开后继续；消失后等到冷却结束且区域空出再出现 | Contact Delay 默认 0.5 秒、Recovery Delay 默认 2 秒、Size In Tiles | 三种破碎组件都可按格放入任一侧，支持 Rules |
| 易碎地板 / FragileFloor | 首次踩到顶面后默认 0.5 秒碎裂，保持到复位 | Contact Delay、Size In Tiles | 单次拖出的整块一起碎 |
| 易碎墙壁 / FragileWall | 横向冲刺撞击侧面时立即碎裂，保持到复位 | Size In Tiles | 普通行走碰墙时保持实体 |
| 单向踏沿 / 地形 | 从下方跳穿，落在顶面后刷新冲刺 | 在表侧或里侧 Terrain 选择第二行的单向图块，也可用「TURN 机关 → 单向平台」按格绘制 | 改旧踏沿时选对应的 OneWayTerrain 图层。新画的格子直接进入 Terrain，支持撤销 |
| 水池／火池 | 进水信号保持时水位上升，水满后火池可安全通过。撤销供水后危险恢复 | Inlet、Fire、Cells、Fill Seconds | 在表、里同一处各画一个池子，连接同一进水拉杆。里侧实例勾选 Fire |
| 房间复位 | 任一角色死亡还原本房箱子、破碎件、镜向、移动机关、按钮及顺序进度，R 也可重试 | Respawn/A、Respawn/B | 只将驻房角色送回，其他房间取得的进度保留 |

电梯开启 **Shuttle** 会在两端停靠并往返。设置 **Channel** 后，井底发车需要供电，返程始终可以完成。侦测器开启 **Airborne Only** 可把空中经过的角色作为输入，用于第四层的换桥窗口。按序配方的 **Fault Flag** 在错序清空进度时置真，重新按中首项后清除，可连接塌板或闸门。

双侧联调参考关还可检查 Optic 的 Required Flag 和 Goal 的 Required Flag。前者限制旋转，后者限制结算。终端用 Logic 联合检查印记和实时光路。

## 主线可直接复用的机关

| 机关及实装房 | 配置方式 | 可观察的验收条件 |
| --- | --- | --- |
| 三档旋盘 · 2-09 平行光廊 | `TuningDial` 的 `contacts` 顺序填入零、一、二档触点，`paired` 读双侧匹配信号。里侧可指定 `face_art`。 | 旋一档就断开旧触点。两盘同为一档时用 Logic 锁存样本，然后检查表二、里零和样本。 |
| 限时开关 · 2-15 光栅小径 | `TimedSwitch.seconds` 设持续秒数，`required_flag` 接起跑授权，`flag` 接临时踏板和终点窗。 | 手碰开关后按物理时间倒计时。超时收板，返回起点可再次启动。复位清空计时。 |
| 双侧锚点 · 4-04 先送后接 | 两个持续型 Detector 关闭 `accept_crates`，填对应区域的 `anchor_art`。用 Logic 同时读取两侧的占用状态。 | 两侧同时占用才建立配对。维持端离开后，平台随实际行程退回。 |
| 移动墙、巡检车 · 3-18、3-19、4-06 | 直线机关的 `home_contact` 和 `end_contact` 对应两端；`brake_channel` 可令车原地停车，`index_contact` 检查距中位线半格的范围。移动墙可指定 `panel_art`。 | 墙碰到异物卡住时不会伪报到站。要验收中途停车，同时读取中位触点和抱闸信号。 |
| 换轨销、检修钥匙 · 3-05、1-12 | Token 的 `required_flag` 可接远端到站。一次性可携带件勾选 `show_only_when_available`。有完整动作帧的拾取物填 `pickup_art`，锁座填 `button_art`。 | 拔销、插座、空横车回库是三个独立条件。拿到钥匙后，玩家仍要抵达锁座亲自开锁。 |

## 三种联动的区别

| 类型 | 制作与验收 |
| --- | --- |
| 压板开门 · 样板已实现 | 同房的里侧 Plate 写 `weight`，表侧 Door 的 Channel 读 `weight`。观察压板占用变化和门的通行状态。 |
| 共用箱体 · 组件已实现 | 一个 Crate 的 Solid In 允许两侧承重，Usable In 允许指定一侧推动。观察 B 推动同一箱体时 A 的搭乘状态。 |
| 封装件双向传力 · 计划 | 设定中，表侧滑台与里侧锚点各有位置和行程。预期验收是卡住一端后，再推动另一端，两端的可移动行程随之受限。配对设定见[世界观架构](世界观架构.md)，在剧情关中的演出和组合方案见[剧情关设计](游戏剧情.md#三剧情关设计)。 |

## 已留出接口的方向

| 项目 / 状态 | 未来接入点与验收 |
| --- | --- |
| 多段移动路径 / 计划 | 当前电梯支持四方向单段直线往返。 |
| 跨房光路 / 按分支核对 | 当前 `test` 的发射器在本房查找光学件。要让邻房机关响应，接收器可用 Level Wide 输出标记。设计光束穿过接缝前，先核对目标分支是否提供对应组件和测试。 |
| 成组显现 / 计划 | 茶水间已有首次出窍门控和落点。按运行时标记成组改变地形、碰撞和交互需要另行接入。 |
| 房内多检查点 / 计划 | 已有每房双重生标记和正篇楼层存档。房内多点的激活顺序、死亡选点和回退策略仍待定义。[出口与保存边界](LEVEL_GENERATION_STANDARD.md#出口与保存边界) |
| 入场动画与特殊转场 / 部分 | 已有瞬切、淡入淡出、期间锁定控制。可从 Room 的转场逻辑增加类型。 |

新增交互件的最小接口是场景根节点有 `caption`、`reach` 和 `use(room)`；可选 `can_use()` 决定是否可操作。被动触发器实现 `sample(room)`，条件输出实现 `evaluate(room)`。通过 `room.write_flag(key, value, level_wide)` 或约定的本房输出传递状态。现有组件可以在 Inspector 中组合，新增一种尚无对应行为的机关才需要 GDScript。
