# 《单人同行》三段跨层过场

打开[本地审片页](preview.html)，点击第一段可连续播放三次跨层，共 **10 镜、50 秒**。选片名可直达，按 **E** 或标准手柄 **Y** 跳段，每段开头的 0.6 秒有防误触保护。原开场与尾声的成片保存在 [archive](archive/)，供制作回查。

| 脚本名称 | 楼层事件 | 触发点 | MP4 成片 | Godot 素材 | 镜数 / 时长 |
| --- | --- | --- | --- | --- | --- |
| `Cutscene_1_ToLab` | `living_to_lab` | 生活区梯井首次双侧协作通关，下行到二层 | [迟到的手](films/late_hand.mp4) | [OGV](films/late_hand.ogv) | 3 镜 / 15 秒 |
| `Cutscene_2_ToWarehouse` | `lab_to_warehouse` | 样本间共享箱和光学标定室完成，货梯下行 | [空着的身份栏](films/identity.mp4) | [OGV](films/identity.ogv) | 3 镜 / 15 秒 |
| `Cutscene_3_ToMutatedLab` | `warehouse_return` | 验证 E-07 货轨和共感谐振节点，乘检修梯上行 | [03:00:00](films/three_am.mp4) | [OGV](films/three_am.ogv) | 4 镜 / 20 秒 |

## 逐镜字幕、画面与声音

两种成片均为 2048 × 1152、24 fps，有效画面为 2048 × 872。每镜 4.5 秒，字幕居中排在下方黑边，环境声独立于文字。台账上的栏目与总台的站钟仍在画面内。前两段首尾各留 0.75 秒，第三段各留 1 秒。

[分镜数据](storyboard.json)中，`script_id` 对应下列脚本名称，`shots[].caption` 是该镜的完整字幕，`start_ms` 从本段起点计算。`duration_ms` 是本镜持续时间，`cues` 的毫秒数相对于本镜起点。修改字幕后重导对应片名，MP4 与 OGV 都会带上新文字。原画 PNG 单独保存，宽 1671–1672 像素。

### Cutscene_1_ToLab · 《迟到的手》

| 镜号 / 段内时间 | 字幕原文 | 画面 | 声音 |
| --- | --- | --- | --- |
| 01/03 · 0.75–5.25 秒 | 他们建起这座站，是为了追问那一秒的空白。 | [下行](frames/02_01.png)。金属栅格从眼前掠过，轿厢上方的最后一条暖光被冷白色吞没。 | 曳引电机起转。 |
| 02/03 · 5.25–9.75 秒 | 想伸手与手伸出去之间，像隔了一根软竹竿。 | [驻留第三十六小时](frames/02_02.png)。闪回至 2033 年 K-14 载人舱。水袋漂过，紫色手影留在原地，白手套才伸向袋口。 | 只听见服内呼吸和布料的轻擦。 |
| 03/03 · 9.75–14.25 秒 | 坐标重合，两侧却各自独立。 | [红刻线](frames/02_03.png)。回到现在。梯门开向空荡的观察廊。许衡朝窗框看，红刻线从玻璃一直划到金属上。 | 门轨停下，实验区换气声出现。 |

### Cutscene_2_ToWarehouse · 《空着的身份栏》

| 镜号 / 段内时间 | 字幕原文 | 画面 | 声音 |
| --- | --- | --- | --- |
| 01/03 · 0.75–5.25 秒 | 传力是双向的，可断了线的风筝拉不回来。 | [换层](frames/03_01.png)。冷白的二层墙板升出视野，黑铁吊梁和暗橙作业灯从货梯下方出现。 | 货梯链条绷紧，轮组沉沉滚过。 |
| 02/03 · 5.25–9.75 秒 | 暗号与手艺都在，里面的“他”却换了别人。 | [错接](frames/03_02.png)。二号测试间的红灯闪动。方铭和沈彻的头同时垂下，紫绿两道虚影在两把椅子之间交叉、重接。 | 压低的警报只响两次，继电器吸合。 |
| 03/03 · 9.75–14.25 秒 | 那天，整座站的身份栏空着。 | [悬笔](frames/03_03.png)。回到现在。台账的暗号和手艺两栏各有一个勾。「身份确认」没有签名，墨水在纸上洇开。 | 货梯在远处停下，纸页轻响。 |

### Cutscene_3_ToMutatedLab · 《03:00:00》

| 镜号 / 段内时间 | 字幕原文 | 画面 | 声音 |
| --- | --- | --- | --- |
| 01/04 · 1–5.5 秒 | 三百六十个节点，把整座站变成了一口共鸣的钟。 | [上行](frames/04_01.png)。检修梯越过冷白舱壁，门框两侧各错开一道紫绿轮廓。 | 电机由远至近，出现轻微拍频。 |
| 02/04 · 5.5–10 秒 | 脉冲没有衰减——海浪掀翻了所有人的连接。 | [启动](frames/04_02.png)。闪回。站钟走过整点。林致远按下红键，屏上蓝点依次亮起。第一圈尚未熄灭，第二圈已追上来。 | 按键声后回波折返，间隔缩短。 |
| 03/04 · 10–14.5 秒 | 躯壳停在了最后一秒的动作里。 | [差十厘米](frames/04_03.png)。三层老周攥住手轮再拧半圈，身子往下滑。二层林致远扑向总闸，指尖停在拉杆前十厘米。 | 手轮涩响半圈，余下的嗡声骤然断掉。 |
| 04/04 · 14.5–19 秒 | 唯独一门之隔的独立回路，护住了那个孩子。 | [三步](frames/04_04.png)。一层走廊传来三步。苏晴额头抵住护理舱门框；门后的绿灯保持常亮。 | 三步之后是额头碰上门框的一声轻响。 |

## F5 测试程序

导入 `code/project.godot` 后按 **F5**，或在 Windows 双击 `code/Play TURN.cmd`。测试程序从《迟到的手》起播，三段播完后循环。空格暂停或继续，左右方向键逐镜定位并可跨段，E 或标准手柄 Y 在每段前 0.6 秒后跳段，F11 切换全屏，Esc 淡出返回标题。[测试场景](../../../code/floors/story/CutscenePreview.tscn) · [播放器](../../../code/floors/story/cutscene_preview.gd)

换片后在仓库根目录运行以下命令。同步工具只复制分镜表和其中引用的三份 OGV 到 `res://assets/narrative/shorts/`。测试关直接播放成片内的字幕与声音。可调用场景的 `seek_to(1, 2)` 定位到第二段第三镜，两个下标均从零开始。

```powershell
python -B code/tools/sync_cutscene_art.py
python -B code/tools/sync_cutscene_art.py --check
godot --headless --path code --script res://tests/cutscene_preview.gd
```

## 正篇楼层调用参考

以下示例用于将来接入正篇楼层出口。复用 F5 已同步的成片与分镜表；若使用下文的可收集文稿示例，另将 `records.json` 复制到同目录，并在导出预设中包含需要直接读取的 JSON 文件。

在全屏 `Control` 下添加 `VideoStreamPlayer`，命名为 `Film`，设为全矩形并勾选 `Expand`。外层用 `AspectRatioContainer` 保持 16∶9，防止超宽或窄屏拉伸。过场宿主在开始时冻结角色输入、暂时淡出正在播放的关卡音轨；在 `cut_finished` 回调中恢复输入并执行对应楼层切换。自然播完与跳过共用同一出口，避免重复换层。以下是以 `event` 调用一段短片的最小示例。

```gdscript
extends Control

signal cut_finished(event_id: String)
const BASE := "res://assets/narrative/shorts/"
@onready var film: VideoStreamPlayer = $Film
var cuts := {}
var active_event := ""

func _ready() -> void:
    var board: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BASE + "storyboard.json"))
    for reel in board["reels"]:
        cuts[reel["event"]] = reel["video"]
        cuts[reel["script_id"]] = reel["video"]
    film.finished.connect(_finish)
    hide()

func play_event(event_id: String) -> bool:
    if active_event != "" or not cuts.has(event_id):
        return false
    var stream := load(BASE + str(cuts[event_id])) as VideoStream
    if stream == null:
        return false
    active_event = event_id
    film.stream = stream
    show()
    film.play()
    return true

func _input(event: InputEvent) -> void:
    if active_event != "" and event.is_action_pressed("skip_cutscene"):
        get_viewport().set_input_as_handled()
        if film.stream_position >= 0.6:
            _finish()

func _finish() -> void:
    if active_event == "":
        return
    var completed := active_event
    active_event = ""
    film.stop()
    hide()
    cut_finished.emit(completed)
```

例如，梯井出口调用 `play_event("living_to_lab")`，在 `cut_finished` 收到同一事件后进入二层。Input Map 的 `skip_cutscene` 绑定 E 和手柄上方面键 Y。若宿主通过暂停整个 SceneTree 冻结玩法，将过场节点设置为暂停时仍处理输入和播放。也可用脚本名称调用，例如 `play_event("Cutscene_1_ToLab")`。完成信号返回调用时传入的标识。成片已包含逐镜字幕，直接播放即可。

## 文稿与收集

[30 份文稿全文](../../../docs/可收集文稿.md)和[档案数据](records.json)按一层 7、二层 9、三层 7、重返二层 7 分组。每项的 `id` 用于保存和去重，`title`、`body` 供阅读界面显示，`location` 供制关定位，`tier` 为 `main` 或 `optional`。档案夹按 `id` 排序并预留未收集编号。「重返二层」组使用 L4 前缀。主线用暖黄或冰蓝高光，支线用普通白色纸页。正文以去空白后的可见字符计，含标点，主线 35–60 字，支线 60–100 字。原方案逐条星标合计 13 份，为落实总纲的 12 主线、18 支线，苏晴的未发送语音 L4_04 作为支线，事故过场已交代她奔向护理舱的行动。

```gdscript
var by_id := {}
var records: Array = JSON.parse_string(FileAccess.get_file_as_string(BASE + "records.json"))
for record in records:
    by_id[record["id"]] = record
var bedside: Dictionary = by_id["L1_01"]
# 阅读框分别显示 bedside["title"] 与 bedside["body"]。
```

## 从源帧重导

在仓库根目录使用 Python 3、NumPy、OpenCV、Pillow、SciPy、SoundFile 和具有 libtheora、libvorbis、libx264、AAC 编码器的 FFmpeg。字体默认使用 Windows 微软雅黑，可用 `--font` 指定本机其他含简体中文的字体。拟音混合使用仓库中已有的门、机关与脚步 WAV，并生成排液、通风、时钟及标定回声。下面首条命令重导全部成片，第二条只重导《03:00:00》。

```powershell
python -B art/cutscenes/shorts/render.py --ffmpeg ffmpeg
python -B art/cutscenes/shorts/render.py three_am --ffmpeg ffmpeg --font C:/Windows/Fonts/msyh.ttc
```
