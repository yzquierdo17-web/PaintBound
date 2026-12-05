class_name Bush
extends StaticBody3D
## A leafy bush: blocks the way until you cut it (sword, spin, bomb). Often hides loot.

var cell := Vector2i.ZERO
var hit_radius := 0.6


func _ready() -> void:
	add_to_group("hittable")
	collision_layer = 1
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.7, 3.0, 1.7)
	cs.shape = sh
	cs.position.y = 1.5
	add_child(cs)
	var c := Color(0.28, 0.58, 0.28).lerp(Color(0.35, 0.65, 0.3), randf())
	Models.part(self, Models.sphere(0.6, 12, 7), Models.mat(c), Vector3(0, 0.45, 0), Vector3.ZERO, Vector3(1.1, 0.8, 1.1))
	Models.part(self, Models.sphere(0.42, 10, 6), Models.mat(c.lightened(0.12)), Vector3(0.28, 0.72, 0.15))
	Models.part(self, Models.sphere(0.38, 10, 6), Models.mat(c.lightened(0.06)), Vector3(-0.3, 0.68, -0.1))
	if randf() < 0.35:
		var berry := Color(0.9, 0.25, 0.35) if randf() < 0.5 else Color(0.35, 0.45, 0.95)
		for i in 4:
			var a := randf() * TAU
			Models.part(self, Models.sphere(0.07, 6, 4), Models.mat(berry, 0.3), Vector3(cos(a) * 0.55, 0.5 + randf() * 0.35, sin(a) * 0.55))
	rotation.y = randf() * TAU


func take_hit(_dmg: int, _dir: Vector3) -> void:
	var g := Game.inst
	g.set_cell(cell, g.floor_char())
	g.sfx.play("grass", 0.1, -6.0)
	Fx.burst(g, global_position + Vector3(0, 0.6, 0), Color(0.35, 0.68, 0.3), 14, 4.0, 0.13)
	var r := randf()
	if r < 0.35:
		Pickup.spawn(g, "coin", global_position)
	elif r < 0.45:
		Pickup.spawn(g, "coin5", global_position)
	elif r < 0.55:
		Pickup.drop_random(g, global_position)
	queue_free()
