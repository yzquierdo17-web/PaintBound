class_name Ambush
extends Node3D
## An ambush arena. Step inside and the exits slam shut, then enemies pour in wave
## after wave. Clear every wave to open the doors (and usually win a reward).
## Defined per level in L["waves"]: id -> {rect, doors, waves: [[[char, x, y], ...], ...], reward}

var id := ""
var rect := Rect2i()
var doors: Array = []          # Vector2i cells to seal
var waves: Array = []
var reward := ""
var title := "Ambush!"
var wave := -1
var alive: Array = []
var active := false
var done := false
var _bars: Array = []
var _gap := 0.0

@onready var g: Game = Game.inst


func _physics_process(delta: float) -> void:
	if done or not g.is_playing():
		return
	if not active:
		if rect.has_point(g.cell_of(g.player.global_position)) and not g.player.is_merged():
			_start()
		return
	alive = alive.filter(func(e): return is_instance_valid(e) and not e.is_queued_for_deletion())
	if alive.is_empty():
		_gap -= delta
		if _gap <= 0.0:
			_next_wave()


func _start() -> void:
	active = true
	g.sfx.play("clang", 0.0)
	g.add_shake(0.3)
	g.hud.toast(title, 1.8)
	g.music.play_track("rival" if g.L["music"] != "final" else "final")
	for c in doors:
		if g.is_floor(c):
			g.set_cell(c, "=")
			var b := Bars.new()
			b.cell = c
			g.add_child(b)
			b.global_position = g.cell_center(c)
			b.model.position.y = 2.2
			b.create_tween().tween_property(b.model, "position:y", 0.0, 0.25)
			_bars.append(b)
	_gap = 0.6


func _next_wave() -> void:
	wave += 1
	if wave >= waves.size():
		_finish()
		return
	if wave > 0:
		g.hud.toast("Wave %d!" % (wave + 1), 1.2)
	for s in waves[wave]:
		var c := Vector2i(int(s[1]), int(s[2]))
		var e := g.make_enemy(str(s[0]))
		if e == null:
			continue
		if e is Gelid:
			e.copy = true
		g.add_child(e)
		e.global_position = g.cell_center(c)
		if s.size() > 3 and e is Foe:
			e.make_champion(str(s[3]))
		if e is Gelid:
			e.wake()
		alive.append(e)
		Fx.burst(g, e.global_position + Vector3(0, 0.8, 0), Color(0.35, 0.3, 0.45), 14, 4.0, 0.14)
		Fx.ring(g, e.global_position, Color(0.6, 0.4, 0.9, 1.0), 1.4, 0.3)
	g.sfx.play("ghost", 0.1, -4.0)
	_gap = 1.0


func _finish() -> void:
	done = true
	active = false
	Session.mark(g.level_id, rect.position)
	for b in _bars:
		g.set_cell(b.cell, g.floor_char())
		b.open()
	g.sfx.play("secret", 0.0)
	g.hud.toast("Ambush cleared!", 2.0)
	g.music.play_track(g.L["music"])
	if reward != "":
		Pickup.spawn(g, reward, g.cell_center(rect.position + rect.size / 2))
	Session.save()
