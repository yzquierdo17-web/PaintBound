class_name Prop
extends StaticBody3D
## Static scenery that blocks movement: trees, lamp posts, grapple posts, the shop
## counter, the village fountain and the Gray Blight barrier.

var kind := "solid"
var light: OmniLight3D
var flame: MeshInstance3D
var _lit := true


static func make(k: String, c: Vector2i) -> Prop:
	var p := Prop.new()
	p.kind = k
	p.cell = c
	return p


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var size := Vector3(1.6, 3.0, 1.6)
	match kind:
		"tree":
			_tree()
		"lamp":
			size = Vector3(0.5, 3.0, 0.5)
			_lamp()
		"post":
			size = Vector3(0.7, 3.0, 0.7)
			_post()
		"counter":
			size = Vector3(2.0, 3.0, 1.4)
			_counter()
		"fountain":
			size = Vector3(4.0, 3.0, 4.0)
			_fountain()
		"barrier":
			size = Vector3(2.0, 3.0, 2.0)
			_barrier()
		"pine":
			size = Vector3(1.4, 3.0, 1.4)
			_pine()
		"rock":
			size = Vector3(2.0, 3.0, 2.0)
			_rock()
		"fence":
			size = Vector3(2.0, 3.0, 2.0)
			_fence()
		"windmill":
			size = Vector3(4.0, 3.0, 4.0)
			_windmill()
		"hay":
			size = Vector3(1.8, 3.0, 1.5)
			_hay()
		"stall":
			size = Vector3(1.9, 3.0, 1.5)
			_stall()
		"bench":
			size = Vector3(1.8, 3.0, 0.9)
			_bench()
		"well":
			size = Vector3(1.9, 3.0, 1.9)
			_well()
		"statue":
			size = Vector3(1.4, 3.0, 1.4)
			_statue()
		"seal":
			size = Vector3(2.0, 3.0, 2.0)
			_barrier()
		"spire":
			size = Vector3(3.6, 3.0, 3.6)
			_spire()
		"easel":
			size = Vector3(1.8, 3.0, 1.8)
			_easel()
		"crystal":
			size = Vector3(1.6, 3.0, 1.6)
			_crystal()
		"solid":
			pass
	if kind != "solid" or true:
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size if kind != "solid" else Vector3(2.0, 3.0, 2.0)
		cs.shape = sh
		cs.position.y = 1.5
		add_child(cs)
	if kind == "fountain" or kind == "solid":
		# the 2x2 fountain is spawned once; its other cells only need collision
		pass


var cell := Vector2i.ZERO
var blades: Node3D
var hit_radius := 0.8


func _tree() -> void:
	var r := randf_range(0.9, 1.15)
	if Game.inst.theme == "sand":
		_cactus(r)
		return
	var roll := randf()
	if roll < 0.2:
		_cherry(r)
		return
	if roll < 0.35:
		_birch(r)
		return
	if roll < 0.42:
		_autumn(r)
		return
	var trunk := Models.mat(Color(0.5, 0.33, 0.2))
	# roots and a little undergrowth at the foot of the tree
	for i in 3:
		var a := randf() * TAU
		Models.part(self, Models.box(Vector3(0.14, 0.12, 0.5)), trunk, Vector3(cos(a) * 0.25, 0.05, sin(a) * 0.25), Vector3(0.3, -a + PI / 2, 0))
	if randf() < 0.6:
		Models.part(self, Models.sphere(0.42, 8, 5), Models.mat(Color(0.25, 0.5, 0.25)), Vector3(0.55, 0.22, 0.35), Vector3.ZERO, Vector3(1.2, 0.7, 1.0))
	Models.part(self, Models.cyl(0.18, 0.26, 1.0, 8), trunk, Vector3(0, 0.5, 0))
	var leaf := Color(0.3, 0.62, 0.3).lerp(Color(0.4, 0.7, 0.3), randf())
	Models.part(self, Models.sphere(0.95 * r, 12, 7), Models.mat(leaf), Vector3(0, 1.55, 0), Vector3.ZERO, Vector3(1, 0.85, 1))
	Models.part(self, Models.sphere(0.7 * r, 12, 7), Models.mat(leaf.lightened(0.12)), Vector3(0.2, 2.15, 0.1), Vector3.ZERO, Vector3(1, 0.85, 1))
	Models.part(self, Models.sphere(0.4 * r, 10, 6), Models.mat(leaf.lightened(0.25)), Vector3(-0.1, 2.6, 0.15))
	if randf() < 0.35:
		for i in 3:
			var a := randf() * TAU
			Models.part(self, Models.sphere(0.09), Models.mat(Color(0.95, 0.3, 0.3), 0.3), Vector3(cos(a) * 0.8, 1.5 + randf() * 0.6, sin(a) * 0.8))
	rotation.y = randf() * TAU


func _birch(r: float) -> void:
	var bark := Models.mat(Color(0.92, 0.9, 0.86))
	Models.part(self, Models.cyl(0.13, 0.17, 2.0, 8), bark, Vector3(0, 1.0, 0))
	for i in 4:
		Models.part(self, Models.box(Vector3(0.12, 0.04, 0.03)), Models.mat(Color(0.15, 0.13, 0.12), 0.0, false), Vector3(0.0, 0.35 + i * 0.4, 0.16), Vector3(0, randf_range(-0.6, 0.6), 0))
	var leaf := Color(0.5, 0.72, 0.32).lerp(Color(0.62, 0.78, 0.35), randf())
	Models.part(self, Models.sphere(0.75 * r, 12, 7), Models.mat(leaf), Vector3(0, 2.25, 0), Vector3.ZERO, Vector3(0.9, 1.25, 0.9))
	Models.part(self, Models.sphere(0.5 * r, 10, 6), Models.mat(leaf.lightened(0.12)), Vector3(0.15, 2.9, 0.1))
	rotation.y = randf() * TAU


func _autumn(r: float) -> void:
	var trunk := Models.mat(Color(0.45, 0.3, 0.2))
	Models.part(self, Models.cyl(0.18, 0.26, 1.1, 8), trunk, Vector3(0, 0.55, 0))
	var leaf: Color = [Color(0.95, 0.5, 0.18), Color(0.9, 0.3, 0.2), Color(0.98, 0.72, 0.25)][randi() % 3]
	Models.part(self, Models.sphere(0.95 * r, 12, 7), Models.mat(leaf), Vector3(0, 1.6, 0), Vector3.ZERO, Vector3(1, 0.85, 1))
	Models.part(self, Models.sphere(0.65 * r, 12, 7), Models.mat(leaf.lightened(0.15)), Vector3(-0.2, 2.2, 0.1), Vector3.ZERO, Vector3(1, 0.85, 1))
	for i in 4:
		var a := randf() * TAU
		Models.part(self, Models.box(Vector3(0.12, 0.02, 0.1)), Models.mat(leaf, 0.0, false), Vector3(cos(a) * randf_range(0.6, 1.2), 0.03, sin(a) * randf_range(0.6, 1.2)), Vector3(0, a, 0))
	rotation.y = randf() * TAU


func _lamp() -> void:
	var iron := Models.mat(Color(0.2, 0.2, 0.25))
	Models.part(self, Models.cyl(0.07, 0.1, 2.2, 8), iron, Vector3(0, 1.1, 0))
	Models.part(self, Models.cyl(0.22, 0.12, 0.12, 8), iron, Vector3(0, 2.25, 0))
	Models.part(self, Models.cyl(0.0, 0.25, 0.22, 8), iron, Vector3(0, 2.75, 0))
	flame = Models.part(self, Models.box(Vector3(0.28, 0.32, 0.28)), Models.mat(Color(1.0, 0.8, 0.4), 3.0, false), Vector3(0, 2.48, 0))
	light = OmniLight3D.new()
	light.light_color = Color(1.0, 0.75, 0.45)
	light.light_energy = 2.0
	light.omni_range = 8.0
	light.position = Vector3(0, 2.4, 0)
	add_child(light)


func set_lit(on: bool) -> void:
	if on == _lit or light == null:
		return
	_lit = on
	light.visible = on
	flame.material_override = Models.mat(Color(1.0, 0.8, 0.4), 3.0, false) if on else Models.mat(Color(0.5, 0.45, 0.4), 0.0, false)


func _post() -> void:
	Models.part(self, Models.cyl(0.22, 0.28, 1.6, 8), Models.mat(Color(0.55, 0.35, 0.2)), Vector3(0, 0.8, 0))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.2
	ring.outer_radius = 0.32
	ring.rings = 16
	ring.ring_segments = 6
	Models.part(self, ring, Models.mat(Color(1.0, 0.78, 0.25), 0.5), Vector3(0, 1.75, 0), Vector3(PI / 2, 0, 0))
	Models.part(self, Models.sphere(0.12), Models.mat(Color(0.75, 0.5, 1.0), 1.5, false), Vector3(0, 1.75, 0))


func _counter() -> void:
	var wood := Models.mat(Color(0.6, 0.4, 0.22))
	Models.part(self, Models.box(Vector3(1.8, 0.9, 0.8)), wood, Vector3(0, 0.45, 0))
	Models.part(self, Models.box(Vector3(2.0, 0.1, 1.0)), Models.mat(Color(0.75, 0.52, 0.3)), Vector3(0, 0.95, 0))
	var jars := [Color(0.9, 0.3, 0.3), Color(0.3, 0.7, 0.95), Color(0.95, 0.85, 0.3), Color(0.6, 0.35, 0.9)]
	for i in jars.size():
		Models.part(self, Models.cyl(0.1, 0.12, 0.25, 8), Models.mat(jars[i], 0.3), Vector3(-0.6 + i * 0.4, 1.13, 0.1))
	# awning
	for i in 4:
		var col := Color(0.9, 0.3, 0.35) if i % 2 == 0 else Color(0.98, 0.95, 0.88)
		Models.part(self, Models.box(Vector3(0.5, 0.06, 1.2)), Models.mat(col), Vector3(-0.75 + i * 0.5, 2.3, 0.1), Vector3(0.25, 0, 0))
	for x in [-0.95, 0.95]:
		Models.part(self, Models.cyl(0.05, 0.05, 2.3, 6), Models.mat(Color(0.45, 0.3, 0.18)), Vector3(x, 1.15, 0.45))


func _fountain() -> void:
	var stone := Models.mat(Color(0.62, 0.6, 0.68))
	Models.part(self, Models.cyl(1.8, 1.9, 0.5, 16), stone, Vector3(0, 0.25, 0))
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.35, 0.7, 1.0, 0.8)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.emission_enabled = true
	water.emission = Color(0.2, 0.5, 0.9)
	water.emission_energy_multiplier = 0.4
	Models.part(self, Models.cyl(1.95, 1.95, 0.12, 16), Models.mat(Color(0.75, 0.7, 0.6)), Vector3(0, 0.52, 0))
	Models.part(self, Models.cyl(1.65, 1.65, 0.05, 16), water, Vector3(0, 0.6, 0))
	Models.part(self, Models.cyl(0.25, 0.35, 1.2, 10), stone, Vector3(0, 0.9, 0))
	Models.part(self, Models.cyl(0.7, 0.3, 0.2, 12), stone, Vector3(0, 1.5, 0))
	Models.part(self, Models.sphere(0.25), Models.mat(Color(0.55, 0.85, 1.0), 1.2, false), Vector3(0, 1.75, 0))


func _barrier() -> void:
	var m := Models.mat(Color(0.45, 0.42, 0.5), 0.3)
	for i in 6:
		var a := i * TAU / 6.0
		Models.spike(self, Vector3(cos(a) * 0.4, 0, sin(a) * 0.4), Vector3(cos(a) * 0.4, 1.0, sin(a) * 0.4), 0.35, randf_range(1.4, 2.3), m)
	Models.spike(self, Vector3.ZERO, Vector3.UP, 0.5, 2.8, Models.mat(Color(0.35, 0.32, 0.4), 0.5))
	add_to_group("barrier")


func _process(delta: float) -> void:
	if kind == "barrier":
		rotation.y += delta * 0.2
	elif kind == "windmill" and blades:
		blades.rotation.z += delta * 0.8


## Cherry blossom tree, with petals drifting off it.
func _cherry(r: float) -> void:
	Models.part(self, Models.cyl(0.16, 0.24, 1.1, 8), Models.mat(Color(0.42, 0.28, 0.22)), Vector3(0, 0.55, 0), Vector3(0, 0, 0.08))
	var pink := Color(0.98, 0.72, 0.82)
	Models.part(self, Models.sphere(0.95 * r, 12, 7), Models.mat(pink), Vector3(0.1, 1.6, 0), Vector3.ZERO, Vector3(1.1, 0.8, 1.05))
	Models.part(self, Models.sphere(0.65 * r, 12, 7), Models.mat(pink.lightened(0.15)), Vector3(-0.35, 2.05, 0.2), Vector3.ZERO, Vector3(1, 0.85, 1))
	Models.part(self, Models.sphere(0.5 * r, 10, 6), Models.mat(Color(1.0, 0.85, 0.9)), Vector3(0.3, 2.3, -0.15))
	var petals := CPUParticles3D.new()
	petals.amount = 6
	petals.lifetime = 4.0
	petals.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	petals.emission_box_extents = Vector3(0.9, 0.2, 0.9)
	petals.position = Vector3(0, 1.6, 0)
	petals.direction = Vector3(1, -0.3, 0.4)
	petals.spread = 60.0
	petals.gravity = Vector3(0.3, -0.35, 0.1)
	petals.initial_velocity_min = 0.2
	petals.initial_velocity_max = 0.6
	petals.angular_velocity_min = -180.0
	petals.angular_velocity_max = 180.0
	var pm := QuadMesh.new()
	pm.size = Vector2(0.1, 0.08)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.75, 0.85)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	pm.material = mat
	petals.mesh = pm
	add_child(petals)
	rotation.y = randf() * TAU


func _crystal() -> void:
	var ice := Models.mat(Color(0.6, 0.85, 1.0), 0.8)
	for i in 5:
		var a := i * TAU / 5.0
		Models.spike(self, Vector3(cos(a) * 0.3, 0, sin(a) * 0.3), Vector3(cos(a) * 0.5, 1.0, sin(a) * 0.5), 0.22, randf_range(0.9, 1.6), ice)
	Models.spike(self, Vector3.ZERO, Vector3.UP, 0.3, 2.0, Models.mat(Color(0.8, 0.95, 1.0), 1.2))


func _cactus(r: float) -> void:
	var green := Models.mat(Color(0.35, 0.6, 0.35).lerp(Color(0.45, 0.68, 0.38), randf()))
	Models.part(self, Models.capsule(0.32 * r, 2.4 * r), green, Vector3(0, 1.2 * r, 0))
	for sx in [-1, 1]:
		if randf() < 0.8:
			var hgt := randf_range(0.9, 1.5) * r
			Models.part(self, Models.capsule(0.18 * r, 0.6 * r), green, Vector3(0.35 * sx * r, hgt, 0), Vector3(0, 0, PI / 2))
			Models.part(self, Models.capsule(0.18 * r, 0.8 * r), green, Vector3(0.62 * sx * r, hgt + 0.35 * r, 0))
	if randf() < 0.4:
		Models.part(self, Models.sphere(0.12, 8, 5), Models.mat(Color(1.0, 0.45, 0.6), 0.4), Vector3(0, 2.45 * r, 0))
	rotation.y = randf() * TAU


func _palm(r: float) -> void:
	var trunk := Models.mat(Color(0.62, 0.45, 0.28))
	for i in 5:
		Models.part(self, Models.cyl(0.16, 0.2, 0.62, 7), trunk, Vector3(i * 0.08, 0.3 + i * 0.58, 0), Vector3(0, 0, -0.08))
	var leaf := Models.mat(Color(0.3, 0.6, 0.3))
	for i in 6:
		var a := TAU * i / 6.0
		Models.part(self, Models.box(Vector3(0.35, 0.05, 1.5)), leaf, Vector3(0.4 + cos(a) * 0.6, 3.1 * r, sin(a) * 0.6), Vector3(0.35, -a + PI / 2, 0))
	rotation.y = randf() * TAU


func _pine() -> void:
	var r := randf_range(0.85, 1.2)
	if Game.inst.theme == "sand":
		_palm(r)
		return
	if Game.inst.theme == "snow":
		Models.part(self, Models.cyl(0.14, 0.2, 0.8, 8), Models.mat(Color(0.42, 0.28, 0.18)), Vector3(0, 0.4, 0))
		var gs := Color(0.18, 0.4, 0.35)
		var sn := Models.mat(Color(0.95, 0.97, 1.0))
		for t in 3:
			var rr := (1.0 - t * 0.22) * r
			var yy := (1.3 + t * 0.7) * r
			Models.part(self, Models.cyl(0.0, rr, (1.3 - t * 0.2) * r, 9), Models.mat(gs.lightened(t * 0.06)), Vector3(0, yy, 0))
			Models.part(self, Models.cyl(0.0, rr * 0.75, (0.6 - t * 0.1) * r, 9), sn, Vector3(0, yy + 0.38 * r, 0))
		rotation.y = randf() * TAU
		return
	Models.part(self, Models.cyl(0.14, 0.2, 0.8, 8), Models.mat(Color(0.42, 0.28, 0.18)), Vector3(0, 0.4, 0))
	var g := Color(0.16, 0.42, 0.3).lerp(Color(0.2, 0.5, 0.32), randf())
	Models.part(self, Models.cyl(0.0, 1.0 * r, 1.3 * r, 9), Models.mat(g), Vector3(0, 1.3 * r, 0))
	Models.part(self, Models.cyl(0.0, 0.78 * r, 1.1 * r, 9), Models.mat(g.lightened(0.08)), Vector3(0, 2.0 * r, 0))
	Models.part(self, Models.cyl(0.0, 0.55 * r, 0.9 * r, 9), Models.mat(g.lightened(0.16)), Vector3(0, 2.6 * r, 0))
	rotation.y = randf() * TAU


func _rock() -> void:
	add_to_group("rock")
	var c := Color(0.55, 0.53, 0.58).lerp(Color(0.62, 0.58, 0.55), randf())
	Models.part(self, Models.sphere(0.85, 7, 4), Models.mat(c), Vector3(0, 0.45, 0), Vector3(0, randf() * TAU, 0), Vector3(1.1, 0.75, 1.0))
	Models.part(self, Models.sphere(0.45, 6, 4), Models.mat(c.lightened(0.1)), Vector3(0.45, 0.35, 0.3), Vector3(0.3, 0, 0))
	Models.part(self, Models.sphere(0.5, 7, 3), Models.mat(Color(0.35, 0.6, 0.3)), Vector3(-0.1, 0.85, 0), Vector3.ZERO, Vector3(1.2, 0.25, 1.0))


## Rolled into: trees shake and sometimes drop paint drops (or an apple heart).
func bonk() -> void:
	var tw := create_tween()
	for i in 4:
		tw.tween_property(self, "rotation:z", 0.06 * (1 if i % 2 == 0 else -1), 0.06)
	tw.tween_property(self, "rotation:z", 0.0, 0.06)
	var g := Game.inst
	Fx.burst(g, global_position + Vector3(0, 2.0, 0), Color(0.4, 0.7, 0.35), 10, 2.0, 0.12)
	var r := randf()
	var at := global_position + Vector3(randf_range(-1, 1), 0, 1.3)
	if r < 0.45:
		Pickup.spawn(g, "coin5", at)
	elif r < 0.7:
		Pickup.spawn(g, "heart", at)


func crumble() -> void:
	var g := Game.inst
	g.set_cell(cell, g.floor_char())
	Fx.burst(g, global_position + Vector3(0, 0.6, 0), Color(0.55, 0.53, 0.58), 18, 5.0, 0.2)
	Pickup.spawn(g, "coin5", global_position)
	queue_free()


## Wooden fence: a post per cell with rails toward neighbouring fence cells.
func _fence() -> void:
	var g := Game.inst
	var wood := Models.mat(Color(0.62, 0.45, 0.28))
	Models.part(self, Models.box(Vector3(0.22, 1.0, 0.22)), wood, Vector3(0, 0.5, 0))
	Models.part(self, Models.box(Vector3(0.28, 0.08, 0.28)), Models.mat(Color(0.5, 0.35, 0.2)), Vector3(0, 1.02, 0))
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if g.raw_at(cell + d) != "f":
			continue
		var dir := Vector3(d.x, 0, d.y)
		for y in [0.4, 0.78]:
			var rail := Models.part(self, Models.box(Vector3(0.1, 0.12, 1.0)), wood, dir * 0.5 + Vector3(0, y, 0))
			rail.rotation.y = atan2(dir.x, dir.z)


func _windmill() -> void:
	var stone := Models.mat(Color(0.9, 0.86, 0.78))
	Models.part(self, Models.cyl(1.0, 1.5, 3.6, 10), stone, Vector3(0, 1.8, 0))
	Models.part(self, Models.cyl(0.0, 1.3, 1.4, 10), Models.mat(Color(0.62, 0.24, 0.22)), Vector3(0, 4.3, 0))
	Models.part(self, Models.box(Vector3(0.7, 1.1, 0.1)), Models.mat(Color(0.45, 0.3, 0.18)), Vector3(0, 0.55, 1.42))
	Models.part(self, Models.box(Vector3(0.45, 0.45, 0.1)), Models.mat(Color(1.0, 0.85, 0.45), 0.4), Vector3(0, 2.4, 1.2))
	blades = Node3D.new()
	blades.position = Vector3(0, 3.4, 1.25)
	add_child(blades)
	Models.part(blades, Models.cyl(0.18, 0.18, 0.3, 8), Models.mat(Color(0.4, 0.28, 0.18)), Vector3.ZERO, Vector3(PI / 2, 0, 0))
	for i in 4:
		var arm := Node3D.new()
		arm.rotation.z = i * PI / 2
		blades.add_child(arm)
		Models.part(arm, Models.box(Vector3(0.12, 2.2, 0.08)), Models.mat(Color(0.45, 0.3, 0.18)), Vector3(0, 1.15, 0.05))
		Models.part(arm, Models.box(Vector3(0.55, 1.8, 0.04)), Models.mat(Color(0.98, 0.95, 0.88)), Vector3(0.32, 1.25, 0.08))



func _hay() -> void:
	var straw := Models.mat(Color(0.95, 0.8, 0.4))
	Models.part(self, Models.cyl(0.7, 0.7, 1.4, 14), straw, Vector3(0, 0.7, 0), Vector3(0, 0, PI / 2))
	for x in [-0.4, 0.4]:
		Models.part(self, Models.cyl(0.72, 0.72, 0.06, 14), Models.mat(Color(0.75, 0.55, 0.25)), Vector3(x, 0.7, 0), Vector3(0, 0, PI / 2))
	rotation.y = randf() * TAU


func _stall() -> void:
	var wood := Models.mat(Color(0.62, 0.42, 0.25))
	Models.part(self, Models.box(Vector3(1.8, 0.85, 0.9)), wood, Vector3(0, 0.43, 0))
	var goods := [Color(0.95, 0.3, 0.3), Color(1.0, 0.75, 0.2), Color(0.4, 0.8, 0.35), Color(0.6, 0.4, 0.9)]
	for i in 6:
		Models.part(self, Models.sphere(0.13), Models.mat(goods[i % goods.size()], 0.2), Vector3(-0.65 + i * 0.26, 0.98, 0.1))
	for x in [-0.85, 0.85]:
		Models.part(self, Models.cyl(0.05, 0.05, 2.2, 6), wood, Vector3(x, 1.1, 0.4))
	var awn: Color = [Color(0.3, 0.55, 0.9), Color(0.9, 0.35, 0.4), Color(0.35, 0.7, 0.4)][randi() % 3]
	for i in 4:
		Models.part(self, Models.box(Vector3(0.48, 0.06, 1.1)), Models.mat(awn if i % 2 == 0 else Color(0.98, 0.95, 0.9)), Vector3(-0.72 + i * 0.48, 2.15, 0.15), Vector3(0.25, 0, 0))


func _bench() -> void:
	var wood := Models.mat(Color(0.6, 0.4, 0.24))
	Models.part(self, Models.box(Vector3(1.7, 0.1, 0.55)), wood, Vector3(0, 0.45, 0))
	Models.part(self, Models.box(Vector3(1.7, 0.4, 0.08)), wood, Vector3(0, 0.75, -0.26), Vector3(-0.15, 0, 0))
	for x in [-0.7, 0.7]:
		Models.part(self, Models.box(Vector3(0.1, 0.45, 0.5)), Models.mat(Color(0.3, 0.3, 0.35)), Vector3(x, 0.22, 0))


func _well() -> void:
	var stone := Models.mat(Color(0.65, 0.62, 0.68))
	Models.part(self, Models.cyl(0.85, 0.9, 0.85, 14), stone, Vector3(0, 0.42, 0))
	Models.part(self, Models.cyl(0.7, 0.7, 0.05, 14), Models.mat(Color(0.15, 0.3, 0.45)), Vector3(0, 0.82, 0))
	var wood := Models.mat(Color(0.55, 0.36, 0.2))
	for x in [-0.75, 0.75]:
		Models.part(self, Models.box(Vector3(0.12, 1.6, 0.12)), wood, Vector3(x, 1.4, 0))
	Models.part(self, Models.cyl(0.0, 1.1, 0.6, 4), Models.mat(Color(0.7, 0.3, 0.25)), Vector3(0, 2.4, 0), Vector3(0, PI / 4, 0))
	Models.part(self, Models.cyl(0.08, 0.08, 1.5, 8), wood, Vector3(0, 1.9, 0), Vector3(0, 0, PI / 2))
	Models.part(self, Models.cyl(0.18, 0.15, 0.25, 8), wood, Vector3(0.2, 1.4, 0))


## Owl-ish hint statue: talk to it (A) for a tip about where to go next.
func _statue() -> void:
	add_to_group("interactable")
	var stone := Models.mat(Color(0.7, 0.68, 0.75))
	Models.part(self, Models.box(Vector3(0.9, 0.5, 0.9)), Models.mat(Color(0.5, 0.48, 0.55)), Vector3(0, 0.25, 0))
	Models.part(self, Models.sphere(0.45, 12, 7), stone, Vector3(0, 0.95, 0), Vector3.ZERO, Vector3(0.9, 1.1, 0.8))
	Models.part(self, Models.sphere(0.35, 12, 7), stone, Vector3(0, 1.55, 0))
	for side in [-1.0, 1.0]:
		Models.spike(self, Vector3(side * 0.18, 1.8, 0), Vector3(side * 0.3, 1, 0), 0.08, 0.22, stone)
		Models.part(self, Models.sphere(0.1, 8, 5), Models.mat(Color(0.6, 0.85, 1.0), 1.5, false), Vector3(side * 0.13, 1.6, 0.27))
	Models.spike(self, Vector3(0, 1.48, 0.3), Vector3(0, -0.4, 1), 0.06, 0.12, Models.mat(Color(1.0, 0.78, 0.25)))


func interact() -> void:
	if kind == "statue":
		Story.hint(Game.inst)


func take_hit(_dmg: int, _dir: Vector3) -> void:
	if kind == "easel" and Game.inst.boss is VaunBoss:
		Game.inst.boss.easel_hit(self)


## The Gray Spire, looming over the eastern hill once Vaun has the stones.
func _spire() -> void:
	var gray := Models.mat(Color(0.42, 0.42, 0.48))
	Models.part(self, Models.cyl(1.4, 1.8, 6.0, 8), gray, Vector3(0, 3.0, 0))
	Models.part(self, Models.cyl(1.0, 1.4, 4.0, 8), Models.mat(Color(0.5, 0.5, 0.56)), Vector3(0, 8.0, 0))
	Models.part(self, Models.cyl(0.0, 1.3, 3.0, 8), Models.mat(Color(0.3, 0.3, 0.36)), Vector3(0, 11.5, 0))
	for i in 6:
		var a := i * TAU / 6.0
		Models.spike(self, Vector3(cos(a) * 1.5, 6.0, sin(a) * 1.5), Vector3(cos(a), 0.8, sin(a)), 0.25, 1.4, gray)
	Models.part(self, Models.sphere(0.4, 8, 4), Models.mat(Color(0.8, 0.5, 1.0), 3.0, false), Vector3(0, 13.2, 0))
	Models.part(self, Models.box(Vector3(1.1, 1.8, 0.2)), Models.mat(Color(0.1, 0.08, 0.15)), Vector3(0, 0.9, 1.7))
	var l := OmniLight3D.new()
	l.light_color = Color(0.8, 0.5, 1.0)
	l.light_energy = 2.0
	l.omni_range = 10.0
	l.position = Vector3(0, 6.0, 2.0)
	add_child(l)


## Vaun's easel: a framed gray canvas he can hide inside.
var canvas: MeshInstance3D
var eyes: Node3D


func _easel() -> void:
	add_to_group("easel")
	add_to_group("hittable")
	var wood := Models.mat(Color(0.35, 0.33, 0.38))
	for x in [-0.55, 0.55]:
		Models.part(self, Models.box(Vector3(0.1, 2.4, 0.1)), wood, Vector3(x, 1.2, -0.1), Vector3(-0.12, 0, x * 0.2))
	Models.part(self, Models.box(Vector3(0.1, 2.2, 0.1)), wood, Vector3(0, 1.1, -0.55), Vector3(0.35, 0, 0))
	Models.part(self, Models.box(Vector3(1.6, 0.12, 1.75)), wood, Vector3(0, 0.0, 0), Vector3.ZERO, Vector3(1, 1, 0.1))
	Models.part(self, Models.box(Vector3(1.6, 1.9, 0.1)), Models.mat(Color(0.75, 0.6, 0.3)), Vector3(0, 1.45, 0.0))
	canvas = Models.part(self, Models.box(Vector3(1.4, 1.7, 0.06)), Models.mat(Color(0.78, 0.78, 0.8)), Vector3(0, 1.45, 0.05))
	eyes = Node3D.new()
	add_child(eyes)
	for side in [-1.0, 1.0]:
		Models.part(eyes, Models.box(Vector3(0.18, 0.08, 0.02)), Models.mat(Color(0.9, 0.2, 0.9), 3.0, false), Vector3(side * 0.18, 1.75, 0.1), Vector3(0, 0, side * 0.3))
	eyes.visible = false