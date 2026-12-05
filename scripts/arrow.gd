class_name Arrow
extends Node3D
## Arrows. Hero arrows hit enemies, eye switches and easels; fire arrows also light
## braziers, burn bushes and melt ice; ice arrows freeze water and enemies.
## Hostile (imp) arrows hurt Rook unless his shield is up.

var vel := Vector3.ZERO
var hostile := false
var kind := "normal"     # normal, fire, ice
var life := 2.5
var hit_radius := 0.3
var stuck := -1.0
var trail: CPUParticles3D

@onready var g: Game = Game.inst


static func fire(parent: Node, pos: Vector3, v: Vector3, is_hostile: bool, k := "normal") -> void:
	var a := Arrow.new()
	a.vel = v
	a.hostile = is_hostile
	a.kind = k
	parent.add_child(a)
	a.global_position = pos
	a.look_at(pos + v, Vector3.UP)
	a.rotate_object_local(Vector3.UP, PI)


func _ready() -> void:
	add_child(Models.arrow(hostile))
	if hostile:
		add_to_group("hittable")
	if kind != "normal":
		var col := Color(1.0, 0.55, 0.15) if kind == "fire" else Color(0.55, 0.9, 1.0)
		Models.part(self, Models.sphere(0.16, 8, 5), Models.mat(col, 3.0, false), Vector3(0, 0, 0.45))
		trail = CPUParticles3D.new()
		trail.amount = 16
		trail.lifetime = 0.35
		trail.local_coords = false
		trail.spread = 25.0
		trail.initial_velocity_min = 0.2
		trail.initial_velocity_max = 0.8
		trail.gravity = Vector3(0, 1.5 if kind == "fire" else -1.0, 0)
		var m := SphereMesh.new()
		m.radius = 0.06
		m.height = 0.12
		m.radial_segments = 4
		m.rings = 2
		var mat := StandardMaterial3D.new()
		mat.albedo_color = col
		mat.emission_enabled = true
		mat.emission = col
		mat.emission_energy_multiplier = 3.0
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.material = mat
		trail.mesh = m
		add_child(trail)


func _physics_process(delta: float) -> void:
	if not g.is_playing():
		return
	if stuck >= 0.0:
		stuck += delta
		if stuck > 0.6:
			queue_free()
		return
	global_position += vel * delta
	life -= delta
	var c := g.cell_of(global_position)
	var flat := Vector3(global_position.x, 0, global_position.z)
	if not hostile:
		if kind != "normal" and _elemental(c):
			return
		for ez in get_tree().get_nodes_in_group("easel"):
			if Vector2(ez.global_position.x - global_position.x, ez.global_position.z - global_position.z).length() < 1.0:
				ez.take_hit(1, vel.normalized())
				queue_free()
				return
		for e in get_tree().get_nodes_in_group("eye_switch"):
			if e.hits(global_position):
				e.trigger()
				queue_free()
				return
	if life <= 0.0 or g.is_solid(c):
		stuck = 0.0
		g.sfx.play("clink", 0.2, -12.0)
		return
	if hostile:
		var p := g.player
		if Vector3(p.global_position.x, 0, p.global_position.z).distance_to(flat) < 0.5 and p.can_be_hit():
			var sc := p.shield_check(global_position - vel.normalized())
			if sc > 0:
				p._on_block(sc, global_position)
				queue_free()
				return
			p.hurt(1, global_position)
			queue_free()
	else:
		for e in get_tree().get_nodes_in_group("enemy"):
			if not is_instance_valid(e):
				continue
			var ep := Vector3(e.global_position.x, 0, e.global_position.z)
			var r: float = e.get("hit_radius") if e.get("hit_radius") != null else 0.5
			if ep.distance_to(flat) < r + 0.3:
				_hit_enemy(e)
				queue_free()
				return


func _hit_enemy(e: Node) -> void:
	var d := vel.normalized()
	if kind == "fire" and e.has_method("fire_hit"):
		e.fire_hit(d)
		return
	if kind == "ice":
		if e.has_method("stun"):
			e.stun(3.0)
		Fx.burst(g, e.global_position + Vector3(0, 0.8, 0), Color(0.6, 0.9, 1.0), 12, 2.5, 0.1)
		g.sfx.play("freeze", 0.0, -4.0)
	if e.has_method("arrow_hit"):
		e.arrow_hit(d)
	else:
		var dmg := 1
		if kind == "fire":
			dmg = 3 if e.get("frosty") else 2
			Fx.burst(g, e.global_position + Vector3(0, 0.8, 0), Color(1.0, 0.5, 0.15), 12, 3.0, 0.1)
			g.sfx.play("fire", 0.1, -4.0)
		e.take_hit(dmg, d)


## Fire and ice interact with the world. Returns true if the arrow was used up.
func _elemental(c: Vector2i) -> bool:
	if kind == "fire":
		for b in get_tree().get_nodes_in_group("brazier"):
			if not b.lit and g.cell_of(b.global_position) == c:
				b.light()
				queue_free()
				return true
		for ib in get_tree().get_nodes_in_group("iceblock"):
			if g.cell_of(ib.global_position) == c:
				ib.melt()
				queue_free()
				return true
		if g.raw_at(c) == "u":
			for bu in get_tree().get_nodes_in_group("hittable"):
				if bu is Bush and bu.cell == c:
					g.sfx.play("fire", 0.1)
					Fx.burst(g, bu.global_position + Vector3(0, 0.6, 0), Color(1.0, 0.5, 0.15), 14, 3.0, 0.12)
					bu.take_hit(1, vel)
					queue_free()
					return true
		if g.raw_at(c) == "!" and g.L.get("theme", "") != "field":
			pass
	elif kind == "ice":
		if g.is_water(c) and global_position.y < g.level_y(c) + 2.5:
			g.freeze_water(c)
			queue_free()
			return true
	return false
