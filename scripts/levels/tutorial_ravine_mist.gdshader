shader_type canvas_item;
render_mode unshaded;
uniform float veil_strength = 0.76;

void fragment() {
	vec2 world_band = UV * vec2(6800.0, 480.0);
	float drift = world_band.x - TIME * 9.0;
	float crest = 57.0 + 25.0 * sin(drift * 0.008) + 16.0 * sin(drift * 0.019);
	float depth = world_band.y - crest;
	float veil = smoothstep(-20.0, 155.0, depth);
	float wisps = max(0.0, sin(drift * 0.033 + world_band.y * 0.085)) *
		smoothstep(-20.0, 28.0, depth) * (1.0 - smoothstep(36.0, 113.0, depth));
	float taper = smoothstep(0.0, 0.035, UV.x) * (1.0 - smoothstep(0.965, 1.0, UV.x));
	vec3 tint = mix(vec3(0.61, 0.72, 0.68), vec3(0.25, 0.42, 0.41), veil);
	COLOR = vec4(tint, (veil * veil_strength + wisps * 0.09) * taper);
}
