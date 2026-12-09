extends SceneTree
## Headless gameplay tests: godot --headless --script res://tests/run_tests.gd

var g: Game
var fails := 0
var passes := 0


func _initialize() -> void:
	_run.call_deferred()


func check(cond: bool, msg: String) -> void:
	print(("PASS " if cond else "FAIL ") + msg)
	if cond:
		passes += 1
	else:
		fails += 1


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func secs(t: float) -> void:
	var el := 0.0
	while el < t:
		await physics_frame
		el += 1.0 / 60.0


## Builds a fresh scene in a level (like a warp / reload would).
func enter(level: String, spawn: Vector2i) -> void:
	if current_scene:
		current_scene.queue_free()
		await process_frame
	Session.data["level"] = level
	Session.data["spawn"] = [spawn.x, spawn.y]
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await frames(3)
	g = Game.inst
	g.dialogue.auto_advance = true
	await settle()


## Waits until no story scene is running.
func settle() -> void:
	for i in 300:
		if Game.inst.state == "play":
			break
		await physics_frame
	g = Game.inst
	g.dialogue.auto_advance = true


func place(c: Vector2i, off := Vector3.ZERO, face := Vector3(0, 0, -1)) -> void:
	g.player.global_position = g.cell_center(c) + off
	g.player.st = Player.St.NORMAL
	g.player.facing = face
	g.player.velocity = Vector3.ZERO


func slide_until(target_floor: Vector2i, max_steps := 600) -> bool:
	var p := g.player
	for i in max_steps:
		if p.m_wall + p.m_n == target_floor and abs(p.m_u) < 0.2:
			return true
		p.slide(p.m_sign * 0.1)
	return false


## Flood fill over walkable cells (no merging, no grapple).
func walk_reach(start: Vector2i) -> Dictionary:
	var seen := {start: true}
	var q := [start]
	while not q.is_empty():
		var c: Vector2i = q.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if seen.has(n):
				continue
			var ch := g.raw_at(n)
			if (g.is_floor(n) or ch == "u") and can_step(c, n):
				seen[n] = true
				q.append(n)
	return seen


## Height rules: walk on the level, drop off ledges, climb only by stairs.
func can_step(a: Vector2i, b: Vector2i) -> bool:
	if g.is_stair(b):
		var si := g.stair_info(b)
		return a == b - si[0] or a == b + si[0]
	if g.is_stair(a):
		var sa := g.stair_info(a)
		if b == a + sa[0]:
			return g.level_of(b) <= sa[2]
		if b == a - sa[0]:
			return true
		return g.level_of(b) >= sa[2]
	return g.level_of(b) <= g.level_of(a)


func get_nodes_in_group_count(grp: String) -> int:
	return get_nodes_in_group_list(grp).size()


func get_nodes_in_group_list(grp: String) -> Array:
	return root.get_tree().get_nodes_in_group(grp)


## Enter a level and let any arrival scene play out.
func enter2(level: String, spawn: Vector2i) -> void:
	await enter(level, spawn)
	await secs(1.2)
	await settle()


func wait_reload() -> void:
	# go_to() reloads the scene; wait for the new Game instance
	var old := g
	for i in 400:
		await process_frame
		if Game.inst != old and Game.inst != null and Game.inst.is_node_ready():
			break
	await frames(3)
	g = Game.inst
	g.dialogue.auto_advance = true
	await settle()


func _run() -> void:
	Session.load_settings()
	Session.erase(2)
	Session.new_game(2)
	for f in ["intro", "pip"]:
		Session.set_flag(f)

	# ------------------------------------------------------------ field basics
	await enter("field", Vector2i(9, 30))
	check(g.level_id == "field" and g.player != null and g.npcs.size() == 15, "overworld loads with 15 villagers (%d)" % g.npcs.size())
	check(g.grass_cells.size() > 50, "tall grass placed (%d tufts)" % g.grass_cells.size())
	check(g.is_solid(Vector2i(40, 5)), "blight barrier blocks the crypt before the Sunstone")
	# grass cutting
	var gc: Vector2i = g.grass_cells.keys()[0]
	place(gc + Vector2i(0, 1), Vector3.ZERO, Vector3(0, 0, -1))
	g.player._start_attack()
	await frames(20)
	check(g.raw_at(gc) == ",", "sword cuts tall grass")
	# shop: buy the bomb bag, then leave
	Session.data["coins"] = 100
	g.dialogue.auto_choices = [0, -1]
	await Story._shop(g)
	g.dialogue.auto_choices.clear()
	check(Session.has_item("bombs") and int(Session.data["coins"]) == 70 and int(Session.data["bombs"]) >= 5, "bought ink bombs at Brushwick's (coins %d)" % int(Session.data["coins"]))
	g.state = "play"
	# bomb opens the cracked rock
	Session.data["cur_item"] = "bombs"
	place(Vector2i(23, 11), Vector3.ZERO, Vector3(0, 0, -1))
	g.player.use_item()
	place(Vector2i(23, 13))
	await secs(2.3)
	check(g.raw_at(Vector2i(23, 10)) == "," and Session.marked("field", Vector2i(23, 10)), "ink bomb blew open the cracked wall")
	# heart piece chest in the cave
	place(Vector2i(22, 8), Vector3.ZERO, Vector3(0, 0, -1))
	g.player.hp = g.player.max_hp
	check(g.try_interact(), "can open the cave chest")
	await settle()
	check(int(Session.data["heart_pieces"]) == 1, "got a piece of heart")
	# grapple across the river to the island
	Session.give_item("grapple")
	Session.data["cur_item"] = "grapple"
	place(Vector2i(25, 27), Vector3.ZERO, Vector3(1, 0, 0))
	g.player.use_item()
	await secs(1.5)
	check(g.cell_of(g.player.global_position) == Vector2i(31, 27) and g.player.st == Player.St.NORMAL, "grapple brush pulled Rook onto the island (cell %s)" % g.cell_of(g.player.global_position))
	place(Vector2i(31, 27), Vector3.ZERO, Vector3(0, 0, -1))
	g.try_interact()
	await settle()
	check(int(Session.data["heart_pieces"]) == 2, "island chest gave another heart piece")
	# grapple at a wall merges into it
	place(Vector2i(5, 13), Vector3.ZERO, Vector3(-1, 0, 0))
	for e in get_nodes_in_group("enemy"):
		if e.global_position.distance_to(g.player.global_position) < 14.0:
			e.queue_free()
	await frames(1)
	g.player.energy = 100
	g.player.use_item()
	await secs(1.0)
	check(g.player.st == Player.St.MERGED and g.player.m_n == Vector2i(1, 0), "grapple into a cliff wall auto-merges")
	g.player._unmerge(true)
	await frames(5)
	# --- bigger overworld: everything important is reachable on foot from the village
	var reach := walk_reach(Vector2i(9, 30))
	for spot in [[Vector2i(10, 3), "Hollow Keep entrance"], [Vector2i(40, 6), "crypt approach"], [Vector2i(52, 34), "Hollis Farm"], [Vector2i(55, 5), "Paint Spring"], [Vector2i(26, 42), "end of the lake pier"], [Vector2i(48, 23), "rock ring in the pines"], [Vector2i(54, 38), "inside the pasture"], [Vector2i(42, 26), "chasm ledge viewpoint"], [Vector2i(39, 19), "hilltop"], [Vector2i(7, 40), "south-west hill"]]:
		check(reach.has(spot[0]), "reachable on foot: " + spot[1])
	check(not reach.has(Vector2i(44, 32)), "chasm ledge chest still needs the wall-merge")
	check(g.level_of(Vector2i(10, 5)) == 1 and is_equal_approx(g.ground_y(g.cell_center(Vector2i(10, 13))), 0.75), "plateau is raised and stairs slope between levels")
	# walking down the stairs and jumping off a ledge
	place(Vector2i(10, 12), Vector3.ZERO, Vector3(0, 0, 1))
	g.player.global_position.y = g.ground_y(g.player.global_position)
	g.player.touch_vec = Vector2(0, 1)
	await secs(0.8)
	g.player.touch_vec = Vector2.ZERO
	check(g.cell_of(g.player.global_position).y >= 14 and g.player.global_position.y < 0.1, "walked down the stairs to low ground")
	place(Vector2i(12, 14), Vector3.ZERO, Vector3(0, 0, -1))
	g.player.global_position.y = 0.0
	g.player.touch_vec = Vector2(0, -1)
	await secs(0.6)
	g.player.touch_vec = Vector2.ZERO
	check(g.cell_of(g.player.global_position).y >= 13, "cliff blocks walking up onto the plateau")
	place(Vector2i(12, 12), Vector3.ZERO, Vector3(0, 0, 1))
	g.player.global_position.y = 1.5
	g.player.touch_vec = Vector2(0, 1)
	await secs(0.8)
	g.player.touch_vec = Vector2.ZERO
	check(g.cell_of(g.player.global_position).y >= 13 and g.player.global_position.y < 0.1, "jumped down off the ledge")
	check(not reach.has(Vector2i(22, 42)), "lake island still needs the grapple")
	check(get_nodes_in_group("critter").size() > 35, "wildlife spawned (%d animals)" % get_nodes_in_group("critter").size())
	# cut a bush
	var bush: Bush = null
	for n in g.get_children():
		if n is Bush:
			bush = n
			break
	var bc := bush.cell
	bush.take_hit(1, Vector3.FORWARD)
	check(g.is_floor(bc), "cutting a bush clears the way")
	# farm quest
	g.dialogue.auto_advance = true
	await Story._hollis(g)
	check(Session.flag("chicken_quest"), "Hollis asks for help finding his chickens")
	var runaways := get_nodes_in_group("interactable").filter(func(a): return a is Animal and a.kind == "runaway")
	check(runaways.size() == 5, "5 runaway chickens are loose")
	for a in runaways:
		place(g.cell_of(a.global_position))
		a.interact()
	await frames(2)
	check(int(Session.data["chickens"]) == 5, "caught all 5 chickens")
	var hp_before := int(Session.data["heart_pieces"])
	await Story._hollis(g)
	g.state = "play"
	check(int(Session.data["heart_pieces"]) == hp_before + 1 and Session.flag("chicken_done"), "Hollis's reward: a piece of heart")
	# bomb a rock open in the pines
	Session.data["bombs"] = 5
	Session.data["cur_item"] = "bombs"
	place(Vector2i(48, 23), Vector3.ZERO, Vector3(1, 0, 0))
	g.player.use_item()
	place(Vector2i(46, 21))
	await secs(2.3)
	check(g.is_floor(Vector2i(49, 23)), "an ink bomb shattered a rock")
	# paint spring heals
	place(Vector2i(55, 5))
	g.player.hp = 2
	await secs(1.5)
	check(g.player.hp > 2, "the Paint Spring heals (hp %d)" % g.player.hp)
	g.player.hp = g.player.max_hp
	# pet the dog
	var dog: Animal = null
	for a in get_nodes_in_group("critter"):
		if a.kind == "dog":
			dog = a
	place(g.cell_of(dog.global_position) + Vector2i(1, 0), Vector3.ZERO, Vector3(-1, 0, 0))
	dog.global_position = g.player.global_position + Vector3(-0.8, 0, 0)
	check(g.try_interact(), "can pet Biscuit the dog")
	# ducks stay in the water
	await secs(2.0)
	var dry := 0
	for a in get_nodes_in_group("critter"):
		if a.kind == "duck" and not g.is_water(g.cell_of(a.global_position)):
			dry += 1
	check(dry == 0, "ducks stay on the water")
	# save / load round trip
	g.sync_player()
	Session.save()
	var saved := Session.slot_summary(2)
	check(saved.get("items", []).has("grapple") and int(saved.get("heart_pieces", 0)) == 3, "save file stores items and heart pieces")
	# warp into the keep
	place(Vector2i(10, 3), Vector3.ZERO, Vector3(0, 0, -1))
	g.player.touch_vec = Vector2(0, -1)
	await wait_reload()
	check(g.level_id == "keep" and g.cell_of(g.player.global_position) == Vector2i(16, 37), "walking into the keep entrance warps inside")

	# ------------------------------------------------------------ keep
	var p := g.player
	place(Vector2i(12, 29), Vector3(-0.5, 0, 0), Vector3(-1, 0, 0))
	check(p.try_merge(), "merge onto R2 west wall")
	p.m_sign = -1
	check(slide_until(Vector2i(12, 25)), "slid north over the pit")
	p._unmerge(false)
	check(p.st == Player.St.NORMAL and g.cell_of(p.global_position) == Vector2i(12, 25), "stepped out north of the chasm")
	place(Vector2i(23, 17), Vector3(0, 0, -0.5))
	p.energy = 100
	p.try_merge()
	p.m_sign = -1
	var reached := false
	for i in 600:
		if p.m_wall + p.m_n == Vector2i(26, 14) and abs(p.m_u) < 0.2:
			reached = true
			break
		p.slide(p.m_sign * 0.1)
	check(reached, "wrapped corners to the key island")
	p._unmerge(false)
	place(Vector2i(26, 14), Vector3.ZERO, Vector3(-1, 0, 0))
	g.try_interact()
	await settle()
	check(Session.keys_for("keep") == 1, "small key from the island chest")
	place(Vector2i(11, 17))
	p.touch_vec = Vector2(-1, 0)
	await frames(40)
	p.touch_vec = Vector2.ZERO
	check(g.raw_at(Vector2i(10, 17)) == "." and Session.keys_for("keep") == 0, "locked door opened")
	place(Vector2i(7, 19), Vector3.ZERO, Vector3(1, 0, 0))
	g.try_interact()
	await settle()
	check(Session.has_item("bow") and int(Session.data["arrows"]) >= 20, "Paint Bow from the sentry room chest")
	# spin attack
	place(Vector2i(14, 17))
	var bl: Node = null
	for e in get_nodes_in_group("enemy"):
		if e is Blob:
			bl = e
	if bl:
		bl.global_position = p.global_position + Vector3(1.6, 0, 0)
	p.invuln = 10.0
	p.st = Player.St.CHARGE
	p.st_t = 1.0
	p.charged = true
	await frames(2)
	check(p.st == Player.St.SPIN, "releasing a charged sword starts a spin attack")
	await frames(30)
	check(bl == null or not is_instance_valid(bl) or bl.hp <= 0, "spin attack hit the slime")
	# boss
	Session.data["boss_key"]["keep"] = true
	place(Vector2i(16, 8))
	p.invuln = 100.0
	var boss: Warden = g.boss
	boss.wake()
	boss.hp = 1
	boss.take_hit(1, Vector3.FORWARD)
	await secs(2.5)
	var stone_found := false
	for n in g.get_children():
		if n is Pickup and n.kind == "sunstone":
			stone_found = true
			p.global_position = n.global_position
	check(stone_found and Session.flag("beat_keep"), "Warden defeated, Sunstone appeared")
	await wait_reload()
	check(Session.flag("sunstone") and g.level_id == "field", "Sunstone taken, back in the overworld")
	check(not g.is_solid(Vector2i(40, 5)), "blight barrier is gone")
	check(g.env.adjustment_saturation >= 0.85, "colours partly restored")

	# ------------------------------------------------------------ crypt
	await enter("crypt", Vector2i(18, 38))
	p = g.player
	check(g.level_id == "crypt" and g.bars.has("bars_e"), "crypt loads with barred door")
	Session.data["cur_item"] = "bow"
	place(Vector2i(21, 23), Vector3.ZERO, Vector3(0, 0, -1))
	p.use_item()
	await secs(0.6)
	check(g.raw_at(Vector2i(26, 23)) == ".", "paint arrow hit the eye switch and the bars opened")
	# grapple to the key island in the pit room
	Session.data["cur_item"] = "grapple"
	place(Vector2i(32, 22), Vector3.ZERO, Vector3(0, 0, -1))
	p.use_item()
	await secs(1.5)
	check(g.cell_of(p.global_position) == Vector2i(32, 14), "grappled over the pit to the island post (cell %s, st %d, grid %s)" % [g.cell_of(p.global_position), p.st, g.raw_at(Vector2i(32, 13))])
	place(Vector2i(32, 14), Vector3.ZERO, Vector3(-1, 0, 0))
	place(Vector2i(31, 14), Vector3.ZERO, Vector3(0, 0, -1))
	g.try_interact()
	await settle()
	check(Session.keys_for("crypt") == 1, "crypt small key")
	# knight: blocks from the front, hurt from behind
	var kn := Knight.new()
	g.add_child(kn)
	kn.global_position = g.cell_center(Vector2i(4, 28))
	await frames(2)
	kn.facing = Vector3(0, 0, 1)
	kn.take_hit(1, Vector3(0, 0, -1))
	check(kn.hp == 4, "knight's shield blocks a frontal hit")
	kn.take_hit(1, Vector3(0, 0, 1))
	check(kn.hp == 3, "knight takes a hit from behind")
	# ghost reaches a merged painting
	place(Vector2i(12, 28), Vector3(-0.5, 0, 0), Vector3(-1, 0, 0))
	p.energy = 100
	p.invuln = 0
	p.try_merge()
	var gh := Ghost.new()
	g.add_child(gh)
	gh.global_position = p.global_position + Vector3(0.4, 0, 0)
	var hp0 := p.hp
	await frames(5)
	check(p.st != Player.St.MERGED and p.hp < hp0, "ghost pulled Rook out of the wall")
	gh.queue_free()
	p.hp = p.max_hp
	# wraith
	place(Vector2i(18, 5))
	p.invuln = 100.0
	var wr: Wraith = g.boss
	wr.wake()
	var out := false
	for i in 400:
		await physics_frame
		if wr._out():
			out = true
			break
	check(out, "Ink Wraith emerged from a wall")
	wr.arrow_hit(Vector3.FORWARD)
	check(wr.st == Wraith.St.STUN, "a paint arrow knocks the Wraith down")
	var h0 := wr.hp
	wr.take_hit(1, Vector3.FORWARD)
	check(wr.hp == h0 - 2, "stunned Wraith takes double sword damage")
	wr.hp = 1
	wr.take_hit(1, Vector3.FORWARD)
	await secs(2.5)
	var moon := false
	for n in g.get_children():
		if n is Pickup and n.kind == "moonstone":
			moon = true
			p.global_position = n.global_position
	check(moon, "Moonstone appeared")
	await wait_reload()
	check(Session.flag("mira_rescued"), "Mira freed when the Wraith fell")
	await wait_reload()
	await settle()
	check(Session.flag("moonstone") and Session.flag("stolen"), "Vaun stole the stones after the Moonstone")
	check(g.is_floor(Vector2i(39, 18)), "the Gray Spire entrance opened on the eastern hill")
	check(g.env.adjustment_saturation < 0.6, "the world went gray again")

	# ------------------------------------------------------------ village extras
	Session.data["coins"] = 300
	g.dialogue.auto_choices = [0, -1]
	await Story._juniper(g)
	check(Session.has_item("bottle") and Session.data["bottle"] == "red", "bought a red potion in a bottle from Juniper")
	Session.data["cur_item"] = "bottle"
	g.state = "play"
	g.player.hp = 2
	g.player.use_item()
	check(g.player.hp == g.player.max_hp and Session.data["bottle"] == "empty", "drinking the red potion restores all hearts")
	g.dialogue.auto_choices = [0, -1]
	await Story._kiki(g)
	check(Session.flag("quiver") and Session.arrow_cap() == 99, "Kiki sold the Big Quiver")
	g.dialogue.auto_choices = [0]
	await Story._reel(g)
	g.dialogue.auto_choices.clear()
	var fishing: Fishing = null
	for n in g.get_children():
		if n is Fishing:
			fishing = n
	check(fishing != null and g.state == "fishing", "fishing started on Old Reel's pier")
	fishing.bite_at = 0.1
	for i in 60:
		await process_frame
		if fishing.phase == "bite":
			break
	var ev := InputEventAction.new()
	ev.action = "attack"
	ev.pressed = true
	Input.parse_input_event(ev)
	await process_frame
	await process_frame
	ev = InputEventAction.new()
	ev.action = "attack"
	ev.pressed = false
	Input.parse_input_event(ev)
	await secs(0.3)
	await settle()
	check(int(Session.data.get("fish_record", 0)) > 0, "caught a fish (%d cm)" % int(Session.data.get("fish_record", 0)))
	# lift and throw a pot
	var pot: Node3D = null
	for n in get_nodes_in_group("pot"):
		var clear := true
		for npc in g.npcs:
			if npc.global_position.distance_to(n.global_position) < 4.5:
				clear = false
		if clear:
			pot = n
			break
	place(g.cell_of(pot.global_position) + Vector2i(0, 1), Vector3(0, 0, -0.9), Vector3(0, 0, -1))
	var lifted := g.try_interact()
	check(lifted and g.player.carrying != null, "lifted a pot over Rook's head")
	g.player.throw_carried()
	await secs(1.0)
	var flying := 0
	for n in g.get_children():
		if n is Thrown:
			flying += 1
	check(g.player.carrying == null and flying == 0, "threw the pot and it smashed")
	# dodge roll
	place(Vector2i(20, 16), Vector3.ZERO, Vector3(1, 0, 0))
	for e in get_nodes_in_group_list("enemy"):
		if e.global_position.distance_to(g.player.global_position) < 12.0:
			e.queue_free()
	await frames(2)
	var x0 := g.player.global_position.x
	g.player._start_roll(Vector3(1, 0, 0))
	check(g.player.invuln > 0.0, "rolling makes Rook briefly invulnerable")
	await secs(0.5)
	for i in 30:
		if g.player.st == Player.St.NORMAL:
			break
		await physics_frame
	check(g.player.global_position.x - x0 > 2.5 and g.player.st == Player.St.NORMAL, "dodge roll covers ground (%.1f m)" % (g.player.global_position.x - x0))
	# lock-on (clear wandering enemies so the wolf is the nearest)
	for e in get_nodes_in_group_list("enemy"):
		if e.global_position.distance_to(g.player.global_position) < 14.0:
			e.queue_free()
	await frames(1)
	var wolf := Wolf.new()
	g.add_child(wolf)
	wolf.global_position = g.player.global_position + Vector3(4, 0, 0)
	Input.action_press("target")
	await frames(3)
	check(g.player.target == wolf, "holding the lock-on button targets the nearest enemy")
	g.player.facing = Vector3(0, 0, 1)
	await frames(2)
	check(g.player.facing.dot(Vector3(1, 0, 0)) > 0.8, "while locked on, Rook keeps facing the target")
	Input.action_release("target")
	await frames(2)
	check(g.player.target == null, "letting go releases the lock")
	wolf.queue_free()
	g.player.hp = g.player.max_hp

	# ------------------------------------------------------------ Gray Spire
	await enter("spire", Vector2i(14, 34))
	p = g.player
	check(g.level_id == "spire" and get_nodes_in_group("block").size() == 2 and g.plates.size() == 2, "Gray Spire loads with blocks and floor switches")
	p.invuln = 1000.0
	for sp in get_nodes_in_group("enemy"):
		if sp is Spiker:
			sp.queue_free()
	for col in [10, 18]:
		place(Vector2i(col, 25), Vector3.ZERO, Vector3(0, 0, -1))
		p.touch_vec = Vector2(0, -1)
		await secs(4.5)
		p.touch_vec = Vector2.ZERO
	var bcells := []
	for b in get_nodes_in_group("block"):
		bcells.append(b.cell)
	check(g.raw_at(Vector2i(10, 20)) == "&" and g.raw_at(Vector2i(18, 20)) == "&", "pushed both blocks onto the switches %s, rook at %s st %d" % [bcells, g.cell_of(p.global_position), p.st])
	await frames(3)
	check(g.is_floor(Vector2i(14, 19)), "the switches opened the bars")
	place(Vector2i(14, 16))
	for e in get_nodes_in_group("enemy"):
		if Rect2i(6, 11, 17, 7).has_point(g.cell_of(e.global_position)):
			e.queue_free()
	await secs(1.2)
	check(g.is_floor(Vector2i(14, 10)), "clearing the arena opened the north bars")
	# up the stairs to the gallery
	place(Vector2i(14, 11), Vector3.ZERO, Vector3(0, 0, -1))
	p.touch_vec = Vector2(0, -1)
	await secs(1.0)
	p.touch_vec = Vector2.ZERO
	check(p.global_position.y > 1.3, "climbed the stairs to the upper gallery (y %.2f)" % p.global_position.y)
	# merge along the tower wall to the boss key ledge
	place(Vector2i(26, 8), Vector3(0.5, 0, 0), Vector3(1, 0, 0))
	p.energy = 100
	check(p.try_merge(), "merged into the tower wall")
	p.m_sign = 1 if Player.tangent(p.m_n).y < 0 else -1
	check(slide_until(Vector2i(26, 3)), "slid over the chasm to the ledge")
	p._unmerge(false)
	place(Vector2i(25, 3), Vector3.ZERO, Vector3(-1, 0, 0))
	g.try_interact()
	await settle()
	check(Session.data["boss_key"].get("spire", false), "got the Spire's Boss Key")
	# new enemy behaviours
	var spk := Spiker.new()
	g.add_child(spk)
	spk.global_position = g.cell_center(Vector2i(6, 7))
	await frames(2)
	spk.take_hit(1, Vector3.RIGHT)
	check(spk.hp == 2, "the sword bounces off a spiker")
	spk.stun(3.0)
	spk.take_hit(1, Vector3.RIGHT)
	check(spk.hp == 1, "a stunned spiker can be hurt")
	spk.queue_free()
	var mim: Mimic = null
	for e in g.get_children():
		if e is Mimic:
			mim = e
	place(g.cell_of(mim.global_position) + Vector2i(1, 0))
	await frames(5)
	check(mim.awake and mim.is_in_group("enemy"), "the mimic chest woke up and attacked")

	# ------------------------------------------------------------ Vaun
	await enter("spire_top", Vector2i(10, 13))
	p = g.player
	p.invuln = 1000.0
	await secs(0.5)
	var vb: VaunBoss = g.boss
	check(vb != null and vb.st == VaunBoss.St.HIDE and vb.easels.size() == 4, "Vaun hides inside one of four easels")
	var fake: Node3D = vb.easels.filter(func(e): return e != vb.real_easel)[0]
	vb.easel_hit(fake)
	check(vb.st == VaunBoss.St.HIDE, "hitting a fake canvas doesn't find him")
	vb.easel_hit(vb.real_easel)
	check(vb.st == VaunBoss.St.STUNNED, "hitting the real canvas knocks Vaun out")
	for i in 6:
		vb.take_hit(1, Vector3.FORWARD)
	check(vb.st == VaunBoss.St.GROW, "phase two: the Gray Colossus")
	await secs(1.8)
	var hp_front := vb.hp
	vb.take_hit(1, -Vector3(sin(vb.rotation.y), 0, cos(vb.rotation.y)))
	check(vb.hp == hp_front, "the Colossus can't be hurt from the front")
	vb.stun(2.0)
	check(vb.st == VaunBoss.St.KNEEL, "grappling the Colossus brings him to his knees")
	vb.hp = 2
	vb.take_hit(1, Vector3.FORWARD)
	check(vb.st == VaunBoss.St.DEAD, "Vaun is defeated")
	await secs(3.0)
	await wait_reload()
	await secs(1.0)
	g.menu._skip = true
	await settle()
	check(Session.flag("vaun_beaten") and Session.flag("ending"), "final ending played after Vaun")
	# ------------------------------------------------------------ v0.5: Frostpeak batch
	Session.set_flag("sunstone")
	Session.set_flag("horse")
	await enter("field", Vector2i(9, 30))
	p = g.player
	p.invuln = 0.0
	check(g.raw_at(Vector2i(60, 3)) == ":", "the snow drift on the mountain pass clears after the Sunstone")
	check(walk_reach(Vector2i(9, 30)).has(Vector2i(60, 3)), "mountain pass to Frostpeak reachable on foot")
	var v5_lost := 0
	for lid in ["keep", "field", "crypt", "spire", "peaks", "temple"]:
		for row in LevelData.get_level(lid)["map"]:
			v5_lost += row.count("`")
	check(v5_lost == 30, "30 Lost Hues hidden across Canvasia (%d)" % v5_lost)
	# shield block + parry
	place(Vector2i(9, 30), Vector3.ZERO, Vector3(1, 0, 0))
	await frames(2)
	p.shielding = true
	p.shield_t = 0.1
	check(p.shield_check(p.global_position + Vector3(2, 0, 0)) == 2, "raising the shield just in time is a parry")
	p.shield_t = 1.0
	check(p.shield_check(p.global_position + Vector3(2, 0, 0)) == 1, "holding the shield blocks")
	check(p.shield_check(p.global_position + Vector3(-2, 0, 0)) == 0, "the shield doesn't cover your back")
	var hp_sh := p.hp
	p.hurt(2, p.global_position + Vector3(2, 0, 0))
	check(p.hp == hp_sh, "a blocked hit does no damage")
	p.shielding = false
	# horse
	check(g.horse != null, "Dapple waits in the field once Hollis gives her to you")
	g.call_horse()
	await secs(0.5)
	p.mount(g.horse)
	await frames(3)
	check(p.riding == g.horse, "mounted Dapple")
	p.touch_vec = Vector2(1, 0)
	var v5_x0 := p.global_position.x
	await secs(0.6)
	p.touch_vec = Vector2.ZERO
	check(p.global_position.x - v5_x0 > 3.0 and g.horse.global_position.distance_to(p.global_position) < 1.5, "riding moves fast and the horse carries you (%.1fm)" % (p.global_position.x - v5_x0))
	p.dismount()
	await frames(2)
	check(p.riding == null and p.st == Player.St.NORMAL, "got off the horse")
	# v5_lost hues + Brushwick rewards
	var v5_h0 := int(Session.data.get("hues", 0))
	g.collect("hue")
	check(int(Session.data.get("hues", 0)) == v5_h0 + 1, "picked up a Lost Hue")
	# archery
	Archery.start(g)
	await frames(3)
	var v5_arch: Archery = null
	for n in g.get_children():
		if n is Archery:
			v5_arch = n
	check(v5_arch != null and p.free_arrows, "Lyle's archery range started with free arrows")
	await secs(2.5)
	check(get_nodes_in_group_count("archery_target") > 0, "archery targets pop up")
	v5_arch.queue_free()
	p.free_arrows = false
	await Story.archery_result(g, 27)
	await settle()
	check(Session.flag("archery_gold"), "a top archery score wins the heart piece")

	# ------------------------------------------------------------ Frostpeak
	await enter("peaks", Vector2i(20, 36))
	p = g.player
	p.invuln = 1000.0
	check(g.theme == "snow" and g.has_node("Snow"), "Frostpeak is snowy")
	var v5_pr := walk_reach(Vector2i(20, 36))
	for spot in [[Vector2i(20, 7), "temple steps"], [Vector2i(28, 32), "Fjell's cabin"], [Vector2i(2, 2), "north-west summit"], [Vector2i(10, 33), "frozen lake"]]:
		check(v5_pr.has(spot[0]), "Frostpeak reachable: " + spot[1])
	check(not v5_pr.has(Vector2i(33, 20)), "the pond heart piece needs ice arrows")
	var v5_frost := g.get_children().filter(func(e): return e.is_in_group("enemy") and "frosty" in e and e.frosty)
	check(v5_frost.size() >= 8, "v5_frost enemies roam the mountain (%d)" % v5_frost.size())
	g.freeze_water(Vector2i(32, 19))
	check(g.is_floor(Vector2i(32, 19)), "an ice arrow freezes water into a walkable slab")
	Arrow.fire(g, g.cell_center(Vector2i(30, 21)) + Vector3(0, 0.8, 0), Vector3(14, 0, 0), false, "ice")
	await secs(0.4)
	check(g.raw_at(Vector2i(31, 21)) == "!" or g.raw_at(Vector2i(30, 21)) == "!", "a real ice arrow froze the pond edge")

	# ------------------------------------------------------------ Frostpeak Temple
	await enter("temple", Vector2i(17, 36))
	p = g.player
	p.invuln = 1000.0
	var v5_tr := walk_reach(Vector2i(17, 36))
	check(v5_tr.has(Vector2i(17, 24)) and v5_tr.has(Vector2i(31, 28)), "temple hall and east wing open from the start")
	check(not v5_tr.has(Vector2i(31, 12)) and not v5_tr.has(Vector2i(4, 24)) and not v5_tr.has(Vector2i(17, 12)), "mini-boss, west wing and north hall are locked")
	# block on ice glides all the way to the switch
	var v5_blk: Node = null
	for b in get_nodes_in_group_list("block"):
		if b.cell == Vector2i(31, 27):
			v5_blk = b
	check(v5_blk != null, "push block sits on the ice lane")
	v5_blk._try_slide(Vector2i(0, -1))
	await secs(3.0)
	check(v5_blk.cell == Vector2i(31, 19), "the block slid across the ice onto the switch (%s)" % str(v5_blk.cell))
	await secs(0.5)
	check(g.raw_at(Vector2i(31, 17)) != "=", "the switch opened the mini-boss bars")
	# Gelid
	var v5_gel: Gelid = null
	for n in g.get_children():
		if n is Gelid:
			v5_gel = n
	check(v5_gel != null, "Gelid guards the mini-boss room")
	v5_gel.wake()
	await frames(2)
	v5_gel.parried()
	check(v5_gel.st == Gelid.St.STUN, "a parry staggers Gelid")
	v5_gel.hp = 1
	v5_gel.take_hit(1, Vector3.FORWARD)
	await secs(1.0)
	await settle()
	check("fire_arrows" in Session.data["items"], "beating Gelid wins the fire arrows")
	# braziers open the west wing
	for n in get_nodes_in_group_list("brazier"):
		if n.switch_id == "braz_w":
			n.light()
	await secs(0.5)
	check(g.raw_at(Vector2i(8, 24)) != "=", "lighting both braziers opens the west wing")
	var v5_ib: IceBlock = null
	for n in get_nodes_in_group_list("iceblock"):
		v5_ib = n
		break
	var v5_ibc: Vector2i = g.cell_of(v5_ib.global_position)
	Arrow.fire(g, v5_ib.global_position + Vector3(-3, 0.8, 0), Vector3(14, 0, 0), false, "fire")
	await secs(0.6)
	check(not is_instance_valid(v5_ib) or v5_ib.is_queued_for_deletion() or g.is_floor(v5_ibc), "a fire arrow melts an ice block")
	# Rimewyrm
	await enter("temple", Vector2i(17, 7))
	p = g.player
	p.invuln = 1000.0
	var v5_rw: Rimewyrm = g.boss
	check(v5_rw != null and v5_rw.holes.size() == 4, "the Rimewyrm lurks under four ice holes")
	v5_rw.wake()
	v5_rw._go(Rimewyrm.St.CHARGE)
	v5_rw.take_hit(1, Vector3.FORWARD)
	check(v5_rw.hp == Rimewyrm.MAX_HP, "the sword can't hurt the Rimewyrm's armoured head")
	v5_rw.fire_hit(Vector3.FORWARD)
	check(v5_rw.st == Rimewyrm.St.STUN, "a fire arrow in its mouth brings the head down")
	v5_rw.take_hit(1, Vector3.FORWARD)
	check(v5_rw.hp == Rimewyrm.MAX_HP - 3, "a stunned Rimewyrm takes double sword damage")
	v5_rw._damage(v5_rw.hp)
	await secs(4.0)
	await settle()
	check(Session.flag("beat_temple"), "Rimewyrm defeated")
	g.collect("prism")
	await settle()
	check(Session.flag("prism_blade"), "the Prism Blade is yours")

	# ------------------------------------------------------------ v0.6: Act II
	# the twist plays on the next visit to the village after the ending
	Session.set_flag("act2", false)
	Session.set_flag("ending")
	Session.data["ally"] = ""
	await enter("field", Vector2i(9, 26))
	await wait_reload()
	check(Session.flag("act2") and Session.flag("brushwick_framed"), "Act II: the Curator frames Brushwick")
	check(Session.data.get("ally", "") == "mira", "Mira joins as a companion")
	check(g.raw_at(Vector2i(35, 45)) == ":", "the sandstorm gate to the Ashen Dunes is open")
	check(g.raw_at(Vector2i(26, 43)) == "[", "the lake bridge stays sealed until the gallery is found")
	var v6_bw: Npc = null
	for n in g.npcs:
		if n.npc_id == "brushwick":
			v6_bw = n
	check(v6_bw != null and v6_bw.frame != null, "Brushwick hangs in a gilded frame (and still runs his shop)")
	p = g.player
	p.invuln = 1000.0
	# combat feel: 3-hit combo with a lunging finisher
	place(Vector2i(20, 16), Vector3.ZERO, Vector3(1, 0, 0))
	for e in get_nodes_in_group_list("enemy"):
		if e.global_position.distance_to(p.global_position) < 16.0:
			e.queue_free()
	await frames(2)
	var v6_dummy := Brute.new()
	g.add_child(v6_dummy)
	v6_dummy.global_position = p.global_position + Vector3(1.6, 0, 0)
	v6_dummy.hp = 99
	p._start_attack(0)
	p._combo_q = true
	await secs(p.attack_time() + 0.05)
	check(p.st == Player.St.ATTACK and p.combo == 1, "a second press chains into combo hit 2")
	p._combo_q = true
	await secs(p.attack_time() + 0.05)
	check(p.st == Player.St.ATTACK and p.combo == 2, "a third press unleashes the finisher")
	await secs(0.5)
	check(v6_dummy.hp <= 99 - 4, "the combo landed three hits, finisher hits harder (hp %d)" % v6_dummy.hp)
	# telegraphs
	v6_dummy.cd = 0.0
	v6_dummy.global_position = p.global_position + Vector3(1.8, 0, 0)
	var v6_warned := false
	for i in 90:
		await physics_frame
		for c in v6_dummy.get_children():
			if c is Label3D and c.text == "!":
				v6_warned = true
		if v6_warned:
			break
	check(v6_warned, "enemies flash a \"!\" before they attack")
	v6_dummy.queue_free()
	# roll-slash
	place(Vector2i(20, 16), Vector3.ZERO, Vector3(1, 0, 0))
	await frames(2)
	p._start_roll(Vector3(1, 0, 0))
	await secs(0.12)
	Input.action_press("attack")
	await frames(2)
	Input.action_release("attack")
	check(p.st == Player.St.ATTACK and p.combo == 2 and p.lunge > 0.0, "attacking out of a roll does a lunging roll-slash")
	await secs(0.6)

	# ------------------------------------------------------------ Ashen Dunes
	await enter2("dunes", Vector2i(24, 2))
	p = g.player
	p.invuln = 1000.0
	check(g.theme == "sand" and g.ally != null and g.ally.ally_id == "mira", "the Ashen Dunes, with Mira at your side")
	var v6_dr := walk_reach(Vector2i(24, 2))
	check(v6_dr.has(Vector2i(3, 20)) and v6_dr.has(Vector2i(35, 14)) and v6_dr.has(Vector2i(16, 9)), "dunes: ruins door, lava bank and the oasis reachable")
	check(not v6_dr.has(Vector2i(44, 10)), "dunes: the forge bank is cut off by lava and bars")
	# Mira fights
	var v6_bl := Blob.new()
	g.add_child(v6_bl)
	v6_bl.global_position = g.cell_center(Vector2i(28, 6))
	place(Vector2i(24, 6))
	g.ally.global_position = g.cell_center(Vector2i(23, 7))
	var v6_shot := false
	for i in 240:
		await physics_frame
		for b in g.get_children():
			if b is Bolt and b.reflected:
				v6_shot = true
		if v6_shot:
			break
	check(v6_shot, "Mira flings paint bolts at enemies")
	if is_instance_valid(v6_bl):
		v6_bl.queue_free()
	# Kestrel, duel 1
	place(Vector2i(13, 20), Vector3.ZERO, Vector3(-1, 0, 0))
	var v6_k: Kestrel = null
	for n in g.get_children():
		if n is Kestrel:
			v6_k = n
	check(v6_k != null, "Kestrel waits outside the ruins")
	await secs(1.0)
	await settle()
	check(v6_k.st != Kestrel.St.IDLE, "Kestrel challenges Rook to a duel")
	v6_k.st = Kestrel.St.CIRCLE
	v6_k.facing = (p.global_position - v6_k.global_position).normalized()
	var v6_khp := v6_k.hp
	v6_k.take_hit(1, (v6_k.global_position - p.global_position).normalized())
	check(v6_k.hp == v6_khp, "Kestrel guards a frontal sword swing and counters")
	v6_k.parried()
	check(v6_k.st == Kestrel.St.STUN, "parrying Kestrel's lunge leaves her open")
	v6_k.hp = 1
	v6_k.take_hit(1, Vector3(1, 0, 0))
	await secs(0.5)
	await settle()
	check(Session.flag("kestrel1"), "Kestrel yields: duel one won")
	# the bandit camp ambush
	place(Vector2i(30, 22))
	await frames(2)
	var v6_amb: Ambush = g.ambushes[0]
	place(Vector2i(30, 28))
	await secs(0.8)
	check(v6_amb.active and v6_amb.wave == 0 and v6_amb.alive.size() == 3, "stepping into the camp springs an ambush (wave 1)")
	for w in 3:
		for e in v6_amb.alive:
			if is_instance_valid(e):
				e.queue_free()
		await secs(1.4)
	await secs(0.5)
	check(v6_amb.done and Session.marked("dunes", v6_amb.rect.position), "three waves beaten: ambush cleared")
	var v6_hp_pk := false
	for n in get_nodes_in_group_list("pickup"):
		if n.kind == "heart_piece":
			v6_hp_pk = true
	check(v6_hp_pk, "the ambush pays out a piece of heart")
	# the Paint Ring opens the forge gate from across the lava
	Session.give_item("ring")
	Session.data["cur_item"] = "ring"
	place(Vector2i(35, 14), Vector3.ZERO, Vector3(1, 0, 0))
	await frames(2)
	p.use_item()
	await secs(1.6)
	check(g.raw_at(Vector2i(39, 18)) != "=", "the Paint Ring hits the crystal over the lava: the forge gate opens")
	check(get_nodes_in_group_count("paint_ring") == 0, "the Paint Ring comes back")
	check(walk_reach(Vector2i(24, 2)).has(Vector2i(43, 5)), "the Cinder Forge can now be reached")

	# ------------------------------------------------------------ Sandscar Ruins
	await enter2("ruins", Vector2i(19, 40))
	p = g.player
	p.invuln = 1000.0
	var v6_rr := walk_reach(Vector2i(19, 40))
	check(v6_rr.has(Vector2i(36, 32)) and v6_rr.has(Vector2i(5, 3)) and v6_rr.has(Vector2i(11, 10)), "ruins: east wing, ring room and back corridor reachable")
	check(not v6_rr.has(Vector2i(19, 20)) and not v6_rr.has(Vector2i(19, 5)), "ruins: north hall and boss locked")
	# collapsing corridor
	place(Vector2i(5, 27), Vector3.ZERO, Vector3(0, 0, -1))
	await frames(2)
	place(Vector2i(5, 24))
	await secs(1.2)
	check(g.raw_at(Vector2i(5, 29)) == "p" and g.raw_at(Vector2i(2, 28)) == "p", "the corridor collapses behind you")
	place(Vector2i(5, 3))
	await secs(10.0)
	check(Session.marked("ruins", Vector2i(2, 23)), "the collapse runs its course")
	# crumbling tile
	place(Vector2i(33, 27))
	await secs(0.8)
	check(g.raw_at(Vector2i(33, 27)) == "p", "a cracked tile crumbles under Rook")
	await settle()
	# crystals across the chasm
	await enter2("ruins", Vector2i(19, 21))
	p = g.player
	p.invuln = 1000.0
	place(Vector2i(15, 19), Vector3.ZERO, Vector3(0, 0, -1))
	await frames(2)
	p.use_item()
	await secs(1.0)
	place(Vector2i(23, 19), Vector3.ZERO, Vector3(0, 0, -1))
	await frames(2)
	p.use_item()
	await secs(1.0)
	check(g.raw_at(Vector2i(19, 17)) != "=", "ring both crystals over the chasm to drop the bars")
	# Scarabrass
	await enter2("ruins", Vector2i(19, 9))
	p = g.player
	p.invuln = 1000.0
	var v6_sc: Scarabrass = g.boss
	check(v6_sc != null, "Scarabrass lurks in the ruins' heart")
	v6_sc.wake()
	await frames(2)
	var v6_shp := v6_sc.hp
	v6_sc.take_hit(2, Vector3(0, 0, -1))
	check(v6_sc.hp == v6_shp, "swords clang off Scarabrass's shell")
	v6_sc._go(Scarabrass.St.WINDUP)
	v6_sc.ring_hit(Vector3.FORWARD)
	check(v6_sc.st == Scarabrass.St.FLIPPED, "the Paint Ring flips Scarabrass as it rears up")
	v6_sc.take_hit(2, Vector3(0, 0, -1))
	check(v6_sc.hp == v6_shp - 2, "a flipped Scarabrass takes sword damage")
	v6_sc.hp = 1
	v6_sc.take_hit(1, Vector3(0, 0, -1))
	await secs(0.5)
	check(Session.flag("beat_ruins"), "Scarabrass defeated")
	g.collect("ochre")
	await wait_reload()
	check(Session.flag("ochre") and g.level_id == "dunes", "the OCHRE PIGMENT is yours")
	await secs(1.5)
	await settle()
	check(Session.flag("vaun_join") and Session.flag("ink_strike") and Session.data["ally"] == "vaun", "Vaun joins and teaches the Ink Strike")

	# ------------------------------------------------------------ Cinder Forge
	await enter2("forge", Vector2i(19, 42))
	p = g.player
	p.invuln = 1000.0
	var v6_fr := walk_reach(Vector2i(19, 42))
	check(v6_fr.has(Vector2i(3, 26)) and not v6_fr.has(Vector2i(19, 20)) and not v6_fr.has(Vector2i(33, 30)), "forge: hammer reachable over the lava, pegs block the rest")
	await g.give("hammer", false)
	Session.data["cur_item"] = "hammer"
	place(Vector2i(19, 26), Vector3.ZERO, Vector3(0, 0, -1))
	await frames(2)
	p.use_item()
	await secs(0.7)
	check(g.raw_at(Vector2i(19, 25)) != "|", "the Forge Hammer flattens a wooden peg")
	var v6_ib := Inkbug.new()
	g.add_child(v6_ib)
	v6_ib.global_position = g.cell_center(Vector2i(19, 28))
	await frames(2)
	place(Vector2i(19, 30), Vector3.ZERO, Vector3(0, 0, -1))
	var v6_ibhp := v6_ib.hp
	p.use_item()
	await secs(0.7)
	check(not is_instance_valid(v6_ib) or v6_ib.hp < v6_ibhp or v6_ib.get("flipped") == true or v6_ib.stunned > 0.0, "a hammer pound flips and stuns shelled inkbugs")
	# ink strike
	place(Vector2i(12, 31), Vector3.ZERO, Vector3(-1, 0, 0))
	await frames(2)
	p.try_merge(true)
	await frames(3)
	check(p.is_merged(), "merged into the forge wall")
	p.ink_strike()
	check(p.st == Player.St.ATTACK and p.combo == 2, "Ink Strike: burst out of the wall mid-slash")
	await secs(0.6)
	# Kestrel duel 2 opens the seal
	await enter2("forge", Vector2i(19, 18))
	p = g.player
	p.invuln = 1000.0
	await secs(0.6)
	await settle()
	var v6_k2: Kestrel = null
	for n in g.get_children():
		if n is Kestrel:
			v6_k2 = n
	check(v6_k2 != null and v6_k2.duel == 2 and v6_k2.max_hp == 11, "Kestrel's second duel: tougher")
	v6_k2.parried()
	v6_k2.hp = 1
	v6_k2.take_hit(1, Vector3.FORWARD)
	await secs(0.5)
	await settle()
	check(Session.flag("kestrel2") and g.raw_at(Vector2i(19, 11)) != "[", "duel two won: the seal breaks")
	# Anvilos
	await enter2("forge", Vector2i(30, 7))
	p = g.player
	p.invuln = 1000.0
	var v6_an: Anvilos = g.boss
	check(v6_an != null, "Anvilos guards the forge")
	v6_an.wake()
	var v6_ahp := v6_an.hp
	v6_an.take_hit(2, Vector3.FORWARD)
	check(v6_an.hp == v6_ahp, "blades bounce off the golem")
	v6_an._go(Anvilos.St.HOT)
	v6_an.hammer_hit(Vector3.FORWARD)
	check(v6_an.st == Anvilos.St.KNEEL, "hammering the white-hot foot brings Anvilos to its knees")
	v6_an.take_hit(2, Vector3.FORWARD)
	check(v6_an.hp == v6_ahp - 2, "strike the molten core")
	v6_an.hp = 1
	v6_an.take_hit(1, Vector3.FORWARD)
	await secs(0.5)
	check(Session.flag("beat_forge"), "Anvilos defeated")
	g.collect("crimson")
	await secs(1.0)
	await settle()
	check(Session.flag("crimson"), "the CRIMSON PIGMENT is yours")
	await secs(3.0)
	check(g.raw_at(Vector2i(30, 2)) == "-", "the forge erupts: lava floods in behind you")

	# ------------------------------------------------------------ Dash confesses
	await enter("field", Vector2i(35, 43))
	await wait_reload()
	check(Session.flag("dash_confessed") and Session.flag("gallery_open"), "Dash confesses he carried the Curator's letters")
	check(g.raw_at(Vector2i(26, 43)) != "[", "the lake bridge seal is broken")
	# bounties
	Story2.champion_defeated(g, "gary", Vector3.ZERO)
	var v6_c0 := int(Session.data["coins"])
	g.state = "talk"
	await Story2.moss(g)
	g.state = "play"
	check(int(Session.data["coins"]) == mini(999, v6_c0 + 30), "Marshal Moss pays the bounty on Big Gary")
	var v6_champ := false
	await enter2("dunes", Vector2i(24, 2))
	for n in g.get_children():
		if n is Foe and n.champion == "pinchy":
			v6_champ = true
	check(v6_champ, "Sir Pinchy glows gold in the dunes")

	# ------------------------------------------------------------ Sunken Gallery
	await enter2("gallery", Vector2i(19, 55))
	p = g.player
	p.invuln = 1000.0
	await settle()
	var v6_gr := walk_reach(Vector2i(19, 55))
	check(not v6_gr.has(Vector2i(19, 45)), "gallery: Kestrel's seal blocks the hall")
	var v6_k3: Kestrel = null
	for n in g.get_children():
		if n is Kestrel:
			v6_k3 = n
	v6_k3.wake()
	await settle()
	v6_k3.parried()
	v6_k3.hp = 1
	v6_k3.take_hit(1, Vector3.FORWARD)
	await secs(0.5)
	await settle()
	check(Session.flag("kestrel_ally") and Session.data["ally"] == "kestrel" and g.ally != null and g.ally.ally_id == "kestrel", "Kestrel unmasks and joins Rook")
	v6_gr = walk_reach(Vector2i(19, 55))
	check(v6_gr.has(Vector2i(19, 40)) and v6_gr.has(Vector2i(36, 34)) and v6_gr.has(Vector2i(4, 40)) and not v6_gr.has(Vector2i(19, 25)), "gallery: halls open, the Hall of Frames is locked")
	# the Hall of Frames rematch
	await enter2("gallery", Vector2i(19, 32))
	p = g.player
	p.invuln = 1000.0
	place(Vector2i(19, 29))
	await secs(1.5)
	await settle()
	await secs(0.8)
	var v6_fr2: Ambush = null
	for a in g.ambushes:
		if a.id == "frames":
			v6_fr2 = a
	var v6_echo := false
	for e in v6_fr2.alive:
		if e is Gelid and e.copy:
			v6_echo = true
	check(v6_fr2.active and v6_echo, "the Hall of Frames: an echo of Gelid steps out of a painting")
	for w in 3:
		for e in v6_fr2.alive:
			if is_instance_valid(e):
				e.queue_free()
		await secs(1.4)
	await secs(0.5)
	check(v6_fr2.done, "every echo beaten")
	# the Curator
	Session.data["boss_key"]["gallery"] = true
	await enter2("gallery", Vector2i(19, 11))
	p = g.player
	p.invuln = 1000.0
	var v6_cu: Curator = g.boss
	check(v6_cu != null, "the Curator waits in his gallery")
	v6_cu.wake()
	await frames(2)
	v6_cu.take_hit(2, Vector3.FORWARD)
	check(v6_cu.hp == Curator.MAX_HP, "the Curator can't be hurt while composed")
	v6_cu.arrow_hit(Vector3.FORWARD)
	check(v6_cu.st == Curator.St.STUN, "a reflected bolt staggers him")
	v6_cu.take_hit(6, Vector3.FORWARD)
	check(v6_cu.phase == 2, "phase two: the Hand")
	v6_cu._go(Curator.St.HAND)
	await secs(0.2)
	check(v6_cu.hand != null and is_instance_valid(v6_cu.hand), "his giant Hand appears")
	v6_cu.hand.st = 2
	v6_cu.hand.hammer_hit(Vector3.FORWARD)
	check(v6_cu.st == Curator.St.STUN, "hammering the pinned Hand staggers the Curator")
	v6_cu.take_hit(6, Vector3.FORWARD)
	check(v6_cu.phase == 3 and g.raw_at(Vector2i(9, 11)) == "p", "phase three: the gallery floor crumbles")
	v6_cu.stagger()
	v6_cu.take_hit(6, Vector3.FORWARD)
	await secs(0.5)
	await settle()
	check(Session.flag("curator_beaten"), "the Curator is defeated")
	await secs(3.0)
	check(g.raw_at(Vector2i(19, 4)) == "~", "the lake floods the gallery: escape!")
	await enter("field", Vector2i(26, 41))
	await settle()
	check(Session.flag("finale") and not Session.flag("brushwick_framed"), "the finale: Brushwick is free")

	# music generated
	await secs(1.0)
	check(Music._cached("field"), "procedural music track rendered")
	Session.erase(2)
	print("DONE passes=%d fails=%d" % [passes, fails])
	quit(1 if fails > 0 else 0)
