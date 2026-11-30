# 剧情房间背景

十张原创空间站内景由 ImageGen 绘制，整理为 512 × 288 像素和 64 色，在 1024 × 576 房间用最近邻放大。地形、门、箱、纸张和可操作装置独立实例化。背景上的设备属于远景。

| 楼层 | 房间与原图（按游玩顺序） |
| --- | --- |
| 生活区 | 独立培养室 `living.png`、茶水间 `pantry.png`、梯井 `stairwell.png` |
| 实验区 | 观察廊 `lab.png`、样本间 `sample_room.png`、光学校准室 `optic_room.png` |
| 仓库区 | E-07 货轨 `storage.png`、共感谐振区 `resonance.png` |
| 重返二层 | 异变观察廊 `return_lab.png`、登艇口 `dock.png` |

更新源图后，在仓库根运行 `python code/tools/sync_story_media.py`。运行副本位于 `code/assets/art/story/`，各房间的 Backdrop 节点引用相应文件。
