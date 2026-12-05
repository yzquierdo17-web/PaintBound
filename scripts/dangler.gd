class_name Dangler
extends Node3D
## Ceiling spider: drops down on its thread when you come close, then climbs back up.

var hp := 3
var hit_radius := 0.6
var flash := 0.0
var drop := 0.0          # 0 = up in the dark, 1 = down at head height
var timer := 0.0
var rig: Dictionary
var _t := randf() * 5.0

@onready var g: Game = Game.inst


func _ready() -> void:
	add_to_group("hittable")
	add_to_group("enemy")
	rig = Monsters.dangler()
	add_child(rig["root"])


func _process(delta: float) -> void:
	if not g.is_playing():
		return
	_t += delta
	flash = max(0.0, flash - delta)
	var p := g.player
	var to := p.global_position - global_position
	to.y = 0
	var d := to.length()
	if timer > 0.0:
		timer -= delta
		drop = move_toward(drop, 1.0, delta * 2.0)
		if timer <= 0.0:
			timer = -2.5
	elif timer < 0.0:
		timer += delta
		drop = move_toward(drop, 0.0, delta * 1.2)
		if timer >= 0.0:
			timer = 0.0
	elif d < 3.5:
		timer = 4.0
		g.sfx.play("ghost", 0.4, -12.0)
	var y: float = lerp(5.0, 0.7, drop)
	var root: Node3D = rig["root"]
	root.position = Vector3(sin(_t * 1.5) * 0.25 * drop, y, 0)
	var th: MeshInstance3D = rig["thread"]
	th.scale = Vector3(1, 6.0 - y, 1)
	th.position.y = (6.0 - y) * 0.5
	rotation.y += delta * 0.6
	root.visible = flash <= 0.0 or int(flash * 20.0) % 2 == 0
	visible = drop > 0.05
	if drop > 0.7 and d < 0.9:
		p.hurt(1, global_position)


func take_hit(dmg: int, dir: Vector3) -> void:
	if drop < 0.5:
		return
	hp -= dmg
	flash = 0.3
	g.sfx.play("hit")
	if hp <= 0:
		Fx.burst(g, global_position + Vector3(0, 1.0, 0), Color(0.4, 0.3, 0.5), 14, 4.0)
		Pickup.drop_random(g, global_position)
		queue_free()


func arrow_hit(d: Vector3) -> void:
	take_hit(1, d)
