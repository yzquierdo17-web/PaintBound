class_name SignPost
extends StaticBody3D
## Wooden sign; its text shows in the HUD while the hero stands near it.


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.0, 1.4, 0.3)
	cs.shape = sh
	cs.position.y = 0.7
	add_child(cs)
	var wood := Models.mat(Color(0.55, 0.36, 0.2))
	Models.part(self, Models.box(Vector3(0.14, 1.0, 0.14)), wood, Vector3(0, 0.5, 0))
	Models.part(self, Models.box(Vector3(1.0, 0.6, 0.1)), wood, Vector3(0, 1.05, 0.05), Vector3(-0.35, 0, 0))
	Models.part(self, Models.box(Vector3(0.7, 0.08, 0.02)), Models.mat(Color(0.2, 0.12, 0.06)), Vector3(0, 1.12, 0.12), Vector3(-0.35, 0, 0))
	Models.part(self, Models.box(Vector3(0.5, 0.08, 0.02)), Models.mat(Color(0.2, 0.12, 0.06)), Vector3(0, 0.98, 0.16), Vector3(-0.35, 0, 0))
