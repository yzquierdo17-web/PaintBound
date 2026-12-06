class_name Peg
extends StaticBody3D
## A wooden peg hammered into the floor. Blocks the way until you pound it flat.

var cell := Vector2i.ZERO
var top: Node3D


func _ready() -> void:
	add_to_group("peg")
	collision_layer = 1
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.6, 3.0, 1.6)
	cs.shape = sh
	cs.position.y = 1.5
	add_child(cs)
	top = Node3D.new()
	add_child(top)
	Models.part(top, Models.cyl(0.42, 0.48, 1.0, 8), Models.mat(Color(0.62, 0.42, 0.25)), Vector3(0, 0.5, 0))
	Models.part(top, Models.cyl(0.46, 0.46, 0.12, 8), Models.mat(Color(0.85, 0.3, 0.3), 0.3), Vector3(0, 1.02, 0))
	Models.part(top, Models.cyl(0.44, 0.44, 0.1, 8), Models.mat(Color(0.45, 0.45, 0.5)), Vector3(0, 0.25, 0))


func _enter_tree() -> void:
	if Session.marked(Game.inst.level_id, cell):
		Game.inst.set_cell(cell, Game.inst.floor_char())
		set_deferred("collision_layer", 0)
		await ready
		top.position.y = -0.9
		collision_layer = 0


func pound() -> void:
	var g := Game.inst
	if g.raw_at(cell) != "|":
		return
	g.set_cell(cell, g.floor_char())
	Session.mark(g.level_id, cell)
	g.sfx.play("bonk", 0.0)
	Fx.burst(g, global_position + Vector3(0, 0.5, 0), Color(0.62, 0.42, 0.25), 10, 3.0, 0.1)
	var tw := create_tween()
	tw.tween_property(top, "position:y", -0.9, 0.12)
	tw.tween_callback(func(): collision_layer = 0)
