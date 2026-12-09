extends SceneTree
## Screenshots of the new trees, grass and characters.

var g: Game


func _initialize() -> void:
	_run.call_deferred()


func snap(name: String, n := 45) -> void:
	for i in n:
		await process_frame
		if g and g.player:
			g.player.invuln = 0.0
	root.get_viewport().get_texture().get_image().save_png("/tmp/shots/%s.png" % name)


func go(c: Vector2i, face := Vector3(0, 0, 1)) -> void:
	g.player.global_position = g.cell_center(c)
	g.player.facing = face
	g.cam.global_position = g.player.global_position + Game.CAM_OFFSET


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	Session.load_settings()
	Session.new_game(2)
	for f in ["intro", "pip"]:
		Session.set_flag(f)
	Session.data["level"] = "field"
	Session.data["spawn"] = [20, 16]
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	for i in 60:
		await process_frame
	g = Game.inst
	g.touch.visible = false
	g.state = "play"
	for e in root.get_tree().get_nodes_in_group("enemy"):
		e.queue_free()
	go(Vector2i(14, 22))
	await snap("v1_meadow", 40)
	go(Vector2i(22, 4))
	await snap("v2_edge", 40)
	go(Vector2i(11, 27), Vector3(0, 0, 1))
	await snap("v3_village", 40)
	# close-up portrait of the cast
	var cam := g.cam
	cam.set_script(null)
	var row := ["mira", "kestrel", "vaun", "brushwick", "juniper"]
	var base := g.cell_center(Vector2i(46, 14))
	g.player.global_position = base
	g.player.facing = Vector3(0, 0, 1)
	for i in row.size():
		var n := Npc.new()
		n.npc_id = row[i]
		g.add_child(n)
		n.global_position = base + Vector3((i - 2) * 1.5 + (0.75 if i >= 2 else -0.75), 0, 0.8)
		n.set_process(false)
	g.set_process(false)
	cam.global_position = base + Vector3(0, 2.4, 5.2)
	cam.look_at(base + Vector3(0, 1.1, 0))
	await snap("v4_cast", 30)
	quit()
