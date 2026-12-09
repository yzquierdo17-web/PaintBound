class_name Ally
extends CharacterBody3D
## A companion who fights beside Rook: Mira flings paint bolts, Vaun cuts with a gray
## blade that staggers, and Kestrel darts in with quick slashes. Allies can't be beaten,
## they just get knocked about. They follow you into the dunes and dungeons.

var ally_id := "mira"
var rig: Dictionary
var target: Node3D = null
var cd := 1.0
var _t := 0.0
var dash := 0.0
var dash_dir := Vector3.ZERO
var _hit := {}
var _quip := 8.0

@onready var g: Game = Game.inst


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = 0.35
	sh.height = 1.6
	cs.shape = sh
	cs.position.y = 0.8
	add_child(cs)
	rig = Actors.character(Actors.spec_for(ally_id))
	add_child(rig["root"])
	if ally_id == "kestrel":
		Kestrel.add_mask(rig, false)


func _physics_process(delta: float) -> void:
	if not g.is_playing():
		return
	_t += delta
	cd -= delta
	var p := g.player
	if target == null or not is_instance_valid(target) or target.is_queued_for_deletion() or not target.is_in_group("enemy"):
		target = _pick()
	var dir := Vector3.ZERO
	var speed := 5.8
	if dash > 0.0:
		dash -= delta
		dir = dash_dir
		speed = 13.0
		_slash_touch()
	elif target:
		var to := target.global_position - global_position
		to.y = 0.0
		var d := to.length()
		var want := 6.0 if ally_id == "mira" else 1.6
		if d > want + 0.5:
			dir = to / d
		elif d < want - 1.5:
			dir = -to / d
		_face(to)
		if cd <= 0.0 and d < want + 2.0:
			_attack(to / maxf(d, 0.01), d)
	else:
		# stay beside and a little behind Rook from the camera's view, so nobody blocks him
		var side := 1.6 if global_position.x >= p.global_position.x else -1.6
		var home := p.global_position + Vector3(side, 0, -1.1)
		var to2 := home - global_position
		to2.y = 0.0
		if to2.length() > 12.0:
			global_position = home
		elif to2.length() > 0.8:
			dir = to2.normalized()
			speed = clampf(to2.length() * 2.0, 3.0, 8.0)
			_face(to2)
	if dir != Vector3.ZERO and g.is_pit(g.cell_of(global_position + dir * 0.8)):
		dir = Vector3.ZERO
	velocity = dir * speed
	move_and_slide()
	position.y = g.ground_y(global_position)
	var legs: Array = rig["legs"]
	var sw := sin(_t * 12.0) * 0.7 * minf(1.0, velocity.length() / 3.0)
	legs[0].rotation.x = sw
	legs[1].rotation.x = -sw
	rig["body"].scale.y = 1.0 + sin(_t * 2.4) * 0.015
	var blink := fmod(_t + float(ally_id.length()), 3.7) < 0.12
	for e in rig["eyes"]:
		e.scale.y = 0.15 if blink else 1.0
	_quip -= delta
	if _quip <= 0.0:
		_quip = randf_range(16.0, 28.0)
		if target:
			g.hud.toast(_line(), 1.6)


func _face(to: Vector3) -> void:
	if to.length() > 0.1:
		rig["root"].rotation.y = lerp_angle(rig["root"].rotation.y, atan2(to.x, to.z), 0.2)


func _pick() -> Node3D:
	var best: Node3D = null
	var bd := 9.0
	for e in get_tree().get_nodes_in_group("enemy"):
		if not is_instance_valid(e) or e is Kestrel or e.get("falling") != null and e.falling >= 0.0:
			continue
		var d: float = e.global_position.distance_to(g.player.global_position)
		if d < bd and g.line_clear(global_position, e.global_position):
			bd = d
			best = e
	return best


func _attack(n: Vector3, d: float) -> void:
	match ally_id:
		"mira":
			cd = 1.3
			rig["arm_r"].rotation.x = -1.4
			create_tween().tween_property(rig["arm_r"], "rotation:x", 0.0, 0.3)
			var b := Bolt.fire(g, global_position + Vector3(0, 1.0, 0) + n * 0.5, n * 13.0, Color(0.95, 0.45, 0.75))
			b.reflected = true
			g.sfx.play("swing", 0.2, -10.0)
		"vaun":
			cd = 1.6
			if d < 2.6:
				var s := 1.0
				if rig["sword"]:
					rig["sword"].rotation.y = -1.6
					create_tween().tween_property(rig["sword"], "rotation:y", 1.6, 0.2)
				Fx.burst(g, global_position + n * 1.2 + Vector3(0, 1.0, 0), Color(0.7, 0.7, 0.75), 8, 3.0, 0.08)
				g.sfx.play("swing", 0.1, -6.0)
				_strike(target, n * s)
				if is_instance_valid(target) and target.has_method("stun"):
					target.stun(1.0)
		"kestrel":
			cd = 1.1
			dash = 0.22
			dash_dir = n
			_hit.clear()
			g.sfx.play("swing", 0.1, -6.0)


func _slash_touch() -> void:
	for e in get_tree().get_nodes_in_group("enemy"):
		if _hit.has(e) or not is_instance_valid(e):
			continue
		var to: Vector3 = e.global_position - global_position
		to.y = 0.0
		if to.length() < 1.4:
			_hit[e] = true
			_strike(e, dash_dir)
			Fx.burst(g, e.global_position + Vector3(0, 1.0, 0), Color(0.9, 0.35, 0.3), 6, 3.0, 0.07)


## Hit an enemy without the hero getting shoved by shields and parries meant for him.
func _strike(e: Node, dir: Vector3) -> void:
	var keep := g.player.knock
	e.take_hit(1, dir)
	g.player.knock = keep


func _line() -> String:
	var lines := {
		"mira": ["Left side's mine, Rook!", "Keep up, apprentice!", "That's ONE for me!", "Paint them pink!"],
		"vaun": ["Stay behind me.", "I've done worse things than this to make up for.", "Gray never looked so useful."],
		"kestrel": ["Too slow!", "I'll count this as practice.", "Don't get the idea I like you."],
	}
	var l: Array = lines.get(ally_id, ["!"])
	return Actors.spec_for(ally_id)["name"] + ": " + l[randi() % l.size()]
