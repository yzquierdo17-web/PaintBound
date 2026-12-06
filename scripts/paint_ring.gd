class_name PaintRing
extends Node3D
## The Paint Ring: a spinning boomerang. It stuns enemies, trips eye switches and
## crystal switches, cuts grass and brings back any pickups it touches. Passing
## through a lit brazier sets it ablaze, and a burning ring lights other braziers.

const RANGE := 11.0
const SPEED := 17.0

var dir := Vector3.FORWARD
var out := true
var travelled := 0.0
var fire := false
var carried: Array = []
var _hit := {}
var model: Node3D
var flame: CPUParticles3D
var _snd := 0.0

@onready var g: Game = Game.inst


static func throw(game: Game, from: Vector3, d: Vector3) -> PaintRing:
	var r := PaintRing.new()
	r.dir = d.normalized()
	game.add_child(r)
	r.global_position = from
	return r


func _ready() -> void:
	add_to_group("paint_ring")
	model = Node3D.new()
	add_child(model)
	var t := TorusMesh.new()
	t.inner_radius = 0.22
	t.outer_radius = 0.38
	t.rings = 16
	t.ring_segments = 6
	Models.part(model, t, Models.mat(Color(0.95, 0.45, 0.75), 0.6), Vector3.ZERO)
	for i in 3:
		var a := TAU * i / 3.0
		Models.part(model, Models.box(Vector3(0.12, 0.06, 0.12)), Models.mat([Color(1.0, 0.85, 0.3), Color(0.4, 0.8, 1.0), Color(0.5, 0.9, 0.4)][i], 1.2), Vector3(cos(a) * 0.3, 0, sin(a) * 0.3))


func _ignite() -> void:
	if fire:
		return
	fire = true
	g.sfx.play("fire", 0.1, -4.0)
	flame = CPUParticles3D.new()
	flame.amount = 20
	flame.lifetime = 0.35
	flame.local_coords = false
	flame.gravity = Vector3(0, 3, 0)
	flame.initial_velocity_max = 0.6
	var m := SphereMesh.new()
	m.radius = 0.1
	m.height = 0.2
	m.radial_segments = 4
	m.rings = 2
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color(1.0, 0.55, 0.15)
	mt.emission_enabled = true
	mt.emission = Color(1.0, 0.5, 0.1)
	mt.emission_energy_multiplier = 3.0
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material = mt
	flame.mesh = m
	add_child(flame)


func _physics_process(delta: float) -> void:
	if not g.is_playing():
		return
	model.rotation.y += delta * 22.0
	_snd -= delta
	if _snd <= 0.0:
		_snd = 0.18
		g.sfx.play("swing", 0.3, -14.0)
	var p := g.player
	var home := p.global_position + Vector3(0, 0.9, 0)
	if out:
		global_position += dir * SPEED * delta
		travelled += SPEED * delta
		var hc := g.cell_of(global_position)
		if g.is_solid(hc):
			# switches sit in solid cells: tap them as we bounce off
			for e in get_tree().get_nodes_in_group("eye_switch"):
				if e.hits(global_position):
					e.trigger()
		if travelled >= RANGE or g.is_solid(hc):
			if g.is_solid(hc):
				g.sfx.play("clink", 0.2, -8.0)
				global_position -= dir * SPEED * delta
			out = false
	else:
		var to := home - global_position
		if to.length() < 0.7:
			_catch()
			return
		global_position += to.normalized() * minf(SPEED * 1.15 * delta, to.length())
	_touch()
	for c in carried:
		if is_instance_valid(c):
			c.global_position = global_position - Vector3(0, 0.7, 0)


func _touch() -> void:
	var c := g.cell_of(global_position)
	var flat := Vector3(global_position.x, 0, global_position.z)
	g.cut_grass(global_position, 0.4)
	for b in get_tree().get_nodes_in_group("brazier"):
		if g.cell_of(b.global_position) == c:
			if b.lit:
				_ignite()
			elif fire:
				b.light()
	if fire:
		for ib in get_tree().get_nodes_in_group("iceblock"):
			if g.cell_of(ib.global_position) == c:
				ib.melt()
	for e in get_tree().get_nodes_in_group("eye_switch"):
		if e.hits(global_position):
			e.trigger()
	for e in get_tree().get_nodes_in_group("crystal"):
		if not _hit.has(e) and Vector3(e.global_position.x, 0, e.global_position.z).distance_to(flat) < 0.9:
			_hit[e] = true
			e.strike()
	for e in get_tree().get_nodes_in_group("hittable"):
		if _hit.has(e) or not is_instance_valid(e):
			continue
		if e is Bush:
			if Vector3(e.global_position.x, 0, e.global_position.z).distance_to(flat) < 1.0:
				_hit[e] = true
				e.take_hit(1, dir)
			continue
		if not e.is_in_group("enemy"):
			continue
		var r: float = e.get("hit_radius") if e.get("hit_radius") != null else 0.5
		if Vector3(e.global_position.x, 0, e.global_position.z).distance_to(flat) < r + 0.4:
			_hit[e] = true
			if e.has_method("ring_hit"):
				e.ring_hit(dir)
			elif fire and e.has_method("fire_hit"):
				e.fire_hit(dir)
			elif e.has_method("stun") and not (e is Blob):
				e.stun(1.8)
				Fx.burst(g, e.global_position + Vector3(0, 1.2, 0), Color(1.0, 0.95, 0.4), 6, 2.0, 0.07)
			else:
				e.take_hit(2 if fire else 1, dir)
			out = false
	for pk in get_tree().get_nodes_in_group("pickup"):
		if pk in carried or not is_instance_valid(pk):
			continue
		if Vector3(pk.global_position.x, 0, pk.global_position.z).distance_to(flat) < 0.8:
			carried.append(pk)


func _catch() -> void:
	for c in carried:
		if is_instance_valid(c):
			c.global_position = Vector3(g.player.global_position.x, c.global_position.y, g.player.global_position.z)
	g.sfx.play("select", 0.0, -6.0)
	queue_free()
