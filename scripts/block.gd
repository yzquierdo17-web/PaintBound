class_name Block
extends StaticBody3D
## A heavy stone block. Push against it for a moment to slide it one cell.

var cell := Vector2i.ZERO
var under := "."
var push_t := 0.0
var sliding := false

@onready var g: Game = Game.inst


func _ready() -> void:
	add_to_group("block")
	collision_layer = 1
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.9, 1.8, 1.9)
	cs.shape = sh
	cs.position.y = 0.9
	add_child(cs)
	var stone := Models.mat(Color(0.55, 0.5, 0.62))
	Models.part(self, Models.box(Vector3(1.9, 1.7, 1.9)), stone, Vector3(0, 0.85, 0))
	Models.part(self, Models.box(Vector3(1.4, 0.1, 1.4)), Models.mat(Color(0.75, 0.5, 1.0), 0.6, false), Vector3(0, 1.72, 0))
	for d in [Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
		var face := Models.part(self, Models.box(Vector3(0.9, 0.9, 0.04)), Models.mat(Color(0.45, 0.4, 0.52)), d * 0.96 + Vector3(0, 0.85, 0))
		face.rotation.y = atan2(d.x, d.z)


func _physics_process(delta: float) -> void:
	if sliding or not g.is_playing():
		return
	var p := g.player
	if p.st != Player.St.NORMAL or p.carrying:
		push_t = 0.0
		return
	var mv := p.get_move()
	var to := global_position - p.global_position
	to.y = 0
	var dir := Vector2i.ZERO
	if abs(to.x) > abs(to.z):
		dir = Vector2i(int(sign(to.x)), 0)
	else:
		dir = Vector2i(0, int(sign(to.z)))
	var axis := Vector2(dir)
	var lateral: float = abs(Vector2(to.x, to.z).dot(Vector2(-axis.y, axis.x)))
	if mv.length() > 0.5 and mv.normalized().dot(axis) > 0.8 and to.length() < 1.55 and lateral < 0.75:
		push_t += delta
		if push_t > 0.45:
			push_t = 0.0
			_try_slide(dir)
	else:
		push_t = 0.0


func _try_slide(dir: Vector2i) -> void:
	var dest := cell + dir
	if not g.is_floor(dest) or g.raw_at(dest) == "\"":
		return
	for n in get_tree().get_nodes_in_group("hittable"):
		if is_instance_valid(n) and g.cell_of(n.global_position) == dest:
			return
	g.set_cell(cell, under)
	under = g.raw_at(dest)
	g.set_cell(dest, "&")
	cell = dest
	sliding = true
	g.sfx.play("push", 0.0)
	var tw := create_tween()
	var on_ice := under == "!"
	tw.tween_property(self, "global_position", g.cell_center(dest), 0.18 if on_ice else 0.4).set_trans(Tween.TRANS_LINEAR if on_ice else Tween.TRANS_SINE)
	tw.tween_callback(func():
		sliding = false
		# blocks keep gliding across ice until something stops them
		if on_ice:
			_try_slide(dir))
