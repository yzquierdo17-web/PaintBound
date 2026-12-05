class_name Mimic
extends Foe
## It's not a chest! Wakes up when you get close and hops after you.

var rig: Dictionary
var awake := false
var hop := 0.0
var hop_dir := Vector3.ZERO


func _ready() -> void:
	hp = 4
	hit_radius = 0.7
	setup_body(0.55, 0.9)
	rig = Monsters.mimic()
	model = rig["root"]
	add_child(model)
	remove_from_group("enemy")
	remove_from_group("hittable")


func _physics_process(delta: float) -> void:
	if not foe_tick(delta):
		return
	var to := to_player()
	var d := to.length()
	if not awake:
		if d < 1.9:
			awake = true
			add_to_group("enemy")
			add_to_group("hittable")
			rig["teeth"].visible = true
			for e in rig["eyes"]:
				e.visible = true
			g.sfx.play("chest", 0.0)
			g.add_shake(0.15)
		return
	hop += delta
	var lid: Node3D = rig["lid"]
	lid.rotation.x = -0.5 - abs(sin(hop * 7.0)) * 0.5
	var k := fmod(hop, 0.9)
	if k < delta:
		hop_dir = to.normalized()
		model.rotation.y = atan2(to.x, to.z)
	if k < 0.45:
		rig["body"].position.y = sin(k / 0.45 * PI) * 0.5
		move_dir(hop_dir, 4.0, delta)
	else:
		rig["body"].position.y = 0.0
		move_dir(Vector3.ZERO, 0.0, delta)
	if d < 1.1:
		g.player.hurt(2, global_position)


func die() -> void:
	Fx.burst(g, global_position + Vector3(0, 0.5, 0), Color(0.6, 0.38, 0.2), 16, 4.0)
	for i in 4:
		Pickup.spawn(g, "coin5", global_position + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)))
	queue_free()
