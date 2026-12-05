class_name VaunBoss
extends Node3D
## Final boss: Vaun the Unpainter.
## Phase 1 - he hides in one of four easels. Every easel fires ink, but only the real
##           one shows his glowing eyes. Hit the real one (sword or arrow) to knock
##           him out of the canvas, then strike. Fakes spit out ink bugs.
## Phase 2 - the Gray Colossus: he grows huge. Shockwave slams (merge into a wall or
##           roll through them), orb rings (bat them back), and a glowing gem on his
##           back. Hit him from behind, or grapple him to bring him to his knees.

enum St { SLEEP, HIDE, STUNNED, GROW, WALK, SLAM, SWEEP, KNEEL, DEAD }

const P1_HP := 12
const MAX_HP := 24

var hp := MAX_HP
var hit_radius := 0.8
var st := St.SLEEP
var st_t := 0.0
var flash := 0.0
var rig: Dictionary
var easels: Array = []
var real_easel: Prop = null
var _fire_t := 2.0
var _t := 0.0

@onready var g: Game = Game.inst


func _ready() -> void:
	rig = Monsters.vaun(false)
	add_child(rig["root"])
	visible = false


func wake() -> void:
	if st != St.SLEEP:
		return
	easels = get_tree().get_nodes_in_group("easel")
	add_to_group("enemy")
	add_to_group("hittable")
	g.hud.set_boss(hp, MAX_HP, "VAUN THE UNPAINTER")
	_hide()


func _go(s: St) -> void:
	st = s
	st_t = 0.0


func _hide() -> void:
	visible = false
	for e in easels:
		e.eyes.visible = false
	real_easel = easels[randi() % easels.size()]
	real_easel.eyes.visible = true
	_fire_t = 1.5
	_go(St.HIDE)


func _process(delta: float) -> void:
	if not g.is_playing() or st == St.SLEEP:
		return
	_t += delta
	st_t += delta
	flash = max(0.0, flash - delta)
	var root: Node3D = rig["root"]
	root.visible = flash <= 0.0 or int(flash * 24.0) % 2 == 0
	var p := g.player
	var to := p.global_position - global_position
	to.y = 0
	var d := to.length()
	match st:
		St.HIDE:
			# the real easel's eyes flicker so you have to watch for them
			real_easel.eyes.visible = int(_t * 3.0) % 3 != 0
			_fire_t -= delta
			if _fire_t <= 0.0:
				_fire_t = 2.4
				for e in easels:
					var from: Vector3 = e.global_position + Vector3(0, 1.4, 0)
					var dir := p.global_position + Vector3(0, 0.9, 0) - from
					dir.y = 0
					Bolt.fire(g, from + dir.normalized() * 1.0, dir.normalized() * 6.0, Color(0.6, 0.6, 0.65))
				g.sfx.play("shoot", 0.0)
		St.STUNNED:
			root.rotation.x = lerp(root.rotation.x, 0.4, 6.0 * delta)
			if st_t > 3.5:
				root.rotation.x = 0.0
				Fx.burst(g, global_position + Vector3(0, 1.2, 0), Color(0.6, 0.6, 0.65), 20, 4.0)
				_hide()
		St.GROW:
			if st_t <= delta * 1.5 and not rig.has("gem"):
				rig["gem"] = Models.part(rig["body"], Models.sphere(0.16, 4, 2), Models.mat(Color(0.95, 0.3, 0.9), 3.0, false), Vector3(0, 1.2, -0.62))
			root.scale = Vector3.ONE * lerp(1.0, 2.6, min(1.0, st_t / 1.5))
			if st_t > 1.6:
				g.add_shake(0.5)
				g.sfx.play("slam", 0.0)
				_go(St.WALK)
		St.WALK:
			rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z), 1.5 * delta)
			var f := Vector3(sin(rotation.y), 0, cos(rotation.y))
			var nxt := global_position + f * 1.6 * delta
			if g.is_floor(g.cell_of(nxt + f * 1.5)):
				global_position = nxt
			rig["body"].position.y = abs(sin(_t * 3.0)) * 0.05
			if d < 2.0 and not p.is_merged():
				p.hurt(2, global_position)
			if st_t > 3.0:
				_go(St.SLAM if d < 6.5 else St.SWEEP)
		St.SLAM:
			rig["brush"].rotation.x = lerp(rig["brush"].rotation.x, -1.6 if st_t < 0.8 else 1.2, 10.0 * delta)
			if st_t >= 1.0 and st_t - delta < 1.0:
				Fx.ring(g, global_position, Color(0.85, 0.85, 0.9), 6.5, 0.5)
				Fx.burst(g, global_position + Vector3(0, 0.3, 0), Color(0.6, 0.6, 0.65), 24, 7.0, 0.22)
				g.add_shake(0.5)
				g.rumble(0.7, 1.0, 0.4)
				g.sfx.play("slam", 0.0)
				if d < 6.5:
					p.hurt(3, global_position)
			if st_t > 1.8:
				rig["brush"].rotation.x = 0.0
				_go(St.WALK)
		St.SWEEP:
			rotation.y += delta * 3.0
			if st_t >= 0.6 and st_t - delta < 0.6:
				for i in 10:
					var a := i * TAU / 10.0 + _t
					var dv := Vector3(sin(a), 0, cos(a))
					Bolt.fire(g, global_position + Vector3(0, 1.5, 0) + dv * 1.8, dv * 6.5, Color(0.85, 0.85, 0.9))
				g.sfx.play("shoot", 0.0)
			if st_t > 1.4:
				_go(St.WALK)
		St.KNEEL:
			rig["body"].rotation.x = lerp(rig["body"].rotation.x, 0.5, 5.0 * delta)
			if st_t > 3.0:
				rig["body"].rotation.x = 0.0
				_go(St.WALK)
		St.DEAD:
			root.rotation.y += delta * 6.0
			root.scale = root.scale.lerp(Vector3.ONE * 0.6, delta)
			if fmod(st_t, 0.2) < delta:
				var cols := [Color(1, 0.4, 0.4), Color(1, 0.85, 0.3), Color(0.4, 0.9, 0.5), Color(0.4, 0.6, 1.0), Color(0.8, 0.5, 1.0)]
				Fx.burst(g, global_position + Vector3(randf_range(-2, 2), 2.0, randf_range(-2, 2)), cols[randi() % cols.size()], 14, 6.0)
			if st_t > 2.5:
				g.boss_defeated(global_position)
				queue_free()


## Something hit one of the easels.
func easel_hit(e: Prop) -> void:
	if st != St.HIDE:
		return
	if e == real_easel:
		visible = true
		global_position = e.global_position + (Vector3(10 * 2.0 + 1, 0, 7 * 2.0 + 1) - e.global_position).normalized() * 1.6
		global_position.y = 0.0
		real_easel.eyes.visible = false
		Fx.burst(g, global_position + Vector3(0, 1.2, 0), Color(0.8, 0.5, 1.0), 20, 4.0)
		g.sfx.play("hit", 0.0)
		g.add_shake(0.3)
		_go(St.STUNNED)
	else:
		g.sfx.play("deny", 0.0)
		e.rotation.y += 0.3
		for i in 2:
			var b := Inkbug.new()
			g.add_child(b)
			b.global_position = e.global_position + Vector3(randf_range(-1.5, 1.5), 0, 1.5)


func _phase2() -> bool:
	return hp <= P1_HP


func _behind(dir: Vector3) -> bool:
	# `dir` points from the hero toward Vaun; a hit from behind travels along his facing
	var f := Vector3(sin(rotation.y), 0, cos(rotation.y))
	return f.dot(dir) > 0.3


func take_hit(dmg: int, dir: Vector3) -> void:
	if st == St.STUNNED:
		_damage(dmg * 2)
		if _phase2() and st != St.DEAD:
			Fx.burst(g, global_position + Vector3(0, 1.2, 0), Color(0.6, 0.6, 0.65), 24, 5.0)
			rig["root"].rotation.x = 0.0
			visible = true
			for e in easels:
				e.eyes.visible = false
			_go(St.GROW)
	elif st == St.KNEEL:
		_damage(dmg * 2)
	elif st in [St.WALK, St.SLAM, St.SWEEP]:
		if _behind(dir):
			_damage(dmg)
		else:
			g.sfx.play("clang", 0.0)
			g.player.knock = -dir * 9.0


func arrow_hit(dir: Vector3) -> void:
	if st in [St.WALK, St.SLAM, St.SWEEP] and _behind(dir):
		_damage(1)
	elif st == St.STUNNED or st == St.KNEEL:
		_damage(1)


func stun(_t2: float) -> void:
	if st in [St.WALK, St.SLAM, St.SWEEP]:
		g.sfx.play("hit", 0.0)
		g.add_shake(0.25)
		_go(St.KNEEL)


func blast_hit(dir: Vector3) -> void:
	if st == St.KNEEL or st == St.STUNNED:
		_damage(2)


func _damage(n: int) -> void:
	hp -= n
	flash = 0.25
	g.sfx.play("hit", 0.05)
	g.hud.set_boss(max(hp, 0), MAX_HP, "VAUN THE UNPAINTER" if not _phase2() else "THE GRAY COLOSSUS")
	if hp <= 0:
		_go(St.DEAD)
		remove_from_group("hittable")
		remove_from_group("enemy")
		g.add_shake(0.7)
		g.rumble(0.8, 1.0, 1.0)
		g.sfx.play("boom", 0.0)
