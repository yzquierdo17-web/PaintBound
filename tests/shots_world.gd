extends SceneTree
## Screenshots of the overworld: xvfb-run godot --script res://tests/shots_world.gd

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


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	Session.load_settings()
	Session.settings["touch_size"] = 1.0
	Session.new_game(2)
	for f in ["intro", "pip", "sunstone"]:
		Session.set_flag(f)
	Session.data["play_time"] = 30.0
	Session.data["level"] = "field"
	Session.data["spawn"] = [52, 37]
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
	go(Vector2i(54, 37))
	await snap("w1_farm", 60)
	go(Vector2i(26, 38))
	await snap("w2_lake", 60)
	go(Vector2i(55, 8), Vector3(0, 0, -1))
	await snap("w3_spring", 60)
	go(Vector2i(17, 30))
	await snap("w4_village_canal", 60)
	Session.data["play_time"] = 230.0
	go(Vector2i(14, 34))
	await snap("w5_night_flowers", 90)
	Session.erase(2)
	quit()
