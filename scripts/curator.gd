class_name Curator
extends Foe
## The final boss: the Curator, who wants Canvasia finished, framed and still forever.
## He only takes damage while STAGGERED:
##   Phase 1: knock his paint bolts back at him (sword or a parry).
##   Phase 2: his giant Hand slams down; while it's stuck, POUND it with the hammer.
##   Phase 3: the gallery floor crumbles away; parry his rapid barrages.
## He also hangs framed minions on the walls.

enum St { SLEEP, FLOAT, CAST, SUMMON, HAND, STUN, DEAD }

const MAX_HP := 18

var st := St.SLEEP
var st_t := 0.0
var rig: Dictionary
var frame: Node3D
var hand: CuratorHand
var spots: Array = []
var spot := 0
var phase := 1
var _t := 0.0
var _crumbled := false
var _casts := 0


func _ready() -> void:
	hp = MAX_HP
	hit_radius = 1.0
	setup_body(0.6, 2.4)
	remove_from_group("enemy")
	model = Node3D.new()
	add_child(model)
	rig = Actors.character(Actors.CURATOR)
	model.add_child(rig["root"])
	rig["root"].scale = Vector3.ONE * 1.5
	frame = Node3D.new()
	model.add_child(frame)
	frame.position = Vector3(0, 1.6, -0.6)
	var gold := Models.mat(Color(0.9, 0.72, 0.3), 0.6)
	for b in [[Vector3(0, 1.5, 0), Vector3(3.0, 0.25, 0.2)], [Vector3(0, -1.5, 0), Vector3(3.0, 0.25, 0.2)], [Vector3(-1.4, 0, 0), Vector3(0.25, 3.2, 0.2)], [Vector3(1.4, 0, 0), Vector3(0.25, 3.2, 0.2)]]:
		Models.part(frame, Models.box(b[1]), gold, b[0])
	var canvas := StandardMaterial3D.new()
	canvas.albedo_color = Color(0.95, 0.94, 0.9, 0.35)
	canvas.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	Models.part(frame, Models.box(Vector3(2.6, 2.8, 0.05)), canvas, Vector3(0, 0, -0.05))


func wake() -> void:
	if st != St.SLEEP:
		return
	add_to_group("enemy")
	var r: Rect2i = g.L["boss_room"]
	var mid := r.position + r.size / 2
	for o in [Vector2i(0, -3), Vector2i(-5, 0), Vector2i(5, 0), Vector2i(-4, -4), Vector2i(4, -4)]:
		if g.is_floor(mid + o):
			spots.append(g.cell_center(mid + o))
	if spots.is_empty():
		spots.append(global_position)
	_go(St.FLOAT)
	g.hud.set_boss(hp, MAX_HP, "THE CURATOR")
	g.music.play_track("final")


func _go(s: St) -> void:
	st = s
	st_t = 0.0


func _physics_process(delta: float) -> void:
	if st == St.SLEEP or st == St.DEAD:
		return
	if not g.is_playing():
		return
	_t += delta
	st_t += delta
	flash = maxf(0.0, flash - delta)
	model.visible = flash <= 0.0 or int(flash * 20.0) % 2 == 0
	var base_y := g.ground_y(global_position)
	model.position.y = 0.6 + sin(_t * 2.0) * 0.25 if st != St.STUN else lerp(model.position.y, 0.0, 6.0 * delta)
	var to := to_player()
	var n := to / maxf(to.length(), 0.01)
	rig["root"].rotation.y = lerp_angle(rig["root"].rotation.y, atan2(n.x, n.z), 6.0 * delta)
	frame.rotation.y = rig["root"].rotation.y
	match st:
		St.FLOAT:
			var goal: Vector3 = spots[spot]
			global_position = global_position.lerp(Vector3(goal.x, base_y, goal.z), minf(1.0, 2.0 * delta))
			if st_t > (1.6 if phase < 3 else 0.9):
				if phase == 2 and (hand == null or not is_instance_valid(hand)):
					_go(St.HAND)
				elif _casts >= 3 and phase < 3:
					_casts = 0
					_go(St.SUMMON)
				else:
					_go(St.CAST)
					telegraph(4.0)
		St.CAST:
			if st_t > 0.55 and st_t - delta <= 0.55:
				_casts += 1
				var spread := [0.0] if phase == 1 else ([-0.35, 0.0, 0.35] if phase == 2 else [-0.6, -0.3, 0.0, 0.3, 0.6])
				for a in spread:
					Bolt.fire(g, global_position + Vector3(0, 2.0, 0) + n, n.rotated(Vector3.UP, a) * (10.0 if phase < 3 else 12.5), Color(0.95, 0.85, 0.5))
				g.sfx.play("ghost", 0.1, -2.0)
			if st_t > 1.0:
				spot = (spot + 1 + randi() % 2) % spots.size()
				_go(St.FLOAT)
		St.SUMMON:
			if st_t > 0.5 and st_t - delta <= 0.5:
				for k in 2:
					var e: Node3D = Ghost.new() if k == 0 else Knight.new()
					g.add_child(e)
					e.global_position = g.cell_center(g.cell_of(spots[(spot + k + 1) % spots.size()]))
					Fx.burst(g, e.global_position + Vector3(0, 1.0, 0), Color(0.9, 0.75, 0.35), 16, 4.0, 0.12)
					if e.get("model"):
						Models.tint(e.model, Color(0.95, 0.9, 0.8), 0.5)
				g.sfx.play("ghost", 0.0)
				g.hud.toast("Curator: \"Hang them in the gallery!\"", 1.6)
			if st_t > 1.2:
				_go(St.FLOAT)
		St.HAND:
			if st_t < 0.05 and (hand == null or not is_instance_valid(hand)):
				hand = CuratorHand.new()
				hand.owner_boss = self
				g.add_child(hand)
				hand.global_position = g.player.global_position + Vector3(0, 6, 0)
				g.hud.toast("Curator: \"Hold still. Let me frame you.\"", 1.6)
			if st_t > 1.0:
				_go(St.FLOAT)
		St.STUN:
			if int(st_t * 6.0) % 2 == 0:
				Fx.burst(g, global_position + Vector3(0, 3.4, 0), Color(1, 1, 0.6), 1, 1.0, 0.07)
			if st_t > 3.0:
				_go(St.FLOAT)


func stagger() -> void:
	if st == St.STUN or st == St.DEAD:
		return
	_go(St.STUN)
	g.add_shake(0.35)
	g.sfx.play("clang", 0.0, 2.0)
	g.hud.toast("He's reeling! Strike!", 1.2)


## A reflected bolt (sword or parry) staggers him.
func arrow_hit(_dir: Vector3) -> void:
	if phase != 2:
		stagger()


func parried() -> void:
	stagger()


func stun(_t2: float) -> void:
	pass


func blast_hit(_dir: Vector3) -> void:
	pass


func take_hit(dmg: int, dir: Vector3) -> void:
	if st == St.SLEEP or st == St.DEAD:
		return
	if st != St.STUN:
		g.sfx.play("clink", 0.05)
		Fx.burst(g, global_position + Vector3(0, 1.8, 0) - dir, Color(0.95, 0.9, 0.7), 5, 2.5, 0.06)
		return
	hp -= dmg
	flash = 0.3
	g.sfx.play("hit")
	g.hud.set_boss(maxi(hp, 0), MAX_HP, "THE CURATOR")
	var old := phase
	phase = 1 if hp > 12 else (2 if hp > 6 else 3)
	if phase != old:
		_go(St.FLOAT)
		_phase_change()
	if hp <= 0:
		die()


func _phase_change() -> void:
	g.add_shake(0.6)
	g.sfx.play("boom", 0.0)
	if phase == 2:
		g.hud.toast("Curator: \"You smudge my masterpiece. Enough.\"", 2.0)
	elif phase == 3:
		if hand and is_instance_valid(hand):
			hand.queue_free()
		g.hud.toast("Curator: \"Then let the floor itself be erased!\"", 2.0)
		_crumble_edges()


## Phase 3: the outer ring of the arena falls away.
func _crumble_edges() -> void:
	if _crumbled:
		return
	_crumbled = true
	var r: Rect2i = g.L["boss_room"]
	for z in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var c := Vector2i(x, z)
			var edge := x <= r.position.x + 1 or x >= r.end.x - 2 or z >= r.end.y - 2
			if edge and g.is_floor(c) and c != g.cell_of(g.player.global_position):
				g.set_cell(c, "p")
				var hole := StandardMaterial3D.new()
				hole.albedo_color = Color(0.02, 0.015, 0.04)
				hole.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				var mi := MeshInstance3D.new()
				var pm := PlaneMesh.new()
				pm.size = Vector2(Game.S, Game.S)
				mi.mesh = pm
				mi.material_override = hole
				g.add_child(mi)
				mi.global_position = g.cell_center(c) + Vector3(0, 0.03, 0)
	g.player.last_safe = g.cell_center(r.position + r.size / 2)


func die() -> void:
	_go(St.DEAD)
	remove_from_group("enemy")
	remove_from_group("hittable")
	if hand and is_instance_valid(hand):
		hand.queue_free()
	for e in get_tree().get_nodes_in_group("enemy"):
		if is_instance_valid(e):
			e.queue_free()
	g.hud.set_boss(0, 0, "")
	g.sfx.play("break", 0.0)
	g.add_shake(0.8)
	for i in 6:
		Fx.burst(g, global_position + Vector3(randf_range(-1.5, 1.5), randf_range(0.5, 3.0), randf_range(-1.5, 1.5)), [Color(1, 0.4, 0.4), Color(1, 0.85, 0.3), Color(0.4, 0.7, 1.0)][i % 3], 14, 5.0, 0.16)
	g.boss_defeated(global_position)
	queue_free()
