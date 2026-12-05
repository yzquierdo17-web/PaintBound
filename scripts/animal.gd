class_name Animal
extends Node3D
## Wildlife and farm animals. They wander, react to Rook, and some can be petted,
## talked to or caught. kind: chicken, runaway, cow, rabbit, duck, duckling,
## butterfly, bird, frog, deer, dog

var kind := "chicken"
var rig: Dictionary
var home := Vector3.ZERO
var vel := Vector3.ZERO
var target := Vector3.ZERO
var leader: Animal = null       # ducklings follow their mother
var _t := randf() * 10.0
var _think := 0.0
var _blink := 2.0
var _hop := 0.0
var _fly := -1.0
var _away := 0.0
var _milk_given := false
var _bark := 3.0
var following := false
var hit_radius := 0.4

@onready var g: Game = Game.inst


func _ready() -> void:
	match kind:
		"chicken", "runaway":
			rig = Critters.chicken(kind == "runaway")
		"cow":
			rig = Critters.cow()
		"rabbit":
			rig = Critters.rabbit()
		"duck":
			rig = Critters.duck(false)
		"duckling":
			rig = Critters.duck(true)
		"butterfly":
			rig = Critters.butterfly()
		"bird":
			rig = Critters.bird()
		"frog":
			rig = Critters.frog()
		"deer":
			rig = Critters.deer()
		"dog":
			rig = Critters.dog()
	add_child(rig["root"])
	home = global_position
	target = global_position
	add_to_group("critter")
	if kind in ["chicken", "runaway", "cow", "dog", "frog", "rabbit"]:
		add_to_group("hittable")
	if kind in ["runaway", "cow", "dog", "chicken"]:
		add_to_group("interactable")
	rotation.y = randf() * TAU


## Can this animal stand on cell c?
func _ok(c: Vector2i) -> bool:
	match kind:
		"duck", "duckling":
			return g.is_water(c)
		"bird", "butterfly":
			return true
	return g.is_floor(c)


func _process(delta: float) -> void:
	if g == null or g.player == null or not (g.state == "play" or g.state == "title" or g.state == "talk"):
		return
	_t += delta
	_think -= delta
	var p := g.player
	var to_p := p.global_position - global_position
	to_p.y = 0.0
	var d := to_p.length()
	match kind:
		"chicken", "runaway":
			_chicken(delta, to_p, d)
		"cow":
			_wander(delta, 0.6, 5.0)
			rig["tail"].rotation.z = sin(_t * 2.0) * 0.4
			rig["head"].rotation.x = 0.35 + sin(_t * 1.3) * 0.1 if vel.length() < 0.1 else 0.0
		"rabbit":
			_rabbit(delta, to_p, d)
		"duck":
			_wander(delta, 0.7, 4.0)
			rig["root"].position.y = -0.2 + sin(_t * 2.0) * 0.03
		"duckling":
			_follow_leader(delta)
			rig["root"].position.y = -0.2 + sin(_t * 2.5) * 0.03
		"butterfly":
			_butterfly(delta, d)
		"bird":
			_bird(delta, to_p, d)
		"frog":
			_frog(delta, d)
		"deer":
			_deer(delta, to_p, d)
		"dog":
			_dog(delta, to_p, d)
	if vel.length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(vel.x, vel.z), 1.0 - exp(-8.0 * delta))
	if kind != "butterfly" and not (kind == "bird" and _fly >= 0.0):
		global_position.y = g.ground_y(global_position)
	_blink -= delta
	if _blink < -0.12:
		_blink = randf_range(2.0, 5.0)
	for e in rig.get("eyes", []):
		e.scale.y = e.scale.x * (0.15 if _blink < 0.0 else 1.0)


## Moves by vel, refusing to enter cells the animal can't stand on.
func _step(delta: float) -> void:
	var nxt := global_position + vel * delta
	if _ok(g.cell_of(nxt)) and _ok(g.cell_of(nxt + vel.normalized() * 0.3)):
		global_position = nxt
	else:
		vel = -vel * 0.5
		_think = 0.0


func _wander(delta: float, speed: float, radius: float) -> void:
	if _think <= 0.0:
		_think = randf_range(1.5, 4.0)
		if randf() < 0.6:
			var a := randf() * TAU
			target = home + Vector3(cos(a), 0, sin(a)) * randf() * radius
		else:
			target = global_position
	var to := target - global_position
	to.y = 0
	vel = vel.lerp(to.normalized() * speed if to.length() > 0.3 else Vector3.ZERO, 3.0 * delta)
	_step(delta)
	_walk_anim(vel.length() / max(speed, 0.01))


func _walk_anim(k: float) -> void:
	for i in rig.get("legs", []).size():
		rig["legs"][i].rotation.x = sin(_t * 12.0 + i * PI) * 0.5 * k


func _flee(delta: float, to_p: Vector3, speed: float) -> void:
	vel = vel.lerp(-to_p.normalized() * speed, 6.0 * delta)
	_step(delta)


# ------------------------------------------------------------------ behaviours
func _chicken(delta: float, to_p: Vector3, d: float) -> void:
	var scared := 4.0 if kind == "runaway" else 2.5
	var body: Node3D = rig["body"]
	if d < scared and not g.player.is_merged():
		_flee(delta, to_p, 3.6 if kind == "runaway" else 3.0)
		for i in rig["wings"].size():
			rig["wings"][i].rotation.z = sin(_t * 30.0) * 0.8 * (1 if i == 0 else -1)
		body.position.y = abs(sin(_t * 14.0)) * 0.12
		if randf() < delta * 1.5:
			g.sfx.play("cluck", 0.3, -10.0)
	else:
		_wander(delta, 0.9, 3.0)
		for w in rig["wings"]:
			w.rotation.z = 0.0
		body.position.y = 0.0
		rig["head"].rotation.x = 0.6 if fmod(_t, 2.2) < 0.25 else 0.0   # pecking
	_walk_anim(clamp(vel.length(), 0.0, 1.0))


func _rabbit(delta: float, to_p: Vector3, d: float) -> void:
	var body: Node3D = rig["body"]
	if _hop > 0.0:
		_hop -= delta
		body.position.y = sin((0.4 - _hop) / 0.4 * PI) * 0.25
		_step(delta)
		return
	body.position.y = 0.0
	if d < 4.0:
		vel = -to_p.normalized() * 4.5
		_hop = 0.4
	elif _think <= 0.0:
		_think = randf_range(0.8, 2.5)
		if randf() < 0.6:
			var a := randf() * TAU
			vel = Vector3(cos(a), 0, sin(a)) * 2.0
			_hop = 0.4
	if (global_position - home).length() > 8.0 and d > 6.0:
		vel = (home - global_position).normalized() * 2.0
		_hop = 0.4
	rig["head"].rotation.x = sin(_t * 9.0) * 0.05


func _follow_leader(delta: float) -> void:
	if leader == null or not is_instance_valid(leader):
		_wander(delta, 0.6, 2.0)
		return
	var fwd := Vector3(sin(leader.rotation.y), 0, cos(leader.rotation.y))
	var tgt := leader.global_position - fwd * 0.55 * float(get_meta("idx", 1))
	var to := tgt - global_position
	to.y = 0
	vel = to * 2.0 if to.length() > 0.1 else Vector3.ZERO
	global_position += vel * delta


func _butterfly(delta: float, d: float) -> void:
	var flap := sin(_t * 28.0) * 1.1
	rig["wings"][0].rotation.z = flap
	rig["wings"][1].rotation.z = -flap
	var up := 1.2 + sin(_t * 1.7) * 0.4 + (1.0 if d < 2.0 else 0.0)
	var orbit := Vector3(sin(_t * 0.7) * 1.5 + sin(_t * 1.9) * 0.4, 0, cos(_t * 0.6) * 1.5)
	var tgt := home + orbit + Vector3(0, up, 0)
	var to := tgt - global_position
	vel = vel.lerp(to * 1.5, 2.0 * delta)
	global_position += vel * delta


func _bird(delta: float, to_p: Vector3, d: float) -> void:
	var body: Node3D = rig["body"]
	if _fly >= 0.0:
		_fly += delta
		var flap := sin(_t * 32.0) * 1.0
		rig["wings"][0].rotation.z = flap
		rig["wings"][1].rotation.z = -flap
		vel.y = 3.0
		global_position += vel * delta
		if _fly > 4.0:
			visible = false
		if _fly > 25.0 and d > 10.0:
			_fly = -1.0
			visible = true
			global_position = home + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1))
			vel = Vector3.ZERO
		return
	rig["wings"][0].rotation.z = 0.0
	rig["wings"][1].rotation.z = 0.0
	if d < 4.0:
		_fly = 0.0
		var away := -to_p.normalized()
		vel = (away + Vector3(randf_range(-0.4, 0.4), 0, randf_range(-0.4, 0.4))).normalized() * 6.0
		g.sfx.play("chirp", 0.3, -12.0)
		return
	body.rotation.x = 0.5 if fmod(_t + home.x, 1.7) < 0.2 else 0.0
	if _think <= 0.0:
		_think = randf_range(0.8, 2.0)
		var a := randf() * TAU
		vel = Vector3(cos(a), 0, sin(a)) * 0.8
	vel = vel.move_toward(Vector3.ZERO, delta * 2.0)
	_step(delta)


func _frog(delta: float, d: float) -> void:
	var body: Node3D = rig["body"]
	if _hop > 0.0:
		_hop -= delta
		body.position.y = sin((0.45 - _hop) / 0.45 * PI) * 0.4
		var nxt := global_position + vel * delta
		if g.is_floor(g.cell_of(nxt)) or g.is_water(g.cell_of(nxt)):
			global_position = nxt
		if _hop <= 0.0 and g.is_water(g.cell_of(global_position)):
			Fx.burst(g, global_position, Color(0.6, 0.85, 1.0), 6, 2.0, 0.08)
			g.sfx.play("splash", 0.2, -14.0)
			visible = false
			_away = 6.0
		return
	if _away > 0.0:
		_away -= delta
		if _away <= 0.0:
			global_position = home
			visible = true
		return
	body.position.y = 0.0
	body.scale.y = 1.0 + sin(_t * 3.0) * 0.05
	if d < 2.8 or (_think <= 0.0 and randf() < 0.3):
		_think = randf_range(2.0, 5.0)
		var a := randf() * TAU
		vel = Vector3(cos(a), 0, sin(a)) * 3.5
		_hop = 0.45
	elif randf() < delta * 0.2:
		g.sfx.play("croak", 0.2, -14.0)


func _deer(delta: float, to_p: Vector3, d: float) -> void:
	if d < 6.0:
		_flee(delta, to_p, 5.5)
		rig["head"].rotation.x = 0.0
		_walk_anim(1.5)
	else:
		_wander(delta, 0.7, 4.0)
		rig["head"].rotation.x = 0.9 if vel.length() < 0.1 else 0.0   # grazing
	if (global_position - home).length() > 10.0 and d > 8.0:
		home = home.lerp(global_position, 0.0)


func _dog(delta: float, to_p: Vector3, d: float) -> void:
	rig["tail"].rotation.z = sin(_t * (22.0 if following else 8.0)) * 0.5
	if d < 7.0 and g.L["outdoor"]:
		following = true
	elif d > 16.0:
		following = false
	if following and d > 1.8:
		vel = vel.lerp(to_p.normalized() * min(6.5, d * 2.0), 6.0 * delta)
		_step(delta)
		_walk_anim(1.2)
	elif following:
		vel = vel.move_toward(Vector3.ZERO, 10.0 * delta)
		rotation.y = lerp_angle(rotation.y, atan2(to_p.x, to_p.z), 6.0 * delta)
		_walk_anim(0.0)
	else:
		_wander(delta, 1.0, 4.0)
	_bark -= delta
	if _bark <= 0.0:
		_bark = randf_range(5.0, 12.0)
		if d < 10.0:
			g.sfx.play("bark", 0.15, -8.0)
			rig["head"].rotation.x = -0.3
	else:
		rig["head"].rotation.x = lerp(rig["head"].rotation.x, 0.0, 6.0 * delta)


# ------------------------------------------------------------------ interaction
## A was pressed next to this animal.
func interact() -> void:
	match kind:
		"dog":
			_emote()
			g.sfx.play("bark", 0.1, -4.0)
			g.hud.toast("Biscuit wags happily!", 1.5)
		"cow":
			g.sfx.play("moo", 0.1, -4.0)
			if not _milk_given and g.player.hp < g.player.max_hp:
				_milk_given = true
				g.player.hp = g.player.max_hp
				_emote()
				g.hud.toast("Moo! Fresh milk restores your hearts.", 2.0)
			else:
				g.hud.toast("Moooo.", 1.2)
		"chicken":
			g.sfx.play("cluck", 0.2, -4.0)
			g.hud.toast("Bawk!", 1.0)
		"runaway":
			Story.catch_chicken(g, self)


func _emote() -> void:
	var h := Critters.emote_heart()
	g.add_child(h)
	h.global_position = global_position + Vector3(0, 1.4, 0)
	var tw := h.create_tween()
	tw.tween_property(h, "global_position:y", h.global_position.y + 1.2, 1.0)
	tw.parallel().tween_property(h, "scale", Vector3.ONE * 0.1, 1.0).set_delay(0.5)
	tw.tween_callback(h.queue_free)


## Sword or bomb: animals don't get hurt, they get startled.
func take_hit(_dmg: int, dir: Vector3) -> void:
	vel = dir * 5.0
	match kind:
		"chicken", "runaway":
			g.sfx.play("cluck", 0.3, -2.0)
			Fx.burst(g, global_position + Vector3(0, 0.4, 0), Color(1, 1, 1), 8, 3.0, 0.08)
		"cow":
			g.sfx.play("moo", 0.2, -4.0)
		"dog":
			g.sfx.play("bark", 0.2, -4.0)
	_think = 0.0


func blast_hit(dir: Vector3) -> void:
	take_hit(0, dir)
