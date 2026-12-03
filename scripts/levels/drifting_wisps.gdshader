shader_type canvas_item;
render_mode unshaded;

uniform vec4 mist_color : source_color = vec4(0.77, 0.81, 0.77, 0.15);
uniform float drift_time = 0.0;
uniform vec2 world_span = vec2(8500.0, 190.0);
uniform float speed = 6.0;
uniform float density = 0.0;
uniform float offset_seed = 0.0;

float hash(float key) {
	return fract(sin(key * 127.1 + offset_seed) * 43758.5453);
}

void fragment() {
	vec2 point = UV * world_span;
	float lane = (point.x - drift_time * speed) / 640.0;
	float first = floor(lane);
	float mask = 0.0;
	for (int i = -1; i <= 1; i++) {
		float key = first + float(i);
		float seed = hash(key);
		float x = (key + 0.24 + seed * 0.55) * 640.0;
		float height = 0.23 + hash(key + 13.0) * 0.48 + sin(drift_time * 0.08 + seed * 6.0) * 0.05;
		float dx = (point.x - drift_time * speed - x) / mix(74.0, 225.0, hash(key + 7.0));
		float dy = (UV.y - height + sin(dx * 3.2 + seed * 4.0) * 0.034) / mix(0.15, 0.31, seed);
		float fringe = sin(dx * 12.0) * sin(dy * 11.0 + key) * 0.09;
		float body = 1.0 - smoothstep(0.08 + density, 1.0, length(vec2(dx, dy)) + fringe);
		mask = max(mask, body * mix(0.48, 1.0, seed));
	}
	float fade = smoothstep(0.0, 0.14, UV.y) * (1.0 - smoothstep(0.86, 1.0, UV.y));
	COLOR = vec4(mist_color.rgb, mist_color.a * fade * mask);
}
