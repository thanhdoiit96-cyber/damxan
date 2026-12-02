shader_type canvas_item;

uniform vec3 head_adjustment = vec3(0.0);

varying vec4 sprite_tint;

void vertex() {
	sprite_tint = COLOR;
}

void fragment() {
	vec2 sample_uv = UV;
	if (head_adjustment.z != 0.0) {
		vec2 from_neck = UV / TEXTURE_PIXEL_SIZE - head_adjustment.xy;
		float area = length(from_neck / vec2(21.0, 27.0));
		float weight = (1.0 - smoothstep(0.69, 1.0, area)) * (1.0 - smoothstep(-1.0, 2.0, from_neck.y));
		sample_uv -= from_neck * TEXTURE_PIXEL_SIZE * weight * head_adjustment.z;
	}
	vec4 pixel = texture(TEXTURE, sample_uv);
	vec3 ink = pixel.rgb;
	float red = max(ink.r, 0.001);
	float green = max(ink.g, 0.001);
	float shade = dot(ink, vec3(0.30, 0.59, 0.11));
	float spread = max(ink.r, max(ink.g, ink.b)) - min(ink.r, min(ink.g, ink.b));

	// Match dyed red without pulling warm skin, wood, or near-black outlines into the palette.
	float red_ink = smoothstep(0.055, 0.14, ink.r - ink.g);
	red_ink *= 1.0 - smoothstep(0.55, 0.66, ink.g / red);
	red_ink *= 1.0 - smoothstep(0.16, 0.23, (ink.g - ink.b) / red);
	red_ink *= 1.0 - smoothstep(0.62, 0.77, ink.b / red);
	red_ink *= smoothstep(0.14, 0.24, ink.r);

	float skin = smoothstep(0.29, 0.46, ink.r);
	skin *= smoothstep(0.53, 0.60, ink.g / red) * (1.0 - smoothstep(0.80, 0.94, ink.g / red));
	skin *= smoothstep(0.48, 0.60, ink.b / green) * (1.0 - smoothstep(0.83, 0.94, ink.b / green));
	skin *= smoothstep(0.075, 0.15, (ink.g - ink.b) / red);

	float indigo = smoothstep(1.015, 1.10, ink.b / max(red, green));
	indigo *= smoothstep(0.085, 0.14, shade) * (1.0 - smoothstep(0.26, 0.40, shade));

	float wood = smoothstep(0.065, 0.14, ink.r - ink.g);
	wood *= smoothstep(0.46, 0.53, ink.g / red) * (1.0 - smoothstep(0.66, 0.77, ink.g / red));
	wood *= 1.0 - smoothstep(0.49, 0.64, ink.b / green);
	wood *= smoothstep(0.10, 0.17, shade) * (1.0 - smoothstep(0.33, 0.44, shade));

	float steel = (1.0 - smoothstep(0.04, 0.14, spread)) * smoothstep(0.29, 0.44, shade);
	steel *= smoothstep(-0.055, -0.008, ink.b - ink.r);

	// Keep shadows and highlights within each material while narrowing variation between sheets.
	float dye_shade = 0.27 + (shade - 0.27) * 0.46;
	vec3 graded = mix(ink, (0.22 + (shade - 0.22) * 0.60) * vec3(1.49, 0.84, 0.54), wood * 0.70);
	graded = mix(graded, dye_shade * vec3(1.60, 0.75, 0.64), red_ink * 0.90);
	graded = mix(graded, (0.54 + (shade - 0.54) * 0.48) * vec3(1.41, 0.87, 0.58), skin * 0.94);
	graded = mix(graded, (0.16 + (shade - 0.16) * 0.58) * vec3(0.88, 1.01, 1.23), indigo * 0.85);
	graded = mix(graded, (0.52 + (shade - 0.52) * 0.62) * vec3(0.95, 1.00, 1.12), steel * 0.85);
	COLOR = vec4(graded, pixel.a) * sprite_tint;
}
