extends RefCounted
## 按键文案的唯一来源（v0.6.0）：**所有**给玩家看的按键提示都从这里取，不写死字面量。
##
## 为什么必须这样：按键写死在文案里，一旦 InputMap 改了键，说明书就成了假话，
## 而"照着说明按却没反应"是玩家最难自己排查的一类问题。
## 这里把"哪个动作"和"显示成什么"分开：
##   - 动作 id 写在 data/tutorial.json（数据）；
##   - 键位文本在运行时从 InputMap 读出来（真值）。
## 于是**数据不可能和 InputMap 不一致**——不一致时要么读不到（validate 会报），
## 要么显示的本来就是真实键位。
##
## 特殊键用中文名（空格的 "Space" 与方向键的箭头符号在中文界面里更易读）；
## 其余交给 OS.get_keycode_string()，避免自己维护一张会过期的键名表。

## 特殊键的中文显示名。只列"英文名对中文玩家不友好"的那些。
const SPECIAL := {
	KEY_SPACE: "空格",
	KEY_ESCAPE: "Esc",
	KEY_TAB: "Tab",
	KEY_ENTER: "回车",
	KEY_LEFT: "←",
	KEY_RIGHT: "→",
	KEY_UP: "↑",
	KEY_DOWN: "↓",
}

## 单个动作的键位文本，例如 "W / ←"；动作不存在时返回空串。
static func label_for(action: String, separator: String = " / ") -> String:
	if not InputMap.has_action(action):
		return ""
	var parts: Array[String] = []
	for event in InputMap.action_get_events(action):
		var text := event_text(event)
		if text != "" and not text in parts:
			parts.append(text)
	return separator.join(parts)

static func event_text(event: InputEvent) -> String:
	if event is InputEventKey:
		var code: int = (event as InputEventKey).physical_keycode
		if code == 0:
			code = (event as InputEventKey).keycode
		if SPECIAL.has(code):
			return str(SPECIAL[code])
		var text := OS.get_keycode_string(code)
		return text.trim_prefix("Key ").to_upper() if text.begins_with("Key ") else text
	if event is InputEventMouseButton:
		match (event as InputEventMouseButton).button_index:
			MOUSE_BUTTON_LEFT: return "鼠标左键"
			MOUSE_BUTTON_RIGHT: return "鼠标右键"
			MOUSE_BUTTON_MIDDLE: return "鼠标中键"
	if event is InputEventJoypadButton: return "手柄键%d"%event.button_index
	if event is InputEventJoypadMotion: return "手柄轴%d%s"%[event.axis,"+" if event.axis_value>0 else "−"]
	return ""

## 把 data/tutorial.json 里的 [{action, label, note}] 补全成可显示的 [{keys, label, note}]。
## 动作在 InputMap 里不存在时，keys 留空并**保留那一行**（由 validate 报错），
## 而不是静默丢掉——丢掉会让"少了一行按键"几乎不可能被发现。
static func entries(rows: Array) -> Array:
	var result: Array = []
	for row in rows:
		if not row is Dictionary:
			continue
		var action := str(row.get("action", ""))
		result.append({
			"keys": label_for(action),
			"action": action,
			"label": str(row.get("label", action)),
			"note": str(row.get("note", "")),
		})
	return result

## HUD 底部的一行速查：只取最常用的动作，太长会挤掉别的信息。
static func hint_line(rows: Array) -> String:
	var parts: Array[String] = []
	for row in rows:
		if not row is Dictionary:
			continue
		var keys := label_for(str(row.get("action", "")))
		if keys == "":
			continue
		parts.append("%s %s" % [keys, str(row.get("label", ""))])
	return "  ".join(parts)

## 自检：声明的动作必须真的存在于 InputMap，且必须真的绑了键。
## 返回问题列表（空 = 通过）。tests/tutorial.gd 与启动自检共用。
static func validate(rows: Array, where: String = "") -> Array[String]:
	var issues: Array[String] = []
	var prefix := (where + "：") if where != "" else ""
	for row in rows:
		if not row is Dictionary:
			issues.append(prefix + "按键条目不是字典")
			continue
		var action := str(row.get("action", ""))
		if action == "":
			issues.append(prefix + "按键条目缺少 action（不允许写死键位文本）")
			continue
		if not InputMap.has_action(action):
			issues.append(prefix + "InputMap 里没有动作 %s" % action)
			continue
		if label_for(action) == "":
			issues.append(prefix + "动作 %s 没有绑定任何按键" % action)
	return issues
