class_name Inkbug
extends Foe
## Kamikaze ink beetle: scuttles at you and bursts like an ink bomb. Hit it to flip it
## (its fuse lights) and knock it toward other enemies or cracked walls.

var rig: Dictionary
var fuse := -1.0


func _ready() -> void:
	hp = 1
	hit_radius = 0.5
	setup_body(0.35, 0.6)
	rig = Monsters.inkbug()
	model = rig["root"]
	add_child(model)


func _physics_process(delta: float) -> void:
	if not foe_tick(delta):
		return
	var to := to_player()
	var d := to.length()
	if fuse >= 0.0:
		fuse += delta
		var on := sin(fuse * lerp(10.0, 40.0, fuse)) > 0.0
		rig["fuse"].scale = Vector3.ONE * (2.0 if on else 1.0)
		model.scale = Vector3.ONE * (1.0 + fuse * 0.25)
		move_dir(Vector3.ZERO, 0.0, delta)
		if fuse >= 1.1:
			g.blast(global_position, 2.3)
			queue_free()
		return
	var dir := Vector3.ZERO
	if d < 8.0 and player_target_ok():
		dir = to / maxf(d, 0.01)
		model.rotation.y = lerp_angle(model.rotation.y, atan2(to.x, to.z), 10.0 * delta)
	move_dir(dir, 3.3, delta)
	rig["body"].position.y = abs(sin(Time.get_ticks_msec() * 0.03)) * 0.04
	if d < 1.5:
		fuse = 0.0
		g.sfx.play("charged", 0.2, -4.0)


func take_hit(_dmg: int, dir: Vector3) -> void:
	knock = dir * 14.0
	if fuse < 0.0:
		fuse = 0.0
		model.rotation.z = PI
		g.sfx.play("hit")


func blast_hit(dir: Vector3) -> void:
	take_hit(1, dir)
	fuse = max(fuse, 0.9)
