class_name Kestrel
extends Foe
## Kestrel, the masked bounty-painter: Rook's rival. A fast duelist who guards against
## frontal sword swings and counters them. Wait for her dashing slash, then PARRY it
## (or roll away and hit her while she recovers). Each duel she gets a little better.

enum St { IDLE, CIRCLE, WINDUP, DASH, RECOVER, STUN, THROW, YIELD }

var duel := 1
var max_hp := 8
var rig: Dictionary
var st := St.IDLE
var st_t := 0.0
var facing := Vector3(0, 0, 1)
var dash_dir := Vector3.ZERO
var strafe := 1.0
var _hit_player := false
var _counter := false


func _ready() -> void:
	max_hp = [8, 11, 14][clampi(duel - 1, 0, 2)]
	hp = max_hp
	hit_radius = 0.6
	setup_body(0.45, 1.7)
	remove_from_group("enemy")
	rig = Actors.character(Actors.KESTREL)
	model = rig["root"]
	add_child(model)
	Kestrel.add_mask(rig, true)


static func add_mask(r: Dictionary, on: bool) -> void:
	var head: Node3D = r["head"]
	var mk := Node3D.new()
	mk.name = "Mask"
	head.add_child(mk)
	Models.part(mk, Models.box(Vector3(0.36, 0.12, 0.06)), Models.mat(Color(0.95, 0.95, 0.92) if on else Color(0.9, 0.3, 0.25), 0.2), Vector3(0, 0.03, 0.2) if on else Vector3(0.12, 0.2, 0.08), Vector3(0, 0, 0) if on else Vector3(0, 0, 0.5))


func wake() -> void:
	if st != St.IDLE:
		return
	add_to_group("enemy")
	st = St.CIRCLE
	st_t = 0.0
	g.hud.set_boss(hp, max_hp, "KESTREL, THE MASKED RIVAL")
	g.music.play_track("rival")
	Story2.kestrel_intro(g, duel)


func _go(s: St) -> void:
	st = s
	st_t = 0.0


func _physics_process(delta: float) -> void:
	if not foe_tick(delta):
		return
	st_t += delta
	var to := to_player()
	var d := to.length()
	var n := to / maxf(d, 0.01)
	var spd := 1.0 + (duel - 1) * 0.15
	match st:
		St.IDLE:
			velocity = Vector3.ZERO
			if d < 9.0:
				wake()
		St.CIRCLE:
			facing = facing.slerp(n, minf(1.0, 10.0 * delta)).normalized()
			var dir := Vector3(-n.z, 0, n.x) * strafe + n * (d - 3.6) * 0.5
			move_dir(dir.normalized() if dir.length() > 0.1 else Vector3.ZERO, 4.2 * spd, delta)
			if st_t > 1.6 / spd:
				strafe = -strafe
				if duel >= 2 and d > 5.0 and randf() < 0.5:
					_go(St.THROW)
				else:
					_go(St.WINDUP)
					telegraph(2.0)
		St.WINDUP:
			move_dir(Vector3.ZERO, 0.0, delta)
			facing = facing.slerp(n, minf(1.0, 12.0 * delta)).normalized()
			model.scale.y = lerp(model.scale.y, 0.88, 12.0 * delta)
			flash = 0.05 if int(st_t * 14.0) % 2 == 0 else 0.0
			if st_t > (0.5 if not _counter else 0.25) / spd:
				_counter = false
				model.scale.y = 1.0
				dash_dir = facing
				_hit_player = false
				_go(St.DASH)
				g.sfx.play("swing", 0.0, 2.0)
		St.DASH:
			move_dir(dash_dir, 15.0, delta)
			if int(st_t * 40.0) % 2 == 0:
				Fx.burst(g, global_position + Vector3(0, 0.8, 0), Color(0.9, 0.3, 0.25), 1, 0.5, 0.08)
			if not _hit_player and d < 1.4:
				_hit_player = true
				var p := g.player
				var sc := p.shield_check(global_position)
				if sc > 0:
					p._on_block(sc, global_position)
					if sc == 1:
						knock = -dash_dir * 6.0
						_go(St.RECOVER)
				else:
					p.hurt(2, global_position)
			if st_t > 0.32 and st == St.DASH:
				_go(St.RECOVER)
		St.RECOVER:
			move_dir(Vector3.ZERO, 0.0, delta)
			if st_t > 0.7 / spd:
				_go(St.CIRCLE)
		St.STUN:
			move_dir(Vector3.ZERO, 0.0, delta)
			model.rotation.z = sin(st_t * 20.0) * 0.08
			if int(st_t * 6.0) % 2 == 0:
				Fx.burst(g, global_position + Vector3(0, 2.0, 0), Color(1, 1, 0.5), 1, 1.0, 0.06)
			if st_t > 2.2:
				model.rotation.z = 0.0
				_go(St.CIRCLE)
		St.THROW:
			move_dir(Vector3.ZERO, 0.0, delta)
			facing = n
			if st_t > 0.35 and st_t - delta <= 0.35:
				for a in [-0.25, 0.0, 0.25]:
					var v := n.rotated(Vector3.UP, a) * 11.0
					Bolt.fire(g, global_position + Vector3(0, 1.0, 0) + n * 0.6, v, Color(0.9, 0.3, 0.25))
				g.sfx.play("swing", 0.1)
			if st_t > 0.8:
				_go(St.CIRCLE)
		St.YIELD:
			velocity = Vector3.ZERO
	model.rotation.y = atan2(facing.x, facing.z)


func parried() -> void:
	if st == St.YIELD:
		return
	_go(St.STUN)
	g.add_shake(0.25)
	g.hud.toast("She's open! Strike!", 1.0)


func stun(_t: float) -> void:
	if st == St.CIRCLE or st == St.RECOVER:
		_go(St.STUN)
		st_t = 1.0


func take_hit(dmg: int, dir: Vector3) -> void:
	if st == St.IDLE or st == St.YIELD:
		return
	var guarded := (st == St.CIRCLE or st == St.WINDUP or st == St.THROW) and facing.dot(dir) < -0.2 and not g.player.is_spinning()
	if guarded:
		# she turns your blade aside and answers with a quick counter
		g.sfx.play("clang", 0.05)
		Fx.burst(g, global_position + facing * 0.5 + Vector3(0, 1.0, 0), Color(1.0, 0.9, 0.5), 6, 3.0, 0.07)
		g.player.knock = -dir * 8.0
		_counter = true
		_go(St.WINDUP)
		telegraph(2.0)
		return
	hp -= dmg * (2 if st == St.STUN else 1)
	knock = dir * 6.0
	flash = 0.3
	g.sfx.play("hit")
	g.hud.set_boss(maxi(hp, 0), max_hp, "KESTREL, THE MASKED RIVAL")
	if hp <= 0:
		_yield()
	elif st != St.STUN:
		_go(St.RECOVER)


func blast_hit(dir: Vector3) -> void:
	_go(St.STUN)
	take_hit(2, dir)


func arrow_hit(dir: Vector3) -> void:
	if st == St.CIRCLE and facing.dot(dir) < -0.2:
		g.sfx.play("clang", 0.05)
		return
	take_hit(1, dir)


func _yield() -> void:
	_go(St.YIELD)
	remove_from_group("enemy")
	remove_from_group("hittable")
	g.hud.set_boss(0, 0, "")
	model.rotation.x = 0.25
	Story2.kestrel_defeated(g, duel, self)
