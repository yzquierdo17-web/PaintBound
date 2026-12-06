class_name Anvilos
extends Foe
## Boss of the Cinder Forge: Anvilos, the Molten Golem. Blades bounce off its iron
## hide. After it STOMPS, the stomping foot glows white-hot and cracks: pound it with
## the FORGE HAMMER and the golem collapses to one knee, baring its molten core.
## Strike the core! At half health it starts hurling magma.

enum St { SLEEP, WALK, RAISE, STOMP, HOT, KNEEL, SWEEP_UP, SWEEP, THROW, DEAD }

const MAX_HP := 12

var st := St.SLEEP
var st_t := 0.0
var facing := Vector3(0, 0, 1)
var rig := {}
var _t := 0.0
var foot := 1


func _ready() -> void:
	hp = MAX_HP
	hit_radius = 1.6
	setup_body(1.2, 3.6)
	remove_from_group("enemy")
	model = Node3D.new()
	add_child(model)
	var iron := Color(0.25, 0.22, 0.24)
	var hot := Color(1.0, 0.45, 0.1)
	var torso := Node3D.new()
	torso.position.y = 2.6
	model.add_child(torso)
	rig["torso"] = torso
	Models.part(torso, Models.box(Vector3(2.2, 1.7, 1.4)), Models.mat(iron), Vector3.ZERO)
	rig["core"] = Models.part(torso, Models.sphere(0.45, 10, 6), Models.mat(hot, 2.5, false), Vector3(0, 0.1, 0.68))
	Models.part(torso, Models.box(Vector3(1.0, 0.7, 0.9)), Models.mat(iron.lightened(0.1)), Vector3(0, 1.15, 0.1))
	for e in [-1, 1]:
		Models.part(torso, Models.box(Vector3(0.2, 0.08, 0.05)), Models.mat(hot, 3.0, false), Vector3(0.22 * e, 1.2, 0.56))
	Models.part(torso, Models.box(Vector3(2.4, 0.18, 1.5)), Models.mat(Color(0.5, 0.25, 0.12)), Vector3(0, -0.9, 0))
	for sx in [-1, 1]:
		var arm := Node3D.new()
		arm.position = Vector3(1.4 * sx, 0.5, 0)
		torso.add_child(arm)
		Models.part(arm, Models.box(Vector3(0.7, 1.8, 0.7)), Models.mat(iron), Vector3(0, -0.9, 0))
		Models.part(arm, Models.box(Vector3(0.95, 0.8, 0.95)), Models.mat(iron.lightened(0.05)), Vector3(0, -2.0, 0))
		rig["arm%d" % sx] = arm
		var leg := Node3D.new()
		leg.position = Vector3(0.65 * sx, 1.7, 0)
		model.add_child(leg)
		Models.part(leg, Models.box(Vector3(0.75, 1.4, 0.75)), Models.mat(iron), Vector3(0, -0.7, 0))
		var ft := Models.part(leg, Models.box(Vector3(1.0, 0.5, 1.3)), Models.mat(iron.lightened(0.05)), Vector3(0, -1.45, 0.15))
		rig["leg%d" % sx] = leg
		rig["foot%d" % sx] = ft
	for i in 6:
		Models.part(torso, Models.box(Vector3(0.12, 0.6, 0.06)), Models.mat(hot, 2.0, false), Vector3(randf_range(-0.9, 0.9), randf_range(-0.6, 0.6), 0.71), Vector3(0, 0, randf_range(-0.6, 0.6)))


func wake() -> void:
	if st != St.SLEEP:
		return
	add_to_group("enemy")
	_go(St.WALK)
	g.hud.set_boss(hp, MAX_HP, "ANVILOS, THE MOLTEN GOLEM")
	g.sfx.play("slam", 0.0)
	g.add_shake(0.5)


func _go(s: St) -> void:
	st = s
	st_t = 0.0


func _foot_mat(heat: bool) -> void:
	var ft: MeshInstance3D = rig["foot%d" % foot]
	ft.material_override = Models.mat(Color(1.0, 0.85, 0.5), 3.0, false) if heat else Models.mat(Color(0.28, 0.25, 0.27))


func _physics_process(delta: float) -> void:
	if st == St.SLEEP or st == St.DEAD:
		return
	if not foe_tick(delta):
		return
	_t += delta
	st_t += delta
	var to := to_player()
	var d := to.length()
	var n := to / maxf(d, 0.01)
	var angry := hp <= MAX_HP / 2
	var torso: Node3D = rig["torso"]
	match st:
		St.WALK:
			facing = facing.slerp(n, minf(1.0, 2.5 * delta)).normalized()
			move_dir(facing, 1.8 if not angry else 2.4, delta)
			var sw := sin(_t * 4.0) * 0.4
			rig["leg-1"].rotation.x = sw
			rig["leg1"].rotation.x = -sw
			if d < 3.0 and st_t > 1.0:
				_go(St.SWEEP_UP)
				telegraph(4.6)
			elif st_t > 2.6:
				if angry and d > 6.0 and randf() < 0.5:
					_go(St.THROW)
				else:
					foot = -foot
					_go(St.RAISE)
					telegraph(4.6)
		St.RAISE:
			move_dir(n * 0.0, 0.0, delta)
			var leg: Node3D = rig["leg%d" % foot]
			leg.position.y = lerp(leg.position.y, 2.6, 6.0 * delta)
			leg.rotation.x = lerp(leg.rotation.x, -0.5, 6.0 * delta)
			flash = 0.05 if int(st_t * 12.0) % 2 == 0 else 0.0
			if st_t > 0.9:
				_go(St.STOMP)
		St.STOMP:
			var leg2: Node3D = rig["leg%d" % foot]
			leg2.position.y = lerp(leg2.position.y, 1.7, 30.0 * delta)
			leg2.rotation.x = lerp(leg2.rotation.x, 0.0, 30.0 * delta)
			if st_t > 0.1 and st_t - delta <= 0.1:
				var at := global_position + Vector3(0.65 * foot, 0, 0).rotated(Vector3.UP, model.rotation.y)
				g.add_shake(0.6)
				g.rumble(0.7, 1.0, 0.3)
				g.sfx.play("slam", 0.0, 3.0)
				Fx.ring(g, at, Color(1.0, 0.55, 0.2, 1.0), 4.0, 0.45)
				Fx.burst(g, at + Vector3(0, 0.3, 0), Color(1.0, 0.5, 0.15), 20, 6.0, 0.15)
				var pd := g.player.global_position - at
				pd.y = 0.0
				if pd.length() < 4.0 and not g.player.airborne and g.player.st != Player.St.ROLL:
					g.player.hurt(2, at)
				_foot_mat(true)
			if st_t > 0.3:
				_go(St.HOT)
				g.hud.toast("Its foot is white-hot! Hammer it!", 1.4)
		St.HOT:
			move_dir(Vector3.ZERO, 0.0, delta)
			if int(st_t * 8.0) % 2 == 0:
				Fx.burst(g, global_position + Vector3(0.65 * foot, 0.4, 0).rotated(Vector3.UP, model.rotation.y), Color(1.0, 0.7, 0.3), 1, 1.5, 0.08)
			if st_t > 2.4:
				_foot_mat(false)
				_go(St.WALK)
		St.KNEEL:
			move_dir(Vector3.ZERO, 0.0, delta)
			torso.position.y = lerp(torso.position.y, 1.5, 8.0 * delta)
			torso.rotation.x = lerp(torso.rotation.x, 0.45, 8.0 * delta)
			if int(st_t * 4.0) % 2 == 0:
				Fx.burst(g, rig["core"].global_position, Color(1.0, 0.6, 0.2), 1, 1.0, 0.08)
			if st_t > 4.0:
				_go(St.WALK)
		St.SWEEP_UP:
			move_dir(Vector3.ZERO, 0.0, delta)
			facing = facing.slerp(n, minf(1.0, 4.0 * delta)).normalized()
			rig["arm1"].rotation.z = lerp(rig["arm1"].rotation.z, 1.6, 6.0 * delta)
			flash = 0.05 if int(st_t * 12.0) % 2 == 0 else 0.0
			if st_t > 0.75:
				_go(St.SWEEP)
		St.SWEEP:
			rig["arm1"].rotation.z = lerp(rig["arm1"].rotation.z, -0.4, 18.0 * delta)
			if st_t > 0.08 and st_t - delta <= 0.08:
				g.sfx.play("spin", 0.0)
				var pd2 := to_player()
				if pd2.length() < 4.2 and facing.dot(pd2.normalized()) > -0.2:
					var sc := g.player.shield_check(global_position)
					if sc == 0:
						g.player.hurt(2, global_position)
					else:
						g.player._on_block(1, global_position)
						g.player.knock *= 2.0
			if st_t > 0.6:
				rig["arm1"].rotation.z = 0.0
				_go(St.WALK)
		St.THROW:
			move_dir(Vector3.ZERO, 0.0, delta)
			facing = facing.slerp(n, minf(1.0, 6.0 * delta)).normalized()
			if st_t > 0.5 and st_t - delta <= 0.5:
				for a in [-0.3, 0.0, 0.3]:
					Bolt.fire(g, global_position + Vector3(0, 3.0, 0) + n, n.rotated(Vector3.UP, a) * 9.0, Color(1.0, 0.45, 0.1))
				g.sfx.play("fire", 0.0)
			if st_t > 1.0:
				_go(St.WALK)
	if st != St.KNEEL:
		torso.position.y = lerp(torso.position.y, 2.6, 6.0 * delta)
		torso.rotation.x = lerp(torso.rotation.x, 0.0, 6.0 * delta)
	model.rotation.y = atan2(facing.x, facing.z)


func hammer_hit(_dir: Vector3) -> void:
	if st == St.HOT:
		_foot_mat(false)
		_go(St.KNEEL)
		g.sfx.play("break", 0.0)
		g.add_shake(0.5)
		Fx.burst(g, global_position + Vector3(0, 0.5, 0), Color(1.0, 0.6, 0.2), 24, 6.0, 0.16)
		g.hud.toast("It's down! Strike the core!", 1.5)
	else:
		g.sfx.play("clang", 0.0)


func stun(_t2: float) -> void:
	pass


func blast_hit(dir: Vector3) -> void:
	take_hit(1, dir)


func take_hit(dmg: int, dir: Vector3) -> void:
	if st == St.SLEEP or st == St.DEAD:
		return
	if st != St.KNEEL:
		g.sfx.play("clang", 0.05)
		Fx.burst(g, global_position + Vector3(0, 1.5, 0) - dir, Color(1.0, 0.7, 0.4), 6, 3.0, 0.07)
		if g.player.global_position.distance_to(global_position) < 3.5:
			g.player.knock = -dir * 7.0
		return
	hp -= dmg
	flash = 0.3
	g.sfx.play("hit")
	g.hud.set_boss(maxi(hp, 0), MAX_HP, "ANVILOS, THE MOLTEN GOLEM")
	if hp <= 0:
		die()


func die() -> void:
	_go(St.DEAD)
	remove_from_group("enemy")
	remove_from_group("hittable")
	g.hud.set_boss(0, 0, "")
	g.sfx.play("break", 0.0)
	g.add_shake(0.8)
	for i in 6:
		Fx.burst(g, global_position + Vector3(randf_range(-1.5, 1.5), randf_range(0.5, 3.0), randf_range(-1.5, 1.5)), Color(1.0, 0.5, 0.15), 14, 5.0, 0.16)
	g.boss_defeated(global_position)
	queue_free()
