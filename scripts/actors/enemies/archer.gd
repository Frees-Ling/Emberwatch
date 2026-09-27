extends "res://scripts/actors/enemies/caster.gd"
## 复用远程站位与锁线蓄力，只替换弹型；扇形留出走位窗口。
func fire_volley(world: Node) -> void:
	for i in range(5):
		world.combat.enemy_shot(world, position, aim.rotated((i - 2) * 0.22), 185, contact_damage)
