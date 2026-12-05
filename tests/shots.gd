extends SceneTree
## Renders screenshots of the new content: xvfb-run godot --script res://tests/shots.gd

var g: Game


func _initialize() -> void:
	_run.call_deferred()


func enter(level: String, spawn: Vector2i) -> void:
	if current_scene:
		current_scene.queue_free()
		await process_frame
	Session.data["level"] = level
	Session.data["spawn"] = [spawn.x, spawn.y]
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	for i in 5:
		await process_frame
	g = Game.inst


func snap(name: String, n := 40) -> void:
	for i in n:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png("/tmp/shots/%s.png" % name)


func cam_to(c: Vector2i, off := Vector3.ZERO) -> void:
	g.player.global_position = g.cell_center(c) + off
	g.cam.global_position = g.player.global_position + Game.CAM_OFFSET


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	Session.load_settings()
	Session.erase(2)
	# title
	Session.slot = -1
	await enter("field", Vector2i(9, 30))
	await snap("n0_title", 60)
	# village
	Session.new_game(2)
	for f in ["intro", "pip"]:
		Session.set_flag(f)
	Session.give_item("bow")
	Session.give_item("bombs")
	Session.give_item("grapple")
	Session.data["arrows"] = 25
	Session.data["bombs"] = 6
	Session.data["coins"] = 137
	Session.data["play_time"] = 40.0
	await enter("field", Vector2i(10, 26))
	g.player.facing = Vector3(0, 0, 1)
	cam_to(Vector2i(10, 25))
	await snap("n1_village", 60)
	# dialogue with Mira
	g.state = "talk"
	g.dialogue.say([["mira", "Oh. It's you, Rook. The apprentice who walks into walls."]])
	await snap("n2_dialogue", 90)
	g.dialogue.panel.visible = false
	# shop
	g.dialogue.choose("brushwick", "You have 137 paint drops. What'll it be?", ["5 Ink Bombs  (15)", "10 Paint Arrows  (10)", "Paint Flask: bigger paint meter  (60)", "Piece of Heart  (80)", "Just looking, thanks"])
	await snap("n3_shop", 90)
	g.dialogue.auto_choices = [0]
	g.dialogue._advance = true
	g.dialogue.panel.visible = false
	g.state = "play"
	# river and island at dusk
	Session.data["play_time"] = 150.0
	cam_to(Vector2i(27, 25))
	await snap("n4_river_dusk", 50)
	# item get pose
	Session.data["play_time"] = 40.0
	cam_to(Vector2i(14, 17))
	g.player.facing = Vector3(0, 0, 1)
	g.player.hold_up("bow")
	await snap("n5_item_get", 40)
	g.player.hold_up("")
	# crypt
	await enter("crypt", Vector2i(18, 28))
	g.dialogue.auto_advance = true
	for i in 120:
		await process_frame
	g.state = "play"
	var kn := Knight.new()
	g.add_child(kn)
	kn.global_position = g.cell_center(Vector2i(16, 29))
	var gh := Ghost.new()
	g.add_child(gh)
	gh.global_position = g.cell_center(Vector2i(20, 27))
	g.player.invuln = 100
	cam_to(Vector2i(18, 29))
	await snap("n6_crypt", 30)
	# wraith
	cam_to(Vector2i(18, 5))
	g.boss.wake()
	for i in 200:
		await process_frame
		if g.boss._out():
			break
	await snap("n7_wraith", 12)
	# pause map
	g.menu.open_pause()
	g.menu.open_map()
	await snap("n8_map", 20)
	Session.erase(2)
	quit()
