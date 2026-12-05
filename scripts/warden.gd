class_name Warden
extends CharacterBody3D
## Boss: a stone golem. Chases, telegraphs and charges in a straight line, and slams
## the ground with a shockwave. Charging into a wall or pillar stuns it (double damage).
## Merging into a wall dodges both attacks.

enum St { SLEEP, CHASE, TELEGRAPH, CHARGE, STUN, SLAM, DEAD }

const MAX_HP := 16

var hp := MAX_HP
var hit_radius := 1.1
var st := St.SLEEP
var st_t := 0.0
var charge_dir := Vector3.ZERO
var flash := 0.0
var parts: Dictionary
var _t := 0.0

@onready var g: Game = Game.inst


func _ready() -> void:
	add_to_group("hittable")
	add_to_group("enemy")
	collision_layer = 4
	collision_mask = 1
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = 1.0
	sh.height = 2.6
	cs.shape = sh
	cs.position.y = 1.3
	add_child(cs)
	parts = Models.warden()
	add_child(parts["root"])
	parts["body"].position.y = -0.4
	parts["body"].rotation.x = 0.25


func wake() -> void:
	if st != St.SLEEP:
		return
	_go(St.CHASE)
	parts["body"].position.y = 0.0
	parts["body"].rotation.x = 0.0
	g.hud.set_boss(hp, MAX_HP, "THE WARDEN")
	g.add_shake(0.4)
	g.sfx.play("slam", 0.0)
	g.rumble(0.4, 0.8, 0.4)


func _go(s: St) -> void:
	st = s
	st_t = 0.0


func _physics_process(delta: float) -> void:
	if not g.is_playing() or st == St.SLEEP:
		return
	_t += delta
	st_t += delta
	var p := g.player
	var to := p.global_position - global_position
	to.y = 0.0
	var d := to.length()
	var enraged := hp <= MAX_HP / 2
	var body: Node3D = parts["body"]
	var core: MeshInstance3D = parts["core"]
	flash = max(0.0, flash - delta)
	parts["root"].visible = flash <= 0.0 or int(flash * 24.0) % 2 == 0
	core.scale = Vector3.ONE
	match st:
		St.CHASE:
			var speed := 2.6 if enraged else 2.0
			if not p.is_merged() and d > 0.1:
				velocity = to / d * speed
				_face(to, delta, 4.0)
			else:
				velocity = Vector3.ZERO
			move_and_slide()
			body.position.y = abs(sin(_t * 5.0)) * 0.12
			if d < 1.6:
				p.hurt(1, global_position)
			var wait := 1.4 if enraged else 2.2
			if st_t > wait:
				if d < 4.2 and not p.is_merged():
					_go(St.SLAM)
				else:
					_go(St.TELEGRAPH)
		St.TELEGRAPH:
			_face(to, delta, 10.0)
			core.scale = Vector3.ONE * (1.0 + sin(st_t * 30.0) * 0.4)
			body.rotation.x = lerp(body.rotation.x, 0.35, 8.0 * delta)
			if st_t > (0.5 if enraged else 0.75):
				charge_dir = Vector3(sin(rotation.y), 0, cos(rotation.y))
				body.rotation.x = 0.35
				_go(St.CHARGE)
		St.CHARGE:
			velocity = charge_dir * (16.0 if enraged else 13.0)
			move_and_slide()
			if d < 1.7:
				p.hurt(2, global_position)
			if get_slide_collision_count() > 0:
				g.add_shake(0.5)
				g.sfx.play("slam", 0.0)
				g.rumble(0.5, 1.0, 0.3)
				Fx.burst(g, global_position + charge_dir * 1.0 + Vector3(0, 1.2, 0), Color(0.6, 0.55, 0.6), 20, 6.0, 0.2)
				body.rotation.x = -0.4
				_go(St.STUN)
			elif st_t > 2.0:
				body.rotation.x = 0.0
				_go(St.CHASE)
		St.STUN:
			body.rotation.x = lerp(body.rotation.x, -0.5, 4.0 * delta)
			core.scale = Vector3.ONE * (1.3 + sin(st_t * 12.0) * 0.2)
			if st_t > 2.6:
				body.rotation.x = 0.0
				_go(St.CHASE)
		St.SLAM:
			velocity = Vector3.ZERO
			if st_t < 0.55:
				body.position.y = ease(st_t / 0.55, 0.4) * 1.6
			elif st_t < 0.7:
				body.position.y = lerp(1.6, 0.0, (st_t - 0.55) / 0.15)
			elif st_t - delta < 0.7:
				body.position.y = 0.0
				Fx.ring(g, global_position, Color(1.0, 0.75, 0.4, 1.0), 4.6, 0.45)
				Fx.burst(g, global_position + Vector3(0, 0.3, 0), Color(0.55, 0.5, 0.5), 18, 6.0, 0.2)
				g.add_shake(0.45)
				g.sfx.play("slam", 0.0)
				g.rumble(0.6, 1.0, 0.35)
				if d < 4.6:
					p.hurt(2, global_position)
			elif st_t > 1.5:
				_go(St.CHASE)
		St.DEAD:
			body.position.y = -st_t * 1.2
			body.rotation.z = sin(st_t * 30.0) * 0.05
			if fmod(st_t, 0.25) < delta:
				Fx.burst(g, global_position + Vector3(randf_range(-1, 1), 1.5, randf_range(-1, 1)), Color(1.0, 0.6, 0.2), 10, 5.0)
			if st_t > 1.8:
				g.boss_defeated(global_position)
				queue_free()
	position.y = g.ground_y(global_position)


func _face(dir: Vector3, delta: float, rate: float) -> void:
	if dir.length() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), 1.0 - exp(-rate * delta))


func take_hit(dmg: int, _dir: Vector3) -> void:
	if st == St.DEAD or st == St.SLEEP:
		return
	var real := dmg * (2 if st == St.STUN else 1)
	hp -= real
	flash = 0.25
	g.sfx.play("hit", 0.05)
	g.hud.set_boss(max(hp, 0), MAX_HP, "THE WARDEN")
	if hp <= 0:
		_go(St.DEAD)
		remove_from_group("hittable")
		remove_from_group("enemy")
		g.add_shake(0.6)
		g.rumble(0.8, 1.0, 0.8)
