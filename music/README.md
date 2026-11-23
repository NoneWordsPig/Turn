# TURN 音效库

`sfx/<类别>/<动作或机关>/<触发态>/` 是团队挑选音效的地方。每个末级目录对应一次可听到的事件或一段有起止条件的循环。

| 试听内容 | 目录 |
| --- | --- |
| 脚步与急停 | `sfx/character/running/footstep/`、`sfx/character/running/stop/` |
| 起跳和落地 | `sfx/character/jumping/takeoff/`、`sfx/character/jumping/land/` |
| 冲刺启动、收势和撞墙 | `sfx/character/dashing/` |
| 按钮按下和回弹 | `sfx/mechanisms/button/press/`、`sfx/mechanisms/button/release/` |
| 压板、门桥、光路、危险物和其他机关 | `sfx/mechanisms/` |

## 试听与选用

1. 打开对应的触发目录。只有一份素材时可直接试听。多份素材按 `备选1`、`备选2` 等编号，首次接入用备选 1 作起点。各备选可以有不同的扩展名。
2. 先单独试听，再把声音放回动作里比较。起跳听蹬地，落地听首次接触，冲刺对比启动、收势和撞墙。一次按钮的压下和回弹各播一次，脚踩压板由占用变化触发。
3. 循环只在实际行进、受力、通电或喷气时播放。离开触发条件就停，移动开始和停止的短音各自播放。比较备选时保持同一音量并重复相同操作。
4. 记录定下的事件路径和备选编号。把选用的 WAV 或 Ogg Vorbis 放进 Godot 工程内再绑定。正式项目的音效放在 `code/assets/audio/`，音效试听关的运行副本随测试场景放置。

本批为 72 个事件归档了 130 条音效，其中 48 个事件有多个备选。`character/turning/pivot/` 保留为空目录，转身时静音。单个 `临时.wav` 是原创占位音，部分原创占位音也在备选中。每一条的来源和原名见 [Agent 接入与素材索引](for_agent.md#素材来源)。本地扩展素材库位于 `GameAudioLibrary/`，由 Git 忽略，归档好的 `sfx/` 随仓库分发。
