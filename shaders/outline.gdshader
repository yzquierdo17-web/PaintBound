shader_type spatial;
// Inverted-hull ink outline, used as next_pass of the toon material.
render_mode unshaded, cull_front;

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


uniform vec4 outline_color : source_color = vec4(0.09, 0.05, 0.13, 1.0);
uniform float width = 0.022;
uniform bool box_mode = false;

void vertex() {
	if (box_mode) {
		// push box corners straight out so the hull has no gaps at the edges
		VERTEX += sign(VERTEX) * width;
	} else {
		VERTEX += NORMAL * width;
	}
}

void fragment() {
	if (occluding((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, INV_VIEW_MATRIX, FRAGCOORD.xy)) {
		discard;
	}
	ALBEDO = outline_color.rgb;
}
