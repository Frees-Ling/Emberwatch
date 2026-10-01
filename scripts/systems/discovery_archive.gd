extends RefCounted
const Storage = preload("res://scripts/systems/player_storage.gd")
## 图鉴只解锁知识；按五秒合并写入，不在每只怪死亡时写磁盘。
var encounters: Dictionary = {}
var kills: Dictionary = {}
var dirty := false
var timer := 5.0
var save_path := ""
func _init(target: String = "") -> void:
	save_path=Storage.path("discovery.cfg") if target=="" else target
	var file:=ConfigFile.new()
	if file.load(save_path)!=OK: return
	for section in ["encounters","kills"]:
		for id in file.get_section_keys(section) if file.has_section(section) else PackedStringArray():
			if section=="encounters" and encounters.size()<16: encounters[id]=true
			elif section=="kills" and kills.size()<16: kills[id]=clampi(int(file.get_value(section,id,0)),0,999999)
func observe(id: String, defeated: bool = false) -> void:
	if encounters.size()>=16 and not encounters.has(id): return
	encounters[id]=true
	if defeated: kills[id]=mini(999999,int(kills.get(id,0))+1)
	dirty=true
func flush(allowed: bool) -> void:
	if not allowed or not dirty: return
	var file:=ConfigFile.new()
	for id in encounters: file.set_value("encounters",id,true)
	for id in kills: file.set_value("kills",id,kills[id])
	if file.save(save_path)==OK: dirty=false
func tick(dt: float, allowed: bool) -> void:
	timer-=dt
	if timer<=0: timer=5; flush(allowed)
