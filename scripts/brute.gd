class_name Brute
extends Foe
## Club-swinging ogre: slow, tough, telegraphs a big smash. Strike while it recovers.

enum St { WALK, WINDUP, SMASH, RECOVER }

var rig: Dictionary
var st := St.WALK
var st_t := 0.0
var cd := 1.0


func _ready() -> void:
	hp = 6
	hit_radius = 0.9
	setup_body(0.7, 2.2)
	rig = Monsters.brute()
	model = rig["root"]
	add_child(model)


func _physics_process(delta: float) -> void:
	if not foe_tick(delta):
		return
	st_t += delta
	cd -= delta
	var to := to_player()
	var d := to.length()
	var arm: Node3D = rig["arm"]
	match st:
		St.WALK:
			var dir := Vector3.ZERO
			if d < 10.0 and player_target_ok():
				dir = to / maxf(d, 0.01)
				model.rotation.y = lerp_angle(model.rotation.y, atan2(to.x, to.z), 5.0 * delta)
			move_dir(dir, 1.7, delta)
			rig["body"].rotation.z = sin(st_t * 6.0) * 0.05 * dir.length()
			if d < 2.6 and cd <= 0.0:
				st = St.WINDUP
				st_t = 0.0
				telegraph(2.8)
			elif frosty and d > 4.5 and d < 11.0 and cd <= -1.5:
				# yetis lob snowballs
				cd = 1.5
				var n := to / maxf(d, 0.01)
				Bolt.fire(g, global_position + Vector3(0, 2.2, 0) + n * 1.0, n * 9.0, Color(0.97, 0.98, 1.0))
				g.sfx.play("swing", 0.1)
		St.WINDUP:
			move_dir(Vector3.ZERO, 0.0, delta)
			arm.rotation.x = lerp(arm.rotation.x, -2.6, 8.0 * delta)
			flash = 0.05 if int(st_t * 12.0) % 2 == 0 else 0.0
			if st_t > 0.65:
				st = St.SMASH
				st_t = 0.0
		St.SMASH:
			arm.rotation.x = lerp(arm.rotation.x, 0.6, 25.0 * delta)
			if st_t > 0.08 and st_t - delta <= 0.08:
				var f := Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
				var at := global_position + f * 1.6
				Fx.ring(g, at, Color(0.9, 0.85, 0.7), 2.2, 0.3)
				Fx.burst(g, at + Vector3(0, 0.2, 0), Color(0.7, 0.6, 0.5), 12, 4.0, 0.15)
				g.add_shake(0.3)
				g.sfx.play("slam", 0.1, -4.0)
				var pd := g.player.global_position - at
				pd.y = 0
				if pd.length() < 2.0:
					g.player.hurt(2, global_position)
			if st_t > 0.2:
				st = St.RECOVER
				st_t = 0.0
		St.RECOVER:
			move_dir(Vector3.ZERO, 0.0, delta)
			arm.rotation.x = lerp(arm.rotation.x, 0.0, 3.0 * delta)
			if st_t > 1.0:
				st = St.WALK
				cd = 1.2


func take_hit(dmg: int, dir: Vector3) -> void:
	super.take_hit(dmg * (2 if st == St.RECOVER else 1), dir)
	knock *= 0.25
