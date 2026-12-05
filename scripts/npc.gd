class_name Npc
extends StaticBody3D
## A villager you can talk to (A). Turns to face the hero and shows a speech mark.

var npc_id := ""
var rig: Dictionary
var bubble: Node3D
var _t := randf() * 5.0
var _blink := 2.0


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = 0.45
	sh.height = 2.0
	cs.shape = sh
	cs.position.y = 1.0
	add_child(cs)
	rig = Actors.character(Actors.spec_for(npc_id))
	add_child(rig["root"])
	bubble = Node3D.new()
	bubble.position = Vector3(0, 2.4, 0)
	add_child(bubble)
	Models.part(bubble, Models.sphere(0.2, 10, 6), Models.mat(Color.WHITE, 0.3), Vector3.ZERO, Vector3.ZERO, Vector3(1.2, 1, 0.5))
	Models.part(bubble, Models.box(Vector3(0.05, 0.05, 0.12)), Models.mat(Color(0.2, 0.2, 0.3), 0.0, false), Vector3(-0.1, 0, 0))
	Models.part(bubble, Models.box(Vector3(0.05, 0.05, 0.12)), Models.mat(Color(0.2, 0.2, 0.3), 0.0, false), Vector3(0, 0, 0))
	Models.part(bubble, Models.box(Vector3(0.05, 0.05, 0.12)), Models.mat(Color(0.2, 0.2, 0.3), 0.0, false), Vector3(0.1, 0, 0))
	rig["root"].rotation.y = 0.0


func _process(delta: float) -> void:
	_t += delta
	var g := Game.inst
	if g == null or g.player == null:
		return
	var to := g.player.global_position - global_position
	to.y = 0
	var near := to.length() < 4.0
	if near:
		rig["root"].rotation.y = lerp_angle(rig["root"].rotation.y, atan2(to.x, to.z), 6.0 * delta)
	bubble.visible = to.length() < 2.6 and g.state == "play"
	bubble.position.y = 2.4 + sin(_t * 4.0) * 0.06
	rig["body"].scale.y = 1.0 + sin(_t * 2.2) * 0.015
	for tp in rig["tails"]:
		tp.rotation.x = 0.3 + sin(_t * 2.0) * 0.08
	_blink -= delta
	if _blink < -0.12:
		_blink = randf_range(2.0, 4.5)
	for e in rig["eyes"]:
		e.scale.y = 0.15 if _blink < 0.0 else e.scale.x
