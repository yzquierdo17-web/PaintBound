class_name Rimewyrm
extends Node3D
## Boss: the Rimewyrm. It surfaces from the ice holes and inhales before breathing a
## blizzard. Shoot a FIRE ARROW into its glowing mouth to bring its head crashing
## down, then strike. Your shield blocks its ice shards.

enum St { SLEEP, UNDER, RISE, CHARGE, BREATH, SINK, STUN, DEAD }

const MAX_HP := 16

var hp := MAX_HP
var hit_radius := 1.6
var st := St.SLEEP
var st_t := 0.0
var flash := 0.0
var rig: Dictionary
var holes: Array = []
var frosty := true

@onready var g: Game = Game.inst


func _ready() -> void:
	rig = Monsters.rimewyrm()
	add_child(rig["root"])
	rig["root"].position.y = -6.0
	var r: Rect2i = g.L["boss_room"]
	for z in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var c := Vector2i(x, z)
			if g.raw_at(c) == "~" and g.raw_at(c + Vector2i(-1, 0)) != "~" and g.raw_at(c + Vector2i(0, -1)) != "~":
				holes.append(g.cell_center(c) + Vector3(1, 0, 1))
	visible = false


func wake() -> void:
	if st != St.SLEEP:
		return
	add_to_group("enemy")
	add_to_group("hittable")
	g.hud.set_boss(hp, MAX_HP, "RIMEWYRM")
	_go(St.UNDER)


func _go(s: St) -> void:
	st = s
	st_t = 0.0


func _phase2() -> bool:
	return hp <= MAX_HP / 2


func _process(delta: float) -> void:
	if not g.is_playing() or st == St.SLEEP:
		return
	st_t += delta
	flash = max(0.0, flash - delta)
	var root: Node3D = rig["root"]
	root.visible = flash <= 0.0 or int(flash * 24.0) % 2 == 0
	var p := g.player
	var to := p.global_position - global_position
	to.y = 0
	var mouth: MeshInstance3D = rig["mouth"]
	match st:
		St.UNDER:
			visible = false
			if st_t > (0.6 if _phase2() else 1.1) and not holes.is_empty():
				var options := holes.filter(func(hp2): return hp2.distance_to(p.global_position) > 4.0)
				if options.is_empty():
					options = holes
				global_position = options[randi() % options.size()]
				visible = true
				Fx.burst(g, global_position, Color(0.8, 0.95, 1.0), 20, 5.0, 0.15)
				g.sfx.play("splash", 0.0, -2.0)
				_go(St.RISE)
		St.RISE:
			root.position.y = lerp(-6.0, -1.2, min(1.0, st_t / 0.6))
			rotation.y = atan2(to.x, to.z)
			if st_t > 0.65:
				_go(St.CHARGE)
		St.CHARGE:
			rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z), 4.0 * delta)
			mouth.scale = Vector3(1.4, 0.6, 0.6) * (1.0 + st_t)
			mouth.material_override = Models.mat(Color(0.5, 0.9, 1.0), 1.0 + st_t * 3.0, false)
			if st_t > (1.0 if _phase2() else 1.4):
				_go(St.BREATH)
		St.BREATH:
			if st_t - delta <= 0.0 or st_t < delta * 1.5:
				var n := Vector3(sin(rotation.y), 0, cos(rotation.y))
				var count := 9 if _phase2() else 5
				for i in count:
					var a := (i - (count - 1) / 2.0) * 0.18
					var dv := n.rotated(Vector3.UP, a)
					Bolt.fire(g, global_position + Vector3(0, 2.0, 0) + dv * 1.8, dv * 9.0, Color(0.75, 0.92, 1.0))
				g.sfx.play("freeze", 0.0)
				if _phase2():
					for i in 2:
						var b := Bat.new()
						g.add_child(b)
						b.global_position = global_position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3))
						b.awake = true
			mouth.scale = Vector3(1.4, 0.6, 0.6)
			mouth.material_override = Models.mat(Color(0.4, 0.8, 1.0), 0.5, false)
			if st_t > 0.9:
				_go(St.SINK)
		St.SINK:
			root.position.y = lerp(-1.2, -6.0, min(1.0, st_t / 0.5))
			if st_t > 0.55:
				_go(St.UNDER)
		St.STUN:
			root.rotation.x = lerp(root.rotation.x, 1.15, 5.0 * delta)
			root.position.y = lerp(root.position.y, -1.6, 5.0 * delta)
			if st_t > 3.5:
				root.rotation.x = 0.0
				_go(St.SINK)
		St.DEAD:
			root.position.y -= delta * 1.5
			if fmod(st_t, 0.2) < delta:
				Fx.burst(g, global_position + Vector3(randf_range(-2, 2), 1.5, randf_range(-2, 2)), Color(0.8, 0.95, 1.0), 12, 5.0)
			if st_t > 2.2:
				g.boss_defeated(global_position)
				queue_free()


## The head is wherever the long neck puts it.
func head_pos() -> Vector3:
	return rig["head"].global_position


func fire_hit(_dir: Vector3) -> void:
	if st == St.CHARGE or st == St.RISE or st == St.BREATH:
		flash = 0.3
		_damage(1)
		g.add_shake(0.4)
		g.sfx.play("fire", 0.0)
		Fx.burst(g, head_pos(), Color(1.0, 0.6, 0.2), 20, 5.0)
		if st != St.DEAD:
			_go(St.STUN)


func arrow_hit(_dir: Vector3) -> void:
	if st == St.STUN:
		_damage(1)
	else:
		g.sfx.play("clink", 0.0)


func take_hit(dmg: int, _dir: Vector3) -> void:
	if st == St.STUN:
		_damage(dmg * 2)
	elif st != St.UNDER and st != St.DEAD:
		g.sfx.play("clang", 0.0)


func blast_hit(dir: Vector3) -> void:
	take_hit(1, dir)


func _damage(n: int) -> void:
	hp -= n
	flash = 0.25
	g.sfx.play("hit", 0.05)
	g.hud.set_boss(max(hp, 0), MAX_HP, "RIMEWYRM")
	if hp <= 0:
		_go(St.DEAD)
		remove_from_group("hittable")
		remove_from_group("enemy")
		g.add_shake(0.7)
		g.rumble(0.8, 1.0, 0.8)
		g.sfx.play("boom", 0.0)
