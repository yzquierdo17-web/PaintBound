class_name Monsters
## Models for the second wave of enemies (cel-shaded, anime eyes, ink outlines).


static func m(c: Color, e := 0.0, o := true) -> Material:
	return Models.mat(c, e, o)


## Club-swinging blighted ogre.
static func brute() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var skin := Color(0.5, 0.58, 0.52)
	var hide := Color(0.45, 0.32, 0.25)
	for lx in [-0.28, 0.28]:
		Models.part(body, Models.capsule(0.2, 0.75), m(skin.darkened(0.1)), Vector3(lx, 0.38, 0))
	Models.part(body, Models.sphere(0.72, 14, 8), m(skin), Vector3(0, 1.25, 0), Vector3.ZERO, Vector3(1.0, 0.95, 0.85))
	Models.part(body, Models.sphere(0.5, 12, 6), m(skin.lightened(0.15)), Vector3(0, 1.1, 0.3), Vector3.ZERO, Vector3(1, 0.9, 0.6))
	Models.part(body, Models.cyl(0.72, 0.68, 0.3, 14), m(hide), Vector3(0, 0.82, 0))
	var head := Node3D.new()
	head.position = Vector3(0, 2.0, 0.15)
	body.add_child(head)
	Models.part(head, Models.sphere(0.36, 12, 7), m(skin), Vector3.ZERO)
	Models.spike(head, Vector3(0, 0.28, 0.05), Vector3(0, 1, 0.3), 0.08, 0.3, m(Color(0.95, 0.9, 0.75)))
	for side in [-1.0, 1.0]:
		Models.anime_eye(head, Vector3(side * 0.13, 0.04, 0.3), side, Color(1.0, 0.3, 0.2), 0.7)
		Models.part(head, Models.box(Vector3(0.16, 0.04, 0.04)), m(Color(0.15, 0.2, 0.15), 0.0, false), Vector3(side * 0.13, 0.16, 0.33), Vector3(0, 0, side * 0.5))
		Models.spike(head, Vector3(side * 0.12, -0.17, 0.27), Vector3(0, 1, 0.2), 0.035, 0.1, m(Color.WHITE))
	var arm := Node3D.new()
	arm.position = Vector3(-0.75, 1.55, 0)
	body.add_child(arm)
	Models.part(arm, Models.capsule(0.17, 0.8), m(skin), Vector3(0, -0.35, 0))
	var club := Node3D.new()
	club.position = Vector3(0, -0.75, 0.1)
	arm.add_child(club)
	Models.part(club, Models.cyl(0.08, 0.2, 1.2, 8), m(Color(0.55, 0.38, 0.22)), Vector3(0, 0, 0.55), Vector3(PI / 2, 0, 0))
	for i in 3:
		Models.spike(club, Vector3(0, 0.12, 0.8 + i * 0.15), Vector3(0, 1, 0), 0.04, 0.12, m(Color(0.8, 0.8, 0.85)))
	var arm2 := Node3D.new()
	arm2.position = Vector3(0.75, 1.55, 0)
	body.add_child(arm2)
	Models.part(arm2, Models.capsule(0.17, 0.8), m(skin), Vector3(0, -0.35, 0))
	root.scale = Vector3.ONE * 1.1
	return {"root": root, "body": body, "head": head, "arm": arm, "club": club}


## Rolling spiked ball.
static func spiker() -> Dictionary:
	var root := Node3D.new()
	var ball := Node3D.new()
	ball.position.y = 0.55
	root.add_child(ball)
	Models.part(ball, Models.sphere(0.42, 12, 7), m(Color(0.4, 0.35, 0.5)), Vector3.ZERO)
	var spikes := Node3D.new()
	ball.add_child(spikes)
	var dirs := [Vector3.UP, Vector3.DOWN, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK,
		Vector3(1, 1, 0), Vector3(-1, 1, 0), Vector3(0, 1, 1), Vector3(0, 1, -1), Vector3(1, -1, 0), Vector3(-1, -1, 0), Vector3(0, -1, 1), Vector3(0, -1, -1)]
	for d in dirs:
		Models.spike(spikes, d.normalized() * 0.35, d, 0.1, 0.32, m(Color(0.9, 0.88, 0.8)))
	var eyes := []
	for side in [-1.0, 1.0]:
		eyes.append(Models.anime_eye(ball, Vector3(side * 0.14, 0.08, 0.37), side, Color(1.0, 0.75, 0.2), 0.6))
	return {"root": root, "ball": ball, "spikes": spikes, "eyes": eyes}


## Ink beetle with a glowing fuse on its back.
static func inkbug() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var shell := Color(0.38, 0.22, 0.55)
	Models.part(body, Models.sphere(0.35, 12, 7), m(shell), Vector3(0, 0.3, 0), Vector3.ZERO, Vector3(1, 0.7, 1.2))
	Models.part(body, Models.box(Vector3(0.03, 0.02, 0.75)), m(Color(0.15, 0.08, 0.2), 0.0, false), Vector3(0, 0.55, 0))
	for i in 3:
		Models.part(body, Models.sphere(0.06), m(Color(0.9, 0.5, 1.0), 0.6, false), Vector3(0.15 if i % 2 == 0 else -0.15, 0.5, -0.2 + i * 0.18))
	var head := Models.part(body, Models.sphere(0.18, 10, 6), m(Color(0.2, 0.15, 0.25)), Vector3(0, 0.25, 0.38))
	for side in [-1.0, 1.0]:
		Models.anime_eye(body, Vector3(side * 0.08, 0.3, 0.52), side, Color(1.0, 0.8, 0.2), 0.45)
		Models.spike(body, Vector3(side * 0.06, 0.38, 0.45), Vector3(side * 0.4, 1, 0.6), 0.02, 0.2, m(Color(0.2, 0.15, 0.25)))
	var fuse := Models.part(body, Models.sphere(0.08), m(Color(1.0, 0.6, 0.2), 3.0, false), Vector3(0, 0.62, -0.2))
	for side in [-1.0, 1.0]:
		for i in 3:
			Models.part(body, Models.box(Vector3(0.25, 0.04, 0.04)), m(Color(0.2, 0.15, 0.25)), Vector3(side * 0.35, 0.12, -0.2 + i * 0.2), Vector3(0, 0, side * -0.5))
	return {"root": root, "body": body, "fuse": fuse, "head": head}


## Smudge Mage: a floating hooded caster with an ink-orb staff.
static func mage() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var robe := Color(0.25, 0.22, 0.4)
	Models.part(body, Models.cyl(0.18, 0.55, 1.2, 12), m(robe), Vector3(0, 0.8, 0))
	Models.part(body, Models.cyl(0.56, 0.58, 0.08, 12), m(Color(0.95, 0.8, 0.3), 0.3), Vector3(0, 0.24, 0))
	var head := Node3D.new()
	head.position = Vector3(0, 1.6, 0)
	body.add_child(head)
	Models.part(head, Models.sphere(0.3, 12, 7), m(Color(0.1, 0.08, 0.15)), Vector3.ZERO)
	Models.spike(head, Vector3(0, 0.15, -0.05), Vector3(0, 1, -0.5), 0.3, 0.55, m(robe))
	for side in [-1.0, 1.0]:
		Models.part(head, Models.sphere(0.06, 8, 5), m(Color(0.6, 1.0, 0.9), 3.0, false), Vector3(side * 0.1, 0.0, 0.25), Vector3.ZERO, Vector3(1.4, 0.8, 0.5))
	var staff := Node3D.new()
	staff.position = Vector3(0.45, 1.0, 0.15)
	body.add_child(staff)
	Models.part(staff, Models.cyl(0.035, 0.035, 1.5, 6), m(Color(0.45, 0.3, 0.2)), Vector3(0, 0.2, 0))
	var orb := Models.part(staff, Models.sphere(0.14), m(Color(0.4, 1.0, 0.8), 2.5, false), Vector3(0, 1.0, 0))
	return {"root": root, "body": body, "head": head, "staff": staff, "orb": orb}


## Spitter: an octopus-like river creature with a snout.
static func spitter() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var c := Color(0.95, 0.45, 0.4)
	Models.part(body, Models.sphere(0.42, 12, 7), m(c), Vector3(0, 0.45, 0), Vector3.ZERO, Vector3(1, 1.1, 1))
	Models.part(body, Models.cyl(0.14, 0.12, 0.35, 10), m(c.darkened(0.1)), Vector3(0, 0.4, 0.45), Vector3(PI / 2, 0, 0))
	Models.part(body, Models.cyl(0.1, 0.1, 0.05, 10), m(Color(0.2, 0.05, 0.05), 0.0, false), Vector3(0, 0.4, 0.63), Vector3(PI / 2, 0, 0))
	for side in [-1.0, 1.0]:
		Models.anime_eye(body, Vector3(side * 0.17, 0.62, 0.32), side, Color(0.2, 0.2, 0.4), 0.7)
	for i in 5:
		var a := i * TAU / 5.0
		Models.spike(body, Vector3(cos(a) * 0.3, 0.1, sin(a) * 0.3), Vector3(cos(a), -0.6, sin(a)), 0.08, 0.3, m(c.darkened(0.15)))
	return {"root": root, "body": body}


## Dangler: a fat spider on a silk thread.
static func dangler() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var c := Color(0.3, 0.25, 0.38)
	Models.part(body, Models.sphere(0.38, 12, 7), m(c), Vector3(0, 0.1, -0.15), Vector3.ZERO, Vector3(1, 0.9, 1.1))
	Models.part(body, Models.sphere(0.12), m(Color(0.95, 0.3, 0.4), 0.8, false), Vector3(0, 0.38, -0.2))
	Models.part(body, Models.sphere(0.22, 10, 6), m(c.lightened(0.1)), Vector3(0, 0.0, 0.3))
	for side in [-1.0, 1.0]:
		Models.anime_eye(body, Vector3(side * 0.08, 0.05, 0.48), side, Color(1.0, 0.25, 0.2), 0.45)
		for i in 4:
			var leg := Node3D.new()
			leg.position = Vector3(side * 0.25, 0.05, 0.15 - i * 0.15)
			leg.rotation.y = side * (0.4 - i * 0.25)
			body.add_child(leg)
			Models.part(leg, Models.cyl(0.03, 0.03, 0.5, 5), m(c.darkened(0.2)), Vector3(side * 0.22, 0.12, 0), Vector3(0, 0, side * -1.1))
			Models.part(leg, Models.cyl(0.025, 0.015, 0.45, 5), m(c.darkened(0.2)), Vector3(side * 0.5, -0.1, 0), Vector3(0, 0, side * 0.5))
	var thread := Models.part(root, Models.box(Vector3(0.02, 1.0, 0.02)), m(Color(0.95, 0.95, 1.0), 0.5, false), Vector3(0, 0.5, 0))
	return {"root": root, "body": body, "thread": thread}


## Mimic: a chest that grows teeth.
static func mimic() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var wood := m(Color(0.6, 0.38, 0.2))
	var gold := m(Color(1.0, 0.78, 0.25), 0.3)
	Models.part(body, Models.box(Vector3(1.1, 0.6, 0.75)), wood, Vector3(0, 0.3, 0))
	Models.part(body, Models.box(Vector3(1.14, 0.08, 0.79)), gold, Vector3(0, 0.56, 0))
	var lid := Node3D.new()
	lid.position = Vector3(0, 0.6, -0.37)
	body.add_child(lid)
	Models.part(lid, Models.box(Vector3(1.1, 0.3, 0.75)), wood, Vector3(0, 0.15, 0.37))
	Models.part(lid, Models.box(Vector3(0.18, 0.2, 0.06)), gold, Vector3(0, 0.0, 0.76))
	var teeth := Node3D.new()
	body.add_child(teeth)
	for i in 6:
		Models.spike(teeth, Vector3(-0.45 + i * 0.18, 0.6, 0.35), Vector3(0, 1, 0), 0.05, 0.14, m(Color.WHITE))
		Models.spike(lid, Vector3(-0.45 + i * 0.18, 0.0, 0.72), Vector3(0, -1, 0), 0.05, 0.14, m(Color.WHITE))
	Models.part(teeth, Models.box(Vector3(0.3, 0.04, 0.4)), m(Color(0.9, 0.3, 0.4)), Vector3(0, 0.6, 0.1), Vector3(-0.2, 0, 0))
	var eyes := []
	for side in [-1.0, 1.0]:
		eyes.append(Models.anime_eye(lid, Vector3(side * 0.25, 0.22, 0.76), side, Color(1.0, 0.2, 0.3), 0.6, 0.0))
	teeth.visible = false
	for e in eyes:
		e.visible = false
	return {"root": root, "body": body, "lid": lid, "teeth": teeth, "eyes": eyes}


## Grayfang wolf.
static func wolf() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var fur := Color(0.5, 0.5, 0.58)
	Models.part(body, Models.capsule(0.26, 1.0), m(fur), Vector3(0, 0.6, 0), Vector3(PI / 2, 0, 0))
	Models.part(body, Models.sphere(0.27, 10, 6), m(fur.lightened(0.2)), Vector3(0, 0.62, 0.32))
	var legs := []
	for lx in [-0.13, 0.13]:
		for lz in [-0.3, 0.3]:
			var leg := Node3D.new()
			leg.position = Vector3(lx, 0.45, lz)
			body.add_child(leg)
			Models.part(leg, Models.cyl(0.06, 0.05, 0.45, 6), m(fur.darkened(0.1)), Vector3(0, -0.22, 0))
			legs.append(leg)
	var head := Node3D.new()
	head.position = Vector3(0, 0.9, 0.55)
	body.add_child(head)
	Models.part(head, Models.sphere(0.22, 10, 6), m(fur), Vector3.ZERO)
	Models.part(head, Models.cyl(0.07, 0.12, 0.28, 8), m(fur.lightened(0.15)), Vector3(0, -0.05, 0.22), Vector3(PI / 2, 0, 0))
	Models.part(head, Models.sphere(0.04), m(Color(0.1, 0.1, 0.12), 0.0, false), Vector3(0, -0.02, 0.36))
	for side in [-1.0, 1.0]:
		Models.spike(head, Vector3(side * 0.12, 0.15, -0.02), Vector3(side * 0.3, 1, 0), 0.07, 0.2, m(fur))
		Models.part(head, Models.sphere(0.04, 8, 5), m(Color(1.0, 0.3, 0.25), 2.5, false), Vector3(side * 0.09, 0.06, 0.17), Vector3.ZERO, Vector3(1.4, 0.7, 0.6))
	var tail := Node3D.new()
	tail.position = Vector3(0, 0.75, -0.6)
	body.add_child(tail)
	Models.spike(tail, Vector3.ZERO, Vector3(0, 0.4, -1), 0.12, 0.5, m(fur))
	return {"root": root, "body": body, "head": head, "legs": legs, "tail": tail}


## Vaun the Unpainter: monochrome robes, a cracked porcelain mask, a huge gray brush.
static func vaun(big := false) -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var robe := Color(0.28, 0.28, 0.32)
	var light := Color(0.85, 0.85, 0.88)
	Models.part(body, Models.cyl(0.22, 0.65, 1.5, 14), m(robe), Vector3(0, 0.75, 0))
	Models.part(body, Models.cyl(0.66, 0.68, 0.08, 14), m(light), Vector3(0, 0.05, 0))
	Models.part(body, Models.cyl(0.25, 0.3, 0.25, 12), m(light), Vector3(0, 1.45, 0))
	for side in [-1.0, 1.0]:
		Models.spike(body, Vector3(side * 0.3, 1.45, 0), Vector3(side, 0.6, -0.2), 0.12, 0.4, m(robe.darkened(0.2)))
	var head := Node3D.new()
	head.position = Vector3(0, 1.85, 0)
	body.add_child(head)
	Models.part(head, Models.sphere(0.3, 14, 8), m(Color(0.92, 0.9, 0.88)), Vector3.ZERO)
	Models.part(head, Models.hemi(0.34), m(Color(0.75, 0.75, 0.8)), Vector3(0, 0.02, -0.03), Vector3(-0.5, 0, 0))
	for x in [-0.22, -0.1, 0.05, 0.18]:
		Models.spike(head, Vector3(x, 0.2, 0.15), Vector3(x, -1, 0.3), 0.07, 0.3, m(Color(0.75, 0.75, 0.8)))
	for side in [-1.0, 1.0]:
		Models.anime_eye(head, Vector3(side * 0.11, -0.02, 0.25), side, Color(0.55, 0.55, 0.6), 0.75)
	Models.part(head, Models.box(Vector3(0.02, 0.25, 0.02)), m(Color(0.2, 0.2, 0.25), 0.0, false), Vector3(0.12, 0.05, 0.3), Vector3(0, 0, 0.3))
	var brush := Node3D.new()
	brush.position = Vector3(0.6, 1.0, 0.2)
	body.add_child(brush)
	Models.part(brush, Models.cyl(0.04, 0.04, 1.9, 8), m(Color(0.2, 0.2, 0.22)), Vector3(0, 0.3, 0))
	Models.part(brush, Models.cyl(0.12, 0.0, 0.45, 10), m(Color(0.55, 0.55, 0.6)), Vector3(0, 1.45, 0))
	var l := OmniLight3D.new()
	l.light_color = Color(0.8, 0.8, 0.9)
	l.light_energy = 1.2
	l.omni_range = 5.0
	l.position = Vector3(0, 2.0, 0.6)
	body.add_child(l)
	if big:
		root.scale = Vector3.ONE * 2.6
		var gem := Models.part(body, Models.sphere(0.16, 4, 2), m(Color(0.95, 0.3, 0.9), 3.0, false), Vector3(0, 1.2, -0.62))
		return {"root": root, "body": body, "head": head, "brush": brush, "gem": gem}
	return {"root": root, "body": body, "head": head, "brush": brush}



## Rimewyrm: an ice serpent that rises out of holes in the frozen floor.
static func rimewyrm() -> Dictionary:
	var root := Node3D.new()
	var ice := Color(0.65, 0.82, 0.95)
	var segs := []
	for i in 6:
		var sgm := Models.part(root, Models.sphere(0.75 - i * 0.05, 12, 7), m(ice.darkened(0.05 * (i % 2))), Vector3(0, i * 0.7, 0))
		for side in [-1.0, 1.0]:
			Models.spike(sgm, Vector3(side * 0.5, 0.2, -0.3), Vector3(side, 0.6, -0.6), 0.12, 0.4, m(Color(0.9, 0.95, 1.0)))
		segs.append(sgm)
	var head := Node3D.new()
	head.position = Vector3(0, 4.3, 0.3)
	root.add_child(head)
	Models.part(head, Models.sphere(0.85, 14, 8), m(ice.lightened(0.1)), Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 0.8, 1.25))
	Models.part(head, Models.box(Vector3(1.1, 0.3, 0.9)), m(ice), Vector3(0, -0.4, 0.75))
	var mouth := Models.part(head, Models.sphere(0.35, 10, 6), m(Color(0.4, 0.8, 1.0), 0.5, false), Vector3(0, -0.3, 1.05), Vector3.ZERO, Vector3(1.4, 0.6, 0.6))
	for side in [-1.0, 1.0]:
		Models.spike(head, Vector3(side * 0.45, 0.45, -0.2), Vector3(side * 0.6, 1, -0.7), 0.15, 0.9, m(Color(0.95, 0.97, 1.0)))
		Models.anime_eye(head, Vector3(side * 0.38, 0.15, 0.8), side, Color(0.2, 0.5, 1.0), 1.0)
		Models.part(head, Models.box(Vector3(0.35, 0.06, 0.06)), m(Color(0.15, 0.25, 0.4), 0.0, false), Vector3(side * 0.38, 0.38, 0.85), Vector3(0, 0, side * 0.45))
	return {"root": root, "head": head, "segs": segs, "mouth": mouth}
