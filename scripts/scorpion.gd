class_name Scorpion
extends Foe
## Desert scorpion. Its pincers block sword hits from the front; it raises its tail
## (watch for the "!") before stabbing. The Paint Ring flips it onto its back.

var rig := {}
var st := 0       # 0 walk, 1 windup, 2 stab, 3 recover, 4 flipped
var st_t := 0.0
var cd := 1.0
var _t := 0.0


func _ready() -> void:
	hp = 3
	hit_radius = 0.7
	setup_body(0.6, 0.9)
	model = Node3D.new()
	add_child(model)
	var shell := Color(0.62, 0.32, 0.18)
	var dark := Color(0.38, 0.18, 0.1)
	Models.part(model, Models.sphere(0.5, 10, 6), Models.mat(shell), Vector3(0, 0.38, 0), Vector3.ZERO, Vector3(1.0, 0.55, 1.3))
	Models.part(model, Models.sphere(0.28, 8, 5), Models.mat(shell.lightened(0.1)), Vector3(0, 0.42, 0.55))
	for sx in [-1, 1]:
		var claw := Node3D.new()
		claw.position = Vector3(0.38 * sx, 0.35, 0.65)
		model.add_child(claw)
		Models.part(claw, Models.box(Vector3(0.14, 0.12, 0.45)), Models.mat(dark), Vector3(0, 0, 0.2))
		Models.part(claw, Models.sphere(0.17, 8, 5), Models.mat(shell), Vector3(0, 0, 0.48), Vector3.ZERO, Vector3(1, 0.6, 1.3))
		rig["claw%d" % sx] = claw
		for i in 3:
			Models.part(model, Models.box(Vector3(0.5, 0.06, 0.06)), Models.mat(dark), Vector3(0.45 * sx, 0.2, -0.25 + i * 0.25), Vector3(0, 0, -0.5 * sx))
	for e in [-1, 1]:
		Models.part(model, Models.sphere(0.06, 6, 4), Models.mat(Color(0.1, 0.05, 0.05), 0.5, false), Vector3(0.1 * e, 0.6, 0.75))
	var tail := Node3D.new()
	tail.position = Vector3(0, 0.45, -0.55)
	model.add_child(tail)
	rig["tail"] = tail
	for i in 4:
		Models.part(tail, Models.sphere(0.16 - i * 0.015, 8, 5), Models.mat(shell), Vector3(0, i * 0.22, -i * 0.1))
	Models.spike(tail, Vector3(0, 0.9, -0.3), Vector3(0, -0.3, 1), 0.08, 0.35, Models.mat(Color(0.2, 0.9, 0.35), 0.8))


func _physics_process(delta: float) -> void:
	if not foe_tick(delta):
		return
	_t += delta
	st_t += delta
	cd -= delta
	var to := to_player()
	var d := to.length()
	var n := to / maxf(d, 0.01)
	var tail: Node3D = rig["tail"]
	match st:
		0:
			var dir := Vector3.ZERO
			if d < 9.0 and player_target_ok():
				dir = n
				model.rotation.y = lerp_angle(model.rotation.y, atan2(n.x, n.z), 6.0 * delta)
			move_dir(dir, 2.6, delta)
			tail.rotation.x = lerp(tail.rotation.x, 0.0, 6.0 * delta)
			if d < 2.4 and cd <= 0.0:
				st = 1
				st_t = 0.0
				telegraph(1.6)
		1:
			move_dir(Vector3.ZERO, 0.0, delta)
			tail.rotation.x = lerp(tail.rotation.x, -0.6, 10.0 * delta)
			flash = 0.05 if int(st_t * 14.0) % 2 == 0 else 0.0
			if st_t > 0.5:
				st = 2
				st_t = 0.0
		2:
			tail.rotation.x = lerp(tail.rotation.x, 1.4, 30.0 * delta)
			if st_t < 0.05:
				var f := Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
				var hitp := global_position + f * 1.4
				var pd := g.player.global_position - hitp
				pd.y = 0.0
				if pd.length() < 1.2:
					g.player.hurt(2, global_position)
			if st_t > 0.2:
				st = 3
				st_t = 0.0
		3:
			move_dir(Vector3.ZERO, 0.0, delta)
			if st_t > 0.8:
				st = 0
				cd = 1.4
		4:
			move_dir(Vector3.ZERO, 0.0, delta)
			model.rotation.z = lerp(model.rotation.z, PI, 12.0 * delta)
			if st_t > 3.0:
				model.rotation.z = 0.0
				st = 0
	for i in 2:
		var cl: Node3D = rig["claw%d" % [-1, 1][i]]
		cl.rotation.y = sin(_t * 5.0 + i) * 0.15


func ring_hit(_dir: Vector3) -> void:
	st = 4
	st_t = 0.0
	g.sfx.play("bonk", 0.0)


func stun(t: float) -> void:
	if st != 4:
		super.stun(t)


func take_hit(dmg: int, dir: Vector3) -> void:
	var f := Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
	if st == 0 and f.dot(dir) < -0.4 and not g.player.is_spinning():
		g.sfx.play("clang", 0.05)
		g.player.knock = -dir * 6.0
		return
	super.take_hit(dmg * (2 if st == 4 else 1), dir)
