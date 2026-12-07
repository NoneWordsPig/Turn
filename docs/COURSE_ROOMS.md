# 机制路线房间索引

四层主线各有 20 间，共 80 间。下表按首次游玩的推荐顺序排列，房间之间的方向和侧路见后面的连接表。点击房名可查看独立场景，在 Godot 打开该场景后按 F6 即可单独试玩。要测试两个房间之间的往返，请打开所在楼层的整层场景后按 F6。

现有关卡的贴图修复、窗口验证和逐房玩法判断见[80 房质量审查](COURSE_QUALITY_REVIEW.md)。下一轮机关设计沿用下表房序，各房计划加入的玩法见[新增机关逐房分配](MECHANISM_ROOM_PLAN.md)。

| 顺序 | 生活区 | 实验区 | 仓库区 | 异变实验区 |
| --- | --- | --- | --- | --- |
| 1 | [LivingStart（手作）](../code/floors/01_living/LivingStart.tscn) | [一道直光](../code/floors/02_lab/Lab01.tscn) | [压板称重](../code/floors/03_storage/Storage01.tscn) | [第一对跷板](../code/floors/04_lab_return/LabReturn01.tscn) |
| 2 | [Living_1（手作）](../code/floors/01_living/Living_1.tscn) | [折角](../code/floors/02_lab/Lab02.tscn) | [留重过桥](../code/floors/03_storage/Storage02.tscn) | [断桥换手](../code/floors/04_lab_return/LabReturn02.tscn) |
| 3 | [Living_2（手作）](../code/floors/01_living/Living_2.tscn) | [照亮落脚点](../code/floors/02_lab/Lab04.tscn) | [高架转运](../code/floors/03_storage/Storage07.tscn) | [折角回声](../code/floors/04_lab_return/LabReturn03.tscn) |
| 4 | [Living_3（手作）](../code/floors/01_living/Living_3.tscn) | [分光台](../code/floors/02_lab/Lab05.tscn) | [弹射托盘](../code/floors/03_storage/Storage08.tscn) | [先送后接](../code/floors/04_lab_return/LabReturn06.tscn) |
| 5 | [高台借距](../code/floors/01_living/Living05.tscn) | [分时光闸](../code/floors/02_lab/LabAnnex02.tscn) | [空中换轨](../code/floors/03_storage/StorageAnnex05.tscn) | [旧桥渡车](../code/floors/04_lab_return/LabReturn07.tscn) |
| 6 | [梁下起身](../code/floors/01_living/LivingAnnex01.tscn) | [对射台](../code/floors/02_lab/LabAnnex03.tscn) | [安全行程](../code/floors/03_storage/Storage09.tscn) | [双层回环](../code/floors/04_lab_return/LabReturnAnnex04.tscn) |
| 7 | [一脚换气](../code/floors/01_living/Living06.tscn) | [错层校准](../code/floors/02_lab/Lab08.tscn) | [低顶输送](../code/floors/03_storage/StorageAnnex06.tscn) | [断层斜廊](../code/floors/04_lab_return/LabReturn08.tscn) |
| 8 | [沉井回弹](../code/floors/01_living/LivingAnnex02.tscn) | [撤去踏板](../code/floors/02_lab/Lab09.tscn) | [两段行车](../code/floors/03_storage/Storage10.tscn) | [断续节拍](../code/floors/04_lab_return/LabReturnAnnex05.tscn) |
| 9 | [踏板的两面](../code/floors/01_living/Living07.tscn) | [平行光廊](../code/floors/02_lab/LabAnnex04.tscn) | [踏板渡河](../code/floors/03_storage/StorageAnnex07.tscn) | [错层回环](../code/floors/04_lab_return/LabReturn12.tscn) |
| 10 | [借桥还路](../code/floors/01_living/LivingAnnex03.tscn) | [上下两站](../code/floors/02_lab/Lab11.tscn) | [隔层装箱](../code/floors/03_storage/Storage11.tscn) | [岔路回台](../code/floors/04_lab_return/LabReturnAnnex08.tscn) |
| 11 | [沿窗上行](../code/floors/01_living/Living08.tscn) | [一束光两扇门](../code/floors/02_lab/Lab12.tscn) | [借箱登架](../code/floors/03_storage/StorageAnnex08.tscn) | [回钩配重](../code/floors/04_lab_return/LabReturn13.tscn) |
| 12 | [单向夹层](../code/floors/01_living/LivingAnnex04.tscn) | [分岔出口](../code/floors/02_lab/LabAnnex06.tscn) | [卸载再上锁](../code/floors/03_storage/Storage12.tscn) | [交错齿轨](../code/floors/04_lab_return/LabReturn14.tscn) |
| 13 | [第一道裂纹](../code/floors/01_living/Living09.tscn) | [逆折双镜](../code/floors/02_lab/LabAnnex07.tscn) | [锁步顶杆](../code/floors/03_storage/StorageAnnex09.tscn) | [盲角渡台](../code/floors/04_lab_return/LabReturnAnnex09.tscn) |
| 14 | [三折裂层](../code/floors/01_living/LivingAnnex05.tscn) | [同频校准](../code/floors/02_lab/Lab15.tscn) | [二次核验](../code/floors/03_storage/Storage13.tscn) | [破壁取位](../code/floors/04_lab_return/LabReturn15.tscn) |
| 15 | [冲破薄墙](../code/floors/01_living/Living10.tscn) | [光栅小径](../code/floors/02_lab/Lab16.tscn) | [两人接货](../code/floors/03_storage/StorageAnnex10.tscn) | [双槽天井](../code/floors/04_lab_return/LabReturn17.tscn) |
| 16 | [初次换手](../code/floors/01_living/Living12.tscn) | [行进光闸](../code/floors/02_lab/LabAnnex08.tscn) | [卸货后封舱](../code/floors/03_storage/StorageAnnex11.tscn) | [反照重台](../code/floors/04_lab_return/LabReturnAnnex12.tscn) |
| 17 | [脚下的按钮](../code/floors/01_living/Living14.tscn) | [折线转运](../code/floors/02_lab/Lab17.tscn) | [顶杆的两面](../code/floors/03_storage/Storage16.tscn) | [逆向联程](../code/floors/04_lab_return/LabReturn21.tscn) |
| 18 | [冷却池](../code/floors/01_living/Living15.tscn) | [双室对焦](../code/floors/02_lab/Lab18.tscn) | [悬挑取货](../code/floors/03_storage/StorageAnnex13.tscn) | [分束逆流](../code/floors/04_lab_return/LabReturn22.tscn) |
| 19 | [桥下回收](../code/floors/01_living/LivingAnnex08.tscn) | [两侧串光](../code/floors/02_lab/LabAnnex09.tscn) | [移动高台](../code/floors/03_storage/Storage18.tscn) | [末段接线](../code/floors/04_lab_return/LabReturn25.tscn) |
| 20 | [生活区环廊](../code/floors/01_living/Living21.tscn) | [末端分束](../code/floors/02_lab/Lab21.tscn) | [总装落井](../code/floors/03_storage/Storage21.tscn) | [最后一道沟](../code/floors/04_lab_return/LabReturn26.tscn) |

<!-- route atlas -->
### 推荐试玩

- **四房光路**沿实验区的 `Lab17 → Lab18 → LabAnnex09 → Lab21` 横穿三个房间边界。在 `Lab18`，A 调两处分光角度，B 经刺道到高架核验按钮。里侧接线图标出了两组接收器各自应当亮起的一端。下一间转动弯头，把来光从下方排放口引向上方棱镜，B 登到另一侧的阀台给 A 的热区放水。最后一间同时读取远端来光和本房的镜阵。单测整条线路时请运行 `02_lab/Lab.tscn`。
- **实验区第 16 间「行进光闸」**。A 从右下方借新踏板跳上第二层，再沿高台向左按下按钮。B 从右井跳上里侧踏沿，向左冲刺到上层平台，逐级跳到感应器。两处信号齐备后，检修门和中央井盖一起开启。中央落口通往 `Lab17` 的高层踏面。
- **总装落井**在仓库最后一间。上半段沿用装箱、开电梯和高处验收。下半段的两条刺井各有四排错开的拦板。先看下一排的干净边沿，收住横移，再从边端迈出。B 要在井底开排气按钮，A 才能走进底部换层门。排气后可从井底左侧坐维修升降台回去。
- **末段接线**在第四层倒数第二间。A 把棱镜对准上方目标，然后从箱子右侧把箱子推到棱镜和直通接收器之间。上端有光、直通末端处于阴影时，里侧火槽才会冷却。B 越过火槽登上验压台，A 的门随之打开。

| 房间 | 首次通关时的关键动作 |
| --- | --- |
| 生活区 · 沿窗上行 | 从下方入口向对侧攀升，在一格厚的檐板上横移到天窗口，再跳入上房。回来时可以沿整条斜廊下降。 |
| 生活区 · 冷却池 | A 在右岸放水。里侧火光熄灭后水面仍会冒蒸汽，等水位涨满，B 再走过池底，到另一岸开启 A 脚下的出水舱盖。 |
| 仓库区 · 两段行车 | A 站上货车，B 操纵横移。抵达交接点后 A 按舱钮，给 B 开通第二只手柄。A 换乘升降台，B 将其送入高处验收区。 |
| 重返实验区 · 岔路回台 | 四根柱子的高度给出 2、4、1、3 的顺序。错按会抽走脚下格栅。A 从回程沟爬回第二键，B 过柱顶去第四键，再分别由 A 和 B 回折按第一、第三键开井。 |
| 重返实验区 · 断桥换手 | 先让 B 就位。A 从第一踏板起跳，空中侦测区给 B 的拉杆通电。交给 B 换桥，再切回 A 冲刺落上第二踏板，最后跳向右岸。 |
| 仓库区 · 空中换轨 | B 将横车送到远端。A 从横车拔销，带到左侧竖轨座。B 到高位切换电源，空车回到库位后，竖轨才能起吊。 |
| 重返实验区 · 回钩配重 | B 推箱压秤，A 在高台确认。B 跳过箱子，从左侧上攀再折向右上开悬桥，A 踩过易碎踏面进入上房。 |

### 生活区第 5 至 8 间的走法

四间连成一段下行路线，首次通过只需操作 A。

| 房间 | 前往下一间 | 折返时的变化 |
| --- | --- | --- |
| 高台借距 | 连上三级实心台，把最后一级当跳台，越过落差去右井。沟中的窄台可以中转。 | 从矮岸先跳上窄台，借它回到高台。左壁的单向踏板通往手作房的高入口。 |
| 梁下起身 | 从右向左，按住 S 或 ↓ 蹲过低梁。在梁外站起，跳过排水沟。 | 从矮台下沿起跳，越沟后才蹲；提前蹲下会失去起跳机会。 |
| 一脚换气 | 到沟沿再起跳，在空中向右冲刺。中央只有两格宽，先收住并落地，再从另一侧起跳冲过第二段。 | 从右边重新找起跳点。两次冲刺之间都需要在中央台落稳。 |
| 沉井回弹 | 从右岸跳过盆底的刺，落到弹簧上。按跳跃上第一块踏沿，再沿井壁跳高，向左越过挡墙。 | 从左侧石阶爬到墙顶，落回盆底，再越刺回到右岸。 |

### 生活区第 9 间 · 踏板的两面

A 登上左侧石阶，站在第一块失效踏板上等它消失。落入检修间后按下按钮，蹲过刚开启的低闸，抵达竖井底。踩住短弹簧起跳，沿井内窄踏沿逐级跳高，向左落上隔墙顶，按下第二个按钮打开右侧井壁。落回井底，从右侧缺口跳上刺沟中的失效踏板；这次要在它消失前起跳冲向高岸。回程也可以借井底弹簧回到隔墙顶，再向左跨过已经复原的检修口。

### 生活区第 10 间 · 借桥还路

中央拉杆同时控制上层伸缩桥和下层第二道闸。通电搭桥，跳上高台按下按钮，解除下层第一道闸的锁。此时通道仍被通电的第二道闸挡住。从高台左端落下，经矮台回到拉杆处断电，第二道闸就会收起。按钮保持解锁，可以走下层通道，越过排水沟抵达右井。折返时沿井底回到矮台即可。

### 分时光闸与仓库房的解法

- **实验区「分时光闸」**。B 登上里侧镜台，把投影光束从下方接收器转到上方，给 A 打开右门。A 进入两道门之间，越过坑口登高。此时 B 才能把光送回下方，让 A 从左门离开。A 经过外侧检测区后，B 的维修出口也会打开。
- **仓库区「卸货后封舱」**。A 从左台把箱子推到卸货板上，靠右挡墙定位。B 扳杆抽板，箱子落到称重台，里侧检验通道开启。B 登上高台完成检验，再回到拉杆处合板。箱子保持压秤、检验通过、底板合拢三个条件同时成立时，A 才能出仓。落入秤坑可以沿进货台下方返回。
- **仓库区「借箱登架」**。A 沿表侧货道推箱，直到箱子抵住挡边。B 在下方收货坑中从左侧踏步起跳，踩上同一只箱子，再跃上原本够不到的货架，逐层登高解开出仓闸。箱子在这间房充当落脚点。
- **仓库区「顶杆的两面」**。A 站在顶杆无刺的顶面，B 登高压住控制板，把 A 送到盖章台。盖章后 A 从右边落回下层，在仍升起的刺头下方穿过去按检修钮，再撤出行程。B 这时才离开压板，通过检修闸到达安全区，给 A 开出口。

## 实际连接与竖井
箭头按首次游玩的推荐方向标记。共边可以原路返回。侧廊带有联锁时，从另一端的按钮开通后即可折返。每行列出房间相对于楼层起点的像素坐标。

### 生活区

| 房间 | 坐标 | 主线下一间 | 侧廊 |
|---|---|---|---|
| LivingStart | 0, 0 | → Living_1 |  |
| Living_1 | 1024, 0 | → Living_2 |  |
| Living_2 | 2048, 0 | → Living_3 |  |
| Living_3 | 3072, 0 | → Living05 |  |
| Living05 | 4096, 0 | ↓ LivingAnnex01 | → LivingAnnex05（回程解锁） |
| LivingAnnex01 | 4096, 576 | ↓ Living06 |  |
| Living06 | 4096, 1152 | ↓ LivingAnnex02 |  |
| LivingAnnex02 | 4096, 1728 | ↓ Living07 |  |
| Living07 | 4096, 2304 | → LivingAnnex03 |  |
| LivingAnnex03 | 5120, 2304 | ↑ Living08 |  |
| Living08 | 5120, 1728 | ↑ LivingAnnex04 |  |
| LivingAnnex04 | 5120, 1152 | ↑ Living09 |  |
| Living09 | 5120, 576 | ↑ LivingAnnex05 |  |
| LivingAnnex05 | 5120, 0 | → Living10 | ← Living05（回程解锁） |
| Living10 | 6144, 0 | → Living12 |  |
| Living12 | 7168, 0 | → Living14 |  |
| Living14 | 8704, 0 | ↓ Living15 |  |
| Living15 | 8704, 576 | ↓ LivingAnnex08 |  |
| LivingAnnex08 | 8704, 1152 | → Living21 |  |
| Living21 | 9728, 1152 | 换层门 |  |

### 实验区

| 房间 | 坐标 | 主线下一间 | 侧廊 |
|---|---|---|---|
| Lab01 | 0, 0 | → Lab02 |  |
| Lab02 | 1024, 0 | → Lab04 |  |
| Lab04 | 2048, 0 | → Lab05 |  |
| Lab05 | 3072, 0 | ↑ LabAnnex02 |  |
| LabAnnex02 | 3072, -576 | ↑ LabAnnex03 |  |
| LabAnnex03 | 3072, -1152 | → Lab08 |  |
| Lab08 | 4096, -1152 | → Lab09 |  |
| Lab09 | 5632, -1152 | ↓ LabAnnex04 | → LabAnnex07（带刺近路，初访可走） |
| LabAnnex04 | 5632, -576 | ↓ Lab11 |  |
| Lab11 | 5632, 0 | → Lab12 |  |
| Lab12 | 6656, 0 | ↑ LabAnnex06 |  |
| LabAnnex06 | 6656, -576 | ↑ LabAnnex07 |  |
| LabAnnex07 | 6656, -1152 | → Lab15 | ← Lab09（带刺近路，初访可走） |
| Lab15 | 7680, -1152 | → Lab16 |  |
| Lab16 | 8704, -1152 | ↓ LabAnnex08 |  |
| LabAnnex08 | 8704, -576 | ↓ Lab17 |  |
| Lab17 | 8704, 0 | → Lab18 |  |
| Lab18 | 9728, 0 | → LabAnnex09 |  |
| LabAnnex09 | 11264, 0 | → Lab21 |  |
| Lab21 | 12288, 0 | 换层门 |  |

### 仓库区

| 房间 | 坐标 | 主线下一间 | 侧廊 |
|---|---|---|---|
| Storage01 | 0, 0 | → Storage02 |  |
| Storage02 | 1024, 0 | → Storage07 |  |
| Storage07 | 2048, 0 | → Storage08 |  |
| Storage08 | 3072, 0 | ↑ StorageAnnex05 | → StorageAnnex09（带刺近路，初访可走） |
| StorageAnnex05 | 3072, -576 | ↑ Storage09 |  |
| Storage09 | 3072, -1152 | ↑ StorageAnnex06 |  |
| StorageAnnex06 | 3072, -1728 | ↑ Storage10 |  |
| Storage10 | 3072, -2304 | → StorageAnnex07 |  |
| StorageAnnex07 | 4096, -2304 | ↓ Storage11 |  |
| Storage11 | 4096, -1728 | ↓ StorageAnnex08 |  |
| StorageAnnex08 | 4096, -1152 | ↓ Storage12 |  |
| Storage12 | 4096, -576 | ↓ StorageAnnex09 |  |
| StorageAnnex09 | 4096, 0 | → Storage13 | ← Storage08（带刺近路，初访可走） |
| Storage13 | 5120, 0 | ↓ StorageAnnex10 | → Storage18（回程解锁） |
| StorageAnnex10 | 5120, 576 | ↓ StorageAnnex11 |  |
| StorageAnnex11 | 5120, 1152 | → Storage16 |  |
| Storage16 | 6144, 1152 | ↑ StorageAnnex13 |  |
| StorageAnnex13 | 6144, 576 | ↑ Storage18 |  |
| Storage18 | 6144, 0 | → Storage21 | ← Storage13（回程解锁） |
| Storage21 | 7168, 0 | 换层门 |  |

### 异变实验区

| 房间 | 坐标 | 主线下一间 | 侧廊 |
|---|---|---|---|
| LabReturn01 | 0, 1152 | → LabReturn02 |  |
| LabReturn02 | 1024, 1152 | → LabReturn03 |  |
| LabReturn03 | 2048, 1152 | → LabReturn06 |  |
| LabReturn06 | 3072, 1152 | → LabReturn07 |  |
| LabReturn07 | 4096, 1152 | → LabReturnAnnex04 |  |
| LabReturnAnnex04 | 5120, 1152 | ↑ LabReturn08 |  |
| LabReturn08 | 5120, 576 | ↑ LabReturnAnnex05 |  |
| LabReturnAnnex05 | 5120, 0 | → LabReturn12 |  |
| LabReturn12 | 6144, 0 | → LabReturnAnnex08 |  |
| LabReturnAnnex08 | 7680, 0 | ↑ LabReturn13 |  |
| LabReturn13 | 7680, -576 | ↑ LabReturn14 |  |
| LabReturn14 | 7680, -1152 | ↑ LabReturnAnnex09 |  |
| LabReturnAnnex09 | 7680, -1728 | ↑ LabReturn15 |  |
| LabReturn15 | 7680, -2304 | → LabReturn17 |  |
| LabReturn17 | 8704, -2304 | → LabReturnAnnex12 |  |
| LabReturnAnnex12 | 9728, -2304 | → LabReturn21 |  |
| LabReturn21 | 10752, -2304 | → LabReturn22 |  |
| LabReturn22 | 11776, -2304 | → LabReturn25 |  |
| LabReturn25 | 13312, -2304 | → LabReturn26 |  |
| LabReturn26 | 14336, -2304 | 终点 |  |
