class_name Archery
extends Node3D
## Lyle's archery range: 30 seconds, free arrows, targets pop up on the hill.
## Normal targets are worth 1 point, fast golden ones 3.

const TIME := 30.0
const AREA := Rect2i(3, 41, 6, 4)

var t := 0.0
var score := 0
var spawn_t := 0.0
var label: Label3D

@onready var g: Game = Game.inst


static func start(gm: Game) -> void:
	var a := Archery.new()
	gm.add_child(a)


func _ready() -> void:
	g.player.free_arrows = true
	if not Session.data["cur_item"] in ["bow", "fire_arrows", "ice_arrows"]:
		Session.data["cur_item"] = "bow"
	g.hud.toast("Go! Shoot the targets with X. Gold ones are worth 3!", 2.0)


func _process(delta: float) -> void:
	if not g.is_playing():
		return
	t += delta
	spawn_t -= delta
	if spawn_t <= 0.0 and t < TIME - 1.0:
		spawn_t = randf_range(0.6, 1.2)
		var c := AREA.position + Vector2i(randi() % AREA.size.x, randi() % AREA.size.y)
		if g.is_floor(c):
			var tg := ArcheryTarget.new()
			tg.golden = randf() < 0.2
			tg.range_game = self
			g.add_child(tg)
			tg.global_position = g.cell_center(c)
	if int(t * 4.0) != int((t - delta) * 4.0):
		g.hud.toast("ARCHERY   Time %d   Score %d" % [max(0, int(TIME - t)), score], 0.4)
	if t >= TIME:
		g.player.free_arrows = false
		for n in get_tree().get_nodes_in_group("archery_target"):
			n.queue_free()
		Story.archery_result(g, score)
		queue_free()


func add_points(n: int) -> void:
	score += n
	g.sfx.play("target", 0.0)
