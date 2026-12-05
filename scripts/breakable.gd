class_name Breakable
extends StaticBody3D
## Wooden crate or barrel. Smash it with the sword, a spin, a thrown pot or a bomb.

var cell := Vector2i.ZERO
var kind := "crate"
var hit_radius := 0.6


func _ready() -> void:
	add_to_group("hittable")
	collision_layer = 1
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.5, 3.0, 1.5)
	cs.shape = sh
	cs.position.y = 1.5
	add_child(cs)
	var wood := Models.mat(Color(0.68, 0.48, 0.28))
	var dark := Models.mat(Color(0.45, 0.3, 0.18))
	if kind == "snowman":
		var snow := Models.mat(Color(0.96, 0.97, 1.0))
		Models.part(self, Models.sphere(0.55, 12, 7), snow, Vector3(0, 0.5, 0))
		Models.part(self, Models.sphere(0.4, 12, 7), snow, Vector3(0, 1.2, 0))
		Models.part(self, Models.sphere(0.28, 12, 7), snow, Vector3(0, 1.75, 0))
		Models.spike(self, Vector3(0, 1.75, 0.25), Vector3(0, 0, 1), 0.06, 0.25, Models.mat(Color(1.0, 0.55, 0.15)))
		for side in [-1.0, 1.0]:
			Models.part(self, Models.sphere(0.04), Models.mat(Color(0.1, 0.1, 0.12), 0.0, false), Vector3(side * 0.1, 1.82, 0.23))
			Models.part(self, Models.cyl(0.025, 0.02, 0.6, 5), Models.mat(Color(0.45, 0.3, 0.2)), Vector3(side * 0.5, 1.3, 0), Vector3(0, 0, side * -1.0))
		Models.part(self, Models.cyl(0.22, 0.22, 0.3, 10), Models.mat(Color(0.2, 0.2, 0.25)), Vector3(0, 2.05, 0))
		Models.part(self, Models.cyl(0.3, 0.3, 0.12, 10), Models.mat(Color(0.85, 0.25, 0.3)), Vector3(0, 1.5, 0))
	elif kind == "crate":
		Models.part(self, Models.box(Vector3(1.2, 1.1, 1.2)), wood, Vector3(0, 0.55, 0))
		for y in [0.1, 1.0]:
			Models.part(self, Models.box(Vector3(1.24, 0.1, 1.24)), dark, Vector3(0, y, 0))
		Models.part(self, Models.box(Vector3(0.1, 1.3, 1.24)), dark, Vector3(0, 0.55, 0), Vector3(0, 0, 0.75))
		rotation.y = randf_range(-0.2, 0.2)
	else:
		Models.part(self, Models.cyl(0.48, 0.48, 1.15, 12), wood, Vector3(0, 0.58, 0))
		Models.part(self, Models.cyl(0.55, 0.55, 0.5, 12), wood, Vector3(0, 0.58, 0))
		for y in [0.2, 0.96]:
			Models.part(self, Models.cyl(0.53, 0.53, 0.07, 12), Models.mat(Color(0.35, 0.35, 0.4)), Vector3(0, y, 0))


func take_hit(_dmg: int, _dir: Vector3) -> void:
	var g := Game.inst
	g.set_cell(cell, g.floor_char())
	g.sfx.play("break", 0.1)
	Fx.burst(g, global_position + Vector3(0, 0.5, 0), Color(0.95, 0.97, 1.0) if kind == "snowman" else Color(0.68, 0.48, 0.28), 16, 4.0, 0.16)
	var r := randf()
	if r < 0.3:
		Pickup.spawn(g, "coin5", global_position)
	else:
		Pickup.drop_random(g, global_position)
	queue_free()
