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
var champion := ""       # bounty elite: named, tougher, gold aura
var _aura_t := 0.0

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
	if champion != "":
		_aura_t += delta
		if _aura_t > 0.12:
			_aura_t = 0.0
			Fx.burst(g, global_position + Vector3(randf_range(-0.5, 0.5), randf_range(0.3, 1.4), randf_range(-0.5, 0.5)), Color(1.0, 0.8, 0.25), 1, 1.2, 0.08)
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
	if champion != "":
		Story2.champion_defeated(g, champion, global_position)
	queue_free()


## Makes this foe a named bounty champion: bigger, tougher, gold-tinted.
func make_champion(id: String) -> void:
	champion = id
	hp = hp * 2 + 3
	hit_radius *= 1.3
	if model:
		model.scale *= 1.35
		Models.tint(model, Color(1.0, 0.78, 0.3), 0.35)


## A "!" pops over the foe's head just before it attacks, so you know to dodge or block.
func telegraph(height := 1.9) -> void:
	Foe.warn(g, self, height)


static func warn(game: Game, who: Node3D, height := 1.9) -> void:
	var l := Label3D.new()
	l.text = "!"
	l.font_size = 96
	l.outline_size = 18
	l.modulate = Color(1.0, 0.25, 0.2)
	l.outline_modulate = Color(1, 1, 1)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.pixel_size = 0.006
	who.add_child(l)
	l.position = Vector3(0, height, 0)
	l.scale = Vector3.ONE * 0.3
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector3.ONE * 1.2, 0.08)
	tw.tween_property(l, "scale", Vector3.ONE, 0.08)
	tw.tween_interval(0.3)
	tw.tween_callback(l.queue_free)
	game.sfx.play("target", 0.2, -10.0)
