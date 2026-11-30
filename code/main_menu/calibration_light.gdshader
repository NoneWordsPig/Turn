shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec4 plate = texture(TEXTURE, UV);
	float gold = smoothstep(0.10, 0.36, plate.r - plate.b) * smoothstep(0.36, 0.76, plate.r);
	float scan = pow(max(0.0, cos(UV.y * 18.0 - TIME * 1.8)), 8.0);
	plate.rgb += gold * (0.04 + 0.14 * scan) * vec3(1.0, 0.78, 0.35);
	COLOR = plate;
}
