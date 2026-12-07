# 三次跨层像素过场

[三段跨层过场交付包](shorts/README.md)收录带逐镜字幕的 10 镜短片，并附独立成片、31 份文稿和调用方法。

从标题进入机制主线后，前三次换层播放这三段带字幕和环境声的成片。[41 镜旧版原画](redrawn/README.md)留作美术参考。下文保留初版 26 镜的静音 GIF 和剪辑时间表，供美术对照。

参考横幅分幕的叙事手法。画面由三格组成，每次点亮一个关键画面，需要表现同步时三格同拍。角色比例、舱区配色和机关造型沿用 《单人同行》 的像素素材。下列三段共约 **2 分 19 秒**，可以直接看静音分镜预览，对照逐拍字幕和源图。[新版跨层短片](shorts/README.md)

## 素材规格

- `<路线>/shots/` 中的 PNG 是 **144 × 96** 的单镜画面。两侧货轨提供空底，可以分层摆放可动道具。480 × 270 的预览画布中间横排三个单镜，上下留给标题、标记和字幕。
- `shared/` 存 [观察廊同机位底图](shared/observation_gallery.png) 和 32 × 32 透明部件。第一段回到正常观察廊，第三段复用同图并叠紫绿错位。[卡钳](shared/sprites/hydraulic_clamp.png) · [探针](shared/sprites/measurement_probe.png) · [墨滴](shared/sprites/ink_drop.png) · [绿灯](shared/sprites/green_indicator.png)
- `<路线>/storyboard/` 中的编号图是分幕、机位和对白位置参考。`preview.gif` 演示走位、焦点切换和停顿。游戏内字幕、站钟、配对编号用界面文字。所有像素材按整数倍率、最近邻放大。
- 第二段预览直接使用现有[仓库箱体](../items/crate/scene_store/idle_00.png)和[里侧锚点](../items/coupled_anchor/scene_inner/idle_00.png)。游戏内仓库滑台可在箱体皮肤上进一步区分小轮廓和配对牌。
- 里侧轨道采用玄武岩深黑，紫 `#A66AFF` 与荧光青绿 `#54FFC0` 用于设备标记。两道灵用青蓝和电蓝区分，断联残影沿用灵体的亮蓝。[里侧轨道](lab_to_warehouse/shots/02_inner_track.png) · [两道灵](lab_to_warehouse/shots/06_spirit_overlap.png)
- 过场建议放在对应跨层出口条件满足后、换房前。剪辑确认可以从下列时间线开始。每拍的编号图与预览时间一致。[美术设计](../basic_design.md#三次跨层过场) · [生成提示词](prompts.md)

## 1. 生活区 → 实验区

先让玩家明白为什么科研站建在 K-14，再用表里同坐标的探针证明，里侧有自己的重力和地面。最后用观察窗接回二层实机。

**触发位置**是 `Living_Stairwell` 的跨层出口。[静音预览](living_to_lab/preview.gif)

| 分镜 | 播放区间 | 画面重点 | 字幕 |
| --- | --- | --- | --- |
| [01](living_to_lab/storyboard/01.png) | `00:00.0`–`00:04.8` | 扫描影像 · `2030` | 意识活动中，研究员记录到一处异常褶皱。 |
| [02](living_to_lab/storyboard/02.png) | `00:04.8`–`00:10.0` | 日内瓦与北京 · `2030` | 两间互相隔离的屏蔽室，记录到彼此关联的波形。 |
| [03](living_to_lab/storyboard/03.png) | `00:10.0`–`00:15.2` | 巡天七号 | 巡天七号经过 K-14 时，耦合仪报警。<br>为了查明这里发生了什么，研究团队随后前往验证。 |
| [04](living_to_lab/storyboard/04.png) | `00:15.2`–`00:20.2` | 载人试验舱 | 「我想抓住水袋，却觉得自己站在手臂后面。」<br>航天员第一次感觉到，意念和身体的动作错开了。 |
| [05](living_to_lab/storyboard/05.png) | `00:20.2`–`00:25.5` | 科研站 | 研究员在 K-14 建站，先在三层布下 360 个标定点。<br>有了共同坐标，才能比较表侧和里侧。 |
| [06](living_to_lab/storyboard/06.png) | `00:25.5`–`00:32.2` | 隔离复测 · `0.4 s` | 方铭接到指令，0.4 秒后沈彻擦汗，乙号探头跳出脉冲。<br>未封装的对照探头没有这个响应。 |
| [07](living_to_lab/storyboard/07.png) | `00:32.2`–`00:39.4` | 里侧轨迹 | 实体探针还悬在两米高处，橙色的里侧读数却一路触底。<br>在同一坐标，里侧有自己的重力和地面。 |
| [08](living_to_lab/storyboard/08.png) | `00:39.4`–`00:44.0` | 现在的观察廊 | 气密门解锁。电梯到了二层。 |

**叙事验收** · 能说清地面研究与 K-14 异常怎样促成建站，以及探针实验里究竟是哪一侧的读数落地。

**镜头源图** · [前额叶扫描](living_to_lab/shots/01_brain_scan.png) · [两间隔离室的波形](living_to_lab/shots/02_paired_waveforms.png) · [巡天七号](living_to_lab/shots/03_k14_survey.png) · [饮水袋与错位手影](living_to_lab/shots/04_delayed_reach.png) · [旋转站与交通艇](living_to_lab/shots/05_station_dock.png) · [隔离复测](living_to_lab/shots/06_isolation_retest.png) · [悬停的实体探针](living_to_lab/shots/07_suspended_probe.png)

## 2. 实验区 → 仓库区

用普通货台作对照，先演里侧推动表侧，再演卡钳锁住表侧导致里侧停住。双人测试先立住两人的性格差异，再用同一道题、同样的暗号和手艺，把错接的结果演出来。

**触发位置**是 `Lab_OpticCalib` 的三层货梯。[静音预览](lab_to_warehouse/preview.gif)

| 分镜 | 播放区间 | 画面重点 | 字幕 |
| --- | --- | --- | --- |
| [01](lab_to_warehouse/storyboard/01.png) | `00:00.0`–`00:05.7` | 表侧货轨 | 沈彻在里侧推锚点。表侧只有带配对牌的货台滑动。<br>旁边的普通货台留在原位。 |
| [02](lab_to_warehouse/storyboard/02.png) | `00:05.7`–`00:11.5` | 液压卡钳 | 老周用卡钳锁住表侧车轮。<br>同一个瞬间，里侧的锚点也顶死了。 |
| [03](lab_to_warehouse/storyboard/03.png) | `00:11.5`–`00:16.3` | 庆功聚会 | 力能传回去，苏晴想到的却是另一件事。<br>「可线太细了。谁能保证，灵每次都能回来？」 |
| [04](lab_to_warehouse/storyboard/04.png) | `00:16.3`–`00:21.3` | 危机题基线 | 在断联前，同样的危机题里，方铭选择等待支援。<br>沈彻一贯会抢先闯进舱门。 |
| [05](lab_to_warehouse/storyboard/05.png) | `00:21.3`–`00:26.9` | 两道错位的灵 | 两人同时断联。两道灵在里侧交错，复接时进了对方的身体。 |
| [06](lab_to_warehouse/storyboard/06.png) | `00:26.9`–`00:31.8` | 恢复后复测 | 两分半钟后，两人都醒了。<br>以前的暗号记得，镜架也还会拆。 |
| [07](lab_to_warehouse/storyboard/07.png) | `00:31.8`–`00:38.2` | 相同危机题 | 还是那道题。方铭这次要冲进旧舱。<br>沈彻伸手去推并不存在的眼镜，背出手册说要待援。 |
| [08](lab_to_warehouse/storyboard/08.png) | `00:38.2`–`00:43.0` | 身份确认 | 小李的笔尖停住了。身份确认栏空着。 |

**叙事验收** · 能指出配对货台和普通货台的区别，讲清传力为什么是双向的，还能说出方铭、沈彻各自哪部分保留、哪部分交换。

**镜头源图** · [表侧货轨空底](lab_to_warehouse/shots/01_freight_track.png) · [里侧轨道空底](lab_to_warehouse/shots/02_inner_track.png) · [液压卡钳](lab_to_warehouse/shots/03_hydraulic_clamp.png) · [苏晴的咖啡](lab_to_warehouse/shots/04_su_qing_coffee.png) · [双人断联试验](lab_to_warehouse/shots/05_disconnection_test.png) · [交错又离开的两道灵](lab_to_warehouse/shots/06_spirit_overlap.png) · [危机题复测](lab_to_warehouse/shots/07_reversed_choices.png) · [空着的身份确认栏](lab_to_warehouse/shots/08_blank_identity.png)

**对应状态** · [断联前答题](lab_to_warehouse/shots/09_choices_before.png) · [两人垂首、状态灯转红](lab_to_warehouse/shots/10_disconnected_bodies.png)

## 3. 仓库区 → 异变实验区

先建立苏晴争取的独立回路，再让标定回波在 360 个节点反复放大。门闩和 E-07 同拍，随后断联。门外沉寂时，门内绿灯仍然亮着，最后用第一段的观察窗认回二层。

**触发位置**是 `Warehouse_Resonance` 的返程检修梯。[静音预览](warehouse_to_lab_return/preview.gif)

| 分镜 | 播放区间 | 画面重点 | 字幕 |
| --- | --- | --- | --- |
| [01](warehouse_to_lab_return/storyboard/01.png) | `00:00.0`–`00:06.1` | 搬运通道 | 苏晴拦下搬运车，坚持把许衡留在一层护理舱。<br>她要求断开标定网，给护理舱单独供电。 |
| [02](warehouse_to_lab_return/storyboard/02.png) | `00:06.1`–`00:11.2` | 方舟培养舱 | 老周铺好独立电缆。护理舱的绿灯亮起。<br>十天后，培养中的许衡将由程序唤醒。 |
| [03](warehouse_to_lab_return/storyboard/03.png) | `00:11.2`–`00:16.0` | 一层茶水间 | 凌晨三点前，茶水间还有半片面包，老周核完最后一张表。<br>生活区、实验区、仓库区已经接进同一张标定网。 |
| [04](warehouse_to_lab_return/storyboard/04.png) | `00:16.0`–`00:20.4` | 二层标定台 · `03:00:00` | 林致远按下启动键。预定只发一次、各处回传一次。 |
| [05](warehouse_to_lab_return/storyboard/05.png) | `00:20.4`–`00:25.6` | 全站回波 · `03:00:06` | 回波迟迟不散，沿 360 个节点反复绕回。<br>多路回波叠在一起，形成了精神海浪。 |
| [06](warehouse_to_lab_return/storyboard/06.png) | `00:25.6`–`00:30.4` | 二层观察窗 · `03:00:06` | 同一拍，一层门闩弹开，三层 E-07 撞上止挡。<br>二层的灯和观察窗一起脉动。 |
| [07](warehouse_to_lab_return/storyboard/07.png) | `00:30.4`–`00:35.8` | 林致远的支路开关 · `03:00:10` | 回波超过断联阈值。老周的手还攥着手轮，<br>林致远的指尖停在切断支路的拉杆前。 |
| [08](warehouse_to_lab_return/storyboard/08.png) | `00:35.8`–`00:41.5` | 护理舱门外 · `03:00:17` | 苏晴赶回护理舱，额头抵在门框。<br>自动隔离生效，船坞气密门锁闭。 |
| [09](warehouse_to_lab_return/storyboard/09.png) | `00:41.5`–`00:47.5` | 许衡苏醒 · `14:00` | 独立回路的绿灯始终亮着。<br>下午两点，培养完成，许衡由程序唤醒。 |
| [10](warehouse_to_lab_return/storyboard/10.png) | `00:47.5`–`00:52.0` | 异变后的观察窗 | 检修梯到站。二层的观察窗还在，回波也还在。 |

**叙事验收** · 能把单次标定、回波叠加、跨层装置同拍、人员断联和独立护理舱幸存串成一条因果链。

**镜头源图** · [苏晴拦下搬运车](warehouse_to_lab_return/shots/01_blocked_transfer.png) · [培养舱与独立电缆](warehouse_to_lab_return/shots/02_isolated_incubator.png) · [事故前的茶水间](warehouse_to_lab_return/shots/03_pantry.png) · [一键启动](warehouse_to_lab_return/shots/04_start_button.png) · [全站回波返回中心](warehouse_to_lab_return/shots/05_network_return.png) · [茶水间门闩](warehouse_to_lab_return/shots/06_pantry_latch.png) · [E-07 撞止挡](warehouse_to_lab_return/shots/07_e07_stop.png) · [沈彻断联](warehouse_to_lab_return/shots/08_shen_disconnect.png) · [老周握住手轮](warehouse_to_lab_return/shots/09_zhou_handwheel.png) · [未够到的支路拉杆](warehouse_to_lab_return/shots/10_unreached_breaker.png) · [苏晴抵住门框](warehouse_to_lab_return/shots/11_su_at_door.png) · [独立回路的绿灯](warehouse_to_lab_return/shots/12_independent_lamp.png)

**补充插镜** · [绿灯持续后，许衡睁眼](warehouse_to_lab_return/shots/13_xu_heng_wakes.png) · [事故前老周核对仓库参数](warehouse_to_lab_return/shots/14_warehouse_check.png)

## 声音切点

- 第一段让两路提示音同拍，里侧读数落地用一个短碰撞声，转回空廊接换气声。
- 第二段用同一拍的卡钳咬合声锁住两格。身份确认栏停住时只留风道，再接到站提示。
- 第三段门闩和 E-07 重击同拍。断联后把公共舱段的机械声抽走，护理舱内留下独立泵声。绿灯从建立回路到事故后沿用同一构图与颜色。
