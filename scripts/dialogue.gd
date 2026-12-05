class_name Dialogue
extends CanvasLayer
## Text box with a live anime portrait (each speaker's 3D model rendered in its own
## SubViewport), typewriter text and optional choices. Advance with A or a tap.

const CPS := 48.0

var panel: PanelContainer
var portrait_frame: PanelContainer
var portrait: TextureRect
var name_label: Label
var text_label: Label
var arrow: Label
var choice_box: VBoxContainer
var portraits := {}      # speaker id -> {"vp": SubViewport, "rig": Dictionary}
var _advance := false
var _tap_pos := Vector2(-1, -1)
var _speaker := ""
var _talk_t := 0.0
var _line_t := 0.0
## Test hooks: skip typing/waiting and pre-select choices.
var auto_advance := false
var auto_choices: Array = []


func _ready() -> void:
	layer = 6
	panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.05, 0.12, 0.94)
	sb.set_corner_radius_all(16)
	sb.set_content_margin_all(18)
	sb.border_color = Color(0.75, 0.5, 1.0, 0.9)
	sb.set_border_width_all(3)
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 18)
	panel.add_child(hb)
	portrait_frame = PanelContainer.new()
	var pf := StyleBoxFlat.new()
	pf.bg_color = Color(0.85, 0.8, 0.95)
	pf.set_corner_radius_all(12)
	pf.set_content_margin_all(4)
	portrait_frame.add_theme_stylebox_override("panel", pf)
	hb.add_child(portrait_frame)
	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(170, 170)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait_frame.add_child(portrait)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 8)
	hb.add_child(vb)
	name_label = _label(26, Color(1.0, 0.82, 0.45))
	vb.add_child(name_label)
	text_label = _label(24, Color.WHITE)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.custom_minimum_size = Vector2(700, 96)
	text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	vb.add_child(text_label)
	choice_box = VBoxContainer.new()
	choice_box.add_theme_constant_override("separation", 4)
	vb.add_child(choice_box)
	arrow = _label(22, Color(0.85, 0.7, 1.0))
	arrow.text = "▼"
	arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vb.add_child(arrow)
	panel.visible = false


func _label(size: int, col: Color) -> Label:
	var l := Label.new()
	var ls := LabelSettings.new()
	ls.font_size = size
	ls.font_color = col
	ls.outline_size = 5
	ls.outline_color = Color(0.03, 0.02, 0.06)
	l.label_settings = ls
	return l


func _process(delta: float) -> void:
	if not panel.visible:
		return
	var vs := get_viewport().get_visible_rect().size
	panel.size = Vector2(min(vs.x - 60.0, 1100.0), 0)
	panel.reset_size()
	panel.position = Vector2((vs.x - panel.size.x) / 2.0, vs.y - panel.size.y - 24.0)
	_talk_t += delta
	arrow.modulate.a = 0.5 + sin(_talk_t * 6.0) * 0.5
	if portraits.has(_speaker):
		var rig: Dictionary = portraits[_speaker]["rig"]
		var talking := text_label.visible_ratio < 1.0
		if rig.has("head") and rig["head"]:
			rig["head"].rotation.x = sin(_talk_t * 14.0) * 0.04 if talking else 0.0
		for e in rig.get("eyes", []):
			e.scale.y = e.scale.x * (0.15 if fmod(_talk_t, 3.2) < 0.12 else 1.0)
	_line_t += delta
	if _line_t > 0.15 and (Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("merge")):
		_advance = true


func _input(event: InputEvent) -> void:
	if not panel.visible:
		return
	if _line_t < 0.15:
		return
	if event is InputEventScreenTouch and event.pressed:
		_advance = true
		_tap_pos = event.position
	elif event is InputEventMouseButton and event.pressed and not DisplayServer.is_touchscreen_available():
		_advance = true
		_tap_pos = event.position


## Plays a list of [speaker_id, text] lines. Speaker "" = narration (no portrait).
func say(lines: Array) -> void:
	for ln in lines:
		await _show_line(ln[0], ln[1])
		await _wait_advance()
	panel.visible = false


func _show_line(speaker: String, text: String) -> void:
	_speaker = speaker
	panel.visible = true
	choice_box.visible = false
	for c in choice_box.get_children():
		c.queue_free()
	if speaker == "":
		portrait_frame.visible = false
		name_label.text = ""
	else:
		portrait_frame.visible = true
		portrait.texture = _portrait(speaker)
		name_label.text = "Pip" if speaker == "pip" else Actors.spec_for(speaker)["name"]
	text_label.text = text
	text_label.visible_characters = 0
	_line_t = 0.0
	if auto_advance:
		text_label.visible_ratio = 1.0
		await get_tree().process_frame
		return
	arrow.visible = false
	_advance = false
	var shown := 0.0
	var sfx_t := 0.0
	while text_label.visible_ratio < 1.0:
		await get_tree().process_frame
		var d := get_process_delta_time()
		shown += CPS * d
		sfx_t -= d
		text_label.visible_characters = int(shown)
		if sfx_t <= 0.0 and Game.inst:
			sfx_t = 0.07
			Game.inst.sfx.play("blip", 0.15, -16.0)
		if _advance:
			_advance = false
			text_label.visible_ratio = 1.0
	text_label.visible_ratio = 1.0
	arrow.visible = true


func _wait_advance() -> void:
	_advance = false
	_line_t = 0.0
	if auto_advance:
		await get_tree().process_frame
		return
	while not _advance:
		await get_tree().process_frame
	_advance = false
	if Game.inst:
		Game.inst.sfx.play("select", 0.0, -10.0)


## Shows a question with choices; returns the chosen index.
func choose(speaker: String, text: String, options: Array) -> int:
	await _show_line(speaker, text)
	if not auto_choices.is_empty():
		panel.visible = false
		var c: int = auto_choices.pop_front()
		return c if c >= 0 else options.size() - 1
	arrow.visible = false
	choice_box.visible = true
	var labels := []
	for o in options:
		var l := _label(23, Color(0.9, 0.9, 1.0))
		l.text = "   " + o
		choice_box.add_child(l)
		labels.append(l)
	var sel := 0
	var cool := 0.0
	_advance = false
	_tap_pos = Vector2(-1, -1)
	while true:
		await get_tree().process_frame
		cool -= get_process_delta_time()
		var v := Input.get_axis("move_up", "move_down")
		if cool <= 0.0 and abs(v) > 0.5:
			sel = (sel + (1 if v > 0 else -1) + options.size()) % options.size()
			cool = 0.2
			Game.inst.sfx.play("select", 0.0, -12.0)
		elif abs(v) < 0.2:
			cool = 0.0
		if _tap_pos.x >= 0.0:
			for i in labels.size():
				if labels[i].get_global_rect().grow(6).has_point(_tap_pos):
					sel = i
			_tap_pos = Vector2(-1, -1)
		for i in labels.size():
			labels[i].text = ("▶ " if i == sel else "   ") + options[i]
			labels[i].label_settings = labels[i].label_settings.duplicate()
			labels[i].label_settings.font_color = Color(1.0, 0.85, 0.4) if i == sel else Color(0.9, 0.9, 1.0)
		if _advance:
			_advance = false
			break
	panel.visible = false
	Game.inst.sfx.play("select", 0.0, -8.0)
	return sel


## Renders a speaker's head in its own little 3D world.
func _portrait(speaker: String) -> Texture2D:
	if portraits.has(speaker):
		return portraits[speaker]["vp"].get_texture()
	var vp := SubViewport.new()
	vp.size = Vector2i(256, 256)
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.8, 0.75, 0.95)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.6, 0.8)
	env.ambient_light_energy = 0.8
	we.environment = env
	vp.add_child(we)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-30, 25, 0)
	light.light_energy = 1.1
	vp.add_child(light)
	var rig: Dictionary
	var look := Vector3(0, 1.45, 0)
	var dist := 1.35
	if speaker == "pip":
		rig = Actors.pip()
		look = Vector3(0, 0.0, 0)
		dist = 0.75
	else:
		rig = Actors.character(Actors.spec_for(speaker))
		var s: float = rig["root"].scale.y
		look = Vector3(0, 1.17 * s + 0.12, 0)
		dist = 1.25 * s
	vp.add_child(rig["root"])
	var cam := Camera3D.new()
	cam.fov = 38.0
	vp.add_child(cam)
	cam.position = look + Vector3(0.18, 0.05, dist)
	cam.look_at(look, Vector3.UP)
	portraits[speaker] = {"vp": vp, "rig": rig}
	return vp.get_texture()
