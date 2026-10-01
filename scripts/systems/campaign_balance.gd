extends RefCounted
## 固定章节设计预算，不读取玩家当前DPS，不因玩家换装即时追涨敌人。
## 普通群怪保留清场；战术怪和首领用期望单体输出×职责时间设耐久下限。
var data: Dictionary={}
func setup(source: Dictionary) -> void: data=source
func power_at(position: int) -> float:
	var rows: Array=data.get("expected_power",[])
	if rows.is_empty(): return 1.0
	var row: Dictionary=rows[clampi(position-1,0,rows.size()-1)]
	return float(row.damage)*float(row.power)*float(row.shots)*float(row.focus)/maxf(.15,float(row.interval))
func hp_floor(kind: String,position: int,act_index: int,mode_hp: float,elite: bool=false) -> float:
	var seconds: float=float(data.get("role_seconds",{}).get(kind,0))
	if seconds<=0: return 0
	var act: float=1.0+float(data.get("act_growth",.06))*clampi(act_index,0,5)
	return power_at(position)*seconds*act*mode_hp*(1.4 if elite else 1.0)

static var compiled: Dictionary={}
static func compiled_baselines() -> Dictionary:
	if compiled.is_empty(): compiled=JSON.parse_string(FileAccess.get_file_as_string("res://data/encounter_baselines.json"))
	return compiled
var baselines: Dictionary={}
func load_baselines() -> void:
	baselines=compiled_baselines()
func act_baseline(chapter: String,act: int) -> Dictionary:
	return baselines.get("acts",{}).get(chapter+":"+str(act),{})
func enemy_stats(kind: String,world: Node) -> Dictionary:
	var entry:=act_baseline(world.story.current,world.director.act_index) if world.depth_enabled else {}
	return entry.get("enemies",world.data.enemies).get(kind,{}).duplicate(true)
func role_hp_multiplier(kind: String,position: int) -> float:
	var row: Dictionary=baselines.get("depth_role_hp",{}).get(kind,{})
	return float(row.get("base",1))+float(row.get("chapter_growth",0))*position
