extends Node2D
## 功能型视觉层；只绘制，不结算伤害。颜色之外用形状区分资源/危险。
const FONT = preload("res://assets/fonts/NotoSansSC-VF.ttf")
var world: Node
var icons: Dictionary = {}
func _draw() -> void:
	if not is_instance_valid(world) or not world.depth_enabled or world.state in ["menu","ending","won","lost"]: return
	var ex=world.expedition
	if ex.mode!="" and not ex.complete():
		var color:=Color("6cdcc8") if ex.mode!="ritual" else Color("b99add")
		draw_arc(ex.center,90 if ex.mode=="ritual" else 140,0,TAU,48,color,2)
		draw_circle(ex.center,9,color)
		draw_string(FONT,ex.center+Vector2(-90,-150),ex.target_text(),HORIZONTAL_ALIGNMENT_LEFT,-1,16,color)
	if ex.rescued and is_instance_valid(world.warden) and world.warden.kind=="boss" and world.warden.stage>=2:
		draw_arc(ex.center,140,0,TAU,40,Color("e8bd77"),2)
		draw_string(FONT,ex.center+Vector2(-65,155),"返城灯 · 周期护佑",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e8bd77"))
	for e in ex.events:
		var color:=Color("9bdbcb") if e.id=="rescue" else (Color("ba92cf") if e.id=="rift" else Color("ffcf86"))
		draw_rect(Rect2(e.p-Vector2(15,15),Vector2(30,30)),color,false,3)
		draw_string(FONT,e.p+Vector2(-22,-28),{"rescue":"救援","rift":"契约","cache":"物资"}[e.id],HORIZONTAL_ALIGNMENT_LEFT,-1,16,color)
	for h in ex.warning:
		draw_circle(h.p,h.radius,Color(.8,.15,.22,.15))
		draw_arc(h.p,h.radius,0,TAU,40,Color("ef657b"),3)
		draw_string(FONT,h.p+Vector2(-20,0),"%.1f"%h.left,HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("ef657b"))
	for f in world.weapons.fields: draw_circle(f.p,45,Color(1,.35,.1,.18))
	for enemy in world.enemies:
		if enemy.dead: continue
		var tags: Dictionary=world.weapons.react.states.get(enemy.get_instance_id(),{})
		var n:=0
		for tag in tags:
			var color: Color=world.weapons.react.COLORS.get(tag,Color.WHITE)
			draw_rect(Rect2(enemy.position+Vector2(n*9-18,-enemy.radius-16),Vector2(7,7)),color)
			n+=1
	var p=world.player
	if p.shield_charges>0 or p.invulnerable>0: draw_arc(p.position,p.radius+12,0,TAU,40,Color("88dced"),2)
	if p.hp<p.max_hp*.35: draw_arc(p.position,p.radius+16,0,TAU,40,Color("f17b6f"),3)
	# 攻击用几何表达实际方向；不把危险预警和友方斩击画成同一种圆。
	if p.attack_pose>0 and world.weapons.current().kind=="melee":
		var entry: Dictionary=world.weapons.current()
		var dir: Vector2=world.weapons.direction(world)
		if dir==Vector2.ZERO: dir=p.facing
		if entry.id=="frost":
			draw_arc(p.position,float(entry.radius),dir.angle()-1.1,dir.angle()+1.1,20,Color("97e7ff"),5,true)
		else:
			var side:=dir.orthogonal()
			draw_polyline(PackedVector2Array([p.position,p.position+dir*35+side*14,p.position+dir*70-side*12,p.position+dir*float(entry.radius)]),Color("c59fff"),5,true)
	# 槽位固定等宽，所有文案裁剪在自己的盒子内。
	for i in range(2):
		var id: String=world.weapons.slots[i]
		var at:=Vector2(50+i*205,746)
		draw_rect(Rect2(at,Vector2(196,42)),Color(.04,.08,.11,.9))
		draw_rect(Rect2(at,Vector2(196,42)),Color("e8b56b") if i==world.weapons.active else Color("506878"),false,2)
		if icons.has(id): draw_texture_rect(icons[id],Rect2(at+Vector2(5,2),Vector2(38,38)),false)
		draw_string(FONT,at+Vector2(48,25),str(world.weapons.catalog[id].name),HORIZONTAL_ALIGNMENT_LEFT,140,17,Color("e2dbcf"))

	for i in range(world.weapons.relics.size()):
		var id: String=world.weapons.relics[i]
		if icons.has(id): draw_texture_rect(icons[id],Rect2(Vector2(50+i*42,685),Vector2(36,36)),false)
	for i in range(world.items.slots.size()):
		var id: String=world.items.slots[i]
		var at:=Vector2(860+i*178,746)
		if icons.has(id): draw_texture_rect(icons[id],Rect2(at,Vector2(38,38)),false)
		draw_string(FONT,at+Vector2(42,22),world.items.key_label_for(id)+" "+str(world.items.definition(id).name),HORIZONTAL_ALIGNMENT_LEFT,130,14,Color("c2dedf"))
		var left: float=world.items.cooldown_left(id)
		if left>0: draw_arc(at+Vector2(19,19),20,-PI/2,TAU*clampf(left/float(world.items.definition(id).cooldown),0,1)-PI/2,24,Color("e5b466"),3)
