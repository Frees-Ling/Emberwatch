extends RefCounted
## 统一血量阶段阈值；具体招式与转阶段反馈由各首领控制器决定。
static func for_ratio(ratio: float) -> int:
	return 3 if ratio<=.33 else (2 if ratio<=.66 else 1)
