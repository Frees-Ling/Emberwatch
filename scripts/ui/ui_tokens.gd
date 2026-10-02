extends RefCounted
## 战斗界面唯一设计令牌；逻辑坐标1280×800，由项目stretch等比例缩放。
const SPACE := 8.0
const SLOT := 72.0
const ICON := 48.0
const RADIUS := 8
const PANEL_RADIUS := 16
const DANGER := Color("ef657b")
const FRIENDLY := Color("6cdcc8")
const REWARD := Color("dcb873")
const EMBER := Color("ef9c50")
const NEUTRAL := Color("adc2ca")
const SURFACE := Color(0.035, 0.065, 0.09, 0.62)
const FONT := preload("res://assets/fonts/NotoSansSC-VF.ttf")
static func frame(active: bool = false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = SURFACE
	style.border_color = REWARD if active else Color("425661")
	style.set_border_width_all(1)
	style.set_corner_radius_all(RADIUS)
	return style
