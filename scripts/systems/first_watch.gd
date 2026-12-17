extends RefCounted
## 首章切片是已有任务数据的一个版本，而不是新的路线或一套平行存档。
## 只有玩家从新局入口明确开始时才构造；继续时沿用原 chapter_missions。
const CHAPTER := "lan_1_gate"
const REVISION := 1
const ACTS := ["城门外沿", "断墙缺口", "灯房废墟", "城门内侧", "灰潮中段", "城门守骸"]
const BRIEFS := [
	"清掉门前散兵。先拉开距离，再从侧面绕过它们。",
	"进入灯车周围的光圈，陪它穿过缺口。",
	"站进祭印直到破印；敌人逼近时，冲刺后再回来。",
	"跟着移动灯区穿过城门，别留在暗处。",
	"避开落点，等坍塌停下。",
	"留一次冲刺应对门卫冲锋；看到侧后方空位再反击。",
]
# 幕序号不变，四项关卡目标仍由 Expedition 执行；秒数只是基础目标门槛，不是总耗时。
const MIN_SECONDS := [0, 34, 27, 39, 35, 18]
const TARGET_KILLS := [18, 0, 0, 0, 0, 0]
const CAPS := [12, 12, 13, 13, 14, 15]
const SPAWN_SECONDS := [1.1, 1.45, 1.45, 1.45, 1.5, 1.35]

## 三项原有活动各出现一次，先给当幕主目标留出注意力。
static func optional_event(act: int) -> Dictionary:
	match act:
		0: return {"id":"rescue", "at":14.0, "position":Vector2(230, 340)}
		2: return {"id":"rift", "at":20.0, "position":Vector2(1040, 410)}
		3: return {"id":"cache", "at":22.0, "position":Vector2(230, 480)}
		_: return {}

static func requested(mode: String, role: String) -> bool:
	return mode == "interwoven" and role == "lan"

static func active(chapter_id: String, mission: Dictionary, depth: bool) -> bool:
	return depth and chapter_id == CHAPTER and mission.get("first_watch_revision", 0) == REVISION

static func prepare(mission: Dictionary) -> Dictionary:
	var source: Array = mission.get("acts", [])
	if source.size() != ACTS.size(): return mission
	for i in range(ACTS.size()):
		if not source[i] is Dictionary or str(source[i].get("name", "")) != ACTS[i]: return mission
	var result := mission.duplicate(true)
	result["first_watch_revision"] = REVISION
	var route_acts: Array = result.acts
	for i in range(ACTS.size()):
		var act: Dictionary = route_acts[i]
		act["brief"] = BRIEFS[i]
		act["duration"] = MIN_SECONDS[i]
		act["kills"] = TARGET_KILLS[i]
		act["cap"] = CAPS[i]
		act["spawn_interval"] = SPAWN_SECONDS[i]
		act["elite_at"] = 999
		act["warden_kind"] = "boss" if i == ACTS.size() - 1 else "none"
		# 原章节事件正文仍在 story JSON。保留切片内能完整发生的事件，
		# 删除 3 分钟排队时序，不把一幕里的教学、落焰和补给挤在一起。
		act["events"] = selected_events(i, act.get("events", []))
	return result

static func selected_events(index: int, events: Array) -> Array:
	var result: Array = []
	var preferred := ["wave", "wave", "ember", "wave", "shout", "ember"]
	var seconds := [8.0, 15.0, 13.0, 15.0, 14.0, 10.0]
	for entry in events:
		if not entry is Dictionary or str(entry.get("kind", "")) != preferred[index]: continue
		var event: Dictionary = entry.duplicate(true)
		event["at"] = seconds[index]
		result.append(event)
		break
	return result
