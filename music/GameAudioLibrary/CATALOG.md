# Turn 本地游戏音效库 · 素材索引

这里保存六个指定素材包的原始 ZIP 和解压副本，供试听、比较和选材。**不是项目运行时的资源目录，没有把任何音频放进 `music/sfx/`。** `archives/` 保存原始下载，`packs/` 保存各包解压内容；整个 `music/GameAudioLibrary/` 及这份索引由仓库根 `.gitignore` 忽略。

## 快速检索

1. 按触发态找声音，先看下面的「Turn 选材表」；点击文件名定位相对于本目录的实际文件。
2. 按素材包找变体，见「逐包目录」。每个文件列出路径链接和实测时长；包级表列出编码、采样率和声道。文件名的用途说明是选材线索，不替代试听。
3. 正式接入时，把选中的单条素材复制或转码到团队确定的资源位置，不要让项目依赖这个被忽略的本地目录。Godot 的内置 Ogg 音频支持针对 Vorbis，不要把 Ogg/Opus 当作 Vorbis 直接加载。选用 20 Jump SFX 时，保留库里原版，将项目用副本转换为 WAV 或 Ogg Vorbis。[7]

## 六包一览

| 素材包 / 作者 | 实际音频数 | 编码 / 采样率 / 声道 | 授权依据 | ZIP |
|---|---:|---|---|---|
| Kenney Interface Sounds / Kenney | 100 | Ogg Vorbis / 44.1 kHz / 单声道（77）；Ogg Vorbis / 44.1 kHz / 立体声（23） | CC0[1][8]；[License.txt](packs/kenney-interface-sounds/License.txt) | [834,536 B](archives/kenney_interfaceSounds.zip) |
| Kenney Impact Sounds / Kenney | 130 | Ogg Vorbis / 44.1 kHz / 立体声（130） | CC0[2]；[License.txt](packs/kenney-impact-sounds/License.txt) | [800,850 B](archives/kenney_impact-sounds.zip) |
| Platformer SFX / Listener | 19 | WAV PCM 24-bit / 44.1 kHz / 立体声（19） | CC0[3]；作者发布页 | [6,387,451 B](archives/Sound%20Pack_Platformer.zip) |
| Platformer Sounds / yd | 12 | Ogg Vorbis / 44.1 kHz / 单声道（7）；Ogg Vorbis / 44.1 kHz / 立体声（5） | CC0[4]；[readme.txt](packs/yd-platformer-sounds/yd-Sounds/readme.txt) | [172,479 B](archives/yd-Sounds.zip) |
| 20 Jump SFX / Tomazella Games | 20 | Ogg Opus / 48 kHz / 立体声（20） | CC0[5]；[license.txt](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/license.txt) | [116,669 B](archives/TomazellaGames-20-jump-sfx-pack.zip) |
| Retro 8-bit SFX 免费版 / alfa_afdas | 36 | WAV PCM 16-bit / 44.1 kHz / 单声道（36） | CC0[6]；[LICENSE.txt](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/LICENSE.txt) | [753,541 B](archives/Retro8BitSFX_FreeSample_36.zip) |

**合计：317 个音频文件；逐个解码检查，无错误。**

## Turn 选材表（试听建议，未接入）

左列均相对于 `music/sfx/`。短音不用硬拼成循环。没有匹配到可直接用的无缝运转声：蒸汽、电轨、持续激光和搬运摩擦需要另找或后期制作，不应把单发音当成已验收的循环。

| 触发态 | 候选文件 | 区分与用法 |
|---|---|---|
| `character/running/footstep` | [footstep_concrete_000.ogg](packs/kenney-impact-sounds/Audio/footstep_concrete_000.ogg)、[steps_platform.ogg](packs/yd-platformer-sounds/yd-Sounds/steps_platform.ogg)、[steps_platform2.ogg](packs/yd-platformer-sounds/yd-Sounds/steps_platform2.ogg) | 第一轮先对比混凝土与科幻平台脚步；确定地面后再挑同材质变体。 |
| `character/running/stop` | [impactGeneric_light_000.ogg](packs/kenney-impact-sounds/Audio/impactGeneric_light_000.ogg)、[scratch_001.ogg](packs/kenney-interface-sounds/Audio/scratch_001.ogg) | 不是专用急停，先试听短促刮擦与轻撞；若节奏不合，可另找专用素材。 |
| `character/jumping/takeoff` | [jump-short_sine.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-short_sine.ogg)、[jump_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/jump/jump_001.wav)、[Jump.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Jump.wav) | 比较短电子、复古 WAV 和传统平台风；第一个是 Opus，接入前转码。 |
| `character/jumping/land` | [impactSoft_medium_000.ogg](packs/kenney-impact-sounds/Audio/impactSoft_medium_000.ogg)、[impactMetal_medium_000.ogg](packs/kenney-impact-sounds/Audio/impactMetal_medium_000.ogg)、[landing.ogg](packs/yd-platformer-sounds/yd-Sounds/landing.ogg) | 依角色重量和地面选择；yd 的落地偏重，别默认用于每次小跳。 |
| `character/dashing/start` | [jump-short_saw.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-short_saw.ogg)、[glitch_001.ogg](packs/kenney-interface-sounds/Audio/glitch_001.ogg) | 都不是专用冲刺；仅适合作为备选短音或叠层。 |
| `character/dashing/wall_hit` | [impactMetal_medium_000.ogg](packs/kenney-impact-sounds/Audio/impactMetal_medium_000.ogg)、[impactWood_medium_000.ogg](packs/kenney-impact-sounds/Audio/impactWood_medium_000.ogg)、[hit_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/hit/hit_001.wav) | 用碰撞目标的材质区分，复古版本可作为风格对照。 |
| `character/climbing/ladder_step` | [steps_stairs.ogg](packs/yd-platformer-sounds/yd-Sounds/steps_stairs.ogg)、[steps_chain.ogg](packs/yd-platformer-sounds/yd-Sounds/steps_chain.ogg) | 当作梯级代用；抓绳请另配合适的绳索/摩擦层。 |
| `character/control_handoff/to_inner` | [switch_001.ogg](packs/kenney-interface-sounds/Audio/switch_001.ogg)、[teleport_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/teleport/teleport_001.wav) | 机械切换与电子过渡各试听一组。 |
| `character/control_handoff/to_outer` | [switch_002.ogg](packs/kenney-interface-sounds/Audio/switch_002.ogg)、[teleport_002.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/teleport/teleport_002.wav) | 与切入配成一对，但用不同音色或音高让切出可辨。 |
| `mechanisms/button/press` | [click_001.ogg](packs/kenney-interface-sounds/Audio/click_001.ogg)、[toggle_001.ogg](packs/kenney-interface-sounds/Audio/toggle_001.ogg) | 小机械/电子按键可先试听。 |
| `mechanisms/button/release` | [click_002.ogg](packs/kenney-interface-sounds/Audio/click_002.ogg)、[drop_001.ogg](packs/kenney-interface-sounds/Audio/drop_001.ogg) | 用较轻的版本区分回弹；不是所有按钮都需要明显释放音。 |
| `mechanisms/pressure_plate/press` | [impactPlate_light_000.ogg](packs/kenney-impact-sounds/Audio/impactPlate_light_000.ogg)、[switch_001.ogg](packs/kenney-interface-sounds/Audio/switch_001.ogg) | 板状冲击可打底，短开关声可叠层。 |
| `mechanisms/pressure_plate/release` | [impactPlate_light_001.ogg](packs/kenney-impact-sounds/Audio/impactPlate_light_001.ogg)、[switch_002.ogg](packs/kenney-interface-sounds/Audio/switch_002.ogg) | 与压下区分，别靠重复同一重击。 |
| `mechanisms/sliding_door/opening` | [door_open.ogg](packs/yd-platformer-sounds/yd-Sounds/door_open.ogg)、[cogs.ogg](packs/yd-platformer-sounds/yd-Sounds/cogs.ogg) | 门体和马达是不同层；声尾不合可另做。 |
| `mechanisms/sliding_door/closing` | [door_open.ogg](packs/yd-platformer-sounds/yd-Sounds/door_open.ogg)、[impactMetal_heavy_000.ogg](packs/kenney-impact-sounds/Audio/impactMetal_heavy_000.ogg) | 门体移动可先试听相同候选，关门终点另配轻重合适的碰撞层。 |
| `mechanisms/breakable_wall/break` | [Brick.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Brick.wav)、[explode.ogg](packs/yd-platformer-sounds/yd-Sounds/explode.ogg)、[explosion_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/explosion/explosion_001.wav) | 对照墙体碎裂、短爆和复古合成，避免把爆炸等同于所有墙材。 |
| `mechanisms/key/collect` | [coin_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/coin/coin_001.wav)、[confirmation_001.ogg](packs/kenney-interface-sounds/Audio/confirmation_001.ogg)、[Blink (crystal - bottom).wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Blink%20%28crystal%20-%20bottom%29.wav) | 比较拾取、确认和晶体提示。 |
| `mechanisms/optic_receiver/light_up` | [powerup_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/powerup/powerup_001.wav)、[confirmation_001.ogg](packs/kenney-interface-sounds/Audio/confirmation_001.ogg)、[blip_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/blip/blip_001.wav) | 作为得光的单次反馈候选。 |
| `mechanisms/optic_receiver/dim` | [blip_002.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/blip/blip_002.wav)、[close_001.ogg](packs/kenney-interface-sounds/Audio/close_001.ogg) | 作为失光的单次反馈候选，与得光成对试听。 |
| `mechanisms/laser_hazard/activate` | [laser_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/laser/laser_001.wav)、[Blaster_short.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Blaster_short.wav) | 仅作为启动短音，不是无缝激光运转循环。 |
| `mechanisms/portal/enter` | [teleport_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/teleport/teleport_001.wav)、[teleport_002.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/teleport/teleport_002.wav)、[teleport_003.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/teleport/teleport_003.wav) | 三种复古传送候选。 |
| `mechanisms/portal/blocked` | [error_001.ogg](packs/kenney-interface-sounds/Audio/error_001.ogg)、[error_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/error/error_001.wav) | 分别试听 UI 拒绝音和复古拒绝音。 |
| `mechanisms/timed_switch/countdown_tick` | [tick_001.ogg](packs/kenney-interface-sounds/Audio/tick_001.ogg)、[tick_002.ogg](packs/kenney-interface-sounds/Audio/tick_002.ogg) | 原子采样；间隔由游戏逻辑单独决定。 |
| `mechanisms/tuning_dial/step` | [tick_004.ogg](packs/kenney-interface-sounds/Audio/tick_004.ogg)、[scroll_001.ogg](packs/kenney-interface-sounds/Audio/scroll_001.ogg)、[switch_003.ogg](packs/kenney-interface-sounds/Audio/switch_003.ogg) | 小分度与拨动的候选，连续快转时试听密度。 |

## 逐包目录

### Kenney Interface Sounds

1.0；按钮、界面与机关反馈。适合短促小件，不等于真实门、电机或齿轮声。[1][8]
- 解压根：[kenney-interface-sounds/](packs/kenney-interface-sounds/)
- ZIP：[kenney_interfaceSounds.zip](archives/kenney_interfaceSounds.zip)；SHA-256：`f2193d072726d6758a5f7871b2dcc54dcce0d5c35c6f0a62f92549b327c81232`
- 随包文档：[License.txt](packs/kenney-interface-sounds/License.txt)。

| 分类 / 用途 | 数量 | 文件（时长，秒） |
|---|---:|---|
| **返回/撤销**<br>`back` | 4 | [back_001.ogg](packs/kenney-interface-sounds/Audio/back_001.ogg) (0.064) · [back_002.ogg](packs/kenney-interface-sounds/Audio/back_002.ogg) (0.070) · [back_003.ogg](packs/kenney-interface-sounds/Audio/back_003.ogg) (0.093) · [back_004.ogg](packs/kenney-interface-sounds/Audio/back_004.ogg) (0.073) |
| **低音提示**<br>`bong` | 1 | [bong_001.ogg](packs/kenney-interface-sounds/Audio/bong_001.ogg) (0.123) |
| **单击/按钮**<br>`click` | 5 | [click_001.ogg](packs/kenney-interface-sounds/Audio/click_001.ogg) (0.100) · [click_002.ogg](packs/kenney-interface-sounds/Audio/click_002.ogg) (0.010) · [click_003.ogg](packs/kenney-interface-sounds/Audio/click_003.ogg) (0.010) · [click_004.ogg](packs/kenney-interface-sounds/Audio/click_004.ogg) (0.010) · [click_005.ogg](packs/kenney-interface-sounds/Audio/click_005.ogg) (0.010) |
| **隐藏/关闭**<br>`close` | 4 | [close_001.ogg](packs/kenney-interface-sounds/Audio/close_001.ogg) (0.148) · [close_002.ogg](packs/kenney-interface-sounds/Audio/close_002.ogg) (0.314) · [close_003.ogg](packs/kenney-interface-sounds/Audio/close_003.ogg) (0.314) · [close_004.ogg](packs/kenney-interface-sounds/Audio/close_004.ogg) (0.323) |
| **成功确认**<br>`confirmation` | 4 | [confirmation_001.ogg](packs/kenney-interface-sounds/Audio/confirmation_001.ogg) (0.290) · [confirmation_002.ogg](packs/kenney-interface-sounds/Audio/confirmation_002.ogg) (0.539) · [confirmation_003.ogg](packs/kenney-interface-sounds/Audio/confirmation_003.ogg) (0.322) · [confirmation_004.ogg](packs/kenney-interface-sounds/Audio/confirmation_004.ogg) (0.490) |
| **放下/释放**<br>`drop` | 4 | [drop_001.ogg](packs/kenney-interface-sounds/Audio/drop_001.ogg) (0.110) · [drop_002.ogg](packs/kenney-interface-sounds/Audio/drop_002.ogg) (0.191) · [drop_003.ogg](packs/kenney-interface-sounds/Audio/drop_003.ogg) (0.191) · [drop_004.ogg](packs/kenney-interface-sounds/Audio/drop_004.ogg) (0.287) |
| **错误/拒绝**<br>`error` | 8 | [error_001.ogg](packs/kenney-interface-sounds/Audio/error_001.ogg) (0.165) · [error_002.ogg](packs/kenney-interface-sounds/Audio/error_002.ogg) (0.165) · [error_003.ogg](packs/kenney-interface-sounds/Audio/error_003.ogg) (0.533) · [error_004.ogg](packs/kenney-interface-sounds/Audio/error_004.ogg) (0.103) · [error_005.ogg](packs/kenney-interface-sounds/Audio/error_005.ogg) (0.500) · [error_006.ogg](packs/kenney-interface-sounds/Audio/error_006.ogg) (0.500) · [error_007.ogg](packs/kenney-interface-sounds/Audio/error_007.ogg) (0.192) · [error_008.ogg](packs/kenney-interface-sounds/Audio/error_008.ogg) (0.139) |
| **玻璃质感**<br>`glass` | 6 | [glass_001.ogg](packs/kenney-interface-sounds/Audio/glass_001.ogg) (0.278) · [glass_002.ogg](packs/kenney-interface-sounds/Audio/glass_002.ogg) (0.125) · [glass_003.ogg](packs/kenney-interface-sounds/Audio/glass_003.ogg) (0.124) · [glass_004.ogg](packs/kenney-interface-sounds/Audio/glass_004.ogg) (0.692) · [glass_005.ogg](packs/kenney-interface-sounds/Audio/glass_005.ogg) (0.111) · [glass_006.ogg](packs/kenney-interface-sounds/Audio/glass_006.ogg) (0.111) |
| **信号故障**<br>`glitch` | 4 | [glitch_001.ogg](packs/kenney-interface-sounds/Audio/glitch_001.ogg) (0.020) · [glitch_002.ogg](packs/kenney-interface-sounds/Audio/glitch_002.ogg) (0.030) · [glitch_003.ogg](packs/kenney-interface-sounds/Audio/glitch_003.ogg) (0.010) · [glitch_004.ogg](packs/kenney-interface-sounds/Audio/glitch_004.ogg) (0.023) |
| **面板展开**<br>`maximize` | 9 | [maximize_001.ogg](packs/kenney-interface-sounds/Audio/maximize_001.ogg) (0.258) · [maximize_002.ogg](packs/kenney-interface-sounds/Audio/maximize_002.ogg) (0.258) · [maximize_003.ogg](packs/kenney-interface-sounds/Audio/maximize_003.ogg) (0.212) · [maximize_004.ogg](packs/kenney-interface-sounds/Audio/maximize_004.ogg) (0.418) · [maximize_005.ogg](packs/kenney-interface-sounds/Audio/maximize_005.ogg) (0.526) · [maximize_006.ogg](packs/kenney-interface-sounds/Audio/maximize_006.ogg) (0.380) · [maximize_007.ogg](packs/kenney-interface-sounds/Audio/maximize_007.ogg) (0.186) · [maximize_008.ogg](packs/kenney-interface-sounds/Audio/maximize_008.ogg) (0.225) · [maximize_009.ogg](packs/kenney-interface-sounds/Audio/maximize_009.ogg) (0.225) |
| **面板收起**<br>`minimize` | 9 | [minimize_001.ogg](packs/kenney-interface-sounds/Audio/minimize_001.ogg) (0.258) · [minimize_002.ogg](packs/kenney-interface-sounds/Audio/minimize_002.ogg) (0.258) · [minimize_003.ogg](packs/kenney-interface-sounds/Audio/minimize_003.ogg) (0.212) · [minimize_004.ogg](packs/kenney-interface-sounds/Audio/minimize_004.ogg) (0.418) · [minimize_005.ogg](packs/kenney-interface-sounds/Audio/minimize_005.ogg) (0.526) · [minimize_006.ogg](packs/kenney-interface-sounds/Audio/minimize_006.ogg) (0.380) · [minimize_007.ogg](packs/kenney-interface-sounds/Audio/minimize_007.ogg) (0.186) · [minimize_008.ogg](packs/kenney-interface-sounds/Audio/minimize_008.ogg) (0.225) · [minimize_009.ogg](packs/kenney-interface-sounds/Audio/minimize_009.ogg) (0.225) |
| **面板打开**<br>`open` | 4 | [open_001.ogg](packs/kenney-interface-sounds/Audio/open_001.ogg) (0.148) · [open_002.ogg](packs/kenney-interface-sounds/Audio/open_002.ogg) (0.314) · [open_003.ogg](packs/kenney-interface-sounds/Audio/open_003.ogg) (0.314) · [open_004.ogg](packs/kenney-interface-sounds/Audio/open_004.ogg) (0.323) |
| **拨弦短音**<br>`pluck` | 2 | [pluck_001.ogg](packs/kenney-interface-sounds/Audio/pluck_001.ogg) (0.102) · [pluck_002.ogg](packs/kenney-interface-sounds/Audio/pluck_002.ogg) (0.165) |
| **询问/不确定**<br>`question` | 4 | [question_001.ogg](packs/kenney-interface-sounds/Audio/question_001.ogg) (0.491) · [question_002.ogg](packs/kenney-interface-sounds/Audio/question_002.ogg) (0.333) · [question_003.ogg](packs/kenney-interface-sounds/Audio/question_003.ogg) (0.332) · [question_004.ogg](packs/kenney-interface-sounds/Audio/question_004.ogg) (0.332) |
| **刮擦/短噪声**<br>`scratch` | 5 | [scratch_001.ogg](packs/kenney-interface-sounds/Audio/scratch_001.ogg) (0.139) · [scratch_002.ogg](packs/kenney-interface-sounds/Audio/scratch_002.ogg) (0.139) · [scratch_003.ogg](packs/kenney-interface-sounds/Audio/scratch_003.ogg) (0.123) · [scratch_004.ogg](packs/kenney-interface-sounds/Audio/scratch_004.ogg) (0.325) · [scratch_005.ogg](packs/kenney-interface-sounds/Audio/scratch_005.ogg) (0.325) |
| **滚动/机械分度**<br>`scroll` | 5 | [scroll_001.ogg](packs/kenney-interface-sounds/Audio/scroll_001.ogg) (1.000) · [scroll_002.ogg](packs/kenney-interface-sounds/Audio/scroll_002.ogg) (1.000) · [scroll_003.ogg](packs/kenney-interface-sounds/Audio/scroll_003.ogg) (1.000) · [scroll_004.ogg](packs/kenney-interface-sounds/Audio/scroll_004.ogg) (1.000) · [scroll_005.ogg](packs/kenney-interface-sounds/Audio/scroll_005.ogg) (1.000) |
| **选中/切换焦点**<br>`select` | 8 | [select_001.ogg](packs/kenney-interface-sounds/Audio/select_001.ogg) (0.043) · [select_002.ogg](packs/kenney-interface-sounds/Audio/select_002.ogg) (0.043) · [select_003.ogg](packs/kenney-interface-sounds/Audio/select_003.ogg) (0.383) · [select_004.ogg](packs/kenney-interface-sounds/Audio/select_004.ogg) (0.383) · [select_005.ogg](packs/kenney-interface-sounds/Audio/select_005.ogg) (0.383) · [select_006.ogg](packs/kenney-interface-sounds/Audio/select_006.ogg) (1.944) · [select_007.ogg](packs/kenney-interface-sounds/Audio/select_007.ogg) (0.047) · [select_008.ogg](packs/kenney-interface-sounds/Audio/select_008.ogg) (0.047) |
| **拨动开关**<br>`switch` | 7 | [switch_001.ogg](packs/kenney-interface-sounds/Audio/switch_001.ogg) (0.618) · [switch_002.ogg](packs/kenney-interface-sounds/Audio/switch_002.ogg) (0.611) · [switch_003.ogg](packs/kenney-interface-sounds/Audio/switch_003.ogg) (0.500) · [switch_004.ogg](packs/kenney-interface-sounds/Audio/switch_004.ogg) (0.500) · [switch_005.ogg](packs/kenney-interface-sounds/Audio/switch_005.ogg) (0.612) · [switch_006.ogg](packs/kenney-interface-sounds/Audio/switch_006.ogg) (0.611) · [switch_007.ogg](packs/kenney-interface-sounds/Audio/switch_007.ogg) (0.614) |
| **节拍/倒计时**<br>`tick` | 3 | [tick_001.ogg](packs/kenney-interface-sounds/Audio/tick_001.ogg) (0.023) · [tick_002.ogg](packs/kenney-interface-sounds/Audio/tick_002.ogg) (0.023) · [tick_004.ogg](packs/kenney-interface-sounds/Audio/tick_004.ogg) (0.055) |
| **双态切换**<br>`toggle` | 4 | [toggle_001.ogg](packs/kenney-interface-sounds/Audio/toggle_001.ogg) (0.139) · [toggle_002.ogg](packs/kenney-interface-sounds/Audio/toggle_002.ogg) (0.139) · [toggle_003.ogg](packs/kenney-interface-sounds/Audio/toggle_003.ogg) (0.139) · [toggle_004.ogg](packs/kenney-interface-sounds/Audio/toggle_004.ogg) (0.066) |

### Kenney Impact Sounds

1.0；材质碰击、物体落地与五种地面脚步。地面和撞击条目都有多个采样，方便轮换。[2]
- 解压根：[kenney-impact-sounds/](packs/kenney-impact-sounds/)
- ZIP：[kenney_impact-sounds.zip](archives/kenney_impact-sounds.zip)；SHA-256：`029d734af1582474edf3a694d1b0cebc97c1c152f2f39fa34d4c2bafc5de77f8`
- 随包文档：[License.txt](packs/kenney-impact-sounds/License.txt)。

| 分类 / 用途 | 数量 | 文件（时长，秒） |
|---|---:|---|
| **地毯脚步**<br>`footstep_carpet` | 5 | [footstep_carpet_000.ogg](packs/kenney-impact-sounds/Audio/footstep_carpet_000.ogg) (0.145) · [footstep_carpet_001.ogg](packs/kenney-impact-sounds/Audio/footstep_carpet_001.ogg) (0.145) · [footstep_carpet_002.ogg](packs/kenney-impact-sounds/Audio/footstep_carpet_002.ogg) (0.145) · [footstep_carpet_003.ogg](packs/kenney-impact-sounds/Audio/footstep_carpet_003.ogg) (0.145) · [footstep_carpet_004.ogg](packs/kenney-impact-sounds/Audio/footstep_carpet_004.ogg) (0.145) |
| **混凝土脚步**<br>`footstep_concrete` | 5 | [footstep_concrete_000.ogg](packs/kenney-impact-sounds/Audio/footstep_concrete_000.ogg) (0.106) · [footstep_concrete_001.ogg](packs/kenney-impact-sounds/Audio/footstep_concrete_001.ogg) (0.108) · [footstep_concrete_002.ogg](packs/kenney-impact-sounds/Audio/footstep_concrete_002.ogg) (0.113) · [footstep_concrete_003.ogg](packs/kenney-impact-sounds/Audio/footstep_concrete_003.ogg) (0.110) · [footstep_concrete_004.ogg](packs/kenney-impact-sounds/Audio/footstep_concrete_004.ogg) (0.114) |
| **草地脚步**<br>`footstep_grass` | 5 | [footstep_grass_000.ogg](packs/kenney-impact-sounds/Audio/footstep_grass_000.ogg) (0.778) · [footstep_grass_001.ogg](packs/kenney-impact-sounds/Audio/footstep_grass_001.ogg) (0.674) · [footstep_grass_002.ogg](packs/kenney-impact-sounds/Audio/footstep_grass_002.ogg) (0.692) · [footstep_grass_003.ogg](packs/kenney-impact-sounds/Audio/footstep_grass_003.ogg) (0.669) · [footstep_grass_004.ogg](packs/kenney-impact-sounds/Audio/footstep_grass_004.ogg) (0.590) |
| **雪地脚步**<br>`footstep_snow` | 5 | [footstep_snow_000.ogg](packs/kenney-impact-sounds/Audio/footstep_snow_000.ogg) (0.374) · [footstep_snow_001.ogg](packs/kenney-impact-sounds/Audio/footstep_snow_001.ogg) (0.374) · [footstep_snow_002.ogg](packs/kenney-impact-sounds/Audio/footstep_snow_002.ogg) (0.374) · [footstep_snow_003.ogg](packs/kenney-impact-sounds/Audio/footstep_snow_003.ogg) (0.374) · [footstep_snow_004.ogg](packs/kenney-impact-sounds/Audio/footstep_snow_004.ogg) (0.374) |
| **木地板脚步**<br>`footstep_wood` | 5 | [footstep_wood_000.ogg](packs/kenney-impact-sounds/Audio/footstep_wood_000.ogg) (0.250) · [footstep_wood_001.ogg](packs/kenney-impact-sounds/Audio/footstep_wood_001.ogg) (0.252) · [footstep_wood_002.ogg](packs/kenney-impact-sounds/Audio/footstep_wood_002.ogg) (0.251) · [footstep_wood_003.ogg](packs/kenney-impact-sounds/Audio/footstep_wood_003.ogg) (0.252) · [footstep_wood_004.ogg](packs/kenney-impact-sounds/Audio/footstep_wood_004.ogg) (0.248) |
| **重钟铃碰击**<br>`impactBell_heavy` | 5 | [impactBell_heavy_000.ogg](packs/kenney-impact-sounds/Audio/impactBell_heavy_000.ogg) (1.480) · [impactBell_heavy_001.ogg](packs/kenney-impact-sounds/Audio/impactBell_heavy_001.ogg) (1.741) · [impactBell_heavy_002.ogg](packs/kenney-impact-sounds/Audio/impactBell_heavy_002.ogg) (0.697) · [impactBell_heavy_003.ogg](packs/kenney-impact-sounds/Audio/impactBell_heavy_003.ogg) (0.654) · [impactBell_heavy_004.ogg](packs/kenney-impact-sounds/Audio/impactBell_heavy_004.ogg) (0.301) |
| **通用轻碰**<br>`impactGeneric_light` | 5 | [impactGeneric_light_000.ogg](packs/kenney-impact-sounds/Audio/impactGeneric_light_000.ogg) (0.139) · [impactGeneric_light_001.ogg](packs/kenney-impact-sounds/Audio/impactGeneric_light_001.ogg) (0.118) · [impactGeneric_light_002.ogg](packs/kenney-impact-sounds/Audio/impactGeneric_light_002.ogg) (0.140) · [impactGeneric_light_003.ogg](packs/kenney-impact-sounds/Audio/impactGeneric_light_003.ogg) (0.138) · [impactGeneric_light_004.ogg](packs/kenney-impact-sounds/Audio/impactGeneric_light_004.ogg) (0.140) |
| **玻璃·重击**<br>`impactGlass_heavy` | 5 | [impactGlass_heavy_000.ogg](packs/kenney-impact-sounds/Audio/impactGlass_heavy_000.ogg) (0.241) · [impactGlass_heavy_001.ogg](packs/kenney-impact-sounds/Audio/impactGlass_heavy_001.ogg) (0.429) · [impactGlass_heavy_002.ogg](packs/kenney-impact-sounds/Audio/impactGlass_heavy_002.ogg) (0.247) · [impactGlass_heavy_003.ogg](packs/kenney-impact-sounds/Audio/impactGlass_heavy_003.ogg) (0.172) · [impactGlass_heavy_004.ogg](packs/kenney-impact-sounds/Audio/impactGlass_heavy_004.ogg) (0.399) |
| **玻璃·轻击**<br>`impactGlass_light` | 5 | [impactGlass_light_000.ogg](packs/kenney-impact-sounds/Audio/impactGlass_light_000.ogg) (0.210) · [impactGlass_light_001.ogg](packs/kenney-impact-sounds/Audio/impactGlass_light_001.ogg) (0.210) · [impactGlass_light_002.ogg](packs/kenney-impact-sounds/Audio/impactGlass_light_002.ogg) (0.210) · [impactGlass_light_003.ogg](packs/kenney-impact-sounds/Audio/impactGlass_light_003.ogg) (0.210) · [impactGlass_light_004.ogg](packs/kenney-impact-sounds/Audio/impactGlass_light_004.ogg) (0.210) |
| **玻璃·中击**<br>`impactGlass_medium` | 5 | [impactGlass_medium_000.ogg](packs/kenney-impact-sounds/Audio/impactGlass_medium_000.ogg) (0.543) · [impactGlass_medium_001.ogg](packs/kenney-impact-sounds/Audio/impactGlass_medium_001.ogg) (0.543) · [impactGlass_medium_002.ogg](packs/kenney-impact-sounds/Audio/impactGlass_medium_002.ogg) (0.543) · [impactGlass_medium_003.ogg](packs/kenney-impact-sounds/Audio/impactGlass_medium_003.ogg) (0.543) · [impactGlass_medium_004.ogg](packs/kenney-impact-sounds/Audio/impactGlass_medium_004.ogg) (0.543) |
| **金属·重击**<br>`impactMetal_heavy` | 5 | [impactMetal_heavy_000.ogg](packs/kenney-impact-sounds/Audio/impactMetal_heavy_000.ogg) (0.168) · [impactMetal_heavy_001.ogg](packs/kenney-impact-sounds/Audio/impactMetal_heavy_001.ogg) (0.359) · [impactMetal_heavy_002.ogg](packs/kenney-impact-sounds/Audio/impactMetal_heavy_002.ogg) (0.117) · [impactMetal_heavy_003.ogg](packs/kenney-impact-sounds/Audio/impactMetal_heavy_003.ogg) (0.207) · [impactMetal_heavy_004.ogg](packs/kenney-impact-sounds/Audio/impactMetal_heavy_004.ogg) (0.134) |
| **金属·轻击**<br>`impactMetal_light` | 5 | [impactMetal_light_000.ogg](packs/kenney-impact-sounds/Audio/impactMetal_light_000.ogg) (0.351) · [impactMetal_light_001.ogg](packs/kenney-impact-sounds/Audio/impactMetal_light_001.ogg) (0.252) · [impactMetal_light_002.ogg](packs/kenney-impact-sounds/Audio/impactMetal_light_002.ogg) (0.236) · [impactMetal_light_003.ogg](packs/kenney-impact-sounds/Audio/impactMetal_light_003.ogg) (0.482) · [impactMetal_light_004.ogg](packs/kenney-impact-sounds/Audio/impactMetal_light_004.ogg) (0.213) |
| **金属·中击**<br>`impactMetal_medium` | 5 | [impactMetal_medium_000.ogg](packs/kenney-impact-sounds/Audio/impactMetal_medium_000.ogg) (0.272) · [impactMetal_medium_001.ogg](packs/kenney-impact-sounds/Audio/impactMetal_medium_001.ogg) (0.143) · [impactMetal_medium_002.ogg](packs/kenney-impact-sounds/Audio/impactMetal_medium_002.ogg) (0.119) · [impactMetal_medium_003.ogg](packs/kenney-impact-sounds/Audio/impactMetal_medium_003.ogg) (0.254) · [impactMetal_medium_004.ogg](packs/kenney-impact-sounds/Audio/impactMetal_medium_004.ogg) (0.109) |
| **采掘/硬质敲打**<br>`impactMining` | 5 | [impactMining_000.ogg](packs/kenney-impact-sounds/Audio/impactMining_000.ogg) (0.937) · [impactMining_001.ogg](packs/kenney-impact-sounds/Audio/impactMining_001.ogg) (0.869) · [impactMining_002.ogg](packs/kenney-impact-sounds/Audio/impactMining_002.ogg) (0.805) · [impactMining_003.ogg](packs/kenney-impact-sounds/Audio/impactMining_003.ogg) (0.992) · [impactMining_004.ogg](packs/kenney-impact-sounds/Audio/impactMining_004.ogg) (0.830) |
| **木板中等撞击**<br>`impactPlank_medium` | 5 | [impactPlank_medium_000.ogg](packs/kenney-impact-sounds/Audio/impactPlank_medium_000.ogg) (0.779) · [impactPlank_medium_001.ogg](packs/kenney-impact-sounds/Audio/impactPlank_medium_001.ogg) (0.779) · [impactPlank_medium_002.ogg](packs/kenney-impact-sounds/Audio/impactPlank_medium_002.ogg) (0.779) · [impactPlank_medium_003.ogg](packs/kenney-impact-sounds/Audio/impactPlank_medium_003.ogg) (0.779) · [impactPlank_medium_004.ogg](packs/kenney-impact-sounds/Audio/impactPlank_medium_004.ogg) (0.779) |
| **板状物·重击**<br>`impactPlate_heavy` | 5 | [impactPlate_heavy_000.ogg](packs/kenney-impact-sounds/Audio/impactPlate_heavy_000.ogg) (0.489) · [impactPlate_heavy_001.ogg](packs/kenney-impact-sounds/Audio/impactPlate_heavy_001.ogg) (0.352) · [impactPlate_heavy_002.ogg](packs/kenney-impact-sounds/Audio/impactPlate_heavy_002.ogg) (0.494) · [impactPlate_heavy_003.ogg](packs/kenney-impact-sounds/Audio/impactPlate_heavy_003.ogg) (0.347) · [impactPlate_heavy_004.ogg](packs/kenney-impact-sounds/Audio/impactPlate_heavy_004.ogg) (0.559) |
| **板状物·轻击**<br>`impactPlate_light` | 5 | [impactPlate_light_000.ogg](packs/kenney-impact-sounds/Audio/impactPlate_light_000.ogg) (0.542) · [impactPlate_light_001.ogg](packs/kenney-impact-sounds/Audio/impactPlate_light_001.ogg) (0.655) · [impactPlate_light_002.ogg](packs/kenney-impact-sounds/Audio/impactPlate_light_002.ogg) (0.489) · [impactPlate_light_003.ogg](packs/kenney-impact-sounds/Audio/impactPlate_light_003.ogg) (0.528) · [impactPlate_light_004.ogg](packs/kenney-impact-sounds/Audio/impactPlate_light_004.ogg) (0.657) |
| **板状物·中击**<br>`impactPlate_medium` | 5 | [impactPlate_medium_000.ogg](packs/kenney-impact-sounds/Audio/impactPlate_medium_000.ogg) (0.609) · [impactPlate_medium_001.ogg](packs/kenney-impact-sounds/Audio/impactPlate_medium_001.ogg) (0.616) · [impactPlate_medium_002.ogg](packs/kenney-impact-sounds/Audio/impactPlate_medium_002.ogg) (0.515) · [impactPlate_medium_003.ogg](packs/kenney-impact-sounds/Audio/impactPlate_medium_003.ogg) (0.654) · [impactPlate_medium_004.ogg](packs/kenney-impact-sounds/Audio/impactPlate_medium_004.ogg) (0.534) |
| **重拳/打击**<br>`impactPunch_heavy` | 5 | [impactPunch_heavy_000.ogg](packs/kenney-impact-sounds/Audio/impactPunch_heavy_000.ogg) (0.649) · [impactPunch_heavy_001.ogg](packs/kenney-impact-sounds/Audio/impactPunch_heavy_001.ogg) (0.536) · [impactPunch_heavy_002.ogg](packs/kenney-impact-sounds/Audio/impactPunch_heavy_002.ogg) (0.457) · [impactPunch_heavy_003.ogg](packs/kenney-impact-sounds/Audio/impactPunch_heavy_003.ogg) (0.474) · [impactPunch_heavy_004.ogg](packs/kenney-impact-sounds/Audio/impactPunch_heavy_004.ogg) (0.536) |
| **中等拳击**<br>`impactPunch_medium` | 5 | [impactPunch_medium_000.ogg](packs/kenney-impact-sounds/Audio/impactPunch_medium_000.ogg) (0.431) · [impactPunch_medium_001.ogg](packs/kenney-impact-sounds/Audio/impactPunch_medium_001.ogg) (0.405) · [impactPunch_medium_002.ogg](packs/kenney-impact-sounds/Audio/impactPunch_medium_002.ogg) (0.541) · [impactPunch_medium_003.ogg](packs/kenney-impact-sounds/Audio/impactPunch_medium_003.ogg) (0.455) · [impactPunch_medium_004.ogg](packs/kenney-impact-sounds/Audio/impactPunch_medium_004.ogg) (0.543) |
| **重型软质落撞**<br>`impactSoft_heavy` | 5 | [impactSoft_heavy_000.ogg](packs/kenney-impact-sounds/Audio/impactSoft_heavy_000.ogg) (0.505) · [impactSoft_heavy_001.ogg](packs/kenney-impact-sounds/Audio/impactSoft_heavy_001.ogg) (0.572) · [impactSoft_heavy_002.ogg](packs/kenney-impact-sounds/Audio/impactSoft_heavy_002.ogg) (0.572) · [impactSoft_heavy_003.ogg](packs/kenney-impact-sounds/Audio/impactSoft_heavy_003.ogg) (0.544) · [impactSoft_heavy_004.ogg](packs/kenney-impact-sounds/Audio/impactSoft_heavy_004.ogg) (0.501) |
| **中型软质落撞**<br>`impactSoft_medium` | 5 | [impactSoft_medium_000.ogg](packs/kenney-impact-sounds/Audio/impactSoft_medium_000.ogg) (0.118) · [impactSoft_medium_001.ogg](packs/kenney-impact-sounds/Audio/impactSoft_medium_001.ogg) (0.183) · [impactSoft_medium_002.ogg](packs/kenney-impact-sounds/Audio/impactSoft_medium_002.ogg) (0.135) · [impactSoft_medium_003.ogg](packs/kenney-impact-sounds/Audio/impactSoft_medium_003.ogg) (0.140) · [impactSoft_medium_004.ogg](packs/kenney-impact-sounds/Audio/impactSoft_medium_004.ogg) (0.147) |
| **薄铁/锡罐碰击**<br>`impactTin_medium` | 5 | [impactTin_medium_000.ogg](packs/kenney-impact-sounds/Audio/impactTin_medium_000.ogg) (0.159) · [impactTin_medium_001.ogg](packs/kenney-impact-sounds/Audio/impactTin_medium_001.ogg) (0.174) · [impactTin_medium_002.ogg](packs/kenney-impact-sounds/Audio/impactTin_medium_002.ogg) (0.134) · [impactTin_medium_003.ogg](packs/kenney-impact-sounds/Audio/impactTin_medium_003.ogg) (0.215) · [impactTin_medium_004.ogg](packs/kenney-impact-sounds/Audio/impactTin_medium_004.ogg) (0.179) |
| **木质·重击**<br>`impactWood_heavy` | 5 | [impactWood_heavy_000.ogg](packs/kenney-impact-sounds/Audio/impactWood_heavy_000.ogg) (0.313) · [impactWood_heavy_001.ogg](packs/kenney-impact-sounds/Audio/impactWood_heavy_001.ogg) (0.313) · [impactWood_heavy_002.ogg](packs/kenney-impact-sounds/Audio/impactWood_heavy_002.ogg) (0.313) · [impactWood_heavy_003.ogg](packs/kenney-impact-sounds/Audio/impactWood_heavy_003.ogg) (0.313) · [impactWood_heavy_004.ogg](packs/kenney-impact-sounds/Audio/impactWood_heavy_004.ogg) (0.313) |
| **木质·轻击**<br>`impactWood_light` | 5 | [impactWood_light_000.ogg](packs/kenney-impact-sounds/Audio/impactWood_light_000.ogg) (0.266) · [impactWood_light_001.ogg](packs/kenney-impact-sounds/Audio/impactWood_light_001.ogg) (0.266) · [impactWood_light_002.ogg](packs/kenney-impact-sounds/Audio/impactWood_light_002.ogg) (0.266) · [impactWood_light_003.ogg](packs/kenney-impact-sounds/Audio/impactWood_light_003.ogg) (0.266) · [impactWood_light_004.ogg](packs/kenney-impact-sounds/Audio/impactWood_light_004.ogg) (0.266) |
| **木质·中击**<br>`impactWood_medium` | 5 | [impactWood_medium_000.ogg](packs/kenney-impact-sounds/Audio/impactWood_medium_000.ogg) (0.333) · [impactWood_medium_001.ogg](packs/kenney-impact-sounds/Audio/impactWood_medium_001.ogg) (0.333) · [impactWood_medium_002.ogg](packs/kenney-impact-sounds/Audio/impactWood_medium_002.ogg) (0.333) · [impactWood_medium_003.ogg](packs/kenney-impact-sounds/Audio/impactWood_medium_003.ogg) (0.333) · [impactWood_medium_004.ogg](packs/kenney-impact-sounds/Audio/impactWood_medium_004.ogg) (0.333) |

### Platformer SFX

19 WAV 原包；以射击、收集反馈和平台动作声为主。文件名只提供线索，尤其是 `Let down`、`Enemy` 和 `The Wall_*`，使用前请试听。作者发布页标注 CC0，并欢迎使用者告知作者。[3]
- 解压根：[listener-platformer-sfx/](packs/listener-platformer-sfx/)
- ZIP：[Sound Pack_Platformer.zip](archives/Sound%20Pack_Platformer.zip)；SHA-256：`46e95dad0d4dfea1e70a28009c72699fe20f6a0ea6f2fcd23ae9c30bc094b7fd`
- Windows 解压兼容：四个声音的文件名中 `:` 改为 ` - `，仍保留原始拼写和音频内容；原始 ZIP 未改动。对应原名：`Blink (crystal:bottom).wav`、`Blink (life:money).wav`、`Blink (relic:artifact).wav`、`Blinl (stuff:save point).wav`。不解出 `__MACOSX` 和 `._*` 元数据。

| 分类 / 用途 | 数量 | 文件（时长，秒） |
|---|---:|---|
| **长版能量射击**<br>`Blaster_long` | 1 | [Blaster_long.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Blaster_long.wav) (1.480) |
| **长版能量射击；带额外声音，试听后取舍**<br>`Blaster_long with collets` | 1 | [Blaster_long with collets.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Blaster_long%20with%20collets.wav) (2.966) |
| **短版能量射击**<br>`Blaster_short` | 1 | [Blaster_short.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Blaster_short.wav) (1.480) |
| **晶体提示候选**<br>`Blink (crystal - bottom)` | 1 | [Blink (crystal - bottom).wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Blink%20%28crystal%20-%20bottom%29.wav) (2.966) |
| **生命/金钱拾取提示候选**<br>`Blink (life - money)` | 1 | [Blink (life - money).wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Blink%20%28life%20-%20money%29.wav) (1.500) |
| **菜单提示候选**<br>`Blink (menu)` | 1 | [Blink (menu).wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Blink%20%28menu%29.wav) (1.480) |
| **遗物拾取提示候选**<br>`Blink (relic - artifact)` | 1 | [Blink (relic - artifact).wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Blink%20%28relic%20-%20artifact%29.wav) (2.966) |
| **道具/存档点提示候选；Blinl 为原拼写**<br>`Blinl (stuff - save point)` | 1 | [Blinl (stuff - save point).wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Blinl%20%28stuff%20-%20save%20point%29.wav) (2.966) |
| **砖块/硬物撞击候选**<br>`Brick` | 1 | [Brick.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Brick.wav) (1.480) |
| **原名含义不明，试听后分类**<br>`Collets down` | 1 | [Collets down.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Collets%20down.wav) (2.966) |
| **敌人相关声音，触发点待试听**<br>`Enemy` | 1 | [Enemy.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Enemy.wav) (1.480) |
| **长版枪声**<br>`Gun_long` | 1 | [Gun_long.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Gun_long.wav) (2.094) |
| **长版枪声；带额外声音，试听后取舍**<br>`Gun_long with collets` | 1 | [Gun_long with collets.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Gun_long%20with%20collets.wav) (2.966) |
| **短版枪声**<br>`Gun_short` | 1 | [Gun_short.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Gun_short.wav) (2.094) |
| **起跳候选**<br>`Jump` | 1 | [Jump.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Jump.wav) (1.480) |
| **落下或放下候选，需核对声音**<br>`Let down` | 1 | [Let down.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Let%20down.wav) (1.480) |
| **跑动候选；不要直接假设它可循环**<br>`Run` | 1 | [Run.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/Run.wav) (1.480) |
| **墙体素材长版**<br>`The Wall_long` | 1 | [The Wall_long.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/The%20Wall_long.wav) (4.452) |
| **墙体素材短版**<br>`The Wall_short` | 1 | [The Wall_short.wav](packs/listener-platformer-sfx/Sound%20Pack_Platformer/The%20Wall_short.wav) (1.480) |

### Platformer Sounds

终端、电机、滑门、脚步和重落地。带工业科幻质感，优先试听门、齿轮和链面脚步。[4]
- 解压根：[yd-platformer-sounds/](packs/yd-platformer-sounds/)
- ZIP：[yd-Sounds.zip](archives/yd-Sounds.zip)；SHA-256：`d88921e4a4c3d02acc09d605aaa02ab89fa1d9f6e28ed56d79d37e04e15241b5`
- 随包文档：[readme.txt](packs/yd-platformer-sounds/yd-Sounds/readme.txt)。

| 分类 / 用途 | 数量 | 文件（时长，秒） |
|---|---:|---|
| **电子终端/告警反馈**<br>`beep_message` | 1 | [beep_message.ogg](packs/yd-platformer-sounds/yd-Sounds/beep_message.ogg) (3.711) |
| **科幻式开启冲击**<br>`boxopen` | 1 | [boxopen.ogg](packs/yd-platformer-sounds/yd-Sounds/boxopen.ogg) (1.358) |
| **齿轮/马达启动加速**<br>`cogs` | 1 | [cogs.ogg](packs/yd-platformer-sounds/yd-Sounds/cogs.ogg) (1.509) |
| **滑门开合，方向用试听区分**<br>`door_open` | 1 | [door_open.ogg](packs/yd-platformer-sounds/yd-Sounds/door_open.ogg) (1.641) |
| **爆裂/破坏**<br>`explode` | 1 | [explode.ogg](packs/yd-platformer-sounds/yd-Sounds/explode.ogg) (0.584) |
| **射击，带电子/机器人风格**<br>`kill_shoot` | 1 | [kill_shoot.ogg](packs/yd-platformer-sounds/yd-Sounds/kill_shoot.ogg) (1.111) |
| **沉重金属落地**<br>`landing` | 1 | [landing.ogg](packs/yd-platformer-sounds/yd-Sounds/landing.ogg) (0.411) |
| **链面脚步**<br>`steps_chain` | 1 | [steps_chain.ogg](packs/yd-platformer-sounds/yd-Sounds/steps_chain.ogg) (0.352) |
| **平台脚步 A**<br>`steps_platform` | 1 | [steps_platform.ogg](packs/yd-platformer-sounds/yd-Sounds/steps_platform.ogg) (0.457) |
| **平台脚步 B**<br>`steps_platform2` | 1 | [steps_platform2.ogg](packs/yd-platformer-sounds/yd-Sounds/steps_platform2.ogg) (0.457) |
| **楼梯脚步 A**<br>`steps_stairs` | 1 | [steps_stairs.ogg](packs/yd-platformer-sounds/yd-Sounds/steps_stairs.ogg) (0.451) |
| **楼梯脚步 B**<br>`steps_stairs1` | 1 | [steps_stairs1.ogg](packs/yd-platformer-sounds/yd-Sounds/steps_stairs1.ogg) (0.352) |

### 20 Jump SFX

5 种跳跃轮廓（普通、高、低、长、短）× 4 种波形（正弦、三角、方波、锯齿）。这 20 个文件实测都是 Ogg 容器里的 Opus。[5]
- 解压根：[tomazella-20-jump-sfx/](packs/tomazella-20-jump-sfx/)
- ZIP：[TomazellaGames-20-jump-sfx-pack.zip](archives/TomazellaGames-20-jump-sfx-pack.zip)；SHA-256：`00ff442d4009ef09ffb3169eddd1fee8c2f36fca22d7afefa2abd4b56b6ea6b4`
- 随包文档：[license.txt](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/license.txt)。
- `sine` 正弦、`tri` 三角、`square` 方波、`saw` 锯齿。时长由解码后的 PCM 样本计算。

| 分类 / 用途 | 数量 | 文件（时长，秒） |
|---|---:|---|
| **普通起跳**<br>`jump` | 4 | [jump_saw.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump_saw.ogg) (0.300) · [jump_sine.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump_sine.ogg) (0.300) · [jump_square.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump_square.ogg) (0.300) · [jump_tri.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump_tri.ogg) (0.300) |
| **高跳**<br>`jump-high` | 4 | [jump-high_saw.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-high_saw.ogg) (0.300) · [jump-high_sine.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-high_sine.ogg) (0.300) · [jump-high_square.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-high_square.ogg) (0.300) · [jump-high_tri.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-high_tri.ogg) (0.300) |
| **长跳**<br>`jump-long` | 4 | [jump-long_saw.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-long_saw.ogg) (0.660) · [jump-long_sine.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-long_sine.ogg) (0.660) · [jump-long_square.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-long_square.ogg) (0.660) · [jump-long_tri.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-long_tri.ogg) (0.660) |
| **低跳**<br>`jump-low` | 4 | [jump-low_saw.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-low_saw.ogg) (0.300) · [jump-low_sine.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-low_sine.ogg) (0.300) · [jump-low_square.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-low_square.ogg) (0.300) · [jump-low_tri.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-low_tri.ogg) (0.300) |
| **短跳**<br>`jump-short` | 4 | [jump-short_saw.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-short_saw.ogg) (0.180) · [jump-short_sine.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-short_sine.ogg) (0.180) · [jump-short_square.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-short_square.ogg) (0.180) · [jump-short_tri.ogg](packs/tomazella-20-jump-sfx/TomazellaGames/SoundEffects/JumpSFX/jump-short_tri.ogg) (0.180) |

### Retro 8-bit SFX 免费版

只收录 36 个 WAV 免费样品，12 类各 3 个。随包 README 的 380 和分类总数描述的是完整版，不是本地样包；作者披露声音由合成器程序生成，合成器代码有 AI 辅助。[6]
- 解压根：[alfa-afdas-retro-8bit-free/](packs/alfa-afdas-retro-8bit-free/)
- ZIP：[Retro8BitSFX_FreeSample_36.zip](archives/Retro8BitSFX_FreeSample_36.zip)；SHA-256：`07d180536c6c92081af7db79c50138c46ab0d02de219ce9c3774f675173d6ba9`
- 随包文档：[README.txt](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/README.txt)、[LICENSE.txt](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/LICENSE.txt)。

| 分类 / 用途 | 数量 | 文件（时长，秒） |
|---|---:|---|
| **短电子提示**<br>`blip` | 3 | [blip_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/blip/blip_001.wav) (0.135) · [blip_002.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/blip/blip_002.wav) (0.052) · [blip_003.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/blip/blip_003.wav) (0.048) |
| **拾取/硬币**<br>`coin` | 3 | [coin_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/coin/coin_001.wav) (0.169) · [coin_002.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/coin/coin_002.wav) (0.217) · [coin_003.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/coin/coin_003.wav) (0.196) |
| **失败/死亡**<br>`death` | 3 | [death_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/death/death_001.wav) (0.721) · [death_002.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/death/death_002.wav) (0.696) · [death_003.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/death/death_003.wav) (0.717) |
| **拒绝/错误**<br>`error` | 3 | [error_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/error/error_001.wav) (0.291) · [error_002.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/error/error_002.wav) (0.268) · [error_003.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/error/error_003.wav) (0.384) |
| **破坏/爆炸**<br>`explosion` | 3 | [explosion_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/explosion/explosion_001.wav) (1.075) · [explosion_002.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/explosion/explosion_002.wav) (0.666) · [explosion_003.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/explosion/explosion_003.wav) (0.795) |
| **芯片风脚步**<br>`footstep` | 3 | [footstep_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/footstep/footstep_001.wav) (0.088) · [footstep_002.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/footstep/footstep_002.wav) (0.067) · [footstep_003.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/footstep/footstep_003.wav) (0.097) |
| **命中/碰击**<br>`hit` | 3 | [hit_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/hit/hit_001.wav) (0.231) · [hit_002.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/hit/hit_002.wav) (0.150) · [hit_003.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/hit/hit_003.wav) (0.086) |
| **起跳**<br>`jump` | 3 | [jump_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/jump/jump_001.wav) (0.257) · [jump_002.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/jump/jump_002.wav) (0.209) · [jump_003.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/jump/jump_003.wav) (0.148) |
| **激光/光束启动**<br>`laser` | 3 | [laser_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/laser/laser_001.wav) (0.152) · [laser_002.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/laser/laser_002.wav) (0.272) · [laser_003.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/laser/laser_003.wav) (0.207) |
| **激活/充能/完成**<br>`powerup` | 3 | [powerup_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/powerup/powerup_001.wav) (0.531) · [powerup_002.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/powerup/powerup_002.wav) (0.483) · [powerup_003.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/powerup/powerup_003.wav) (0.584) |
| **选择/确认**<br>`select` | 3 | [select_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/select/select_001.wav) (0.143) · [select_002.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/select/select_002.wav) (0.117) · [select_003.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/select/select_003.wav) (0.142) |
| **传送/切换**<br>`teleport` | 3 | [teleport_001.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/teleport/teleport_001.wav) (0.568) · [teleport_002.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/teleport/teleport_002.wav) (0.512) · [teleport_003.wav](packs/alfa-afdas-retro-8bit-free/Retro8BitSFX_Sample/teleport/teleport_003.wav) (0.407) |

## 核验与维护

- 原始 ZIP 字节未改动；个别网站给出的下载文件名与发布页不同，归档时采用发布页所列名称。用 ZIP CRC 和解压字节比对验证内容；每条音频经过 FFmpeg 解码检查。有些时长显示至毫秒作快速参考。
- 复制或转码只针对选中的工作副本，避免改动原始 ZIP 和素材。`music/sfx/` 下的 `.gitkeep` 是触发目录占位，不是素材清单。
- 如后续增加素材，请同样记录作者、原始发布页、授权、版本、真实编码与对应触发候选。

## Sources

[1] https://opengameart.org/content/interface-sounds — Kenney — Interface Sounds（作者发布）
[2] https://kenney.nl/assets/impact-sounds — Kenney — Impact Sounds
[3] https://opengameart.org/content/sound-effects-for-platformer — Listener — Sound effects for platformer
[4] https://opengameart.org/content/platformer-sounds-terminal-interaction-door-shots-bang-and-footsteps — yd — Platformer Sounds
[5] https://tomazellagames.itch.io/jump-sfx-free — TomazellaGames — 20 Free 8-bit Jump Sound Effects Pack
[6] https://alfa-afdas.itch.io/retro-8-bit-sfx-pack-380-chiptune-sound-effects-cc0 — alfa_afdas — Retro 8-Bit SFX Pack（免费样包）
[7] https://docs.godotengine.org/en/stable/tutorials/io/runtime_file_loading_and_saving.html — Godot 官方文档：加载音频及 Ogg/Opus 注意事项
[8] https://kenney.nl/assets/interface-sounds — Kenney — Interface Sounds（官网）
