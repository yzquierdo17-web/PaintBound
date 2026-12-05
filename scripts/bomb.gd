class_name Bomb
extends Node3D
## Ink bomb: blinks faster and faster, then bursts (cracked walls, enemies, pots, grass).

const FUSE := 1.8
const RADIUS := 2.6

var t := 0.0
var rig: Dictionary


static func place(parent: Node, pos: Vector3) -> void:
	var b := Bomb.new()
	parent.add_child(b)
	b.global_position = Vector3(pos.x, Game.inst.ground_y(pos), pos.z)


func _ready() -> void:
	add_to_group("bomb")
	rig = Models.bomb()
	add_child(rig["root"])


func _process(delta: float) -> void:
	var g := Game.inst
	if not g.is_playing():
		return
	t += delta
	var rate: float = lerp(4.0, 22.0, t / FUSE)
	var on := sin(t * rate) > 0.0
	rig["body"].material_override = Models.mat(Color(0.85, 0.4, 0.9), 0.8) if on else Models.mat(Color(0.3, 0.18, 0.5))
	rig["root"].scale = Vector3.ONE * (1.0 + (0.12 if on else 0.0) * t / FUSE)
	if t >= FUSE:
		g.blast(global_position, RADIUS)
		queue_free()
