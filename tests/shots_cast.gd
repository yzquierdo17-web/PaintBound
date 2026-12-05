extends SceneTree
## Lineup renders of enemies and characters: xvfb-run godot --script res://tests/shots_cast.gd

var g: Game


func _initialize() -> void:
	_run.call_deferred()


func snap(name: String, n := 40) -> void:
	for i in n:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png("/tmp/shots/%s.png" % name)


func enter(level: String, spawn: Vector2i) -> void:
	if current_scene:
		current_scene.queue_free()
		await process_frame
	Session.data["level"] = level
	Session.data["spawn"] = [spawn.x, spawn.y]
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


func lineup(nodes: Array, at: Vector3, spacing: float) -> void:
	for i in nodes.size():
		var n: Node3D = nodes[i]
		g.add_child(n)
		n.global_position = at + Vector3((i - (nodes.size() - 1) / 2.0) * spacing, 0, 0)
		n.set_process(false)
		n.set_physics_process(false)
		n.rotation.y = 0.0


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	Session.load_settings()
	Session.new_game(2)
	for f in ["intro", "pip", "keep_intro", "spire_intro", "vaun_talk"]:
		Session.set_flag(f)
	Session.data["play_time"] = 30.0
	await enter("keep", Vector2i(16, 20))
	for e in get_nodes_in_group("enemy"):
		e.queue_free()
	g.player.visible = false
	if g.pip:
		g.pip.visible = false
	var center := g.cell_center(Vector2i(16, 17))
	var row1 := [Brute.new(), Wolf.new(), Inkbug.new(), Mimic.new(), Knight.new()]
	row1[4].elite = true
	lineup(row1, center + Vector3(0, 0, -1.5), 2.4)
	for n in row1:
		if n.has_method("foe_tick"):
			n.model.rotation.y = 0.0
	row1[3].rig["teeth"].visible = true
	row1[3].rig["lid"].rotation.x = -0.8
	for e in row1[3].rig["eyes"]:
		e.visible = true
	var mg := Mage.new()
	var sp := Spiker.new()
	var dg := Dangler.new()
	var st := Spitter.new()
	lineup([mg, sp, dg, st], center + Vector3(0, 0, 2.2), 2.6)
	mg.rig["root"].scale = Vector3.ONE
	mg.visible = true
	dg.visible = true
	dg.rig["root"].position.y = 1.2
	st.visible = true
	st.rig["root"].position.y = 0.0
	g.cam.global_position = center + Vector3(0, 6.5, 9.5)
	g.cam.rotation = Vector3(-0.6, 0, 0)
	g.set_process(false)
	await snap("c1_monsters", 30)
	# villagers
	for e in g.get_children():
		if e is Brute or e is Wolf or e is Inkbug or e is Mimic or e is Knight or e is Mage or e is Spiker or e is Dangler or e is Spitter:
			e.queue_free()
	var cast := []
	for id in ["juniper", "reel", "kiki", "dash", "hollis", "folk_1", "vaun"]:
		var n := Npc.new()
		n.npc_id = id
		cast.append(n)
	lineup(cast, center + Vector3(0, 0, 0.5), 1.7)
	for n in cast:
		n.bubble.visible = false
	g.cam.global_position = center + Vector3(0, 3.2, 7.0)
	g.cam.rotation = Vector3(-0.35, 0, 0)
	await snap("c2_cast", 30)
	g.set_process(true)
	# the spire and the boss
	await enter("spire", Vector2i(14, 25))
	g.player.global_position = g.cell_center(Vector2i(14, 25))
	g.cam.global_position = g.player.global_position + Game.CAM_OFFSET
	await snap("c3_spire_blocks", 40)
	Session.data["spawn"] = [10, 13]
	await enter("spire_top", Vector2i(10, 13))
	g.player.invuln = 999
	for i in 60:
		await process_frame
	g.boss.easel_hit(g.boss.real_easel)
	for i in 6:
		g.boss.take_hit(1, Vector3.FORWARD)
	for i in 150:
		await process_frame
	g.player.global_position = g.cell_center(Vector2i(10, 12))
	g.cam.global_position = g.player.global_position + Game.CAM_OFFSET
	await snap("c4_colossus", 30)
	Session.erase(2)
	quit()
