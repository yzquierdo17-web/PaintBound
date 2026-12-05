class_name Door
extends StaticBody3D
## Locked door (small key) or sealed boss door (boss key). Opens when the hero walks into it.

var cell := Vector2i.ZERO
var boss_door := false
var model: Node3D
var opening := -1.0
var _area: Area3D

@onready var g: Game = Game.inst


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var horizontal_corridor := not g.is_solid(cell + Vector2i(1, 0)) or not g.is_solid(cell + Vector2i(-1, 0))
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(Game.S, 3.0, Game.S)
	cs.shape = sh
	cs.position.y = 1.5
	add_child(cs)
	model = Node3D.new()
	add_child(model)
	if horizontal_corridor:
		model.rotation.y = PI / 2
	var wood := Color(0.45, 0.28, 0.15)
	var iron := Color(0.25, 0.25, 0.3)
	if boss_door:
		Models.part(model, Models.box(Vector3(2.0, 2.2, 0.5)), Models.mat(Color(0.35, 0.3, 0.4)), Vector3(0, 1.1, 0))
		Models.part(model, Models.box(Vector3(1.6, 1.8, 0.6)), Models.mat(Color(0.5, 0.18, 0.2)), Vector3(0, 1.0, 0))
		Models.part(model, Models.sphere(0.25, 8, 4), Models.mat(Color(1.0, 0.25, 0.2), 2.0), Vector3(0, 1.3, 0.32))
		for x in [-0.55, 0.55]:
			Models.part(model, Models.box(Vector3(0.12, 1.8, 0.7)), Models.mat(Color(0.9, 0.7, 0.25), 0.3), Vector3(x, 1.0, 0))
	else:
		Models.part(model, Models.box(Vector3(2.0, 1.9, 0.4)), Models.mat(wood), Vector3(0, 0.95, 0))
		for y in [0.4, 1.5]:
			Models.part(model, Models.box(Vector3(2.0, 0.14, 0.5)), Models.mat(iron), Vector3(0, y, 0))
		Models.part(model, Models.box(Vector3(0.36, 0.42, 0.2)), Models.mat(Color(0.95, 0.75, 0.25), 0.4), Vector3(0, 0.95, 0.3))
		Models.part(model, Models.box(Vector3(0.08, 0.16, 0.1)), Models.mat(Color(0.1, 0.08, 0.05)), Vector3(0, 0.9, 0.42))
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var acs := CollisionShape3D.new()
	var ash := BoxShape3D.new()
	ash.size = Vector3(Game.S + 0.6, 2.0, Game.S + 0.6)
	acs.shape = ash
	acs.position.y = 1.0
	area.add_child(acs)
	add_child(area)
	_area = area


func open() -> void:
	opening = 0.0
	for c in get_children():
		if c is CollisionShape3D:
			c.queue_free()
	Fx.burst(g, global_position + Vector3(0, 1.0, 0), Color(0.6, 0.5, 0.4), 16, 4.0, 0.2)


func _process(delta: float) -> void:
	if opening < 0.0 and g.is_playing():
		for b in _area.get_overlapping_bodies():
			if b is Player:
				g.try_open_door(self)
	if opening >= 0.0:
		opening += delta
		model.position.y = -opening * 2.5
		if opening > 1.0:
			queue_free()
