class_name Knight
extends Foe
## Shield knight: blocks sword hits from the front. Hit it from behind, with a spin
## attack or with a bomb.

var rig: Dictionary
var lunge := 0.0
var wind := 0.0
var lunge_cd := 2.0
var facing := Vector3(0, 0, 1)
var elite := false
var turn := 1.8


func _ready() -> void:
	hp = 6 if elite else 4
	turn = 2.6 if elite else 1.8
	hit_radius = 0.6
	setup_body(0.5, 1.6)
	rig = Actors.knight()
	model = rig["root"]
	add_child(model)
	if elite:
		model.scale *= 1.15
		for mi in model.find_children("*", "MeshInstance3D", true, false):
			var mat = mi.material_override
			if mat is ShaderMaterial and mat.get_shader_parameter("albedo") is Color:
				var c: Color = mat.get_shader_parameter("albedo")
				var gray := c.v * 0.8
				mi.material_override = Models.mat(Color(gray, gray, gray * 1.08), mat.get_shader_parameter("emission_strength"))


func _physics_process(delta: float) -> void:
	if not foe_tick(delta):
		return
	var to := to_player()
	var d := to.length()
	var dir := Vector3.ZERO
	var speed := 1.6
	if d < 8.0 and player_target_ok():
		# turns slowly, so you can get behind it
		var want := atan2(to.x, to.z)
		var cur := atan2(facing.x, facing.z)
		var diff := wrapf(want - cur, -PI, PI)
		cur += clamp(diff, -turn * delta, turn * delta)
		facing = Vector3(sin(cur), 0, cos(cur))
		dir = facing
		lunge_cd -= delta
		if lunge_cd <= 0.0 and d < 3.2 and abs(diff) < 0.4 and wind <= 0.0:
			wind = 0.3
			lunge_cd = 2.2
			telegraph(2.0)
	if wind > 0.0:
		wind -= delta
		dir = Vector3.ZERO
		if wind <= 0.0:
			lunge = 0.35
	if lunge > 0.0:
		lunge -= delta
		speed = 7.0
		dir = facing
	model.rotation.y = atan2(facing.x, facing.z)
	rig["sword"].rotation.x = -1.2 if lunge > 0.0 else 0.0
	move_dir(dir, speed, delta)
	if d < 1.2:
		g.player.hurt(2 if lunge > 0.0 else 1, global_position)


func take_hit(dmg: int, dir: Vector3) -> void:
	# `dir` points from the hero to the knight: a frontal hit has dir opposite to facing
	if facing.dot(dir) < -0.35 and not g.player.is_spinning():
		g.sfx.play("clang", 0.05)
		Fx.burst(g, global_position + facing * 0.5 + Vector3(0, 0.9, 0), Color(1.0, 0.9, 0.5), 6, 3.0, 0.07)
		g.player.knock = -dir * 9.0
		knock = dir * 3.0
		return
	super.take_hit(dmg, dir)


func blast_hit(dir: Vector3) -> void:
	super.take_hit(3, dir)
