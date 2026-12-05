shader_type spatial;
// Stylised water: gentle bobbing, scrolling bright bands.
render_mode cull_disabled, depth_draw_always;

uniform vec4 deep : source_color = vec4(0.15, 0.42, 0.8, 0.82);
uniform vec4 foam : source_color = vec4(0.85, 0.97, 1.0, 1.0);

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(TIME * 1.5 + wpos.x * 0.8 + wpos.z * 0.6) * 0.04;
}

void fragment() {
	float w = sin(wpos.x * 1.3 + TIME * 1.2) * sin(wpos.z * 1.1 - TIME * 0.9);
	float w2 = sin((wpos.x + wpos.z) * 2.1 - TIME * 1.7);
	float bands = smoothstep(0.72, 0.78, w) + smoothstep(0.92, 0.96, w2) * 0.5;
	ALBEDO = mix(deep.rgb, foam.rgb, clamp(bands, 0.0, 1.0) * 0.7);
	EMISSION = deep.rgb * 0.15;
	ALPHA = deep.a;
	ROUGHNESS = 0.15;
	SPECULAR = 0.7;
}
