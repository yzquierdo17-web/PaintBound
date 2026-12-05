class_name Spitter
extends Node3D
## Lives in water. Pops up, aims and spits a rock (bat it back with the sword).

enum St { UNDER, RISE, AIM, SINK }

var hp := 2
var hit_radius := 0.6
var st := St.UNDER
var st_t := 0.0
var flash := 0.0
var rig: Dictionary

@onready var g: Game = Game.inst


func _ready() -> void:
	add_to_group("hittable")
	add_to_group("enemy")
	rig = Monsters.spitter()
	add_child(rig["root"])
	st_t = randf() * 2.0


func _process(delta: float) -> void:
	if not g.is_playing():
		return
	st_t += delta
	flash = max(0.0, flash - delta)
	var root: Node3D = rig["root"]
	var p := g.player
	var to := p.global_position - global_position
	to.y = 0
	var d := to.length()
	match st:
		St.UNDER:
			root.position.y = -1.2
			visible = false
			if st_t > 2.0 and d < 12.0 and d > 3.0:
				st = St.RISE
				st_t = 0.0
				visible = true
				Fx.burst(g, global_position + Vector3(0, -0.2, 0), Color(0.6, 0.85, 1.0), 8, 2.5, 0.08)
				g.sfx.play("splash", 0.2, -10.0)
		St.RISE:
			root.position.y = lerp(-1.2, -0.45, min(1.0, st_t / 0.4))
			if st_t > 0.45:
				st = St.AIM
				st_t = 0.0
		St.AIM:
			rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z), 8.0 * delta)
			root.position.y = -0.45 + sin(st_t * 6.0) * 0.05
			if st_t > 0.9 and st_t - delta <= 0.9 and not p.is_merged():
				var n := to.normalized()
				Bolt.fire(g, global_position + Vector3(0, 0.0, 0) + n * 0.7, n * 8.0, Color(0.6, 0.5, 0.4))
				g.sfx.play("shoot", 0.1)
			if st_t > 1.5 or d < 2.5:
				st = St.SINK
				st_t = 0.0
		St.SINK:
			root.position.y = lerp(-0.45, -1.2, min(1.0, st_t / 0.35))
			if st_t > 0.4:
				st = St.UNDER
				st_t = 0.0
	root.visible = flash <= 0.0 or int(flash * 20.0) % 2 == 0


func take_hit(dmg: int, _dir: Vector3) -> void:
	if st == St.UNDER:
		return
	hp -= dmg
	flash = 0.3
	g.sfx.play("hit")
	if hp <= 0:
		Fx.burst(g, global_position, Color(0.95, 0.45, 0.4), 14, 4.0)
		Pickup.drop_random(g, global_position + Vector3(0, 0, 0))
		queue_free()
	else:
		st = St.SINK
		st_t = 0.0


func arrow_hit(d: Vector3) -> void:
	take_hit(1, d)
