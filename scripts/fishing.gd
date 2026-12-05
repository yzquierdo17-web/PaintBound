class_name Fishing
extends Node3D
## Old Reel's fishing minigame. Cast toward the water, wait for the bobber to dip,
## then press A the moment the "!" appears.

var bobber: Node3D
var mark: Label3D
var t := 0.0
var bite_at := 0.0
var phase := "cast"   # cast, wait, bite, done
var size_cm := 0

@onready var g: Game = Game.inst


static func start(gm: Game) -> void:
	var f := Fishing.new()
	gm.add_child(f)


func _ready() -> void:
	g.state = "fishing"
	var p := g.player
	# face the nearest water
	var best := Vector3.ZERO
	var bd := 99.0
	for c in g.water_cells:
		var cp := g.cell_center(c)
		var dd := cp.distance_to(p.global_position)
		if dd < bd and dd > 1.5:
			bd = dd
			best = cp
	var dir := best - p.global_position
	dir.y = 0
	p.facing = dir.normalized()
	p.model.rotation.y = atan2(p.facing.x, p.facing.z)
	bobber = Node3D.new()
	add_child(bobber)
	Models.part(bobber, Models.sphere(0.13, 10, 6), Models.mat(Color(1.0, 0.25, 0.25)), Vector3(0, 0.05, 0))
	Models.part(bobber, Models.sphere(0.12, 10, 6), Models.mat(Color.WHITE), Vector3(0, -0.05, 0))
	bobber.global_position = best + Vector3(randf_range(-0.4, 0.4), -0.22, randf_range(-0.4, 0.4))
	mark = Label3D.new()
	mark.text = "!"
	mark.font_size = 160
	mark.modulate = Color(1.0, 0.9, 0.3)
	mark.outline_size = 24
	mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	mark.no_depth_test = true
	mark.visible = false
	add_child(mark)
	mark.global_position = p.global_position + Vector3(0, 2.6, 0)
	bite_at = randf_range(1.8, 5.5)
	g.sfx.play("splash", 0.2, -8.0)
	g.hud.toast("Waiting for a bite... (press A when you see '!')", 2.0)
	phase = "wait"


func _process(delta: float) -> void:
	t += delta
	match phase:
		"wait":
			bobber.position.y = sin(t * 3.0) * 0.03 - 0.22 + bobber.position.y * 0.0
			if Input.is_action_just_pressed("attack") and t > 0.5:
				_finish(0, "Too early! The fish swam off.")
			elif t >= bite_at:
				phase = "bite"
				t = 0.0
				mark.visible = true
				g.sfx.play("lock", 0.0, 0.0)
				g.rumble(0.4, 0.6, 0.2)
				Fx.burst(g, bobber.global_position, Color(0.7, 0.9, 1.0), 6, 2.0, 0.08)
		"bite":
			bobber.global_position.y = g.ground_y(bobber.global_position) - 0.5
			if Input.is_action_just_pressed("attack"):
				var quick := 1.0 - t / 0.7
				size_cm = int(clamp(randf_range(18.0, 45.0) + quick * randf_range(0.0, 35.0), 15.0, 72.0))
				g.sfx.play("splash", 0.0, -4.0)
				Fx.burst(g, bobber.global_position, Color(0.7, 0.9, 1.0), 14, 3.5, 0.1)
				_finish(size_cm, "")
			elif t > 0.7:
				_finish(0, "")


func _finish(cm: int, msg: String) -> void:
	phase = "done"
	if msg != "":
		g.hud.toast(msg, 1.5)
	g.state = "play"
	Story.fish_result(g, cm)
	queue_free()
