extends RefCounted
## 角色状态表与升级增量预览（v0.4.0 C32）。
##
## 为什么独立成文件：main.gd 只做流程编排，数值展示属于界面层。
## 升级项在 data/upgrades.json 里声明结构化 `effects`，这里据此计算
## “当前值 → 之后的值（+增量）”，玩家在按下选择之前就能看到确切数字。

## 键位文本的唯一来源（运行时读 InputMap），见 keymap_text.gd。
const Keymap = preload("res://scripts/systems/keymap_text.gd")

## 字段 → 中文标签（Tab 面板按这个顺序显示）。
const FIELD_LABELS := [
	["damage", "弹丸伤害"], ["interval", "攻击间隔"], ["rate", "每秒攻击"], ["shots", "弹丸数量"],
	["crit_chance", "暴击率"], ["pierce", "穿透"], ["armor", "护甲"], ["speed", "移动速度"],
	["magnet", "吸取范围"], ["aura", "火环等级"], ["dash_interval", "冲刺冷却"], ["skill_interval", "技能冷却"],
]

static func field_value(world: Node, key: String) -> float:
	var p = world.player
	match key:
		"rate": return 1.0 / maxf(0.01, p.interval)
		_: return float(p.get(key))

static func format_value(key: String, value: float) -> String:
	match key:
		"interval", "dash_interval", "skill_interval": return "%.2f 秒" % value
		"rate": return "%.2f 次/秒" % value
		"crit_chance": return "%d%%" % roundi(value * 100.0)
		"speed": return "%.0f" % value
		_: return "%.1f" % value if absf(value - roundf(value)) > 0.01 else "%.0f" % value

## 升级预览：把 effects 应用到一组临时数值上，返回每一行的“当前 → 之后（+增量）”。
static func upgrade_preview(world: Node, offer: Dictionary) -> String:
	var effects: Dictionary = offer.get("effects", {})
	if effects.is_empty():
		var id: String=str(offer.get("id",""))
		if id in ["wave","return","split"]:
			return "%s：%s → 已解锁｜%s"%[str(offer.get("name",id)),"已解锁" if id in world.player.unlocked_patterns else "未解锁",str(offer.get("description",""))]
		return str(offer.get("description", ""))
	var p = world.player
	var lines: Array[String] = []
	for key in effects:
		var delta := float(effects[key])
		match key:
			"damage":
				lines.append("伤害 %s → %s（+%.0f）" % [_num(p.damage), _num(p.damage + delta), delta])
			"interval_mult":
				var new_interval: float = maxf(0.15, p.interval * delta)
				lines.append("攻击间隔 %s → %s（%+.2f 秒）" % [_sec(p.interval), _sec(new_interval), new_interval - p.interval])
			"speed":
				var new_speed: float = minf(340.0, p.speed + delta)
				lines.append("移速 %s → %s（+%.0f）" % [_num(p.speed), _num(new_speed), new_speed - p.speed])
			"shots":
				var new_shots: int = mini(5, p.shots + int(delta))
				lines.append("弹丸 %d → %d（+%d）" % [p.shots, new_shots, new_shots - p.shots])
			"magnet":
				var new_magnet: float = minf(300.0, p.magnet + delta)
				lines.append("吸取 %s → %s（+%.0f）" % [_num(p.magnet), _num(new_magnet), new_magnet - p.magnet])
			"max_hp":
				lines.append("生命上限 %s → %s（+%.0f），并回复 %.0f" % [_num(p.max_hp), _num(p.max_hp + delta), delta, float(effects.get("heal", 0.0))])
			"aura":
				var new_aura: int = mini(5, p.aura + int(delta))
				lines.append("火环 %d → %d（+%d）" % [p.aura, new_aura, new_aura - p.aura])
			"skill_interval":
				var new_skill: float = maxf(4.0, p.skill_interval + delta)
				lines.append("技能冷却 %s → %s（%.1f 秒）" % [_sec(p.skill_interval), _sec(new_skill), new_skill - p.skill_interval])
			"crit":
				var new_crit: float = minf(0.6, p.crit_chance + delta)
				lines.append("暴击 %s → %s（+%d%%）" % [_pct(p.crit_chance), _pct(new_crit), roundi((new_crit - p.crit_chance) * 100.0)])
			"pierce":
				var new_pierce: int = mini(4, p.pierce + int(delta))
				lines.append("穿透 %d → %d（+%d）" % [p.pierce, new_pierce, new_pierce - p.pierce])
			"armor":
				var new_armor: float = minf(8.0, p.armor + delta)
				lines.append("护甲 %s → %s（+%.0f）" % [_num(p.armor), _num(new_armor), new_armor - p.armor])
			"dash_interval":
				var new_dash: float = maxf(1.0, p.dash_interval + delta)
				lines.append("冲刺冷却 %s → %s（%.1f 秒）" % [_sec(p.dash_interval), _sec(new_dash), new_dash - p.dash_interval])
			"bounces":
				lines.append("反弹次数 %d → %d（+%d）" % [p.bounces, mini(2, p.bounces + int(delta)), mini(2, p.bounces + int(delta)) - p.bounces])
			"resource_max":
				lines.append("%s上限 %d → %d（+%d）" % [world.kit.resource_name, roundi(world.kit.resource_max), roundi(world.kit.resource_max + delta), int(delta)])
			"kit_decay":
				lines.append("脱战衰减 %.1f → %.1f／秒" % [float(world.kit.params.get("decay", 4.0)), maxf(1.0, float(world.kit.params.get("decay", 4.0)) + delta)])
			"kit_interval", "gain_interval":
				lines.append("%s积攒间隔 %.1f → %.1f 秒" % [world.kit.resource_name, float(world.kit.params.get("gain_interval", 2.5)), maxf(0.8, float(world.kit.params.get("gain_interval", 2.5)) + delta)])
			"long_range":
				lines.append("远距判定 %.0f → %.0f" % [float(world.kit.params.get("long_range", 320.0)), maxf(120.0, float(world.kit.params.get("long_range", 320.0)) + delta)])
			"mark_bonus":
				lines.append("标印增伤 %d%% → %d%%" % [roundi(float(world.kit.params.get("mark_bonus", 1.15)) * 100.0 - 100.0), roundi((float(world.kit.params.get("mark_bonus", 1.15)) + delta) * 100.0 - 100.0)])
			"skill_power":
				lines.append("技能强度 %d%% → %d%%（余温系数）"%[roundi(p.skill_power*100),roundi((p.skill_power+delta)*100)])
			"shield_per_vow":
				lines.append("每2灯愿额外护盾 %d → %d 层"%[p.shield_per_vow,int(delta)])
			_:
				lines.append(str(key) + " %+.2f" % delta)
	return "｜".join(lines)

## Tab 面板正文：完整角色状态（含资源循环、道具、遗物、场地与统计）。
static func sheet_text(world: Node) -> String:
	var p = world.player
	var profile: Dictionary = world.data.characters[world.selected_character]
	var lines: Array[String] = []
	lines.append("%s · %s · Lv.%d" % [str(profile.name), str(profile.role), p.level])
	lines.append("生命 %d/%d　经验 %d/%d　灰币 %d" % [ceili(p.hp), roundi(p.max_hp), p.xp, p.xp_needed(), world.inventory.gold])
	lines.append("")
	lines.append("— 战斗数值（Tab 打开，Tab 关闭）")
	for entry in FIELD_LABELS:
		lines.append("　%s：%s" % [str(entry[1]), format_value(str(entry[0]), field_value(world, str(entry[0])))])
	if world.depth_enabled:
		lines.append("　每秒理论伤害：%.1f（%s，含武器倍率；近战不乘弹数，未计暴击、反应与穿透）"%[_dps(world),str(world.weapons.current().name)])
	else: lines.append("　每秒理论伤害：%.1f（攻击 %s × 弹丸 %d，未计暴击与穿透）" % [_dps(world), _num(p.damage), p.shots])
	lines.append("　受伤减速：%s（剩余 %.1fs，减速 %d%%）" % ["生效中" if p.slow_time > 0.0 else "无", p.slow_time, roundi((1.0 - p.slow_factor) * 100.0)])
	lines.append("")
	lines.append("— 角色循环：%s" % world.kit.resource_name)
	lines.append("　%s %d/%d　%s" % [world.kit.resource_name, roundi(world.kit.value), roundi(world.kit.resource_max), str(profile.get("passive", ""))])
	lines.append("　技能：%s（%s，冷却 %s）" % [str(profile.get("skill_note", "")), "就绪" if p.skill_cd <= 0.0 else "%.1fs" % p.skill_cd, _sec(p.skill_interval)])
	lines.append("")
	lines.append("— 道具（Z / X）")
	if world.items.slots.is_empty():
		lines.append("　（本局还没有主动道具）")
	for i in range(world.items.slots.size()):
		var id: String = world.items.slots[i]
		var entry: Dictionary = world.items.definition(id)
		var left: float = world.items.cooldown_left(id)
		lines.append("　%s %s：%s（%s）" % [Keymap.label_for(world.items.action_for_slot(i)), str(entry.get("name", id)), str(entry.get("detail", "")), "就绪" if left <= 0.0 else "%.1f 秒" % left])
	for entry in world.items.purchasable():
		lines.append("　未拥有：%s（行商 %d 灰币）" % [str(entry.get("name", "")), int(entry.get("price", 0))])
	lines.append("")
	lines.append("— 场地与章节")
	lines.append("　地图：%s（%s）" % [world.map_theme.name if world.map_theme.active() else "灰石广场", world.map_theme.status_text() if world.map_theme.status_text() != "" else "标准战场"])
	lines.append("　章节目标：%s" % world.director.objective_text())
	if world.director.act_text() != "":
		lines.append("　当前幕：%s" % world.director.act_text())
	if world.director.act_brief_text() != "":
		lines.append("　幕内说明：%s" % world.director.act_brief_text())
	if world.kit.act_note != "":
		lines.append("　角色增益：%s" % world.kit.act_note)
	lines.append("　本章变化：%s" % (world.objective_note() if world.objective_note() != "" else "无"))
	# 本幕的角色资源增益（数据里 act.kit.note，例如"余温上限提高：火环能覆盖更大的缺口"）。
	# 它原先拼在 HUD 的实时说明行上；那一行只有 520px，实测拼进去 621px，
	# 多出的部分被省略号静默截断成半句（2026-09-29 实机截图）。
	# 规则细节属于"可查阅"，落在这里；HUD 只留"现在要做什么"。
	var act_note: String = world.kit.act_note_text()
	if act_note != "":
		lines.append("　本幕资源：%s" % act_note)
	if world.director.is_chronicle():
		lines.append("　因果账本 %d 条旗标 · 本机回响 %d 条" % [world.story.ledger().size(), world.archive.echo_count()])
	lines.append("")
	lines.append("— 遗物与补给")
	if world.depth_enabled:
		lines.append("　交织遗物装备%d/4，备用%d："%[world.weapons.relics.size(),world.weapons.relic_pack.size()])
		for id in world.weapons.relics: lines.append("　"+str(world.weapons.relic_catalog[id].name)+"："+str(world.weapons.relic_catalog[id].description))
	else: lines.append("　旧模式遗物%d/6"%world.inventory.relics.size())
	for item in world.data.relics:
		if str(item.id) in world.inventory.relics:
			lines.append("　%s：%s" % [str(item.name), str(item.description)])
	lines.append("　补给：%s 回复药 ×%d　%s 护盾符 ×%d　%s 爆燃瓶 ×%d" % [
		Keymap.label_for("heal"), world.inventory.supplies.heal,
		Keymap.label_for("barrier"), world.inventory.supplies.barrier,
		Keymap.label_for("bomb"), world.inventory.supplies.bomb])
	lines.append("")
	lines.append("— 本局统计")
	lines.append("　战斗 %d 秒 · 击败 %d · 难度 %s · 模式 %s" % [world.elapsed, world.kills, str(world.director.MODES[world.director.difficulty].name), world.mode_name()])
	return "\n".join(lines)

static func _dps(world: Node) -> float:
	var p = world.player
	if world.depth_enabled:
		var weapon: Dictionary=world.weapons.current()
		return p.damage*float(weapon.power)*(p.shots if weapon.kind=="ranged" else 1)/maxf(.01,world.weapons.interval(world))
	return p.damage * p.shots * (1.0 / maxf(0.01, p.interval))

static func _num(value: float) -> String:
	return "%.0f" % value if absf(value - roundf(value)) < 0.05 else "%.1f" % value

static func _sec(value: float) -> String:
	return "%.2f 秒" % value

static func _pct(value: float) -> String:
	return "%d%%" % roundi(value * 100.0)
