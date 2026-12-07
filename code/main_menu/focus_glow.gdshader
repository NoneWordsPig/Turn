shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec2 p = floor(UV * vec2(130.0, 26.0)) / vec2(130.0, 26.0);
	float breath = 0.90 + 0.10 * sin(TIME * 2.6);
	vec2 offset = (p - vec2(0.24, 0.51)) * vec2(3.2, 3.3);
	float haze = exp(-dot(offset, offset));
	float diamond = abs(p.x - 0.064) * 7.0 + abs(p.y - 0.50);
	float core = 1.0 - smoothstep(0.075, 0.115, diamond);
	float halo = exp(-diamond * 8.5);
	float edge = smoothstep(0.0, 0.065, p.x) * (1.0 - smoothstep(0.79, 1.0, p.x));
	COLOR = vec4(mix(vec3(0.93, 0.59, 0.21), vec3(1.0, 0.97, 0.69), core + halo * 0.3),
		clamp((0.35 * haze * edge + 0.55 * halo + core) * breath, 0.0, 1.0));
}
