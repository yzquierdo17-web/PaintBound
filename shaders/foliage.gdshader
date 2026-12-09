shader_type spatial;
// Grass and flowers: cel shading plus a gentle wind sway (stronger at the tips).
render_mode cull_disabled;

uniform vec4 albedo : source_color = vec4(0.35, 0.72, 0.3, 1.0);
uniform float sway = 0.12;
uniform bool use_color = false;
uniform float root_shade = 0.0;   // darken blades toward the ground
varying float tip;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float k = clamp(VERTEX.y, 0.0, 1.0);
	tip = clamp(VERTEX.y / 0.6, 0.0, 1.0);
	float t = TIME * 1.8 + wp.x * 0.35 + wp.z * 0.25;
	VERTEX.x += sin(t) * sway * k;
	VERTEX.z += cos(t * 0.8) * sway * 0.6 * k;
}

void fragment() {
	vec3 base = albedo.rgb;
	if (use_color) {
		base = COLOR.rgb;
	}
	ALBEDO = base * mix(1.0 - root_shade, 1.0 + root_shade * 0.25, tip);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float ndl = abs(dot(NORMAL, LIGHT));
	float lit = smoothstep(0.0, 0.1, ndl) * ATTENUATION;
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * (0.35 + 0.65 * lit);
}
