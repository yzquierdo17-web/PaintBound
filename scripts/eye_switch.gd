class_name EyeSwitch
extends Node3D
## A big painted eye on a wall. Hit it with a paint arrow to open its bars.

var cell := Vector2i.ZERO
var switch_id := ""
var done := false
var eye: Node3D
var face := Vector3.ZERO


func setup() -> void:
	var g := Game.inst
	add_to_group("eye_switch")
	for d in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
		if not g.is_solid(cell + d):
			face = Vector3(d.x, 0, d.y)
			break
	global_position = g.cell_center(cell) + face * (Game.S * 0.5 + 0.05) + Vector3(0, 0.75, 0)
	rotation.y = atan2(face.x, face.z)
	Models.part(self, Models.cyl(0.42, 0.42, 0.08, 14), Models.mat(Color(1.0, 0.78, 0.25), 0.3), Vector3.ZERO, Vector3(PI / 2, 0, 0))
	eye = Models.anime_eye(self, Vector3(0, 0, 0.05), 0.0, Color(0.75, 0.3, 0.95), 2.6, 0.0)
	_refresh()


func _refresh() -> void:
	if done:
		eye.scale.y = 0.15


## Arrow hit point for a given world position, or false if too far.
func hits(p: Vector3) -> bool:
	return Game.inst.cell_of(p) == cell


func trigger() -> void:
	if done:
		return
	done = true
	_refresh()
	Fx.burst(Game.inst, global_position, Color(0.75, 0.4, 1.0), 12, 3.0, 0.1)
	Game.inst.trigger_switch(switch_id, cell)
