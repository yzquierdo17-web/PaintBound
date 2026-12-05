shader_type spatial;
// Inverted-hull ink outline, used as next_pass of the toon material.
render_mode unshaded, cull_front;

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
	ALBEDO = outline_color.rgb;
}
