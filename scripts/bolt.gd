class_name Bolt
extends Node3D
## Energy bolt. Hurts the hero; a sword hit sends it back and it then hurts enemies.

var vel := Vector3.ZERO
var reflected := false
var life := 4.0
var hit_radius := 0.35
var mesh: MeshInstance3D

@onready var g: Game = Game.inst


var color := Color(1.0, 0.4, 0.2)


static func fire(parent: Node, pos: Vector3, v: Vector3, col := Color(1.0, 0.4, 0.2)) -> Bolt:
	var b := Bolt.new()
	b.vel = v
	b.color = col
	parent.add_child(b)
	b.global_position = pos
	return b


func _ready() -> void:
	add_to_group("hittable")
	mesh = Models.part(self, Models.sphere(0.2, 6, 4), Models.mat(color, 3.0, false), Vector3.ZERO)


func _physics_process(delta: float) -> void:
	if not g.is_playing():
		return
	global_position += vel * delta
	life -= delta
	if life <= 0.0 or g.is_solid(g.cell_of(global_position)):
		Fx.burst(g, global_position, Color(1.0, 0.5, 0.2), 6, 2.0, 0.08)
		queue_free()
		return
	var flat := Vector3(global_position.x, 0, global_position.z)
	if reflected:
		for e in get_tree().get_nodes_in_group("enemy"):
			if not is_instance_valid(e):
				continue
			var ep := Vector3(e.global_position.x, 0, e.global_position.z)
			if ep.distance_to(flat) < 0.8 + (0.6 if e is Wraith else 0.0):
				var keep := g.player.knock
				if e.has_method("arrow_hit"):
					e.arrow_hit(vel.normalized())
				else:
					e.take_hit(1, vel.normalized())
				g.player.knock = keep
				queue_free()
				return
	else:
		var p := g.player
		if Vector3(p.global_position.x, 0, p.global_position.z).distance_to(flat) < 0.55 and p.can_be_hit():
			var sc := p.shield_check(global_position - vel.normalized())
			if sc == 2:
				p._on_block(2, global_position)
				take_hit(0, -vel.normalized())
				return
			elif sc == 1:
				p._on_block(1, global_position)
				Fx.burst(g, global_position, color, 6, 2.0, 0.08)
				queue_free()
				return
			p.hurt(1, global_position)
			queue_free()


func take_hit(_dmg: int, dir: Vector3) -> void:
	if reflected:
		return
	reflected = true
	vel = dir.normalized() * vel.length() * 1.4
	mesh.material_override = Models.mat(Color(0.4, 0.8, 1.0), 3.0, false)
	life = 3.0
	g.sfx.play("hit", 0.0)
