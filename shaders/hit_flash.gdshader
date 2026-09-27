shader_type canvas_item;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
void fragment() {
 vec4 sampled = texture(TEXTURE, UV) * COLOR;
 COLOR = vec4(mix(sampled.rgb, vec3(1.0), flash), sampled.a);
}
