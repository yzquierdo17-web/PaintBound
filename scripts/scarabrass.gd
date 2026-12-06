class_name Scarabrass
extends Foe
## Boss of the Sandscar Ruins: Scarabrass, a scarab of living brass. Its shell shrugs
## off swords. When it rears up to charge, hit it with the PAINT RING to flip it onto
## its back (or let it ram a wall and stun itself), then strike its soft belly.

enum St { SLEEP, WALK, WINDUP, CHARGE, DAZED, FLIPPED, SUMMON, DEAD }

const MAX_HP := 14

var st := St.SLEEP
var st_t := 0.0
var facing := Vector3(0, 0, 1)
var rig := {}
var charge_dir := Vector3.ZERO
var _legs: Array = []
var _t := 0.0
var summons := 0


func _ready() -> void:
	hp = MAX_HP
	hit_radius = 1.5
	setup_body(1.3, 1.6)
	remove_from_group("enemy")
	model = Node3D.new()
	add_child(model)
	var brass := Color(0.85, 0.62, 0.25)
	var dark := Color(0.3, 0.2, 0.12)
	var body := Node3D.new()
	model.add_child(body)
	rig["body"] = body
	Models.part(body, Models.sphere(1.4, 14, 8), Models.mat(dark), Vector3(0, 0.9, 0), Vector3.ZERO, Vector3(1.0, 0.5, 1.25))
	for sx in [-1, 1]:
		var wing := Node3D.new()
		wing.position = Vector3(0.05 * sx, 1.2, -0.1)
		body.add_child(wing)
		Models.part(wing, Models.sphere(1.0, 12, 7), Models.mat(brass, 0.25), Vector3(0.62 * sx, 0.1, 0), Vector3.ZERO, Vector3(0.7, 0.45, 1.6))
		Models.part(wing, Models.box(Vector3(0.08, 0.08, 2.6)), Models.mat(Color(0.45, 0.85, 0.7), 1.0), Vector3(0.95 * sx, 0.5, 0))
		rig["wing%d" % sx] = wing
	var head := Node3D.new()
	head.position = Vector3(0, 0.9, 1.6)
	body.add_child(head)
	Models.part(head, Models.sphere(0.6, 12, 7), Models.mat(brass.darkened(0.2)), Vector3.ZERO, Vector3.ZERO, Vector3(1.2, 0.8, 0.9))
	Models.spike(head, Vector3(0, 0.3, 0.3), Vector3(0, 1, 0.8), 0.18, 1.1, Models.mat(brass, 0.4))
	for e in [-1, 1]:
		Models.part(head, Models.sphere(0.13, 8, 5), Models.mat(Color(0.3, 1.0, 0.75), 2.0, false), Vector3(0.35 * e, 0.15, 0.45))
	# soft glowing belly, only visible when flipped
	Models.part(body, Models.sphere(1.0, 12, 6), Models.mat(Color(1.0, 0.55, 0.45), 0.8), Vector3(0, 0.55, 0), Vector3.ZERO, Vector3(0.9, 0.3, 1.1))
	for i in 6:
		var leg := Node3D.new()
		var sx := -1 if i < 3 else 1
		leg.position = Vector3(1.0 * sx, 0.6, -0.8 + (i % 3) * 0.8)
		body.add_child(leg)
		Models.part(leg, Models.box(Vector3(1.1, 0.14, 0.14)), Models.mat(dark), Vector3(0.5 * sx, -0.2, 0), Vector3(0, 0, -0.6 * sx))
		_legs.append(leg)


func wake() -> void:
	if st != St.SLEEP:
		return
	add_to_group("enemy")
	_go(St.WALK)
	g.hud.set_boss(hp, MAX_HP, "SCARABRASS, THE GILDED SHELL")
	g.sfx.play("slam", 0.0)
	g.add_shake(0.4)


func _go(s: St) -> void:
	st = s
	st_t = 0.0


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
	var body: Node3D = rig["body"]
	var spd := 1.0 if hp > MAX_HP / 2 else 1.3
	match st:
		St.WALK:
			facing = facing.slerp(n, minf(1.0, 3.0 * delta)).normalized()
			move_dir(facing, 2.4 * spd, delta)
			_wings(0.0, delta)
			if st_t > 2.2 / spd:
				if hp <= MAX_HP / 2 and summons < 3 and randf() < 0.35:
					_go(St.SUMMON)
				else:
					_go(St.WINDUP)
					telegraph(3.2)
		St.WINDUP:
			move_dir(Vector3.ZERO, 0.0, delta)
			facing = facing.slerp(n, minf(1.0, 6.0 * delta)).normalized()
			body.rotation.x = lerp(body.rotation.x, -0.35, 8.0 * delta)
			_wings(0.9, delta)
			flash = 0.05 if int(st_t * 12.0) % 2 == 0 else 0.0
			if st_t > 1.0 / spd:
				charge_dir = facing
				_go(St.CHARGE)
				g.sfx.play("roll", 0.0, 4.0)
		St.CHARGE:
			body.rotation.x = lerp(body.rotation.x, 0.1, 10.0 * delta)
			_wings(0.4, delta)
			var ahead := g.cell_of(global_position + charge_dir * 1.8)
			if g.is_solid(ahead) or st_t > 2.5:
				g.add_shake(0.5)
				g.sfx.play("slam", 0.0)
				Fx.burst(g, global_position + charge_dir * 1.6 + Vector3(0, 1.0, 0), Color(0.75, 0.62, 0.45), 18, 5.0, 0.15)
				_go(St.DAZED)
			else:
				move_dir(charge_dir, 11.0 * spd, delta)
				if int(st_t * 20.0) % 2 == 0:
					Fx.burst(g, global_position, Color(0.85, 0.72, 0.5), 2, 2.0, 0.12)
			var pd := to_player()
			if pd.length() < 2.0:
				var sc := g.player.shield_check(global_position)
				if sc == 0:
					g.player.hurt(2, global_position)
				else:
					g.player._on_block(1, global_position)
		St.DAZED:
			move_dir(Vector3.ZERO, 0.0, delta)
			_wings(0.0, delta)
			body.rotation.z = sin(st_t * 18.0) * 0.06
			if int(st_t * 5.0) % 2 == 0:
				Fx.burst(g, global_position + Vector3(0, 2.6, 0), Color(1, 1, 0.5), 1, 1.0, 0.07)
			if st_t > 2.0:
				body.rotation.z = 0.0
				_go(St.WALK)
		St.FLIPPED:
			move_dir(Vector3.ZERO, 0.0, delta)
			body.rotation.z = lerp(body.rotation.z, PI, 10.0 * delta)
			for i in _legs.size():
				_legs[i].rotation.x = sin(_t * 30.0 + i) * 0.5
			if st_t > 3.2:
				_go(St.WALK)
		St.SUMMON:
			move_dir(Vector3.ZERO, 0.0, delta)
			_wings(1.2, delta)
			if st_t > 0.6 and st_t - delta <= 0.6:
				summons += 1
				for k in 2:
					var b := Blob.new()
					g.add_child(b)
					b.global_position = global_position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3))
					Models.tint(b.model, Color(0.85, 0.62, 0.25), 0.6)
				g.sfx.play("ghost", 0.0)
			if st_t > 1.2:
				_go(St.WALK)
	if st != St.FLIPPED:
		body.rotation.z = lerp(body.rotation.z, 0.0, 10.0 * delta) if st != St.DAZED else body.rotation.z
		for i in _legs.size():
			_legs[i].rotation.x = sin(_t * 14.0 + i * 1.7) * 0.35 * minf(1.0, velocity.length())
	model.rotation.y = atan2(facing.x, facing.z)


func _wings(open: float, delta: float) -> void:
	for sx in [-1, 1]:
		var w: Node3D = rig["wing%d" % sx]
		w.rotation.z = lerp(w.rotation.z, open * sx, 8.0 * delta)


func ring_hit(_dir: Vector3) -> void:
	if st == St.WINDUP or st == St.CHARGE:
		_go(St.FLIPPED)
		g.sfx.play("bonk", 0.0, 2.0)
		g.add_shake(0.4)
		g.hud.toast("It flipped over! Strike its belly!", 1.5)
	else:
		g.sfx.play("clink", 0.0)


func stun(_t2: float) -> void:
	pass


func blast_hit(dir: Vector3) -> void:
	if st == St.WALK or st == St.WINDUP:
		_go(St.DAZED)
	take_hit(1, dir)


func take_hit(dmg: int, dir: Vector3) -> void:
	if st == St.SLEEP or st == St.DEAD:
		return
	if st != St.FLIPPED and st != St.DAZED:
		g.sfx.play("clang", 0.05)
		Fx.burst(g, global_position + Vector3(0, 1.4, 0) - dir, Color(1.0, 0.85, 0.4), 6, 3.0, 0.07)
		if g.player.global_position.distance_to(global_position) < 3.5:
			g.player.knock = -dir * 7.0
		return
	hp -= dmg
	flash = 0.3
	g.sfx.play("hit")
	g.hud.set_boss(maxi(hp, 0), MAX_HP, "SCARABRASS, THE GILDED SHELL")
	if hp <= 0:
		die()


func die() -> void:
	_go(St.DEAD)
	remove_from_group("enemy")
	remove_from_group("hittable")
	g.hud.set_boss(0, 0, "")
	g.sfx.play("break", 0.0)
	g.add_shake(0.6)
	for i in 5:
		Fx.burst(g, global_position + Vector3(randf_range(-1.5, 1.5), randf_range(0.5, 2.0), randf_range(-1.5, 1.5)), Color(0.85, 0.62, 0.25), 14, 5.0, 0.16)
	var at := global_position
	g.boss_defeated(at)
	queue_free()
