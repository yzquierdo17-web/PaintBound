class_name Actors
## Anime-style character builder (chibi proportions, big eyes) shared by the hero,
## villagers and dialogue portraits, plus the new enemy models.

const ROOK := {
	"name": "Rook", "style": "spiky", "hair": Color(0.95, 0.5, 0.2), "hair_dark": Color(0.7, 0.3, 0.12),
	"iris": Color(0.15, 0.6, 0.8), "outfit": Color(0.18, 0.42, 0.85), "trim": Color(0.95, 0.93, 0.88),
	"scarf": Color(0.9, 0.18, 0.22), "sword": true, "shield": true,
	"gloves": Color(0.5, 0.33, 0.2), "boots": Color(0.38, 0.24, 0.14),
}
const MIRA := {
	"name": "Mira", "style": "twintail", "hair": Color(0.88, 0.36, 0.66), "hair_dark": Color(0.62, 0.2, 0.5),
	"iris": Color(0.95, 0.7, 0.2), "outfit": Color(0.55, 0.2, 0.5), "trim": Color(1.0, 0.9, 0.95),
	"scarf": Color(0.98, 0.85, 0.3), "brush": true, "ribbon": Color(0.98, 0.85, 0.3),
}
const BRUSHWICK := {
	"name": "Brushwick", "style": "elder", "hair": Color(0.93, 0.93, 0.95), "hair_dark": Color(0.75, 0.75, 0.8),
	"iris": Color(0.35, 0.45, 0.3), "outfit": Color(0.45, 0.32, 0.2), "trim": Color(0.95, 0.9, 0.8),
	"apron": Color(0.32, 0.58, 0.38), "beard": true, "glasses": true, "beret": Color(0.25, 0.3, 0.62), "eye_size": 0.7,
}
const TIBBS := {
	"name": "Tibbs", "style": "kid", "hair": Color(0.45, 0.28, 0.16), "hair_dark": Color(0.3, 0.18, 0.1),
	"iris": Color(0.3, 0.7, 0.35), "outfit": Color(0.95, 0.6, 0.2), "trim": Color(0.98, 0.95, 0.85),
	"scale": 0.85, "freckles": true,
}
const SABLE := {
	"name": "Gran Sable", "style": "bun", "hair": Color(0.7, 0.7, 0.76), "hair_dark": Color(0.55, 0.55, 0.62),
	"iris": Color(0.5, 0.4, 0.7), "outfit": Color(0.42, 0.3, 0.55), "trim": Color(0.92, 0.88, 0.95),
	"scarf": Color(0.75, 0.55, 0.85), "glasses": true, "eye_size": 0.75,
}

const HOLLIS := {
	"name": "Hollis", "style": "farmer", "hair": Color(0.55, 0.35, 0.2), "hair_dark": Color(0.4, 0.25, 0.14),
	"iris": Color(0.35, 0.55, 0.25), "outfit": Color(0.3, 0.45, 0.75), "trim": Color(0.95, 0.88, 0.7),
	"apron": Color(0.28, 0.4, 0.68), "beard": true, "scale": 1.05,
}

const JUNIPER := {
	"name": "Juniper", "style": "witch", "hair": Color(0.35, 0.75, 0.55), "hair_dark": Color(0.2, 0.5, 0.38),
	"iris": Color(0.75, 0.35, 0.9), "outfit": Color(0.35, 0.22, 0.5), "trim": Color(0.95, 0.85, 0.4),
	"hat": Color(0.28, 0.18, 0.42),
}
const REEL := {
	"name": "Old Reel", "style": "fisher", "hair": Color(0.85, 0.85, 0.88), "hair_dark": Color(0.65, 0.65, 0.7),
	"iris": Color(0.3, 0.45, 0.6), "outfit": Color(0.98, 0.82, 0.25), "trim": Color(0.3, 0.35, 0.5),
	"beard": true, "eye_size": 0.7,
}
const KIKI := {
	"name": "Kiki", "style": "cat", "hair": Color(0.25, 0.22, 0.3), "hair_dark": Color(0.15, 0.12, 0.2),
	"iris": Color(0.95, 0.75, 0.2), "outfit": Color(0.9, 0.45, 0.3), "trim": Color(0.98, 0.94, 0.85),
	"scarf": Color(0.3, 0.55, 0.85),
}
const DASH := {
	"name": "Dash", "style": "mail", "hair": Color(0.3, 0.2, 0.15), "hair_dark": Color(0.2, 0.12, 0.08),
	"iris": Color(0.4, 0.3, 0.2), "outfit": Color(0.25, 0.4, 0.75), "trim": Color(0.95, 0.8, 0.3),
}
const LYLE := {
	"name": "Lyle", "style": "spiky", "hair": Color(0.3, 0.55, 0.35), "hair_dark": Color(0.18, 0.38, 0.22),
	"iris": Color(0.6, 0.45, 0.2), "outfit": Color(0.35, 0.5, 0.3), "trim": Color(0.85, 0.75, 0.5),
	"scarf": Color(0.75, 0.55, 0.3),
}
const YUKI := {
	"name": "Yuki", "style": "kid", "hair": Color(0.85, 0.9, 1.0), "hair_dark": Color(0.6, 0.7, 0.85),
	"iris": Color(0.3, 0.55, 0.95), "outfit": Color(0.9, 0.35, 0.45), "trim": Color(1, 1, 1),
	"scarf": Color(0.95, 0.95, 1.0), "scale": 0.85,
}
const FJELL := {
	"name": "Fjell", "style": "fisher", "hair": Color(0.9, 0.9, 0.92), "hair_dark": Color(0.7, 0.7, 0.75),
	"iris": Color(0.3, 0.45, 0.6), "outfit": Color(0.45, 0.32, 0.25), "trim": Color(0.95, 0.95, 1.0),
	"beard": true, "eye_size": 0.7, "scale": 1.1,
}
const ROOK_PRISM := {
	"name": "Rook", "style": "spiky", "hair": Color(0.95, 0.5, 0.2), "hair_dark": Color(0.7, 0.3, 0.12),
	"iris": Color(0.15, 0.6, 0.8), "outfit": Color(0.95, 0.75, 0.25), "trim": Color(1.0, 1.0, 1.0),
	"scarf": Color(0.65, 0.35, 0.95), "sword": true, "shield": true,
}
const VAUN := {
	"name": "Vaun", "style": "spiky", "hair": Color(0.78, 0.78, 0.82), "hair_dark": Color(0.55, 0.55, 0.6),
	"iris": Color(0.5, 0.5, 0.55), "outfit": Color(0.3, 0.3, 0.34), "trim": Color(0.85, 0.85, 0.88),
	"scarf": Color(0.5, 0.5, 0.55),
}
const KESTREL := {
	"name": "Kestrel", "style": "twintail", "hair": Color(0.15, 0.2, 0.28), "hair_dark": Color(0.08, 0.1, 0.16),
	"iris": Color(0.95, 0.35, 0.3), "outfit": Color(0.18, 0.45, 0.48), "trim": Color(0.95, 0.85, 0.6),
	"scarf": Color(0.9, 0.3, 0.25), "ribbon": Color(0.9, 0.3, 0.25), "sword": true,
	"gloves": Color(0.12, 0.12, 0.16), "boots": Color(0.15, 0.15, 0.2),
}
const CURATOR := {
	"name": "The Curator", "style": "elder", "hair": Color(0.95, 0.95, 0.97), "hair_dark": Color(0.8, 0.8, 0.85),
	"iris": Color(0.85, 0.7, 0.3), "outfit": Color(0.92, 0.9, 0.86), "trim": Color(0.85, 0.7, 0.3),
	"apron": Color(0.3, 0.28, 0.35), "glasses": true, "eye_size": 0.7, "scale": 1.2,
}
const OMAR := {
	"name": "Omar", "style": "farmer", "hair": Color(0.2, 0.15, 0.12), "hair_dark": Color(0.12, 0.08, 0.06),
	"iris": Color(0.4, 0.3, 0.2), "outfit": Color(0.9, 0.75, 0.45), "trim": Color(0.75, 0.3, 0.25),
	"apron": Color(0.8, 0.45, 0.3), "beard": true,
}
const MOSS := {
	"name": "Marshal Moss", "style": "fisher", "hair": Color(0.55, 0.42, 0.3), "hair_dark": Color(0.4, 0.3, 0.2),
	"iris": Color(0.3, 0.5, 0.35), "outfit": Color(0.55, 0.38, 0.22), "trim": Color(1.0, 0.82, 0.3),
	"beard": true, "scale": 1.05,
}

const SKIN := Color(1.0, 0.86, 0.74)
const PANTS := Color(0.22, 0.2, 0.3)
const LEATHER := Color(0.4, 0.25, 0.14)
const GOLD := Color(1.0, 0.78, 0.25)
const STEEL := Color(0.88, 0.93, 1.0)


static func spec_for(id: String) -> Dictionary:
	match id:
		"rook":
			return ROOK
		"mira":
			return MIRA
		"brushwick":
			return BRUSHWICK
		"tibbs":
			return TIBBS
		"sable":
			return SABLE
		"hollis":
			return HOLLIS
		"juniper":
			return JUNIPER
		"reel":
			return REEL
		"kiki":
			return KIKI
		"dash":
			return DASH
		"vaun":
			return VAUN
		"lyle":
			return LYLE
		"yuki":
			return YUKI
		"fjell":
			return FJELL
		"mira_captive":
			return MIRA
		"kestrel":
			return KESTREL
		"curator":
			return CURATOR
		"omar":
			return OMAR
		"moss":
			return MOSS
	if id.begins_with("folk"):
		return folk(id)
	return ROOK


static func m(c: Color, e := 0.0, o := true) -> Material:
	return Models.mat(c, e, o)


## Builds a chibi anime character. Returns pivots for animation:
## root, body, head, sword (or null), arm_r, arm_l, legs [], eyes [], tails [], ahoge (or null)
static func character(spec: Dictionary) -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var outfit: Color = spec["outfit"]
	var trim: Color = spec["trim"]
	var style: String = spec["style"]
	# legs
	var legs := []
	for sx in [-0.09, 0.09]:
		var hip := Node3D.new()
		hip.position = Vector3(sx, 0.42, 0)
		body.add_child(hip)
		Models.part(hip, Models.capsule(0.075, 0.34), m(PANTS if style != "bun" else outfit.darkened(0.2)), Vector3(0, -0.16, 0))
		# boots: rounded toe, shaft and a folded cuff
		var boot: Color = spec.get("boots", LEATHER)
		Models.part(hip, Models.cyl(0.082, 0.078, 0.14, 10), m(boot), Vector3(0, -0.29, 0))
		Models.part(hip, Models.sphere(0.09, 10, 6), m(boot), Vector3(0, -0.36, 0.05), Vector3.ZERO, Vector3(0.95, 0.6, 1.45))
		Models.part(hip, Models.cyl(0.09, 0.09, 0.04, 10), m(boot.lightened(0.25), 0.0, false), Vector3(0, -0.215, 0))
		legs.append(hip)
	# torso: robes for the elders, a tunic for everyone else
	if style == "elder" or style == "bun":
		Models.part(body, Models.cyl(0.17, 0.3, 0.62, 12), m(outfit), Vector3(0, 0.55, 0))
		Models.part(body, Models.cyl(0.31, 0.32, 0.06, 12), m(trim), Vector3(0, 0.26, 0))
	else:
		Models.part(body, Models.cyl(0.15, 0.22, 0.4, 12), m(outfit), Vector3(0, 0.63, 0))
		Models.part(body, Models.cyl(0.235, 0.26, 0.08, 12), m(trim), Vector3(0, 0.44, 0))
		Models.part(body, Models.cyl(0.195, 0.2, 0.06, 12), m(LEATHER), Vector3(0, 0.55, 0))
		Models.part(body, Models.box(Vector3(0.09, 0.07, 0.04)), m(GOLD, 0.2), Vector3(0, 0.55, 0.2))
		Models.part(body, Models.box(Vector3(0.05, 0.3, 0.02)), m(trim), Vector3(0, 0.68, 0.17), Vector3(-0.15, 0, 0))
		# belt pouch and a little side bag strap
		Models.part(body, Models.box(Vector3(0.09, 0.09, 0.06)), m(LEATHER.lightened(0.1)), Vector3(-0.17, 0.52, 0.1), Vector3(0, 0.5, 0))
		Models.part(body, Models.box(Vector3(0.04, 0.02, 0.065)), m(GOLD, 0.2, false), Vector3(-0.17, 0.55, 0.13), Vector3(0, 0.5, 0))
	if spec.has("apron"):
		Models.part(body, Models.box(Vector3(0.32, 0.46, 0.04)), m(spec["apron"]), Vector3(0, 0.5, 0.25), Vector3(-0.12, 0, 0))
		Models.part(body, Models.box(Vector3(0.12, 0.1, 0.02)), m(spec["apron"].darkened(0.2)), Vector3(0.06, 0.45, 0.28), Vector3(-0.12, 0, 0))
	var tails := []
	if spec.has("scarf"):
		var sc: Color = spec["scarf"]
		Models.part(body, Models.cyl(0.17, 0.2, 0.11, 12), m(sc), Vector3(0, 0.84, 0))
		for tx in [-0.06, 0.07]:
			var tp := Node3D.new()
			tp.position = Vector3(tx, 0.86, -0.15)
			body.add_child(tp)
			Models.part(tp, Models.box(Vector3(0.11, 0.42, 0.04)), m(sc), Vector3(0, -0.2, 0), Vector3(0, 0, tx * 1.5))
			Models.part(tp, Models.box(Vector3(0.11, 0.04, 0.045)), m(trim), Vector3(tx * 0.3, -0.4, 0))
			tp.rotation.x = 0.4
			tails.append(tp)
	else:
		Models.part(body, Models.cyl(0.14, 0.17, 0.08, 12), m(trim), Vector3(0, 0.84, 0))
	# arms
	var arms := []
	for side in [-1.0, 1.0]:
		var sh := Node3D.new()
		sh.position = Vector3(side * 0.21, 0.8, 0)
		body.add_child(sh)
		Models.part(sh, Models.sphere(0.085), m(outfit), Vector3.ZERO)
		Models.part(sh, Models.capsule(0.06, 0.28), m(outfit), Vector3(side * 0.02, -0.13, 0), Vector3(0, 0, side * 0.15))
		Models.part(sh, Models.cyl(0.065, 0.065, 0.06, 10), m(trim), Vector3(side * 0.04, -0.24, 0), Vector3(0, 0, side * 0.15))
		var glove: Color = spec.get("gloves", SKIN)
		Models.part(sh, Models.sphere(0.06, 10, 6), m(glove), Vector3(side * 0.05, -0.31, 0), Vector3.ZERO, Vector3(0.9, 1.15, 0.85))
		Models.part(sh, Models.sphere(0.025, 6, 4), m(glove, 0.0, false), Vector3(side * 0.02, -0.29, 0.05))
		sh.rotation.z = side * 0.12
		arms.append(sh)
	var arm_r: Node3D = arms[0]
	var arm_l: Node3D = arms[1]
	if spec.get("sword", false):
		Models.part(arm_l, Models.sphere(0.11, 12, 6), m(STEEL.darkened(0.15), 0.1), Vector3(0.02, 0.03, 0), Vector3(0, 0, -0.3), Vector3(1.0, 0.6, 1.0))
		Models.part(arm_l, Models.cyl(0.112, 0.112, 0.025, 12), m(GOLD, 0.2, false), Vector3(0.02, 0.0, 0), Vector3(0, 0, -0.3))
	if spec.get("shield", false):
		var shield := Node3D.new()
		shield.position = Vector3(0.09, -0.3, 0.06)
		arm_l.add_child(shield)
		Models.part(shield, Models.cyl(0.2, 0.2, 0.05, 12), m(Color(0.25, 0.32, 0.6)), Vector3.ZERO, Vector3(0, 0, PI / 2))
		Models.part(shield, Models.cyl(0.22, 0.22, 0.035, 12), m(GOLD), Vector3(-0.01, 0, 0), Vector3(0, 0, PI / 2))
		Models.part(shield, Models.sphere(0.06), m(Color(0.9, 0.2, 0.3), 0.6), Vector3(0.035, 0, 0))
	if spec.get("brush", false):
		var br := Node3D.new()
		br.position = Vector3(-0.05, -0.3, 0.05)
		arm_r.add_child(br)
		Models.part(br, Models.cyl(0.03, 0.03, 0.9, 8), m(Color(0.55, 0.32, 0.18)), Vector3(0, 0.25, 0))
		Models.part(br, Models.cyl(0.05, 0.045, 0.08, 8), m(GOLD), Vector3(0, -0.22, 0))
		Models.part(br, Models.cyl(0.06, 0.0, 0.22, 8), m(spec["hair"]), Vector3(0, -0.37, 0), Vector3(PI, 0, 0))
	Models.part(body, Models.cyl(0.06, 0.07, 0.12, 10), m(SKIN.darkened(0.05)), Vector3(0, 0.93, 0.0))
	# head
	var head := Node3D.new()
	head.position = Vector3(0, 1.17, 0.01)
	body.add_child(head)
	Models.part(head, Models.sphere(0.34, 18, 10), m(SKIN), Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 0.94, 0.96))
	var eyes := []
	var es: float = spec.get("eye_size", 1.0)
	var hair: Color = spec["hair"]
	var hd: Color = spec["hair_dark"]
	for side in [-1.0, 1.0]:
		eyes.append(Models.anime_eye(head, Vector3(side * 0.13, -0.03, 0.285), side, spec["iris"], es))
		var brow := Models.box(Vector3(0.1, 0.014 if style != "elder" else 0.045, 0.02))
		Models.part(head, brow, m(hd if style != "elder" else hair, 0.0, false), Vector3(side * 0.135, 0.125, 0.3), Vector3(0, side * 0.35, side * 0.12))
		Models.part(head, Models.sphere(0.06, 10, 6), m(Color(1.0, 0.55, 0.6), 0.2, false), Vector3(side * 0.205, -0.115, 0.245), Vector3(0, side * 0.6, 0), Vector3(1.0, 0.45, 0.25))
		if spec.get("freckles", false):
			for fx in [0.0, 0.035]:
				Models.part(head, Models.sphere(0.012, 6, 4), m(Color(0.75, 0.45, 0.3), 0.0, false), Vector3(side * (0.15 + fx), -0.09 - fx * 0.5, 0.3))
		if spec.get("glasses", false):
			var ring := TorusMesh.new()
			ring.inner_radius = 0.085
			ring.outer_radius = 0.1
			ring.rings = 16
			ring.ring_segments = 4
			Models.part(head, ring, m(GOLD, 0.2, false), Vector3(side * 0.13, -0.03, 0.31), Vector3(PI / 2, 0, 0))
	if spec.get("glasses", false):
		Models.part(head, Models.box(Vector3(0.07, 0.015, 0.015)), m(GOLD, 0.2, false), Vector3(0, -0.01, 0.33))
	# a small cat-like smile, a hint of a nose, and ears peeking from the hair
	var lip := m(Color(0.45, 0.16, 0.2), 0.0, false)
	for sx in [-1.0, 1.0]:
		Models.part(head, Models.box(Vector3(0.045, 0.016, 0.02)), lip, Vector3(sx * 0.02, -0.162, 0.315), Vector3(0, 0, -sx * 0.4))
	Models.part(head, Models.sphere(0.02, 6, 4), m(Color(1.0, 0.6, 0.6), 0.1, false), Vector3(0, -0.17, 0.31), Vector3.ZERO, Vector3(1.4, 0.5, 0.4))
	Models.part(head, Models.box(Vector3(0.028, 0.012, 0.012)), m(Color(0.88, 0.62, 0.52), 0.0, false), Vector3(0, -0.085, 0.335))
	for sx in [-1.0, 1.0]:
		Models.part(head, Models.sphere(0.06, 8, 5), m(SKIN), Vector3(sx * 0.33, -0.04, -0.01), Vector3.ZERO, Vector3(0.45, 0.8, 0.6))
	var ahoge: Node3D = null
	match style:
		"spiky":
			_hair_spiky(head, hair, hd)
			ahoge = Node3D.new()
			ahoge.position = Vector3(0.02, 0.34, 0.02)
			head.add_child(ahoge)
			Models.spike(ahoge, Vector3.ZERO, Vector3(0.1, 1.0, 0.6), 0.03, 0.2, m(hair))
			Models.spike(ahoge, Vector3(0.02, 0.16, 0.1), Vector3(0.3, 0.2, -1.0), 0.022, 0.14, m(hair))
		"twintail":
			_hair_twintail(head, hair, hd, spec.get("ribbon", GOLD), tails)
		"elder":
			_hair_elder(head, hair, spec)
		"kid":
			_hair_kid(head, hair, hd)
		"bun":
			_hair_bun(head, hair, hd)
		"farmer":
			_hair_farmer(head, hair, hd)
		"witch":
			_hair_witch(head, hair, hd, spec.get("hat", Color(0.3, 0.2, 0.4)))
		"fisher":
			_hair_elder(head, hair, spec)
			_hat_bucket(head)
		"cat":
			_hair_cat(head, hair, hd)
		"mail":
			_hair_kid(head, hair, hd)
			_hat_cap(head, Color(0.25, 0.4, 0.75))
	# sword (separate pivot near the right hand)
	var pivot: Node3D = null
	if spec.get("sword", false):
		pivot = Node3D.new()
		pivot.position = Vector3(-0.27, 0.5, 0.05)
		body.add_child(pivot)
		Models.part(pivot, Models.box(Vector3(0.075, 0.035, 0.78)), m(STEEL, 0.35), Vector3(0, 0, 0.55))
		Models.part(pivot, Models.box(Vector3(0.03, 0.04, 0.6)), m(Color(0.6, 0.85, 1.0), 0.8, false), Vector3(0, 0.01, 0.52))
		Models.part(pivot, Models.box(Vector3(0.28, 0.06, 0.07)), m(GOLD), Vector3(0, 0, 0.14))
		Models.part(pivot, Models.box(Vector3(0.05, 0.05, 0.15)), m(LEATHER), Vector3(0, 0, 0.04))
		Models.part(pivot, Models.sphere(0.04), m(Color(0.9, 0.2, 0.3), 0.6), Vector3(0, 0, -0.04))
	root.scale = Vector3.ONE * 1.2 * float(spec.get("scale", 1.0))
	return {"root": root, "body": body, "head": head, "sword": pivot, "arm_r": arm_r, "arm_l": arm_l,
		"legs": legs, "eyes": eyes, "tails": tails, "ahoge": ahoge}


static func _dome(head: Node3D, hair: Color, hd: Color) -> void:
	Models.part(head, Models.hemi(0.365, 18, 8), m(hair), Vector3(0, 0.02, -0.01), Vector3(-0.45, 0, 0))
	Models.part(head, Models.hemi(0.35, 18, 8), m(hd), Vector3(0, -0.02, -0.03), Vector3(-1.75, 0, 0))
	_shine(head, hair)


## The anime "angel ring": a glossy highlight band across the top of the hair.
static func _shine(head: Node3D, hair: Color) -> void:
	var t := TorusMesh.new()
	t.inner_radius = 0.215
	t.outer_radius = 0.238
	t.rings = 24
	t.ring_segments = 4
	Models.part(head, t, m(hair.lightened(0.32), 0.15, false), Vector3(0, 0.27, -0.09), Vector3(-0.45, 0, 0), Vector3(1.05, 1.0, 1.0))


static func _hair_spiky(head: Node3D, hair: Color, hd: Color) -> void:
	var hm := m(hair)
	var hdm := m(hd)
	_dome(head, hair, hd)
	for b in [[-0.22, -0.2], [-0.11, 0.05], [0.0, -0.08], [0.11, 0.1], [0.21, 0.22]]:
		var x: float = b[0]
		Models.spike(head, Vector3(x, 0.24, 0.2), Vector3(x * 0.6 + b[1] * 0.3, -1.0, 0.35), 0.085, 0.26, hm)
	for side in [-1.0, 1.0]:
		Models.spike(head, Vector3(side * 0.3, 0.08, 0.1), Vector3(side * 0.15, -1.0, 0.05), 0.08, 0.36, hm)
		Models.spike(head, Vector3(side * 0.31, 0.1, -0.08), Vector3(side * 0.4, -1.0, -0.2), 0.08, 0.3, hdm)
	for b in [[-0.2, 0.1], [0.0, 0.18], [0.2, 0.1], [-0.12, -0.08], [0.12, -0.08]]:
		Models.spike(head, Vector3(b[0], b[1], -0.24), Vector3(b[0] * 1.2, -0.45, -1.0), 0.1, 0.32, hm if b[1] > 0.0 else hdm)
	for b in [[-0.15, 1.0], [0.12, 1.0], [0.0, 0.8]]:
		Models.spike(head, Vector3(b[0], 0.27, -0.1), Vector3(b[0] * 2.0, b[1], -0.9), 0.09, 0.26, hm)


static func _hair_twintail(head: Node3D, hair: Color, hd: Color, ribbon: Color, tails: Array) -> void:
	var hm := m(hair)
	_dome(head, hair, hd)
	# straight bangs
	for x in [-0.2, -0.1, 0.0, 0.1, 0.2]:
		Models.spike(head, Vector3(x, 0.24, 0.2), Vector3(x * 0.3, -1.0, 0.3), 0.075, 0.24, hm)
	for side in [-1.0, 1.0]:
		Models.spike(head, Vector3(side * 0.29, 0.1, 0.12), Vector3(side * 0.05, -1.0, 0.05), 0.075, 0.42, hm)
		# twin tails hang from pivots so they can sway
		var tp := Node3D.new()
		tp.position = Vector3(side * 0.33, 0.2, -0.12)
		head.add_child(tp)
		Models.part(tp, Models.sphere(0.1), hm, Vector3.ZERO)
		Models.part(tp, Models.capsule(0.1, 0.55), hm, Vector3(side * 0.06, -0.3, -0.03), Vector3(0, 0, side * 0.2))
		Models.spike(tp, Vector3(side * 0.12, -0.55, -0.03), Vector3(side * 0.2, -1.0, 0), 0.09, 0.22, hm)
		# ribbon bow
		for bx in [-1.0, 1.0]:
			var pr := PrismMesh.new()
			pr.size = Vector3(0.14, 0.12, 0.05)
			Models.part(tp, pr, m(ribbon), Vector3(bx * 0.07, 0.05, 0.05), Vector3(0, 0, bx * PI / 2))
		tails.append(tp)


static func _hair_elder(head: Node3D, hair: Color, spec: Dictionary) -> void:
	var hm := m(hair)
	for side in [-1.0, 1.0]:
		Models.part(head, Models.sphere(0.13), hm, Vector3(side * 0.3, 0.02, -0.05), Vector3.ZERO, Vector3(0.8, 1.0, 1.2))
	Models.part(head, Models.sphere(0.2), hm, Vector3(0, 0.0, -0.22), Vector3.ZERO, Vector3(1.3, 0.9, 0.7))
	if spec.get("beard", false):
		Models.part(head, Models.sphere(0.2), hm, Vector3(0, -0.24, 0.2), Vector3.ZERO, Vector3(1.0, 0.9, 0.7))
		Models.spike(head, Vector3(0, -0.3, 0.22), Vector3(0, -1.0, 0.3), 0.15, 0.28, hm)
		for side in [-1.0, 1.0]:
			Models.part(head, Models.sphere(0.07), hm, Vector3(side * 0.07, -0.12, 0.31), Vector3.ZERO, Vector3(1.4, 0.6, 0.6))
	if spec.has("beret"):
		var bm := m(spec["beret"])
		Models.part(head, Models.sphere(0.34, 14, 6), bm, Vector3(0.04, 0.25, -0.02), Vector3(0, 0, -0.25), Vector3(1.05, 0.38, 1.05))
		Models.part(head, Models.cyl(0.0, 0.03, 0.08, 6), bm, Vector3(0.08, 0.39, 0.0))


static func _hair_kid(head: Node3D, hair: Color, hd: Color) -> void:
	var hm := m(hair)
	_dome(head, hair, hd)
	for b in [[-0.18, -0.3], [-0.05, 0.2], [0.08, -0.1], [0.2, 0.3]]:
		Models.spike(head, Vector3(b[0], 0.24, 0.2), Vector3(b[1], -1.0, 0.5), 0.08, 0.18, hm)
	for b in [[-0.1, 0.25], [0.1, 0.22], [0.0, 0.3]]:
		Models.spike(head, Vector3(b[0], b[1], -0.05), Vector3(b[0] * 3.0, 1.0, -0.3), 0.07, 0.16, hm)


static func _hair_farmer(head: Node3D, hair: Color, hd: Color) -> void:
	_dome(head, hair, hd)
	var hm := m(hair)
	for side in [-1.0, 1.0]:
		Models.spike(head, Vector3(side * 0.28, 0.0, 0.1), Vector3(side * 0.1, -1.0, 0.1), 0.07, 0.2, hm)
	# stubble beard and a straw hat
	Models.part(head, Models.sphere(0.24, 12, 6), m(hd), Vector3(0, -0.15, 0.1), Vector3.ZERO, Vector3(1.15, 0.6, 0.9))
	var straw := m(Color(0.95, 0.82, 0.45))
	Models.part(head, Models.cyl(0.62, 0.62, 0.05, 16), straw, Vector3(0, 0.22, 0), Vector3(-0.1, 0, 0))
	Models.part(head, Models.cyl(0.3, 0.36, 0.28, 14), straw, Vector3(0, 0.36, -0.02), Vector3(-0.1, 0, 0))
	Models.part(head, Models.cyl(0.365, 0.365, 0.07, 14), m(Color(0.85, 0.25, 0.25)), Vector3(0, 0.27, -0.01), Vector3(-0.1, 0, 0))


## A procedurally varied villager.
static func folk(id: String) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var styles := ["kid", "bun", "spiky", "twintail", "elder"]
	var hairs := [Color(0.3, 0.2, 0.12), Color(0.95, 0.8, 0.4), Color(0.7, 0.25, 0.2), Color(0.2, 0.2, 0.25), Color(0.6, 0.6, 0.65), Color(0.5, 0.35, 0.6)]
	var outfits := [Color(0.85, 0.4, 0.35), Color(0.35, 0.6, 0.4), Color(0.4, 0.45, 0.8), Color(0.9, 0.7, 0.3), Color(0.6, 0.35, 0.55), Color(0.3, 0.6, 0.7)]
	var hair: Color = hairs[rng.randi() % hairs.size()]
	var style: String = styles[rng.randi() % styles.size()]
	var spec := {
		"name": ["Pell", "Marigold", "Tomas", "Wren", "Bix", "Lorna"][rng.randi() % 6], "style": style,
		"hair": hair, "hair_dark": hair.darkened(0.3), "iris": [Color(0.3, 0.5, 0.8), Color(0.4, 0.3, 0.2), Color(0.3, 0.6, 0.35)][rng.randi() % 3],
		"outfit": outfits[rng.randi() % outfits.size()], "trim": Color(0.96, 0.93, 0.86),
		"scale": rng.randf_range(0.9, 1.05),
	}
	if style == "elder":
		spec["beard"] = rng.randf() < 0.5
		spec["eye_size"] = 0.75
	if rng.randf() < 0.4:
		spec["scarf"] = outfits[rng.randi() % outfits.size()].lightened(0.2)
	return spec


static func _hair_witch(head: Node3D, hair: Color, hd: Color, hat: Color) -> void:
	var hm := m(hair)
	_dome(head, hair, hd)
	for x in [-0.2, -0.07, 0.07, 0.2]:
		Models.spike(head, Vector3(x, 0.24, 0.2), Vector3(x * 0.3, -1.0, 0.3), 0.075, 0.22, hm)
	for side in [-1.0, 1.0]:
		Models.part(head, Models.capsule(0.11, 0.7), hm, Vector3(side * 0.3, -0.3, -0.1), Vector3(0, 0, side * 0.1))
	Models.part(head, Models.capsule(0.15, 0.75), hm, Vector3(0, -0.3, -0.24))
	var hm2 := m(hat)
	Models.part(head, Models.cyl(0.6, 0.6, 0.05, 16), hm2, Vector3(0, 0.24, 0), Vector3(-0.08, 0, 0))
	Models.part(head, Models.cyl(0.32, 0.36, 0.1, 14), m(Color(0.95, 0.75, 0.3)), Vector3(0, 0.3, 0))
	Models.spike(head, Vector3(0, 0.3, 0), Vector3(0.15, 1.0, -0.3), 0.34, 0.75, hm2)


static func _hat_bucket(head: Node3D) -> void:
	var c := m(Color(0.98, 0.82, 0.25))
	Models.part(head, Models.cyl(0.48, 0.55, 0.08, 14), c, Vector3(0, 0.22, 0))
	Models.part(head, Models.cyl(0.3, 0.34, 0.25, 14), c, Vector3(0, 0.35, 0))


static func _hat_cap(head: Node3D, col: Color) -> void:
	var c := m(col)
	Models.part(head, Models.hemi(0.36), c, Vector3(0, 0.12, 0), Vector3(-0.15, 0, 0))
	Models.part(head, Models.box(Vector3(0.42, 0.04, 0.25)), c, Vector3(0, 0.15, 0.32), Vector3(0.15, 0, 0))
	Models.part(head, Models.box(Vector3(0.14, 0.1, 0.02)), m(Color(1.0, 0.8, 0.3), 0.3), Vector3(0, 0.3, 0.33))


static func _hair_cat(head: Node3D, hair: Color, hd: Color) -> void:
	var hm := m(hair)
	_dome(head, hair, hd)
	for x in [-0.18, -0.06, 0.06, 0.18]:
		Models.spike(head, Vector3(x, 0.24, 0.2), Vector3(x * 0.4, -1.0, 0.3), 0.08, 0.2, hm)
	Models.part(head, Models.sphere(0.36, 14, 7), hm, Vector3(0, -0.05, -0.08), Vector3.ZERO, Vector3(1.08, 0.9, 1.0))
	for side in [-1.0, 1.0]:
		Models.spike(head, Vector3(side * 0.2, 0.28, -0.02), Vector3(side * 0.35, 1, 0), 0.12, 0.26, hm)
		Models.spike(head, Vector3(side * 0.2, 0.3, 0.02), Vector3(side * 0.35, 1, 0), 0.06, 0.16, m(Color(1.0, 0.7, 0.75)))


static func _hair_bun(head: Node3D, hair: Color, hd: Color) -> void:
	var hm := m(hair)
	_dome(head, hair, hd)
	Models.part(head, Models.sphere(0.36, 16, 8), hm, Vector3(0, 0.08, -0.04), Vector3.ZERO, Vector3(1.04, 0.85, 1.0))
	Models.part(head, Models.sphere(0.15), hm, Vector3(0, 0.36, -0.12))
	Models.part(head, Models.cyl(0.02, 0.02, 0.3, 6), m(Color(0.9, 0.3, 0.4)), Vector3(0, 0.38, -0.12), Vector3(0, 0, 1.2))
	for side in [-1.0, 1.0]:
		Models.spike(head, Vector3(side * 0.28, 0.1, 0.12), Vector3(side * 0.1, -1.0, 0.05), 0.07, 0.25, hm)


# ---------------------------------------------------------------- Pip (companion)
static func pip() -> Dictionary:
	var root := Node3D.new()
	var col := Color(0.55, 0.85, 1.0)
	Models.part(root, Models.sphere(0.2, 14, 8), m(col, 0.6), Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.95, 1))
	Models.spike(root, Vector3(0, 0.15, 0), Vector3(0.2, 1, -0.2), 0.12, 0.2, m(col, 0.6))
	var eyes := []
	for side in [-1.0, 1.0]:
		eyes.append(Models.anime_eye(root, Vector3(side * 0.08, 0.0, 0.17), side, Color(0.3, 0.4, 0.95), 0.6, 0.3))
		Models.part(root, Models.sphere(0.03), m(Color(1, 0.6, 0.7), 0.3, false), Vector3(side * 0.13, -0.07, 0.15))
	var wings := []
	for side in [-1.0, 1.0]:
		var wp := Node3D.new()
		wp.position = Vector3(side * 0.12, 0.05, -0.1)
		root.add_child(wp)
		var wing := Models.part(wp, Models.sphere(0.16, 10, 6), Models.mat(Color(1, 1, 1), 1.0, false), Vector3(side * 0.14, 0.05, 0), Vector3.ZERO, Vector3(1.0, 0.55, 0.12))
		wing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wings.append(wp)
	var l := OmniLight3D.new()
	l.light_color = col
	l.light_energy = 0.8
	l.omni_range = 3.5
	root.add_child(l)
	return {"root": root, "eyes": eyes, "wings": wings}


# ---------------------------------------------------------------- enemies
## Gray imp archer: a blighted goblin with a hood and a little bow.
static func archer() -> Dictionary:
	var root := Node3D.new()
	var skin := Color(0.6, 0.6, 0.66)
	var cloak := Color(0.35, 0.3, 0.42)
	Models.part(root, Models.cyl(0.14, 0.3, 0.55, 10), m(cloak), Vector3(0, 0.3, 0))
	var head := Node3D.new()
	head.position = Vector3(0, 0.78, 0)
	root.add_child(head)
	Models.part(head, Models.sphere(0.27, 14, 8), m(skin), Vector3.ZERO)
	Models.part(head, Models.hemi(0.3), m(cloak), Vector3(0, 0.02, -0.04), Vector3(-0.6, 0, 0))
	Models.spike(head, Vector3(0, 0.22, -0.12), Vector3(0, 0.6, -1.0), 0.12, 0.3, m(cloak))
	for side in [-1.0, 1.0]:
		Models.spike(head, Vector3(side * 0.24, 0.02, 0), Vector3(side, 0.3, -0.2), 0.07, 0.24, m(skin))
		Models.anime_eye(head, Vector3(side * 0.1, 0.0, 0.23), side, Color(1.0, 0.2, 0.2), 0.75)
		Models.part(head, Models.box(Vector3(0.1, 0.025, 0.02)), m(Color(0.15, 0.1, 0.2), 0.0, false), Vector3(side * 0.1, 0.1, 0.26), Vector3(0, 0, side * 0.5))
	var bow := Node3D.new()
	bow.position = Vector3(0.25, 0.5, 0.15)
	root.add_child(bow)
	var arc := TorusMesh.new()
	arc.inner_radius = 0.25
	arc.outer_radius = 0.28
	arc.rings = 12
	arc.ring_segments = 4
	Models.part(bow, arc, m(LEATHER), Vector3.ZERO, Vector3(0, 0, PI / 2), Vector3(1, 1, 0.5))
	root.scale = Vector3.ONE * 1.15
	return {"root": root, "head": head, "bow": bow}


## Armoured knight with a big shield (blocks frontal hits).
static func knight() -> Dictionary:
	var root := Node3D.new()
	var armor := Color(0.55, 0.58, 0.7)
	var dark := Color(0.28, 0.26, 0.36)
	for lx in [-0.14, 0.14]:
		Models.part(root, Models.box(Vector3(0.18, 0.45, 0.22)), m(dark), Vector3(lx, 0.23, 0))
	Models.part(root, Models.cyl(0.26, 0.32, 0.6, 10), m(armor), Vector3(0, 0.75, 0))
	Models.part(root, Models.box(Vector3(0.75, 0.16, 0.36)), m(armor.lightened(0.15)), Vector3(0, 1.0, 0))
	var head := Node3D.new()
	head.position = Vector3(0, 1.32, 0)
	root.add_child(head)
	Models.part(head, Models.sphere(0.27, 14, 8), m(armor.lightened(0.05)), Vector3.ZERO, Vector3.ZERO, Vector3(1, 1.05, 1))
	Models.part(head, Models.box(Vector3(0.38, 0.06, 0.06)), m(Color(1.0, 0.35, 0.25), 2.0, false), Vector3(0, 0.0, 0.25))
	Models.spike(head, Vector3(0, 0.25, -0.05), Vector3(0, 1, -0.6), 0.06, 0.35, m(Color(0.8, 0.2, 0.25)))
	var shield := Node3D.new()
	shield.position = Vector3(0.05, 0.75, 0.42)
	root.add_child(shield)
	Models.part(shield, Models.box(Vector3(0.7, 0.9, 0.08)), m(Color(0.42, 0.3, 0.55)), Vector3.ZERO)
	Models.part(shield, Models.box(Vector3(0.76, 0.96, 0.05)), m(GOLD), Vector3(0, 0, -0.03))
	Models.part(shield, Models.sphere(0.1), m(Color(0.6, 0.2, 0.8), 0.8), Vector3(0, 0.05, 0.05))
	var sword := Node3D.new()
	sword.position = Vector3(-0.4, 0.75, 0.1)
	root.add_child(sword)
	Models.part(sword, Models.box(Vector3(0.07, 0.04, 0.9)), m(STEEL, 0.2), Vector3(0, 0, 0.4))
	root.scale = Vector3.ONE * 1.15
	return {"root": root, "head": head, "shield": shield, "sword": sword}


## Ghost: translucent, with sleepy anime eyes. Drawn without outlines.
static func ghost() -> Node3D:
	var root := Node3D.new()
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.75, 0.95, 1.0, 0.55)
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.emission_enabled = true
	gm.emission = Color(0.4, 0.8, 1.0)
	gm.emission_energy_multiplier = 0.6
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var body := Models.part(root, Models.sphere(0.45, 14, 8), gm, Vector3(0, 0.3, 0), Vector3.ZERO, Vector3(1, 1.2, 1))
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 4:
		var a := i * TAU / 4.0 + 0.4
		var t := Models.spike(root, Vector3(cos(a) * 0.25, -0.1, sin(a) * 0.25), Vector3(cos(a) * 0.3, -1.0, sin(a) * 0.3), 0.14, 0.35, gm)
		t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for side in [-1.0, 1.0]:
		var e := Models.part(root, Models.sphere(0.07, 10, 6), Models.mat(Color(0.05, 0.1, 0.25), 0.0, false), Vector3(side * 0.15, 0.4, 0.4), Vector3.ZERO, Vector3(1.0, 1.4, 0.4))
		e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Models.part(root, Models.sphere(0.02), Models.mat(Color.WHITE, 1.0, false), Vector3(side * 0.13, 0.45, 0.44))
	Models.part(root, Models.sphere(0.04, 8, 5), Models.mat(Color(0.05, 0.1, 0.25), 0.0, false), Vector3(0, 0.22, 0.44), Vector3.ZERO, Vector3(1.2, 0.7, 0.4))
	return root


static func bat() -> Dictionary:
	var root := Node3D.new()
	var c := Color(0.42, 0.28, 0.55)
	Models.part(root, Models.sphere(0.22, 12, 7), m(c), Vector3.ZERO)
	for side in [-1.0, 1.0]:
		Models.spike(root, Vector3(side * 0.12, 0.15, 0), Vector3(side * 0.3, 1, 0), 0.06, 0.15, m(c))
		Models.anime_eye(root, Vector3(side * 0.08, 0.02, 0.19), side, Color(1.0, 0.85, 0.2), 0.5)
	var wings := []
	for side in [-1.0, 1.0]:
		var wp := Node3D.new()
		wp.position = Vector3(side * 0.18, 0.02, 0)
		root.add_child(wp)
		var pr := PrismMesh.new()
		pr.size = Vector3(0.5, 0.3, 0.03)
		Models.part(wp, pr, m(c.darkened(0.25)), Vector3(side * 0.25, 0, 0), Vector3(PI / 2, 0, 0))
		wings.append(wp)
	return {"root": root, "wings": wings}


## Ink Wraith boss: hooded cloak of ink with a porcelain mask.
static func wraith() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var ink := Color(0.16, 0.1, 0.28)
	var trim := Color(0.55, 0.3, 0.95)
	Models.part(body, Models.cyl(0.25, 0.75, 1.6, 12), m(ink), Vector3(0, 1.1, 0))
	for i in 6:
		var a := i * TAU / 6.0
		Models.spike(body, Vector3(cos(a) * 0.55, 0.4, sin(a) * 0.55), Vector3(cos(a) * 0.4, -1.0, sin(a) * 0.4), 0.18, 0.45, m(ink))
	Models.part(body, Models.cyl(0.78, 0.8, 0.08, 12), m(trim, 0.6), Vector3(0, 0.35, 0))
	var head := Node3D.new()
	head.position = Vector3(0, 2.05, 0)
	body.add_child(head)
	Models.part(head, Models.sphere(0.45, 14, 8), m(ink), Vector3(0, 0.05, -0.05), Vector3.ZERO, Vector3(1, 1.15, 1))
	Models.spike(head, Vector3(0, 0.35, -0.15), Vector3(0, 0.4, -1.0), 0.25, 0.6, m(ink))
	Models.part(head, Models.sphere(0.3, 14, 8), m(Color(0.95, 0.93, 1.0)), Vector3(0, 0, 0.2), Vector3.ZERO, Vector3(0.85, 1.0, 0.5))
	var eyes := Node3D.new()
	head.add_child(eyes)
	for side in [-1.0, 1.0]:
		Models.part(eyes, Models.sphere(0.07, 10, 6), m(Color(0.9, 0.2, 0.9), 3.0, false), Vector3(side * 0.11, 0.04, 0.36), Vector3(0, 0, side * 0.4), Vector3(1.5, 0.7, 0.4))
		Models.part(head, Models.box(Vector3(0.02, 0.2, 0.02)), m(trim, 1.5, false), Vector3(side * 0.11, -0.12, 0.33))
	var arms := []
	for side in [-1.0, 1.0]:
		var arm := Node3D.new()
		arm.position = Vector3(side * 0.45, 1.6, 0)
		body.add_child(arm)
		Models.part(arm, Models.capsule(0.13, 0.8), m(ink), Vector3(side * 0.15, -0.3, 0.1), Vector3(0.3, 0, side * 0.5))
		for f in 3:
			Models.spike(arm, Vector3(side * 0.35, -0.6, 0.2 + f * 0.04), Vector3(side * 0.3, -1.0, 0.4 + f * 0.2), 0.04, 0.22, m(Color(0.9, 0.88, 1.0)))
		arms.append(arm)
	var l := OmniLight3D.new()
	l.light_color = Color(0.7, 0.3, 1.0)
	l.light_energy = 1.5
	l.omni_range = 5.0
	l.position = Vector3(0, 2.0, 0.6)
	body.add_child(l)
	root.scale = Vector3.ONE * 1.25
	return {"root": root, "body": body, "eyes": eyes, "arms": arms}


## The Wraith's painting form while it travels inside the walls.
static func wraith_painting() -> Node3D:
	var root := Node3D.new()
	var ink := Models.paint_mat(Color(0.16, 0.1, 0.28, 0.9), 18)
	var glow := Models.paint_mat(Color(0.7, 0.3, 1.0, 0.6), 17)
	var pr := PrismMesh.new()
	pr.size = Vector3(1.4, 2.2, 0.01)
	var g2 := PrismMesh.new()
	g2.size = Vector3(1.6, 2.4, 0.01)
	Models.part(root, g2, glow, Vector3(0, 1.1, -0.01))
	Models.part(root, pr, ink, Vector3(0, 1.1, 0))
	Models.part(root, Models.box(Vector3(0.4, 0.45, 0.01)), Models.paint_mat(Color(0.95, 0.93, 1.0), 19), Vector3(0, 1.6, 0.005))
	for side in [-1.0, 1.0]:
		Models.part(root, Models.box(Vector3(0.1, 0.06, 0.01)), Models.paint_mat(Color(0.9, 0.2, 0.9), 20), Vector3(side * 0.09, 1.65, 0.01), Vector3(0, 0, side * 0.4))
	for c in root.get_children():
		(c as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root
