# 《单人同行》 标题美术

原始参考为项目的[像素观察廊](../cutscenes/shared/observation_gallery.png)。两张素材均由内置 ImageGen 生成，底图缩至原生像素尺寸并限制为 36 色，运行时使用最近邻放大。

| 素材 | 规格与用途 |
| --- | --- |
| [calibration_bay.png](calibration_bay.png) | 320 × 180，16:9。双侧校准环、光针和检修廊作为标题底图。 |
| [interference_spark.png](interference_spark.png) | 13 × 13，透明 PNG。作为 `MainMenu.tscn` 中 `Particles` 的纹理，发射范围、速度和淡入淡出在场景内配置。 |

修改源图后，从仓库根目录运行 `./code/tools/Sync-PixelArt.ps1` 同步到 `code/assets/art/main_menu/`。菜单确认声来自 `music/sfx/mechanisms/button/press/备选1.wav`，运行副本为 `code/assets/audio/menu/confirm.wav`。

标题与菜单使用方舟像素字体 12px 简中比例字形。字体原版和 SIL OFL 授权文件保存在 `code/assets/fonts/`。

## 生成提示词

### 双侧标定舱

> Original native low-resolution 16:9 science fiction pixel art. Orthographic observation bay, twin calibration apparatus on the right, segmented bronze and ivory rings around two luminous pins, navy supports, amber lamps, turquoise circuit traces. Left 42 percent quiet shadow. Bold 320×180 square pixel clusters, limited indexed palette, catwalks, no text or characters.

### 干涉光点

> A single isolated tiny glowing pixel-art particle sprite for the original sci-fi platform game 《单人同行》, genuinely transparent background. Center an icy turquoise square diamond cross spark, hard square pixels as if drawn in an 11 by 11 pixel canvas, the center near white and 4 short icy mint arms surrounded by just one tier of deep teal semi-transparent square pixels. One central point only, perfectly centered, no extra particles, no lines extending outward, no other elements, no text and no backdrop. Sprite preview enlarged with nearest neighbor, simple game effect for drifting lab interference dust.
