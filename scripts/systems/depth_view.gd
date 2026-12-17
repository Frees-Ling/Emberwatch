extends Node2D
## 功能型视觉层；只绘制，不结算伤害。颜色之外用形状区分资源/危险。
const Icon=preload("res://scripts/ui/icon_vocabulary.gd")
const SceneArt=preload("res://scripts/systems/scene_art.gd")
const ChapterBoss=preload("res://scripts/actors/enemies/chapter_boss.gd")
const Expedition = preload("res://scripts/systems/expedition_system.gd")
const FONT = preload("res://assets/fonts/NotoSansSC-VF.ttf")
var markers:=preload("res://scripts/ui/world_marker_layout.gd").new()
var ground_only := false
var world: Node
var icons: Dictionary = {}
func _draw() -> void:
	if not is_instance_valid(world) or not world.depth_enabled or world.state in ["menu","ending","won","lost"]: return
	if ground_only: draw_ground()
	else:
		draw_overlay()
		draw_debug_geometry()
		draw_charge_meter()

func draw_ground() -> void:
	markers.begin(world)
	for wall in world.campaign_world.walls:
		if SceneArt.prop(0)==null: draw_rect(wall,Color("314652"))
	if world.campaign_world.gate.size!=Vector2.ZERO and not world.campaign_world.opened:
		draw_rect(world.campaign_world.gate,Color(1,.6,.2,.25));markers.paint(self,world.campaign_world.gate.position+Vector2(0,-30),"seal","落闸",Color("ffcf86"),50)
	if is_instance_valid(world.warden) and world.warden is ChapterBoss:
		for point in world.warden.weak_spots: draw_arc(point,40,0,TAU,32,Color("86dfcc"),3)
	for wall in world.campaign_world.walls:
		var tile: Texture2D=SceneArt.prop(0)
		if tile!=null:
			var vertical: bool=wall.size.y>wall.size.x
			var length: float=wall.size.y if vertical else wall.size.x
			var count:=maxi(1,int(ceil(length/48)))
			for i in range(count):
				var at: Vector2=wall.position+(Vector2(wall.size.x*.5,(i+.5)*length/count) if vertical else Vector2((i+.5)*length/count,wall.size.y*.5))
				draw_texture_rect(tile,Rect2(at-Vector2(25,27),Vector2(50,54)),false)
	if world.campaign_world.gate.size!=Vector2.ZERO:
		field(5,(2 if world.campaign_world.walls.has(world.campaign_world.gate) else 3) if world.campaign_world.opened else 1,world.campaign_world.gate.get_center(),70)
	for obstacle in world.map_theme.terrain.obstacles:
		var rubble: Texture2D=SceneArt.prop(1)
		if rubble!=null:
			var size: float=float(obstacle.radius)*2
			draw_texture_rect(rubble,Rect2(obstacle.p-Vector2(size*.5,size*.65),Vector2(size,size*1.1)),false)
	for zone in world.map_theme.terrain.hazards:
		var phase: int=["idle","warn","active","cooldown"].find(str(zone.phase))
		field(3,maxi(0,phase),zone.p,float(zone.radius)*1.5)
	if is_instance_valid(world.oath_bell):
		var bell: Node2D = world.oath_bell
		var quiet: bool = bell.finished or bell.active_oaths() <= 0
		field(1, 3 if quiet else (1 if bell.tolling() else 0), bell.position, 75)
	if is_instance_valid(world.altar): field(2,3 if world.altar.spent else (2 if world.altar.charging else 0),world.altar.position,95)
	if world.state in ["rest","shop","equipment"]:
		var stand: Texture2D=SceneArt.prop(6 if world.state=="shop" else 7)
		if stand!=null: draw_texture_rect(stand,Rect2(70,560,120,110),false)
	var ex=world.expedition
	if ex.mode=="escort":
		field(0,2 if ex.complete() else 1,ex.center,90)
		draw_rect(Rect2(ex.center+Vector2(-44,54),Vector2(88,6)),Color("342b35"))
		draw_rect(Rect2(ex.center+Vector2(-44,54),Vector2(88*ex.escort_hp/ex.escort_max_hp,6)),Color("6cdcc8") if ex.escort_hp>ex.escort_max_hp*.35 else Color("ef657b"))
		markers.reserve(Rect2(ex.center+Vector2(-44,54),Vector2(88,6)))
		markers.paint(self,ex.center+Vector2(0,90),"escort","灯车 %d/%d"%[ex.escort_hp,ex.escort_max_hp],Color("c2dedf"),70)
	# 坍塌没有需要站入的固定任务圈：只绘制下面的真实落点，不画虚假安全区。
	if not ex.complete():
		match ex.mode:
			"escort":
				draw_order(ex.center, Expedition.ESCORT_RANGE, "escort", "跟随灯车", Color("6cdcc8"), 2)
			"ritual":
				draw_order(ex.center, Expedition.RITUAL_RANGE, "ritual", "进圈破印", Color("b99add"), 4)
			"shelter":
				draw_order(ex.center, Expedition.SHELTER_RANGE, "shelter", "留在灯区", Color("6cdcc8"), 8)
	if ex.rescued and is_instance_valid(world.warden) and world.warden.kind=="boss" and world.warden.stage>=2:
		draw_arc(ex.center,140,0,TAU,40,Color("e8bd77"),2)
		markers.paint(self,ex.center+Vector2(0,155),"shelter","返城灯",Color("e8bd77"),70)
	# 高优先级危险先占位，活动/辅助字随后；真实地面范围永远保留。
	for h in ex.warning:
		draw_circle(h.p,h.radius,Color(.8,.15,.22,.15))
		draw_arc(h.p,h.radius,0,TAU,40,Color("ef657b"),3)
		markers.paint(self,h.p,"danger","塌落",Color("ef657b"),90)
	for e in ex.events:
		var color:=Color("9bdbcb") if e.id=="rescue" else (Color("ba92cf") if e.id=="rift" else Color("ffcf86"))
		var point: Vector2 = e.p
		# 只在交互距离内画四段静态刻线；保留原地面绘制层，不穿透视野遮罩。
		if _center_visible(point) and world.player.position.distance_squared_to(point) < Expedition.EVENT_RANGE * Expedition.EVENT_RANGE:
			for i in range(4):
				var angle := float(i) * PI * 0.5
				draw_arc(point, Expedition.EVENT_RANGE, angle - 0.10, angle + 0.10, 5, color, 2.0, true)
		draw_marker(point,str(e.id),color)
	for f in world.weapons.fields: draw_circle(f.p,45,Color(1,.35,.1,.18))
	markers.flush(self)

func draw_overlay() -> void:
	if world.state=="playing" and is_instance_valid(world.warden) and world.warden is ChapterBoss and world.warden.finale:
		draw_boss_bars(world.warden)
	for enemy in world.enemies:
		if enemy.dead: continue
		var tags: Dictionary=world.weapons.react.states.get(enemy.get_instance_id(),{})
		var n:=0
		for tag in tags:
			var color: Color=world.weapons.react.COLORS.get(tag,Color.WHITE)
			var icon: Texture2D=Icon.texture("frozen" if tag=="ice" else str(tag))
			if icon!=null: draw_texture_rect(icon,Rect2(enemy.position+Vector2(n*15-18,-enemy.radius-24),Vector2(14,14)),false)
			else: draw_rect(Rect2(enemy.position+Vector2(n*9-18,-enemy.radius-16),Vector2(7,7)),color)
			var remaining: float = float(tags[tag])
			draw_string(FONT, enemy.position+Vector2(n*20-18,-enemy.radius-9), "%.1f" % remaining, HORIZONTAL_ALIGNMENT_LEFT, 20, 9, Color("c2dedf"))
			n+=1
	var p=world.player
	var status: Array[String]=[]
	if p.shield_charges>0: status.append("shield")
	if p.hp<p.max_hp*.35: status.append("low")
	if p.slow_time>0: status.append("slow")
	if p.invulnerable>0: status.append("invulnerable")
	if "seal" in world.campaign_world.current_rules: status.append("seal")
	for i in range(status.size()):
		var icon: Texture2D=Icon.texture(status[i])
		if icon!=null: draw_texture_rect(icon,Rect2(p.position+Vector2(-40+i*21,-58),Vector2(20,20)),false)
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
	# 武器与遗物入口由统一HUD组件呈现，世界绘制层不再跨层画Hotbar。

func field(row: int,state: int,point: Vector2,size: float) -> void:
	var texture: Texture2D=SceneArt.object(row,state)
	if texture!=null: draw_texture_rect(texture,Rect2(point-Vector2.ONE*size*.5,Vector2.ONE*size),false)

## 实线边界描述真实判定距离；刻线数量用于弱色觉区分，不靠闪烁。
func draw_order(point: Vector2, radius: float, id: String, title: String, color: Color, ticks: int) -> void:
	draw_arc(point, radius, 0, TAU, 48, color, 2.0, true)
	for i in range(ticks):
		var direction := Vector2.RIGHT.rotated(float(i) * TAU / float(ticks))
		var edge := point + direction * radius
		# 刻线只向圈内，不扩大玩家对碰撞边界的理解。
		draw_line(edge, edge - direction * 8.0, color, 2.0, true)
	if _center_visible(point):
		markers.paint(self,point+Vector2(0,-radius+15),id,title,color,70)

func _center_visible(point: Vector2) -> bool:
	if world.director.difficulty != "nightmare":
		return true
	# 留出标签可能避让的距离；不扩大现有视野或追踪雾中的精确位置。
	var radius: float = maxf(0.0, world.vision.effective_radius(world) - 35.0)
	return world.player.position.distance_squared_to(point) < radius * radius

## 功能标记：救援为十字、契约为裂隙菱形、物资为箱；颜色只是第二识别通道。
func draw_marker(point: Vector2, id: String, color: Color) -> void:
	# 雾中保留原地面图标（仍受视野遮罩），不新增会经避让漂移的文字。
	markers.paint(self,point,id,Expedition.event_title(id) if _center_visible(point) else "",color,60)
func draw_boss_bars(boss: Node) -> void:
	var start:=Vector2(410,158)
	draw_rect(Rect2(start-Vector2(12,0),Vector2(464,58)),Color(.02,.04,.06,.92))
	var label: String=(boss.combo_name if boss.combo_name!="" else boss.title)+" · 终幕 第%d/3阶段"%boss.stage
	if boss.transition_left>0: label+=" · 形态变化 %.1f秒"%boss.transition_left
	draw_string(FONT,start+Vector2(0,19),label,HORIZONTAL_ALIGNMENT_LEFT,440,16,Color("ffcf86"))
	for i in range(3):
		var at:=start+Vector2(i*148,30)
		var fraction: float=0 if i<boss.stage-1 else (boss.phase_ratio() if i==boss.stage-1 else 1)
		draw_rect(Rect2(at,Vector2(140,9)),Color("342b35"))
		draw_rect(Rect2(at,Vector2(140*fraction,9)),[Color("d99b5b"),Color("d88477"),Color("e76f97")][i])
		draw_string(FONT,at+Vector2(0,23),"%d阶段 · %.1f倍生命"%[i+1,boss.phase_hp[i]/boss.phase_hp[0]],HORIZONTAL_ALIGNMENT_LEFT,140,11,Color("becbd0"))

func draw_debug_geometry() -> void:
	if not is_instance_valid(world.developer_tools) or not world.debug.session_active: return
	for enemy in world.enemies:
		if world.developer_tools.enabled("collisions"): draw_arc(enemy.position,enemy.radius,0,TAU,24,Color("63e8b5"),1,true)
		if world.developer_tools.enabled("aggro"): draw_line(enemy.position,world.enemy_focus(enemy),Color("efb05e"),1,true)
	if world.developer_tools.enabled("collisions"): draw_arc(world.player.position,world.player.radius,0,TAU,24,Color("97e7ff"),1,true)
	if world.developer_tools.enabled("paths"):
		for record in world.campaign_world.navigation.cache.values():
			var points: Variant=record.get("points",PackedVector2Array())
			if points is PackedVector2Array and points.size()>1: draw_polyline(points,Color("bbaaef"),1,true)

func draw_charge_meter() -> void:
	if not world.charged_attack.holding: return
	var ratio: float=world.charged_attack.ratio()
	var at: Vector2=world.player.position
	draw_arc(at,world.player.radius+19,-PI/2,-PI/2+TAU*ratio,36,Color("ffcf86") if ratio<1 else Color("e5f5ff"),3,true)
