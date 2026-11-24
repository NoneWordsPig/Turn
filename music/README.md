# TURN 音效库

`sfx/<类别>/<动作或机关>/<触发态>/` 是团队挑选音效的地方。每个末级目录对应一次可听到的事件或一段有起止条件的循环。

| 试听内容 | 目录 |
| --- | --- |
| 脚步 | `sfx/character/running/footstep/` |
| 起跳和落地 | `sfx/character/jumping/takeoff/`、`sfx/character/jumping/land/` |
| 跳板弹起 | `sfx/mechanisms/spring/launch/` |
| 冲刺启动、收势和撞墙 | `sfx/character/dashing/` |
| 按钮按下和回弹 | `sfx/mechanisms/button/press/`、`sfx/mechanisms/button/release/` |
| 压板、门桥、光路、危险物和其他机关 | `sfx/mechanisms/` |

## 试听与选用

1. 打开对应的触发目录。多份素材按 `备选1`、`备选2` 等编号。开发关默认使用备选 1。
2. 在 [八房间试听关](../code/tests/audio-binging/README.md) 按 **M** 打开面板。起跳听短促的「呵」，落地听首次接触，跳板听压缩后的向上回弹。两个开门备选都是 300 毫秒，适合配 6 帧、20 FPS 的滑门动画。
3. 比较备选时保持同一音量，重复相同操作。循环片段由机关状态控制，会随着运动结束、断电、离场或预警结束停止。
4. 记录选用的事件路径和备选编号，把 WAV 放进 Godot 工程内再绑定。正式项目的音效放在 `code/assets/audio/`，音效试听关的运行副本随测试场景放置。

当前有 **71 个可播放事件、126 条原创 WAV**，最长 **333 毫秒**。风格以柔和的复古电子音、短气声和紧凑的物理触点为主。转身与跑停静音，两个事件目录继续保留。[完整时长表与生成方式](for_agent.md#素材与时长)
