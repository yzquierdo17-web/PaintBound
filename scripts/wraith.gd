class_name Wraith
extends Node3D
## Boss: the Ink Wraith. It hides inside the walls as a painting (just like Rook),
## emerges to hurl ink orbs, then lingers. Shoot it with a paint arrow (or knock an
## orb back) while it is out to drag it onto the floor, then strike with the sword.

enum St { SLEEP, HIDE, EMERGE, ATTACK, VULN, STUN, RETURN, DEAD }

const MAX_HP := 14

var hp := MAX_HP
var hit_radius := 0.9
var st := St.SLEEP
var st_t := 0.0
var flash := 0.0
var rig: Dictionary
var painting: Node3D
var spots: Array = []      # [wall cell, normal]
var spot: Array = []
var _t := 0.0

@onready var g: Game = Game.inst


func _ready() -> void:
	add_to_group("enemy")
	rig = Actors.wraith()
	add_child(rig["root"])
	painting = Actors.wraith_painting()
	add_child(painting)
	painting.top_level = true
	painting.visible = false
	var r: Rect2i = g.L["boss_room"]
	for z in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var f := Vector2i(x, z)
			if not g.is_floor(f):
				continue
			for n in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				if g.is_mergeable(f - n):
					spots.append([f - n, n])


func wake() -> void:
	if st != St.SLEEP:
		return
	add_to_group("hittable")
	g.hud.set_boss(hp, MAX_HP, "INK WRAITH")
	g.sfx.play("ghost", 0.0, 0.0)
	g.add_shake(0.3)
	_go(St.RETURN)


func _go(s: St) -> void:
	st = s
	st_t = 0.0


func _phase2() -> bool:
	return hp <= MAX_HP / 2


func _spot_pos(sp: Array, out := 0.12) -> Vector3:
	var c := g.cell_center(sp[0])
	var n: Vector2i = sp[1]
	return c + Vector3(n.x, 0, n.y) * (Game.S * 0.5 + out)


func _process(delta: float) -> void:
	if not g.is_playing() or st == St.SLEEP:
		return
	_t += delta
	st_t += delta
	flash = max(0.0, flash - delta)
	var root: Node3D = rig["root"]
	root.visible = (flash <= 0.0 or int(flash * 24.0) % 2 == 0) and st != St.HIDE
	var p := g.player
	var to := p.global_position - global_position
	to.y = 0.0
	match st:
		St.RETURN:
			root.scale = Vector3.ONE * 1.25 * max(0.05, 1.0 - st_t / 0.4)
			if st_t > 0.4:
				_choose_spot()
				_go(St.HIDE)
		St.HIDE:
			painting.visible = true
			var n: Vector2i = spot[1]
			var n3 := Vector3(n.x, 0, n.y)
			painting.global_position = _spot_pos(spot) + Vector3(0, sin(_t * 3.0) * 0.1, 0)
			painting.global_basis = Basis.looking_at(-(n3 * 0.6 + Vector3(0, 0.9, 1.0)).normalized(), Vector3.UP)
			if st_t > (1.0 if _phase2() else 1.6):
				painting.visible = false
				global_position = _spot_pos(spot, 1.3)
				Fx.burst(g, global_position + Vector3(0, 1.5, 0), Color(0.55, 0.3, 0.95), 16, 4.0)
				g.sfx.play("merge_out", 0.0)
				_go(St.EMERGE)
		St.EMERGE:
			root.scale = Vector3.ONE * 1.25 * min(1.0, st_t / 0.4)
			rotation.y = atan2(to.x, to.z)
			if st_t > 0.45:
				_go(St.ATTACK)
		St.ATTACK:
			rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z), 6.0 * delta)
			for arm in rig["arms"]:
				arm.rotation.x = -1.2
			if st_t - delta < 0.35 and st_t >= 0.35:
				var count := 5 if _phase2() else 3
				var base := atan2(to.x, to.z)
				for i in count:
					var a := base + (i - (count - 1) / 2.0) * 0.32
					Bolt.fire(g, global_position + Vector3(0, 1.6, 0) + Vector3(sin(a), 0, cos(a)) * 1.0, Vector3(sin(a), 0, cos(a)) * 6.5, Color(0.7, 0.3, 1.0))
				g.sfx.play("shoot", 0.0)
				if _phase2() and get_tree().get_nodes_in_group("enemy").filter(func(e): return e is Bat).size() < 3:
					for i in 2:
						var b := Bat.new()
						g.add_child(b)
						b.global_position = global_position + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2))
						b.awake = true
			if st_t > 0.8:
				for arm in rig["arms"]:
					arm.rotation.x = 0.0
				_go(St.VULN)
		St.VULN:
			rig["body"].position.y = 0.3 + sin(_t * 3.0) * 0.15
			if to.length() < 1.6:
				p.hurt(1, global_position)
			if st_t > (1.2 if _phase2() else 1.8):
				_go(St.RETURN)
		St.STUN:
			rig["body"].position.y = lerp(rig["body"].position.y, -0.5, 6.0 * delta)
			rig["body"].rotation.x = lerp(rig["body"].rotation.x, 0.6, 6.0 * delta)
			rig["eyes"].scale = Vector3(1, 0.3, 1)
			if st_t > 3.0:
				rig["body"].rotation.x = 0.0
				rig["eyes"].scale = Vector3.ONE
				_go(St.RETURN)
		St.DEAD:
			root.scale = Vector3.ONE * 1.25 * max(0.05, 1.0 - st_t / 1.6)
			root.rotation.y += delta * 10.0
			if fmod(st_t, 0.2) < delta:
				Fx.burst(g, global_position + Vector3(randf_range(-1, 1), 1.5, randf_range(-1, 1)), Color(0.6, 0.3, 1.0), 10, 5.0)
			if st_t > 1.8:
				g.boss_defeated(global_position)
				queue_free()


func _choose_spot() -> void:
	var p := g.player.global_position
	var options := spots.filter(func(sp): return _spot_pos(sp).distance_to(p) > 4.0 and _spot_pos(sp).distance_to(p) < 12.0)
	if options.is_empty():
		options = spots
	spot = options[randi() % options.size()]


func _out() -> bool:
	return st == St.EMERGE or st == St.ATTACK or st == St.VULN


func arrow_hit(_dir: Vector3) -> void:
	if _out():
		flash = 0.3
		hp -= 1
		g.hud.set_boss(hp, MAX_HP, "INK WRAITH")
		g.sfx.play("hit", 0.0)
		g.add_shake(0.2)
		Fx.burst(g, global_position + Vector3(0, 1.5, 0), Color(0.75, 0.5, 1.0), 14, 4.0)
		for arm in rig["arms"]:
			arm.rotation.x = 0.0
		if hp <= 0:
			_die()
		else:
			_go(St.STUN)


func take_hit(dmg: int, _dir: Vector3) -> void:
	if st == St.STUN:
		hp -= dmg * 2
	elif st == St.VULN or st == St.ATTACK:
		hp -= dmg
	else:
		return
	flash = 0.25
	g.sfx.play("hit", 0.05)
	g.hud.set_boss(max(hp, 0), MAX_HP, "INK WRAITH")
	if hp <= 0:
		_die()


func blast_hit(dir: Vector3) -> void:
	take_hit(1, dir)


func _die() -> void:
	_go(St.DEAD)
	remove_from_group("hittable")
	remove_from_group("enemy")
	painting.visible = false
	g.add_shake(0.6)
	g.rumble(0.8, 1.0, 0.8)
	g.sfx.play("slam", 0.0)
