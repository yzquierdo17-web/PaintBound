class_name Menus
extends CanvasLayer
## Title screen (3 save files), pause menu (map, items, settings, save & quit),
## game over and credits. Works with controller (stick/D-pad, A, B), keys and touch.

var root: Control
var dim: ColorRect
var title: Label
var subtitle: Label
var list_box: VBoxContainer
var info: Label
var map_view: MapView
var entries: Array = []     # {"label": Label, "text": Callable, "select": Callable, "left": Callable, "right": Callable}
var sel := 0
var back_fn: Callable
var active := false
var _cool := 0.0
var _tap := Vector2(-1, -1)
var _erase_mode := false
var _credits := false


class MapView extends Control:
	func _process(_d: float) -> void:
		if visible:
			queue_redraw()

	func _draw() -> void:
		var g := Game.inst
		if g == null:
			return
		var full := Session.flag("map:" + g.level_id)
		var compass := Session.flag("compass:" + g.level_id)
		var cs: float = min((size.x - 20) / g.w, (size.y - 20) / g.h)
		var off := (size - Vector2(g.w, g.h) * cs) / 2.0
		draw_rect(Rect2(off - Vector2(8, 8), Vector2(g.w, g.h) * cs + Vector2(16, 16)), Color(0.93, 0.86, 0.7))
		for z in g.h:
			for x in g.w:
				var c := Vector2i(x, z)
				var seen := g.is_explored(c)
				if not (full or seen):
					continue
				var col := Menus.cell_color(g.raw_at(c))
				if col.a <= 0.0:
					continue
				if not seen:
					col = col.lerp(Color(0.6, 0.55, 0.5), 0.5)
				draw_rect(Rect2(off + Vector2(x, z) * cs, Vector2(cs, cs)), col)
		if compass:
			for c in g.chests:
				if not g.chests[c].opened:
					_icon(off + (Vector2(c) + Vector2(0.5, 0.5)) * cs, Color(1.0, 0.8, 0.2), cs)
			if g.boss and is_instance_valid(g.boss):
				var bc := g.cell_of(g.boss.global_position)
				draw_circle(off + (Vector2(bc) + Vector2(0.5, 0.5)) * cs, cs * 0.9, Color(0.9, 0.2, 0.25))
		var pc := g.cell_of(g.player.global_position)
		var pp := off + (Vector2(pc) + Vector2(0.5, 0.5)) * cs
		draw_circle(pp, cs * 0.8, Color(0.2, 0.5, 1.0))
		draw_arc(pp, cs * 0.8, 0, TAU, 16, Color.WHITE, 2.0)

	func _icon(p: Vector2, col: Color, cs: float) -> void:
		draw_rect(Rect2(p - Vector2(cs, cs) * 0.45, Vector2(cs, cs) * 0.9), col)


static func cell_color(ch: String) -> Color:
	match ch:
		"#", "x", "t":
			return Color(0.32, 0.28, 0.4)
		"H":
			return Color(0.75, 0.4, 0.35)
		"T":
			return Color(0.2, 0.5, 0.25)
		"p":
			return Color(0.05, 0.04, 0.08)
		"~", "w":
			return Color(0.3, 0.55, 0.95)
		":", "_":
			return Color(0.8, 0.68, 0.45)
		",", "\"":
			return Color(0.45, 0.72, 0.38)
		"L", "B", "=":
			return Color(0.85, 0.55, 0.2)
		"C":
			return Color(0.8, 0.6, 0.3)
		"&", "R", "D", "J", "A", "E", "F", "I", "P":
			return Color(0.6, 0.5, 0.4)
		"Z":
			return Color(0.5, 0.5, 0.55)
		"+":
			return Color(0.75, 0.5, 1.0)
		"!":
			return Color(0.7, 0.88, 1.0)
		"{", "}", ")":
			return Color(0.6, 0.8, 0.95)
		"X", "c":
			return Color(0.5, 0.5, 0.55)
		"O", "l", "Q":
			return Color(0.7, 0.55, 0.4)
		".":
			return Color(0.72, 0.68, 0.62)
	return Color(0, 0, 0, 0)


func _ready() -> void:
	layer = 7
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	dim = ColorRect.new()
	dim.color = Color(0.04, 0.02, 0.08, 0.78)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(dim)
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)
	root.add_child(vb)
	title = _label(78, Color(0.88, 0.72, 1.0), 14)
	vb.add_child(title)
	subtitle = _label(24, Color(1.0, 0.9, 0.7))
	vb.add_child(subtitle)
	map_view = MapView.new()
	map_view.custom_minimum_size = Vector2(900, 430)
	map_view.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(map_view)
	list_box = VBoxContainer.new()
	list_box.alignment = BoxContainer.ALIGNMENT_CENTER
	list_box.add_theme_constant_override("separation", 6)
	vb.add_child(list_box)
	info = _label(19, Color(0.8, 0.78, 0.9))
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size = Vector2(900, 0)
	info.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(info)
	_close()


func _label(size: int, col: Color, outline := 6) -> Label:
	var l := Label.new()
	var ls := LabelSettings.new()
	ls.font_size = size
	ls.font_color = col
	ls.outline_size = outline
	ls.outline_color = Color(0.04, 0.02, 0.08)
	l.label_settings = ls
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _close() -> void:
	active = false
	root.visible = false
	entries.clear()


func _screen(t: String, sub: String, show_map := false, dim_alpha := 0.78) -> void:
	active = true
	root.visible = true
	dim.color.a = dim_alpha
	title.text = t
	title.visible = t != ""
	subtitle.text = sub
	subtitle.visible = sub != ""
	map_view.visible = show_map
	info.text = ""
	for c in list_box.get_children():
		c.queue_free()
	entries.clear()
	sel = 0
	back_fn = Callable()
	_cool = 0.3


func _add(text: Variant, on_select: Callable, on_left := Callable(), on_right := Callable()) -> void:
	var l := _label(28, Color.WHITE)
	list_box.add_child(l)
	var tf: Callable = text if text is Callable else func(): return text
	entries.append({"label": l, "text": tf, "select": on_select, "left": on_left, "right": on_right})
	_refresh()


func _refresh() -> void:
	for i in entries.size():
		var e: Dictionary = entries[i]
		var l: Label = e["label"]
		var t: String = e["text"].call()
		l.text = ("▶  " + t + "  ◀") if i == sel else t
		l.label_settings.font_color = Color(1.0, 0.85, 0.4) if i == sel else Color(0.92, 0.9, 1.0)


func _process(delta: float) -> void:
	if not active:
		return
	_cool -= delta
	if _credits:
		return
	var v := Input.get_axis("move_up", "move_down")
	var hz := Input.get_axis("move_left", "move_right")
	if _cool <= 0.0 and entries.size() > 0:
		if abs(v) > 0.5:
			sel = (sel + (1 if v > 0 else -1) + entries.size()) % entries.size()
			_cool = 0.2
			_beep()
			_refresh()
		elif abs(hz) > 0.5:
			var e: Dictionary = entries[sel]
			var fn: Callable = e["right"] if hz > 0 else e["left"]
			if fn.is_valid():
				fn.call()
				_cool = 0.2
				_beep()
				_refresh()
	if abs(v) < 0.2 and abs(hz) < 0.2:
		_cool = min(_cool, 0.0)
	if _tap.x >= 0.0:
		for i in entries.size():
			if entries[i]["label"].get_global_rect().grow(8).has_point(_tap):
				sel = i
				_refresh()
				_activate()
		_tap = Vector2(-1, -1)
		return
	if Input.is_action_just_pressed("attack") and entries.size() > 0 and _cool < 0.25:
		_activate()
	elif (Input.is_action_just_pressed("merge") or Input.is_action_just_pressed("pause")) and back_fn.is_valid() and _cool < 0.25:
		back_fn.call()


func _activate() -> void:
	var e: Dictionary = entries[sel]
	var fn: Callable = e["select"]
	if fn.is_valid():
		Game.inst.sfx.play("select", 0.0, -6.0)
		fn.call()
	elif e["right"].is_valid():
		e["right"].call()
		_refresh()


func _beep() -> void:
	Game.inst.sfx.play("blip", 0.0, -12.0)


func _input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventScreenTouch and event.pressed:
		_tap = event.position
		if _credits:
			_skip = true


# ------------------------------------------------------------------ title
func open_title() -> void:
	_erase_mode = false
	_screen("PAINTBOUND", "A Canvasia adventure", false, 0.35)
	for s in Session.SLOTS:
		var slot := s
		_add(func(): return _slot_text(slot), func(): _pick_slot(slot))
	_add(func(): return "Erase a file: " + ("ON (pick a file)" if _erase_mode else "off"), func(): _erase_mode = not _erase_mode; _refresh())
	_add("Settings", func(): open_settings(open_title))
	info.text = "A: select    Stick / D-pad: move"


func _slot_text(s: int) -> String:
	var d := Session.slot_summary(s)
	if d.is_empty():
		return "File %d  -  New Game" % (s + 1)
	var t := int(d.get("play_time", 0.0))
	var hearts := int(d.get("max_hp", 8)) / 2
	var stones := ("  ☀" if d.get("flags", {}).get("sunstone", false) else "") + ("  ☾" if d.get("flags", {}).get("moonstone", false) else "")
	return "File %d  -  %s  -  %d♥  -  %d:%02d%s" % [s + 1, d.get("location", "?"), hearts, t / 3600, (t / 60) % 60, stones]


func _pick_slot(s: int) -> void:
	if _erase_mode:
		Session.erase(s)
		_erase_mode = false
		Game.inst.sfx.play("break", 0.0)
		_refresh()
		return
	if not Session.load_slot(s):
		Session.new_game(s)
	_close()
	Game.inst.music.stop()
	await Game.inst.hud.fade_out()
	Game.inst.get_tree().reload_current_scene()


# ------------------------------------------------------------------ pause
func open_pause() -> void:
	var g := Game.inst
	g.state = "paused"
	g.sfx.play("select", 0.0)
	_screen("PAUSED", "%s   -   %d:%02d" % [g.L["name"], int(Session.data["play_time"]) / 3600, (int(Session.data["play_time"]) / 60) % 60])
	_add("Resume", _resume)
	_add("Map", open_map)
	_add("Items", open_items)
	_add("Settings", func(): open_settings(open_pause))
	_add("Save & quit to title", _save_quit)
	back_fn = _resume


func _resume() -> void:
	_close()
	Game.inst.state = "play"


func open_map() -> void:
	var g := Game.inst
	var has_map := Session.flag("map:" + g.level_id)
	_screen("", g.L["name"], true)
	var notes := []
	if not g.L["outdoor"]:
		notes.append("Map: " + ("yes" if has_map else "not found"))
		notes.append("Compass: " + ("yes" if Session.flag("compass:" + g.level_id) else "not found"))
		notes.append("Small keys: %d" % Session.keys_for(g.level_id))
	info.text = "   ".join(notes) + ("\n" if notes.size() > 0 else "") + "Blue: you.  Gold: chests (with compass).  Red: boss (with compass)."
	_add("Back", open_pause)
	back_fn = open_pause


func open_items() -> void:
	_screen("ITEMS", "")
	var d := Session.data
	var lines := []
	lines.append("Paint Bow: " + ("%d arrows" % int(d["arrows"]) if Session.has_item("bow") else "???"))
	lines.append("Ink Bombs: " + ("%d bombs" % int(d["bombs"]) if Session.has_item("bombs") else "???"))
	lines.append("Grapple Brush: " + ("yes" if Session.has_item("grapple") else "???"))
	lines.append("Paint Flask: " + ("yes" if Session.flag("bought_flask") else "???"))
	lines.append("Pieces of Heart: %d / 4" % (int(d["heart_pieces"]) % 4))
	lines.append("Paint drops: %d" % int(d["coins"]))
	lines.append("Sunstone: " + ("☀ recovered" if Session.flag("sunstone") else "-") + "     Moonstone: " + ("☾ recovered" if Session.flag("moonstone") else "-"))
	info.text = "\n".join(lines)
	info.label_settings.font_size = 24
	var cur := func(): return "Equipped (X): " + (str(d["cur_item"]).capitalize() if d["cur_item"] != "" else "nothing")
	_add(cur, func(): Game.inst.player.cycle_item(); _refresh(), func(): Game.inst.player.cycle_item(), func(): Game.inst.player.cycle_item())
	_add("Back", func(): info.label_settings.font_size = 19; open_pause())
	back_fn = func(): info.label_settings.font_size = 19; open_pause()


func _save_quit() -> void:
	var g := Game.inst
	g.sync_player()
	Session.save()
	Session.slot = -1
	_close()
	g.state = "cutscene"
	await g.hud.fade_out()
	g.get_tree().reload_current_scene()


# ------------------------------------------------------------------ settings
func open_settings(back: Callable) -> void:
	_screen("SETTINGS", "Left / right to change")
	var st := Session.settings
	var g := Game.inst
	var pct := func(k): return "%d%%" % int(round(float(st[k]) * 100.0))
	var adj := func(k, dv):
		st[k] = clamp(snappedf(float(st[k]) + dv, 0.1), 0.0, 1.0)
		g.apply_settings()
	_add(func(): return "Music volume: " + pct.call("music"), Callable(), func(): adj.call("music", -0.1), func(): adj.call("music", 0.1))
	_add(func(): return "Sound effects: " + pct.call("sfx"), Callable(), func(): adj.call("sfx", -0.1), func(): adj.call("sfx", 0.1))
	var tog := func(k):
		st[k] = not st[k]
		g.apply_settings()
	_add(func(): return "Vibration: " + ("on" if st["vibration"] else "off"), func(): tog.call("vibration"); _refresh(), func(): tog.call("vibration"), func(): tog.call("vibration"))
	var sizes := [0.8, 1.0, 1.2, 1.4]
	var size_step := func(dir):
		var i := sizes.find(snappedf(float(st["touch_size"]), 0.1))
		st["touch_size"] = sizes[clamp(i + dir, 0, sizes.size() - 1)]
		g.apply_settings()
	_add(func(): return "Touch buttons: " + {0.8: "small", 1.0: "medium", 1.2: "large", 1.4: "huge"}.get(snappedf(float(st["touch_size"]), 0.1), "medium"), Callable(), func(): size_step.call(-1), func(): size_step.call(1))
	_add(func(): return "Controller layout: " + ("B = sword, A = merge" if st["swap_ab"] else "A = sword, B = merge"), func(): tog.call("swap_ab"); _refresh(), func(): tog.call("swap_ab"), func(): tog.call("swap_ab"))
	var qual := func():
		st["quality"] = "low" if st["quality"] == "high" else "high"
		g.apply_settings()
	_add(func(): return "Graphics: " + ("high (shadows, glow)" if st["quality"] == "high" else "low (faster)"), func(): qual.call(); _refresh(), qual, qual)
	var camf := func():
		st["camera"] = "classic" if st.get("camera", "3d") == "3d" else "3d"
		g.apply_settings()
	_add(func(): return "Camera: " + ("close 3D" if st.get("camera", "3d") == "3d" else "classic top-down"), func(): camf.call(); _refresh(), camf, camf)
	_add(func(): return "Show FPS: " + ("on" if st["show_fps"] else "off"), func(): tog.call("show_fps"); _refresh(), func(): tog.call("show_fps"), func(): tog.call("show_fps"))
	var done := func():
		Session.save_settings()
		back.call()
	_add("Back", done)
	back_fn = done


# ------------------------------------------------------------------ game over / credits
func open_game_over() -> void:
	_screen("YOU FELL", "The colours dim... but Pip won't give up on you.")
	_add("Continue", func(): _close(); Game.inst.continue_after_death())
	_add("Quit to title", func(): Session.slot = -1; _close(); Game.inst.continue_after_death())


var _skip := false


func show_credits() -> void:
	_screen("", "", false, 0.85)
	_credits = true
	_skip = false
	var lines := [
		"PAINTBOUND", "", "Canvasia is unfinished, and free." if Session.flag("finale") else "Canvasia is repainted.", "",
		"Rook  -  apprentice painter", "Pip  -  paint sprite, unfinished", "Mira  -  rival painter", "Grandmaster Brushwick", "Gran Sable  &  Tibbs",
		"Vaun  -  apprentice again" if Session.flag("finale") else "", "Kestrel  -  bounty painter of Rookery" if Session.flag("finale") else "", "Dash  -  Canvasia Post" if Session.flag("finale") else "", "",
		"Thanks for playing!", "",
		"Time: %d:%02d     Pieces of Heart: %d     Hearts: %d" % [int(Session.data["play_time"]) / 3600, (int(Session.data["play_time"]) / 60) % 60, int(Session.data["heart_pieces"]), int(Session.data["max_hp"]) / 2],
	]
	title.visible = true
	title.text = ""
	subtitle.visible = true
	for i in lines.size():
		if i == 0:
			title.text = lines[0]
			continue
		subtitle.text += lines[i] + "\n"
		var t := 0.0
		while t < 0.9 and not _skip:
			await get_tree().process_frame
			t += get_process_delta_time()
			if Input.is_action_just_pressed("attack"):
				_skip = true
	var t2 := 0.0
	while t2 < 2.5:
		await get_tree().process_frame
		t2 += get_process_delta_time()
	_credits = false
	_close()
