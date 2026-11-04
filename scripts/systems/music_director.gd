extends RefCounted
## 唯一音乐情境策略。音频节点独占播放器；状态规则从JSON读取，旧play_music接口也经过这里。
var definition: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/music_states.json"))
var state:="Menu"
var source:="startup"
var changed_msec:=0
var requested_track:="ambient"
const ALIASES={"ambient":"Menu","depth_explore":"Exploration","battle":"Combat","depth_battle":"Combat","depth_danger":"Danger","depth_boss":"Boss","boss_phase2":"BossPhase2","boss_phase3":"BossPhase3","depth_event":"Event","depth_rest":"Rest","depth_shop":"Shop","depth_blackout":"BlackTide","depth_ending":"Ending"}
func transition(next: String, origin: String) -> bool:
	if not definition.states.has(next): next="Exploration"
	if state==next: return false
	state=next;source=origin;changed_msec=Time.get_ticks_msec()
	requested_track=str(definition.states[state].track)
	return true
func select(world: Node) -> String:
	if world.state in ["menu","settings","credits","camp"]: return "Menu"
	if world.state in ["ending","won","lost"]: return "Ending"
	if world.state=="shop": return "Shop"
	if world.state in ["rest","equipment","intermission"]: return "Rest"
	if world.state!="playing": return state # 暂停/剧情不关闭音乐，不抢占商店与首领。
	if is_instance_valid(world.warden) and world.warden.kind=="boss": return ["Boss","BossPhase2","BossPhase3"][clampi(world.warden.stage-1,0,2)]
	if world.player.hp<world.player.max_hp*.35: return "Danger"
	if world.blackout>0: return "BlackTide"
	if world.depth_enabled and not world.expedition.events.is_empty(): return "Event"
	return "Exploration" if world.depth_enabled and world.director.act_elapsed<30 else "Combat"
func fallback() -> String: return str(definition.get("fallback","ambient"))
func pressure_gain() -> float: return float(definition.states.get(state,{}).get("pressure_gain_db",-48))
