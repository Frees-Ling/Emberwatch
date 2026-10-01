extends RefCounted
## 图集只引用原PNG；按实际尺寸切片，不缩放改写源图。缓存SpriteFrames避免每个敌人重建。
static var cache: Dictionary={}
static func frames(kind: String) -> SpriteFrames:
	if kind.begins_with("ally_"): kind={"ally_lan":"player","ally_yin":"player_yin","ally_suo":"player_suo","ally_mi":"player_mi"}.get(kind,kind)
	var hero:=kind in ["player","player_yin","player_suo","player_mi"]
	var id: String={"player":"lan","player_yin":"yin","player_suo":"suo","player_mi":"mi"}.get(kind,kind)
	var path:="res://assets/generated/v0.8/"+("actors/" if hero else "enemies/")+id+"-actions.png"
	if cache.has(path): return cache[path]
	if not ResourceLoader.exists(path): return null
	var texture: Texture2D=load(path)
	var rows:=8 if hero else 6;var cell:=Vector2(float(texture.get_width())/6,float(texture.get_height())/rows)
	var result:=SpriteFrames.new();result.remove_animation("default")
	var names: Array=["idle","walk","attack","hurt","dash","cast","death","interact"] if hero else ["idle","walk","attack","hurt","death","special"]
	var counts: Array=[4,6,4,2,4,4,6,4] if hero else [4,6,4,2,6,4]
	for row in range(rows):
		var name:=str(names[row]);result.add_animation(name)
		result.set_animation_speed(name,6 if name=="idle" else (10 if name=="walk" else 12))
		result.set_animation_loop(name,name in ["idle","walk"])
		for column in range(int(counts[row])):
			var atlas:=AtlasTexture.new();atlas.atlas=texture;atlas.region=Rect2(Vector2(column,row)*cell,cell)
			result.add_frame(name,atlas)
	cache[path]=result
	return result

static func boss_frames(id: String) -> SpriteFrames:
	var path:="res://assets/generated/v0.8/enemies/chapter-bosses.png"
	var key:=path+":"+id
	if cache.has(key): return cache[key]
	if not ResourceLoader.exists(path): return null
	var row: int=["gate","tower","list","oath","ash","loom","heart"].find(id)
	if row<0: return null
	var texture: Texture2D=load(path)
	var cell:=Vector2(float(texture.get_width())/12,float(texture.get_height())/7)
	var result:=SpriteFrames.new();result.remove_animation("default")
	var names: Array=["idle","walk","attack","hurt","death","special"]
	for pair in range(6):
		var name:=str(names[pair]);result.add_animation(name)
		result.set_animation_speed(name,4 if name=="death" else 7)
		result.set_animation_loop(name,name in ["idle","walk"])
		for offset in range(2):
			var atlas:=AtlasTexture.new();atlas.atlas=texture;atlas.region=Rect2(Vector2(pair*2+offset,row)*cell,cell)
			result.add_frame(name,atlas)
	cache[key]=result
	return result

## 两列七行：列=阶段2/3，行=七个章节身份；原图保留透明通道。
static func boss_form(id: String, stage: int) -> Texture2D:
	var row: int=["gate","tower","list","oath","ash","loom","heart"].find(id)
	var path:="res://assets/generated/v0.9/boss-transformations.png"
	if stage<2 or stage>3 or row<0 or not ResourceLoader.exists(path): return null
	var key:=path+":"+id+":"+str(stage)
	if cache.has(key): return cache[key]
	var source: Texture2D=load(path)
	var cell:=Vector2(source.get_width()/2.0,source.get_height()/7.0)
	var tile:=AtlasTexture.new();tile.atlas=source;tile.region=Rect2(Vector2(stage-2,row)*cell,cell)
	cache[key]=tile;return tile
