class_name Collapse
extends Node3D
## Set piece: a moving front that eats the floor. The ground crumbles into a chasm,
## lava rises through the forge or water floods the gallery, row by row, and you have
## to outrun it. Defined per level in L["chases"].

var rect := Rect2i()       # trigger area
var area := Rect2i()       # cells the front sweeps over
var dir := Vector2i(0, -1) # direction the front travels
var kind := "crumble"      # crumble, lava, water
var speed := 2.0           # rows per second
var title := "RUN!"
var done_flag := ""
var front := 0.0
var line := 0                # rows/cols converted so far
var active := false
var _rumble := 0.0

@onready var g: Game = Game.inst


func setup(d: Dictionary) -> void:
	var r: Array = d["rect"]
	rect = Rect2i(r[0], r[1], r[2], r[3])
	var a: Array = d["area"]
	area = Rect2i(a[0], a[1], a[2], a[3])
	dir = Vector2i(d["dir"][0], d["dir"][1])
	kind = d.get("kind", "crumble")
	speed = float(d.get("speed", 2.0))
	title = d.get("title", "RUN!")
	done_flag = d.get("done_flag", "")


func _lines() -> int:
	return area.size.y if dir.y != 0 else area.size.x


## Cells on line i (0 = where the front starts).
func _cells(i: int) -> Array:
	var out := []
	if dir.y != 0:
		var y := area.position.y + (i if dir.y > 0 else area.size.y - 1 - i)
		for x in range(area.position.x, area.end.x):
			out.append(Vector2i(x, y))
	else:
		var x := area.position.x + (i if dir.x > 0 else area.size.x - 1 - i)
		for y in range(area.position.y, area.end.y):
			out.append(Vector2i(x, y))
	return out


func _physics_process(delta: float) -> void:
	if not g.is_playing():
		return
	if not active:
		if rect.has_point(g.cell_of(g.player.global_position)):
			_begin()
		return
	front += speed * delta
	while line < int(front) and line < _lines():
		_eat(line)
		line += 1
	_rumble -= delta
	if _rumble <= 0.0:
		_rumble = 0.25
		g.add_shake(0.12)
		g.sfx.play("slam", 0.3, -14.0)
	# if Rook gets swallowed, put him back down just ahead of the front
	var p := g.player
	if p.st == Player.St.FALL:
		var safe := _safe_ahead(g.cell_of(p.global_position))
		if safe.x >= 0:
			p.last_safe = g.cell_center(safe)
	if line >= _lines():
		_end()


func _begin() -> void:
	active = true
	g.hud.toast(title, 2.0)
	g.sfx.play("boom", 0.0, -2.0)
	g.add_shake(0.5)
	g.music.play_track("escape")


func _safe_ahead(from: Vector2i) -> Vector2i:
	for i in range(line, _lines()):
		for c in _cells(i):
			if g.is_floor(c) and (dir.y != 0 and c.x == from.x or dir.x != 0 and c.y == from.y):
				return c
	for i in range(line, _lines()):
		for c in _cells(i):
			if g.is_floor(c):
				return c
	return Vector2i(-1, -1)


func _eat(i: int) -> void:
	for c in _cells(i):
		if not g.is_floor(c):
			continue
		var y := g.level_y(c)
		var at := g.cell_center(c)
		match kind:
			"lava":
				g.set_cell(c, "-")
				var q := _quad(LevelBuilder.lava_material())
				q.global_position = Vector3(at.x, y - 0.4, at.z)
				q.create_tween().tween_property(q, "global_position:y", y + 0.06, 0.4)
				if randf() < 0.3:
					Fx.burst(g, at + Vector3(0, 0.3, 0), Color(1.0, 0.5, 0.1), 4, 3.0, 0.1)
			"water":
				g.set_cell(c, "~")
				var wm := StandardMaterial3D.new()
				wm.albedo_color = Color(0.25, 0.5, 0.75, 0.85)
				wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				wm.emission_enabled = true
				wm.emission = Color(0.1, 0.25, 0.4)
				var q2 := _quad(wm)
				q2.global_position = Vector3(at.x, y - 0.3, at.z)
				q2.create_tween().tween_property(q2, "global_position:y", y + 0.08, 0.4)
				if randf() < 0.3:
					Fx.burst(g, at + Vector3(0, 0.2, 0), Color(0.6, 0.85, 1.0), 4, 3.0, 0.1)
			_:
				g.set_cell(c, "p")
				var hole := StandardMaterial3D.new()
				hole.albedo_color = Color(0.02, 0.015, 0.03)
				hole.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				var q3 := _quad(hole)
				q3.global_position = Vector3(at.x, y + 0.03, at.z)
				var tile := MeshInstance3D.new()
				tile.mesh = Models.box(Vector3(1.9, 0.3, 1.9))
				tile.material_override = Models.mat(g.palette_floor())
				g.add_child(tile)
				tile.global_position = Vector3(at.x, y - 0.1, at.z)
				var tw := tile.create_tween()
				tw.tween_property(tile, "global_position:y", y - 7.0, 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
				tw.parallel().tween_property(tile, "rotation", Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6)), 0.7)
				tw.tween_callback(tile.queue_free)
				if randf() < 0.35:
					Fx.burst(g, at + Vector3(0, 0.2, 0), Color(0.6, 0.5, 0.4), 4, 2.5, 0.12)


func _quad(mt: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(Game.S, Game.S)
	mi.mesh = pm
	mi.material_override = mt
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(mi)
	return mi


func _end() -> void:
	active = false
	set_physics_process(false)
	Session.mark(g.level_id, rect.position)
	if done_flag != "":
		Session.set_flag(done_flag)
	g.music.play_track(g.L["music"])
	Session.save()
