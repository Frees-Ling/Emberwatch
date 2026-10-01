extends RefCounted
## 统一运行预算，首次读取后缓存；碰撞结算不降频，只降低装饰特效。
static var data: Dictionary={}
static func value(key: String, fallback: int) -> int:
	if data.is_empty():
		var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://data/runtime_budgets.json"))
		if parsed is Dictionary: data=parsed
	return maxi(1,int(data.get(key,fallback)))
