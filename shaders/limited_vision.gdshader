shader_type canvas_item;
render_mode unshaded;
uniform vec2 light_position = vec2(640.0, 400.0);
uniform float vision_radius = 240.0;
void fragment() {
	vec2 p = UV * vec2(1280.0, 800.0);
	float arena = step(48.0, p.x) * step(p.x, 1232.0) * step(126.0, p.y) * step(p.y, 730.0);
	float darkness = smoothstep(vision_radius * 0.70, vision_radius, distance(p, light_position));
	COLOR = vec4(0.015, 0.025, 0.04, darkness * 0.98 * arena);
}
