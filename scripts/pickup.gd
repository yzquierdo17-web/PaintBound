class_name Pickup
extends Node3D
## Bobbing, spinning collectible.
## heart, coin, coin5, arrows, bomb_drop, key, bosskey, heart_container, sunstone, moonstone

var kind := "heart"
var model: Node3D
var mark_cell := Vector2i(-1, -1)
var _t := 0.0
var _delay := 0.3
var _life := -1.0

@onready var g: Game = Game.inst


static func spawn(parent: Node, k: String, pos: Vector3) -> Pickup:
	var p := Pickup.new()
	p.kind = k
	parent.add_child(p)
	p.global_position = Vector3(pos.x, Game.inst.ground_y(pos), pos.z)
	return p


## Random loot from enemies, pots and grass.
static func drop_random(gm: Game, pos: Vector3) -> void:
	var r := randf()
	var p: Pickup = null
	if r < 0.3:
		p = spawn(gm, "coin", pos)
	elif r < 0.4:
		p = spawn(gm, "coin5", pos)
	elif r < 0.52 and gm.player.hp < gm.player.max_hp:
		p = spawn(gm, "heart", pos)
	elif r < 0.62 and Session.has_item("bow"):
		p = spawn(gm, "arrows", pos)
	elif r < 0.68 and Session.has_item("bombs"):
		p = spawn(gm, "bomb_drop", pos)
	if p:
		p._life = 12.0


func _ready() -> void:
	add_to_group("pickup")
	match kind:
		"heart":
			model = Models.heart()
		"key":
			model = Models.key(false)
		"bosskey":
			model = Models.key(true)
		"coin":
			model = Models.gem(Color(0.35, 0.9, 0.45))
		"coin5":
			model = Models.gem(Color(0.3, 0.6, 1.0), 1.3)
		"arrows":
			model = Node3D.new()
			for i in 3:
				var a := Models.arrow(false)
				a.position.x = (i - 1) * 0.1
				a.rotation.x = -PI / 2
				model.add_child(a)
		"bomb_drop":
			model = Models.bomb()["root"]
			model.scale = Vector3.ONE * 0.7
		"heart_container":
			model = Models.heart()
			model.scale = Vector3.ONE * 1.8
		"moonstone":
			model = Models.moonstone()
		"hue":
			model = Models.hue()
		"prism":
			model = Models.hue()
			model.scale = Vector3.ONE * 2.0
		"heart_piece":
			model = Models.heart()
			model.scale = Vector3(1.3, 1.3, 0.6)
		"ochre", "crimson":
			model = Node3D.new()
			var col := Color(0.95, 0.68, 0.25) if kind == "ochre" else Color(0.9, 0.15, 0.2)
			Models.part(model, Models.cyl(0.3, 0.36, 0.5, 10), Models.mat(Color(0.9, 0.9, 0.95, 1.0), 0.2), Vector3(0, 0, 0))
			Models.part(model, Models.sphere(0.32, 10, 6), Models.mat(col, 2.0, false), Vector3(0, 0.25, 0))
			Models.part(model, Models.cyl(0.12, 0.12, 0.2, 8), Models.mat(Color(0.5, 0.35, 0.2)), Vector3(0, 0.45, 0))
			model.scale = Vector3.ONE * 1.8
		_:
			model = Models.sunstone()
	add_child(model)
	model.position.y = 0.7


func _process(delta: float) -> void:
	_t += delta
	_delay -= delta
	var big := kind in ["sunstone", "moonstone", "heart_container", "ochre", "crimson"]
	if kind == "hue":
		model.rotation.x += delta * 1.3
	model.position.y = 0.7 + sin(_t * 3.0) * 0.12 + (0.6 if big else 0.0)
	model.rotation.y += delta * 2.0
	if _life > 0.0:
		_life -= delta
		model.visible = _life > 3.0 or int(_life * 8.0) % 2 == 0
		if _life <= 0.0:
			queue_free()
			return
	if not g.is_playing() or _delay > 0.0:
		return
	var p := g.player
	var a := Vector3(p.global_position.x, 0, p.global_position.z)
	if a.distance_to(global_position) < 1.0 and p.st != Player.St.FALL:
		if kind == "heart" and p.hp >= p.max_hp:
			return
		if mark_cell.x >= 0:
			Session.mark(g.level_id, mark_cell)
		Fx.burst(g, global_position + Vector3(0, 0.8, 0), Color(1.0, 0.9, 0.5), 10, 3.0, 0.1)
		queue_free()
		g.collect(kind)
