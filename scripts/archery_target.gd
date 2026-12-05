class_name ArcheryTarget
extends Node3D
## A bullseye on a post that pops up for a moment.

var golden := false
var range_game: Archery
var t := 0.0
var life := 2.6
var hit_radius := 0.6
var face: Node3D


func _ready() -> void:
	add_to_group("archery_target")
	add_to_group("enemy")
	if golden:
		life = 1.4
	face = Node3D.new()
	add_child(face)
	Models.part(face, Models.cyl(0.05, 0.05, 1.2, 6), Models.mat(Color(0.55, 0.38, 0.22)), Vector3(0, 0.6, 0))
	var rings := [[0.5, Color(1, 1, 1)], [0.38, Color(0.9, 0.2, 0.25)], [0.26, Color(1, 1, 1)], [0.14, Color(0.9, 0.2, 0.25)]]
	if golden:
		rings = [[0.45, Color(1.0, 0.8, 0.2)], [0.3, Color(1.0, 0.95, 0.6)], [0.15, Color(1.0, 0.7, 0.1)]]
	for i in rings.size():
		var r: Array = rings[i]
		Models.part(face, Models.cyl(r[0], r[0], 0.06 + i * 0.01, 16), Models.mat(r[1], 0.6 if golden else 0.1), Vector3(0, 1.35, 0.0), Vector3(PI / 2, 0, 0))
	face.scale = Vector3(1, 0.01, 1)


func _process(delta: float) -> void:
	t += delta
	face.scale.y = min(1.0, t / 0.2) if t < life - 0.2 else max(0.01, (life - t) / 0.2)
	if golden:
		face.rotation.y += delta * 3.0
	if t >= life:
		queue_free()


func arrow_hit(_d: Vector3) -> void:
	if range_game and is_instance_valid(range_game):
		range_game.add_points(3 if golden else 1)
	Fx.burst(Game.inst, global_position + Vector3(0, 1.35, 0), Color(1.0, 0.85, 0.3) if golden else Color(1, 1, 1), 12, 3.0, 0.08)
	queue_free()


func take_hit(_dmg: int, _dir: Vector3) -> void:
	pass
