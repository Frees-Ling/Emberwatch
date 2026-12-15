extends RefCounted
## 统一运行预算，首次读取后缓存；碰撞结算不降频，只降低装饰特效。
static var data: Dictionary={}
static var loaded:=false
static func value(key: String, fallback: int) -> int:
	if not loaded:
		# 空表或无效文件也记为已读取；以默认值继续，不在布局热路径重读磁盘。
		loaded=true
		var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://data/runtime_budgets.json"))
		if parsed is Dictionary: data=parsed
	return maxi(1,int(data.get(key,fallback)))
