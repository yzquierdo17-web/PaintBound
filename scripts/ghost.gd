class_name Ghost
extends Node3D
## Ghost: drifts through walls toward the hero - and can hurt a merged painting.

var hp := 2
var hit_radius := 0.5
var flash := 0.0
var knock := Vector3.ZERO
var model: Node3D
var _t := randf() * 6.0

@onready var g: Game = Game.inst


func _ready() -> void:
	add_to_group("hittable")
	add_to_group("enemy")
	model = Actors.ghost()
	add_child(model)


func _process(delta: float) -> void:
	if not g.is_playing():
		return
	_t += delta
	var p := g.player
	var to := p.global_position - global_position
	to.y = 0.0
	var d := to.length()
	if d < 10.0 and p.st != Player.St.DEAD:
		global_position += to / max(d, 0.01) * 1.5 * delta
	global_position += knock * delta
	global_position.y = g.ground_y(global_position)
	knock = knock.move_toward(Vector3.ZERO, 20.0 * delta)
	model.position.y = 0.6 + sin(_t * 2.5) * 0.2
	model.rotation.y = atan2(to.x, to.z)
	flash = max(0.0, flash - delta)
	model.visible = flash <= 0.0 or int(flash * 20.0) % 2 == 0
	if d < 0.8 and p.invuln <= 0.0 and p.st != Player.St.FALL and p.st != Player.St.DEAD:
		if p.is_merged():
			# ghosts pull you out of the wall
			p._unmerge(true)
			p.invuln = 0.0
		p.hurt(1, global_position)


func take_hit(dmg: int, dir: Vector3) -> void:
	hp -= dmg
	flash = 0.3
	knock = dir * 8.0
	g.sfx.play("ghost", 0.1)
	if hp <= 0:
		Fx.burst(g, global_position + Vector3(0, 0.6, 0), Color(0.7, 0.95, 1.0), 16, 3.0)
		Pickup.drop_random(g, global_position)
		queue_free()


func stun(_t2: float) -> void:
	knock = -(g.player.global_position - global_position).normalized() * 6.0
