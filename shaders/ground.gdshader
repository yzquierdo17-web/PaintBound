shader_type spatial;
// Painted ground. Outdoors, a per-cell map (R = dirt path, G = lush grass, B = near water)
// is sampled with smooth filtering, so grass, worn paths and damp banks blend softly
// instead of sitting in a checkerboard. Noise adds patches, moss, pebbles, ripples
// or sparkle depending on the region. Indoors it adds stone grain, cracks, moss,
// marble veins, glowing lava cracks or frost to the tile colours.
//
// mode: 0 meadow, 1 desert, 2 snow, 10 stone keep, 11 ruins, 12 forge, 13 gallery,
//       14 ice temple, 15 crypt, 16 spire

uniform int mode = 0;
uniform sampler2D cellmap : filter_linear, repeat_disable;
uniform vec2 map_cells = vec2(64.0, 48.0);
uniform float cell_size = 2.0;
uniform vec3 grass_a : source_color = vec3(0.4, 0.66, 0.3);
uniform vec3 grass_b : source_color = vec3(0.3, 0.56, 0.25);
uniform vec3 dirt : source_color = vec3(0.72, 0.58, 0.4);
uniform float bumps = 0.0;

varying vec3 wpos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 3; i++) {
		v += a * noise(p);
		p *= 2.03;
		a *= 0.5;
	}
	return v;
}

// distance to the nearest random point in a grid (for pebbles and stones)
float cells(vec2 p, out float id) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float d = 9.0;
	id = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = vec2(hash(i + g), hash(i + g + 17.3));
			float dd = length(g + o - f);
			if (dd < d) {
				d = dd;
				id = hash(i + g + 5.1);
			}
		}
	}
	return d;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (bumps > 0.0 && NORMAL.y > 0.9) {
		// gentle visual undulation (dips only, so nothing floats) with matching normals
		float e = 0.35;
		vec2 p = wpos.xz * 0.35;
		float h = fbm(p);
		float hx = fbm(p + vec2(e * 0.35, 0.0));
		float hz = fbm(p + vec2(0.0, e * 0.35));
		VERTEX.y += (h - 1.0) * bumps;
		vec3 n = normalize(vec3((h - hx) * bumps / e * 3.0, 1.0, (h - hz) * bumps / e * 3.0));
		NORMAL = (VIEW_MATRIX * vec4(n, 0.0)).xyz;
	}
}

vec3 meadow(vec3 base, vec4 m, vec2 p) {
	float big = fbm(p * 0.09);
	float mid = fbm(p * 0.35 + 7.0);
	float fine = noise(p * 2.7);
	vec3 g = mix(grass_b, grass_a, smoothstep(0.3, 0.7, big));
	// sunny yellow-green and deep mossy patches
	g = mix(g, g * vec3(1.12, 1.08, 0.78), smoothstep(0.62, 0.78, mid) * 0.6);
	g = mix(g, g * vec3(0.78, 0.92, 0.82), smoothstep(0.32, 0.18, mid) * 0.5);
	// lush areas (tall grass, flower meadows) are richer
	g = mix(g, grass_b * vec3(0.92, 1.05, 0.9), m.g * 0.45);
	// blade flecks
	g *= 0.94 + fine * 0.12;
	// clover clumps
	float cid;
	float cd = cells(p * 1.3, cid);
	if (cid > 0.82 && cd < 0.22) {
		g *= vec3(0.82, 0.95, 0.85);
	}
	// bare earth showing through in a few spots
	float bare = smoothstep(0.74, 0.82, fbm(p * 0.22 + 31.0)) * (1.0 - m.g);
	g = mix(g, dirt * 0.92, bare * 0.55);
	// damp soil along water
	g = mix(g, g * vec3(0.75, 0.85, 0.8), m.b * 0.6);
	// worn dirt paths with a ragged, noisy edge
	float edge_n = (fbm(p * 0.9 + 3.0) - 0.5) * 0.5;
	float path = smoothstep(0.38, 0.58, m.r + edge_n);
	vec3 d = dirt * (0.9 + noise(p * 1.6) * 0.18);
	float pid;
	float pd = cells(p * 2.2, pid);
	d = mix(d, vec3(0.62, 0.6, 0.58) * (0.85 + pid * 0.3), step(pd, 0.16) * step(0.55, pid));
	vec3 col = mix(g, d, path);
	// a darker worn rim where grass meets path
	float rim = smoothstep(0.25, 0.42, m.r + edge_n) * (1.0 - path);
	col = mix(col, col * vec3(0.82, 0.8, 0.7), rim * 0.6);
	return col;
}

vec3 desert(vec3 base, vec4 m, vec2 p) {
	vec3 s = mix(grass_b, grass_a, smoothstep(0.3, 0.7, fbm(p * 0.08)));
	// wind ripples bending across the dunes
	float r = sin(dot(p, vec2(0.8, 0.45)) * 3.2 + fbm(p * 0.25) * 7.0);
	s *= 0.95 + smoothstep(0.55, 1.0, r) * 0.08 - smoothstep(-0.6, -1.0, r) * 0.05;
	s *= 0.96 + noise(p * 3.0) * 0.07;
	float sid;
	float sd = cells(p * 1.4, sid);
	s = mix(s, vec3(0.55, 0.45, 0.36), step(sd, 0.11) * step(0.8, sid));
	float path = smoothstep(0.38, 0.6, m.r + (fbm(p) - 0.5) * 0.45);
	return mix(s, dirt * (0.92 + noise(p * 2.0) * 0.12), path);
}

vec3 snow(vec3 base, vec4 m, vec2 p) {
	vec3 s = mix(grass_b, grass_a, smoothstep(0.3, 0.7, fbm(p * 0.1)));
	// soft blue drifts
	s = mix(s, s * vec3(0.8, 0.86, 1.0), smoothstep(0.45, 0.75, fbm(p * 0.3 + 4.0)) * 0.8);
	s *= 0.95 + noise(p * 2.5) * 0.06;
	float path = smoothstep(0.38, 0.6, m.r + (fbm(p) - 0.5) * 0.45);
	s = mix(s, dirt, path);
	return s;
}

vec3 stone(vec3 base, vec2 p, out float glow) {
	glow = 0.0;
	vec3 c = base;
	float grain = noise(p * 3.5) * 0.08 + noise(p * 9.0) * 0.05;
	c *= 0.93 + grain;
	// hairline cracks
	float cr = abs(noise(p * 1.3) - 0.5);
	float crack = smoothstep(0.012, 0.0, cr) * step(0.72, noise(p * 0.35 + 9.0));
	if (mode == 12) {
		// forge: cooled lava crust with faintly glowing seams
		c = mix(c, c * 0.7, smoothstep(0.4, 0.7, fbm(p * 0.6)));
		glow = crack * 1.0 + smoothstep(0.03, 0.0, cr) * 0.25 * step(0.6, noise(p * 0.25));
		c = mix(c, vec3(1.0, 0.45, 0.12), clamp(glow, 0.0, 1.0));
		return c;
	}
	if (mode != 13) {
		c = mix(c, c * 0.62, crack);
	}
	if (mode == 13) {
		// gallery: polished marble veins
		float vein = abs(sin(p.x * 0.9 + p.y * 0.4 + fbm(p * 0.7) * 6.0));
		c = mix(c * 1.06, c * 0.8, smoothstep(0.06, 0.0, vein) * 0.8);
	} else if (mode == 14) {
		// frost creeping over the temple tiles
		c = mix(c, vec3(0.85, 0.93, 1.0), smoothstep(0.55, 0.8, fbm(p * 0.5)) * 0.45);
	} else if (mode == 11) {
		// ruins: drifted sand in the low spots
		c = mix(c, vec3(0.86, 0.72, 0.5), smoothstep(0.55, 0.75, fbm(p * 0.35 + 2.0)) * 0.55);
	} else {
		// moss creeping in the damp corners
		float moss = smoothstep(0.6, 0.78, fbm(p * 0.45 + 13.0));
		c = mix(c, c * vec3(0.7, 1.0, 0.7), moss * (mode == 15 ? 0.7 : 0.4));
	}
	return c;
}

void fragment() {
	vec2 p = wpos.xz;
	vec3 col = COLOR.rgb;
	float glow = 0.0;
	bool outdoors = mode < 10;
	// only the top faces of open ground get the painted treatment
	if (outdoors && NORMAL.y > 0.0) {
		vec2 uv = (p / cell_size) / map_cells;
		vec4 m = texture(cellmap, uv);
		if (m.a > 0.5) {
			if (mode == 1) {
				col = desert(col, m, p);
			} else if (mode == 2) {
				col = snow(col, m, p);
			} else {
				col = meadow(col, m, p);
			}
		}
	} else if (!outdoors) {
		col = stone(col, p, glow);
	}
	ALBEDO = col;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	EMISSION = col * glow * 1.6;
	if (mode == 2) {
		// glittering snow
		float sp = hash(floor(p * 9.0));
		float tw = step(0.985, sp) * (0.5 + 0.5 * sin(TIME * 3.0 + sp * 60.0));
		EMISSION += vec3(1.0) * tw * 0.8;
	}
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float lit = smoothstep(0.0, 0.04, ndl) * ATTENUATION;
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * lit;
}
