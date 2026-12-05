class_name TouchControls
extends CanvasLayer
## Multi-touch controls: floating stick on the left half, A (sword) and B (merge)
## buttons on the right, pause in the corner. Hides itself while a controller is in use
## and comes back as soon as the screen is touched.

const STICK_R := 90.0

var pad: Control
var stick_id := -1
var stick_origin := Vector2.ZERO
var stick_pos := Vector2.ZERO
var held := {}          # touch index -> action name
var _enabled := false
var scale_ui := 1.0
var _lock_on := false


class Pad extends Control:
	var tc: TouchControls

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		if not tc._enabled or Game.inst == null or Game.inst.state != "play":
			return
		var font := get_theme_default_font()
		if tc.stick_id >= 0:
			draw_circle(tc.stick_origin, TouchControls.STICK_R, Color(1, 1, 1, 0.12))
			draw_arc(tc.stick_origin, TouchControls.STICK_R, 0, TAU, 40, Color(1, 1, 1, 0.35), 3.0)
			draw_circle(tc.stick_pos, 42.0, Color(1, 1, 1, 0.35))
		else:
			var hint := Vector2(170, size.y - 170) * Vector2(1, 1)
			draw_arc(hint, TouchControls.STICK_R, 0, TAU, 40, Color(1, 1, 1, 0.15), 3.0)
			draw_circle(hint, 36.0, Color(1, 1, 1, 0.12))
		for b in tc.buttons():
			var pressed: bool = tc.held.values().has(b["action"])
			var col: Color = b["color"]
			col.a = 0.75 if pressed else 0.4
			draw_circle(b["pos"], b["r"], col)
			draw_arc(b["pos"], b["r"], 0, TAU, 40, Color(1, 1, 1, 0.6), 3.0)
			var s: int = int(b["r"] * 0.6)
			draw_string(font, b["pos"] + Vector2(-b["r"], s * 0.35), b["label"], HORIZONTAL_ALIGNMENT_CENTER, b["r"] * 2.0, s, Color.WHITE)


func _ready() -> void:
	layer = 5
	pad = Pad.new()
	pad.tc = self
	pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pad)
	_enabled = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	if not Input.get_connected_joypads().is_empty():
		_enabled = false
	Input.joy_connection_changed.connect(_on_joy)


func _on_joy(_id: int, connected: bool) -> void:
	if connected:
		_set_enabled(false)


func _set_enabled(on: bool) -> void:
	if _enabled == on:
		return
	_enabled = on
	if not on:
		_release_all()


func buttons() -> Array:
	var s := pad.get_viewport_rect().size
	var k := scale_ui
	var list := [
		{"action": "attack", "label": "A", "pos": Vector2(s.x - 125 * k, s.y - 125 * k), "r": 70.0 * k, "color": Color(0.25, 0.7, 0.35)},
		{"action": "merge", "label": "B", "pos": Vector2(s.x - 280 * k, s.y - 80 * k), "r": 56.0 * k, "color": Color(0.6, 0.35, 0.95)},
		{"action": "pause", "label": "II", "pos": Vector2(s.x - 300, 52), "r": 30.0, "color": Color(0.3, 0.3, 0.35)},
		{"action": "shield", "label": "⛨", "pos": Vector2(s.x - 70 * k, s.y - 400 * k), "r": 36.0 * k, "color": Color(0.35, 0.55, 0.75)},
		{"action": "target", "label": "◎", "pos": Vector2(s.x - 70 * k, s.y - 290 * k), "r": 38.0 * k, "color": Color(0.85, 0.3, 0.3) if _lock_on else Color(0.45, 0.3, 0.3)},
	]
	if not Session.data.get("items", []).is_empty():
		list.append({"action": "item", "label": "X", "pos": Vector2(s.x - 160 * k, s.y - 285 * k), "r": 50.0 * k, "color": Color(0.25, 0.45, 0.9)})
		if Session.data["items"].size() > 1:
			list.append({"action": "cycle_item", "label": "Y", "pos": Vector2(s.x - 290 * k, s.y - 225 * k), "r": 38.0 * k, "color": Color(0.85, 0.65, 0.2)})
	return list


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and abs(event.axis_value) > 0.5):
		_set_enabled(false)
		return
	if event is InputEventScreenTouch:
		_set_enabled(true)
		var e := event as InputEventScreenTouch
		if e.pressed and Game.inst and Game.inst.state != "play":
			return
		if e.pressed:
			for b in buttons():
				if e.position.distance_to(b["pos"]) < b["r"] * 1.25:
					if b["action"] == "target":
						# lock-on is a toggle on touch screens
						_lock_on = not _lock_on
						_send("target", _lock_on)
						return
					held[e.index] = b["action"]
					_send(b["action"], true)
					return
			if e.position.x < pad.get_viewport_rect().size.x * 0.5 and stick_id < 0:
				stick_id = e.index
				stick_origin = e.position
				stick_pos = e.position
				_update_stick()
		else:
			if held.has(e.index):
				_send(held[e.index], false)
				held.erase(e.index)
			if e.index == stick_id:
				stick_id = -1
				_update_stick()
	elif event is InputEventScreenDrag:
		var e := event as InputEventScreenDrag
		if e.index == stick_id:
			stick_pos = e.position
			var off := stick_pos - stick_origin
			if off.length() > STICK_R:
				# drag the base along so the stick never "runs out"
				stick_origin = stick_pos - off.normalized() * STICK_R
			_update_stick()


func _update_stick() -> void:
	var g := Game.inst
	if g == null or g.player == null:
		return
	if stick_id < 0:
		g.player.touch_vec = Vector2.ZERO
		return
	var v := (stick_pos - stick_origin) / STICK_R
	g.player.touch_vec = Vector2.ZERO if v.length() < 0.15 else v.limit_length(1.0)


func _send(action: String, pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	ev.strength = 1.0
	Input.parse_input_event(ev)


func _release_all() -> void:
	for idx in held:
		_send(held[idx], false)
	held.clear()
	stick_id = -1
	_update_stick()
