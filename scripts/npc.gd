class_name Npc
extends StaticBody3D
## A villager you can talk to (A). Turns to face the hero and shows a speech mark.

var npc_id := ""
var rig: Dictionary
var bubble: Node3D
var _t := randf() * 5.0
var _blink := 2.0
var wander := false
var home := Vector3.ZERO
var target := Vector3.ZERO
var _think := 0.0
var chains: Node3D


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
	wander = npc_id.begins_with("folk") or npc_id == "dash"
	home = global_position
	target = global_position
	if npc_id == "brushwick" and Session.flag("brushwick_framed"):
		set_framed(true)
	if npc_id == "mira_captive":
		# bound in ink chains
		chains = Node3D.new()
		add_child(chains)
		for i in 3:
			var ring := TorusMesh.new()
			ring.inner_radius = 0.38
			ring.outer_radius = 0.46
			ring.rings = 16
			ring.ring_segments = 5
			Models.part(chains, ring, Models.mat(Color(0.25, 0.15, 0.4), 0.8), Vector3(0, 0.5 + i * 0.35, 0), Vector3(0.2 * (i - 1), 0, 0))
		rig["arm_r"].rotation.x = 0.5
		rig["arm_l"].rotation.x = 0.5


var frame: Node3D


## Trapped in a painting: flattened, inside a gilded frame.
func set_framed(on: bool) -> void:
	if frame:
		frame.queue_free()
		frame = null
	rig["root"].scale = Vector3(1, 1, 0.12) if on else Vector3.ONE
	if not on:
		return
	frame = Node3D.new()
	add_child(frame)
	var gold := Models.mat(Color(0.92, 0.72, 0.3), 0.5)
	for b in [[Vector3(0, 2.15, 0), Vector3(1.6, 0.16, 0.16)], [Vector3(0, 0.05, 0), Vector3(1.6, 0.16, 0.16)], [Vector3(-0.75, 1.1, 0), Vector3(0.16, 2.2, 0.16)], [Vector3(0.75, 1.1, 0), Vector3(0.16, 2.2, 0.16)]]:
		Models.part(frame, Models.box(b[1]), gold, b[0])
	var canvas := Models.mat(Color(0.95, 0.92, 0.85), 0.1)
	Models.part(frame, Models.box(Vector3(1.4, 2.0, 0.04)), canvas, Vector3(0, 1.1, -0.12))


func _process(delta: float) -> void:
	_t += delta
	var g := Game.inst
	if g == null or g.player == null:
		return
	var to := g.player.global_position - global_position
	to.y = 0
	var near := to.length() < 4.0
	if wander and to.length() > 3.0 and g.state == "play":
		_think -= delta
		if _think <= 0.0:
			_think = randf_range(2.0, 5.0)
			var a := randf() * TAU
			target = home + Vector3(cos(a), 0, sin(a)) * randf_range(0.0, 5.0)
		var mv := target - global_position
		mv.y = 0
		if mv.length() > 0.3:
			var step := mv.normalized() * 1.3 * delta
			var nc := g.cell_of(global_position + step + mv.normalized() * 0.5)
			if g.is_floor(nc):
				global_position += step
				global_position.y = g.ground_y(global_position)
				rig["root"].rotation.y = lerp_angle(rig["root"].rotation.y, atan2(mv.x, mv.z), 6.0 * delta)
				var legs: Array = rig["legs"]
				legs[0].rotation.x = sin(_t * 10.0) * 0.5
				legs[1].rotation.x = -sin(_t * 10.0) * 0.5
			else:
				_think = 0.0
	elif near:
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


## Mira is freed from the ink chains.
func release() -> void:
	if chains:
		Fx.burst(Game.inst, global_position + Vector3(0, 1.0, 0), Color(0.3, 0.2, 0.5), 20, 4.0)
		chains.queue_free()
		chains = null
	rig["arm_r"].rotation.x = 0.0
	rig["arm_l"].rotation.x = 0.0
