extends RefCounted
## 临时尝试状态：最多一条已确认的玩家受击，不进入存档或指标。
const ADVICE := {
	"escort": "靠近灯车让它前进；留一份回复药可修车。",
	"ritual": "在祭印内积累进度；需要闪避时尽快回圈。",
	"shelter": "跟着移动灯区走，不要为了击杀长时间离开光圈。",
	"collapse": "先避开预警落点，等坍塌结束再处理敌群。"
}
var last_source := ""
var last_loss := 0.0

func reset() -> void:
	last_source = ""
	last_loss = 0.0

func note_hit(source: String, lost_hp: float) -> void:
	if not is_finite(lost_hp) or lost_hp <= 0.0:
		return
	last_source = source.left(28)
	last_loss = lost_hp

func snapshot(world: Node, reason: String) -> Dictionary:
	var source := ""
	if last_loss > 0.0:
		var label := last_source if not last_source.is_empty() else "来源未记录"
		source = "%s · 损失 %s 生命" % [label, ("%.1f" % last_loss if last_loss >= 0.1 else "不足 0.1")]
	var objective := ""
	var suggestion := ""
	var director: RefCounted = world.director
	if reason == "beacon":
		objective = "灯芯已被摧毁。"
		suggestion = "优先拦住靠近灯芯的敌人，再追击远处目标。"
	elif world.depth_enabled and not world.expedition.complete():
		objective = world.expedition.target_text()
		suggestion = str(ADVICE.get(world.expedition.mode, ""))
	elif director.boss_active:
		objective = "守卫尚未击败。"
		suggestion = "先躲过守卫的预警，再利用它攻击后的空档反击。"
	elif not director.objective_met():
		objective = "%s · %s" % [director.objective_text(), director.progress_text()]
	return {"source": source, "objective": objective, "suggestion": suggestion}
