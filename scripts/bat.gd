class_name Bat
extends Node3D
## Bat: hovers until the hero is near, then swoops in looping arcs. Flies over pits.

var hp := 1
var frosty := false
var hit_radius := 0.45
var rig: Dictionary
var home := Vector3.ZERO
var _t := randf() * 6.0
var vel := Vector3.ZERO
var awake := false

@onready var g: Game = Game.inst


func _ready() -> void:
	add_to_group("hittable")
	add_to_group("enemy")
	rig = Actors.bat()
	add_child(rig["root"])
	rig["root"].position.y = 1.4
	home = global_position


func _process(delta: float) -> void:
	if not g.is_playing():
		return
	_t += delta
	var flap := sin(_t * 22.0) * 0.8
	rig["wings"][0].rotation.z = flap
	rig["wings"][1].rotation.z = -flap
	var p := g.player
	var to := p.global_position - global_position
	to.y = 0.0
	if not awake and to.length() < 7.0:
		awake = true
	var target := home + Vector3(sin(_t), 0, cos(_t * 0.7)) * 0.8
	if awake and p.st != Player.St.DEAD:
		var orbit := Vector3(sin(_t * 2.2), 0, cos(_t * 2.2)) * (1.8 + sin(_t * 0.9) * 1.6)
		target = p.global_position + orbit
	var want := (target - global_position)
	want.y = 0
	vel = vel.lerp(want.limit_length(1.0) * 5.0, 2.5 * delta)
	var nxt := global_position + vel * delta
	if not g.is_mergeable(g.cell_of(nxt)) and g.raw_at(g.cell_of(nxt)) != "T":
		global_position = nxt
	else:
		vel = -vel
	rig["root"].position.y = 1.2 + sin(_t * 3.0) * 0.25
	global_position.y = lerp(global_position.y, g.ground_y(global_position), 4.0 * delta)
	rig["root"].rotation.y = atan2(vel.x, vel.z)
	if to.length() < 0.8:
		p.hurt(1, global_position)


func take_hit(_dmg: int, dir: Vector3) -> void:
	hp -= 1
	g.sfx.play("hit")
	if hp <= 0:
		Fx.burst(g, global_position + Vector3(0, 1.2, 0), Color(0.5, 0.35, 0.65), 10)
		Pickup.drop_random(g, global_position)
		queue_free()
	else:
		vel = dir * 8.0


func stun(_t2: float) -> void:
	take_hit(1, Vector3.ZERO)
