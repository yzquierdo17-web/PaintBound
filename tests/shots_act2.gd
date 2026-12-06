extends SceneTree
## Screenshots of Act II: xvfb-run godot --script res://tests/shots_act2.gd

var g: Game


func _initialize() -> void:
	_run.call_deferred()


func snap(name: String, n := 45) -> void:
	for i in n:
		await process_frame
		if g and g.player:
			g.player.invuln = 0.0001
	root.get_viewport().get_texture().get_image().save_png("/tmp/shots/%s.png" % name)


func go(c: Vector2i, face := Vector3(0, 0, -1)) -> void:
	g.player.global_position = g.cell_center(c)
	g.player.facing = face
	g.cam.global_position = g.player.global_position + Game.CAM_OFFSET
	if g.ally:
		g.ally.global_position = g.player.global_position + Vector3(1.5, 0, 1.0)


func level(id: String, c: Vector2i) -> void:
	if current_scene:
		current_scene.queue_free()
		await process_frame
	Session.data["level"] = id
	Session.data["spawn"] = [c.x, c.y]
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	for i in 10:
		await process_frame
	g = Game.inst
	g.touch.visible = false
	g.dialogue.auto_advance = true
	for i in 90:
		await process_frame
	g.state = "play"
	g.player.invuln = 1000.0
	g.player.model.visible = true


func clear_near(r: float) -> void:
	for e in get_nodes_in_group("enemy"):
		if e.global_position.distance_to(g.player.global_position) < r and not (e is Kestrel or e is Scarabrass or e is Anvilos or e is Curator):
			e.queue_free()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	Session.load_settings()
	Session.new_game(2)
	for f in ["intro", "pip", "sunstone", "moonstone", "stolen", "vaun_beaten", "ending", "act2", "dunes_intro", "ruins_intro", "forge_intro", "gallery_intro", "brushwick_framed", "horse"]:
		Session.set_flag(f)
	Session.give_item("ring")
	Session.give_item("hammer")
	Session.data["ally"] = "mira"
	# dunes: oasis, Mira, Kestrel
	await level("dunes", Vector2i(14, 20))
	go(Vector2i(13, 20), Vector3(-1, 0, 0))
	await snap("a1_kestrel", 50)
	await level("dunes", Vector2i(20, 13))
	go(Vector2i(20, 13))
	clear_near(10.0)
	await snap("a2_oasis", 60)
	# ruins: ambush, then Scarabrass flipped
	await level("ruins", Vector2i(19, 34))
	go(Vector2i(19, 29))
	await snap("a3_ambush", 60)
	await level("ruins", Vector2i(19, 9))
	g.boss.wake()
	g.boss._go(Scarabrass.St.WINDUP)
	go(Vector2i(19, 8))
	await snap("a4_scarab", 30)
	# forge
	Session.data["ally"] = "vaun"
	await level("forge", Vector2i(8, 30))
	go(Vector2i(7, 30), Vector3(-1, 0, 0))
	await snap("a5_forge", 50)
	await level("forge", Vector2i(31, 9))
	g.boss.wake()
	go(Vector2i(31, 10))
	g.boss._go(Anvilos.St.RAISE)
	await snap("a6_anvilos", 50)
	# gallery
	Session.data["ally"] = "kestrel"
	Session.set_flag("kestrel3")
	await level("gallery", Vector2i(19, 44))
	go(Vector2i(19, 41))
	await snap("a7_hall", 60)
	await level("gallery", Vector2i(19, 9))
	g.boss.wake()
	go(Vector2i(19, 9))
	await snap("a8_curator", 60)
	# village: Brushwick in his frame, combo finisher
	Session.data["ally"] = ""
	await level("field", Vector2i(9, 26))
	go(Vector2i(9, 24), Vector3(0, 0, -1))
	g.player._start_attack(2)
	await snap("a9_village", 8)
	quit()
