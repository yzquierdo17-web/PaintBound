class_name Critters
## Cute anime-style animal models. Each returns {"root", "body", plus animation pivots}.


static func m(c: Color, e := 0.0, o := true) -> Material:
	return Models.mat(c, e, o)


static func _eyes(parent: Node3D, pos: Vector3, spread: float, iris: Color, size: float, rot := 0.35) -> Array:
	var out := []
	for side in [-1.0, 1.0]:
		out.append(Models.anime_eye(parent, pos + Vector3(side * spread, 0, 0), side, iris, size, rot))
	return out


static func chicken(runaway := false) -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var white := Color(0.98, 0.97, 0.94)
	Models.part(body, Models.sphere(0.26, 12, 7), m(white), Vector3(0, 0.38, 0), Vector3.ZERO, Vector3(1, 0.95, 1.15))
	Models.spike(body, Vector3(0, 0.45, -0.22), Vector3(0, 0.7, -1), 0.12, 0.22, m(white))
	var head := Node3D.new()
	head.position = Vector3(0, 0.66, 0.16)
	body.add_child(head)
	Models.part(head, Models.sphere(0.16, 10, 6), m(white), Vector3.ZERO)
	for i in 3:
		Models.spike(head, Vector3(0, 0.12, -0.05 + i * 0.06), Vector3(0, 1, 0.1), 0.04, 0.1, m(Color(0.95, 0.2, 0.2)))
	Models.spike(head, Vector3(0, -0.02, 0.14), Vector3(0, -0.1, 1), 0.05, 0.12, m(Color(1.0, 0.7, 0.15)))
	Models.part(head, Models.sphere(0.04), m(Color(0.95, 0.25, 0.25)), Vector3(0, -0.1, 0.13))
	var eyes := _eyes(head, Vector3(0, 0.03, 0.12), 0.08, Color(0.2, 0.15, 0.1), 0.42, 0.6)
	var legs := []
	for side in [-1.0, 1.0]:
		var leg := Node3D.new()
		leg.position = Vector3(side * 0.09, 0.2, 0)
		body.add_child(leg)
		Models.part(leg, Models.cyl(0.025, 0.025, 0.22, 6), m(Color(1.0, 0.7, 0.15)), Vector3(0, -0.1, 0))
		legs.append(leg)
	var wings := []
	for side in [-1.0, 1.0]:
		var wp := Node3D.new()
		wp.position = Vector3(side * 0.24, 0.42, 0)
		body.add_child(wp)
		Models.part(wp, Models.sphere(0.14, 8, 5), m(white.darkened(0.06)), Vector3(side * 0.02, 0, 0), Vector3.ZERO, Vector3(0.4, 0.8, 1.2))
		wings.append(wp)
	if runaway:
		Models.part(body, Models.cyl(0.15, 0.17, 0.07, 10), m(Color(0.9, 0.15, 0.2)), Vector3(0, 0.55, 0.1), Vector3(0.4, 0, 0))
		Models.spike(body, Vector3(0, 0.55, -0.05), Vector3(0.3, -0.2, -1), 0.05, 0.2, m(Color(0.9, 0.15, 0.2)))
	return {"root": root, "body": body, "head": head, "eyes": eyes, "legs": legs, "wings": wings}


static func cow() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var white := Color(0.97, 0.96, 0.94)
	var dark := Color(0.22, 0.2, 0.24)
	Models.part(body, Models.capsule(0.45, 1.5), m(white), Vector3(0, 0.85, 0), Vector3(PI / 2, 0, 0))
	for sp in [Vector3(0.3, 1.0, 0.2), Vector3(-0.32, 0.9, -0.3), Vector3(0.1, 1.25, -0.4), Vector3(-0.2, 1.2, 0.35)]:
		Models.part(body, Models.sphere(0.2, 8, 5), m(dark, 0.0, false), sp, Vector3.ZERO, Vector3(1.2, 0.8, 1.2))
	var legs := []
	for lx in [-0.25, 0.25]:
		for lz in [-0.45, 0.45]:
			var leg := Node3D.new()
			leg.position = Vector3(lx, 0.5, lz)
			body.add_child(leg)
			Models.part(leg, Models.cyl(0.09, 0.08, 0.5, 8), m(white), Vector3(0, -0.22, 0))
			Models.part(leg, Models.cyl(0.09, 0.09, 0.1, 8), m(dark), Vector3(0, -0.45, 0))
			legs.append(leg)
	var head := Node3D.new()
	head.position = Vector3(0, 1.15, 0.85)
	body.add_child(head)
	Models.part(head, Models.sphere(0.32, 12, 7), m(white), Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.95, 1))
	Models.part(head, Models.sphere(0.2, 10, 6), m(Color(1.0, 0.72, 0.75)), Vector3(0, -0.12, 0.22), Vector3.ZERO, Vector3(1.2, 0.8, 0.8))
	for side in [-1.0, 1.0]:
		Models.part(head, Models.sphere(0.025), m(dark, 0.0, false), Vector3(side * 0.07, -0.1, 0.38))
		Models.spike(head, Vector3(side * 0.18, 0.22, -0.05), Vector3(side * 0.6, 1, 0), 0.05, 0.16, m(Color(0.95, 0.9, 0.75)))
		Models.part(head, Models.sphere(0.1, 8, 5), m(white), Vector3(side * 0.33, 0.08, -0.02), Vector3(0, 0, side * 0.5), Vector3(1.4, 0.5, 0.7))
	var eyes := _eyes(head, Vector3(0, 0.08, 0.27), 0.13, Color(0.35, 0.22, 0.12), 0.75)
	Models.part(head, Models.cyl(0.07, 0.07, 0.08, 8), m(Color(1.0, 0.8, 0.25), 0.4), Vector3(0, -0.36, 0.08))
	var tail := Node3D.new()
	tail.position = Vector3(0, 1.0, -0.88)
	body.add_child(tail)
	Models.part(tail, Models.cyl(0.03, 0.03, 0.5, 6), m(white), Vector3(0, -0.22, 0))
	Models.part(tail, Models.sphere(0.07), m(dark), Vector3(0, -0.48, 0))
	return {"root": root, "body": body, "head": head, "eyes": eyes, "legs": legs, "tail": tail}


static func rabbit() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var fur := Color(0.92, 0.88, 0.82) if randf() < 0.5 else Color(0.72, 0.55, 0.4)
	Models.part(body, Models.sphere(0.22, 10, 6), m(fur), Vector3(0, 0.22, -0.05), Vector3.ZERO, Vector3(1, 0.9, 1.2))
	var head := Node3D.new()
	head.position = Vector3(0, 0.42, 0.16)
	body.add_child(head)
	Models.part(head, Models.sphere(0.16, 10, 6), m(fur), Vector3.ZERO)
	for side in [-1.0, 1.0]:
		var ear := Models.part(head, Models.capsule(0.05, 0.36), m(fur), Vector3(side * 0.07, 0.24, -0.04), Vector3(-0.25, 0, side * 0.15))
		Models.part(ear, Models.capsule(0.025, 0.25), m(Color(1.0, 0.7, 0.75), 0.0, false), Vector3(0, 0, 0.03))
	Models.part(head, Models.sphere(0.025), m(Color(1.0, 0.5, 0.6), 0.0, false), Vector3(0, -0.02, 0.16))
	var eyes := _eyes(head, Vector3(0, 0.02, 0.12), 0.07, Color(0.25, 0.15, 0.1), 0.4, 0.6)
	Models.part(body, Models.sphere(0.08, 8, 5), m(Color.WHITE), Vector3(0, 0.28, -0.32))
	return {"root": root, "body": body, "head": head, "eyes": eyes}


static func duck(baby := false) -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var s := 0.55 if baby else 1.0
	var col := Color(1.0, 0.88, 0.3) if baby else Color(0.96, 0.95, 0.92)
	Models.part(body, Models.sphere(0.24 * s, 10, 6), m(col), Vector3(0, 0.08, 0), Vector3.ZERO, Vector3(1, 0.75, 1.3))
	Models.spike(body, Vector3(0, 0.12 * s, -0.25 * s), Vector3(0, 0.8, -1), 0.08 * s, 0.14 * s, m(col))
	var head := Node3D.new()
	head.position = Vector3(0, 0.32 * s, 0.18 * s)
	body.add_child(head)
	Models.part(head, Models.sphere(0.14 * s, 10, 6), m(col if baby else Color(0.25, 0.6, 0.4)), Vector3.ZERO)
	Models.part(head, Models.sphere(0.07 * s, 8, 4), m(Color(1.0, 0.6, 0.15)), Vector3(0, -0.03 * s, 0.13 * s), Vector3.ZERO, Vector3(1.2, 0.5, 1.4))
	var eyes := _eyes(head, Vector3(0, 0.03 * s, 0.11 * s), 0.07 * s, Color(0.1, 0.1, 0.15), 0.35 * s, 0.6)
	return {"root": root, "body": body, "head": head, "eyes": eyes}


static func butterfly() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var cols := [Color(1.0, 0.6, 0.2), Color(0.5, 0.7, 1.0), Color(1.0, 0.75, 0.9), Color(1.0, 0.95, 0.4), Color(0.7, 0.5, 1.0)]
	var c: Color = cols[randi() % cols.size()]
	Models.part(body, Models.capsule(0.025, 0.16), m(Color(0.2, 0.15, 0.2), 0.0, false), Vector3.ZERO, Vector3(PI / 2, 0, 0))
	var wings := []
	for side in [-1.0, 1.0]:
		var wp := Node3D.new()
		body.add_child(wp)
		var wm := StandardMaterial3D.new()
		wm.albedo_color = c
		wm.cull_mode = BaseMaterial3D.CULL_DISABLED
		wm.emission_enabled = true
		wm.emission = c
		wm.emission_energy_multiplier = 0.3
		Models.part(wp, Models.sphere(0.09, 8, 4), wm, Vector3(side * 0.09, 0, 0.03), Vector3.ZERO, Vector3(1.0, 0.08, 1.0))
		Models.part(wp, Models.sphere(0.06, 8, 4), wm, Vector3(side * 0.07, 0, -0.07), Vector3.ZERO, Vector3(1.0, 0.08, 1.0))
		wings.append(wp)
	return {"root": root, "body": body, "wings": wings}


static func bird() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var c: Color = [Color(0.35, 0.55, 0.95), Color(0.95, 0.5, 0.3), Color(0.55, 0.45, 0.35)][randi() % 3]
	Models.part(body, Models.sphere(0.13, 8, 5), m(c), Vector3(0, 0.14, 0), Vector3.ZERO, Vector3(1, 0.9, 1.3))
	Models.part(body, Models.sphere(0.09, 8, 5), m(c.lightened(0.1)), Vector3(0, 0.26, 0.1))
	Models.spike(body, Vector3(0, 0.25, 0.18), Vector3(0, 0, 1), 0.025, 0.08, m(Color(1.0, 0.75, 0.2)))
	Models.part(body, Models.sphere(0.07, 6, 4), m(Color(1.0, 0.95, 0.85)), Vector3(0, 0.1, 0.08), Vector3.ZERO, Vector3(1, 0.8, 1))
	var eyes := _eyes(body, Vector3(0, 0.28, 0.17), 0.045, Color(0.05, 0.05, 0.1), 0.22, 0.7)
	var wings := []
	for side in [-1.0, 1.0]:
		var wp := Node3D.new()
		wp.position = Vector3(side * 0.1, 0.18, 0)
		body.add_child(wp)
		Models.part(wp, Models.sphere(0.1, 6, 4), m(c.darkened(0.15)), Vector3(side * 0.08, 0, -0.02), Vector3.ZERO, Vector3(1.2, 0.2, 0.8))
		wings.append(wp)
	return {"root": root, "body": body, "eyes": eyes, "wings": wings}


static func frog() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var g := Color(0.4, 0.78, 0.35)
	Models.part(body, Models.sphere(0.22, 10, 6), m(g), Vector3(0, 0.15, 0), Vector3.ZERO, Vector3(1.1, 0.7, 1.0))
	Models.part(body, Models.sphere(0.15, 8, 5), m(Color(0.95, 0.95, 0.75)), Vector3(0, 0.1, 0.1), Vector3.ZERO, Vector3(1.1, 0.6, 0.8))
	var eyes := []
	for side in [-1.0, 1.0]:
		Models.part(body, Models.sphere(0.08, 8, 5), m(g), Vector3(side * 0.1, 0.3, 0.08))
		eyes.append(Models.anime_eye(body, Vector3(side * 0.1, 0.32, 0.15), side, Color(0.2, 0.15, 0.1), 0.38, 0.4))
	for side in [-1.0, 1.0]:
		Models.part(body, Models.sphere(0.08, 6, 4), m(g.darkened(0.1)), Vector3(side * 0.2, 0.05, -0.08), Vector3.ZERO, Vector3(0.8, 0.5, 1.4))
	Models.part(body, Models.box(Vector3(0.14, 0.015, 0.02)), m(Color(0.2, 0.35, 0.15), 0.0, false), Vector3(0, 0.14, 0.23))
	return {"root": root, "body": body, "eyes": eyes}


static func deer() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var brown := Color(0.72, 0.48, 0.3)
	Models.part(body, Models.capsule(0.28, 1.1), m(brown), Vector3(0, 1.0, 0), Vector3(PI / 2, 0, 0))
	for sp in [Vector3(0.15, 1.18, 0.1), Vector3(-0.12, 1.2, -0.2), Vector3(0.05, 1.22, 0.3)]:
		Models.part(body, Models.sphere(0.04), m(Color(0.98, 0.95, 0.88), 0.0, false), sp)
	var legs := []
	for lx in [-0.15, 0.15]:
		for lz in [-0.35, 0.35]:
			var leg := Node3D.new()
			leg.position = Vector3(lx, 0.8, lz)
			body.add_child(leg)
			Models.part(leg, Models.cyl(0.045, 0.035, 0.8, 6), m(brown.darkened(0.1)), Vector3(0, -0.4, 0))
			legs.append(leg)
	var head := Node3D.new()
	head.position = Vector3(0, 1.55, 0.55)
	body.add_child(head)
	Models.part(body, Models.cyl(0.1, 0.14, 0.55, 8), m(brown), Vector3(0, 1.3, 0.45), Vector3(0.6, 0, 0))
	Models.part(head, Models.sphere(0.18, 10, 6), m(brown), Vector3.ZERO, Vector3.ZERO, Vector3(0.9, 0.9, 1.2))
	Models.part(head, Models.sphere(0.04), m(Color(0.15, 0.1, 0.1), 0.0, false), Vector3(0, -0.03, 0.22))
	for side in [-1.0, 1.0]:
		Models.part(head, Models.sphere(0.07, 8, 5), m(brown), Vector3(side * 0.16, 0.12, -0.05), Vector3(0, 0, side * 0.5), Vector3(1.6, 0.6, 0.6))
		Models.spike(head, Vector3(side * 0.07, 0.15, -0.02), Vector3(side * 0.4, 1, -0.2), 0.025, 0.3, m(Color(0.88, 0.8, 0.65)))
		Models.spike(head, Vector3(side * 0.12, 0.3, -0.06), Vector3(side * 0.6, 0.6, 0.4), 0.018, 0.14, m(Color(0.88, 0.8, 0.65)))
	var eyes := _eyes(head, Vector3(0, 0.04, 0.15), 0.08, Color(0.25, 0.15, 0.1), 0.45, 0.6)
	Models.part(body, Models.sphere(0.08), m(Color.WHITE), Vector3(0, 1.1, -0.68))
	return {"root": root, "body": body, "head": head, "eyes": eyes, "legs": legs}


## Biscuit, the village dog (shiba-like).
static func dog() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var fur := Color(0.92, 0.6, 0.3)
	var cream := Color(1.0, 0.95, 0.85)
	Models.part(body, Models.capsule(0.2, 0.75), m(fur), Vector3(0, 0.42, 0), Vector3(PI / 2, 0, 0))
	Models.part(body, Models.sphere(0.16, 8, 5), m(cream), Vector3(0, 0.38, 0.22), Vector3.ZERO, Vector3(1, 1, 0.8))
	var legs := []
	for lx in [-0.11, 0.11]:
		for lz in [-0.22, 0.22]:
			var leg := Node3D.new()
			leg.position = Vector3(lx, 0.3, lz)
			body.add_child(leg)
			Models.part(leg, Models.cyl(0.055, 0.05, 0.3, 6), m(fur), Vector3(0, -0.14, 0))
			Models.part(leg, Models.sphere(0.06, 6, 4), m(cream), Vector3(0, -0.29, 0.02))
			legs.append(leg)
	var head := Node3D.new()
	head.position = Vector3(0, 0.72, 0.36)
	body.add_child(head)
	Models.part(head, Models.sphere(0.2, 12, 7), m(fur), Vector3.ZERO)
	Models.part(head, Models.sphere(0.11, 8, 5), m(cream), Vector3(0, -0.07, 0.15), Vector3.ZERO, Vector3(1.1, 0.8, 1.0))
	Models.part(head, Models.sphere(0.035), m(Color(0.1, 0.08, 0.08), 0.0, false), Vector3(0, -0.03, 0.26))
	for side in [-1.0, 1.0]:
		Models.spike(head, Vector3(side * 0.11, 0.13, -0.02), Vector3(side * 0.35, 1, 0.1), 0.07, 0.16, m(fur))
		Models.part(head, Models.sphere(0.04), m(Color(1.0, 0.55, 0.6), 0.2, false), Vector3(side * 0.13, -0.05, 0.14))
	var eyes := _eyes(head, Vector3(0, 0.04, 0.16), 0.08, Color(0.15, 0.1, 0.08), 0.42, 0.5)
	var tail := Node3D.new()
	tail.position = Vector3(0, 0.6, -0.36)
	body.add_child(tail)
	Models.part(tail, Models.sphere(0.1, 8, 5), m(fur), Vector3(0, 0.08, 0.02), Vector3.ZERO, Vector3(0.8, 1.2, 0.8))
	Models.part(tail, Models.sphere(0.07, 8, 5), m(cream), Vector3(0, 0.18, 0.06))
	Models.part(body, Models.cyl(0.13, 0.14, 0.05, 10), m(Color(0.85, 0.2, 0.25)), Vector3(0, 0.56, 0.3), Vector3(0.9, 0, 0))
	return {"root": root, "body": body, "head": head, "eyes": eyes, "legs": legs, "tail": tail}


static func fish() -> Node3D:
	var root := Node3D.new()
	var c := Color(1.0, 0.55, 0.25) if randf() < 0.5 else Color(0.5, 0.7, 1.0)
	Models.part(root, Models.sphere(0.16, 8, 5), m(c, 0.2), Vector3.ZERO, Vector3.ZERO, Vector3(0.6, 0.9, 1.6))
	var pr := PrismMesh.new()
	pr.size = Vector3(0.25, 0.2, 0.04)
	Models.part(root, pr, m(c.lightened(0.2)), Vector3(0, 0, -0.3), Vector3(PI / 2, PI / 2, 0))
	return root


static func lily_pad() -> Node3D:
	var root := Node3D.new()
	Models.part(root, Models.cyl(0.42, 0.42, 0.03, 12), m(Color(0.3, 0.62, 0.3)), Vector3.ZERO)
	if randf() < 0.4:
		for i in 5:
			var a := i * TAU / 5.0
			Models.spike(root, Vector3(0, 0.03, 0), Vector3(cos(a), 0.9, sin(a)), 0.05, 0.14, m(Color(1.0, 0.75, 0.85)))
		Models.part(root, Models.sphere(0.04), m(Color(1.0, 0.85, 0.3), 0.4), Vector3(0, 0.08, 0))
	return root


## Small heart that floats up (petting, happy animals).
static func emote_heart() -> Node3D:
	var h := Models.heart()
	h.scale = Vector3.ONE * 0.6
	return h



## Dapple the horse: dappled coat, cream mane, red saddle.
static func horse() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var coat := Color(0.62, 0.45, 0.32)
	var mane := Color(0.95, 0.9, 0.78)
	Models.part(body, Models.capsule(0.42, 1.7), m(coat), Vector3(0, 1.05, 0), Vector3(PI / 2, 0, 0))
	for sp in [Vector3(0.3, 1.2, -0.3), Vector3(-0.32, 1.1, 0.2), Vector3(0.25, 1.0, 0.45), Vector3(-0.2, 1.3, -0.55)]:
		Models.part(body, Models.sphere(0.09, 6, 4), m(coat.lightened(0.35), 0.0, false), sp, Vector3.ZERO, Vector3(1, 0.6, 1))
	Models.part(body, Models.box(Vector3(0.75, 0.12, 0.7)), m(Color(0.75, 0.2, 0.2)), Vector3(0, 1.48, -0.05))
	Models.part(body, Models.box(Vector3(0.8, 0.05, 0.75)), m(Color(1.0, 0.8, 0.3)), Vector3(0, 1.42, -0.05))
	var legs := []
	for lx in [-0.22, 0.22]:
		for lz in [-0.55, 0.55]:
			var leg := Node3D.new()
			leg.position = Vector3(lx, 0.85, lz)
			body.add_child(leg)
			Models.part(leg, Models.cyl(0.09, 0.07, 0.8, 8), m(coat), Vector3(0, -0.4, 0))
			Models.part(leg, Models.cyl(0.09, 0.1, 0.12, 8), m(Color(0.25, 0.2, 0.2)), Vector3(0, -0.8, 0))
			Models.part(leg, Models.cyl(0.095, 0.095, 0.12, 8), m(mane), Vector3(0, -0.68, 0))
			legs.append(leg)
	var neck := Node3D.new()
	neck.position = Vector3(0, 1.3, 0.75)
	body.add_child(neck)
	Models.part(neck, Models.cyl(0.2, 0.28, 0.8, 10), m(coat), Vector3(0, 0.3, 0.12), Vector3(-0.5, 0, 0))
	for i in 4:
		Models.spike(neck, Vector3(0, 0.15 + i * 0.16, -0.08 - i * 0.04), Vector3(0, 0.3, -1), 0.08, 0.25, m(mane))
	var head := Node3D.new()
	head.position = Vector3(0, 0.72, 0.38)
	neck.add_child(head)
	Models.part(head, Models.capsule(0.17, 0.62), m(coat), Vector3(0, -0.05, 0.12), Vector3(PI / 2 - 0.35, 0, 0))
	Models.part(head, Models.sphere(0.15, 8, 5), m(coat.lightened(0.25)), Vector3(0, -0.15, 0.38))
	Models.part(head, Models.box(Vector3(0.05, 0.25, 0.04)), m(Color.WHITE, 0.0, false), Vector3(0, 0.05, 0.27), Vector3(0.4, 0, 0))
	for side in [-1.0, 1.0]:
		Models.spike(head, Vector3(side * 0.08, 0.18, -0.08), Vector3(side * 0.2, 1, -0.2), 0.05, 0.18, m(coat))
	var eyes := _eyes(head, Vector3(0, 0.05, 0.16), 0.13, Color(0.3, 0.2, 0.1), 0.5, 1.0)
	var tail := Node3D.new()
	tail.position = Vector3(0, 1.2, -0.95)
	body.add_child(tail)
	Models.spike(tail, Vector3.ZERO, Vector3(0, -1, -0.4), 0.13, 0.75, m(mane))
	return {"root": root, "body": body, "legs": legs, "head": head, "tail": tail, "eyes": eyes}
