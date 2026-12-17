extends RefCounted
## 遗物候选的纯展示文本。放置结果由武器系统判断；不获取遗物、不改变生成或装备。
const DESTINATIONS := {
	&"equipped": "直接装备，立即生效",
	&"packed": "放进行囊，换上后才生效",
	&"duplicate": "已拥有，不能重复领取",
	&"full": "装备栏与行囊均无空位",
	&"unknown": "未找到遗物资料，无法领取",
}
const SET_NAMES := {"ice": "冰霜", "fire": "爆燃", "storm": "雷雨"}
const SET_THRESHOLD := 3


static func describe(world: Node, entry: Dictionary, status: StringName) -> String:
	var name := _text(entry.get("name", ""))
	if name.is_empty():
		name = "未知遗物"
	var description := _text(entry.get("description", ""))
	var heading := name if description.is_empty() else "%s · %s" % [name, description]
	var destination := str(DESTINATIONS.get(status, DESTINATIONS[&"unknown"]))
	if not is_instance_valid(world) or status not in [&"equipped", &"packed", &"duplicate", &"full"]:
		return "%s\n%s" % [heading, destination]
	var family := _text(entry.get("family", ""))
	var build := _set_preview(world.weapons.routes, family, status == &"equipped")
	var placement := destination if build.is_empty() else "%s  |  %s" % [destination, build]
	var result := "%s\n%s" % [heading, placement]
	# fire() 中蓄雷的标签赋值晚于第三声钟；hit() 的冻结独立执行。
	# 这不是互斥，也不是降低伤害；只有两件同时装备才会出现。
	if status == &"equipped":
		var id := _text(entry.get("id", ""))
		if (id == "third_frost" and world.weapons.owns("storm_charge")) or (id == "storm_charge" and world.weapons.owns("third_frost")):
			result += "\n同时装备：每第三击使用蓄雷的雷标签，命中仍能触发第三声钟的冻结。"
	return result


static func _set_preview(routes: Dictionary, family: String, adds_equipped: bool) -> String:
	if not SET_NAMES.has(family):
		return ""
	var name: String = SET_NAMES[family]
	var before := maxi(0, int(routes.get(family, 0)))
	if not adds_equipped:
		return "%s %d/%d（不变）" % [name, before, SET_THRESHOLD]
	var after := before + 1
	var progress := "%s %d/%d → %d/%d" % [name, before, SET_THRESHOLD, after, SET_THRESHOLD]
	return progress + "，激活三件效果" if before < SET_THRESHOLD and after >= SET_THRESHOLD else progress


static func _text(value: Variant) -> String:
	return value.strip_edges() if value is String else ""
