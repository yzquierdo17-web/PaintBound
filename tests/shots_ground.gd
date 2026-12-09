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
	for f in ["intro", "pip", "sunstone", "moonstone", "stolen", "act2", "dunes_intro", "ruins_intro", "forge_intro", "gallery_intro", "kestrel3", "peaks_intro", "temple_intro", "keep_intro"]:
		Session.set_flag(f)
	for lv in [["dunes", Vector2i(24, 8), "h1_dunes"], ["gallery", Vector2i(19, 40), "h2_gallery"], ["forge", Vector2i(19, 31), "h3_forge"]]:
		await level(lv[0], lv[1])
		clear_near(30.0)
		go(lv[1])
		await snap(lv[2], 30)
	quit()
