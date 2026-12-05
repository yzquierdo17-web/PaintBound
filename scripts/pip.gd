class_name Pip
extends Node3D
## Pip, a little paint sprite who floats beside Rook.

var rig: Dictionary
var _t := 0.0
var _blink := 2.0


func _ready() -> void:
	rig = Actors.pip()
	add_child(rig["root"])


func _process(delta: float) -> void:
	_t += delta
	var g := Game.inst
	if g == null or g.player == null:
		return
	var p := g.player
	var side := Vector3(-p.facing.z, 0, p.facing.x)
	var target := p.global_position + side * 0.9 - p.facing * 0.3 + Vector3(0, 1.9 + sin(_t * 3.0) * 0.15, 0)
	if p.is_merged():
		target = p.global_position + Vector3(0, 2.4, 0.6)
	global_position = global_position.lerp(target, 1.0 - exp(-4.0 * delta))
	var look := p.global_position + p.facing * 3.0 - global_position
	look.y = 0
	if look.length() > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(look.x, look.z), 5.0 * delta)
	var flap := sin(_t * 26.0) * 0.6
	rig["wings"][0].rotation.y = flap
	rig["wings"][1].rotation.y = -flap
	_blink -= delta
	if _blink < -0.12:
		_blink = randf_range(2.0, 5.0)
	for e in rig["eyes"]:
		e.scale.y = 0.1 if _blink < 0.0 else 0.6
