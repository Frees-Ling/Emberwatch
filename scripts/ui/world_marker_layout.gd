extends RefCounted
## 场内标记固定间距、空间桶碰撞与有界候选偏移。角色/血条先占位，无法放下的辅助标签隐藏。
const Tokens=preload("res://scripts/ui/ui_tokens.gd")
const Icon=preload("res://scripts/ui/icon_vocabulary.gd")
const Budget=preload("res://scripts/systems/runtime_budget.gd")
var bounds:=Rect2(48,126,1184,604)
var occupied: Dictionary={}
var rectangles: Array[Rect2]=[]
var first_seen: Dictionary={}
var accepted: Array[Dictionary]=[]
var rejected:=0
var request_count:=0
var pending: Array[Dictionary]=[]
const CELL:=64.0
const GAP:=8.0
func begin(world: Node) -> void:
	occupied.clear();rectangles.clear();accepted.clear();pending.clear();rejected=0;request_count=0
	reserve(Rect2(world.player.position+Vector2(-54,-68),Vector2(108,72)))
	for enemy in world.enemies:
		if not enemy.dead: reserve(Rect2(enemy.position+Vector2(-38,-enemy.radius-36),Vector2(76,40)))
	if is_instance_valid(world.warden): reserve(Rect2(398,158,464,66))
func keys(rect: Rect2) -> Array[Vector2i]:
	var result: Array[Vector2i]=[]
	var a:=Vector2i(floori(rect.position.x/CELL),floori(rect.position.y/CELL))
	var b:=Vector2i(floori(rect.end.x/CELL),floori(rect.end.y/CELL))
	for x in range(a.x,b.x+1):
		for y in range(a.y,b.y+1): result.append(Vector2i(x,y))
	return result
func reserve(rect: Rect2) -> void:
	var id:=rectangles.size();rectangles.append(rect)
	for key in keys(rect):
		if not occupied.has(key): occupied[key]=[]
		occupied[key].append(id)
func free_space(rect: Rect2) -> bool:
	if not bounds.encloses(rect): return false
	for key in keys(rect):
		for id in occupied.get(key,[]):
			if rectangles[id].intersects(rect.grow(2)): return false
	return true
func place(point: Vector2, id: String, text: String="", priority: int=50) -> Dictionary:
	request_count+=1
	if request_count>Budget.value("world_markers",64): rejected+=1;return {}
	var now:=Time.get_ticks_msec()
	if not first_seen.has(id): first_seen[id]=now
	var label: String=text if now-int(first_seen[id])<3500 else ""
	var width:=maxf(40,minf(144,Tokens.FONT.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x))
	var height: float=40.0+(GAP+18 if label!="" else 0)
	var offsets: Array[Vector2]=[Vector2.ZERO,Vector2(0,-58),Vector2(0,58),Vector2(58,0),Vector2(-58,0),Vector2(72,-64),Vector2(-72,-64),Vector2(72,64),Vector2(-72,64),Vector2(0,-116),Vector2(0,116),Vector2(116,0),Vector2(-116,0),Vector2(116,-116),Vector2(-116,-116),Vector2(116,116),Vector2(-116,116)]
	for offset in offsets.slice(0,Budget.value("world_marker_probes",18)):
		var at: Vector2=point+offset
		var rect:=Rect2(at-Vector2(width*.5,20),Vector2(width,height))
		if not free_space(rect): continue
		reserve(rect)
		var record:={"id":id,"anchor":point,"point":at,"icon":Rect2(at-Vector2(20,20),Vector2(40,40)),"label":label,"text_rect":Rect2(at+Vector2(-width*.5,20+GAP),Vector2(width,18)),"bounds":rect,"priority":priority}
		accepted.append(record);return record
	# 次要说明放不下时只放图标，仍然保持头顶安全区；危险范围的地面预警从不隐藏。
	if label!="":
		first_seen[id]=now-3501
		return place(point,id,"",priority)
	rejected+=1;return {}
func paint(_canvas: Node2D, point: Vector2, id: String, text: String, color: Color, priority: int=50) -> void:
	if pending.size()<Budget.value("world_markers",64): pending.append({"point":point,"id":id,"text":text,"color":color,"priority":priority})
func flush(canvas: Node2D) -> void:
	pending.sort_custom(func(a,b): return a.priority>b.priority)
	for entry in pending: draw_record(canvas,entry)
	pending.clear()
func draw_record(canvas: Node2D, entry: Dictionary) -> void:
	var point: Vector2=entry.point
	var color: Color=entry.color
	var item:=place(point,str(entry.id),str(entry.text),int(entry.priority))
	if item.is_empty(): return
	if point.distance_squared_to(item.point)>64: canvas.draw_line(point,item.point,Color(color,.4),1.0,true)
	canvas.draw_circle(item.point,20,Color(.02,.05,.07,.7))
	Icon.paint(canvas,str(entry.id),item.point,30,color)
	if item.label!="":
		# 辅助文字用明亮中性色与深色衬底，危险红圈上仍能清晰阅读。
		canvas.draw_rect(item.text_rect,Color(.02,.04,.06,.86))
		canvas.draw_string(Tokens.FONT,item.text_rect.position+Vector2(0,14),item.label,HORIZONTAL_ALIGNMENT_CENTER,item.text_rect.size.x,13,Color("f4e8d2"))
