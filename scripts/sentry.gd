class_name Sentry
extends StaticBody3D
## Stone turret: turns toward the hero and fires bolts. Reflect bolts with the sword.

var hp := 3
var hit_radius := 0.6
var cooldown := 2.0
var flash := 0.0
var parts: Dictionary

@onready var g: Game = Game.inst


func _ready() -> void:
	add_to_group("hittable")
	add_to_group("enemy")
	collision_layer = 1
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = 0.55
	sh.height = 2.0
	cs.shape = sh
	cs.position.y = 1.0
	add_child(cs)
	parts = Models.sentry()
	add_child(parts["root"])


func _physics_process(delta: float) -> void:
	if not g.is_playing():
		return
	var p := g.player
	var to := p.global_position - global_position
	to.y = 0.0
	var head: Node3D = parts["head"]
	var eye: Node3D = parts["eye"]
	var active := to.length() < 13.0 and g.line_clear(global_position, p.global_position)
	if active:
		head.rotation.y = lerp_angle(head.rotation.y, atan2(to.x, to.z), 4.0 * delta)
		cooldown -= delta
	eye.scale = Vector3.ONE * 1.7 * (1.3 if active and cooldown < 0.5 else 1.0)
	if active and cooldown <= 0.0 and not p.is_merged():
		cooldown = 2.2
		var fwd := Vector3(sin(head.rotation.y), 0, cos(head.rotation.y))
		Bolt.fire(g, global_position + Vector3(0, 1.0, 0) + fwd * 0.8, fwd * 7.0)
		g.sfx.play("shoot")
	flash = max(0.0, flash - delta)
	parts["root"].visible = flash <= 0.0 or int(flash * 20.0) % 2 == 0


func take_hit(dmg: int, _dir: Vector3) -> void:
	hp -= dmg
	flash = 0.3
	g.sfx.play("hit")
	if hp <= 0:
		Fx.burst(g, global_position + Vector3(0, 1.0, 0), Color(0.5, 0.48, 0.55), 18, 5.0, 0.22)
		g.sfx.play("break")
		queue_free()
