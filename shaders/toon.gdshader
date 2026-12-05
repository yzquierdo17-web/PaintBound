shader_type spatial;

// Fade out anything standing between the camera and the hero (walls, trees, roofs).
global uniform vec3 player_pos;

bool occluding(vec3 wp, mat4 inv_view, vec2 frag) {
	vec3 cam = inv_view[3].xyz;
	vec3 target = player_pos + vec3(0.0, 0.9, 0.0);
	vec3 to_p = target - cam;
	float L = length(to_p);
	vec3 dir = to_p / L;
	float t = dot(wp - cam, dir);
	if (t <= 0.0 || t > L - 1.1 || wp.y < player_pos.y + 0.35) {
		return false;
	}
	float d = length(wp - (cam + dir * t));
	float fade = 1.0 - smoothstep(1.4, 2.2, d);
	float n = fract(sin(dot(floor(frag), vec2(12.9898, 78.233))) * 43758.5453);
	return n < fade * 0.85;
}

// Anime-style cel shading: hard light/shadow band, cool ambient shadows, rim light.

uniform vec4 albedo : source_color = vec4(1.0);
uniform float emission_strength = 0.0;
uniform float rim_strength = 0.45;
uniform float band_softness = 0.04;
uniform bool use_vertex_color = false;

void fragment() {
	vec3 wpos = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 wnrm = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	// walkable ground on raised terraces (y = multiple of 1.5m) never fades out
	bool ground = wnrm.y > 0.9 && abs(fract(wpos.y / 1.5 + 0.5) - 0.5) * 1.5 < 0.08;
	if (!ground && occluding(wpos, INV_VIEW_MATRIX, FRAGCOORD.xy)) {
		discard;
	}
	vec3 base = albedo.rgb;
	if (use_vertex_color) {
		base *= COLOR.rgb;
	}
	ALBEDO = base;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	EMISSION = base * emission_strength;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float lit = smoothstep(0.0, band_softness, ndl) * ATTENUATION;
	vec3 lc = LIGHT_COLOR / PI;
	DIFFUSE_LIGHT += lc * lit;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	SPECULAR_LIGHT += lc * smoothstep(0.35, 0.45, rim) * rim_strength * lit;
}
