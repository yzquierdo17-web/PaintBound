class_name Hud
extends CanvasLayer
## In-game HUD: hearts, paint meter, paint drops, item slot, keys, minimap, boss bar,
## toasts, sign text, fades and cinema bars.

var root: Control
var drawer: HudDraw
var toast_panel: PanelContainer
var toast_label: Label
var toast_t := 0.0
var sign_panel: PanelContainer
var sign_label: Label
var fade: ColorRect
var bars_top: ColorRect
var bars_bot: ColorRect
var fps_label: Label
var show_fps := false


class HudDraw extends Control:
	var boss_hp := 0
	var boss_max := 0
	var boss_name := ""

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var g := Game.inst
		if g == null or g.player == null or g.state == "title" or not g.hud.visible:
			return
		var p := g.player
		var font := get_theme_default_font()
		# hearts (each heart = 2 hp), two rows if needed
		var hearts := p.max_hp / 2
		for i in hearts:
			var fill: float = clamp((p.hp - i * 2) / 2.0, 0.0, 1.0)
			_heart(Vector2(36 + (i % 10) * 40, 36 + (i / 10) * 38), 16.0, fill)
		var row2 := 38.0 if hearts > 10 else 0.0
		# paint meter (longer with the Paint Flask)
		var bx := 20.0
		var by := 66.0 + row2
		var bw := 190.0 * p.paint_max / 100.0
		draw_rect(Rect2(bx - 3, by - 3, bw + 6, 20), Color(0.08, 0.05, 0.12, 0.85))
		var col := Color(0.72, 0.45, 1.0) if p.energy >= Player.MERGE_COST else Color(0.45, 0.35, 0.55)
		draw_rect(Rect2(bx, by, bw * p.energy / p.paint_max, 14), col)
		draw_string(font, Vector2(bx + bw + 10, by + 13), "PAINT", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.85, 0.75, 1.0))
		# paint drops (money)
		_gem(Vector2(30, by + 38), Color(0.35, 0.9, 0.45))
		draw_string(font, Vector2(46, by + 47), "%d" % int(Session.data["coins"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
		# carrots while riding Dapple
		if p.riding:
			for i in 3:
				var cc := Vector2(130 + i * 28, by + 40)
				var lit := p.carrots >= i + 1
				draw_colored_polygon(PackedVector2Array([cc + Vector2(-7, -8), cc + Vector2(7, -8), cc + Vector2(0, 12)]), Color(1.0, 0.55, 0.15) if lit else Color(0.3, 0.25, 0.3))
				draw_line(cc + Vector2(-3, -8), cc + Vector2(-5, -15), Color(0.3, 0.8, 0.3), 3.0)
				draw_line(cc + Vector2(3, -8), cc + Vector2(5, -15), Color(0.3, 0.8, 0.3), 3.0)
		var vw := get_viewport_rect().size.x
		# item slot (X)
		var ic := Vector2(vw - 70, 62)
		draw_circle(ic, 40, Color(0.08, 0.05, 0.12, 0.85))
		draw_arc(ic, 40, 0, TAU, 40, Color(0.75, 0.5, 1.0), 3.0)
		var item: String = Session.data["cur_item"]
		_item_icon(item, ic)
		draw_string(font, ic + Vector2(-48, -26), "X", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.55, 0.75, 1.0))
		if item == "bow" or item == "bombs" or item.ends_with("_arrows"):
			var n := int(Session.data["bombs"] if item == "bombs" else Session.data["arrows"])
			draw_string(font, ic + Vector2(8, 36), "%d" % n, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
		if Session.data["items"].size() > 1:
			draw_string(font, ic + Vector2(-48, 40), "Y", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1.0, 0.85, 0.4))
		# dungeon keys
		if not g.L["outdoor"]:
			var kx := vw - 190.0
			_key_icon(Vector2(kx, 44), Color(1.0, 0.8, 0.25))
			draw_string(font, Vector2(kx + 16, 54), "x%d" % Session.keys_for(g.level_id), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
			if Session.data["boss_key"].get(g.level_id, false):
				_key_icon(Vector2(kx, 86), Color(1.0, 0.35, 0.3), 1.3)
		_minimap(g, Vector2(vw - 176, 118))
		# boss bar
		if boss_max > 0:
			var w := 420.0
			var x := (vw - w) / 2.0
			draw_string(font, Vector2(x, 30), boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1.0, 0.85, 0.7))
			draw_rect(Rect2(x - 3, 38, w + 6, 22), Color(0.1, 0.05, 0.05, 0.9))
			draw_rect(Rect2(x, 41, w * float(max(boss_hp, 0)) / boss_max, 16), Color(0.9, 0.3, 0.2))

	## Small explored-area map around the hero.
	func _minimap(g: Game, at: Vector2) -> void:
		var cs := 6.0
		var rx := 13
		var rz := 9
		draw_rect(Rect2(at - Vector2(4, 4), Vector2((rx * 2 + 1) * cs + 8, (rz * 2 + 1) * cs + 8)), Color(0.05, 0.03, 0.1, 0.6))
		var pc := g.cell_of(g.player.global_position)
		var full := Session.flag("map:" + g.level_id)
		for dz in range(-rz, rz + 1):
			for dx in range(-rx, rx + 1):
				var c := pc + Vector2i(dx, dz)
				if c.x < 0 or c.y < 0 or c.x >= g.w or c.y >= g.h:
					continue
				if not (full or g.is_explored(c)):
					continue
				var col := Menus.cell_color(g.raw_at(c))
				if col.a <= 0.0:
					continue
				draw_rect(Rect2(at + Vector2(dx + rx, dz + rz) * cs, Vector2(cs, cs)), col)
		var mid := at + Vector2(rx, rz) * cs + Vector2(cs, cs) * 0.5
		draw_circle(mid, 4.0, Color(1.0, 0.85, 0.3))
		var f := Vector2(g.player.facing.x, g.player.facing.z)
		draw_line(mid, mid + f * 8.0, Color(1.0, 0.85, 0.3), 2.0)

	func _gem(c: Vector2, col: Color) -> void:
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -11), c + Vector2(8, 0), c + Vector2(0, 11), c + Vector2(-8, 0)]), col)
		draw_polyline(PackedVector2Array([c + Vector2(0, -11), c + Vector2(8, 0), c + Vector2(0, 11), c + Vector2(-8, 0), c + Vector2(0, -11)]), Color(0.05, 0.1, 0.05), 2.0)

	func _item_icon(item: String, c: Vector2) -> void:
		match item:
			"fire_arrows", "ice_arrows":
				var tip := Color(1.0, 0.5, 0.15) if item == "fire_arrows" else Color(0.6, 0.9, 1.0)
				draw_line(c + Vector2(-18, 14), c + Vector2(12, -12), Color(0.9, 0.75, 0.5), 4.0)
				draw_circle(c + Vector2(14, -14), 9, tip)
				draw_circle(c + Vector2(14, -14), 4, Color.WHITE)
			"ring":
				draw_arc(c, 15, 0, TAU, 24, Color(0.95, 0.45, 0.75), 6.0)
				draw_circle(c + Vector2(15, 0), 3, Color(1.0, 0.85, 0.3))
				draw_circle(c + Vector2(-8, 13), 3, Color(0.4, 0.8, 1.0))
			"hammer":
				draw_line(c + Vector2(-12, 16), c + Vector2(8, -6), Color(0.6, 0.4, 0.25), 5.0)
				draw_rect(Rect2(c + Vector2(-2, -20), Vector2(22, 14)), Color(0.55, 0.55, 0.62))
				draw_rect(Rect2(c + Vector2(-2, -15), Vector2(22, 4)), Color(1.0, 0.55, 0.2))
			"whistle":
				draw_rect(Rect2(c + Vector2(-18, -6), Vector2(26, 12)), Color(0.85, 0.75, 0.4))
				draw_circle(c + Vector2(10, 0), 9, Color(0.85, 0.75, 0.4))
				draw_circle(c + Vector2(10, 0), 4, Color(0.3, 0.2, 0.1))
			"bow":
				draw_arc(c + Vector2(-6, 0), 22, -1.2, 1.2, 16, Color(0.7, 0.45, 0.9), 5.0)
				draw_line(c + Vector2(-6 + 22 * cos(-1.2), 22 * sin(-1.2)), c + Vector2(-6 + 22 * cos(1.2), 22 * sin(1.2)), Color.WHITE, 2.0)
				draw_line(c + Vector2(-14, 0), c + Vector2(20, 0), Color(0.9, 0.75, 0.5), 3.0)
			"bombs":
				draw_circle(c + Vector2(0, 4), 16, Color(0.4, 0.25, 0.65))
				draw_circle(c + Vector2(-5, -1), 4, Color(1, 1, 1, 0.7))
				draw_line(c + Vector2(4, -10), c + Vector2(10, -20), Color(1.0, 0.7, 0.3), 3.0)
			"bottle":
				var b: String = Session.data.get("bottle", "empty")
				var liquid := Color(1.0, 0.3, 0.4) if b == "red" else (Color(0.35, 0.6, 1.0) if b == "blue" else Color(0, 0, 0, 0))
				draw_rect(Rect2(c + Vector2(-11, -6), Vector2(22, 24)), Color(0.85, 0.95, 1.0, 0.35))
				if liquid.a > 0.0:
					draw_rect(Rect2(c + Vector2(-9, 2), Vector2(18, 14)), liquid)
				draw_rect(Rect2(c + Vector2(-5, -16), Vector2(10, 10)), Color(0.85, 0.95, 1.0, 0.5))
				draw_rect(Rect2(c + Vector2(-6, -20), Vector2(12, 5)), Color(0.6, 0.4, 0.25))
			"grapple":
				draw_line(c + Vector2(-16, 16), c + Vector2(8, -8), Color(0.6, 0.4, 0.2), 5.0)
				draw_colored_polygon(PackedVector2Array([c + Vector2(6, -6), c + Vector2(20, -20), c + Vector2(12, -4)]), Color(0.75, 0.5, 1.0))
			_:
				draw_string(get_theme_default_font(), c + Vector2(-20, 7), "—", HORIZONTAL_ALIGNMENT_CENTER, 40, 22, Color(0.6, 0.55, 0.7))

	func _heart(c: Vector2, r: float, fill: float) -> void:
		var pts := PackedVector2Array()
		for i in 33:
			var t := TAU * i / 32.0
			var x := 16.0 * pow(sin(t), 3)
			var y := -(13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t))
			pts.append(c + Vector2(x, y) * r / 16.0)
		draw_colored_polygon(pts, Color(0.15, 0.05, 0.08, 0.9))
		if fill > 0.0:
			var inner := PackedVector2Array()
			for q in pts:
				inner.append(c + (q - c) * 0.78)
			if fill >= 1.0:
				draw_colored_polygon(inner, Color(1.0, 0.25, 0.32))
			else:
				var half := PackedVector2Array()
				for q in inner:
					half.append(Vector2(min(q.x, c.x), q.y))
				draw_colored_polygon(half, Color(1.0, 0.25, 0.32))
		draw_polyline(pts, Color(0.05, 0.02, 0.04), 2.5, true)

	func _key_icon(pos: Vector2, col: Color, s := 1.0) -> void:
		draw_circle(pos + Vector2(0, -6) * s, 7 * s, col)
		draw_circle(pos + Vector2(0, -6) * s, 3 * s, Color(0.1, 0.08, 0.05))
		draw_rect(Rect2(pos + Vector2(-2, 0) * s, Vector2(4, 16) * s), col)
		draw_rect(Rect2(pos + Vector2(2, 10) * s, Vector2(6, 3) * s), col)


func _ready() -> void:
	layer = 4
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	drawer = HudDraw.new()
	drawer.set_anchors_preset(Control.PRESET_FULL_RECT)
	drawer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(drawer)
	toast_panel = _panel(Color(0.08, 0.05, 0.12, 0.85))
	toast_label = _label(22)
	toast_panel.add_child(toast_label)
	root.add_child(toast_panel)
	toast_panel.visible = false
	sign_panel = _panel(Color(0.25, 0.16, 0.08, 0.92))
	sign_label = _label(21)
	sign_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sign_label.custom_minimum_size = Vector2(620, 0)
	sign_panel.add_child(sign_label)
	root.add_child(sign_panel)
	sign_panel.visible = false
	fps_label = _label(16)
	fps_label.position = Vector2(8, 690)
	root.add_child(fps_label)
	for i in 2:
		var b := ColorRect.new()
		b.color = Color.BLACK
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(b)
		if i == 0:
			bars_top = b
		else:
			bars_bot = b
	fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 1)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(fade)
	fade.modulate.a = 0.0


func _panel(bg: Color) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(14)
	sb.border_color = Color(0.72, 0.45, 1.0, 0.6)
	sb.set_border_width_all(2)
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


func _label(size: int) -> Label:
	var l := Label.new()
	var ls := LabelSettings.new()
	ls.font_size = size
	ls.outline_size = 6
	ls.outline_color = Color(0.05, 0.03, 0.08)
	l.label_settings = ls
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _process(delta: float) -> void:
	if toast_t > 0.0:
		toast_t -= delta
		if toast_t <= 0.0:
			toast_panel.visible = false
	var vs := root.get_viewport_rect().size
	toast_panel.position = Vector2((vs.x - toast_panel.size.x) / 2.0, 84)
	sign_panel.position = Vector2((vs.x - sign_panel.size.x) / 2.0, vs.y - sign_panel.size.y - 30)
	var bh: float = bars_top.get_meta("h", 0.0)
	bars_top.position = Vector2.ZERO
	bars_top.size = Vector2(vs.x, bh)
	bars_bot.position = Vector2(0, vs.y - bh)
	bars_bot.size = Vector2(vs.x, bh)
	fps_label.visible = show_fps
	fps_label.position = Vector2(8, vs.y - 28)
	if show_fps:
		fps_label.text = "%d FPS" % Engine.get_frames_per_second()


func toast(text: String, time := 2.5) -> void:
	toast_label.text = text
	toast_panel.visible = true
	toast_panel.reset_size()
	toast_t = time


func set_sign(text: String) -> void:
	var g := Game.inst
	sign_panel.visible = text != "" and g.state == "play"
	if text != "" and sign_label.text != text:
		sign_label.text = text
		sign_panel.reset_size()


func set_boss(hp: int, mx: int, name := "") -> void:
	drawer.boss_hp = hp
	drawer.boss_max = mx
	drawer.boss_name = name


func fade_in() -> void:
	fade.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(fade, "modulate:a", 0.0, 0.5)


func fade_out() -> void:
	var tw := create_tween()
	tw.tween_property(fade, "modulate:a", 1.0, 0.4)
	await tw.finished


## Letterbox bars for story scenes.
func cinema(on: bool) -> void:
	var tw := create_tween()
	tw.tween_method(func(v): bars_top.set_meta("h", v), bars_top.get_meta("h", 0.0), 70.0 if on else 0.0, 0.5)
