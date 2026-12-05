class_name Fx
extends Node3D
## Cheap CPU particle burst made of little cubes (works the same on every phone).

var parts: Array = []
var life := 0.0
var max_life := 0.7


static func burst(parent: Node, pos: Vector3, color: Color, count := 10, speed := 4.0, size := 0.14) -> void:
	var f := Fx.new()
	parent.add_child(f)
	f.global_position = pos
	var m := Models.mat(color, 0.4, false)
	var mesh := Models.box(Vector3.ONE * size)
	for i in count:
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f.add_child(mi)
		var dir := Vector3(randf_range(-1, 1), randf_range(0.4, 1.4), randf_range(-1, 1)).normalized()
		f.parts.append([mi, dir * speed * randf_range(0.5, 1.0), Vector3(randf(), randf(), randf()) * 8.0])


## Expanding flat ring (boss slam shockwave, merge flash).
static func ring(parent: Node, pos: Vector3, color: Color, radius: float, time := 0.4) -> void:
	var f := Fx.new()
	parent.add_child(f)
	f.global_position = pos + Vector3(0, 0.05, 0)
	f.max_life = time
	var t := TorusMesh.new()
	t.inner_radius = 0.85
	t.outer_radius = 1.0
	t.rings = 24
	t.ring_segments = 4
	var mi := MeshInstance3D.new()
	mi.mesh = t
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.add_child(mi)
	f.parts.append([mi, Vector3.ZERO, Vector3.ZERO, radius, m])


func _process(delta: float) -> void:
	life += delta
	var k := life / max_life
	for p in parts:
		var mi: MeshInstance3D = p[0]
		if p.size() > 3:
			var r: float = lerp(0.2, p[3], ease(k, 0.4))
			mi.scale = Vector3(r, 1.0, r)
			var m: StandardMaterial3D = p[4]
			m.albedo_color.a = 1.0 - k
			continue
		p[1].y -= 14.0 * delta
		mi.position += p[1] * delta
		mi.rotation += p[2] * delta
		mi.scale = Vector3.ONE * max(0.01, 1.0 - k)
	if life >= max_life:
		queue_free()
