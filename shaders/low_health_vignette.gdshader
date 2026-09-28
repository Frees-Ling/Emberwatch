shader_type canvas_item;
render_mode unshaded, blend_add;
// 低生命的边缘余烬：只加光不压暗，因此不会盖住预警线/圈与中文界面文字。
// 上下方向收窄，避免碰触顶部HUD与底部操作提示；中心区域保持完全透明。
uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float pulse : hint_range(0.0, 1.2) = 1.0;
uniform float inner : hint_range(0.1, 1.6) = 0.74;
uniform vec3 ember_color : source_color = vec3(0.46, 0.06, 0.08);
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	p.y *= 0.72;
	float edge = smoothstep(inner, 1.15, length(p));
	COLOR = vec4(ember_color, edge * intensity * pulse);
}
