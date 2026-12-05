extends SceneTree
## Screenshots of Frostpeak and its temple: xvfb-run godot --script res://tests/shots_frost.gd

var g: Game


func _initialize() -> void:
	_run.call_deferred()


func snap(name: String, n := 45) -> void:
	for i in n:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png("/tmp/shots/%s.png" % name)


func go(c: Vector2i, face := Vector3(0, 0, 1)) -> void:
	g.player.global_position = g.cell_center(c)
	g.player.facing = face
	g.cam.global_position = g.player.global_position + Game.CAM_OFFSET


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
	for e in get_nodes_in_group("enemy").duplicate():
		if not (e is Gelid or e is Rimewyrm):
			e.queue_free()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	Session.load_settings()
	Session.new_game(2)
	for f in ["intro", "pip", "sunstone", "horse", "peaks_intro", "temple_intro"]:
		Session.set_flag(f)
	await level("peaks", Vector2i(20, 34))
	go(Vector2i(24, 32))
	await snap("f1_cabin", 60)
	go(Vector2i(12, 30))
	await snap("f2_lake", 60)
	go(Vector2i(20, 10), Vector3(0, 0, -1))
	await snap("f3_summit", 60)
	await level("temple", Vector2i(17, 30))
	go(Vector2i(17, 25), Vector3(0, 0, -1))
	await snap("f4_hall", 60)
	go(Vector2i(31, 12), Vector3(0, 0, -1))
	for n in g.get_children():
		if n is Gelid:
			n.wake()
	await snap("f5_gelid", 40)
	go(Vector2i(17, 6), Vector3(0, 0, -1))
	g.boss.wake()
	g.boss._go(Rimewyrm.St.BREATH)
	await snap("f6_rimewyrm", 30)
	await level("field", Vector2i(9, 30))
	go(Vector2i(10, 38))
	await snap("f7_plain", 40)
	g.player.shielding = true
	await snap("f8_shield", 30)
	g.player.shielding = false
	g.horse.global_position = g.player.global_position
	g.player.mount(g.horse)
	await snap("f9_horse", 40)
	quit()
