class_name Bars
extends StaticBody3D
## Iron bars that drop into the floor when their eye switch is hit.

var cell := Vector2i.ZERO
var switch_id := ""
var model: Node3D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(2.0, 3.0, 2.0)
	cs.shape = sh
	cs.position.y = 1.5
	add_child(cs)
	model = Node3D.new()
	add_child(model)
	var iron := Models.mat(Color(0.3, 0.3, 0.38))
	var g := Game.inst
	var horizontal := not g.is_solid(cell + Vector2i(1, 0)) or not g.is_solid(cell + Vector2i(-1, 0))
	if horizontal:
		model.rotation.y = PI / 2
	for i in 5:
		Models.part(model, Models.cyl(0.06, 0.06, 2.0, 6), iron, Vector3(-0.8 + i * 0.4, 1.0, 0))
	Models.part(model, Models.box(Vector3(2.0, 0.12, 0.16)), iron, Vector3(0, 1.8, 0))
	Models.part(model, Models.sphere(0.12), Models.mat(Color(0.75, 0.5, 1.0), 1.0, false), Vector3(0, 1.8, 0.1))


func open() -> void:
	for c in get_children():
		if c is CollisionShape3D:
			c.queue_free()
	var tw := create_tween()
	tw.tween_property(model, "position:y", -2.2, 0.8)
	tw.tween_callback(queue_free)
