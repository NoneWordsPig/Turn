# TURN 关卡制作指南

用 Godot 4.6.3 标准版打开项目。项目使用 GDScript。本文中的 `res://` 指仓库的 `code/` 目录。

## Windows 快速试玩

双击仓库中的 `code/Play TURN.cmd` 即可从第一关开始。启动器会查找 PATH 中的 godot.exe；首次找不到时，在弹窗中选已解压的 Godot 4.6.3 程序（.exe）。选择只记在本机的 `code/.godot/launcher-path.txt` 中。下次可直接双击；想更换引擎时删除这个记录文件。制作关卡按下面的方法进入编辑器。

## 第一次打开

1. 在 Godot 项目管理器点 **导入 / Import**，选择 `code/project.godot`，导入并编辑。
2. 在左下角 **文件系统 / FileSystem** 双击 `levels/Relay.tscn`。切到顶部 **2D**。左侧是节点树，中间是关卡，右侧 **Inspector / 检查器** 显示所选节点的参数。
3. 按 **F6** 只玩当前打开的关卡，**F8** 停止，**F5** 从项目入口玩。浅色方块是当前角色，金色框是出口。A/D 或左右键移动，空格跳跃，Tab 在表世界 A 和里世界 B 之间换人，E 操作近处开关，I 检查，R 重置当前关。任一角色掉出关卡都会重置两人和机关。
4. 先试一次示例。先让 A 走到虚桥前停下。按 Tab，镜头转到里世界的 B。让 B 向右跳上小平台，靠近开关按 E。再按 Tab 回到等在桥头的 A，走过桥进入出口。

## 从模板画一关

1. 打开 `res://levels/LevelTemplate.tscn`，立即用 **场景 → 场景另存为 / Save Scene As** 保存为 `res://levels/MyLevel.tscn`。检查当前标签名再开始编辑。模板本身兼作示例第二关。
2. 点场景树顶层节点，在 Inspector 改 **Level Title**。展开 **Surface** 和 **Inner**，各有自己的 **Terrain**。点世界节点旁的小眼睛，单独显示要画的世界。表地形为暖色，里地形为蓝色。编辑器里的眼睛方便作画，运行时始终从表世界开始。
3. 选中该世界的 **Terrain**，在底部 **TileMap** 面板的图块列表选中方块，选画笔，在中央画布左键绘制，右键擦除。每格 32 × 32，图块已有实体碰撞。想两边都有地面，在两个 Terrain 的相同格子各画一次。保留各层原配的 Tile Set。
4. 分别选 **Surface → A** 和 **Inner → B**，用移动工具（W）设置各自的出生点，脚底略高于所属世界的地面。保留两个节点的名称和父节点。位置用 Inspector 的 **Transform → Position** 微调。调玩家手感可改 **Run Speed / Jump Speed / Gravity**。Y 向下增加，根节点的 **Fall Limit** 应大于关卡最低可玩位置。
5. Ctrl+S 保存，F6 测试出生、跳跃和两侧地形。Tab 把键盘和镜头交给另一位角色。两人始终各自在本世界接受重力和碰撞，空中换人后，之前的角色会继续运动直到落地。

## 放置机关，做一个自己的联动

在场景树先选 **Inner**，再从文件系统把 `components/Switch.tscn` 拖到 2D 画布。检查新实例在树中是否属于 Inner，若不属于，就在树中把它拖到 Inner 节点上。选实例根节点调参数，不需要打开组件文件。按相同方式在 **Surface** 放置 `Door.tscn`，让门的底边贴到地面。

| 组件 | 放置与参数 |
| --- | --- |
| Switch | **Channel** 填 `door_1`，**Reach** 是以像素计的操作距离。放在玩家能靠近处。 |
| Door | **Channel** 同样填 `door_1`。默认 **Solid When Powered** 关闭，通电后门变淡并可以穿过。 |
| Bridge | 放在断口，默认通电时才实心，长度 320 像素。与控制它的开关填同一个 Channel。 |
| Platform | 固定实体平台，适合布置跳跃落脚点。 |
| Exit | 金框是区域触发器。走入当前世界的金框会结束或进入下一关。 |

同一关内，相同 Channel 的所有开关共同翻转一个开/关值，所有对应的门和桥一起响应。不同关卡的通道互相独立，起始均为关闭。要删除机关，选场景树里的实例根节点按 Delete。要复制，选中实例按 Ctrl+D 再拖走。若要另做一套独立机关，给新开关和新门换相同的新名称。

## 调试与验收

- 在 Godot 顶部 **调试 / Debug → 可见碰撞形状 / Visible Collision Shapes** 勾选碰撞显示，再按 F6。两个世界的物理形状都可能出现在调试叠图中，每个角色只与自己世界的实体碰撞。平时游玩可取消勾选。
- 游戏左上显示当前世界，靠近可用开关出现 E 提示。按 **I** 同时查看 A、B 坐标、各机关的名称、通道与实体状态。开关亮起但门没动时，先核对双方的 Channel 和门的 Solid When Powered。
- 验收自己的门：先在表世界碰到关着的门，在里世界拨动开关，切回表世界穿过门；按 R 应回到出生点，门再次挡路。把开关 Reach 调小，重新 F6，确认需要靠得更近。编辑关卡时改本地场景，运行中的 Remote 树供临时检查。

## 连关与分享

1. 保存新关后，打开上一关，选中属于某一世界的 **Exit**，在 **Next Level** 右侧点文件夹，选 `res://levels/MyLevel.tscn`。保存上一关，F6 从上一关走进出口验证。Next Level 留空表示通关。多个出口可选不同目的地。移动或改名目标文件后再检查这个路径。
2. 用同一版本框架的队友可以直接交换 `code/levels/MyLevel.tscn`。有自制图块、组件或素材时，一起提交依赖文件，并保留相对于 `code/` 的路径。建议每人编辑自己的关卡文件。
3. **图形化导出**：Godot 的 **项目 → 将项目打包为 ZIP / Pack Project as ZIP** 可以分享完整可编辑工程。收件人解压，导入其中的 project.godot，再打开目标关卡按 F6。
4. **指定分享包的默认起点**：Windows 下在仓库根目录打开 PowerShell，运行 `./code/tools/Export-Level.ps1 -Level MyLevel.tscn -OutZip ./MyLevel.zip`。选择一个尚不存在的输出文件。包内含工程、其他关卡和素材，以便串关；包内 F5 从指定关卡开始。源工程的入口不变。
5. 团队复测可用 Godot 命令行，在仓库根目录运行 `godot --headless --path code --fixed-fps 60 --script res://tests/playthrough.gd`。若 godot 不在 PATH，用本机 Godot 可执行文件路径替换它。

## 后续接手

关卡保存地形、出生点、机关实例和出口路径。公共组件在 `res://components/`，机制脚本在 `res://scripts/`。美术资源放 `res://assets/art/`，音乐放 `res://assets/music/`。以后添加标题界面，可把标题场景设为项目主场景，再由开始按钮加载首关；关卡仍可 F6 运行。入场动画可放在所属场景的 AnimationPlayer。Tab 是项目设置 **Input Map → turn** 的原型绑定，操作方式可在这里替换；更换后同步更新操作提示。

图块工具参考 [Godot 原生 TileMapLayer](https://docs.godotengine.org/en/4.6/classes/class_tilemaplayer.html)。
