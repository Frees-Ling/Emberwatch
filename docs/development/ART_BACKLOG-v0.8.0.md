# v0.8.0 素材实物清单

状态：原图已经生成并接入；程序检查和实拍不等于真人0.5秒辨识、脚点连续性与审美验收。图片保持生成原文件，不进行离线裁剪或重采样。

| ID | 实际尺寸 | 文件 | 状态 |
| --- | --- | --- | --- |
| lan | 1086×1448 | `assets/generated/v0.8/actors/lan-actions.png` | 已接入，视觉验收进行中 |
| yin | 1086×1448 | `assets/generated/v0.8/actors/yin-actions.png` | 已接入，视觉验收进行中 |
| suo | 1086×1448 | `assets/generated/v0.8/actors/suo-actions.png` | 已接入，视觉验收进行中 |
| crawler | 1254×1254 | `assets/generated/v0.8/enemies/crawler-actions.png` | 已接入，视觉验收进行中 |
| runner | 1254×1254 | `assets/generated/v0.8/enemies/runner-actions.png` | 已接入，视觉验收进行中 |
| brute | 1254×1254 | `assets/generated/v0.8/enemies/brute-actions.png` | 已接入，视觉验收进行中 |
| caster | 1254×1254 | `assets/generated/v0.8/enemies/caster-actions.png` | 已接入，视觉验收进行中 |
| archer | 1254×1254 | `assets/generated/v0.8/enemies/archer-actions.png` | 已接入，视觉验收进行中 |
| bomber | 1254×1254 | `assets/generated/v0.8/enemies/bomber-actions.png` | 已接入，视觉验收进行中 |
| summoner | 1254×1254 | `assets/generated/v0.8/enemies/summoner-actions.png` | 已接入，视觉验收进行中 |
| sentinel | 1254×1254 | `assets/generated/v0.8/enemies/sentinel-actions.png` | 已接入，视觉验收进行中 |
| chapter-bosses | 1642×958 | `assets/generated/v0.8/enemies/chapter-bosses.png` | 已接入，视觉验收进行中 |
| field-objects | 1024×1536 | `assets/generated/v0.8/scenery/field-objects.png` | 已接入，视觉验收进行中 |
| regions | 1254×1254 | `assets/generated/v0.8/scenery/regions.png` | 已接入，视觉验收进行中 |
| mi | 1086×1448 | `assets/generated/v0.8/actors/mi-actions.png` | 已接入，视觉验收进行中 |
| region-props | 1774×887 | `assets/generated/v0.8/scenery/region-props.png` | 已接入，视觉验收进行中 |
| status-icons | 1254×1254 | `assets/generated/v0.8/scenery/status-icons.png` | 已接入，视觉验收进行中 |

完整提示词、SHA256、实际规格和生成来源见data/art_v0_8_jobs.json；用户原图片目录未替换。详细提示词也汇总于根目录图片素材提示词.md。

图集切片：玩家6列8行，敌人6列6行，七首领12列7行，场地物4列6行，区域2列2行，布景4列2行，状态图标4列4行。生成尺寸与提示词请求有偏差，运行时按实际宽高切片；不把尺寸请求冒充产出。

## 来源与许可边界

新增图片由内置imagegen按原创设定生成，保留原PNG与提示词。新增音轨及音效由tools/create_campaign_audio.py程序原创合成，无第三方录音或已知曲谱输入，生成源代码保留。旧第三方资源继续遵循已有许可文件。没有声称AI生成资源获得某第三方独占许可。
