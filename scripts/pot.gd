class_name Pot
extends StaticBody3D
## Breakable pot. Sometimes hides a heart.

var hit_radius := 0.45

@onready var g: Game = Game.inst


func _ready() -> void:
	add_to_group("hittable")
	add_to_group("pot")
	collision_layer = 1
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = 0.4
	sh.height = 1.0
	cs.shape = sh
	cs.position.y = 0.5
	add_child(cs)
	add_child(Models.pot())


func take_hit(_dmg: int, _dir: Vector3) -> void:
	g.sfx.play("break")
	Fx.burst(g, global_position + Vector3(0, 0.4, 0), Color(0.72, 0.42, 0.25), 12, 3.5)
	Pickup.drop_random(g, global_position)
	queue_free()
