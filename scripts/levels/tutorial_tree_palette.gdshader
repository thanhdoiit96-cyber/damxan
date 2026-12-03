shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec3 original = COLOR.rgb;
	float canopy = 1.0 - smoothstep(0.48, 0.80, UV.y);
	float yellow_leaf = smoothstep(0.04, 0.20, original.g - original.b);
	yellow_leaf *= 1.0 - smoothstep(0.12, 0.27, original.r - original.g);
	float leaf = canopy * yellow_leaf;
	vec3 forest = vec3(original.g * 0.63, original.g * 0.96, original.g * 0.61);
	COLOR.rgb = mix(original, forest, leaf * 0.82);
}
