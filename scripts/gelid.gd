class_name Gelid
extends Foe
## Mini-boss: Gelid, the Frost Knight. His shield blocks hits from the front. Raise
## your own shield and PARRY his big slash at the last moment to stagger him.

enum St { SLEEP, WALK, WINDUP, SLASH, RECOVER, STUN, THROW }

const MAX_HP := 12

var copy := false        # a painted echo in the Hall of Frames

var rig: Dictionary
var st := St.SLEEP
var st_t := 0.0
var facing := Vector3(0, 0, 1)
var blade: Node3D


func _ready() -> void:
	hp = MAX_HP
	hit_radius = 1.0
	setup_body(0.8, 2.4)
	rig = Actors.knight()
	model = rig["root"]
	add_child(model)
	model.scale = Vector3.ONE * 1.9
	if copy:
		hp = 8
		Models.tint(model, Color(0.6, 0.4, 0.9), 0.55)
	else:
		Models.frostify(model)
	blade = rig["sword"]
	Models.part(blade, Models.box(Vector3(0.18, 0.1, 1.4)), Models.mat(Color(0.6, 0.9, 1.0), 1.5), Vector3(0, 0, 0.7))
	remove_from_group("enemy")


func wake() -> void:
	if st != St.SLEEP:
		return
	add_to_group("enemy")
	st = St.WALK
	g.hud.set_boss(hp, MAX_HP, _title())
	g.sfx.play("clang", 0.0)
	if not copy:
		g.music.play_track("boss")


func _title() -> String:
	return "ECHO OF GELID" if copy else "GELID, THE FROST KNIGHT"


func _go(s: St) -> void:
	st = s
	st_t = 0.0


func _physics_process(delta: float) -> void:
	if st == St.SLEEP:
		if g.is_playing() and to_player().length() < 9.0:
			wake()
		return
	if not foe_tick(delta):
		return
	st_t += delta
	var to := to_player()
	var d := to.length()
	match st:
		St.WALK:
			var want := atan2(to.x, to.z)
			var cur := atan2(facing.x, facing.z)
			cur += clamp(wrapf(want - cur, -PI, PI), -2.2 * delta, 2.2 * delta)
			facing = Vector3(sin(cur), 0, cos(cur))
			move_dir(facing, 2.0, delta)
			if d < 3.0 and st_t > 0.8:
				_go(St.WINDUP)
				telegraph(3.0)
			elif d > 7.0 and st_t > 2.5:
				_go(St.THROW)
		St.WINDUP:
			move_dir(Vector3.ZERO, 0.0, delta)
			blade.rotation.y = lerp(blade.rotation.y, -1.8, 8.0 * delta)
			flash = 0.05 if int(st_t * 14.0) % 2 == 0 else 0.0
			if st_t > 0.75:
				_go(St.SLASH)
				_slash()
		St.SLASH:
			blade.rotation.y = lerp(blade.rotation.y, 1.8, 20.0 * delta)
			if st_t > 0.25:
				_go(St.RECOVER)
		St.RECOVER:
			blade.rotation.y = lerp(blade.rotation.y, 0.0, 5.0 * delta)
			if st_t > 0.9:
				_go(St.WALK)
		St.STUN:
			model.rotation.x = lerp(model.rotation.x, 0.35, 6.0 * delta)
			if st_t > 3.0:
				model.rotation.x = 0.0
				_go(St.WALK)
		St.THROW:
			if st_t > 0.5 and st_t - delta <= 0.5:
				var n := to.normalized()
				for a in [-0.25, 0.0, 0.25]:
					var dv := n.rotated(Vector3.UP, a)
					Bolt.fire(g, global_position + Vector3(0, 1.4, 0) + dv * 1.2, dv * 8.0, Color(0.7, 0.9, 1.0))
				g.sfx.play("freeze", 0.0)
			if st_t > 1.0:
				_go(St.WALK)
	model.rotation.y = atan2(facing.x, facing.z)


func _slash() -> void:
	var p := g.player
	var to := p.global_position - global_position
	to.y = 0
	Fx.burst(g, global_position + facing * 1.8 + Vector3(0, 1.0, 0), Color(0.7, 0.9, 1.0), 14, 4.0, 0.1)
	g.sfx.play("spin", 0.0)
	if to.length() < 3.4 and facing.dot(to.normalized()) > 0.1:
		p.hurt(2, global_position)


## Rook parried the slash.
func parried() -> void:
	_go(St.STUN)
	g.add_shake(0.3)
	Fx.burst(g, global_position + Vector3(0, 1.6, 0), Color(1, 1, 0.7), 16, 4.0, 0.1)


func take_hit(dmg: int, dir: Vector3) -> void:
	if st == St.SLEEP:
		return
	if st != St.STUN and facing.dot(dir) < -0.35 and not g.player.is_spinning():
		g.sfx.play("clang", 0.05)
		g.player.knock = -dir * 9.0
		return
	super.take_hit(dmg * (2 if st == St.STUN else 1), dir)
	knock *= 0.15
	g.hud.set_boss(max(hp, 0), MAX_HP, _title())


func fire_hit(dir: Vector3) -> void:
	super.take_hit(2, dir)
	knock *= 0.1
	g.hud.set_boss(max(hp, 0), MAX_HP, _title())


func stun(_t: float) -> void:
	pass


func die() -> void:
	g.hud.set_boss(0, 0, "")
	Fx.burst(g, global_position + Vector3(0, 1.5, 0), Color(0.7, 0.9, 1.0), 30, 6.0, 0.2)
	g.sfx.play("break", 0.0)
	if copy:
		queue_free()
		return
	g.music.play_track(g.L["music"])
	Story.gelid_defeated(g, global_position)
	queue_free()
