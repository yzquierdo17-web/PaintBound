class_name Arrow
extends Node3D
## Paint arrow (hero) or imp arrow (hostile). Hero arrows hit enemies and eye switches.

var vel := Vector3.ZERO
var hostile := false
var life := 2.5
var hit_radius := 0.3
var stuck := -1.0

@onready var g: Game = Game.inst


static func fire(parent: Node, pos: Vector3, v: Vector3, is_hostile: bool) -> void:
	var a := Arrow.new()
	a.vel = v
	a.hostile = is_hostile
	parent.add_child(a)
	a.global_position = pos
	a.look_at(pos + v, Vector3.UP)
	a.rotate_object_local(Vector3.UP, PI)


func _ready() -> void:
	add_child(Models.arrow(hostile))
	if hostile:
		add_to_group("hittable")


func _physics_process(delta: float) -> void:
	if not g.is_playing():
		return
	if stuck >= 0.0:
		stuck += delta
		if stuck > 0.6:
			queue_free()
		return
	global_position += vel * delta
	life -= delta
	var c := g.cell_of(global_position)
	if not hostile:
		for ez in get_tree().get_nodes_in_group("easel"):
			if Vector2(ez.global_position.x - global_position.x, ez.global_position.z - global_position.z).length() < 1.0:
				ez.take_hit(1, vel.normalized())
				queue_free()
				return
		for e in get_tree().get_nodes_in_group("eye_switch"):
			if e.hits(global_position):
				e.trigger()
				queue_free()
				return
	if life <= 0.0 or g.is_solid(c):
		stuck = 0.0
		g.sfx.play("clink", 0.2, -12.0)
		return
	var flat := Vector3(global_position.x, 0, global_position.z)
	if hostile:
		var p := g.player
		if Vector3(p.global_position.x, 0, p.global_position.z).distance_to(flat) < 0.5 and p.can_be_hit():
			p.hurt(1, global_position)
			queue_free()
	else:
		for e in get_tree().get_nodes_in_group("enemy"):
			if not is_instance_valid(e):
				continue
			var ep := Vector3(e.global_position.x, 0, e.global_position.z)
			var r: float = e.get("hit_radius") if e.get("hit_radius") != null else 0.5
			if ep.distance_to(flat) < r + 0.3:
				if e.has_method("arrow_hit"):
					e.arrow_hit(vel.normalized())
				else:
					e.take_hit(1, vel.normalized())
				queue_free()
				return


## Hostile arrows can be knocked away with the sword.
func take_hit(_dmg: int, _dir: Vector3) -> void:
	Fx.burst(g, global_position, Color(1.0, 0.6, 0.4), 5, 2.0, 0.06)
	g.sfx.play("clink", 0.1)
	queue_free()
