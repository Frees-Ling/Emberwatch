# v0.2.0 发布与验收记录

发布日：2026-09-28。源码提交：`d66da4b1ce25`（完整提交见构建附件 `manifest.json`）。[GitHub Release](https://github.com/Frees-Ling/Emberwatch/releases/tag/v0.2.0) 已公开为预发布；v0.1.0标签保持不变。

## 自动与静态验收

- Godot 4.7.2导入完成；基础171项、扩展74项与独立退出检查通过。
- 构建清单显示`dirty=false`且提交与v0.2.0标签一致。图片素材12张新增PNG均已导入；原8张基础PNG的SHA-256与上次提交相同。
- DMG镜像`hdiutil verify`显示VALID，内部`.app`通过`codesign --verify --deep --strict`；包内程序使用`--headless --quit`启动并返回0。该强制立即退出会报告资源尚在使用，不等同于正常退出流程；正常退出由独立测试覆盖。
- Windows文件识别为PE32+ x86-64 GUI可执行文件。没有在Windows电脑上运行，因此不宣称实机启动、音频或中文渲染已验证。
- 本机文档站`python3 tools/serve_docs.py --no-browser`可访问首页与DeepSeek综合研究页；发布后复核本地Markdown相对链接：仓库35个Markdown文件共68条相对链接全部有效。

## 发布附件

| 文件 | 大小 | SHA-256 |
| --- | ---: | --- |
| `Emberwatch-v0.2.0-macos.dmg` | 100,918,952 B | `3cd18e41885be5580d1ec11a9cdfcfaf59cd0674245ac1e60d26789b2e721ff8` |
| `Emberwatch-v0.2.0-windows-x64.exe` | 142,499,256 B | `68eb030ccdbeb79b39707cf8a5e1414db10159aa7a00f86222a3e78630dbae72` |
| `SHA256SUMS.txt` | 194 B | 附件内记录上述两个包的哈希 |
| `manifest.json` | 630 B | 含版本、提交、Godot版本、签名状态与哈希 |

发布后复核：`gh release view v0.2.0`显示预发布非草稿，标签`v0.2.0`指向`d66da4b1ce25`，四个附件的名称、大小与SHA-256 digest与本表一致；v0.1.0标签未移动。

macOS为ad-hoc签名、未公证；Windows未签名。真人平衡、逐帧动画、三幕独立地形、Windows与Intel Mac实机测试继续列为后续验收项。相关文档：[CHANGELOG](../CHANGELOG.md) · [测试与试玩](qa/测试与试玩.md) · [发布说明](releases/v0.2.0.md)。
