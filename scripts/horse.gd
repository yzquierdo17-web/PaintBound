class_name Horse
extends Node3D
## Dapple, Hollis's horse. Press A next to her to ride; B to hop off.

var mounted := false
var gallop := 0.0
var rig: Dictionary
var _t := 0.0
var _call_target := Vector3.ZERO
var _coming := false

@onready var g: Game = Game.inst


func _ready() -> void:
	add_to_group("interactable")
	rig = Critters.horse()
	add_child(rig["root"])


func interact() -> void:
	if not mounted:
		g.player.mount(self)


func call_to(p: Vector3) -> void:
	_call_target = p
	_coming = true
	if global_position.distance_to(p) > 30.0:
		global_position = p + Vector3(randf_range(-8, 8), 0, 8)


func _process(delta: float) -> void:
	_t += delta
	var legs: Array = rig["legs"]
	var sp := gallop if mounted else 0.0
	if _coming and not mounted:
		var to := _call_target - global_position
		to.y = 0
		if to.length() < 2.0:
			_coming = false
		else:
			global_position += to.normalized() * 9.0 * delta
			global_position.y = g.ground_y(global_position)
			rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z), 8.0 * delta)
			sp = 9.0
	var k: float = clamp(sp / 10.0, 0.0, 1.5)
	for i in legs.size():
		legs[i].rotation.x = sin(_t * (6.0 + sp) + i * PI * 0.5) * 0.7 * k
	rig["body"].position.y = abs(sin(_t * (6.0 + sp))) * 0.08 * k
	rig["tail"].rotation.x = 0.6 + sin(_t * 3.0) * 0.15 + k * 0.4
	rig["head"].rotation.x = (0.6 if sp < 0.5 and fmod(_t, 6.0) < 2.0 else 0.0)
