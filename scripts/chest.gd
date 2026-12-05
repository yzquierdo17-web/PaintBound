class_name Chest
extends StaticBody3D
## Treasure chest. Opened with A while facing it.

var cell := Vector2i.ZERO
var contents := "coins20"
var opened := false
var lid: Node3D
var big := false


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	big = contents in ["bow", "grapple", "bosskey", "heart_piece"]
	var s := 1.25 if big else 1.0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.4, 3.0, 1.0)
	cs.shape = sh
	cs.position.y = 1.5
	add_child(cs)
	var wood := Models.mat(Color(0.55, 0.32, 0.6) if big else Color(0.6, 0.38, 0.2))
	var gold := Models.mat(Color(1.0, 0.78, 0.25), 0.3)
	Models.part(self, Models.box(Vector3(1.1, 0.6, 0.75) * s), wood, Vector3(0, 0.3 * s, 0))
	Models.part(self, Models.box(Vector3(1.14, 0.08, 0.79) * s), gold, Vector3(0, 0.56 * s, 0))
	lid = Node3D.new()
	lid.position = Vector3(0, 0.6 * s, -0.37 * s)
	add_child(lid)
	Models.part(lid, Models.box(Vector3(1.1, 0.3, 0.75) * s), wood, Vector3(0, 0.15 * s, 0.37 * s))
	Models.part(lid, Models.box(Vector3(0.18, 0.2, 0.06) * s), gold, Vector3(0, 0.0, 0.76 * s))
	if opened:
		lid.rotation.x = -1.9


func open() -> void:
	opened = true
	var tw := create_tween()
	tw.tween_property(lid, "rotation:x", -1.9, 0.35).set_trans(Tween.TRANS_BACK)
	Fx.burst(get_parent(), global_position + Vector3(0, 1.0, 0), Color(1.0, 0.9, 0.5), 14, 3.0, 0.1)
