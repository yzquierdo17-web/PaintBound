class_name CrackedWall
extends StaticBody3D
## A cracked section of wall. An ink bomb blows it open.

var cell := Vector2i.ZERO


func _ready() -> void:
	add_to_group("cracked")
	collision_layer = 1
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(2.0, 4.0, 2.0)
	cs.shape = sh
	cs.position.y = 1.5
	add_child(cs)
	var g := Game.inst
	var col := Color(0.47, 0.6, 0.38) if g.theme == "field" else (Color(0.7, 0.75, 0.85) if g.theme == "snow" else Color(0.5, 0.62, 0.78) if g.theme == "temple" else Color(0.35, 0.45, 0.5) if g.theme == "crypt" else Color(0.42, 0.38, 0.47))
	Models.part(self, Models.box(Vector3(2.0, Game.WALL_H, 2.0)), Models.mat(col.darkened(0.1)), Vector3(0, Game.WALL_H * 0.5, 0))
	var dark := Models.mat(Color(0.12, 0.08, 0.15), 0.0, false)
	for d in [Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
		var holder := Node3D.new()
		holder.position = d * 1.01 + Vector3(0, 0.6, 0)
		holder.rotation.y = atan2(d.x, d.z)
		add_child(holder)
		for i in 4:
			Models.part(holder, Models.box(Vector3(0.06, 0.45, 0.02)), dark, Vector3(-0.2 + i * 0.13, 0.1 * sin(i * 2.0), 0), Vector3(0, 0, 0.6 * (1 if i % 2 == 0 else -1)))


func crumble() -> void:
	Fx.burst(get_parent(), global_position + Vector3(0, 0.8, 0), Color(0.5, 0.45, 0.5), 24, 6.0, 0.25)
	queue_free()
