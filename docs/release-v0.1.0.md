# v0.1.0 · 首个桌面 Demo

三幕战役、五类敌人行为、冲刺与主动技能、八类祝福、三档难度、幕间剧情与选择。模块化继承与系统，空间哈希、软分离、威胁预算、安全出生和首个扫掠命中。16个CC0音效、2首循环音乐，支持淡化、音量与许可查看。

## 下载文件

- Emberwatch-v0.1.0-macos.dmg：Universal 2（Apple Silicon / Intel）应用镜像。
- Emberwatch-v0.1.0-windows-x64.exe：Windows x86_64，内嵌游戏资源，无需另配PCK。
- SHA256SUMS.txt / manifest.json：校验、源码提交、Godot版本与构建状态。
- audio-credits.txt：音频来源与许可；完整许可也在游戏“设置→完整素材与引擎许可”。

## 使用

WASD/方向键移动、自动攻击、空格冲刺、E焚潮、Esc暂停。每幕先完成时间与击杀目标，再击败守卫；两次幕间选择保留构筑。第三幕胜利，死亡可重新开始。

## 验证边界

171项自动检查与240秒连续模拟通过；真实渲染检查中文界面与危险预警。macOS DMG完整性、ad-hoc签名、Universal双架构均已检查，包内.app已在Apple Silicon本机启动；退出清理另有自动检查；Windows包在Mac生成，**Windows运行未实测**。模拟存活保护不证明难度平衡。

macOS是ad-hoc签名，**没有Apple公证**；Windows没有商业代码签名。平台下载信誉/安全提示可能出现。Demo未完成逐帧角色美术、三幕独立地形、真人平衡、音频听感评审、手柄、存档和局外成长，因此作为测试版发布。

## 开发与导出

教程：Godot游戏制作教程.md。专题入口：docs/README.md。构建：python3 tools/build.py。原始研究资料、许可与算法限制都在对应文档中登记。
