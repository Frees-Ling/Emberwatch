extends RefCounted
## 每幕恢复预算（v0.6.0）：给所有"回玩家生命"的通道加一个共享上限。
##
## 为什么需要它（v0.5.0 的查因）：
##   击杀掉落、Q 回复药、幕间休整、升级回血、灯下修补各自都有上限，
##   但它们之间**没有任何共享预算**。敌人伤害又是常数（见 docs/design/难度曲线.md §1.1），
##   于是"每幕开始时把血补满，然后站着打"成为最优解——这就是用户说的永久满血。
##
## 规则：
##   - 预算 = 最大生命 × 难度系数（data/difficulty.json → recovery.per_act_fraction）；
##   - 每次进入新的一幕回满；难度越高预算越小；
##   - 预算按**比例**而不是固定值：玩家最大生命会涨，固定值到后期会变成零头，
##     按比例则回血价值随章节自动缩水，这正是反滚雪球要的效果；
##   - 预算耗尽后恢复量为 0，但**不阻止**玩家继续捡补给（补给留在背包里，
##     下一幕预算回满时仍然可用）——所以这不是"删掉恢复"，而是"把它变成资源抉择"。
##
## 不计入预算的（有意为之，写进 data/difficulty.json 的 rationale）：
##   - 生命上限提升带来的那部分（那是构筑，不是恢复）；
##   - 灯芯修补（那是守灯章节的任务目标，不是玩家生命）；
##   - 剧情奖励的固定回血（叙事奖励不该被配给）。

## 预算总量（绝对值，= 比例 × 幕开始时的最大生命）。
var capacity := 0.0
var spent := 0.0
var difficulty := "normal"
var act_index := -1
## 最近一次被预算削掉的量，供 HUD 与测试观察（不参与任何玩法判定）。
var last_clipped := 0.0
var enabled := false
## 本难度的每幕预算比例（× 最大生命）。
var fraction := 0.0

## 主控制器在开局时装配：curve 提供难度系数，mode 是当前难度 id。
## 曲线缺失时 enabled=false，所有恢复不限量（保持 v0.5.0 行为，缺数据也能跑）。
func setup(curve, mode: String) -> void:
	difficulty = mode
	enabled = curve != null and not curve.data.is_empty()
	fraction = curve.recovery_fraction(mode) if enabled else 0.0
	capacity = 0.0
	spent = 0.0
	act_index = -1

## 进入新的一幕：预算按当前最大生命重新计算并回满。
##
## max_hp 在幕间可能因为休整/升级变高，所以每幕都要重算，不能只在开局算一次。
## fraction 来自难度曲线（难度越高越小）。
func begin_act(ratio_in: float, max_hp: float, index: int) -> void:
	fraction = maxf(0.0, ratio_in)
	act_index = index
	spent = 0.0
	last_clipped = 0.0
	capacity = fraction * maxf(1.0, max_hp)

func remaining() -> float:
	return maxf(0.0, capacity - spent)

func exhausted() -> bool:
	if not enabled:
		return false
	return remaining() <= 0.001

func ratio() -> float:
	if not enabled or capacity <= 0.0:
		return 1.0
	return clampf(remaining() / capacity, 0.0, 1.0)

## 申请恢复 amount 点生命，返回**实际允许**的量（可能被预算削掉一部分或全部）。
## 调用方必须用返回值，而不是自己再算一次。
func request(amount: float) -> float:
	if amount <= 0.0:
		return 0.0
	if not enabled:
		# 没有曲线数据：不限制（保持 v0.5.0 行为，缺数据也能跑）。
		return amount
	var allowed: float = minf(amount, remaining())
	spent += allowed
	last_clipped = maxf(0.0, amount - allowed)
	return allowed

## HUD 用的一行状态：只在预算吃紧时才显示，避免常驻噪音。
func status_text() -> String:
	# act_index < 0 表示还没进入任何一幕（章节卡/菜单阶段）。这时 capacity 还是 0，
	# 若不拦住就会显示成"本幕恢复已用尽"——一个玩家还没开始就被判死刑的假状态。
	if not enabled or capacity <= 0.0 or act_index < 0:
		return ""
	if exhausted():
		return "本幕恢复已用尽（%d/%d）" % [roundi(capacity), roundi(capacity)]
	if ratio() <= 0.34:
		return "本幕恢复 %d/%d" % [roundi(remaining()), roundi(capacity)]
	return ""

## 自检：预算必须随难度单调不增，否则"炼狱更简单"。
static func validate_table(table: Dictionary) -> Array[String]:
	var issues: Array[String] = []
	var order := ["story", "normal", "nightmare"]
	for i in range(1, order.size()):
		var previous := float(table.get(order[i - 1], 1.0))
		var current := float(table.get(order[i], 1.0))
		if current > previous + 0.0001:
			issues.append("恢复预算 %s(%.2f) 高于 %s(%.2f)：难度越高预算必须越小" % [order[i], current, order[i - 1], previous])
	return issues
