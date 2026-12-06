class_name CrumbleTile
extends Node3D
## A cracked floor tile. Stand on it and it shudders... then drops into the dark.
## Keep moving!

var cell := Vector2i.ZERO
var t := -1.0
var tile: MeshInstance3D

@onready var g: Game = Game.inst


func _ready() -> void:
	tile = MeshInstance3D.new()
	tile.mesh = Models.box(Vector3(1.96, 0.12, 1.96))
	tile.material_override = Models.mat(g.palette_floor().darkened(0.12))
	add_child(tile)
	tile.position.y = 0.03
	var crack := Models.mat(Color(0.1, 0.07, 0.06), 0.0, false)
	for i in 3:
		Models.part(self, Models.box(Vector3(0.06, 0.02, randf_range(0.6, 1.3))), crack, Vector3(randf_range(-0.6, 0.6), 0.1, randf_range(-0.5, 0.5)), Vector3(0, randf_range(-1.2, 1.2), 0))


func _physics_process(delta: float) -> void:
	if not g.is_playing():
		return
	if t < 0.0:
		var p := g.player
		if g.cell_of(p.global_position) == cell and not p.airborne and p.st != Player.St.MERGED:
			t = 0.0
			g.sfx.play("bonk", 0.3, -8.0)
		return
	t += delta
	position.x = g.cell_center(cell).x + sin(t * 60.0) * 0.04
	if t > 0.45:
		g.set_cell(cell, "p")
		var hole := StandardMaterial3D.new()
		hole.albedo_color = Color(0.02, 0.015, 0.03)
		hole.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var mi := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(Game.S, Game.S)
		mi.mesh = pm
		mi.material_override = hole
		g.add_child(mi)
		mi.global_position = g.cell_center(cell) + Vector3(0, 0.02, 0)
		Fx.burst(g, global_position + Vector3(0, 0.2, 0), Color(0.6, 0.5, 0.4), 8, 2.5, 0.12)
		g.sfx.play("break", 0.2, -6.0)
		for c in get_children():
			if c != tile:
				c.queue_free()
		var tw := create_tween()
		tw.tween_property(tile, "position:y", -7.0, 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tw.tween_callback(queue_free)
		set_physics_process(false)
