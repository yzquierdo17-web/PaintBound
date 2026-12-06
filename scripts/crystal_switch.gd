class_name CrystalSwitch
extends StaticBody3D
## A floating crystal switch. Hit it with the sword, an arrow or the Paint Ring
## (from across a gap!) to trigger its switch.

var cell := Vector2i.ZERO
var switch_id := ""
var done := false
var gem: MeshInstance3D
var hit_radius := 0.5
var _t := 0.0


func _ready() -> void:
	add_to_group("crystal")
	add_to_group("hittable")
	add_to_group("eye_switch")
	collision_layer = 1
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = 0.6
	sh.height = 2.0
	cs.shape = sh
	cs.position.y = 1.0
	add_child(cs)
	Models.part(self, Models.cyl(0.5, 0.6, 0.4, 8), Models.mat(Color(0.4, 0.38, 0.45)), Vector3(0, 0.2, 0))
	gem = Models.part(self, Models.sphere(0.4, 6, 3), Models.mat(Color(0.95, 0.5, 0.3), 1.5), Vector3(0, 1.3, 0), Vector3.ZERO, Vector3(0.8, 1.3, 0.8))
	if done:
		_set_done()


func _process(delta: float) -> void:
	_t += delta
	gem.position.y = 1.3 + sin(_t * 2.5) * 0.1
	gem.rotation.y += delta * (0.5 if done else 2.0)


func hits(p: Vector3) -> bool:
	return Game.inst.cell_of(p) == cell


func trigger() -> void:
	strike()


func take_hit(_dmg: int, _dir: Vector3) -> void:
	strike()


func strike() -> void:
	if done:
		return
	done = true
	_set_done()
	var g := Game.inst
	Fx.burst(g, gem.global_position, Color(0.4, 0.9, 1.0), 14, 3.0, 0.1)
	Session.mark(g.level_id, cell)
	# every crystal sharing this switch must be lit
	for c in get_tree().get_nodes_in_group("crystal"):
		if c.switch_id == switch_id and not c.done:
			g.sfx.play("select", 0.0)
			g.hud.toast("One crystal lit... are there others?", 1.5)
			return
	g.trigger_switch(switch_id, cell)


func _set_done() -> void:
	gem.material_override = Models.mat(Color(0.4, 0.85, 1.0), 1.5)
