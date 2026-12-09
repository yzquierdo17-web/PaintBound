class_name LevelBuilder
## Turns the ASCII grid into merged low-poly meshes (chunked so each chunk gets its
## own torch lights on the Mobile renderer) plus wall collision.

const CHUNK := 8
## Vertical offset applied by _quad (so per-cell geometry can be built at its terrain level).
static var _yoff := 0.0
static var _edges: Array = []   # cliff colliders: [center, size]


static func build(g: Game) -> void:
	var chunks := {}
	var gchunks := {}
	var bodies := {}
	var m := Models.world_mat()
	var water_st := SurfaceTool.new()
	water_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has_water := false
	var lava_st := SurfaceTool.new()
	lava_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has_lava := false
	_edges.clear()
	for z in g.h:
		for x in g.w:
			var c := Vector2i(x, z)
			var ck := Vector2i(x / CHUNK, z / CHUNK)
			if not chunks.has(ck):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				chunks[ck] = st
			var st: SurfaceTool = chunks[ck]
			if not gchunks.has(ck):
				var gs := SurfaceTool.new()
				gs.begin(Mesh.PRIMITIVE_TRIANGLES)
				gchunks[ck] = gs
			_gst = gchunks[ck]
			var ch := g.raw_at(c)
			_yoff = g.level_of(c) * Game.LEVEL_H
			if g.is_stair(c) and not Game.is_wallish(ch):
				_stairs(g, st, c)
				continue
			if not Game.is_wallish(ch):
				_cliffs(g, st, c)
			if Game.is_wallish(ch):
				if _near_open(g, c):
					_wall(g, st, c)
					if not bodies.has(ck):
						var b := StaticBody3D.new()
						b.collision_layer = 1
						b.collision_mask = 0
						g.add_child(b)
						bodies[ck] = b
					var cs := CollisionShape3D.new()
					var shape := BoxShape3D.new()
					shape.size = Vector3(Game.S, 4.0, Game.S)
					cs.shape = shape
					cs.position = g.cell_center(c) + Vector3(0, 1.5, 0)
					bodies[ck].add_child(cs)
			elif ch == "p":
				_pit(g, st, c, Game.PIT_DEPTH)
			elif ch == "~" or ch == "%":
				_pit(g, st, c, WATER_DEPTH)
				_water_quad(water_st, c)
				has_water = true
			elif ch == "-":
				_pit(g, st, c, WATER_DEPTH)
				_water_quad(lava_st, c, -0.35)
				has_lava = true
			elif ch == "S":
				_spring(st, c)
				_water_quad(water_st, c, 0.04)
				has_water = true
			else:
				_floor(g, st, c, ch)
	_yoff = 0.0
	if not _edges.is_empty():
		var eb := StaticBody3D.new()
		eb.collision_layer = 1
		eb.collision_mask = 0
		g.add_child(eb)
		for e in _edges:
			var cs := CollisionShape3D.new()
			var sh := BoxShape3D.new()
			sh.size = e[1]
			cs.shape = sh
			cs.position = e[0]
			eb.add_child(cs)
	var gm := ground_material(g)
	for ck in gchunks:
		var gmesh: ArrayMesh = gchunks[ck].commit()
		if gmesh.get_surface_count() == 0:
			continue
		var gmi := MeshInstance3D.new()
		gmi.mesh = gmesh
		gmi.material_override = gm
		g.add_child(gmi)
	for ck in chunks:
		var st: SurfaceTool = chunks[ck]
		var mesh := st.commit()
		if mesh.get_surface_count() == 0:
			continue
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = m
		g.add_child(mi)
	if has_lava:
		var lmi := MeshInstance3D.new()
		lmi.mesh = lava_st.commit()
		lmi.material_override = lava_material()
		lmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.add_child(lmi)
	if has_water:
		var wm := ShaderMaterial.new()
		wm.shader = preload("res://shaders/water.gdshader")
		if g.theme == "crypt":
			wm.set_shader_parameter("deep", Color(0.08, 0.32, 0.38, 0.85))
			wm.set_shader_parameter("foam", Color(0.5, 0.9, 0.85, 1.0))
		var wmi := MeshInstance3D.new()
		wmi.mesh = water_st.commit()
		wmi.material_override = wm
		wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.add_child(wmi)


const WATER_DEPTH := 1.2
static var _gst: SurfaceTool   # the painted-ground mesh for the current chunk

const GROUND_MODES := {"field": 0, "sand": 1, "snow": 2, "keep": 10, "ruins": 11, "forge": 12, "gallery": 13, "temple": 14, "crypt": 15, "spire": 16}


static func outdoor_theme(t: String) -> bool:
	return t == "field" or t == "sand" or t == "snow"


## Material for the painted ground, with a little per-cell map of paths, lush grass
## and water banks so the shader can blend them smoothly.
static func ground_material(g: Game) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/ground.gdshader")
	m.set_shader_parameter("mode", GROUND_MODES.get(g.theme, 10))
	m.set_shader_parameter("map_cells", Vector2(g.w, g.h))
	m.set_shader_parameter("cell_size", Game.S)
	match g.theme:
		"field":
			m.set_shader_parameter("grass_a", Color(0.45, 0.7, 0.32))
			m.set_shader_parameter("grass_b", Color(0.31, 0.56, 0.26))
			m.set_shader_parameter("dirt", Color(0.74, 0.6, 0.42))
			m.set_shader_parameter("bumps", 0.07)
		"sand":
			m.set_shader_parameter("grass_a", Color(0.84, 0.7, 0.47))
			m.set_shader_parameter("grass_b", Color(0.76, 0.6, 0.4))
			m.set_shader_parameter("dirt", Color(0.66, 0.52, 0.36))
			m.set_shader_parameter("bumps", 0.08)
		"snow":
			m.set_shader_parameter("grass_a", Color(0.72, 0.76, 0.86))
			m.set_shader_parameter("grass_b", Color(0.58, 0.64, 0.78))
			m.set_shader_parameter("dirt", Color(0.66, 0.7, 0.8))
			m.set_shader_parameter("bumps", 0.08)
	if outdoor_theme(g.theme):
		var img := Image.create(g.w, g.h, false, Image.FORMAT_RGBA8)
		for z in g.h:
			for x in g.w:
				var c := Vector2i(x, z)
				var ch := g.raw_at(c)
				var path := 1.0 if ch == ":" else (0.7 if ch == ";" or ch == "_" else 0.0)
				var lush := 1.0 if ch == "\"" else (0.7 if ch == "*" else 0.0)
				var wet := 0.0
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nb := g.raw_at(c + d)
					if nb == "~" or nb == "%" or nb == "S":
						wet = 1.0
				var ground := 0.0 if Game.is_wallish(ch) else 1.0
				img.set_pixel(x, z, Color(path, lush, wet, ground))
		m.set_shader_parameter("cellmap", ImageTexture.create_from_image(img))
	return m
static var _lava_mat: ShaderMaterial


## Glowing, slowly churning lava.
static func lava_material() -> ShaderMaterial:
	if _lava_mat == null:
		var sh := Shader.new()
		sh.code = """shader_type spatial;
render_mode unshaded, cull_disabled;
void fragment() {
	vec3 w = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float n = sin(w.x * 1.7 + TIME * 1.3) * sin(w.z * 1.9 - TIME * 0.9) + sin((w.x + w.z) * 0.7 + TIME * 0.6) * 0.6;
	float crack = smoothstep(0.55, 0.95, n);
	vec3 deep = vec3(0.75, 0.16, 0.04);
	vec3 hot = vec3(1.0, 0.72, 0.2);
	ALBEDO = mix(deep, hot, crack * 0.9 + 0.1);
	EMISSION = ALBEDO * 1.4;
}
"""
		_lava_mat = ShaderMaterial.new()
		_lava_mat.shader = sh
	return _lava_mat


## Cliff faces where this cell drops down to a lower neighbour, with an invisible
## ledge collider (you can walk off a ledge, but not up it).
static func _cliffs(g: Game, st: SurfaceTool, c: Vector2i) -> void:
	var lv := g.level_of(c)
	if lv <= 0:
		return
	var x0 := c.x * Game.S
	var z0 := c.y * Game.S
	for d in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
		var n: Vector2i = c + d
		if Game.is_wallish(g.raw_at(n)):
			continue
		var nl := g.level_of(n)
		if g.is_stair(n):
			var si := g.stair_info(n)
			if n + si[0] == c or n - si[0] == c:
				continue
			nl = si[1]
		if nl >= lv:
			continue
		var drop := (lv - nl) * Game.LEVEL_H
		var bottom := -drop
		if g.is_pit(n):
			bottom -= Game.PIT_DEPTH if g.raw_at(n) == "p" else WATER_DEPTH
		var a: Vector3
		var b: Vector3
		if d == Vector2i(0, 1):
			a = Vector3(x0, 0, z0 + Game.S); b = Vector3(x0 + Game.S, 0, z0 + Game.S)
		elif d == Vector2i(0, -1):
			a = Vector3(x0 + Game.S, 0, z0); b = Vector3(x0, 0, z0)
		elif d == Vector2i(1, 0):
			a = Vector3(x0 + Game.S, 0, z0 + Game.S); b = Vector3(x0 + Game.S, 0, z0)
		else:
			a = Vector3(x0, 0, z0); b = Vector3(x0, 0, z0 + Game.S)
		var nv := Vector3(d.x, 0, d.y)
		var rock := Color(0.56, 0.46, 0.37) if g.theme == "field" else (Color(0.55, 0.6, 0.7) if g.theme == "snow" else (Color(0.7, 0.5, 0.32) if g.theme == "sand" else Color(0.36, 0.33, 0.42)))
		rock = rock.lightened((_hash(c + d) - 0.5) * 0.1)
		var y := bottom
		var band := 0
		while y < -0.18:
			var y2 := minf(y + 0.55, -0.18)
			_quad(st, a + Vector3(0, y, 0), b + Vector3(0, y, 0), b + Vector3(0, y2, 0), a + Vector3(0, y2, 0), nv, rock.darkened(0.08 * (band % 2)))
			y = y2
			band += 1
		var lip := Color(0.34, 0.6, 0.3) if g.theme == "field" else (Color(0.95, 0.97, 1.0) if g.theme == "snow" else (Color(0.92, 0.8, 0.55) if g.theme == "sand" else rock.lightened(0.15)))
		_quad(st, a + Vector3(0, -0.18, 0), b + Vector3(0, -0.18, 0), b, a, nv, lip)
		# ledge collider on the low side
		var mid := (a + b) * 0.5 + Vector3(0, _yoff, 0)
		var top := _yoff - 0.2
		var base := _yoff - drop - 1.0
		var size := Vector3(Game.S, top - base, 0.3) if d.y != 0 else Vector3(0.3, top - base, Game.S)
		_edges.append([Vector3(mid.x, (top + base) * 0.5, mid.z), size])


## A flight of four steps rising toward the stair's "up" direction.
static func _stairs(g: Game, st: SurfaceTool, c: Vector2i) -> void:
	var si := g.stair_info(c)
	var d: Vector2i = si[0]
	var lo: float = si[1] * Game.LEVEL_H
	var hi: float = si[2] * Game.LEVEL_H
	_yoff = 0.0
	var x0 := c.x * Game.S
	var z0 := c.y * Game.S
	var center := Vector3(x0 + 1.0, 0, z0 + 1.0)
	var up := Vector3(d.x, 0, d.y)
	var side := Vector3(-d.y, 0, d.x)
	var stone := Color(0.7, 0.66, 0.6) if g.theme == "field" or g.theme == "snow" else Color(0.48, 0.45, 0.52)
	var steps := 4
	for i in steps:
		var y: float = lerp(lo, hi, float(i + 1) / steps)
		var yb: float = lerp(lo, hi, float(i) / steps)
		var f0 := -1.0 + 2.0 * i / steps
		var f1 := -1.0 + 2.0 * (i + 1) / steps
		var col := stone.lightened(0.04 * (i % 2))
		var p0 := center + up * f0 - side
		var p1 := center + up * f0 + side
		var p2 := center + up * f1 + side
		var p3 := center + up * f1 - side
		_quad(st, p0 + Vector3(0, y, 0), p1 + Vector3(0, y, 0), p2 + Vector3(0, y, 0), p3 + Vector3(0, y, 0), Vector3.UP, col)
		_quad(st, p0 + Vector3(0, yb, 0), p1 + Vector3(0, yb, 0), p1 + Vector3(0, y, 0), p0 + Vector3(0, y, 0), -up, col.darkened(0.25))
		# side walls down to lower side neighbours
		for sgn in [-1, 1]:
			var sn: Vector2i = c + Vector2i(-d.y, d.x) * sgn
			var sl: float = g.level_of(sn) * Game.LEVEL_H
			if sl >= y - 0.01:
				continue
			var e0: Vector3 = center + up * f0 + side * sgn
			var e1: Vector3 = center + up * f1 + side * sgn
			_quad(st, e0 + Vector3(0, sl, 0), e1 + Vector3(0, sl, 0), e1 + Vector3(0, y, 0), e0 + Vector3(0, y, 0), side * sgn, stone.darkened(0.3))
	# railings: block walking off the sides onto lower ground
	for sgn in [-1, 1]:
		var sn: Vector2i = c + Vector2i(-d.y, d.x) * sgn
		var sl: float = g.level_of(sn) * Game.LEVEL_H
		if sl >= hi - 0.01:
			continue
		var mid: Vector3 = center + side * sgn
		var top := hi - 0.2
		var base := sl - 1.0
		var size := Vector3(0.3, top - base, Game.S) if d.y != 0 else Vector3(Game.S, top - base, 0.3)
		_edges.append([Vector3(mid.x, (top + base) * 0.5, mid.z), size])


static func _water_quad(st: SurfaceTool, c: Vector2i, y := -0.28) -> void:
	var x0 := c.x * Game.S
	var z0 := c.y * Game.S
	_quad(st, Vector3(x0, y, z0), Vector3(x0 + Game.S, y, z0), Vector3(x0 + Game.S, y, z0 + Game.S), Vector3(x0, y, z0 + Game.S), Vector3.UP, Color.WHITE)


static func _near_open(g: Game, c: Vector2i) -> bool:
	for dz in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			if not Game.is_wallish(g.raw_at(c + Vector2i(dx, dz))):
				return true
	return false


## Palette per level theme: [floor a, floor b, grout, wall side, wall base, wall top]
static func palette(theme: String) -> Array:
	match theme:
		"crypt":
			return [Color(0.27, 0.35, 0.37), Color(0.24, 0.31, 0.33), Color(0.18, 0.24, 0.26), Color(0.3, 0.42, 0.48), Color(0.17, 0.24, 0.3), Color(0.2, 0.28, 0.33)]
		"spire":
			return [Color(0.46, 0.45, 0.5), Color(0.41, 0.4, 0.46), Color(0.22, 0.21, 0.26), Color(0.4, 0.38, 0.48), Color(0.24, 0.22, 0.3), Color(0.3, 0.28, 0.36)]
		"sand":
			return [Color(0.8, 0.66, 0.44), Color(0.76, 0.62, 0.41), Color(0.76, 0.62, 0.41), Color(0.72, 0.52, 0.34), Color(0.52, 0.36, 0.24), Color(0.95, 0.85, 0.62)]
		"ruins":
			return [Color(0.64, 0.53, 0.37), Color(0.58, 0.48, 0.34), Color(0.45, 0.36, 0.28), Color(0.7, 0.56, 0.38), Color(0.42, 0.32, 0.22), Color(0.9, 0.78, 0.5)]
		"forge":
			return [Color(0.36, 0.3, 0.3), Color(0.32, 0.27, 0.27), Color(0.18, 0.13, 0.13), Color(0.4, 0.3, 0.28), Color(0.2, 0.14, 0.12), Color(0.42, 0.3, 0.26)]
		"gallery":
			return [Color(0.46, 0.41, 0.52), Color(0.4, 0.36, 0.47), Color(0.24, 0.22, 0.32), Color(0.55, 0.5, 0.66), Color(0.3, 0.26, 0.4), Color(0.95, 0.82, 0.45)]
		"snow":
			return [Color(0.8, 0.84, 0.9), Color(0.77, 0.81, 0.88), Color(0.77, 0.81, 0.88), Color(0.55, 0.6, 0.7), Color(0.4, 0.44, 0.54), Color(0.95, 0.97, 1.0)]
		"temple":
			return [Color(0.62, 0.74, 0.84), Color(0.56, 0.68, 0.8), Color(0.34, 0.42, 0.55), Color(0.52, 0.66, 0.82), Color(0.3, 0.38, 0.55), Color(0.78, 0.88, 0.97)]
		"field":
			return [Color(0.42, 0.68, 0.32), Color(0.39, 0.64, 0.3), Color(0.39, 0.64, 0.3), Color(0.58, 0.47, 0.36), Color(0.42, 0.33, 0.25), Color(0.38, 0.62, 0.3)]
	return [Color(0.5, 0.46, 0.41), Color(0.44, 0.4, 0.37), Color(0.3, 0.28, 0.27), Color(0.42, 0.38, 0.47), Color(0.3, 0.27, 0.34), Color(0.3, 0.27, 0.36)]


static func _hash(c: Vector2i) -> float:
	var n := (c.x * 73856093) ^ (c.y * 19349663)
	return float(abs(n) % 1000) / 1000.0


static func _floor(g: Game, st: SurfaceTool, c: Vector2i, ch: String) -> void:
	var x0 := c.x * Game.S
	var z0 := c.y * Game.S
	var pal := palette(g.theme)
	var checker := (c.x + c.y) % 2 == 0
	var v := (_hash(c) - 0.5) * 0.08
	if ch == ";":
		# cobblestones: four rounded-looking stones per cell
		_box_top(st, Vector3(x0, -0.02, z0), Vector3(x0 + Game.S, -0.02, z0 + Game.S), Color(0.27, 0.25, 0.27))
		for sx in 2:
			for sz in 2:
				var o := Vector3(x0 + sx + ((sz % 2) * 0.25), 0.0, z0 + sz)
				var cv := (_hash(c * 3 + Vector2i(sx, sz)) - 0.5) * 0.12
				_box_top(st, o + Vector3(0.06, 0, 0.06), o + Vector3(0.94 - (sz % 2) * 0.25, 0, 0.94), Color(0.52, 0.5, 0.49).lightened(cv))
		return
	if ch == ":" and outdoor_theme(g.theme):
		_ground_cell(Vector3(x0, 0.0, z0), Color(0.76, 0.63, 0.43).lightened(v))
		return
	if ch == ":":
		_box_top(st, Vector3(x0, 0.0, z0), Vector3(x0 + Game.S, 0.0, z0 + Game.S), Color(0.76, 0.63, 0.43).lightened(v))
		return
	if ch == "_":
		for i in 5:
			var pz := z0 + i * 0.4
			_box_top(st, Vector3(x0, 0.02, pz + 0.02), Vector3(x0 + Game.S, 0.02, pz + 0.38), Color(0.62, 0.43, 0.26).lightened(v + (i % 2) * 0.04))
		for side in [0.0, Game.S - 0.12]:
			_box_top(st, Vector3(x0, 0.4, z0 + side), Vector3(x0 + Game.S, 0.4, z0 + side + 0.12), Color(0.45, 0.3, 0.18))
		return
	if ch == "!":
		# glossy ice: pale blue sheet with a few bright streaks
		_box_top(st, Vector3(x0, 0.0, z0), Vector3(x0 + Game.S, 0.0, z0 + Game.S), Color(0.55, 0.74, 0.88).lightened(v))
		var k := _hash(c * 7)
		_box_top(st, Vector3(x0 + 0.3 + k, 0.01, z0 + 0.2), Vector3(x0 + 0.45 + k, 0.01, z0 + 1.6 - k * 0.5), Color(0.8, 0.9, 0.98))
		return
	if outdoor_theme(g.theme):
		_ground_cell(Vector3(x0, 0.0, z0), (pal[0] if checker else pal[1]).lightened(v))
		return
	# dungeon floors: a mix of big slabs, quartered tiles and offset bricks
	var base: Color = (pal[0] if checker else pal[1]).lightened(v)
	for d in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
		if Game.is_wallish(g.raw_at(c + d)):
			base = base.darkened(0.1)
	var i := 0.06
	_quad(_gst, Vector3(x0, -0.02, z0), Vector3(x0 + Game.S, -0.02, z0), Vector3(x0 + Game.S, -0.02, z0 + Game.S), Vector3(x0, -0.02, z0 + Game.S), Vector3.UP, pal[2])
	var kind := int(_hash(c * 11) * 3.0)
	if g.theme == "gallery":
		kind = 0
	match kind:
		1:
			for sx in 2:
				for sz in 2:
					var o := Vector3(x0 + sx * 1.0, 0.0, z0 + sz * 1.0)
					var tv := (_hash(c * 5 + Vector2i(sx, sz)) - 0.5) * 0.1
					_box_top(_gst, o + Vector3(0.05, 0, 0.05), o + Vector3(0.95, 0, 0.95), base.lightened(tv))
		2:
			var off := 0.5 if c.y % 2 == 0 else 0.0
			_box_top(_gst, Vector3(x0 + i, 0.0, z0 + i), Vector3(x0 + 0.5 + off - 0.03, 0.0, z0 + Game.S - i), base.lightened(0.04))
			_box_top(_gst, Vector3(x0 + 0.5 + off + 0.03, 0.0, z0 + i), Vector3(x0 + Game.S - i, 0.0, z0 + Game.S - i), base.darkened(0.03))
		_:
			_box_top(_gst, Vector3(x0 + i, 0.0, z0 + i), Vector3(x0 + Game.S - i, 0.0, z0 + Game.S - i), base)
	if g.theme == "gallery":
		# gold inlay lines between the marble slabs
		_box_top(_gst, Vector3(x0, 0.005, z0 + Game.S * 0.5 - 0.025), Vector3(x0 + Game.S, 0.005, z0 + Game.S * 0.5 + 0.025), Color(0.95, 0.75, 0.3))
	if _is_rug(g, c):
		_rug(_gst, g, c)


## One outdoor ground cell, split 2x2 so the shader's gentle bumps have vertices to move.
static func _ground_cell(o: Vector3, col: Color) -> void:
	var hs := Game.S * 0.5
	for sx in 2:
		for sz in 2:
			var a := o + Vector3(sx * hs, 0, sz * hs)
			_box_top(_gst, a, a + Vector3(hs, 0, hs), col)


## Red runners lead from each dungeon's entrance, and line the gallery's halls.
static func _is_rug(g: Game, c: Vector2i) -> bool:
	if outdoor_theme(g.theme) or g.theme == "forge":
		return false
	var sv = g.L.get("start", Vector2i(-99, -99))
	var sx: int = sv[0]
	var sy: int = sv[1]
	if c.x == sx and c.y <= sy and c.y >= sy - 5:
		return true
	if g.theme == "gallery" and c.x == 19 and c.y < sy:
		return true
	return false


static func _rug(st: SurfaceTool, g: Game, c: Vector2i) -> void:
	var x0 := c.x * Game.S
	var z0 := c.y * Game.S
	var red := Color(0.62, 0.15, 0.2) if g.theme != "gallery" else Color(0.45, 0.18, 0.5)
	_box_top(st, Vector3(x0 + 0.3, 0.025, z0), Vector3(x0 + Game.S - 0.3, 0.025, z0 + Game.S), red)
	for sx in [0.38, Game.S - 0.46]:
		_box_top(st, Vector3(x0 + sx, 0.03, z0), Vector3(x0 + sx + 0.08, 0.03, z0 + Game.S), Color(0.95, 0.78, 0.35))
	_box_top(st, Vector3(x0 + 0.85, 0.03, z0 + 0.85), Vector3(x0 + 1.15, 0.03, z0 + 1.15), Color(0.95, 0.78, 0.35))


static func _spring(st: SurfaceTool, c: Vector2i) -> void:
	var x0 := c.x * Game.S
	var z0 := c.y * Game.S
	_box_top(st, Vector3(x0, -0.01, z0), Vector3(x0 + Game.S, -0.01, z0 + Game.S), Color(0.55, 0.85, 0.95).lightened((_hash(c) - 0.5) * 0.1))


static func _box_top(st: SurfaceTool, a: Vector3, b: Vector3, col: Color) -> void:
	_quad(st, Vector3(a.x, a.y, a.z), Vector3(b.x, a.y, a.z), Vector3(b.x, a.y, b.z), Vector3(a.x, a.y, b.z), Vector3.UP, col)


static func _wall(g: Game, st: SurfaceTool, c: Vector2i) -> void:
	var x0 := c.x * Game.S
	var z0 := c.y * Game.S
	var x1 := x0 + Game.S
	var z1 := z0 + Game.S
	var hgt := Game.WALL_H
	var v := (_hash(c) - 0.5) * 0.1
	var pal := palette(g.theme)
	var house := g.raw_at(c) == "H"
	var side: Color = (Color(0.9, 0.84, 0.72) if house else pal[3]).lightened(v)
	var base: Color = Color(0.45, 0.3, 0.18) if house else pal[4]
	var top: Color = (Color(0.62, 0.24, 0.22) if house else pal[5]).lightened(v)
	if house:
		hgt = 2.4
	_quad(st, Vector3(x0, hgt, z0), Vector3(x1, hgt, z0), Vector3(x1, hgt, z1), Vector3(x0, hgt, z1), Vector3.UP, top)
	var dirs := [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]
	for d in dirs:
		if Game.is_wallish(g.raw_at(c + d)):
			continue
		var n := Vector3(d.x, 0, d.y)
		var a: Vector3
		var b: Vector3
		if d == Vector2i(0, 1):
			a = Vector3(x0, 0, z1); b = Vector3(x1, 0, z1)
		elif d == Vector2i(0, -1):
			a = Vector3(x1, 0, z0); b = Vector3(x0, 0, z0)
		elif d == Vector2i(1, 0):
			a = Vector3(x1, 0, z1); b = Vector3(x1, 0, z0)
		else:
			a = Vector3(x0, 0, z0); b = Vector3(x0, 0, z1)
		var nb := g.raw_at(c + d)
		var bot := -Game.PIT_DEPTH if nb == "p" else (-WATER_DEPTH if nb == "~" or nb == "%" or nb == "-" else 0.0)
		bot += min(0.0, (g.level_of(c + d) - g.level_of(c)) * Game.LEVEL_H)
		var y1 := 0.28
		_quad(st, a + Vector3(0, bot, 0), b + Vector3(0, bot, 0), b + Vector3(0, y1, 0), a + Vector3(0, y1, 0), n, base)
		# stone courses: two bands with a thin dark line
		_quad(st, a + Vector3(0, y1, 0), b + Vector3(0, y1, 0), b + Vector3(0, 0.7, 0), a + Vector3(0, 0.7, 0), n, side)
		_quad(st, a + Vector3(0, 0.7, 0), b + Vector3(0, 0.7, 0), b + Vector3(0, 0.75, 0), a + Vector3(0, 0.75, 0), n, side.darkened(0.3))
		_quad(st, a + Vector3(0, 0.75, 0), b + Vector3(0, 0.75, 0), b + Vector3(0, hgt, 0), a + Vector3(0, hgt, 0), n, side.lightened(0.05))
		if house and d == Vector2i(0, 1) and (c.x % 2 == 0):
			# a little window on the street side
			var mid := (a + b) * 0.5 + n * 0.02
			var t := (b - a).normalized()
			_quad(st, mid - t * 0.4 + Vector3(0, 0.95, 0), mid + t * 0.4 + Vector3(0, 0.95, 0), mid + t * 0.4 + Vector3(0, 1.6, 0), mid - t * 0.4 + Vector3(0, 1.6, 0), n, Color(0.45, 0.3, 0.18))
			_quad(st, mid - t * 0.32 + Vector3(0, 1.02, 0) + n * 0.01, mid + t * 0.32 + Vector3(0, 1.02, 0) + n * 0.01, mid + t * 0.32 + Vector3(0, 1.53, 0) + n * 0.01, mid - t * 0.32 + Vector3(0, 1.53, 0) + n * 0.01, n, Color(1.0, 0.85, 0.45) if g.L["outdoor"] else Color(0.4, 0.6, 0.9))


static func _pit(g: Game, st: SurfaceTool, c: Vector2i, depth: float) -> void:
	var x0 := c.x * Game.S
	var z0 := c.y * Game.S
	var x1 := x0 + Game.S
	var z1 := z0 + Game.S
	var d := -depth
	var water := g.raw_at(c) == "~" or g.raw_at(c) == "%"
	var lava := g.raw_at(c) == "-"
	_quad(st, Vector3(x0, d, z0), Vector3(x1, d, z0), Vector3(x1, d, z1), Vector3(x0, d, z1), Vector3.UP, Color(0.5, 0.12, 0.03) if lava else (Color(0.18, 0.3, 0.35) if water else Color(0.03, 0.02, 0.05)))
	# inner pit walls facing into the pit where the neighbour is floor
	var sides := {
		Vector2i(0, -1): [Vector3(x0, 0, z0), Vector3(x1, 0, z0), Vector3(0, 0, 1)],
		Vector2i(0, 1): [Vector3(x1, 0, z1), Vector3(x0, 0, z1), Vector3(0, 0, -1)],
		Vector2i(-1, 0): [Vector3(x0, 0, z1), Vector3(x0, 0, z0), Vector3(1, 0, 0)],
		Vector2i(1, 0): [Vector3(x1, 0, z0), Vector3(x1, 0, z1), Vector3(-1, 0, 0)],
	}
	for dir in sides:
		var nb := g.raw_at(c + dir)
		if nb == "p" or nb == "~" or nb == "%" or nb == "-" or Game.is_wallish(nb):
			continue
		var s: Array = sides[dir]
		var a: Vector3 = s[0]
		var b: Vector3 = s[1]
		var earth := Color(0.45, 0.33, 0.24) if g.theme == "field" else (Color(0.5, 0.56, 0.66) if g.theme == "snow" else Color(0.2, 0.17, 0.22))
		if g.raw_at(c) == "%":
			earth = Color(0.5, 0.48, 0.5)
		_quad(st, a + Vector3(0, d, 0), b + Vector3(0, d, 0), b, a, s[2], earth)
		_quad(st, a + Vector3(0, -0.15, 0), b + Vector3(0, -0.15, 0), b, a, s[2], earth.lightened(0.25))


## Adds a quad with a flat normal; fixes winding so it is front-facing along `n`.
static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	var cr := (b - a).cross(c - a)
	if cr.dot(n) > 0.0:
		# Godot treats clockwise (seen from the front) as front-facing
		var t := b
		b = d
		d = t
	var yo := Vector3(0, _yoff, 0)
	a += yo
	b += yo
	c += yo
	d += yo
	st.set_normal(n)
	st.set_color(col)
	st.add_vertex(a)
	st.set_normal(n)
	st.set_color(col)
	st.add_vertex(b)
	st.set_normal(n)
	st.set_color(col)
	st.add_vertex(c)
	st.set_normal(n)
	st.set_color(col)
	st.add_vertex(a)
	st.set_normal(n)
	st.set_color(col)
	st.add_vertex(c)
	st.set_normal(n)
	st.set_color(col)
	st.add_vertex(d)
