class_name FishJump
extends Node3D
## A fish leaps out of the water in an arc and splashes back in.

var t := 0.0
var dir := Vector3.ZERO
var fish: Node3D


static func spawn(parent: Node, pos: Vector3) -> void:
	var f := FishJump.new()
	parent.add_child(f)
	f.global_position = pos + Vector3(randf_range(-0.5, 0.5), -0.3, randf_range(-0.5, 0.5))


func _ready() -> void:
	var a := randf() * TAU
	dir = Vector3(cos(a), 0, sin(a))
	fish = Critters.fish()
	add_child(fish)
	rotation.y = atan2(dir.x, dir.z)
	Fx.burst(Game.inst, global_position + Vector3(0, 0.25, 0), Color(0.7, 0.9, 1.0), 5, 2.0, 0.07)


func _process(delta: float) -> void:
	t += delta
	var k := t / 0.8
	fish.position = Vector3(0, sin(k * PI) * 1.1, k * 1.2)
	fish.rotation.x = lerp(-1.0, 1.0, k)
	if t >= 0.8:
		Fx.burst(Game.inst, fish.global_position + Vector3(0, 0.1, 0), Color(0.7, 0.9, 1.0), 6, 2.0, 0.07)
		Game.inst.sfx.play("splash", 0.3, -16.0)
		queue_free()
