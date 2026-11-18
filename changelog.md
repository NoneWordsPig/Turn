# Changelog

本文件记录 TURN 项目中需要队友了解的变更，按 Keep a Changelog 格式维护。

## [Unreleased]

### Added

- 在 `code/` 新增 Godot 4.6 项目。表、里世界各有一个独立角色，支持平台移动、重力、跳跃、跟随镜头、重置和调试信息。
- 新增可直接运行的 Relay 联动谜题与 LevelTemplate 关卡模板。两个使用原生 TileSet 的 TileMapLayer 可独立绘制。出口支持连接另一关或结束本次游玩。
- 新增可拖放的玩家、平台、开关、桥、门和出口场景，机关通过 Inspector 的 Channel 和通电行为配对。
- 预留美术和音乐目录。新增中文关卡制作指南、可指定首关的工程 ZIP 导出脚本和 Godot 实际输入通关回归脚本，分别位于 `docs/LEVEL_EDITOR_GUIDE.md`、`code/tools/` 和 `code/tests/`。

### Changed

- 表世界 A 与里世界 B 拥有独立出生点、速度和碰撞。Tab 切换操控与镜头，未操控角色继续参与物理模拟。跨世界机关同时检查对应世界的角色，重置与通关作用于两人。
- 更新示例关、模板、中文指南和自动通关测试，使队友可以单独摆放 A 与 B，验证空中换人和 B 开桥、A 过桥的流程。

### Added — 启动入口

- Windows 可双击 `code/Play TURN.cmd` 试玩。引擎查找与首次选择由 `code/tools/Start-Turn.ps1` 处理，本机路径保存在 Git 忽略的缓存目录。
