shader_type canvas_item;
render_mode unshaded;

varying vec4 sprite_tint;

void vertex() {
	sprite_tint = COLOR;
}

void fragment() {
	vec4 texel = texture(TEXTURE, UV);
	float brightness = dot(texel.rgb, vec3(0.28, 0.61, 0.11));
	float light = smoothstep(0.10, 0.78, brightness);
	float foliage = 1.0 - smoothstep(0.045, 0.135, texel.r - texel.g);
	foliage *= smoothstep(0.025, 0.085, texel.g - texel.b);
	vec3 bark = mix(vec3(0.16, 0.15, 0.15), vec3(0.53, 0.43, 0.32), light);
	vec3 leaves = mix(vec3(0.10, 0.21, 0.17), vec3(0.49, 0.59, 0.35), light);
	float alpha = smoothstep(0.18, 0.87, texel.a);
	COLOR = vec4(mix(bark, leaves, foliage), alpha) * sprite_tint;
}
