class_name Mage
extends Node3D
## Smudge Mage: blinks around the room and throws ink orbs (knock them back!).

enum St { HIDDEN, APPEAR, CAST, VANISH }

var hp := 3
var hit_radius := 0.6
var st := St.HIDDEN
var st_t := 0.0
var flash := 0.0
var rig: Dictionary
var home := Vector3.ZERO

@onready var g: Game = Game.inst


func _ready() -> void:
	add_to_group("hittable")
	add_to_group("enemy")
	rig = Monsters.mage()
	add_child(rig["root"])
	rig["root"].scale = Vector3.ZERO
	home = global_position
	visible = false
	st_t = randf() * 1.5


func _process(delta: float) -> void:
	if not g.is_playing():
		return
	st_t += delta
	flash = max(0.0, flash - delta)
	var root: Node3D = rig["root"]
	var p := g.player
	var to := p.global_position - global_position
	to.y = 0
	root.position.y = 0.3 + sin(st_t * 3.0) * 0.12
	match st:
		St.HIDDEN:
			visible = false
			if st_t > 1.4 and p.global_position.distance_to(home) < 16.0:
				_teleport()
				st = St.APPEAR
				st_t = 0.0
				visible = true
				g.sfx.play("ghost", 0.3, -8.0)
		St.APPEAR:
			root.scale = Vector3.ONE * min(1.0, st_t / 0.4)
			if st_t > 0.45:
				st = St.CAST
				st_t = 0.0
		St.CAST:
			rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z), 8.0 * delta)
			rig["orb"].scale = Vector3.ONE * (1.0 + st_t)
			if st_t > 0.8 and st_t - delta <= 0.8:
				var n := to.normalized()
				Bolt.fire(g, global_position + Vector3(0, 1.4, 0) + n * 0.6, n * 7.0, Color(0.4, 1.0, 0.8))
				g.sfx.play("shoot", 0.1)
				rig["orb"].scale = Vector3.ONE
			if st_t > 1.4:
				st = St.VANISH
				st_t = 0.0
		St.VANISH:
			root.scale = Vector3.ONE * max(0.0, 1.0 - st_t / 0.35)
			if st_t > 0.4:
				st = St.HIDDEN
				st_t = 0.0
	root.visible = flash <= 0.0 or int(flash * 20.0) % 2 == 0


func _teleport() -> void:
	var pc := g.cell_of(g.player.global_position)
	for tries in 30:
		var c := pc + Vector2i(randi_range(-4, 4), randi_range(-4, 4))
		var dd := Vector2(c - pc).length()
		if dd < 2.5 or not g.is_floor(c) or g.cell_center(c).distance_to(home) > 12.0:
			continue
		if g.line_clear(g.cell_center(c), g.player.global_position):
			global_position = g.cell_center(c)
			return


func take_hit(dmg: int, _dir: Vector3) -> void:
	if st == St.HIDDEN:
		return
	hp -= dmg
	flash = 0.3
	g.sfx.play("hit")
	if hp <= 0:
		Fx.burst(g, global_position + Vector3(0, 1.0, 0), Color(0.4, 1.0, 0.8), 16, 4.0)
		Pickup.drop_random(g, global_position)
		queue_free()
	else:
		st = St.VANISH
		st_t = 0.0


func arrow_hit(d: Vector3) -> void:
	take_hit(1, d)
