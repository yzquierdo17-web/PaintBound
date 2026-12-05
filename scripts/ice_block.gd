class_name IceBlock
extends StaticBody3D
## A wall of solid ice. Only fire melts it.

var cell := Vector2i.ZERO


func _ready() -> void:
	add_to_group("iceblock")
	collision_layer = 1
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(2.0, 3.0, 2.0)
	cs.shape = sh
	cs.position.y = 1.5
	add_child(cs)
	var ice := StandardMaterial3D.new()
	ice.albedo_color = Color(0.7, 0.9, 1.0, 0.8)
	ice.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ice.emission_enabled = true
	ice.emission = Color(0.4, 0.7, 1.0)
	ice.emission_energy_multiplier = 0.3
	ice.roughness = 0.1
	Models.part(self, Models.box(Vector3(1.9, 1.8, 1.9)), ice, Vector3(0, 0.9, 0))
	for i in 3:
		Models.spike(self, Vector3(randf_range(-0.6, 0.6), 1.8, randf_range(-0.6, 0.6)), Vector3(randf_range(-0.3, 0.3), 1, randf_range(-0.3, 0.3)), 0.2, randf_range(0.4, 0.8), ice)


func melt() -> void:
	var g := Game.inst
	g.set_cell(cell, g.floor_char())
	Session.mark(g.level_id, cell)
	g.sfx.play("fire", 0.0)
	g.sfx.play("splash", 0.1, -6.0)
	Fx.burst(g, global_position + Vector3(0, 1.0, 0), Color(0.7, 0.9, 1.0), 20, 4.0, 0.15)
	queue_free()
