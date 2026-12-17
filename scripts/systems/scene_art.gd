extends RefCounted
## 原图AtlasTexture切片，固定有限键缓存，不在绘制帧重复创建资源。
static var cache: Dictionary={}
static func region(id: String) -> Texture2D:
	var at: int=["gate","tower","ash","heart"].find(id)
	if at<0: at=0
	return piece("regions",Vector2i(at%2,at/2),Vector2i(2,2))
static func object(row: int,state: int) -> Texture2D:
	return piece("field-objects",Vector2i(clampi(state,0,3),clampi(row,0,5)),Vector2i(4,6))
static func piece(name: String,at: Vector2i,layout: Vector2i) -> Texture2D:
	var key:=name+str(at)
	if cache.has(key): return cache[key]
	var path:="res://assets/generated/v0.8/scenery/"+name+".png"
	if not ResourceLoader.exists(path): return null
	var source := load(path) as Texture2D
	if source == null or source.get_width() <= 0 or source.get_height() <= 0: return null
	var cell:=Vector2(source.get_width(),source.get_height())/Vector2(layout)
	var result:=AtlasTexture.new();result.atlas=source;result.region=Rect2(Vector2(at)*cell,cell)
	cache[key]=result;return result

static func prop(id: int) -> Texture2D:
	return piece("region-props",Vector2i(id%4,id/4),Vector2i(4,2))

static func status(id: String) -> Texture2D:
	var at: int=["frozen","fire","shock","wet","ash","bleed","black","shield","low","slow","stun","invulnerable","switch","heal","safe","seal"].find(id)
	if at<0: return null
	return piece("status-icons",Vector2i(at%4,at/4),Vector2i(4,4))
