shader_type canvas_item;
render_mode unshaded;
uniform vec2 light_position = vec2(640.0, 400.0);
uniform float vision_radius = 240.0;
uniform int flare_count = 0;
uniform vec3 flare_lights[8];
void fragment() {
	vec2 p = UV * vec2(1280.0, 800.0);
	float arena = step(48.0, p.x) * step(p.x, 1232.0) * step(126.0, p.y) * step(p.y, 730.0);
	float darkness = smoothstep(vision_radius * 0.70, vision_radius, distance(p, light_position));
	for (int i = 0; i < 8; i++) {
		if (i >= flare_count) { break; }
		vec3 light = flare_lights[i];
		float local_darkness = smoothstep(light.z * 0.70, light.z, distance(p, light.xy));
		darkness = min(darkness, local_darkness);
	}
	COLOR = vec4(0.015, 0.025, 0.04, darkness * 0.98 * arena);
}
