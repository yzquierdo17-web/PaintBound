class_name Archer
extends Foe
## Gray imp archer: keeps its distance and shoots arrows.

var cooldown := 2.0
var rig: Dictionary
var strafe := 1.0


func _ready() -> void:
	hp = 2
	setup_body(0.4, 1.3)
	rig = Actors.archer()
	model = rig["root"]
	add_child(model)
	cooldown = randf_range(1.0, 2.5)


func _physics_process(delta: float) -> void:
	if not foe_tick(delta):
		return
	var to := to_player()
	var d := to.length()
	var dir := Vector3.ZERO
	var sees := d < 11.0 and player_target_ok()
	if sees:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(to.x, to.z), 8.0 * delta)
		var n := to / maxf(d, 0.01)
		if d < 4.5:
			dir = -n
		elif d > 7.5:
			dir = n
		else:
			dir = Vector3(-n.z, 0, n.x) * strafe
		cooldown -= delta
		if cooldown <= 0.45 and cooldown + delta > 0.45:
			telegraph(1.7)
		if cooldown <= 0.0:
			cooldown = 2.4
			strafe = -strafe
			Arrow.fire(g, global_position + Vector3(0, 0.8, 0) + n * 0.6, n * 11.0, true)
			g.sfx.play("bow", 0.1)
	move_dir(dir, 2.4, delta)
	rig["head"].position.y = 0.78 + abs(sin(Time.get_ticks_msec() * 0.01)) * 0.04 * dir.length()
