class_name Wolf
extends Foe
## Grayfang: circles you, then lunges. Lock on and dodge-roll!

var rig: Dictionary
var circle := 1.0
var lunge := 0.0
var crouch := 0.0
var cd := 2.0
var _t := 0.0


func _ready() -> void:
	hp = 3
	hit_radius = 0.6
	setup_body(0.45, 1.0)
	rig = Monsters.wolf()
	model = rig["root"]
	add_child(model)
	circle = 1.0 if randf() < 0.5 else -1.0


func _physics_process(delta: float) -> void:
	if not foe_tick(delta):
		return
	_t += delta
	var to := to_player()
	var d := to.length()
	var dir := Vector3.ZERO
	var speed := 4.5
	if d < 11.0 and player_target_ok():
		var n := to / maxf(d, 0.01)
		cd -= delta
		if crouch > 0.0:
			# telegraph: crouch and growl, then pounce
			crouch -= delta
			model.scale.y = lerp(model.scale.y, 0.8, 10.0 * delta)
			if crouch <= 0.0:
				lunge = 0.45
				model.scale.y = 1.0
				g.sfx.play("bark", 0.4, -6.0)
		elif lunge > 0.0:
			lunge -= delta
			dir = n
			speed = 10.0
		elif cd <= 0.0 and d < 6.0:
			crouch = 0.35
			cd = randf_range(2.0, 3.2)
			telegraph(1.4)
		else:
			var tangent := Vector3(-n.z, 0, n.x) * circle
			dir = (tangent + n * (d - 4.0) * 0.4).normalized()
		model.rotation.y = lerp_angle(model.rotation.y, atan2(n.x, n.z) if lunge > 0.0 else atan2(dir.x, dir.z), 10.0 * delta)
	move_dir(dir, speed, delta)
	var legs: Array = rig["legs"]
	for i in legs.size():
		legs[i].rotation.x = sin(_t * 16.0 + i * PI) * 0.6 * dir.length()
	rig["tail"].rotation.y = sin(_t * 8.0) * 0.4
	if d < 1.1:
		g.player.hurt(2 if lunge > 0.0 else 1, global_position)
