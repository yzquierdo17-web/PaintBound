class_name Thrown
extends Node3D
## A thrown pot: flies in an arc and smashes on whatever it hits (2 damage to foes).

var vel := Vector3.ZERO
var model: Node3D

@onready var g: Game = Game.inst


static func launch(parent: Node, pos: Vector3, v: Vector3) -> void:
	var t := Thrown.new()
	t.vel = v
	parent.add_child(t)
	t.global_position = pos


func _ready() -> void:
	model = Models.pot()
	add_child(model)


func _physics_process(delta: float) -> void:
	if not g.is_playing():
		return
	vel.y -= 20.0 * delta
	global_position += vel * delta
	model.rotation.x += delta * 8.0
	var c := g.cell_of(global_position)
	var hit := g.is_solid(c) or global_position.y <= g.ground_y(global_position)
	for e in get_tree().get_nodes_in_group("enemy"):
		if is_instance_valid(e) and e.global_position.distance_to(global_position) < 1.0:
			e.take_hit(2, Vector3(vel.x, 0, vel.z).normalized())
			hit = true
			break
	if hit:
		g.sfx.play("break")
		Fx.burst(g, global_position + Vector3(0, 0.3, 0), Color(0.72, 0.42, 0.25), 12, 3.5)
		Pickup.drop_random(g, Vector3(global_position.x, g.ground_y(global_position), global_position.z) - Vector3(vel.x, 0, vel.z).normalized() * 0.5)
		queue_free()
