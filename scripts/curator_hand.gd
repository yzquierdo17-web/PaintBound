class_name CuratorHand
extends Node3D
## The Curator's giant white glove. It shadows Rook, then slams down. While it's stuck
## on the floor, pound it with the FORGE HAMMER to stagger the Curator.

var owner_boss: Curator
var st := 0          # 0 hover, 1 drop, 2 stuck, 3 lift
var st_t := 0.0
var slams := 0
var hit_radius := 1.4
var model: Node3D
var shadow: MeshInstance3D

@onready var g: Game = Game.inst


func _ready() -> void:
	add_to_group("hittable")
	model = Node3D.new()
	add_child(model)
	var glove := Models.mat(Color(0.97, 0.96, 0.92), 0.2)
	Models.part(model, Models.box(Vector3(1.9, 0.5, 1.7)), glove, Vector3(0, 0.3, 0))
	for i in 4:
		Models.part(model, Models.capsule(0.2, 1.1), glove, Vector3(-0.7 + i * 0.47, 0.3, 1.3), Vector3(PI / 2, 0, 0))
	Models.part(model, Models.capsule(0.22, 0.9), glove, Vector3(1.15, 0.3, 0.3), Vector3(PI / 2, -0.7, 0))
	Models.part(model, Models.cyl(0.8, 0.9, 0.6, 10), Models.mat(Color(0.85, 0.7, 0.3), 0.4), Vector3(0, 0.3, -1.1), Vector3(PI / 2, 0, 0))
	shadow = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.4
	cm.bottom_radius = 1.4
	cm.height = 0.02
	shadow.mesh = cm
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0, 0, 0, 0.45)
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.material_override = sm
	g.add_child(shadow)


func _exit_tree() -> void:
	if is_instance_valid(shadow):
		shadow.queue_free()


func _physics_process(delta: float) -> void:
	if not g.is_playing():
		return
	st_t += delta
	var p := g.player.global_position
	var gy := g.ground_y(global_position)
	match st:
		0:
			var goal := Vector3(p.x, gy + 5.0, p.z)
			global_position = global_position.lerp(goal, minf(1.0, 3.5 * delta))
			if st_t > 1.6:
				st = 1
				st_t = 0.0
				Foe.warn(g, self, -0.5)
		1:
			if st_t > 0.4:
				global_position.y = move_toward(global_position.y, gy + 0.05, 40.0 * delta)
				if global_position.y <= gy + 0.06:
					st = 2
					st_t = 0.0
					slams += 1
					g.add_shake(0.6)
					g.rumble(0.6, 1.0, 0.25)
					g.sfx.play("slam", 0.0, 3.0)
					Fx.ring(g, global_position, Color(1, 1, 1, 1), 3.0, 0.35)
					var pd := p - global_position
					pd.y = 0.0
					if pd.length() < 1.9:
						g.player.hurt(2, global_position)
		2:
			if st_t > 1.9:
				st = 3
				st_t = 0.0
		3:
			global_position.y = move_toward(global_position.y, gy + 5.0, 12.0 * delta)
			if st_t > 0.5:
				if slams >= 3:
					queue_free()
					return
				st = 0
				st_t = 0.0
	shadow.global_position = Vector3(global_position.x, gy + 0.03, global_position.z)
	var k := clampf(1.0 - (global_position.y - gy) / 6.0, 0.3, 1.0)
	shadow.scale = Vector3(k, 1, k)


func hammer_hit(_dir: Vector3) -> void:
	if st == 2 and owner_boss and is_instance_valid(owner_boss):
		g.sfx.play("break", 0.0)
		Fx.burst(g, global_position + Vector3(0, 0.5, 0), Color(1, 1, 1), 20, 5.0, 0.15)
		owner_boss.stagger()
		queue_free()


func take_hit(_dmg: int, _dir: Vector3) -> void:
	if st == 2:
		g.sfx.play("clink", 0.0)
		g.hud.toast("Too tough for a sword... try the hammer!", 1.2)


func blast_hit(d: Vector3) -> void:
	hammer_hit(d)
