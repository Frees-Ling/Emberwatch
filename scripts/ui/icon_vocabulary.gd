extends RefCounted
## 同一语义只有一个图标入口；原生SVG支持高分辨率缩放，不烘焙中文文字。
const ALIASES := {"low":"danger","shelter":"escort","safe":"invulnerable","switch":"backpack","heavy":"stun","wind":"dash","shield":"barrier","ice":"frozen","rift":"echo","collapse":"danger","wet":"gray_tide","ash":"ashfall","black":"echo"}
const LABELS := {"heal":"回复药","barrier":"护盾符","bomb":"爆燃瓶","backpack":"行囊","dash":"冲刺","skill":"角色技能","escort":"护送","rescue":"救援","ritual":"仪式","shop":"行商","altar":"祭坛","cache":"物资","danger":"危险区","reward":"奖励","story":"剧情目标","blood_price":"血价","seal":"封印","mutation":"异变","echo":"幻影","famine":"恢复受限","gray_tide":"灰潮","frozen":"冻结","fire":"灼烧","shock":"感电","bleed":"流血","slow":"减速","invulnerable":"无敌","stun":"眩晕","ember":"角色资源","ashfall":"落焰","gold":"灰币","material":"灰烬碎片"}
const ATLAS_IDS := ["heal", "barrier", "bomb", "backpack", "dash", "skill", "escort", "rescue", "ritual", "shop", "altar", "cache", "danger", "reward", "story", "blood_price", "seal", "mutation", "echo", "famine", "gray_tide", "frozen", "fire", "shock", "bleed", "slow", "invulnerable", "stun", "ember", "ashfall"]
static var cache: Dictionary={}
static func texture(id: String) -> Texture2D:
	var key: String=ALIASES.get(id,id)
	if cache.has(key): return cache[key]
	if key in ["gold", "material"]:
		var path := "res://assets/generated/v0.11/" + key + ".png"
		if ResourceLoader.exists(path):
			cache[key] = load(path)
			return cache[key]
	var cell_index:=ATLAS_IDS.find(key)
	var atlas_path:="res://assets/generated/v0.10/battle-icons.png"
	if cell_index>=0 and ResourceLoader.exists(atlas_path):
		var source: Texture2D=load(atlas_path)
		var cell:=source.get_size()/Vector2(6,5)
		var result:=AtlasTexture.new();result.atlas=source
		result.region=Rect2(Vector2(cell_index%6,int(cell_index/6))*cell,cell)
		cache[key]=result;return result
	var path:="res://assets/ui/v0.10/"+key+".svg"
	if not ResourceLoader.exists(path): return null
	cache[key]=load(path)
	return cache[key]
static func paint(canvas: CanvasItem,id: String,at: Vector2,size: float,color: Color=Color.WHITE) -> void:
	var icon:=texture(id)
	if icon: canvas.draw_texture_rect(icon,Rect2(at-Vector2.ONE*size*.5,Vector2.ONE*size),false,color)

static func description(id: String) -> String:
	var key: String=ALIASES.get(id,id)
	var explanations: Dictionary={"blood_price":"补给价格降低，但每次购买给首领追加一轮落点；最多五轮。","seal":"暂时无法切换武器；完成本幕地图目标解除。","mutation":"精英带护甲、爆燃或疾行词缀；先辨认，再选攻击位置。","echo":"每隔一段时间攻击你的旧位置；看到红圈就离开。","famine":"本幕恢复预算减少；回复药也共享此预算。"}
	return str(LABELS.get(key,"未知标记"))+"："+str(explanations.get(key,"在F1教程或Tab详情中查看机制。"))
