class_name IceTile
extends Node3D
## A slab of ice made by an ice arrow. You can walk on it until it melts.

var cell := Vector2i.ZERO
var was := "~"
var t := 0.0
const LIFE := 16.0
var slab: MeshInstance3D


func _ready() -> void:
	slab = Models.part(self, Models.box(Vector3(1.96, 0.3, 1.96)), Models.mat(Color(0.75, 0.92, 1.0), 0.3), Vector3(0, -0.15, 0))
	for i in 3:
		Models.part(self, Models.box(Vector3(0.6, 0.03, 0.04)), Models.mat(Color(1, 1, 1), 0.5, false), Vector3(randf_range(-0.6, 0.6), 0.01, randf_range(-0.6, 0.6)), Vector3(0, randf() * PI, 0))


func _process(delta: float) -> void:
	var g := Game.inst
	if not g.is_playing():
		return
	t += delta
	if t > LIFE - 3.0:
		slab.visible = int(t * 6.0) % 2 == 0
	if t >= LIFE:
		g.set_cell(cell, was)
		Fx.burst(g, global_position, Color(0.7, 0.9, 1.0), 8, 2.0, 0.08)
		g.sfx.play("splash", 0.2, -10.0)
		queue_free()
