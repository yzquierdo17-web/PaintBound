class_name Foe
extends CharacterBody3D
## Shared ground-enemy behaviour: hp, knockback, hit flash, stun, falling into pits, loot.

var hp := 2
var hit_radius := 0.5
var knock := Vector3.ZERO
var flash := 0.0
var stunned := 0.0
var falling := -1.0
var model: Node3D
var frosty := false

@onready var g: Game = Game.inst


func setup_body(radius: float, height: float) -> void:
	add_to_group("hittable")
	add_to_group("enemy")
	collision_layer = 4
	collision_mask = 1 | 4
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = radius
	sh.height = height
	cs.shape = sh
	cs.position.y = height * 0.5
	add_child(cs)


## Call at the start of _physics_process. Returns false if the foe should not act.
func foe_tick(delta: float) -> bool:
	if not g.is_playing():
		return false
	if falling >= 0.0:
		falling += delta
		model.position.y -= delta * 6.0
		model.scale *= 0.94
		if falling > 0.6:
			queue_free()
		return false
	flash = max(0.0, flash - delta)
	model.visible = flash <= 0.0 or int(flash * 20.0) % 2 == 0
	if g.is_pit(g.cell_of(global_position)):
		falling = 0.0
		return false
	if stunned > 0.0:
		stunned -= delta
		velocity = knock
		knock = knock.move_toward(Vector3.ZERO, 30.0 * delta)
		move_and_slide()
		position.y = g.ground_y(global_position)
		model.rotation.z = sin(stunned * 30.0) * 0.1
		return false
	model.rotation.z = 0.0
	return true


func move_dir(dir: Vector3, speed: float, delta: float) -> void:
	if dir != Vector3.ZERO and g.is_pit(g.cell_of(global_position + dir * 0.8)):
		dir = Vector3.ZERO
	velocity = dir * speed + knock
	knock = knock.move_toward(Vector3.ZERO, 30.0 * delta)
	move_and_slide()
	position.y = g.ground_y(global_position)


func to_player() -> Vector3:
	var to := g.player.global_position - global_position
	to.y = 0.0
	return to


func player_target_ok() -> bool:
	var p := g.player
	return p.st != Player.St.DEAD and not p.is_merged() and g.line_clear(global_position, p.global_position)


func stun(t: float) -> void:
	stunned = t
	g.sfx.play("hit", 0.0)


func take_hit(dmg: int, dir: Vector3) -> void:
	if falling >= 0.0:
		return
	hp -= dmg
	knock = dir * 11.0
	flash = 0.3
	g.sfx.play("hit")
	if hp <= 0:
		die()


func die() -> void:
	Fx.burst(g, global_position + Vector3(0, 0.5, 0), Color(0.7, 0.65, 0.8), 14)
	Pickup.drop_random(g, global_position)
	queue_free()
