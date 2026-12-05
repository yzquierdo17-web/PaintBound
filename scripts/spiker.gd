class_name Spiker
extends Node3D
## Rolling spiked ball. The sword just bounces off - stun it with the grapple brush
## or a bomb, then strike while its spikes are pulled in.

var hp := 2
var hit_radius := 0.6
var dir := Vector3.ZERO
var stunned := 0.0
var flash := 0.0
var rig: Dictionary
var speed := 4.0

@onready var g: Game = Game.inst


func _ready() -> void:
	add_to_group("hittable")
	add_to_group("enemy")
	rig = Monsters.spiker()
	add_child(rig["root"])
	var c := g.cell_of(global_position)
	var horiz := g.is_floor(c + Vector2i(1, 0)) or g.is_floor(c + Vector2i(-1, 0))
	dir = Vector3(1, 0, 0) if horiz else Vector3(0, 0, 1)


func _physics_process(delta: float) -> void:
	if not g.is_playing():
		return
	flash = max(0.0, flash - delta)
	rig["root"].visible = flash <= 0.0 or int(flash * 20.0) % 2 == 0
	var spikes: Node3D = rig["spikes"]
	if stunned > 0.0:
		stunned -= delta
		spikes.scale = spikes.scale.lerp(Vector3.ONE * 0.3, 10.0 * delta)
		rig["ball"].rotation.z = sin(stunned * 25.0) * 0.15
		return
	spikes.scale = spikes.scale.lerp(Vector3.ONE, 10.0 * delta)
	var nxt := global_position + dir * speed * delta
	var ahead := g.cell_of(nxt + dir * 0.6)
	if not g.is_floor(ahead) or g.raw_at(ahead) == "&":
		dir = -dir
	else:
		global_position = nxt
		global_position.y = g.ground_y(global_position)
	rig["ball"].rotate(Vector3(dir.z, 0, -dir.x).normalized(), speed * delta / 0.55)
	var p := g.player
	var pd := p.global_position - global_position
	pd.y = 0
	if pd.length() < 1.0:
		p.hurt(2, global_position)


func stun(t: float) -> void:
	stunned = maxf(t, 3.0)
	g.sfx.play("hit", 0.0)


func take_hit(dmg: int, d: Vector3) -> void:
	if stunned <= 0.0:
		g.sfx.play("clang", 0.1)
		Fx.burst(g, global_position + Vector3(0, 0.6, 0), Color(1, 0.95, 0.7), 6, 3.0, 0.06)
		g.player.knock = -d * 8.0
		return
	hp -= dmg
	flash = 0.3
	g.sfx.play("hit")
	if hp <= 0:
		Fx.burst(g, global_position + Vector3(0, 0.5, 0), Color(0.5, 0.45, 0.6), 16, 4.0)
		Pickup.drop_random(g, global_position)
		queue_free()


func arrow_hit(d: Vector3) -> void:
	take_hit(1, d)


func blast_hit(_d: Vector3) -> void:
	stun(3.0)
