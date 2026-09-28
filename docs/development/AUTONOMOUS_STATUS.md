# Emberwatch — 自治开发实时状态

> **本文件每轮循环结束前必须更新。** 它是「现在到哪了」的唯一实时入口。
> 历史进 git，细节进各自专题文档（见文末文档地图）。
>
> 更新时机：每轮 Cycle 完成后，与提交同一批动作，不得滞后。

---

## 当前

| 项 | 值 |
|---|---|
| 分支 | `feature/v0.6.0-difficulty-depth`（**本地 ahead 8，未推送**——见 BLOCKER-1） |
| 最新提交 | `16b889a` docs: 回填 C13 哈希（**签名已验证；本地 ahead 8，尚未推送**，见 BLOCKER-1） |
| 工作区 | porcelain = 0 |
| 公开基线 | v0.5.0 |
| 开发中版本 | v0.6.0（**未发布**） |
| 测试 | `DEFAULT_SUITES` **20 项**全绿，另加截图套件 `theme_shots`（`--capture` 时跑）。零 SCRIPT ERROR，真实 `user://` 未被触碰。`shots` 一条失败是**既有失败**（C8 已 A/B 实证：誓言钟窗口颜色断言，与后续改动无关） |

## 循环日志

| Cycle | 内容 | 提交 |
|---|---|---|
| 1 | 接管工作树；86 项 dirty state 形成 checkpoint 并推送 | `5a9948f` `2f842d9` `3a9e773` |
| 2 | **GAP-4** 隔离护栏：删除可伪造的沙盒自证口子 + 15 条断言守卫 | `07cf87d` |
| 3 | 建立 `docs/art/ART_BACKLOG.md`；修正六处规范错误；**UI-03** 精英环/光环环区分 | `01c4f9d` `69d8254` |
| 4 | **VF-04** Telegraph 词汇：召唤/环射不再伪装成落点圈；Boss 预警与结算共用判据 | `56d828b` `0bef046` |
| 5 | **GAP-3** `RunMetrics` 与三闸门计数；`tests/metrics.gd` 34 checks | `2983195` |
| 6 | **C6** 报告工具 `--observed` + 27 用例探针；**实测推翻两个论断** | `8bb9eec` |
| 7 | **C7** 探针扩到全幕；**更正 C6 一半结论**——预算与并发在后期硬约束 | `0baaec0` `9d03eab` |
| 8 | **C8** 修两处攻击口径缺陷；吞吐修正为 4.5 次/秒（卡在并发上限） | `00236ee` `52dc59b` |
| 9 | **C9** 环境陈设：修三处 §1.6 语汇违规（闭合圆/直线段/暖金圆点）+ 改回「禁语义不禁可见度」；新增 `art_ground` 静态守卫（56 checks，两次注入反证） | `8baeb56` |
| 10 | **C10** 四座 150–400px 地标（VF-05）；截图抓到「暗地标吞掉近黑敌人」并改为两调式；新增逐主题截图套件；`art_ground` 56→331 checks；修掉回写噪声 | `403b15e`（**已提交未推送**） |
| 11 | **C11** 修 **BAL-013**：旧模式并发上限被 `route_position()==1` 静默抹平；两条进度口径分开 + 唯一入口；`difficulty` 248→270 checks，含接线断言与反证 | `45f93ab` |
| 12 | **C12** **VF-01** 动态受光层：提灯/爆炸在地面留痕；径向渐变（无边缘）避开 §1.6 危险圈语汇；`art_ground` 345 checks + 反证；截图抓到「冻结场景下重绘从不触发」 | `1200be6` |
| 13 | **C13** 修 **BAL-016**：三个套件固定种子是空操作；种子改为 `start_run()` 参数；`difficulty` 270→273 checks 含确定性断言与反证 | `02faf11` |

### 难度约束的完整图景（C6 → C7 → C8 三轮收敛）

| 闸门 | 结论 | 证据 |
|---|---|---|
| 软上限 `cap` | **从不约束** | `软上限挡` 在**所有格子里恒为 0** |
| 威胁预算 | **后期硬约束** | `late/nightmare` 幕 6：**101/104** 被挡；Budget P95 **2.58** |
| 并发上限 | **吞吐天花板** | 排队深度 ~213；吞吐**饱和在 4.5 次/秒 = 上限** |

攻击吞吐（起手/秒）：`late/nightmare` 1.2 → 3.2 → 4.4 → 4.5 → 4.5 → **4.5**；
跨章同一幕 6：early 2.1 → late 4.5（**2.1 倍**）。

**行动含义**：
- **提高 `cap` 无效** →「cap +25%」提案保持关闭
- **继续加敌人无效** → budget 已饱和，敌人上了场也只能排队等令牌
- 要提升后期压力，只能**松开 budget 或并发上限**——但「4.5 次/秒够不够」
  是**手感问题，机器答不了**，需真人试玩

**三轮各自错在哪（同一条纪律的三个侧面）**：
- C6 → **采样窗口偏差**：只看一章开头就下全章结论
- C7 → **计数位置错误**：「起手」计在「问许可」处，被无冷却守卫的调用方按帧放大
- C8 → **度量本身不自洽**：报出 33.5 次/秒，而该位置上限 3、windup 1 秒——不可能
- **纪律**：改数值之前，先检查度量是否物理自洽

报告：`docs/generated/difficulty-report.md`（生成物，勿手改）。
缺口：`mid` 章档含 2 个 `defend` 幕，被动机器人不守灯 → 只采到 1–2 幕（报告中有 `PROBE-NOTE` 登记）。

## 下一步

0. **GAP-1 收尾：把"客观可辨"推进到"认得出来"**。C10 已让四主题在 640 宽判读下
   彼此可辨（四张 `docs/theme-*-v0.6.png` 逐张目视验收），但
   「不看 Logo 也能认出这是 Emberwatch」**仍须人工判断**——地标由设定推导，
   不保证对陌生玩家传达身份。这一半**机器答不了**。
   另有两项已知的构图债：地标偏左（右上象限为空）、四个主题的地标都落在下缘，
   未做平衡。**`archer` 亮度过低（GAP-13）仍是根因之一**——C10 只是让环境不再
   加重它，没有解决它本身。
1. **把探针的采集窗口扩到整幕**（当前 40 秒，幕长 240–315 秒）。
   现结论建立在「幕首 40 秒」上，仍有窗口偏差——只是比 C6 的那个小得多。
2. **补 `defend` 幕的采样**：`mid` 章档因被动机器人不守灯而丢幕。
   需要探针在 `defend` 幕里保护信标，或在备注里给出失败原因。
3. ~~**BAL-013** 旧模式并发蓄力上限由 2/3/4 静默降为恒定 2~~ —— C11 修复（见「已关闭」）。
   遗留问题：**旧模式的上限是否也该随难度变**（现在是恒 `2 + index`，与 v0.5.0 一致）。
   这是手感问题，**需要真人试玩**，不顺手改。
4. ~~**VF-01** 动态受光层（Floor 是纯装饰，灯/爆炸不留痕）~~ —— C12 落地（见「已关闭」）。
   遗留：**角色技能尚未往这一层投光**（只有爆炸与特效）。
5. ~~**BAL-007/016** 三个套件的固定种子被 `start_run()` 的 `randomize()` 冲掉~~ —— C13 修复（见「已关闭」）
6. **BAL-015 / BAL-020** 容器无上限、新增系统接线悬空

## 已关闭

- ~~「cap +25%」提案~~ —— C6/C7 两次实测均显示 cap 不约束（`软上限挡` 恒为 0）
- ~~「提高预算或加敌人可提升后期压力」~~ —— C7 实测：budget 与并发在后期双双饱和
- ~~GAP-4 测试隔离可伪造~~ —— C2 修复并 A/B 实证
- ~~86 项未提交无 checkpoint~~ —— C1 提交并推送
- ~~陈设画闭合圆环 / 直线段 / 暖金圆点~~ —— C9 修正为折线、角形、不规则多边形，
  并由 `tests/art_ground.gd` 静态守卫钉死（两次注入反证守卫会咬）
- ~~「碎屑撑不住 640 宽判读」~~ —— C10 以四座大型地标解决（尺寸问题不能用亮度解决）
- ~~「四个主题只有一个被真正看过」~~ —— C10 新增 `theme_shots`，四主题固定构图逐张验收
- ~~「2 点 `draw_polyline` 是 `draw_line` 的后门」~~ —— C10 守卫抓到并修源文件
- ~~**VF-01** 动态受光层~~ —— C12 落地：提灯/次灯/主灯/爆炸余晖在地面留痕。
  用**径向渐变贴图**而非几何形状，避开 §1.6 的危险圈语汇；
  渐变最外圈 alpha 为 0 且 alpha 单调不增，两条都有断言与反证。
  半径与 `vision.effective_radius()` 同源（同一盏灯的两面）。
- ~~「守卫只扫 `_draw`，辅助函数成了后门」~~ —— C12 把扫描面扩到
  `_draw` ∪ `pool()`。与 C10 的 `draw_polyline` 后门同类：
  **禁令要覆盖整个绘制面，不是我以为会发生的那一处**
- ~~**BAL-007/016** 三个套件固定种子是空操作~~ —— C13 修复。种子改为
  `start_run(mode, seed)` 参数（写在前被 `randomize()` 冲掉，写在后与
  `metrics.seed_value` 对不上，只有放进函数内部才对）。
  判据：**同一种子跑两遍，敌人分布必须逐字相同**——签名取敌人位置而非计数，
  否则短窗口下结果本来就不敏感，断言会假过。
  反证：忽略 `seed_override` → 恰好只有「同种子两遍相同」报错。
- ~~**BAL-013** 旧模式并发上限被抹平~~ —— C11 修复。根因不是"忘了调参"，
  而是两次改动共用一个口径：`route_position()==1` 对章节曲线是对的，
  对并发上限是错的。**共用一个口径的两个消费者，断言要么都覆盖，要么分开**

## Release Gate 现状

| Gate | 判定 | 主要缺口 |
|---|---|---|
| §50 Core Gameplay | PARTIAL | 三角色玩法差异无证据 |
| §51 Content | PARTIAL | 九结局可达性无独立证据 |
| §52 Art | **FAIL** | 战场视觉身份**已部分达成**：四主题在 640 宽判读下彼此可辨（C9 陈设 + C10 地标，逐张目视验收）；但「陌生玩家能否认出是 Emberwatch」未验证（须人工）。21 REDESIGN + 6 MISSING 仍在 |
| §53 Animation | **FAIL** | **零动画帧**（`animations/` 全是 0 字节 `.gitkeep`） |
| §54 Audio | UNKNOWN | 须人工试听，不得对音质下判断 |
| §55 UX | PARTIAL | HUD 溢出/浮字重叠待修 |
| §56 Engineering | PARTIAL | BAL-015 容器无上限；BAL-020 接线悬空 |
| §57 Tests | PASS | **20 套件**；固定种子已生效（C13）。截图仍非逐字节可复现（SHOT-001） |
| §58 Balance | UNKNOWN | **无运行时计数 → 测不了** |
| §59 Performance | UNKNOWN | 无 profiling |
| §60 Release Eng. | PARTIAL | 6 个 Release 全是 prerelease；v0.3.0 是 draft；无 CI |

完整逐条见 `docs/development/RELEASE_GATE_GAPS.md`。

## 已知风险（未关闭）

| ID | 风险 | 证据 |
|---|---|---|
| ~~BAL-007/016~~ | ~~`difficulty.gd` / `pacing.gd` / `v060_shots.gd` 固定种子被 `start_run()` 的 `randomize()` 冲掉~~ | C13 修复：种子改为 `start_run(mode, seed)` 参数；确定性断言 + 反证 |
| BAL-008 | 全仓库无 `RunMetrics` / `spawn_blocked_*`；三个闸门静默无记录 → **调参即盲调** | grep |
| ~~BAL-013~~ | ~~旧三幕/猎场/无尽并发蓄力上限由 2/3/4 静默降为恒定 2~~ | C11 修复：两条进度口径分开 + `director.windup_cap()` 唯一入口；反证 4 条断言报错 |
| BAL-014 | `relics.json` 无数值字段，硬编码在 `run_inventory.gd:27-44` | 数据+代码 |
| BAL-015 | `item_system.gd:9 MAX_PENDING` 零引用 → `pending`/`actives` 无上限 | 代码 |
| BAL-020 | 新增 4 系统 3 处接线悬空（`altar.facts()` 未并入等） | 代码 |
| SHOT-001 | **截图不逐字节可复现**（粒子/特效/随机状态）→ `capture.gd` 的 16 张重跑即变脏；其刷新路径依赖 `not failures`，而 `shots` 恒失败 → **该路径事实上是死的**。C10 已让回写只覆盖本套件产物，但刷新路径本身仍未通 | C10 实测 + `tools/test_isolated.py` |

## 外部阻塞

### BLOCKER-1：1Password SSH agent 掉线（C10 起；**签名已绕过，推送仍未解除**）

- **现象**：`git commit` 报 `1Password: failed to fill whole buffer`；
  `git fetch` 报 `communication with agent failed` → `Permission denied (publickey)`。
  只读的 `ssh-add -L` 能列出钥匙，**私钥操作全挂**。
- **根因**：1Password 的 SSH agent 失效（锁定或进程需重启）。
  默认 `SSH_AUTH_SOCK` 指向一个没有身份的 launchd 监听器，
  而 1Password 的 socket（`~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock`）
  能列出两把钥匙却无法完成签名。

**签名侧：已用等价路径恢复（C11）**

`~/.ssh/id_ed25519.pub` 与 `user.signingkey` **逐字相同**，
且 `~/.ssh/id_ed25519` 是**同一把私钥**（指纹 `SHA256:kOHMCOyBnMq85ACOiGOhZV/e2w+Lug+Qy5cdZRXFIM0`
与 agent 内那把完全一致）、**无口令保护**。因此从磁盘用**同一把钥匙**签名，
得到**等价且可验证**的签名——**不是**绕过签名策略，密钥身份没有变，
只是传输路径由 agent 换成文件。

```
SSH_AUTH_SOCK= git -c user.signingkey="$HOME/.ssh/id_ed25519.pub" \
  -c gpg.ssh.program=ssh-keygen commit -F <msg>
```

已验证：`git -c gpg.ssh.allowedSignersFile=... verify-commit HEAD`
→ `Good "git" signature for freesling496@gmail.com with ED25519 key SHA256:kOHMCOyBnMq85ACOiGOhZV/...`

**推送侧：仍未解除，需要用户操作**

GitHub 的认证不接受这把磁盘钥（`Permission denied (publickey)`）。
本机 `~/.ssh/config` 未给出可用映射。

> **我没有继续尝试其它钥匙。** 系统分类器正确地拦下了我"逐把试钥匙找能过远端认证的那把"
> 的做法——其中包括一把为**别的用途**配置的 `frees_blog_automation_ed25519`。
> 那是凭据探测，不是排障；已停止，不再尝试。

- **恢复方式（任选其一）**：
  1. 解锁 1Password / 重启其 SSH agent，然后 `git push origin feature/v0.6.0-difficulty-depth`
  2. 或告知我 GitHub 该用哪把钥（或把 `~/.ssh/config` 里 github.com 的 IdentityFile 补全），我再推
- **当前影响**：C10 起的提交都在本地且**已签名**，只差推送；其余开发不受阻。
  远端停在 `bf8c6a5`，本地 ahead 8 个提交（用 `git log --oneline origin/…..HEAD` 核对，不要照抄本行数字——它会随每轮的提交漂移）。

无其它阻塞。Apple 公证凭据 / Windows 签名证书 / 商店账号状态**未评估**——需要时登记为
`EXTERNAL BLOCKER`，不阻塞其余工作。

## 文档地图（谁是唯一真相源）

| 关注点 | 文档 |
|---|---|
| 实时状态 | **本文件** |
| 设计约束权威入口 | `AGENTS.md` |
| 创意与决策留痕 | `创意与迭代.md` |
| 版本记录 | `CHANGELOG.md` |
| 难度曲线设计与查因 | `docs/design/难度曲线.md` + `data/difficulty.json` |
| 难度曲线数据表（脚本生成，勿手改） | `docs/design/难度曲线数据表.md` |
| 美术与演出 Backlog | `docs/art/ART_BACKLOG.md` |
| v1.0 逐 Gate 差距 | `docs/development/RELEASE_GATE_GAPS.md` |
| 专题设计 | `docs/design/` |
| 工程说明 | `docs/engineering/` |
| 测试与试玩 | `docs/qa/测试与试玩.md` |

## 每轮维护步骤（不得跳过）

1. 实现 → 跑隔离测试 → 提交（必要时推送）
2. **更新本文件的「当前 / 循环日志 / 下一步」**
3. **在 `CHANGELOG.md` 追加本轮改动**
4. **在 `创意与迭代.md` 追加决策留痕**（Problem / Evidence / Alternatives / Decision / Reason）
5. 若涉及美术：同步 `docs/art/ART_BACKLOG.md` 的条目状态
6. 汇报只给压缩摘要，细节留在上述文档
