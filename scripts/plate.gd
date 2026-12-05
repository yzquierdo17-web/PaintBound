class_name Plate
extends Node3D
## Floor switch: pressed by Rook standing on it or by a pushed block.

var cell := Vector2i.ZERO
var switch_id := ""
var top: MeshInstance3D
var pressed := false


func _ready() -> void:
	add_to_group("plate")
	Models.part(self, Models.box(Vector3(1.7, 0.08, 1.7)), Models.mat(Color(0.35, 0.32, 0.4)), Vector3(0, 0.04, 0))
	top = Models.part(self, Models.box(Vector3(1.3, 0.12, 1.3)), Models.mat(Color(0.75, 0.5, 1.0), 0.5), Vector3(0, 0.12, 0))


func update_state(g: Game) -> void:
	var p := g.player
	var now := g.raw_at(cell) == "&" or (g.cell_of(p.global_position) == cell and not p.airborne and not p.is_merged())
	if now != pressed:
		pressed = now
		top.position.y = 0.03 if pressed else 0.12
		top.material_override = Models.mat(Color(1.0, 0.85, 0.4), 1.0) if pressed else Models.mat(Color(0.75, 0.5, 1.0), 0.5)
		g.sfx.play("select" if pressed else "blip", 0.0, -6.0)
