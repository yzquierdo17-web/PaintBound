class_name Blob
extends CharacterBody3D
## Slime enemy: wanders, chases the hero, avoids pits (unless knocked into one).

var hp := 2
var frosty := false
var hit_radius := 0.5
var knock := Vector3.ZERO
var wander_dir := Vector3.ZERO
var wander_t := 0.0
var flash := 0.0
var falling := -1.0
var model: Node3D
var parts: Dictionary
var _blink := 2.0
var _t := randf() * 10.0

@onready var g: Game = Game.inst


func _ready() -> void:
	add_to_group("hittable")
	add_to_group("enemy")
	collision_layer = 4
	collision_mask = 1 | 4
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var cs := CollisionShape3D.new()
	var sh := SphereShape3D.new()
	sh.radius = 0.45
	cs.shape = sh
	cs.position.y = 0.45
	add_child(cs)
	parts = Models.blob()
	model = parts["root"]
	add_child(model)


func _physics_process(delta: float) -> void:
	if not g.is_playing():
		return
	_t += delta
	if falling >= 0.0:
		falling += delta
		model.position.y -= delta * 6.0
		model.scale *= 0.94
		if falling > 0.6:
			queue_free()
		return
	var p := g.player
	var to := p.global_position - global_position
	to.y = 0.0
	var d := to.length()
	var dir := Vector3.ZERO
	var speed := 1.3
	if d < 7.0 and p.st != Player.St.DEAD and not p.is_merged() and g.line_clear(global_position, p.global_position):
		dir = to / max(d, 0.01)
		speed = 2.7
	else:
		wander_t -= delta
		if wander_t <= 0.0:
			wander_t = randf_range(1.0, 2.5)
			wander_dir = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized() if randf() < 0.75 else Vector3.ZERO
		dir = wander_dir
	# don't walk into pits on purpose
	if dir != Vector3.ZERO and g.is_pit(g.cell_of(global_position + dir * 0.8)):
		dir = Vector3.ZERO
		wander_t = 0.0
	velocity = dir * speed + knock
	knock = knock.move_toward(Vector3.ZERO, 30.0 * delta)
	move_and_slide()
	position.y = g.ground_y(global_position)
	if dir.length() > 0.1:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(dir.x, dir.z), 8.0 * delta)
	var sq := sin(_t * 9.0) * 0.12
	parts["body"].scale = Vector3(1.0 + sq, 1.0 - sq, 1.0 + sq)
	var angry := speed > 2.0
	for br in parts["brows"]:
		br.visible = angry
	_blink -= delta
	if _blink < -0.12:
		_blink = randf_range(1.5, 4.0)
	for e in parts["eyes"]:
		e.scale.y = 0.12 if _blink < 0.0 else (0.8 if angry else 1.0)
	flash = max(0.0, flash - delta)
	model.visible = flash <= 0.0 or int(flash * 20.0) % 2 == 0
	if g.is_pit(g.cell_of(global_position)):
		falling = 0.0
		return
	if d < 0.85:
		p.hurt(1, global_position)


func take_hit(dmg: int, dir: Vector3) -> void:
	if falling >= 0.0:
		return
	hp -= dmg
	knock = dir * 11.0
	flash = 0.3
	g.sfx.play("hit")
	if hp <= 0:
		Fx.burst(g, global_position + Vector3(0, 0.4, 0), Color(0.42, 0.85, 0.4), 14)
		if randf() < 0.4:
			Pickup.spawn(g, "heart", global_position)
		queue_free()
