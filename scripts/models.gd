class_name Models
## Procedural low-poly models in an anime/cel-shaded style, built from primitive meshes.

const TOON := preload("res://shaders/toon.gdshader")
const OUTLINE := preload("res://shaders/outline.gdshader")

static var _mat_cache := {}


## Cel-shaded material with an ink outline. `outline = false` for face details and glows.
static func mat(color: Color, emission := 0.0, outline := true) -> ShaderMaterial:
	var key := "%s|%s|%s" % [color.to_html(), emission, outline]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := ShaderMaterial.new()
	m.shader = TOON
	m.set_shader_parameter("albedo", color)
	m.set_shader_parameter("emission_strength", emission)
	if outline:
		m.next_pass = _outline(false)
		var mb := m.duplicate() as ShaderMaterial
		mb.next_pass = _outline(true)
		m.set_meta("box_variant", mb)
	_mat_cache[key] = m
	return m


static func _outline(box_mode: bool) -> ShaderMaterial:
	var key := "outline|%s" % box_mode
	if _mat_cache.has(key):
		return _mat_cache[key]
	var o := ShaderMaterial.new()
	o.shader = OUTLINE
	o.set_shader_parameter("box_mode", box_mode)
	_mat_cache[key] = o
	return o


## Cel-shaded material using mesh vertex colours (the dungeon itself).
static func world_mat() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = TOON
	m.set_shader_parameter("use_vertex_color", true)
	m.set_shader_parameter("rim_strength", 0.0)
	return m


## Flat "painting" material: unshaded, always drawn on top so the merged hero
## stays visible even behind a wall.
static func paint_mat(color: Color, priority: int) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.no_depth_test = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.render_priority = priority
	return m


static func part(parent: Node3D, mesh: Mesh, material: Material, pos: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	if mesh is BoxMesh and material.has_meta("box_variant"):
		material = material.get_meta("box_variant")
	mi.material_override = material
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	parent.add_child(mi)
	return mi


static func box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


static func sphere(r: float, seg := 12, rings := 7) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = seg
	s.rings = rings
	return s


static func hemi(r: float, seg := 14, rings := 6) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r
	s.is_hemisphere = true
	s.radial_segments = seg
	s.rings = rings
	return s


static func cyl(top: float, bottom: float, height: float, seg := 10) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = height
	c.radial_segments = seg
	c.rings = 1
	return c


## Cone pointing along local +Y with its base at the origin.
static func cone(r: float, length: float, seg := 6) -> CylinderMesh:
	return cyl(0.0, r, length, seg)


static func capsule(r: float, height: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = height
	c.radial_segments = 10
	c.rings = 3
	return c


## Places a cone whose base sits at `base` and that points along `dir`.
static func spike(parent: Node3D, base: Vector3, dir: Vector3, r: float, length: float, material: Material) -> MeshInstance3D:
	var mi := part(parent, cone(r, length), material, Vector3.ZERO)
	var d := dir.normalized()
	var up := Vector3.UP
	var axis := up.cross(d)
	var b := Basis()
	if axis.length() > 0.0001:
		b = Basis(axis.normalized(), up.angle_to(d))
	elif d.y < 0.0:
		b = Basis(Vector3.RIGHT, PI)
	mi.basis = b
	mi.position = base + d * length * 0.5
	return mi


## Big anime eye built from layered flattened spheres. Returns the eye node
## (scale its Y to blink).
static func anime_eye(parent: Node3D, pos: Vector3, side: float, iris: Color, size := 1.0, rot_y := 0.38) -> Node3D:
	var eye := Node3D.new()
	eye.position = pos
	eye.rotation.y = side * rot_y
	eye.scale = Vector3.ONE * size
	parent.add_child(eye)
	var s := sphere(0.1, 14, 8)
	part(eye, s, mat(Color(0.98, 0.97, 1.0), 0.15, false), Vector3.ZERO, Vector3.ZERO, Vector3(0.85, 1.2, 0.22))
	part(eye, s, mat(iris.darkened(0.35), 0.1, false), Vector3(0, -0.005, 0.012), Vector3.ZERO, Vector3(0.66, 1.0, 0.2))
	part(eye, s, mat(iris.lightened(0.25), 0.35, false), Vector3(0, -0.04, 0.018), Vector3.ZERO, Vector3(0.5, 0.45, 0.2))
	part(eye, s, mat(Color(0.05, 0.03, 0.08), 0.0, false), Vector3(0, 0.005, 0.024), Vector3.ZERO, Vector3(0.3, 0.55, 0.2))
	part(eye, sphere(0.032, 8, 5), mat(Color.WHITE, 1.2, false), Vector3(-side * 0.025, 0.045, 0.034))
	part(eye, sphere(0.016, 6, 4), mat(Color.WHITE, 1.2, false), Vector3(side * 0.03, -0.04, 0.034))
	# iris shading: darker under the upper lid, a bright ring of colour lower down
	part(eye, s, mat(iris.darkened(0.6), 0.0, false), Vector3(0, 0.055, 0.02), Vector3.ZERO, Vector3(0.62, 0.38, 0.2))
	part(eye, s, mat(iris.lightened(0.5), 0.6, false), Vector3(0, -0.075, 0.021), Vector3.ZERO, Vector3(0.38, 0.16, 0.2))
	# upper lash line, a flicked outer lash and a soft lower line
	var lash := mat(Color(0.08, 0.05, 0.1), 0.0, false)
	part(eye, box(Vector3(0.2, 0.038, 0.03)), lash, Vector3(0, 0.115, 0.012), Vector3(0, 0, -side * 0.18))
	part(eye, box(Vector3(0.05, 0.03, 0.03)), lash, Vector3(side * 0.095, 0.1, 0.005), Vector3(0, 0, -side * 0.8))
	part(eye, box(Vector3(0.06, 0.022, 0.025)), lash, Vector3(side * 0.12, 0.125, 0.0), Vector3(0, 0, side * 0.6))
	part(eye, box(Vector3(0.09, 0.012, 0.02)), mat(Color(0.35, 0.2, 0.25), 0.0, false), Vector3(side * 0.02, -0.118, 0.012), Vector3(0, 0, side * 0.12))
	return eye


# ---------------------------------------------------------------- hero (Rook)
const SKIN := Color(1.0, 0.86, 0.74)
const TUNIC := Color(0.18, 0.42, 0.85)
const TRIM := Color(0.95, 0.93, 0.88)
const SCARF := Color(0.9, 0.18, 0.22)
const HAIR := Color(0.95, 0.5, 0.2)
const HAIR_DARK := Color(0.7, 0.3, 0.12)
const IRIS := Color(0.15, 0.6, 0.8)
const LEATHER := Color(0.4, 0.25, 0.14)
const PANTS := Color(0.22, 0.2, 0.3)
const STEEL := Color(0.88, 0.93, 1.0)
const GOLD := Color(1.0, 0.78, 0.25)


## Chibi anime hero (see Actors.character for the builder).
static func hero() -> Dictionary:
	return Actors.character(Actors.ROOK_PRISM if Session.flag("prism_outfit") else Actors.ROOK)


## Flat painting version of the hero (anime drawing), in the local XY plane facing +Z.
static func hero_painting() -> Node3D:
	var holder := Node3D.new()
	var root := Node3D.new()
	root.name = "Art"
	holder.add_child(root)
	var ink := paint_mat(Color(0.08, 0.05, 0.12), 20)
	var glow := paint_mat(Color(0.75, 0.5, 1.0, 0.55), 19)
	# [shape ("box"|"tri"|"tri_down"), size(w,h), pos(x,y), color, rot]
	var pieces := [
		["box", Vector2(0.1, 0.3), Vector2(-0.08, 0.17), PANTS, 0.0],
		["box", Vector2(0.1, 0.3), Vector2(0.08, 0.17), PANTS, 0.0],
		["box", Vector2(0.14, 0.1), Vector2(-0.09, 0.04), LEATHER, 0.0],
		["box", Vector2(0.14, 0.1), Vector2(0.09, 0.04), LEATHER, 0.0],
		["tri", Vector2(0.46, 0.5), Vector2(0, 0.55), TUNIC, 0.0],
		["box", Vector2(0.42, 0.06), Vector2(0, 0.33), TRIM, 0.0],
		["box", Vector2(0.09, 0.3), Vector2(-0.24, 0.6), TUNIC, -0.3],
		["box", Vector2(0.09, 0.3), Vector2(0.24, 0.6), TUNIC, 0.3],
		["box", Vector2(0.06, 0.62), Vector2(-0.38, 0.85), STEEL, -0.25],
		["box", Vector2(0.18, 0.05), Vector2(-0.31, 0.56), GOLD, -0.25],
		["box", Vector2(0.24, 0.3), Vector2(0.33, 0.55), Color(0.25, 0.32, 0.6), 0.0],
		["box", Vector2(0.3, 0.1), Vector2(0, 0.82), SCARF, 0.0],
		["box", Vector2(0.09, 0.34), Vector2(0.17, 0.68), SCARF, 0.5],
		["box", Vector2(0.62, 0.56), Vector2(0, 1.12), SKIN, 0.0],
		["box", Vector2(0.7, 0.22), Vector2(0, 1.4), HAIR, 0.0],
		["tri_down", Vector2(0.18, 0.22), Vector2(-0.2, 1.25), HAIR, 0.0],
		["tri_down", Vector2(0.18, 0.2), Vector2(0.0, 1.26), HAIR, 0.0],
		["tri_down", Vector2(0.18, 0.24), Vector2(0.2, 1.24), HAIR, 0.0],
		["tri_down", Vector2(0.14, 0.4), Vector2(-0.34, 1.12), HAIR, 0.1],
		["tri_down", Vector2(0.14, 0.4), Vector2(0.34, 1.12), HAIR, -0.1],
		["tri", Vector2(0.2, 0.26), Vector2(-0.2, 1.56), HAIR, 0.35],
		["tri", Vector2(0.2, 0.3), Vector2(0.06, 1.6), HAIR, -0.1],
		["tri", Vector2(0.18, 0.24), Vector2(0.28, 1.54), HAIR, -0.5],
		["tri", Vector2(0.05, 0.22), Vector2(0.04, 1.76), HAIR, -0.3],
	]
	var layers := [[0.09, glow, -0.012], [0.05, ink, -0.006]]
	for l in layers:
		for p in pieces:
			_paint_piece(root, p, l[0], l[1], l[2])
	for p in pieces:
		_paint_piece(root, p, 0.0, paint_mat(p[3], 21), 0.0)
	# big anime eyes + face details on top
	for side in [-1.0, 1.0]:
		var x: float = side * 0.13
		part(root, box(Vector3(0.13, 0.18, 0.01)), paint_mat(Color(0.98, 0.97, 1.0), 22), Vector3(x, 1.08, 0.004))
		part(root, box(Vector3(0.09, 0.15, 0.01)), paint_mat(IRIS.darkened(0.2), 23), Vector3(x, 1.065, 0.006))
		part(root, box(Vector3(0.05, 0.08, 0.01)), paint_mat(Color(0.05, 0.03, 0.08), 24), Vector3(x, 1.07, 0.008))
		part(root, box(Vector3(0.04, 0.04, 0.01)), paint_mat(Color.WHITE, 25), Vector3(x - side * 0.02, 1.11, 0.01))
		part(root, box(Vector3(0.16, 0.03, 0.01)), paint_mat(Color(0.08, 0.05, 0.1), 25), Vector3(x, 1.175, 0.01), Vector3(0, 0, -side * 0.15))
		part(root, box(Vector3(0.09, 0.035, 0.01)), paint_mat(Color(1.0, 0.55, 0.6), 22), Vector3(side * 0.22, 0.98, 0.004))
	part(root, box(Vector3(0.06, 0.02, 0.01)), paint_mat(Color(0.5, 0.18, 0.2), 22), Vector3(0, 0.93, 0.004))
	for mi in root.get_children():
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.scale = Vector3.ONE * 1.1
	return holder


static func _paint_piece(root: Node3D, p: Array, grow: float, m: Material, z: float) -> void:
	var sz: Vector2 = p[1]
	var pos: Vector2 = p[2]
	var mesh: Mesh
	if p[0] == "box":
		mesh = box(Vector3(sz.x + grow, sz.y + grow, 0.01))
	else:
		var pr := PrismMesh.new()
		pr.size = Vector3(sz.x + grow * 1.6, sz.y + grow * 1.6, 0.01)
		mesh = pr
	var rot := Vector3(0, 0, p[4])
	if p[0] == "tri_down":
		rot.z += PI
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = Vector3(pos.x, pos.y, z)
	mi.rotation = rot
	root.add_child(mi)


# ---------------------------------------------------------------- enemies
## Cute anime slime. Returns {"root", "body", "eyes", "brows"}
static func blob() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var c := Color(0.45, 0.9, 0.62)
	part(body, sphere(0.5, 16, 9), mat(c), Vector3(0, 0.38, 0), Vector3.ZERO, Vector3(1, 0.78, 1))
	part(body, cone(0.16, 0.22, 8), mat(c), Vector3(0, 0.8, -0.02), Vector3(-0.3, 0, 0))
	part(body, sphere(0.11, 8, 5), mat(Color(0.95, 1.0, 0.97), 0.8, false), Vector3(-0.2, 0.6, 0.25), Vector3.ZERO, Vector3(1.3, 0.7, 0.6))
	var eyes := []
	var brows := []
	for side in [-1.0, 1.0]:
		eyes.append(anime_eye(body, Vector3(side * 0.17, 0.42, 0.465), side, Color(0.95, 0.35, 0.5), 1.15, 0.35))
		var br := part(body, box(Vector3(0.14, 0.03, 0.03)), mat(Color(0.1, 0.3, 0.2), 0.0, false), Vector3(side * 0.17, 0.58, 0.44), Vector3(0, 0, side * 0.45))
		br.visible = false
		brows.append(br)
		part(body, sphere(0.05, 8, 5), mat(Color(1.0, 0.55, 0.65), 0.2, false), Vector3(side * 0.3, 0.3, 0.4), Vector3(0, side * 0.6, 0), Vector3(1.2, 0.5, 0.3))
	part(body, box(Vector3(0.08, 0.025, 0.02)), mat(Color(0.1, 0.25, 0.15), 0.0, false), Vector3(0, 0.3, 0.495))
	return {"root": root, "body": body, "eyes": eyes, "brows": brows}


static func sentry() -> Dictionary:
	var root := Node3D.new()
	var stone := Color(0.55, 0.52, 0.66)
	part(root, cyl(0.45, 0.55, 0.5, 8), mat(stone.darkened(0.2)), Vector3(0, 0.25, 0))
	part(root, cyl(0.32, 0.4, 0.7, 8), mat(stone), Vector3(0, 0.85, 0))
	part(root, cyl(0.42, 0.42, 0.08, 8), mat(GOLD), Vector3(0, 0.52, 0))
	var head := Node3D.new()
	head.position = Vector3(0, 1.4, 0)
	root.add_child(head)
	part(head, sphere(0.42, 14, 8), mat(stone.lightened(0.1)), Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.85, 1))
	part(head, cyl(0.15, 0.48, 0.25, 8), mat(Color(0.35, 0.3, 0.55)), Vector3(0, 0.35, 0))
	for side in [-1.0, 1.0]:
		spike(head, Vector3(side * 0.3, 0.2, 0), Vector3(side, 0.7, 0), 0.08, 0.3, mat(GOLD))
	var eye := anime_eye(head, Vector3(0, 0.0, 0.35), 0.0, Color(1.0, 0.35, 0.2), 1.7, 0.0)
	return {"root": root, "head": head, "eye": eye}


static func warden() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var stone := Color(0.5, 0.48, 0.6)
	var moss := Color(0.36, 0.62, 0.35)
	for lx in [-0.55, 0.55]:
		part(body, box(Vector3(0.5, 0.8, 0.6)), mat(stone.darkened(0.25)), Vector3(lx, 0.4, 0))
	part(body, box(Vector3(1.8, 1.3, 1.2)), mat(stone), Vector3(0, 1.4, 0))
	part(body, box(Vector3(1.9, 0.25, 1.3)), mat(moss), Vector3(0, 2.1, 0))
	part(body, box(Vector3(1.0, 0.12, 0.05)), mat(GOLD, 0.3), Vector3(0, 1.0, 0.61))
	var core := part(body, sphere(0.32, 12, 7), mat(Color(1.0, 0.55, 0.15), 2.5, false), Vector3(0, 1.45, 0.6))
	var arms := []
	for ax in [-1.2, 1.2]:
		var arm := Node3D.new()
		arm.position = Vector3(ax, 1.8, 0)
		body.add_child(arm)
		part(arm, box(Vector3(0.6, 1.4, 0.7)), mat(stone.darkened(0.1)), Vector3(0, -0.6, 0))
		part(arm, box(Vector3(0.75, 0.5, 0.8)), mat(stone.darkened(0.35)), Vector3(0, -1.35, 0.05))
		spike(arm, Vector3(0, 0.05, 0), Vector3(sign(ax) * 0.5, 1, 0), 0.18, 0.45, mat(GOLD))
		arms.append(arm)
	var head := Node3D.new()
	head.position = Vector3(0, 2.4, 0.1)
	body.add_child(head)
	part(head, box(Vector3(0.9, 0.6, 0.8)), mat(stone.lightened(0.1)), Vector3.ZERO)
	var eye := Node3D.new()
	head.add_child(eye)
	for side in [-1.0, 1.0]:
		part(eye, box(Vector3(0.26, 0.1, 0.06)), mat(Color(1.0, 0.3, 0.2), 3.0, false), Vector3(side * 0.18, 0.02, 0.41), Vector3(0, 0, side * 0.3))
	spike(head, Vector3(-0.3, 0.25, 0), Vector3(-0.4, 1, 0), 0.12, 0.4, mat(moss))
	spike(head, Vector3(0.3, 0.25, 0), Vector3(0.4, 1, 0), 0.12, 0.4, mat(moss))
	return {"root": root, "body": body, "core": core, "eye": eye, "arms": arms, "head": head}


# ---------------------------------------------------------------- props
static func pot() -> Node3D:
	var root := Node3D.new()
	var c := Color(0.72, 0.42, 0.25)
	part(root, cyl(0.28, 0.22, 0.2, 7), mat(c.darkened(0.15)), Vector3(0, 0.1, 0))
	part(root, cyl(0.2, 0.38, 0.4, 7), mat(c), Vector3(0, 0.4, 0))
	part(root, cyl(0.18, 0.18, 0.14, 7), mat(c.darkened(0.25)), Vector3(0, 0.67, 0))
	part(root, cyl(0.39, 0.39, 0.06, 7), mat(Color(0.9, 0.8, 0.5)), Vector3(0, 0.4, 0))
	return root


static func heart() -> Node3D:
	var root := Node3D.new()
	var red := mat(Color(1.0, 0.2, 0.3), 0.6)
	part(root, sphere(0.16, 8, 4), red, Vector3(-0.11, 0.1, 0))
	part(root, sphere(0.16, 8, 4), red, Vector3(0.11, 0.1, 0))
	part(root, box(Vector3(0.24, 0.24, 0.12)), red, Vector3(0, -0.04, 0), Vector3(0, 0, PI / 4))
	return root


static func key(big := false) -> Node3D:
	var root := Node3D.new()
	var gold := mat(Color(1.0, 0.8, 0.25), 0.6)
	var s := 1.5 if big else 1.0
	part(root, cyl(0.14 * s, 0.14 * s, 0.06, 8), gold, Vector3(0, 0.2 * s, 0), Vector3(PI / 2, 0, 0))
	part(root, box(Vector3(0.06, 0.4, 0.06) * s), gold, Vector3(0, -0.05 * s, 0))
	part(root, box(Vector3(0.14, 0.05, 0.06) * s), gold, Vector3(0.07 * s, -0.18 * s, 0))
	if big:
		part(root, sphere(0.09, 6, 4), mat(Color(0.9, 0.1, 0.2), 1.5), Vector3(0, 0.3, 0.05))
	return root


static func sunstone() -> Node3D:
	var root := Node3D.new()
	part(root, sphere(0.45, 4, 2), mat(Color(1.0, 0.75, 0.2), 2.5, false), Vector3.ZERO)
	part(root, sphere(0.3, 4, 2), mat(Color(1.0, 0.95, 0.7), 3.0, false), Vector3.ZERO, Vector3(0, PI / 4, 0))
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.8, 0.4)
	l.light_energy = 2.5
	l.omni_range = 7.0
	root.add_child(l)
	return root


static func torch() -> Dictionary:
	var root := Node3D.new()
	part(root, box(Vector3(0.12, 0.35, 0.12)), mat(Color(0.3, 0.22, 0.15)), Vector3(0, -0.1, 0))
	part(root, cyl(0.14, 0.08, 0.14, 6), mat(Color(0.2, 0.2, 0.22)), Vector3(0, 0.1, 0))
	var flame := part(root, sphere(0.13, 6, 3), mat(Color(1.0, 0.6, 0.2), 4.0, false), Vector3(0, 0.27, 0), Vector3.ZERO, Vector3(1, 1.6, 1))
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.62, 0.32)
	l.light_energy = 1.6
	l.omni_range = 7.5
	l.position = Vector3(0, 0.4, 0.3)
	root.add_child(l)
	return {"root": root, "light": l, "flame": flame}


# ---------------------------------------------------------------- new props & items
## A few grass blades as one small mesh (used in a MultiMesh).
## One merged low-poly tree (trunk + three canopy blobs) with vertex colours,
## for big MultiMesh forests. Pines when `pine` is true (snow-dusted).
static func forest_tree(pine := false) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var trunk := Color(0.45, 0.3, 0.19)
	_add_mesh(st, cyl(0.2, 0.28, 1.4, 7), Transform3D(Basis(), Vector3(0, 0.7, 0)), trunk)
	if pine:
		for i in 4:
			var r := 1.25 - i * 0.27
			_add_mesh(st, cyl(0.0, r, 1.1, 8), Transform3D(Basis(), Vector3(0, 1.4 + i * 0.68, 0)), Color(0.2, 0.42, 0.3).lightened(i * 0.04))
			_add_mesh(st, cyl(0.0, r * 0.75, 0.45, 8), Transform3D(Basis(), Vector3(0, 1.62 + i * 0.68, 0)), Color(0.93, 0.95, 1.0))
	else:
		var leaf := Color(0.28, 0.56, 0.27)
		_add_mesh(st, sphere(1.25, 10, 6), Transform3D(Basis().scaled(Vector3(1, 0.85, 1)), Vector3(0, 2.0, 0)), leaf)
		_add_mesh(st, sphere(0.9, 10, 6), Transform3D(Basis().scaled(Vector3(1, 0.85, 1)), Vector3(0.45, 2.75, 0.2)), leaf.lightened(0.1))
		_add_mesh(st, sphere(0.75, 10, 6), Transform3D(Basis().scaled(Vector3(1, 0.85, 1)), Vector3(-0.5, 2.55, -0.3)), leaf.darkened(0.08))
		_add_mesh(st, sphere(0.5, 8, 5), Transform3D(Basis(), Vector3(0.05, 3.3, 0.1)), leaf.lightened(0.2))
	return st.commit()


static func _add_mesh(st: SurfaceTool, mesh: PrimitiveMesh, xf: Transform3D, col: Color) -> void:
	var arr := mesh.get_mesh_arrays()
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var nb := xf.basis.inverse().transposed()
	for i in idx:
		st.set_color(col)
		st.set_normal((nb * norms[i]).normalized())
		st.add_vertex(xf * verts[i])


## Tiny ground-clutter meshes for the scatter layer (vertex coloured, merged).
static func clutter(kind: String) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	match kind:
		"pebble":
			_add_mesh(st, sphere(0.12, 6, 3), Transform3D(Basis().scaled(Vector3(1.2, 0.5, 0.9)), Vector3(0, 0.02, 0)), Color(0.62, 0.6, 0.58))
			_add_mesh(st, sphere(0.07, 6, 3), Transform3D(Basis().scaled(Vector3(1.0, 0.6, 1.1)), Vector3(0.16, 0.01, 0.06)), Color(0.55, 0.53, 0.52))
		"clover":
			for i in 3:
				var a := i * TAU / 3.0
				_add_mesh(st, sphere(0.07, 6, 3), Transform3D(Basis().scaled(Vector3(1, 0.25, 1)), Vector3(cos(a) * 0.07, 0.05, sin(a) * 0.07)), Color(0.3, 0.55, 0.26))
		"leaf":
			_add_mesh(st, box(Vector3(0.16, 0.01, 0.1)), Transform3D(Basis(Vector3.UP, 0.4), Vector3(0, 0.02, 0)), Color(1, 1, 1))
			_add_mesh(st, box(Vector3(0.12, 0.01, 0.08)), Transform3D(Basis(Vector3.UP, -0.9), Vector3(0.2, 0.025, 0.1)), Color(0.9, 0.9, 0.9))
		"mushroom":
			_add_mesh(st, cyl(0.03, 0.04, 0.14, 6), Transform3D(Basis(), Vector3(0, 0.07, 0)), Color(0.95, 0.92, 0.85))
			_add_mesh(st, hemi(0.09, 8, 3), Transform3D(Basis(), Vector3(0, 0.13, 0)), Color(1, 1, 1))
			_add_mesh(st, cyl(0.02, 0.03, 0.09, 6), Transform3D(Basis(), Vector3(0.1, 0.045, 0.05)), Color(0.95, 0.92, 0.85))
			_add_mesh(st, hemi(0.06, 8, 3), Transform3D(Basis(), Vector3(0.1, 0.085, 0.05)), Color(1, 1, 1))
		"bloom":
			_add_mesh(st, cyl(0.008, 0.01, 0.16, 4), Transform3D(Basis(), Vector3(0, 0.08, 0)), Color(0.3, 0.55, 0.25))
			_add_mesh(st, sphere(0.045, 6, 3), Transform3D(Basis(), Vector3(0, 0.17, 0)), Color(1, 1, 1))
		"stone":
			_add_mesh(st, cyl(0.28, 0.3, 0.06, 7), Transform3D(Basis(), Vector3(0, 0.0, 0)), Color(0.66, 0.64, 0.6))
		"twig":
			_add_mesh(st, box(Vector3(0.4, 0.03, 0.03)), Transform3D(Basis(Vector3.UP, 0.3), Vector3(0, 0.02, 0)), Color(0.5, 0.36, 0.24))
			_add_mesh(st, box(Vector3(0.15, 0.025, 0.025)), Transform3D(Basis(Vector3.UP, -0.5), Vector3(0.08, 0.02, 0.06)), Color(0.5, 0.36, 0.24))
		"bone":
			_add_mesh(st, cyl(0.02, 0.02, 0.3, 5), Transform3D(Basis(Vector3.FORWARD, PI / 2), Vector3(0, 0.03, 0)), Color(0.93, 0.9, 0.8))
			for e in [-0.15, 0.15]:
				_add_mesh(st, sphere(0.035, 5, 3), Transform3D(Basis(), Vector3(e, 0.03, 0)), Color(0.93, 0.9, 0.8))
	return st.commit()


static func grass_tuft() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		var a := i * TAU / 5.0 + 0.3
		var base := Vector3(cos(a), 0, sin(a)) * 0.12
		var side := Vector3(-sin(a), 0, cos(a)) * 0.07
		var tip := base * 2.2 + Vector3(0, 0.55 + (i % 2) * 0.15, 0)
		var n := Vector3(cos(a), 0.4, sin(a)).normalized()
		for v in [base - side, tip, base + side]:
			st.set_normal(n)
			st.add_vertex(v)
		for v in [base + side, tip, base - side]:
			st.set_normal(-n)
			st.add_vertex(v)
	return st.commit()


static func brush_head() -> Node3D:
	var root := Node3D.new()
	part(root, cyl(0.05, 0.05, 0.12, 8), mat(GOLD), Vector3.ZERO, Vector3(PI / 2, 0, 0))
	part(root, cyl(0.08, 0.0, 0.3, 8), mat(Color(0.75, 0.5, 1.0), 0.8), Vector3(0, 0, -0.2), Vector3(-PI / 2, 0, 0))
	return root


static func gem(col: Color, s := 1.0) -> Node3D:
	var root := Node3D.new()
	part(root, sphere(0.16 * s, 4, 2), mat(col, 0.8), Vector3.ZERO, Vector3.ZERO, Vector3(1, 1.5, 1))
	return root


static func bomb() -> Dictionary:
	var root := Node3D.new()
	var body := part(root, sphere(0.3, 14, 8), mat(Color(0.3, 0.18, 0.5)), Vector3(0, 0.3, 0))
	part(root, sphere(0.09, 8, 5), mat(Color.WHITE, 0.5, false), Vector3(-0.1, 0.42, 0.2))
	part(root, cyl(0.06, 0.08, 0.1, 8), mat(GOLD), Vector3(0, 0.62, 0))
	var fuse := part(root, sphere(0.06, 6, 4), mat(Color(1.0, 0.6, 0.2), 4.0, false), Vector3(0.03, 0.72, 0))
	return {"root": root, "body": body, "fuse": fuse}


static func arrow(hostile: bool) -> Node3D:
	var root := Node3D.new()
	var col := Color(1.0, 0.35, 0.3) if hostile else Color(0.75, 0.5, 1.0)
	part(root, box(Vector3(0.04, 0.04, 0.8)), mat(Color(0.55, 0.35, 0.2)), Vector3.ZERO)
	part(root, cyl(0.0, 0.07, 0.18, 6), mat(col, 1.5), Vector3(0, 0, 0.45), Vector3(PI / 2, 0, 0))
	for r in [0.0, PI / 2]:
		part(root, box(Vector3(0.14, 0.01, 0.15)), mat(col.lightened(0.3)), Vector3(0, 0, -0.35), Vector3(0, 0, r))
	return root


## Models used in the item-get pose and the menus.
static func item_model(kind: String) -> Node3D:
	var root := Node3D.new()
	match kind:
		"bow":
			var arc := TorusMesh.new()
			arc.inner_radius = 0.35
			arc.outer_radius = 0.41
			arc.rings = 16
			arc.ring_segments = 5
			part(root, arc, mat(Color(0.55, 0.3, 0.75)), Vector3.ZERO, Vector3(PI / 2, 0, 0), Vector3(1, 1, 0.55))
			part(root, box(Vector3(0.02, 0.7, 0.02)), mat(Color.WHITE, 0.5, false), Vector3(0.0, 0, 0))
			part(root, sphere(0.06), mat(GOLD, 0.5), Vector3(-0.38, 0, 0))
		"grapple":
			part(root, cyl(0.04, 0.04, 0.6, 8), mat(Color(0.55, 0.32, 0.18)), Vector3.ZERO)
			part(root, cyl(0.06, 0.05, 0.1, 8), mat(GOLD), Vector3(0, 0.3, 0))
			part(root, cyl(0.09, 0.0, 0.3, 8), mat(Color(0.75, 0.5, 1.0), 0.8), Vector3(0, 0.5, 0))
		"bombs":
			root.add_child(bomb()["root"])
		"map":
			part(root, box(Vector3(0.6, 0.45, 0.03)), mat(Color(0.95, 0.88, 0.7)), Vector3.ZERO)
			part(root, box(Vector3(0.3, 0.05, 0.035)), mat(Color(0.5, 0.35, 0.2), 0.0, false), Vector3(-0.05, 0.08, 0.0))
			part(root, box(Vector3(0.05, 0.25, 0.035)), mat(Color(0.5, 0.35, 0.2), 0.0, false), Vector3(0.1, -0.05, 0.0))
		"compass":
			part(root, cyl(0.25, 0.25, 0.06, 14), mat(GOLD), Vector3.ZERO, Vector3(PI / 2, 0, 0))
			part(root, cyl(0.2, 0.2, 0.07, 14), mat(Color(0.95, 0.95, 0.9)), Vector3.ZERO, Vector3(PI / 2, 0, 0))
			part(root, box(Vector3(0.04, 0.3, 0.08)), mat(Color(0.9, 0.2, 0.25), 0.5, false), Vector3.ZERO, Vector3(0, 0, 0.5))
		"key":
			root.add_child(key(false))
		"bosskey":
			root.add_child(key(true))
		"ring":
			var t := TorusMesh.new()
			t.inner_radius = 0.22
			t.outer_radius = 0.38
			t.rings = 16
			t.ring_segments = 6
			part(root, t, mat(Color(0.95, 0.45, 0.75), 0.6), Vector3.ZERO, Vector3(PI / 2, 0, 0))
		"hammer":
			part(root, box(Vector3(0.08, 0.8, 0.08)), mat(Color(0.5, 0.33, 0.2)), Vector3(0, -0.2, 0))
			part(root, box(Vector3(0.55, 0.32, 0.32)), mat(Color(0.45, 0.45, 0.52)), Vector3(0, 0.25, 0))
			part(root, box(Vector3(0.57, 0.08, 0.34)), mat(Color(1.0, 0.55, 0.2), 1.0), Vector3(0, 0.25, 0))
		"ink_strike":
			part(root, sphere(0.3, 10, 6), mat(Color(0.72, 0.45, 1.0), 2.0, false), Vector3.ZERO)
		"ochre", "crimson":
			var col := Color(0.95, 0.68, 0.25) if kind == "ochre" else Color(0.9, 0.15, 0.2)
			part(root, cyl(0.25, 0.3, 0.4, 10), mat(Color(0.9, 0.9, 0.95)), Vector3(0, -0.15, 0))
			part(root, sphere(0.27, 10, 6), mat(col, 2.0, false), Vector3(0, 0.1, 0))
		"heart_piece":
			var hp := heart()
			hp.scale = Vector3.ONE * 1.4
			root.add_child(hp)
			part(root, box(Vector3(0.03, 0.6, 0.2)), mat(Color.WHITE, 0.5, false), Vector3(0.0, 0.05, 0.03))
		"heart_container":
			var hc := heart()
			hc.scale = Vector3.ONE * 1.8
			root.add_child(hc)
		"sunstone":
			root.add_child(sunstone())
		"moonstone":
			root.add_child(moonstone())
		_:
			root.add_child(gem(Color(0.3, 0.85, 1.0), 1.6))
	return root


## A Lost Hue: a little swirl of escaped colour.
static func hue() -> Node3D:
	var root := Node3D.new()
	var cols := [Color(1, 0.35, 0.4), Color(1, 0.8, 0.25), Color(0.4, 0.9, 0.45), Color(0.35, 0.6, 1.0), Color(0.75, 0.45, 1.0)]
	for i in cols.size():
		var a := i * TAU / cols.size()
		part(root, sphere(0.11, 8, 5), mat(cols[i], 1.5, false), Vector3(cos(a) * 0.22, sin(a * 2.0) * 0.06, sin(a) * 0.22))
	part(root, sphere(0.12, 8, 5), mat(Color(1, 1, 1), 2.5, false), Vector3.ZERO)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.8, 1.0)
	l.light_energy = 0.8
	l.omni_range = 3.0
	root.add_child(l)
	return root


static func moonstone() -> Node3D:
	var root := Node3D.new()
	part(root, sphere(0.45, 4, 2), mat(Color(0.55, 0.65, 1.0), 2.5, false), Vector3.ZERO)
	part(root, sphere(0.3, 4, 2), mat(Color(0.85, 0.9, 1.0), 3.0, false), Vector3.ZERO, Vector3(0, PI / 4, 0))
	var l := OmniLight3D.new()
	l.light_color = Color(0.6, 0.7, 1.0)
	l.light_energy = 2.5
	l.omni_range = 7.0
	root.add_child(l)
	return root


## A small flower head (five petals around a centre) at stem height, for MultiMesh.
static func flower_head() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y := 0.42
	var c := Vector3(0, y, 0)
	for i in 5:
		var a := i * TAU / 5.0
		var p1 := c + Vector3(cos(a - 0.35), 0.03, sin(a - 0.35)) * 0.16
		var p2 := c + Vector3(cos(a + 0.35), 0.03, sin(a + 0.35)) * 0.16
		var tip := c + Vector3(cos(a), 0.05, sin(a)) * 0.22
		for v in [c, p1, tip, c, tip, p2]:
			st.set_color(Color.WHITE)
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	for i in 6:
		var a := i * TAU / 6.0
		var b := (i + 1) * TAU / 6.0
		for v in [c + Vector3(0, 0.06, 0), c + Vector3(cos(a), 0.05, sin(a)) * 0.06 + Vector3(0, 0.0, 0), c + Vector3(cos(b), 0.05, sin(b)) * 0.06]:
			st.set_color(Color(1.0, 0.85, 0.3))
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	return st.commit()



## Recolour a freshly built enemy into an icy "frost" variant.
static func tint(node: Node, col: Color, amount: float) -> void:
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var mt = mi.material_override
		if mt is ShaderMaterial and mt.get_shader_parameter("albedo") is Color:
			var c: Color = mt.get_shader_parameter("albedo")
			var e: float = mt.get_shader_parameter("emission_strength")
			mi.material_override = mat(c.lerp(col, amount), maxf(e, 0.15))


static func frostify(node: Node) -> void:
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var mt = mi.material_override
		if mt is ShaderMaterial and mt.get_shader_parameter("albedo") is Color:
			var c: Color = mt.get_shader_parameter("albedo")
			var e: float = mt.get_shader_parameter("emission_strength")
			mi.material_override = mat(c.lerp(Color(0.82, 0.92, 1.0), 0.6), e)
