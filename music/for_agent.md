# TURN 音效接入 · Agent 指引

## 路径与命名

- 用 `character/<动作>/<事件>` 或 `mechanisms/<机关 ID>/<事件>` 引用音效，完整源路径前缀是 `music/sfx/`。追加事件前先查 [机关目录](../docs/MECHANISM_CATALOG.md) 和 [美术绑定指南](../art/design_for_agent.md)，优先沿用同一机关 ID。
- 单个来源文件保留原名。多个可用素材按 `备选1`、`备选2` 连续编号，扩展名保留。以数字解析编号，默认选择 1，切换只作用于该事件。单个原创占位音命名为 `临时.wav`。下表中所有原创素材均为 44.1 kHz、16 位单声道 PCM。
- `music/sfx/` 位于 Godot 项目根目录之外。将选定素材复制到工程内，保留事件路径，例如 `code/assets/audio/sfx/character/jumping/takeoff/` 对应 `res://assets/audio/sfx/character/jumping/takeoff/`。独立测试可在测试目录保存运行副本。使用 Godot 导入的 `AudioStream`；归档的 Ogg 均为 Vorbis。新增 Opus 源时应先转码到 WAV 或 Ogg Vorbis。

## 选取播放时机

| 事件 | 播放条件 |
| --- | --- |
| `jumping/takeoff`、`jumping/land` | 物理接受起跳、下降后首次接地。落地接跑复用同一事件，缓冲跳在同一帧发生时仍保留各自转换。 |
| `dashing/start`、`recover`、`wall_hit` | 冲刺被接受时放启动音。自然结束放收势音，实际撞墙放撞击音。 |
| `running/footstep`、`stop`、`turning/pivot` | 实际接地跑动时按落脚帧或累计地面位移播放。停步和转向各用一次状态变化。 |
| `button/press`、`button/release` | 有效操作才播压下。回弹按按钮的实体或动画释放事件；单次按钮可在短过渡后调用。 |
| `pressure_plate/press`、`pressure_plate/release` | 使用压板当前占用与上一帧的变化，持续、一次和翻转模式共用实体反馈。 |
| 门、桥、光接收器 | 使用碰撞通路和照射结果的变化。初始化、回房和重置时先同步端点；跨世界机关以结果发生侧为准。 |
| `*_loop` | 每个持续发声的实例有独立播放器或实例键。进入有效状态启动，退出、重置或所在房间失活时停止。`countdown_tick` 随时间刻度变化放一次。 |

角色全局反馈、界面和测试面板可用 `AudioStreamPlayer`。场景机关可用 `AudioStreamPlayer2D`，跟随机关并限制有效距离。把音效接到成功操作、碰撞或状态边沿，连续帧的状态读取只负责维护循环。验收时比较候选切换、重复交互、房间重进、重生和循环停止。已有玩法以机关目录为准，归档中的共振、易碎地面等声音也可供独立演示使用。

## 素材来源

下列原包在本地 `GameAudioLibrary/archives/`。归档引用的原包素材为 CC0，项目生成的临时音在表中单独标明。

| 代号 | 素材包与作者 |
| --- | --- |
| A | Retro 8-bit SFX 免费样包，alfa_afdas，`Retro8BitSFX_FreeSample_36.zip` |
| I | Interface Sounds，Kenney，`kenney_interfaceSounds.zip` |
| K | Impact Sounds，Kenney，`kenney_impact-sounds.zip` |
| L | Platformer SFX，Listener，`Sound Pack_Platformer.zip` |
| Y | Platformer Sounds，yd，`yd-Sounds.zip` |

| 事件路径 | 归档文件、来源与时长 |
| --- | --- |
| `character/climbing/ladder_step` | `备选1.ogg`（Y / steps_stairs.ogg，0.45 秒） · `备选2.ogg`（Y / steps_chain.ogg，0.35 秒） |
| `character/climbing/rope_grip` | `临时.wav`（原创临时单次音，0.23 秒） |
| `character/control_handoff/to_inner` | `备选1.wav`（A / teleport_001.wav，0.57 秒） · `备选2.ogg`（I / switch_001.ogg，0.62 秒） |
| `character/control_handoff/to_outer` | `备选1.wav`（A / teleport_002.wav，0.51 秒） · `备选2.ogg`（I / switch_002.ogg，0.61 秒） |
| `character/dashing/recover` | `临时.wav`（原创临时单次音，0.19 秒） |
| `character/dashing/start` | `临时.wav`（原创临时单次音，0.27 秒） |
| `character/dashing/wall_hit` | `备选1.ogg`（K / impactMetal_medium_000.ogg，0.27 秒） · `备选2.ogg`（K / impactWood_medium_000.ogg，0.33 秒） · `备选3.wav`（A / hit_001.wav，0.23 秒） |
| `character/jumping/land` | `备选1.ogg`（K / impactSoft_medium_000.ogg，0.12 秒） · `备选2.ogg`（K / impactMetal_medium_000.ogg，0.27 秒） · `备选3.ogg`（Y / landing.ogg，0.41 秒） |
| `character/jumping/takeoff` | `备选1.wav`（A / jump_002.wav，0.21 秒） · `备选2.wav`（A / jump_001.wav，0.26 秒） · `备选3.wav`（L / Jump.wav，1.48 秒） |
| `character/pull_push/effort` | `临时.wav`（原创临时单次音，0.30 秒） |
| `character/pull_push/grip` | `impactSoft_medium_002.ogg`（K / impactSoft_medium_002.ogg，0.14 秒） |
| `character/pull_push/release` | `drop_001.ogg`（I / drop_001.ogg，0.11 秒） |
| `character/respawn/return` | `备选1.wav`（A / teleport_003.wav，0.41 秒） · `备选2.wav`（L / Blinl (stuff:save point).wav，2.97 秒） |
| `character/running/footstep` | `备选1.ogg`（K / footstep_concrete_000.ogg，0.11 秒） · `备选2.ogg`（Y / steps_platform.ogg，0.46 秒） · `备选3.ogg`（Y / steps_platform2.ogg，0.46 秒） · `备选4.ogg`（K / footstep_wood_001.ogg，0.25 秒） |
| `character/running/stop` | `备选1.ogg`（I / scratch_001.ogg，0.14 秒） · `备选2.ogg`（K / impactGeneric_light_000.ogg，0.14 秒） |
| `character/turning/pivot` | `scratch_002.ogg`（I / scratch_002.ogg，0.14 秒） |
| `mechanisms/breakable_wall/break` | `备选1.wav`（L / Brick.wav，1.48 秒） · `备选2.ogg`（Y / explode.ogg，0.58 秒） · `备选3.wav`（A / explosion_001.wav，1.08 秒） |
| `mechanisms/breakable_wall/crack` | `备选1.ogg`（K / impactMining_002.ogg，0.80 秒） · `备选2.ogg`（K / impactGlass_light_002.ogg，0.21 秒） |
| `mechanisms/bridge/deploy` | `备选1.ogg`（Y / cogs.ogg，1.51 秒） · `备选2.ogg`（Y / boxopen.ogg，1.36 秒） |
| `mechanisms/bridge/retract` | `临时.wav`（原创临时单次音，0.54 秒） |
| `mechanisms/button/press` | `备选1.ogg`（I / click_001.ogg，0.10 秒） · `备选2.ogg`（I / toggle_001.ogg，0.14 秒） |
| `mechanisms/button/release` | `备选1.ogg`（I / click_002.ogg，0.01 秒） · `备选2.ogg`（I / drop_001.ogg，0.11 秒） |
| `mechanisms/collector/complete` | `备选1.ogg`（I / confirmation_002.ogg，0.54 秒） · `备选2.wav`（L / Blink (relic:artifact).wav，2.97 秒） |
| `mechanisms/collector/wrong_order` | `备选1.ogg`（I / error_003.ogg，0.53 秒） · `备选2.wav`（A / error_002.wav，0.27 秒） |
| `mechanisms/coupled_anchor/engage` | `备选1.ogg`（K / impactTin_medium_002.ogg，0.13 秒） · `备选2.ogg`（Y / boxopen.ogg，1.36 秒） |
| `mechanisms/coupled_anchor/settle` | `impactMetal_light_003.ogg`（K / impactMetal_light_003.ogg，0.48 秒） |
| `mechanisms/coupled_anchor/strained_loop` | `临时.wav`（原创临时循环，2.00 秒） |
| `mechanisms/crate/slide_loop` | `临时.wav`（原创临时循环，2.00 秒） |
| `mechanisms/crate/slide_start` | `impactWood_medium_000.ogg`（K / impactWood_medium_000.ogg，0.33 秒） |
| `mechanisms/crate/slide_stop` | `备选1.ogg`（K / impactWood_heavy_001.ogg，0.31 秒） · `备选2.ogg`（K / impactWood_medium_002.ogg，0.33 秒） |
| `mechanisms/door_lock/relock` | `备选1.ogg`（I / toggle_004.ogg，0.07 秒） · `备选2.ogg`（K / impactMetal_light_000.ogg，0.35 秒） |
| `mechanisms/door_lock/unlock` | `备选1.ogg`（I / toggle_003.ogg，0.14 秒） · `备选2.ogg`（I / confirmation_001.ogg，0.29 秒） |
| `mechanisms/electrified_rail/active_loop` | `临时.wav`（原创临时循环，2.00 秒） |
| `mechanisms/electrified_rail/power_off` | `临时.wav`（原创临时单次音，0.20 秒） |
| `mechanisms/electrified_rail/power_on` | `备选1.ogg`（I / glitch_003.ogg，0.01 秒） · `备选2.wav`（A / powerup_002.wav，0.48 秒） |
| `mechanisms/fragile_floor/collapse` | `备选1.ogg`（K / impactPlank_medium_000.ogg，0.78 秒） · `备选2.ogg`（Y / explode.ogg，0.58 秒） |
| `mechanisms/fragile_floor/warning` | `临时.wav`（原创临时单次音，0.42 秒） |
| `mechanisms/goal/complete` | `备选1.ogg`（I / confirmation_004.ogg，0.49 秒） · `备选2.wav`（A / powerup_003.wav，0.58 秒） |
| `mechanisms/key/collect` | `备选1.wav`（A / coin_001.wav，0.17 秒） · `备选2.ogg`（I / confirmation_001.ogg，0.29 秒） · `备选3.wav`（L / Blink (crystal:bottom).wav，2.97 秒） |
| `mechanisms/laser_hazard/activate` | `备选1.wav`（A / laser_001.wav，0.15 秒） · `备选2.wav`（L / Blaster_short.wav，1.48 秒） |
| `mechanisms/laser_hazard/active_loop` | `临时.wav`（原创临时循环，2.00 秒） |
| `mechanisms/laser_hazard/deactivate` | `临时.wav`（原创临时单次音，0.23 秒） |
| `mechanisms/lever/switch_off` | `备选1.ogg`（I / switch_002.ogg，0.61 秒） · `备选2.ogg`（I / toggle_002.ogg，0.14 秒） |
| `mechanisms/lever/switch_on` | `备选1.ogg`（I / switch_001.ogg，0.62 秒） · `备选2.ogg`（I / toggle_001.ogg，0.14 秒） |
| `mechanisms/moving_wall/move_loop` | `临时.wav`（原创临时循环，2.00 秒） |
| `mechanisms/moving_wall/move_start` | `cogs.ogg`（Y / cogs.ogg，1.51 秒） |
| `mechanisms/moving_wall/move_stop` | `impactMetal_heavy_001.ogg`（K / impactMetal_heavy_001.ogg，0.36 秒） |
| `mechanisms/optic_emitter/active_loop` | `临时.wav`（原创临时循环，2.00 秒） |
| `mechanisms/optic_mirror/rotate` | `备选1.ogg`（I / switch_003.ogg，0.50 秒） · `备选2.ogg`（K / impactGlass_light_002.ogg，0.21 秒） |
| `mechanisms/optic_prism/rotate` | `备选1.ogg`（I / glass_002.ogg，0.13 秒） · `备选2.ogg`（I / scroll_002.ogg，1.00 秒） |
| `mechanisms/optic_receiver/dim` | `备选1.wav`（A / blip_002.wav，0.05 秒） · `备选2.ogg`（I / close_001.ogg，0.15 秒） |
| `mechanisms/optic_receiver/light_up` | `备选1.ogg`（I / confirmation_001.ogg，0.29 秒） · `备选2.wav`（A / powerup_001.wav，0.53 秒） · `备选3.wav`（A / blip_001.wav，0.13 秒） |
| `mechanisms/portal/blocked` | `备选1.ogg`（I / error_001.ogg，0.16 秒） · `备选2.wav`（A / error_001.wav，0.29 秒） |
| `mechanisms/portal/enter` | `备选1.wav`（A / teleport_001.wav，0.57 秒） · `备选2.wav`（A / teleport_002.wav，0.51 秒） · `备选3.wav`（A / teleport_003.wav，0.41 秒） |
| `mechanisms/pressure_plate/press` | `备选1.ogg`（K / impactPlate_light_000.ogg，0.54 秒） · `备选2.ogg`（I / switch_001.ogg，0.62 秒） |
| `mechanisms/pressure_plate/release` | `备选1.ogg`（K / impactPlate_light_001.ogg，0.65 秒） · `备选2.ogg`（I / switch_002.ogg，0.61 秒） |
| `mechanisms/record/close` | `备选1.ogg`（I / close_001.ogg，0.15 秒） · `备选2.ogg`（I / minimize_004.ogg，0.42 秒） |
| `mechanisms/record/open` | `备选1.ogg`（I / open_001.ogg，0.15 秒） · `备选2.ogg`（I / maximize_004.ogg，0.42 秒） |
| `mechanisms/sliding_door/closing` | `备选1.wav`（原创临时单次音，0.68 秒） · `备选2.ogg`（K / impactMetal_heavy_000.ogg，0.17 秒） |
| `mechanisms/sliding_door/opening` | `备选1.ogg`（Y / door_open.ogg，1.64 秒） · `备选2.ogg`（Y / cogs.ogg，1.51 秒） |
| `mechanisms/spikes/arm` | `备选1.ogg`（K / impactMetal_medium_002.ogg，0.12 秒） · `备选2.ogg`（I / switch_003.ogg，0.50 秒） |
| `mechanisms/spikes/disarm` | `备选1.ogg`（I / switch_005.ogg，0.61 秒） · `备选2.ogg`（K / impactMetal_light_004.ogg，0.21 秒） |
| `mechanisms/spikes/hit` | `备选1.wav`（A / hit_002.wav，0.15 秒） · `备选2.ogg`（K / impactPunch_medium_001.ogg，0.40 秒） |
| `mechanisms/spikes/movement_loop` | `临时.wav`（原创临时循环，2.00 秒） |
| `mechanisms/spring/launch` | `备选1.wav`（原创临时单次音，0.32 秒） · `备选2.wav`（A / jump_003.wav，0.15 秒） |
| `mechanisms/steam_vent/active_loop` | `临时.wav`（原创临时循环，2.00 秒） |
| `mechanisms/steam_vent/start` | `临时.wav`（原创临时单次音，0.24 秒） |
| `mechanisms/steam_vent/stop` | `临时.wav`（原创临时单次音，0.35 秒） |
| `mechanisms/timed_switch/countdown_tick` | `备选1.ogg`（I / tick_001.ogg，0.02 秒） · `备选2.ogg`（I / tick_002.ogg，0.02 秒） |
| `mechanisms/timed_switch/expired` | `备选1.ogg`（I / bong_001.ogg，0.12 秒） · `备选2.wav`（A / error_003.wav，0.38 秒） |
| `mechanisms/timed_switch/trigger` | `备选1.ogg`（I / click_003.ogg，0.01 秒） · `备选2.wav`（A / select_002.wav，0.12 秒） |
| `mechanisms/tuning_dial/matched` | `备选1.ogg`（I / confirmation_003.ogg，0.32 秒） · `备选2.wav`（A / powerup_002.wav，0.48 秒） |
| `mechanisms/tuning_dial/step` | `备选1.ogg`（I / tick_004.ogg，0.05 秒） · `备选2.ogg`（I / scroll_001.ogg，1.00 秒） · `备选3.ogg`（I / switch_003.ogg，0.50 秒） |
