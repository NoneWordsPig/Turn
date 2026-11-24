# TURN 音效接入 · Agent 指引

## 路径与播放

- 事件 ID 使用 `character/<动作>/<触发态>` 或 `mechanisms/<机关>/<触发态>`，源路径前缀是 `music/sfx/`。正式关用 `code/assets/audio/sfx/` 下的 Godot 导入资源；独立试听关的副本位于 `code/tests/audio-binging/audio/`。
- 同一事件的备选连续编号为 `备选1.wav`、`备选2.wav` 等。默认使用备选 1，选择仅影响对应事件。源库与试听副本使用 44.1 kHz、16 位单声道 PCM。转身和跑停目录用 `.gitkeep` 保留。
- 成功操作、状态变化或实际碰撞触发单次音。门桥等机关按结算后的实际状态触发。同一机关在过渡期间反向时停止原过渡声，角色实际撞墙时切到碰撞声。
- 一次性过渡优先按 **帧数 ÷ FPS** 定长。例如滑门 6 帧 / 20 FPS 对应 300 毫秒，桥与碎裂 5 帧 / 18 FPS 对应 278 毫秒，压板 3 帧 / 18 FPS 对应 167 毫秒。滑门最后一小段用于到位声。
- 起跳在物理接受跳跃时播 100 毫秒的轻气流音，落地在首次接地时播 100 毫秒的柔和触地音。脚步的四个备选依次为草土、砂砾、石面、木板，落地的三个备选依次为草土、砂砾、石面。蹲走复用当前脚步备选，实机降低 6 dB，默认全速下的脚步间隔从约 0.22 秒拉长到约 0.41 秒。
- 跳板确认弹起时同时启动回弹音和回弹动画。按压、回弹分别按视觉状态切换，倒计时随刻度变化逐次播放。
- 试听关的手按按钮在角色的按压触点启动 `mechanisms/button/press`，机关回弹时启动 `release`。箱子抓握、顶住和松开分别播 `character/pull_push/grip`、`effort` 和 `release`。箱体滑动音只在箱体有实际水平位移时播放。
- `*_loop` 和 `fragile_floor/warning` 是持续事件，文件是短循环单元。按实际状态启动，在运动、受力、通电、喷气或预警结束时停播。各发声实例独立控制，离场和房间复位时清理。素材单元和一次性过渡都受 400 毫秒上限约束。

## 素材与时长

下表的每个成品都是项目原创合成。脚步与落地保留物理触点，提示音使用较柔和的振荡音，运动机构用短摩擦和回弹或到位声。安装 Python 与 NumPy 后，从仓库根目录运行以下命令。默认校验两套文件的数量、时长、PCM 格式和循环接缝，传入 `--write` 重新生成并同步副本。

```powershell
python music/tools/build_sfx.py
python music/tools/build_sfx.py --write
```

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
