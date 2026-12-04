shader_type canvas_item;
render_mode unshaded;

uniform float flow_speed : hint_range(0.0, 3.0) = 0.85;
uniform float shimmer : hint_range(0.0, 0.22) = 0.095;
uniform float turbulence : hint_range(0.0, 0.012) = 0.0;
uniform vec2 mist_range = vec2(0.82, 1.04);
varying vec4 sprite_tint;

void vertex() {
	sprite_tint = COLOR;
}

float water_mask(vec4 texel) {
	float cool = smoothstep(0.025, 0.14, min(texel.g, texel.b) - texel.r);
	float light = smoothstep(0.18, 0.60, max(texel.g, texel.b));
	return cool * light * smoothstep(0.25, 0.90, texel.a);
}

void fragment() {
	float y = floor(UV.y * 420.0) / 420.0;
	float x = floor(UV.x * 620.0) / 620.0;
	vec4 base = texture(TEXTURE, UV);
	float phase = TIME * flow_speed;
	float flow = sin(y * 154.0 - phase * 11.0 + sin(x * 52.0) * 1.8);
	float water = water_mask(base);
	vec2 offset = vec2(sin(y * 120.0 - phase * 9.0 + x * 105.0) * 0.38, flow);
	vec4 shifted = texture(TEXTURE, UV + offset * turbulence * water);
	float displace = clamp(turbulence * 135.0, 0.0, 0.75) * water * water_mask(shifted);
	vec3 color = mix(base.rgb, shifted.rgb, displace) * sprite_tint.rgb;
	color *= 1.0 + flow * shimmer * water;
	float mist = smoothstep(mist_range.x, mist_range.y, UV.y);
	COLOR = vec4(mix(color, vec3(0.28, 0.40, 0.39), mist * 0.22), base.a * sprite_tint.a * (1.0 - mist));
}
