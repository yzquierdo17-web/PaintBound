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
			if g.is_floor(n) or ch == "u":
				seen[n] = true
				q.append(n)
	return seen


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
	check(g.level_id == "field" and g.player != null and g.npcs.size() == 5, "overworld loads with 5 villagers")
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
	g.player.energy = 100
	g.player.use_item()
	await secs(1.0)
	check(g.player.st == Player.St.MERGED and g.player.m_n == Vector2i(1, 0), "grapple into a cliff wall auto-merges")
	g.player._unmerge(true)
	await frames(5)
	# --- bigger overworld: everything important is reachable on foot from the village
	var reach := walk_reach(Vector2i(9, 30))
	for spot in [[Vector2i(10, 3), "Hollow Keep entrance"], [Vector2i(40, 6), "crypt approach"], [Vector2i(52, 34), "Hollis Farm"], [Vector2i(55, 5), "Paint Spring"], [Vector2i(26, 42), "end of the lake pier"], [Vector2i(48, 23), "rock ring in the pines"], [Vector2i(54, 38), "inside the pasture"], [Vector2i(42, 26), "chasm ledge viewpoint"]]:
		check(reach.has(spot[0]), "reachable on foot: " + spot[1])
	check(not reach.has(Vector2i(44, 32)), "chasm ledge chest still needs the wall-merge")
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
	check(g.env.adjustment_saturation > 0.9, "colours partly restored")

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
	await secs(1.0)
	await settle()
	check(Session.flag("moonstone") and Session.flag("ending"), "ending played after the Moonstone")
	# music generated
	await secs(1.0)
	check(Music._cached("field"), "procedural music track rendered")
	Session.erase(2)
	print("DONE passes=%d fails=%d" % [passes, fails])
	quit(1 if fails > 0 else 0)
