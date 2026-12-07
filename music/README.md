# 《单人同行》 音乐与音效

`music/sfx/` 保存角色动作和机关的源 WAV。当前定稿取自 `test` 上的 `918dc3b`（`audio-test-over1`），包含 **71 个可播放事件、126 条原创 WAV**，单条最长 **333 毫秒**。素材规格为 **44.1 kHz、16 位、单声道 PCM**。

## 楼层 BGM

正篇使用 `music/bgm/` 中四组共十二首 MP3。每层初到时先保留 9–24 秒环境留白，一首自然结束后随机安静 75–180 秒再播下一首。同层三首打乱顺序，听完一轮才重新抽取，两轮交界也避免连播同曲。

| 剧情阶段 | 源目录 | 曲目 |
| --- | --- | --- |
| 生活区 | [生活区](bgm/生活区/) | The Hull Groans、The Room After Midnight、The Unfinished Lullaby |
| 初访实验区 | [实验区1](bgm/实验区1/) | Glass Horizon、Observation Level Seven、Room Under Glass |
| 仓库区 | [仓库区](bgm/仓库区/) | Cold Iron Corridor、Locked in the Iron Hall、Ten Miles Under |
| 重返二层 | [实验区2](bgm/实验区2/) | Behind the Bulkhead、Observation Ward Seven、Section Four Lockdown |

同层换房或切换表里时共用一个播放器。暂停菜单和跨层分镜冻结音乐与倒计时，新楼层启用自己的曲库。BGM 在主音量基础上以 −18 dB 播放，给脚步与机关反馈留出空间。机制主线与剧情版共用 `code/floors/story/<区>/Score.tres` 中的分区曲单。运行副本与回放方法见[音频接入指南](for_agent.md)。

《落幕》的专用配乐是 [《Beneath the Wooden Bough》](bgm/片尾曲/Beneath_the_Wooden_Bough.mp3)，由片尾播放器随画面起播，播完或跳过时淡出。[片尾接入说明](../docs/游戏剧情.md#五片尾落幕)

## 查找和选择素材

目录按 `sfx/<类别>/<动作或机关>/<触发态>/` 排列。最末级目录就是一个事件。同一个事件有多条素材时，按 `备选1.wav`、`备选2.wav` 等编号，试听关默认使用备选 1。记录选音时同时记下事件路径和备选编号。

| 想试听的动作 | 源素材目录 | 测试时观察什么 |
| --- | --- | --- |
| 跑步和蹲走 | `sfx/character/running/footstep/` | 四个备选依次是草土、砂砾、石面和木板。跑步是轻微的鞋底沙沙声。蹲走沿用选中的脚步声，音量更低、间隔更长。 |
| 起跳和落地 | `sfx/character/jumping/takeoff/`、`sfx/character/jumping/land/` | 起跳是 100 毫秒的轻气流声，落地是 100 毫秒的柔和触地声。落地备选依次是草土、砂砾和石面。 |
| 冲刺和跳板 | `sfx/character/dashing/`、`sfx/mechanisms/spring/launch/` | 分别试听启动、自然收势、撞墙和跳板弹起。 |
| 手按按钮与脚踩压板 | `sfx/mechanisms/button/`、`sfx/mechanisms/pressure_plate/` | 手按按钮在手指触点播放按下声，按钮弹起时播放释放声。踩下压板和离开压板也各有反馈。 |
| 推拉木箱与扳动拉杆 | `sfx/character/pull_push/`、`sfx/mechanisms/crate/`、`sfx/mechanisms/lever/` | 木箱分别试听抓握、顶住、滑动和松手。站在拉杆旁来回拨动，对照角色单次推拉和机关声音。 |
| 滑门、桥与其他机关 | `sfx/mechanisms/` | 滑门的开启及关闭各有两个备选，单条 300 毫秒。切换机关状态时对照声音结束和动画到位的时机。 |

转身 `character/turning/pivot` 和跑停 `character/running/stop` 保留事件目录，状态为静音。循环音的 WAV 是一个短循环单元，实机播放时长由机关状态决定。

## 在游戏里试听

从 `music/sfx/` 试听候选 WAV，再用 Godot 打开已接入该音效的房间，按 **F6** 验证触发与动作。需要检查离开房间或切换表里侧时的声音，再打开楼层总图。

历史版本使用八房间 AudioLab 和 **M** 键选音面板。当前主工程的 Room 和 Player 接口已变，AudioLab 会报脚本解析错误。验收版本及操作见 [AudioLab 说明](../code/tests/audio-binging/README.md)。

## 将定稿同步到音乐分支

`feature/music` 保存源库。音效试听关及它的运行副本位于 `test` 的 `code/tests/audio-binging/`，美术测试位于 `test` 的 `code/tests/art_binding/`。发布音效时按路径取出 `music/sfx/`，即可同时带上新增、替换和删除。

从仓库根目录操作。第一次同步前先用 `git status --short --branch` 查看当前分支和工作区。如果还没切到音乐分支，从干净的工作区执行以下命令。

```powershell
git switch feature/music
git pull --ff-only
```

更新成功后取出试听定稿。下次同步时，将 `918dc3b` 换成本次验收通过的源提交。已将定稿暂存时，可直接进入核对。

```powershell
git restore --source=918dc3b --staged --worktree -- music/sfx/
```

检查待提交清单。仅提交音效库时，所有暂存路径都以 `music/sfx/` 开头。第二条命令核对暂存的源库与定稿一致，退出码为 0 时通过。

```powershell
git diff --cached --name-status
git diff --cached --exit-code 918dc3b -- music/sfx/
```

核对通过后提交，再按团队流程推送。

```powershell
git commit -m "Sync finalized sound effects"
git push origin feature/music
```

事件 ID、播放触发点、素材时长和回归命令见 [音效接入指引](for_agent.md)。
