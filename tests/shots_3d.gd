extends SceneTree
## Quick renders of the 3D terrain: xvfb-run godot --script res://tests/shots_3d.gd

var g: Game


func _initialize() -> void:
	_run.call_deferred()


func snap(name: String, n := 50) -> void:
	for i in n:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png("/tmp/shots/%s.png" % name)


func go(c: Vector2i, face := Vector3(0, 0, 1)) -> void:
	g.player.global_position = g.cell_center(c)
	g.player.facing = face
	g.cam.global_position = g.player.global_position + Game.CAM_OFFSET


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	Session.load_settings()
	Session.new_game(2)
	for f in OS.get_cmdline_user_args():
		Session.set_flag(f)
	for f in ["intro", "pip"]:
		Session.set_flag(f)
	Session.data["play_time"] = 30.0
	Session.data["level"] = OS.get_environment("LEVEL") if OS.get_environment("LEVEL") != "" else "field"
	var spots: Array = str_to_var(OS.get_environment("SPOTS")) if OS.get_environment("SPOTS") != "" else [[10, 25], [10, 15], [33, 21]]
	Session.data["spawn"] = spots[0]
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	for i in 10:
		await process_frame
	g = Game.inst
	g.touch.visible = false
	g.dialogue.auto_advance = true
	for i in 60:
		await process_frame
	g.state = "play"
	var i := 0
	for sp in spots:
		go(Vector2i(sp[0], sp[1]), Vector3(0, 0, -1) if sp.size() > 2 else Vector3(0, 0, 1))
		await snap("d%d" % i, 50)
		i += 1
	Session.erase(2)
	quit()
