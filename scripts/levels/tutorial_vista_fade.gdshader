shader_type canvas_item;
render_mode unshaded;
uniform vec2 fog_range = vec2(0.42, 0.74);
uniform float side_fade = 0.0;

void fragment() {
	float fog = smoothstep(fog_range.x, fog_range.y, UV.y);
	COLOR.rgb = mix(COLOR.rgb, vec3(0.30, 0.41, 0.40), fog * 0.36);
	float sides = mix(1.0, smoothstep(0.0, 0.16, UV.x) * (1.0 - smoothstep(0.84, 1.0, UV.x)), side_fade);
	COLOR.a *= (1.0 - fog) * sides;
}
