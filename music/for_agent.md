# 《单人同行》 音效接入 · Agent 指引

## 正篇楼层音乐与动作声

机制主线总图与剧情版章节的 Music 节点都使用 `floor_music.gd`，并按分区共用一份 `res://floors/story/<区>/Score.tres`。三首非循环 MP3 由曲单的 **Tracks** 指定。生活区、实验区1、仓库区、实验区2 依次对应 `res://assets/audio/bgm/` 下的 `living`、`lab`、`storage`、`return_lab`。换房与交接共用播放器。初次等待和曲间等待均按可游玩的时间计算，最后一首自然结束也会重新抽取等待时间。[楼层曲目表](README.md#楼层-bgm)

从仓库根运行 `python -B code/tools/sync_story_media.py` 同步背景、分镜、角色 WAV、楼层和片尾 MP3。更换楼层曲目文件名时更新对应曲单的 **Tracks**。片尾播放器使用 [`Memory.tscn`](../code/floors/story/Memory.tscn) 的 **EndingMusic**。导入后运行 `godot --headless --path code --fixed-fps 60 --script res://tests/chapter_music.gd`，检查四个曲池、静默间隔及轮换。

角色实例的 Sounds 是位置声源。跑步按实际地面位移累计脚步；蹲走减小音量。起跳、落地、冲刺启动、自然收势及撞墙分别由物理事件触发。推箱开始、持续顶住和脱手共用推拉源目录；箱体起滑与停滑由箱子发声。表里交接声从新受控角色发出，重生从重生流程触发。梯子按实际攀过的距离发声。检查连续推进、顶墙和松开三种节奏，并在暂停与读档后复听。

## 路径和素材契约

| 用途 | 路径 |
| --- | --- |
| 源素材与发布范围 | `music/sfx/`，本次定稿来自 `test` 的 `918dc3b` |
| 正式关运行资源 | 按项目约定导入 `code/assets/audio/sfx/`，并由实际关卡绑定 |
| Godot 试听关与试听副本 | [`code/tests/audio-binging/`](../code/tests/audio-binging/)，试听副本位于其 `audio/` 下 |
| 美术动作测试 | [`code/tests/art_binding/`](../code/tests/art_binding/) |

- 事件 ID 取相对 `music/sfx/` 的目录，格式是 `character/<动作>/<触发态>` 或 `mechanisms/<机关>/<触发态>`。例如 `mechanisms/sliding_door/opening`。用事件 ID 和备选号做绑定与记录。
- 单条素材使用触发态命名，例如 `takeoff.wav`。多条素材用连续的 `备选1.wav`、`备选2.wav` 等。默认选备选 1，试听关的选音针对当前事件生效。
- WAV 采用 44.1 kHz、16 位单声道 PCM。一次性音效和每个循环单元上限均为 400 毫秒。转身和跑停保持静音，用 `.gitkeep` 保留两个末级目录。
- 发布源库通过路径同步 `music/sfx/`。分支切换、范围核对与提交步骤见 [音效库说明](README.md#将定稿同步到音乐分支)。

## 参考关的接线实例

| 可听事件 | 触发点与验收 |
| --- | --- |
| 踏板、滑门、桥、地刺 | 踏板根据实际占用播放压下或释放。接收机关等本身状态生效才播放打开、关闭、伸缩或收刺声。门被角色挡住时，声音等待碰撞许可。持续站在板上只听到一次切换。 |
| 拉杆、镜面、棱镜、光接收器 | 拉杆按最终旗标选择开关声。镜面与棱镜用旋转卡位声，接收器按光路从暗到亮或从亮到暗播放。关卡载入时直接显示初态。 |
| 箱子 | 连续产生水平位移时触发一次起滑，停止位移后触发停滑。顶墙时保持姿势，松开再推时重新判定。 |
| 档案 | 纸张浮现与收起分别使用 `record/open`、`record/close`。声音在界面居中，读长文翻页时保持安静。 |

以上事件从 `music/sfx/mechanisms/<机关>/<状态>/` 选单一 WAV 或备选 1，再由打包脚本复制到 `code/assets/audio/sfx/mechanisms/<机关>/<状态>/cue.wav`。机关用位置声源，受可见性、距离和主音量影响。试音时在同房切换两侧，再从相邻房远离发声点，核对触发次数和衰减。

## 实机触发

| 事件 | 播放时机 |
| --- | --- |
| `character/running/footstep` | 角色着地移动并达到步距才触发。蹲走复用当前备选，实机再降 6 dB。在默认全速时，跑步约每 0.22 秒一步，蹲走约每 0.41 秒一步。 |
| `character/jumping/takeoff` 与 `land` | 物理接受起跳时播气流声，离地后首次接地时播落地声。 |
| `character/dashing/` | 冲刺成立时播启动，结束时按实际结果播自然收势或撞墙。 |
| `mechanisms/button/` 与 `pressure_plate/` | 手指触点或板面被压实后播 `press`，机关弹起时播 `release`。手按按钮与脚踩压板使用各自的事件。 |
| `character/pull_push/` 与 `mechanisms/crate/` | 抓握、施力受阻、松手分别播 `grip`、`effort`、`release`。箱体开始水平移动时播 `slide_start`、启动 `slide_loop`。停住时结束循环并播 `slide_stop`。 |
| `mechanisms/lever/` 与光学件 | 拉杆标记翻转后播 `switch_on` 或 `switch_off`，并按握把运动与角色朝向选择单次推或拉。手动转动镜面或棱镜时播对应的 `rotate`，接收器亮起和熄灭单独触发。 |
| 对应过渡的滑门、伸缩桥与跳板 | 实际开启、关闭或回弹时触发。滑门反向时停止旧的过渡声，换播新方向。 |

一次性过渡按 **动画帧数 ÷ FPS** 计算音效时长。滑门 6 帧 ÷ 20 FPS 对应 300 毫秒，动画与声音同时起播，声音末段留给到位。伸缩桥的 5 帧 ÷ 18 FPS 对应约 278 毫秒。回归允许的时长差异为 1/60 秒。

`*_loop` 和 `mechanisms/fragile_floor/warning` 是持续事件。按实际状态启动和停止，每个发声实例独立控制。运动、通电、受力或预警结束时停止对应循环，离场或房间复位时清理已启动的循环。

## 回归与重新生成

从仓库根目录运行 `python -B music/tools/build_sfx.py` 校验源库和试听副本，需要 Python 和 NumPy。以下两条 Godot 命令用于 AudioLab 的历史定稿版本，当前工程的兼容情况见 [AudioLab 说明](../code/tests/audio-binging/README.md)。

```powershell
godot --headless --path code --script res://tests/validate_level.gd -- res://tests/audio-binging/AudioLab.tres
godot --headless --path code --fixed-fps 60 --script res://tests/audio-binging/audio_playthrough.gd
```

生成器的默认模式校验文件数量、PCM 规格、时长、循环接缝及两套 WAV 是否一致。需要按合成配置重生成源 WAV 和试听副本时传入 `--write`。定稿的结构校验为 0 项错误，回放覆盖八房间和全部 71 个可播放事件，包含按压与释放、拉杆和光学件的单次推拉、箱子的抓握和滑动。

## 素材与时长

以下是本次定稿的完整清单。时长为每条 WAV 的标称值，循环事件标注的是循环单元的时长。

| 事件路径 | 每条时长（毫秒） | 文件数 | 播放方式 |
| --- | ---: | ---: | --- |
| `character/climbing/ladder_step` | 86 | 2 | 单次 |
| `character/climbing/rope_grip` | 104 | 1 | 单次 |
| `character/control_handoff/to_inner` | 184 | 2 | 单次 |
| `character/control_handoff/to_outer` | 184 | 2 | 单次 |
| `character/dashing/recover` | 67 | 1 | 单次 |
| `character/dashing/start` | 150 | 1 | 单次 |
| `character/dashing/wall_hit` | 96 | 3 | 单次 |
| `character/jumping/land` | 100 | 3 | 单次 |
| `character/jumping/takeoff` | 100 | 1 | 单次 |
| `character/pull_push/effort` | 134 | 1 | 单次 |
| `character/pull_push/grip` | 80 | 1 | 单次 |
| `character/pull_push/release` | 72 | 1 | 单次 |
| `character/respawn/return` | 225 | 2 | 单次 |
| `character/running/footstep` | 112 | 4 | 单次 |
| `mechanisms/breakable_wall/break` | 278 | 3 | 单次 |
| `mechanisms/breakable_wall/crack` | 89 | 2 | 单次 |
| `mechanisms/bridge/deploy` | 278 | 2 | 单次 |
| `mechanisms/bridge/retract` | 278 | 1 | 单次 |
| `mechanisms/button/press` | 125 | 2 | 单次 |
| `mechanisms/button/release` | 125 | 2 | 单次 |
| `mechanisms/collector/complete` | 256 | 2 | 单次 |
| `mechanisms/collector/wrong_order` | 168 | 2 | 单次 |
| `mechanisms/coupled_anchor/engage` | 200 | 2 | 单次 |
| `mechanisms/coupled_anchor/settle` | 200 | 1 | 单次 |
| `mechanisms/coupled_anchor/strained_loop` | 333 | 1 | 循环单元 |
| `mechanisms/crate/slide_loop` | 320 | 1 | 循环单元 |
| `mechanisms/crate/slide_start` | 131 | 1 | 单次 |
| `mechanisms/crate/slide_stop` | 135 | 2 | 单次 |
| `mechanisms/door_lock/relock` | 200 | 2 | 单次 |
| `mechanisms/door_lock/unlock` | 200 | 2 | 单次 |
| `mechanisms/electrified_rail/active_loop` | 250 | 1 | 循环单元 |
| `mechanisms/electrified_rail/power_off` | 109 | 1 | 单次 |
| `mechanisms/electrified_rail/power_on` | 126 | 2 | 单次 |
| `mechanisms/fragile_floor/collapse` | 278 | 2 | 单次 |
| `mechanisms/fragile_floor/warning` | 333 | 1 | 循环单元 |
| `mechanisms/goal/complete` | 310 | 2 | 单次 |
| `mechanisms/key/collect` | 250 | 3 | 单次 |
| `mechanisms/laser_hazard/activate` | 115 | 2 | 单次 |
| `mechanisms/laser_hazard/active_loop` | 240 | 1 | 循环单元 |
| `mechanisms/laser_hazard/deactivate` | 105 | 1 | 单次 |
| `mechanisms/lever/switch_off` | 200 | 2 | 单次 |
| `mechanisms/lever/switch_on` | 200 | 2 | 单次 |
| `mechanisms/moving_wall/move_loop` | 333 | 1 | 循环单元 |
| `mechanisms/moving_wall/move_start` | 130 | 1 | 单次 |
| `mechanisms/moving_wall/move_stop` | 128 | 1 | 单次 |
| `mechanisms/optic_emitter/active_loop` | 300 | 1 | 循环单元 |
| `mechanisms/optic_mirror/rotate` | 208 | 2 | 单次 |
| `mechanisms/optic_prism/rotate` | 208 | 2 | 单次 |
| `mechanisms/optic_receiver/dim` | 167 | 2 | 单次 |
| `mechanisms/optic_receiver/light_up` | 167 | 3 | 单次 |
| `mechanisms/portal/blocked` | 117 | 2 | 单次 |
| `mechanisms/portal/enter` | 320 | 3 | 单次 |
| `mechanisms/pressure_plate/press` | 167 | 2 | 单次 |
| `mechanisms/pressure_plate/release` | 167 | 2 | 单次 |
| `mechanisms/record/close` | 250 | 2 | 单次 |
| `mechanisms/record/open` | 250 | 2 | 单次 |
| `mechanisms/sliding_door/closing` | 300 | 2 | 单次 |
| `mechanisms/sliding_door/opening` | 300 | 2 | 单次 |
| `mechanisms/spikes/arm` | 200 | 2 | 单次 |
| `mechanisms/spikes/disarm` | 200 | 2 | 单次 |
| `mechanisms/spikes/hit` | 123 | 2 | 单次 |
| `mechanisms/spikes/movement_loop` | 320 | 1 | 循环单元 |
| `mechanisms/spring/launch` | 167 | 2 | 单次 |
| `mechanisms/steam_vent/active_loop` | 320 | 1 | 循环单元 |
| `mechanisms/steam_vent/start` | 147 | 1 | 单次 |
| `mechanisms/steam_vent/stop` | 161 | 1 | 单次 |
| `mechanisms/timed_switch/countdown_tick` | 37 | 2 | 单次 |
| `mechanisms/timed_switch/expired` | 133 | 2 | 单次 |
| `mechanisms/timed_switch/trigger` | 125 | 2 | 单次 |
| `mechanisms/tuning_dial/matched` | 200 | 2 | 单次 |
| `mechanisms/tuning_dial/step` | 200 | 3 | 单次 |
| `character/running/stop` | 0 | 0 | 静音 |
| `character/turning/pivot` | 0 | 0 | 静音 |
