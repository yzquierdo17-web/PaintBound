class_name Brazier
extends StaticBody3D
## An unlit brazier. Light it with a fire arrow. When every brazier with the same id
## burns, its bars open.

var cell := Vector2i.ZERO
var switch_id := ""
var lit := false
var flame: Node3D


func _ready() -> void:
	add_to_group("brazier")
	collision_layer = 1
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = 0.6
	sh.height = 3.0
	cs.shape = sh
	cs.position.y = 1.5
	add_child(cs)
	var iron := Models.mat(Color(0.3, 0.3, 0.38))
	Models.part(self, Models.cyl(0.2, 0.3, 1.0, 8), iron, Vector3(0, 0.5, 0))
	Models.part(self, Models.cyl(0.55, 0.3, 0.35, 10), iron, Vector3(0, 1.15, 0))
	Models.part(self, Models.cyl(0.45, 0.45, 0.05, 10), Models.mat(Color(0.15, 0.15, 0.2)), Vector3(0, 1.32, 0))
	flame = Node3D.new()
	flame.position.y = 1.5
	add_child(flame)
	Models.part(flame, Models.sphere(0.3, 8, 5), Models.mat(Color(1.0, 0.55, 0.15), 4.0, false), Vector3.ZERO, Vector3.ZERO, Vector3(1, 1.6, 1))
	Models.part(flame, Models.sphere(0.18, 8, 5), Models.mat(Color(1.0, 0.9, 0.4), 4.0, false), Vector3(0, 0.1, 0), Vector3.ZERO, Vector3(1, 1.5, 1))
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.6, 0.3)
	l.light_energy = 2.0
	l.omni_range = 7.0
	flame.add_child(l)
	flame.visible = lit


func light() -> void:
	if lit:
		return
	lit = true
	flame.visible = true
	var g := Game.inst
	g.sfx.play("fire", 0.0)
	Fx.burst(g, global_position + Vector3(0, 1.5, 0), Color(1.0, 0.6, 0.2), 14, 3.0, 0.1)
	var all := true
	for b in get_tree().get_nodes_in_group("brazier"):
		if b.switch_id == switch_id and not b.lit:
			all = false
	if all and switch_id != "" and not Session.marked(g.level_id, cell):
		Session.mark(g.level_id, cell)
		g.trigger_switch(switch_id, cell)


func _process(delta: float) -> void:
	if lit:
		flame.scale = Vector3.ONE * (1.0 + sin(Time.get_ticks_msec() * 0.02 + cell.x) * 0.08)
