extends SceneTree
const Isolate = preload("res://tests/isolate_guard.gd")
const GemField = preload("res://scripts/systems/experience_gems.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	if not Isolate.require_sandbox("gems"):
		return
	call_deferred("run")

func check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(detail)

func run() -> void:
	var gems: Array[Dictionary] = []
	for i in range(GemField.MAX_GEMS):
		GemField.deposit(gems, Vector2(i * 30.0, 0), i + 1)
	var expected := GemField.MAX_GEMS * (GemField.MAX_GEMS + 1) / 2
	GemField.deposit(gems, Vector2(3001, 0), 13)
	check(gems.size() == GemField.MAX_GEMS, "地面结晶不得超过上限")
	check(int(gems[100].value) == 114, "溢出经验应并入最近的结晶")
	var sum := 0
	for gem in gems:
		sum += int(gem.value)
	check(sum == expected + 13, "溢出合并后总经验守恒")
	var picked: Dictionary = GemField.collect(gems, Vector2(3000, 0), 40, 0.1)
	check(int(picked.count) >= 1 and int(picked.xp) >= 114, "磁吸后拾取保留合并经验")
	var remaining := 0
	for gem in gems:
		remaining += int(gem.value)
	check(remaining + int(picked.xp) == expected + 13, "拾取前后经验守恒")
	var empty: Array[Dictionary] = []
	check(int(GemField.collect(empty, Vector2.ZERO, 100, 0.016).count) == 0, "空列表安全")
	print(("PASS" if failures == 0 else "FAIL") + ": %d gem checks" % checks)
	quit(0 if failures == 0 else 1)
