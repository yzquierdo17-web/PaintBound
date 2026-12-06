class_name Player
extends CharacterBody3D
## Rook, the hero. Movement, sword (+ charged spin), items (paint bow, ink bombs,
## grapple brush) and the wall-merge mode: the hero becomes a flat painting on a wall
## face and slides along it, over pits and around corners, until the paint runs out.

enum St { NORMAL, ATTACK, MERGED, HURT, FALL, DEAD, CHARGE, SPIN, GRAPPLE, BOW, HOLD, ROLL, HAMMER }

const SPEED := 6.0
const MERGE_SPEED := 5.5
const MERGE_DRAIN := 13.0      # paint per second while merged
const MERGE_REGEN := 30.0
const MERGE_COST := 12.0       # minimum paint to enter a wall
const ATTACK_TIME := 0.26
const SWORD_REACH := 1.9
const WALL_OFFSET := 0.12
const CHARGE_TIME := 0.6
const SPIN_TIME := 0.38
const SPIN_REACH := 2.4
const GRAPPLE_RANGE := 19.0
const GRAPPLE_SPEED := 30.0
const PULL_SPEED := 20.0

var max_hp := 8   # half-hearts
var hp := 8
var energy := 100.0
var paint_max := 100.0
var charged := false
var _base_scale := Vector3.ONE
var vy := 0.0
var airborne := false
var target: Node3D = null      # lock-on target (Z-targeting)
var carrying: Node3D = null    # a lifted pot
var roll_dir := Vector3.ZERO
var shielding := false
var shield_t := 0.0
var riding: Horse = null
var carrots := 3.0
var dash_t := 0.0
var free_arrows := false      # archery minigame
var combo := 0                 # 0, 1, 2 = third hit is the finisher
var _combo_q := false
var _combo_gap := 0.0
var lunge := 0.0               # forward burst on finishers, roll-slashes and Ink Strikes
var _bonked := {}
const ROLL_TIME := 0.38
const ROLL_SPEED := 10.5

# grapple state
var gr_dir := Vector3.ZERO
var gr_len := 0.0
var gr_pull := false
var gr_target := Vector3.ZERO
var gr_merge := false
var gr_wall := Vector2i.ZERO
var gr_n := Vector2i.ZERO
var gr_line: MeshInstance3D
var gr_head: Node3D
var held_item: Node3D
var facing := Vector3(0, 0, -1)
var st := St.NORMAL
var st_t := 0.0
var invuln := 0.0
var knock := Vector3.ZERO
var last_safe := Vector3.ZERO
var touch_vec := Vector2.ZERO

var model: Node3D
var body: Node3D
var sword: Node3D
var rig: Dictionary
var _blink := 2.5
var _anim_t := 0.0
var painting: Node3D
var _hit_set := {}
var _walk_t := 0.0

# merge state: the wall cell we are painted on, the face normal (wall -> floor),
# and the offset `u` along the face tangent t = (-n.y, n.x), in [-S/2, S/2].
var m_wall := Vector2i.ZERO
var m_n := Vector2i(0, 1)
var m_u := 0.0
var m_sign := 1
var m_lock := Vector2.ZERO     # input direction held through a corner
var m_flip := 1.0

@onready var g: Game = Game.inst


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.38
	cap.height = 1.4
	cs.shape = cap
	cs.position.y = 0.7
	add_child(cs)
	max_hp = int(Session.data["max_hp"])
	hp = clamp(int(Session.data["hp"]), 2, max_hp)
	paint_max = float(Session.data["paint_max"])
	energy = paint_max
	rig = Models.hero()
	model = rig["root"]
	_base_scale = model.scale
	body = rig["body"]
	sword = rig["sword"]
	if Session.flag("prism_blade"):
		for mi in sword.find_children("*", "MeshInstance3D", true, false):
			mi.material_override = Models.mat(Color(0.85, 0.6, 1.0), 2.0)
	add_child(model)
	_sword_idle()
	painting = Models.hero_painting()
	add_child(painting)
	painting.top_level = true
	painting.visible = false
	gr_line = Models.part(self, Models.box(Vector3(0.06, 0.06, 1.0)), Models.mat(Color(0.75, 0.5, 1.0), 1.2, false), Vector3.ZERO)
	gr_line.top_level = true
	gr_line.visible = false
	gr_head = Models.brush_head()
	add_child(gr_head)
	gr_head.top_level = true
	gr_head.visible = false


func get_move() -> Vector2:
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if touch_vec.length() > v.length():
		v = touch_vec
	return v.limit_length(1.0)


func is_merged() -> bool:
	return st == St.MERGED


func can_be_hit() -> bool:
	return st != St.MERGED and st != St.FALL and st != St.DEAD and invuln <= 0.0


func _physics_process(delta: float) -> void:
	if not g.is_playing():
		return
	st_t += delta
	invuln = max(0.0, invuln - delta)
	if st != St.ATTACK:
		_combo_gap = maxf(0.0, _combo_gap - delta)
	if st != St.MERGED:
		energy = min(paint_max, energy + MERGE_REGEN * delta)
	match st:
		St.NORMAL:
			_normal(delta)
		St.ATTACK:
			_attack(delta)
		St.CHARGE:
			_charge(delta)
		St.SPIN:
			_spin(delta)
		St.GRAPPLE:
			_grapple(delta)
		St.BOW:
			velocity = Vector3.ZERO
			if st_t > 0.22:
				st = St.NORMAL
		St.HOLD:
			velocity = Vector3.ZERO
		St.ROLL:
			_roll(delta)
		St.HAMMER:
			_hammer(delta)
		St.MERGED:
			_merged(delta)
		St.HURT:
			_hurt(delta)
		St.FALL:
			_fall(delta)
	if st != St.MERGED and st != St.GRAPPLE and st != St.FALL and st != St.DEAD:
		_ground_follow(delta)
	model.visible = st != St.MERGED and (invuln <= 0.0 or int(invuln * 14.0) % 2 == 0)
	_animate(delta)


## Limb swing, flowing scarf, blinking, bouncing ahoge.
func _animate(delta: float) -> void:
	_anim_t += delta
	var moving := velocity.length() > 0.5 and (st == St.NORMAL or st == St.ATTACK)
	var sw := sin(_walk_t) if moving else 0.0
	var k := 1.0 - exp(-14.0 * delta)
	var legs: Array = rig["legs"]
	legs[0].rotation.x = lerp(legs[0].rotation.x, sw * 0.75, k)
	legs[1].rotation.x = lerp(legs[1].rotation.x, -sw * 0.75, k)
	var arm_r: Node3D = rig["arm_r"]
	var arm_l: Node3D = rig["arm_l"]
	if st == St.ATTACK or st == St.SPIN:
		arm_r.rotation = Vector3(-1.35, sword.rotation.y * 0.8, -0.1)
	elif st == St.CHARGE or st == St.BOW or st == St.GRAPPLE:
		arm_r.rotation = Vector3(-1.45, 0, -0.1)
	elif shielding and st == St.NORMAL:
		arm_r.rotation = arm_r.rotation.lerp(Vector3(-sw * 0.3, 0, -0.12), k)
		arm_l.rotation = arm_l.rotation.lerp(Vector3(-1.5, -0.6, 0.2), 0.5)
	elif st == St.HOLD or carrying:
		arm_r.rotation = Vector3(-2.9, 0, -0.3)
		arm_l.rotation = Vector3(-2.9, 0, 0.3)
	else:
		arm_r.rotation = arm_r.rotation.lerp(Vector3(-sw * 0.6, 0, -0.12), k)
	if st != St.HOLD and not carrying and not (shielding and st == St.NORMAL):
		arm_l.rotation = arm_l.rotation.lerp(Vector3(sw * 0.6 - 0.3, 0, 0.12), k)
	var speed_k: float = clamp(velocity.length() / SPEED, 0.0, 1.2)
	for i in rig["tails"].size():
		var tp: Node3D = rig["tails"][i]
		var target := 0.35 + speed_k * 0.9 + sin(_anim_t * 9.0 + i * 1.3) * (0.05 + speed_k * 0.15)
		tp.rotation.x = lerp(tp.rotation.x, target, k * 0.6)
	rig["ahoge"].rotation.z = sin(_anim_t * 7.0) * (0.1 + speed_k * 0.2)
	if not moving:
		body.scale.y = 1.0 + sin(_anim_t * 2.5) * 0.015
	_blink -= delta
	if _blink < -0.12:
		_blink = randf_range(2.0, 4.5)
	var hurt := st == St.HURT or st == St.DEAD
	for e in rig["eyes"]:
		e.scale.y = 0.15 if (_blink < 0.0 or hurt) else 1.0


# ------------------------------------------------------------------ normal
func _normal(delta: float) -> void:
	if riding:
		_ride(delta)
		return
	var mv := get_move()
	var dir := Vector3(mv.x, 0, mv.y)
	_update_target()
	var want_shield := Input.is_action_pressed("shield") and carrying == null
	if want_shield and not shielding:
		shield_t = 0.0
	shielding = want_shield
	shield_t += delta
	if dir.length() > 0.15:
		if target == null:
			facing = dir.normalized()
		_walk_t += delta * 12.0 * dir.length()
	else:
		_walk_t = 0.0
	if target:
		_face_target()
	model.rotation.y = lerp_angle(model.rotation.y, atan2(facing.x, facing.z), 1.0 - exp(-18.0 * delta))
	body.position.y = abs(sin(_walk_t)) * 0.07
	body.rotation.z = sin(_walk_t) * 0.06
	var spd := SPEED * (0.8 if carrying else 1.0) * (0.85 if target else 1.0) * (0.45 if shielding else 1.0)
	if g.raw_at(g.cell_of(global_position)) == "!":
		# slippery ice: momentum carries you
		var v := Vector3(velocity.x, 0, velocity.z) - knock
		velocity = v.lerp(dir * spd * 1.15, 1.0 - exp(-2.2 * delta)) + knock
	else:
		velocity = dir * spd + knock
	knock = knock.move_toward(Vector3.ZERO, 40.0 * delta)
	move_and_slide()
	if _check_pit():
		return
	if carrying:
		if Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("merge") or Input.is_action_just_pressed("item"):
			throw_carried()
		return
	if shielding:
		return
	if Input.is_action_just_pressed("attack"):
		if not g.try_interact():
			_start_attack()
	elif Input.is_action_just_pressed("merge"):
		if not try_merge(true):
			if dir.length() > 0.3:
				_start_roll(dir.normalized())
			else:
				g.hud.toast("Walk up to a wall to merge. Press B while moving to roll.", 1.4)
	elif Input.is_action_just_pressed("item"):
		use_item()
	elif Input.is_action_just_pressed("cycle_item"):
		cycle_item()


## Keeps Rook on the terrain: snaps up stairs, falls with gravity off ledges.
func _ground_follow(delta: float) -> void:
	var gy := g.ground_y(global_position)
	if global_position.y > gy + 0.06:
		airborne = true
		vy -= 30.0 * delta
		global_position.y = maxf(gy, global_position.y + vy * delta)
		if global_position.y <= gy:
			if vy < -7.0:
				Fx.burst(g, global_position + Vector3(0, 0.1, 0), Color(0.75, 0.7, 0.6), 8, 2.5, 0.1)
				g.sfx.play("land", 0.1, -6.0)
				g.add_shake(0.08)
			vy = 0.0
			airborne = false
	else:
		global_position.y = gy
		vy = 0.0
		airborne = false


func _check_pit() -> bool:
	if airborne:
		return false
	var c := g.cell_of(global_position)
	if g.is_pit(c):
		_start_fall()
		return true
	if g.is_floor(c):
		last_safe = g.cell_center(c)
	return false


# ------------------------------------------------------------------ sword
func _start_attack(step := -1) -> void:
	if step < 0:
		# chain into the next hit if we just finished one
		step = (combo + 1) % 3 if _combo_gap > 0.0 else 0
	combo = step
	_combo_q = false
	st = St.ATTACK
	st_t = 0.0
	_hit_set.clear()
	g.sfx.play("swing", 0.15 if combo < 2 else 0.05, 0.0 if combo < 2 else 2.0)
	if combo == 2:
		lunge = maxf(lunge, 7.5)
	# snap to the stick direction for responsive aiming
	var mv := get_move()
	if target and is_instance_valid(target):
		_face_target()
	elif mv.length() > 0.3:
		facing = Vector3(mv.x, 0, mv.y).normalized()
	model.rotation.y = atan2(facing.x, facing.z)


func attack_time() -> float:
	return ATTACK_TIME * (1.35 if combo == 2 else 1.0)


func _attack(delta: float) -> void:
	var at := attack_time()
	var k: float = clamp(st_t / at, 0.0, 1.0)
	match combo:
		0:
			sword.rotation = Vector3(0.15, lerp(-1.7, 1.7, ease(k, 0.5)), 0)
		1:
			sword.rotation = Vector3(0.15, lerp(1.7, -1.7, ease(k, 0.5)), 0)
		_:
			# finisher: a wide leaping sweep
			sword.rotation = Vector3(0.35, lerp(-2.4, 2.4, ease(k, 0.4)), 0)
			body.position.y = sin(k * PI) * 0.35
	velocity = facing * (3.0 * (1.0 - k) + lunge * (1.0 - k)) + knock
	knock = knock.move_toward(Vector3.ZERO, 40.0 * delta)
	move_and_slide()
	if Input.is_action_just_pressed("attack") and st_t > 0.06 and combo < 2:
		_combo_q = true
	if k < 0.85:
		for n in get_tree().get_nodes_in_group("hittable"):
			if _hit_set.has(n) or not is_instance_valid(n):
				continue
			var to: Vector3 = n.global_position - global_position
			to.y = 0.0
			var d := to.length()
			var r: float = n.get("hit_radius") if n.get("hit_radius") != null else 0.5
			if d < SWORD_REACH + r and (d < 0.7 or facing.dot(to / d) > 0.15):
				_hit_set[n] = true
				n.take_hit(2 if Session.flag("prism_blade") else 1, to.normalized() if d > 0.01 else facing)
				if n.is_in_group("enemy"):
					g.hitstop(0.05)
		if st_t < delta * 1.5:
			g.cut_grass(global_position + facing * 1.3, 0.9)
	if st_t >= at:
		_sword_idle()
		body.position.y = 0.0
		lunge = 0.0
		_combo_gap = 0.32
		if _combo_q and combo < 2:
			_start_attack(combo + 1)
			return
		if combo == 2:
			_combo_gap = 0.0
		if Input.is_action_pressed("attack"):
			st = St.CHARGE
			st_t = 0.0
			charged = false
		else:
			st = St.NORMAL
		_check_pit()


# ------------------------------------------------------------------ spin attack
func _charge(delta: float) -> void:
	var mv := get_move()
	var dir := Vector3(mv.x, 0, mv.y)
	velocity = dir * SPEED * 0.4 + knock
	knock = knock.move_toward(Vector3.ZERO, 40.0 * delta)
	if dir.length() > 0.2:
		_walk_t += delta * 6.0
	move_and_slide()
	sword.rotation = Vector3(0.05, 0.0, 0)
	if not charged and st_t >= CHARGE_TIME:
		charged = true
		g.sfx.play("charged", 0.0)
		Fx.burst(g, sword.global_position + facing * 0.6, Color(0.6, 0.85, 1.0), 8, 2.0, 0.08)
	if charged and int(st_t * 16.0) % 2 == 0:
		Fx.burst(g, sword.global_position + facing * 0.7, Color(0.7, 0.9, 1.0), 1, 0.5, 0.06)
	if _check_pit():
		return
	if not Input.is_action_pressed("attack"):
		if charged:
			st = St.SPIN
			st_t = 0.0
			_hit_set.clear()
			g.sfx.play("spin", 0.0)
			g.cut_grass(global_position, SPIN_REACH)
			Fx.ring(g, global_position + Vector3(0, 0.6, 0), Color(0.6, 0.85, 1.0, 1.0), SPIN_REACH, 0.3)
		else:
			st = St.NORMAL
			_sword_idle()


func _spin(delta: float) -> void:
	var k: float = clamp(st_t / SPIN_TIME, 0.0, 1.0)
	model.rotation.y = atan2(facing.x, facing.z) + k * TAU
	sword.rotation = Vector3(0.1, 1.6, 0)
	velocity = Vector3.ZERO
	for n in get_tree().get_nodes_in_group("hittable"):
		if _hit_set.has(n) or not is_instance_valid(n):
			continue
		var to: Vector3 = n.global_position - global_position
		to.y = 0.0
		var r: float = n.get("hit_radius") if n.get("hit_radius") != null else 0.5
		if to.length() < SPIN_REACH + r:
			_hit_set[n] = true
			n.take_hit(3 if Session.flag("prism_blade") else 2, to.normalized() if to.length() > 0.01 else facing)
			if n.is_in_group("enemy"):
				g.hitstop(0.06)
	if st_t >= SPIN_TIME:
		st = St.NORMAL
		model.rotation.y = atan2(facing.x, facing.z)
		_sword_idle()


var _hammer_mesh: Node3D
var _hammer_done := false


func _hammer_model() -> Node3D:
	if _hammer_mesh == null:
		_hammer_mesh = Node3D.new()
		rig["arm_r"].add_child(_hammer_mesh)
		_hammer_mesh.position = Vector3(0, -0.45, 0)
		Models.part(_hammer_mesh, Models.box(Vector3(0.08, 0.8, 0.08)), Models.mat(Color(0.5, 0.33, 0.2)), Vector3(0, -0.3, 0))
		Models.part(_hammer_mesh, Models.box(Vector3(0.5, 0.3, 0.3)), Models.mat(Color(0.45, 0.45, 0.52)), Vector3(0, -0.7, 0))
		Models.part(_hammer_mesh, Models.box(Vector3(0.52, 0.08, 0.32)), Models.mat(Color(1.0, 0.55, 0.2), 1.0), Vector3(0, -0.7, 0))
	return _hammer_mesh


## Forge Hammer: a heavy overhead pound. The shockwave stuns enemies, flips shelled
## ones, breaks rocks and knocks down wooden pegs.
func _hammer(delta: float) -> void:
	velocity = knock
	knock = knock.move_toward(Vector3.ZERO, 40.0 * delta)
	move_and_slide()
	var arm: Node3D = rig["arm_r"]
	if st_t < 0.24:
		arm.rotation = Vector3(lerp(-1.0, -3.0, st_t / 0.24), 0, -0.1)
	else:
		arm.rotation = Vector3(lerp(arm.rotation.x, -1.2, 30.0 * delta), 0, -0.1)
	if st_t >= 0.24 and not _hammer_done:
		_hammer_done = true
		pound(global_position + facing * 1.4)
	if st_t >= 0.55:
		st = St.NORMAL
		_hammer_model().visible = false
		sword.visible = true


func pound(at: Vector3) -> void:
	at.y = g.ground_y(at)
	g.add_shake(0.35)
	g.rumble(0.6, 0.9, 0.2)
	g.sfx.play("slam", 0.05)
	Fx.ring(g, at, Color(1.0, 0.75, 0.4, 1.0), 2.2, 0.3)
	Fx.burst(g, at + Vector3(0, 0.2, 0), Color(0.7, 0.6, 0.5), 14, 5.0, 0.14)
	for n in get_tree().get_nodes_in_group("hittable"):
		if not is_instance_valid(n) or n == self:
			continue
		var to: Vector3 = n.global_position - at
		to.y = 0.0
		var hr: float = n.get("hit_radius") if n.get("hit_radius") != null else 0.5
		if to.length() > 1.8 + hr:
			continue
		var d := to.normalized() if to.length() > 0.01 else facing
		if n.has_method("hammer_hit"):
			n.hammer_hit(d)
		elif n.has_method("blast_hit"):
			n.blast_hit(d)
		else:
			n.take_hit(2, d)
		if is_instance_valid(n) and n.has_method("stun") and n.is_in_group("enemy"):
			n.stun(1.2)
		if n.is_in_group("enemy"):
			g.hitstop(0.07)
	for rk in get_tree().get_nodes_in_group("rock"):
		if rk.global_position.distance_to(at) < 1.8:
			rk.crumble()
	for pg in get_tree().get_nodes_in_group("peg"):
		if Vector3(pg.global_position.x, 0, pg.global_position.z).distance_to(Vector3(at.x, 0, at.z)) < 1.4:
			pg.pound()
	g.cut_grass(at, 1.2)


## Hit feedback: freeze-frame, shake, sparks, controller rumble. Finishers hit harder.
func _impact(n: Node3D, big: bool) -> void:
	g.hitstop(0.09 if big else 0.05)
	g.add_shake(0.22 if big else 0.08)
	g.rumble(0.3, 0.6 if big else 0.2, 0.12)
	var at := n.global_position.lerp(global_position, 0.35) + Vector3(0, 0.9, 0)
	Fx.burst(g, at, Color(1.0, 0.95, 0.7), 8 if big else 5, 5.0, 0.07)
	if big:
		Fx.ring(g, n.global_position + Vector3(0, 0.3, 0), Color(1.0, 0.9, 0.6, 1.0), 1.6, 0.2)
		if "knock" in n:
			n.knock *= 1.6


func is_spinning() -> bool:
	return st == St.SPIN


# ------------------------------------------------------------------ items
func cycle_item() -> void:
	var items: Array = Session.data["items"]
	if items.is_empty():
		return
	var i := items.find(Session.data["cur_item"])
	Session.data["cur_item"] = items[(i + 1) % items.size()]
	g.sfx.play("select", 0.0)


func use_item() -> void:
	var item: String = Session.data["cur_item"]
	match item:
		"bow", "fire_arrows", "ice_arrows":
			if not free_arrows and int(Session.data["arrows"]) <= 0:
				g.hud.toast("Out of arrows! Cut grass or visit the shop.", 1.5)
				g.sfx.play("deny")
				return
			var kind: String = {"bow": "normal", "fire_arrows": "fire", "ice_arrows": "ice"}[item]
			if kind != "normal":
				if energy < 15.0:
					g.hud.toast("Magic arrows need paint!", 1.2)
					g.sfx.play("deny")
					return
				energy -= 15.0
			if not free_arrows:
				Session.data["arrows"] = int(Session.data["arrows"]) - 1
			_aim()
			Arrow.fire(g, global_position + Vector3(0, 0.9, 0) + facing * 0.6, facing * 20.0, false, kind)
			g.sfx.play("bow")
			st = St.BOW
			st_t = 0.0
		"whistle":
			g.call_horse()
		"ring":
			if not get_tree().get_nodes_in_group("paint_ring").is_empty():
				return
			_aim()
			PaintRing.throw(g, global_position + Vector3(0, 0.9, 0) + facing * 0.6, facing)
			g.sfx.play("swing", 0.0, 2.0)
			st = St.BOW
			st_t = 0.0
		"hammer":
			_aim()
			st = St.HAMMER
			st_t = 0.0
			_hammer_done = false
			sword.visible = false
			_hammer_model().visible = true
		"bombs":
			if int(Session.data["bombs"]) <= 0:
				g.hud.toast("Out of ink bombs! Brushwick sells more.", 1.5)
				g.sfx.play("deny")
				return
			if get_tree().get_nodes_in_group("bomb").size() >= 2:
				return
			Session.data["bombs"] = int(Session.data["bombs"]) - 1
			var at := global_position + facing * 0.9
			if g.is_solid(g.cell_of(at)):
				at = global_position
			Bomb.place(g, at)
			g.sfx.play("select", 0.0)
		"grapple":
			_start_grapple()
		"bottle":
			var b: String = Session.data.get("bottle", "empty")
			if b == "empty":
				g.hud.toast("Your bottle is empty. Juniper sells potions by the Paint Spring.", 1.8)
				g.sfx.play("deny")
				return
			if b == "red":
				hp = max_hp
				g.hud.toast("Glug glug... All hearts restored!", 1.6)
			else:
				energy = paint_max
				hp = min(max_hp, hp + 4)
				g.hud.toast("Glug glug... Paint refilled!", 1.6)
			Session.data["bottle"] = "empty"
			g.sfx.play("heal", 0.0)
			Fx.burst(g, global_position + Vector3(0, 1.0, 0), Color(1.0, 0.4, 0.5) if b == "red" else Color(0.4, 0.6, 1.0), 16, 3.0, 0.1)
		_:
			g.hud.toast("No item yet.", 1.0)


func _aim() -> void:
	if target and is_instance_valid(target):
		_face_target()
		model.rotation.y = atan2(facing.x, facing.z)
		return
	var mv := get_move()
	if mv.length() > 0.3:
		facing = Vector3(mv.x, 0, mv.y).normalized()
	model.rotation.y = atan2(facing.x, facing.z)


func _start_grapple() -> void:
	_aim()
	# the brush only fires in the four cardinal directions
	if abs(facing.x) > abs(facing.z):
		gr_dir = Vector3(sign(facing.x), 0, 0)
	else:
		gr_dir = Vector3(0, 0, sign(facing.z) if facing.z != 0.0 else -1.0)
	facing = gr_dir
	model.rotation.y = atan2(facing.x, facing.z)
	gr_len = 0.0
	gr_pull = false
	gr_merge = false
	st = St.GRAPPLE
	st_t = 0.0
	gr_line.visible = true
	gr_head.visible = true
	g.sfx.play("grapple", 0.0)


func _grapple(delta: float) -> void:
	velocity = Vector3.ZERO
	var origin := global_position + Vector3(0, 0.9, 0)
	if not gr_pull:
		gr_len += GRAPPLE_SPEED * delta
		var head := origin + gr_dir * gr_len
		var c := g.cell_of(head)
		var hit_enemy := false
		for e in get_tree().get_nodes_in_group("enemy"):
			var ep: Vector3 = e.global_position
			if Vector2(ep.x - head.x, ep.z - head.z).length() < 0.8:
				if e.has_method("stun"):
					e.stun(1.5)
				hit_enemy = true
				break
		if hit_enemy or gr_len >= GRAPPLE_RANGE:
			_end_grapple()
			return
		if g.is_solid(c):
			var ch := g.raw_at(c)
			var back := c - Vector2i(int(gr_dir.x), int(gr_dir.z))
			if ch == "O":
				_begin_pull(g.cell_center(back), false)
			elif g.is_mergeable(c) and energy >= MERGE_COST:
				var n := Vector2i(int(-gr_dir.x), int(-gr_dir.z))
				gr_wall = c
				gr_n = n
				var fc := face_center(c, n)
				var t := Vector2(tangent(n))
				var off := Vector2(global_position.x, global_position.z) - fc
				var u: float = clamp(off.dot(t), -0.9, 0.9)
				var fp := fc + t * u
				gr_target = Vector3(fp.x, g.level_y(c + n), fp.y) + Vector3(n.x, 0, n.y) * WALL_OFFSET
				m_u = u
				gr_pull = true
				gr_merge = true
				g.sfx.play("hook", 0.0)
			else:
				g.sfx.play("clink", 0.0)
				_end_grapple()
				return
		_draw_line(origin, head)
	else:
		var to := gr_target - global_position
		var step := PULL_SPEED * delta
		if to.length() <= step:
			global_position = gr_target
			_arrive()
			return
		global_position += to.normalized() * step
		_draw_line(global_position + Vector3(0, 0.9, 0), gr_head.global_position)


func _begin_pull(target: Vector3, merge: bool) -> void:
	gr_target = target
	gr_pull = true
	gr_merge = merge
	g.sfx.play("hook", 0.0)


func _arrive() -> void:
	gr_line.visible = false
	gr_head.visible = false
	if gr_merge:
		m_wall = gr_wall
		m_n = gr_n
		m_sign = 1
		m_lock = Vector2.ZERO
		st = St.MERGED
		st_t = 0.0
		painting.visible = true
		_place_on_wall(1.0)
		g.sfx.play("merge_in", 0.0)
		Fx.burst(g, global_position + Vector3(0, 0.8, 0), Color(0.72, 0.45, 1.0), 12, 3.0)
	else:
		st = St.NORMAL
		_check_pit()


func _end_grapple() -> void:
	gr_line.visible = false
	gr_head.visible = false
	st = St.NORMAL


func _draw_line(a: Vector3, b: Vector3) -> void:
	var mid := (a + b) * 0.5
	var len := a.distance_to(b)
	gr_line.global_position = mid
	if len > 0.01:
		var bs := Basis.looking_at((b - a).normalized(), Vector3.UP)
		bs.z *= len
		gr_line.global_basis = bs
	gr_head.global_position = b
	gr_head.global_basis = Basis.looking_at(gr_dir, Vector3.UP)


## Item-get pose: hold the item up over the head.
func hold_up(kind: String) -> void:
	if held_item:
		held_item.queue_free()
		held_item = null
	if kind == "":
		st = St.NORMAL
		model.rotation.y = atan2(facing.x, facing.z)
		return
	st = St.HOLD
	model.rotation.y = 0.0
	held_item = Models.item_model(kind)
	add_child(held_item)
	held_item.position = Vector3(0, 2.25, 0)


func _sword_idle() -> void:
	sword.rotation = Vector3(1.15, -0.35, 0)


# ------------------------------------------------------------------ merge
static func tangent(n: Vector2i) -> Vector2i:
	return Vector2i(-n.y, n.x)


static func idot(a: Vector2i, b: Vector2i) -> int:
	return a.x * b.x + a.y * b.y


func face_center(wall: Vector2i, n: Vector2i) -> Vector2:
	var c := g.cell_center(wall)
	return Vector2(c.x, c.z) + Vector2(n) * Game.S * 0.5


func face_point() -> Vector2:
	return face_center(m_wall, m_n) + Vector2(tangent(m_n)) * m_u


# ------------------------------------------------------------------ lock-on
## Hold the target button (LT / F) to lock onto the nearest enemy, like Z-targeting.
func _update_target() -> void:
	if not Input.is_action_pressed("target"):
		if target:
			target = null
			g.set_reticle(null)
		return
	if target and (not is_instance_valid(target) or not target.is_in_group("enemy") or target.global_position.distance_to(global_position) > 15.0):
		target = null
	if target == null and Input.is_action_just_pressed("target") or target == null and Engine.get_physics_frames() % 10 == 0:
		var best: Node3D = null
		var bd := 12.0
		for e in get_tree().get_nodes_in_group("enemy"):
			if not is_instance_valid(e) or not e.visible:
				continue
			var to: Vector3 = e.global_position - global_position
			to.y = 0
			var dd := to.length() - (2.0 if to.normalized().dot(facing) > 0.5 else 0.0)
			if dd < bd:
				bd = dd
				best = e
		if best:
			target = best
			g.sfx.play("lock", 0.0, -6.0)
		g.set_reticle(target)


func _face_target() -> void:
	var to := target.global_position - global_position
	to.y = 0
	if to.length() > 0.1:
		facing = to.normalized()


# ------------------------------------------------------------------ dodge roll
func _start_roll(dir: Vector3) -> void:
	st = St.ROLL
	st_t = 0.0
	roll_dir = dir
	if target == null:
		facing = dir
	invuln = max(invuln, 0.3)
	g.sfx.play("roll", 0.1, -4.0)


func _roll(delta: float) -> void:
	var k := st_t / ROLL_TIME
	body.rotation.x = k * TAU
	body.position.y = sin(k * PI) * 0.2
	model.rotation.y = atan2(roll_dir.x, roll_dir.z)
	velocity = roll_dir * ROLL_SPEED * (1.0 - k * 0.4)
	move_and_slide()
	if int(st_t * 30.0) % 3 == 0:
		Fx.burst(g, global_position + Vector3(0, 0.1, 0), Color(0.8, 0.75, 0.65), 1, 1.0, 0.1)
	if Input.is_action_just_pressed("attack") and st_t > 0.08:
		# roll-slash: come out of the roll with a lunging finisher
		body.rotation.x = 0.0
		facing = roll_dir
		lunge = 10.0
		_start_attack(2)
		return
	for i in get_slide_collision_count():
		var col := get_slide_collision(i).get_collider()
		if col is Prop and (col.kind == "tree" or col.kind == "pine") and not _bonked.has(col):
			_bonked[col] = true
			col.bonk()
			g.sfx.play("bonk", 0.0, -2.0)
			g.add_shake(0.15)
			knock = -roll_dir * 6.0
			st = St.HURT
			st_t = 0.1
			body.rotation.x = 0.0
			return
	if _check_pit():
		body.rotation.x = 0.0
		return
	if st_t >= ROLL_TIME:
		body.rotation.x = 0.0
		body.position.y = 0.0
		st = St.NORMAL


# ------------------------------------------------------------------ lift & throw
func lift(obj: Node3D) -> void:
	carrying = obj
	obj.get_parent().remove_child(obj)
	add_child(obj)
	obj.position = Vector3(0, 2.05, 0)
	obj.rotation = Vector3.ZERO
	g.sfx.play("lift", 0.0, -4.0)


func throw_carried() -> void:
	if carrying == null:
		return
	var obj := carrying
	carrying = null
	var p := obj.global_position
	remove_child(obj)
	obj.queue_free()
	Thrown.launch(g, p, facing * 7.5 + Vector3(0, 3.5, 0))
	g.sfx.play("swing", 0.1)


func drop_carried() -> void:
	if carrying:
		var p := carrying.global_position
		carrying.queue_free()
		carrying = null
		Thrown.launch(g, p, Vector3(0, 0.5, 0))


func try_merge(silent := false) -> bool:
	if energy < MERGE_COST:
		g.hud.toast("Not enough paint. Wait for the meter to refill.", 1.5)
		g.sfx.play("deny")
		return false
	var c := g.cell_of(global_position)
	var p2 := Vector2(global_position.x, global_position.z)
	var best_d := 1.05
	var found := false
	for n in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
		var wall: Vector2i = c - n
		if not g.is_mergeable(wall):
			continue
		var fc := face_center(wall, n)
		var dist := (p2 - fc).dot(Vector2(n))
		# prefer the wall the hero is facing
		var facing_bonus := 0.25 if Vector2(facing.x, facing.z).dot(-Vector2(n)) > 0.5 else 0.0
		if dist - facing_bonus < best_d:
			best_d = dist - facing_bonus
			m_wall = wall
			m_n = n
			found = true
	if not found:
		if not silent:
			g.hud.toast("Get right up against a wall to merge.", 1.2)
		return false
	var t := Vector2(tangent(m_n))
	m_u = clamp((p2 - face_center(m_wall, m_n)).dot(t), -Game.S * 0.5, Game.S * 0.5)
	m_sign = 1
	m_lock = Vector2.ZERO
	st = St.MERGED
	st_t = 0.0
	painting.visible = true
	_place_on_wall(1.0)
	g.sfx.play("merge_in", 0.0)
	Fx.burst(get_parent(), global_position + Vector3(0, 0.8, 0), Color(0.72, 0.45, 1.0), 12, 3.0)
	return true


func _merged(delta: float) -> void:
	energy -= MERGE_DRAIN * delta
	if energy <= 0.0:
		energy = 0.0
		g.hud.toast("Out of paint!", 1.2)
		_unmerge(true)
		return
	var mv := get_move()
	var s := 0
	if mv.length() > 0.3:
		var mvn := mv.normalized()
		if m_lock != Vector2.ZERO and mvn.dot(m_lock) > 0.8:
			s = m_sign
		else:
			m_lock = Vector2.ZERO
			var d := mvn.dot(Vector2(tangent(m_n)))
			if abs(d) > 0.3:
				s = 1 if d > 0.0 else -1
	else:
		m_lock = Vector2.ZERO
	if s != 0:
		m_sign = s
		slide(s * MERGE_SPEED * delta, mv)
		_walk_t += delta * 10.0
	_place_on_wall(delta)
	if Input.is_action_just_pressed("merge") and st_t > 0.15:
		_unmerge(false)
	elif Input.is_action_just_pressed("attack") and st_t > 0.15 and Session.flag("ink_strike"):
		ink_strike()


## Ink Strike: burst out of the wall in a spray of paint and slash whatever is in front.
func ink_strike() -> void:
	_unmerge(false)
	if st != St.NORMAL:
		return
	lunge = 12.0
	_start_attack(2)
	g.sfx.play("merge_out", 0.0, 2.0)
	Fx.ring(g, global_position + Vector3(0, 0.6, 0), Color(0.72, 0.45, 1.0, 1.0), 2.0, 0.25)
	Fx.burst(g, global_position + Vector3(0, 0.9, 0), Color(0.72, 0.45, 1.0), 16, 6.0, 0.1)


## Moves `dist` metres along the wall track, turning at corners. Returns false if blocked.
func slide(dist: float, input_dir := Vector2.ZERO) -> bool:
	var half := Game.S * 0.5
	var remaining: float = abs(dist)
	var sgn := 1 if dist > 0.0 else -1
	var guard := 0
	while remaining > 0.0001 and guard < 8:
		guard += 1
		var target := m_u + sgn * remaining
		if target <= half and target >= -half:
			m_u = target
			return true
		var edge := half * sgn
		remaining -= abs(edge - m_u)
		m_u = edge
		var d := tangent(m_n) * sgn
		var f := m_wall + m_n
		var w2 := m_wall + d
		var f2 := f + d
		var corner := face_point()
		var nw: Vector2i
		var nn: Vector2i
		var nd: Vector2i
		var turned := true
		if g.is_solid(f2):
			if not g.is_mergeable(f2):
				return false               # door or gate: stop
			nw = f2; nn = -d; nd = m_n      # inner corner
		elif g.is_mergeable(w2):
			nw = w2; nn = m_n; nd = d       # straight on
			turned = false
		elif g.is_solid(w2):
			return false
		else:
			nw = m_wall; nn = d; nd = -m_n  # outer corner
		m_wall = nw
		m_n = nn
		var nt := tangent(m_n)
		m_u = (corner - face_center(m_wall, m_n)).dot(Vector2(nt))
		sgn = idot(nd, nt)
		m_sign = sgn
		if turned and input_dir.length() > 0.3:
			m_lock = input_dir.normalized()
	return true


func _place_on_wall(delta: float) -> void:
	var fp := face_point()
	var n3 := Vector3(m_n.x, 0, m_n.y)
	global_position = Vector3(fp.x, g.level_y(m_wall + m_n), fp.y) + n3 * WALL_OFFSET
	painting.global_position = global_position + Vector3(0, 0.12 + abs(sin(_walk_t)) * 0.05, 0)
	# tilt the painting toward the camera so side walls don't show it edge-on
	var face_dir := (n3 * 0.6 + Vector3(0, 0.9, 1.0)).normalized()
	var target := Basis.looking_at(-face_dir, Vector3.UP)
	painting.global_basis = painting.global_basis.slerp(target, clamp(delta * 20.0, 0.0, 1.0)).orthonormalized()
	# face the travel direction
	var travel := Vector2(tangent(m_n)) * m_sign
	var right := Vector2(painting.global_basis.x.x, painting.global_basis.x.z)
	m_flip = 1.0 if travel.dot(right) >= 0.0 else -1.0
	painting.get_child(0).scale = Vector3(m_flip, 1, 1) * 1.25
	# flicker when the paint is nearly gone
	painting.visible = energy > 20.0 or int(st_t * 12.0) % 2 == 0


func _unmerge(forced: bool) -> void:
	var f := m_wall + m_n
	if g.is_pit(f) and not forced:
		g.hud.toast("You can't step out over a pit!", 1.2)
		g.sfx.play("deny")
		return
	var n3 := Vector3(m_n.x, 0, m_n.y)
	var t := Vector2(tangent(m_n))
	var u: float = clamp(m_u, -0.5, 0.5)
	var fc := face_center(m_wall, m_n) + t * u
	global_position = Vector3(fc.x, g.level_y(f), fc.y) + n3 * 0.6
	facing = n3
	model.rotation.y = atan2(facing.x, facing.z)
	painting.visible = false
	st = St.NORMAL
	st_t = 0.0
	invuln = max(invuln, 0.3)
	g.sfx.play("merge_out", 0.0)
	Fx.burst(get_parent(), global_position + Vector3(0, 0.8, 0), Color(0.72, 0.45, 1.0), 10, 3.0)
	_check_pit()


# ------------------------------------------------------------------ damage
## 0 = not blocked, 1 = blocked by the shield, 2 = perfect parry.
func shield_check(from: Vector3) -> int:
	if not shielding or st != St.NORMAL or riding:
		return 0
	var to := from - global_position
	to.y = 0
	if to.length() < 0.01 or facing.dot(to.normalized()) < 0.35:
		return 0
	return 2 if shield_t < 0.25 else 1


func _on_block(kind: int, from: Vector3) -> void:
	var away := global_position - from
	away.y = 0
	knock = away.normalized() * (2.0 if kind == 2 else 5.0)
	Fx.burst(g, global_position + facing * 0.6 + Vector3(0, 0.9, 0), Color(1.0, 0.95, 0.6), 8 if kind == 2 else 4, 3.0, 0.07)
	if kind == 2:
		g.sfx.play("parry", 0.0)
		g.hitstop(0.12)
		g.rumble(0.3, 0.6, 0.15)
		g.hud.toast("PARRY!", 0.8)
		for e in get_tree().get_nodes_in_group("enemy"):
			if is_instance_valid(e) and e.global_position.distance_to(from) < 3.0:
				if e.has_method("parried"):
					e.parried()
				elif e.has_method("stun"):
					e.stun(2.0)
				break
	else:
		g.sfx.play("clang", 0.1, -4.0)


func hurt(dmg: int, from: Vector3) -> void:
	if not can_be_hit() or not g.is_playing():
		return
	var sc := shield_check(from)
	if sc > 0:
		_on_block(sc, from)
		return
	drop_carried()
	if riding:
		dismount()
	if Session.flag("charm") and dmg >= 2:
		dmg = int(ceil(dmg / 2.0))
	hp -= dmg
	invuln = 1.1
	var away := global_position - from
	away.y = 0.0
	knock = away.normalized() * 11.0 if away.length() > 0.01 else -facing * 11.0
	g.sfx.play("hurt")
	g.add_shake(0.25)
	g.rumble(0.6, 0.4, 0.2)
	if hp <= 0:
		hp = 0
		_die()
		return
	st = St.HURT
	st_t = 0.0
	_sword_idle()


func _hurt(delta: float) -> void:
	velocity = knock
	knock = knock.move_toward(Vector3.ZERO, 40.0 * delta)
	move_and_slide()
	if _check_pit():
		return
	if st_t > 0.22:
		st = St.NORMAL


func _start_fall() -> void:
	st = St.FALL
	st_t = 0.0
	painting.visible = false
	g.sfx.play("fall", 0.0)


func _fall(_delta: float) -> void:
	var k: float = st_t / 0.8
	model.position.y = -k * k * 3.0
	model.scale = _base_scale * max(0.05, 1.0 - k)
	if st_t == _delta_first():
		if g.is_water(g.cell_of(global_position)):
			g.sfx.play("splash", 0.0)
			Fx.burst(g, global_position + Vector3(0, -0.2, 0), Color(0.5, 0.75, 1.0), 14, 4.0, 0.12)
	if st_t >= 0.8:
		model.position.y = 0.0
		model.scale = _base_scale
		hp -= 2
		if hp <= 0:
			hp = 0
			_die()
			return
		global_position = last_safe
		g.cam.global_position = global_position + Game.CAM_OFFSET
		invuln = 1.2
		knock = Vector3.ZERO
		st = St.NORMAL
		g.sfx.play("hurt")


func _delta_first() -> float:
	return get_physics_process_delta_time()


func _die() -> void:
	st = St.DEAD
	painting.visible = false
	model.rotation.z = PI / 2
	model.position.y = 0.3
	g.game_over()



# ------------------------------------------------------------------ horse riding
func mount(h: Horse) -> void:
	riding = h
	shielding = false
	target = null
	g.set_reticle(null)
	h.mounted = true
	global_position = h.global_position
	facing = Vector3(sin(h.rotation.y), 0, cos(h.rotation.y))
	model.position.y = 0.95
	g.sfx.play("neigh", 0.1, -4.0)
	g.hud.toast("A: gallop dash (carrots)   B: get off", 2.0)


func dismount() -> void:
	if riding == null:
		return
	var h := riding
	riding = null
	h.mounted = false
	model.position.y = 0.0
	var side := Vector3(-facing.z, 0, facing.x)
	global_position = h.global_position + side * 1.0
	Session.data["horse_pos"] = [h.global_position.x, h.global_position.z]


func _ride(delta: float) -> void:
	var mv := get_move()
	var dir := Vector3(mv.x, 0, mv.y)
	carrots = min(3.0, carrots + delta / 3.0)
	dash_t = max(0.0, dash_t - delta)
	if Input.is_action_just_pressed("attack") and carrots >= 1.0 and dash_t <= 0.0:
		carrots -= 1.0
		dash_t = 0.9
		g.sfx.play("neigh", 0.1, -6.0)
	if Input.is_action_just_pressed("merge"):
		dismount()
		return
	if Input.is_action_just_pressed("item") and Session.data["cur_item"] in ["bow", "fire_arrows", "ice_arrows"]:
		use_item()
	var speed := 16.0 if dash_t > 0.0 else 10.5
	if dir.length() > 0.15:
		var want := atan2(dir.x, dir.z)
		var cur := atan2(facing.x, facing.z)
		cur = lerp_angle(cur, want, 1.0 - exp(-6.0 * delta))
		facing = Vector3(sin(cur), 0, cos(cur))
		_walk_t += delta * 14.0
	elif dash_t <= 0.0:
		speed = 0.0
	velocity = facing * speed * (dir.length() if dash_t <= 0.0 else 1.0) + knock
	knock = knock.move_toward(Vector3.ZERO, 40.0 * delta)
	move_and_slide()
	model.rotation.y = atan2(facing.x, facing.z)
	model.position.y = 0.95 + abs(sin(_walk_t)) * 0.08
	riding.global_position = global_position
	riding.rotation.y = model.rotation.y
	riding.gallop = velocity.length()
	if dash_t > 0.0 and int(dash_t * 20.0) % 2 == 0:
		Fx.burst(g, global_position + Vector3(0, 0.1, 0) - facing, Color(0.8, 0.72, 0.6), 2, 2.0, 0.12)
	if _check_pit():
		dismount()
