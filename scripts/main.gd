class_name Game
extends Node3D
## Game manager. Builds the current level from LevelData + Session, owns the grid
## queries (used by wall-merge, enemies, items), camera, HUD/menus, story flow,
## warps, chests, switches, day/night and saving.

const S := 2.0          # cell size in metres
const PIT_DEPTH := 4.0
const LEVEL_H := 1.5     # height of one terrain level
const CAM_CLASSIC := Vector3(0, 9.0, 8.0)
const CAM_3D := Vector3(0, 7.0, 8.6)
static var CAM_OFFSET := CAM_3D
static var WALL_H := 1.3
const DAY_LENGTH := 300.0

static var inst: Game

var level_id := "field"
var L: Dictionary
var meta: Dictionary
var theme := "keep"
var grid: Array[String] = []
var hmap: Array[String] = []
var w := 0
var h := 0
var player: Player
var pip: Pip
var cam: Camera3D
var hud: Hud
var touch: TouchControls
var sfx: Sfx
var music: Music
var dialogue: Dialogue
var menu: Menus
var env: Environment
var sun: DirectionalLight3D
var boss: Node3D = null
var boss_awake := false
var state := "play"   # title, play, talk, paused, dead, cutscene
var sign_nodes := {}
var npcs: Array = []
var chests := {}
var bars := {}         # switch id -> [Bars]
var grass_cells := {}  # cell -> multimesh index
var grass_mm: MultiMeshInstance3D
var hints_shown := {}
var torches: Array = []
var lamps: Array = []
var shake := 0.0
var _door_msg_cd := 0.0
var _explore_t := 0.0
var _hitstop := 0.0
var explored := PackedByteArray()
var title_mode := false


func _enter_tree() -> void:
	inst = self


func _ready() -> void:
	InputSetup.setup()
	Session.load_settings()
	title_mode = Session.slot < 0
	if title_mode:
		Session.data = Session.default_data()
	level_id = Session.data["level"]
	L = LevelData.get_level(level_id)
	meta = L["meta"]
	theme = L["theme"]
	grid.assign(L["map"])
	h = grid.size()
	w = grid[0].length()
	if L.has("heights"):
		hmap.assign(L["heights"])
	WALL_H = 2.0 if L["outdoor"] else 1.9
	sfx = Sfx.new()
	add_child(sfx)
	music = Music.new()
	add_child(music)
	_environment()
	var spawns := _normalize_grid()
	LevelBuilder.build(self)
	_spawn(spawns)
	_load_explored()
	cam = Camera3D.new()
	cam.fov = 44.0
	CAM_OFFSET = CAM_CLASSIC if Session.settings.get("camera", "3d") == "classic" else CAM_3D
	cam.rotation = Vector3(-atan2(CAM_OFFSET.y, CAM_OFFSET.z), 0, 0)
	add_child(cam)
	cam.global_position = player.global_position + CAM_OFFSET
	hud = Hud.new()
	add_child(hud)
	touch = TouchControls.new()
	add_child(touch)
	dialogue = Dialogue.new()
	add_child(dialogue)
	menu = Menus.new()
	add_child(menu)
	apply_settings()
	if title_mode:
		state = "title"
		player.visible = false
		cam.global_position = cell_center(Vector2i(12, 26)) + CAM_OFFSET
		music.play_track("title")
		menu.open_title()
		return
	music.play_track(L["music"])
	hud.fade_in()
	if Session.transition_msg != "":
		hud.toast(Session.transition_msg, 2.5)
		Session.transition_msg = ""
	else:
		hud.toast(L["name"], 2.0)
	Session.save()
	Story.on_level_start(self)


# ------------------------------------------------------------------ grid queries
func raw_at(c: Vector2i) -> String:
	if c.x < 0 or c.y < 0 or c.y >= h or c.x >= w:
		return "#"
	return grid[c.y][c.x]


const SOLID := "#HLBTcX=OxQwlCtfuYrM&RDJAEFIZP{}()|@["
const WALKABLE := ".,:_\";*S+!]"


func is_solid(c: Vector2i) -> bool:
	return SOLID.contains(raw_at(c))


func is_mergeable(c: Vector2i) -> bool:
	var ch := raw_at(c)
	return ch == "#" or ch == "H"


## Pits and water: falling in costs a heart.
func is_pit(c: Vector2i) -> bool:
	var ch := raw_at(c)
	return ch == "p" or ch == "~" or ch == "%" or ch == "-"


func is_lava(c: Vector2i) -> bool:
	return raw_at(c) == "-"


func is_water(c: Vector2i) -> bool:
	var ch := raw_at(c)
	return ch == "~" or ch == "%"


func is_floor(c: Vector2i) -> bool:
	return WALKABLE.contains(raw_at(c))


## Wall-like cells drawn by the level mesh (eye switches sit on walls).
static func is_wallish(ch: String) -> bool:
	return ch == "#" or ch == "H" or ch == "x"


func cell_of(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / S), floori(p.z / S))


func cell_center(c: Vector2i) -> Vector3:
	return Vector3(c.x * S + S * 0.5, level_y(c), c.y * S + S * 0.5)


const STAIR_DIRS := {"^": Vector2i(0, -1), "v": Vector2i(0, 1), "<": Vector2i(-1, 0), ">": Vector2i(1, 0)}


func _hch(c: Vector2i) -> String:
	if hmap.is_empty() or c.x < 0 or c.y < 0 or c.y >= h or c.x >= w:
		return "0"
	return hmap[c.y][c.x]


func is_stair(c: Vector2i) -> bool:
	return STAIR_DIRS.has(_hch(c))


## [up direction, low level, high level] for a stair cell.
func stair_info(c: Vector2i) -> Array:
	var d: Vector2i = STAIR_DIRS[_hch(c)]
	return [d, level_of(c - d), level_of(c + d)]


## Terrain level of a cell (stairs report their low end).
func level_of(c: Vector2i) -> int:
	var ch := _hch(c)
	if STAIR_DIRS.has(ch):
		var d: Vector2i = STAIR_DIRS[ch]
		var b := _hch(c - d)
		return int(b) if b.is_valid_int() else 0
	return int(ch) if ch.is_valid_int() else 0


func level_y(c: Vector2i) -> float:
	if is_stair(c):
		var si := stair_info(c)
		return (si[1] + si[2]) * 0.5 * LEVEL_H
	return level_of(c) * LEVEL_H


## Height of the ground under a world position (smooth on stairs).
func ground_y(p: Vector3) -> float:
	var c := cell_of(p)
	if not is_stair(c):
		return level_of(c) * LEVEL_H
	var si := stair_info(c)
	var d: Vector2i = si[0]
	var fx := p.x / S - c.x
	var fz := p.z / S - c.y
	var t := 0.0
	if d.x > 0:
		t = fx
	elif d.x < 0:
		t = 1.0 - fx
	elif d.y > 0:
		t = fz
	else:
		t = 1.0 - fz
	return lerp(float(si[1]), float(si[2]), clamp(t, 0.0, 1.0)) * LEVEL_H


func set_cell(c: Vector2i, ch: String) -> void:
	var row := grid[c.y]
	grid[c.y] = row.substr(0, c.x) + ch + row.substr(c.x + 1)


func palette_floor() -> Color:
	return LevelBuilder.palette(theme)[0]


func floor_char() -> String:
	return "," if theme == "field" or theme == "snow" or theme == "sand" else "."


## Straight-line visibility check across the grid.
func line_clear(a: Vector3, b: Vector3) -> bool:
	var steps := int(a.distance_to(b) / 0.5) + 1
	for i in range(1, steps):
		var p := a.lerp(b, float(i) / steps)
		if is_solid(cell_of(p)):
			return false
	return true


# ------------------------------------------------------------------ setup
func _environment() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_bloom = 0.05
	env.adjustment_enabled = true
	# the Gray Blight drains colour until the stones are recovered
	env.adjustment_saturation = 0.85 if (Session.flag("act2") and not Session.flag("curator_beaten")) else 1.15 if Session.flag("vaun_beaten") else (0.55 if Session.flag("stolen") else (1.0 if Session.flag("moonstone") else (0.9 if Session.flag("sunstone") else 0.72)))
	match theme:
		"field":
			env.background_color = Color(0.45, 0.62, 0.85)
			env.ambient_light_color = Color(0.5, 0.55, 0.78)
			env.ambient_light_energy = 0.5
		"spire":
			env.background_color = Color(0.08, 0.08, 0.1)
			env.ambient_light_color = Color(0.55, 0.52, 0.65)
			env.ambient_light_energy = 0.5
		"snow":
			env.background_color = Color(0.7, 0.78, 0.9)
			env.ambient_light_color = Color(0.55, 0.6, 0.78)
			env.ambient_light_energy = 0.4
			env.glow_intensity = 0.2
			env.fog_enabled = true
			env.fog_light_color = Color(0.8, 0.86, 0.95)
			env.fog_density = 0.008
		"temple":
			env.background_color = Color(0.03, 0.06, 0.1)
			env.ambient_light_color = Color(0.4, 0.52, 0.72)
			env.ambient_light_energy = 0.4
			env.glow_intensity = 0.2
		"sand":
			env.background_color = Color(0.92, 0.78, 0.58)
			env.ambient_light_color = Color(0.62, 0.52, 0.5)
			env.ambient_light_energy = 0.35
			env.glow_intensity = 0.25
			env.fog_enabled = true
			env.fog_light_color = Color(0.95, 0.82, 0.6)
			env.fog_density = 0.006
		"ruins":
			env.background_color = Color(0.08, 0.05, 0.03)
			env.ambient_light_color = Color(0.55, 0.44, 0.36)
			env.ambient_light_energy = 0.32
			env.glow_intensity = 0.25
		"forge":
			env.background_color = Color(0.1, 0.03, 0.02)
			env.ambient_light_color = Color(0.6, 0.35, 0.28)
			env.ambient_light_energy = 0.45
		"gallery":
			env.background_color = Color(0.03, 0.04, 0.09)
			env.ambient_light_color = Color(0.42, 0.38, 0.6)
			env.ambient_light_energy = 0.32
			env.glow_intensity = 0.25
		"crypt":
			env.background_color = Color(0.02, 0.05, 0.07)
			env.ambient_light_color = Color(0.3, 0.45, 0.58)
			env.ambient_light_energy = 0.35
		_:
			env.background_color = Color(0.04, 0.035, 0.07)
			env.ambient_light_color = Color(0.42, 0.42, 0.58)
			env.ambient_light_energy = 0.55
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-62, 28, 0)
	sun.light_color = Color(1.0, 0.92, 0.82)
	sun.light_energy = (0.5 if theme == "snow" or theme == "sand" else 0.75) if L["outdoor"] else (0.3 if theme == "crypt" else (0.45 if theme in ["temple", "forge"] else (0.38 if theme in ["ruins", "gallery"] else 0.6)))
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)


## Pulls things out of the map, leaving terrain only. Returns [[char, cell], ...].
func _normalize_grid() -> Array:
	var spawns := []
	var terrain := "#H.,:_\"p~wTlcX=LBOxQ%;*SfuYrM&+RDJAEFIZP!{}()|@[]-"
	for z in h:
		for x in w:
			var c := Vector2i(x, z)
			var ch := raw_at(c)
			if terrain.contains(ch):
				if ch in ["T", "l", "c", "X", "=", "L", "B", "O", "x", "Q", "w", "f", "u", "Y", "r", "M", "&", "+", "R", "D", "J", "A", "E", "F", "I", "Z", "P", "{", "}", "(", ")", "|", "@", "[", "]"]:
					spawns.append([ch, c])
				continue
			spawns.append([ch, c])
			if ch == "t":
				set_cell(c, "#")
			elif ch == "4" or ch == "q":
				set_cell(c, "~")
			elif ch == "C":
				set_cell(c, "C")
			elif ch == ">":
				set_cell(c, ":" if theme == "field" or theme == "snow" or theme == "sand" else ".")
			else:
				set_cell(c, floor_char())
	# things already used up in this save
	for s in spawns:
		var ch: String = s[0]
		var c: Vector2i = s[1]
		if ch in ["L", "B", "c", "="] and Session.marked(level_id, c):
			set_cell(c, floor_char() if ch != "L" and ch != "B" else ".")
		if ch == "X" and Session.flag("sunstone"):
			set_cell(c, ":")
		if ch == "}" and Session.marked(level_id, c):
			set_cell(c, floor_char())
		if ch == "Z" and Session.flag("stolen") and not Session.flag("vaun_beaten"):
			set_cell(c, ":")
		if ch == "[" and Session.flag(str(meta.get(c, "act2"))):
			set_cell(c, ":" if theme == "field" or theme == "sand" else ".")
	return spawns


func _spawn(spawns: Array) -> void:
	var sp: Array = Session.data["spawn"]
	var start := Vector2i(sp[0], sp[1])
	player = Player.new()
	add_child(player)
	player.global_position = cell_center(start)
	player.last_safe = player.global_position
	if Session.flag("pip"):
		pip = Pip.new()
		add_child(pip)
		pip.global_position = player.global_position + Vector3(0.8, 1.6, 0.4)
	for s in spawns:
		var ch: String = s[0]
		var c: Vector2i = s[1]
		var pos := cell_center(c)
		match ch:
			"e":
				_add(Blob.new(), pos)
			"s":
				_add(Sentry.new(), pos)
			"a":
				_add(Archer.new(), pos)
			"n":
				_add(Knight.new(), pos)
			"g":
				_add(Ghost.new(), pos)
			"v":
				_add(Bat.new(), pos)
			"b":
				if not Session.flag("beat_keep"):
					boss = _add(Warden.new(), pos)
				elif not Session.flag("sunstone"):
					Pickup.spawn(self, "sunstone", cell_center(Vector2i(16, 6)))
			"W":
				if not Session.flag("beat_crypt"):
					boss = _add(Wraith.new(), pos)
				elif not Session.flag("moonstone"):
					Pickup.spawn(self, "moonstone", pos)
			"o":
				_add(Pot.new(), pos)
			"h":
				Pickup.spawn(self, "heart", pos)
			"$":
				Pickup.spawn(self, "coin5", pos)
			"k":
				if not Session.marked(level_id, c):
					Pickup.spawn(self, "key", pos).mark_cell = c
			"K":
				if not Session.marked(level_id, c):
					Pickup.spawn(self, "bosskey", pos).mark_cell = c
			"i":
				var sg := _add(SignPost.new(), pos + Vector3(0, 0, -0.5))
				sign_nodes[c] = sg
			"t":
				_torch(c)
			"N":
				var nid: String = meta.get(c, "")
				if nid == "mira" and Session.flag("sunstone") and not Session.flag("mira_rescued"):
					continue
				if nid == "mira_captive" and Session.flag("mira_rescued"):
					continue
				var n := Npc.new()
				n.npc_id = nid
				_add(n, pos)
				npcs.append(n)
			"C":
				var ch2 := Chest.new()
				ch2.cell = c
				ch2.contents = meta.get(c, "coins20")
				ch2.opened = Session.marked(level_id, c)
				_add(ch2, pos)
				chests[c] = ch2
			"L", "B":
				if raw_at(c) == ch:
					var d := Door.new()
					d.cell = c
					d.boss_door = ch == "B"
					_add(d, pos)
			"=":
				if raw_at(c) == "=":
					var b := Bars.new()
					b.cell = c
					b.switch_id = meta.get(c, "")
					_add(b, pos)
					if not bars.has(b.switch_id):
						bars[b.switch_id] = []
					bars[b.switch_id].append(b)
			"x":
				var e := EyeSwitch.new()
				e.cell = c
				e.switch_id = meta.get(c, "")
				e.done = Session.marked(level_id, c)
				add_child(e)
				e.setup()
			"c":
				if raw_at(c) == "c":
					var cw := CrackedWall.new()
					cw.cell = c
					_add(cw, pos)
			"X":
				if raw_at(c) == "X":
					_add(Prop.make("barrier", c), pos)
			"T":
				_add(Prop.make("tree", c), pos)
			"l":
				var lp := Prop.make("lamp", c)
				_add(lp, pos)
				lamps.append(lp)
			"O":
				_add(Prop.make("post", c), pos)
			"Q":
				_add(Prop.make("counter", c), pos)
			"w":
				if raw_at(c + Vector2i(-1, 0)) != "w" and raw_at(c + Vector2i(0, -1)) != "w":
					_add(Prop.make("fountain", c), pos + Vector3(1, 0, 1))
				else:
					_add(Prop.make("solid", c), pos)
			"M":
				if raw_at(c + Vector2i(-1, 0)) != "M" and raw_at(c + Vector2i(0, -1)) != "M":
					_add(Prop.make("windmill", c), pos + Vector3(1, 0, 1))
				else:
					_add(Prop.make("solid", c), pos)
			"f":
				_add(Prop.make("fence", c), pos)
			"{":
				var bz := Brazier.new()
				bz.cell = c
				bz.switch_id = meta.get(c, "")
				bz.lit = Session.marked(level_id, c)
				_add(bz, pos)
			"}":
				if raw_at(c) == "}":
					var ib := IceBlock.new()
					ib.cell = c
					_add(ib, pos)
			"(":
				var sm := Breakable.new()
				sm.cell = c
				sm.kind = "snowman"
				_add(sm, pos)
			")":
				_add(Prop.make("crystal", c), pos)
			"`":
				if not Session.marked(level_id, c):
					Pickup.spawn(self, "hue", pos).mark_cell = c
			"R", "D":
				var br := Breakable.new()
				br.cell = c
				br.kind = "crate" if ch == "R" else "barrel"
				_add(br, pos)
			"J":
				_add(Prop.make("hay", c), pos)
			"A":
				_add(Prop.make("stall", c), pos)
			"E":
				_add(Prop.make("bench", c), pos)
			"F":
				_add(Prop.make("well", c), pos)
			"I":
				_add(Prop.make("statue", c), pos)
			"P":
				_add(Prop.make("easel", c), pos).look_at(cell_center(Vector2i(10, 7)), Vector3.UP, true)
			"Z":
				if raw_at(c) == "Z":
					_add(Prop.make("seal", c), pos)
				if Session.flag("stolen") and not Session.flag("vaun_beaten"):
					_add(Prop.make("spire", c), cell_center(c + Vector2i(0, -2)))
			"U":
				_add(Brute.new(), pos)
			"z":
				_add(Spiker.new(), pos)
			"j":
				_add(Inkbug.new(), pos)
			"m":
				_add(Mage.new(), pos)
			"q":
				_add(Spitter.new(), pos)
			"d":
				_add(Dangler.new(), pos)
			"?":
				_add(Mimic.new(), pos)
			"G":
				var kn := Knight.new()
				kn.elite = true
				_add(kn, pos)
			"y":
				_add(Wolf.new(), pos)
			"<":
				_add(Gelid.new(), pos)
			"/":
				if not Session.flag("beat_temple"):
					boss = _add(Rimewyrm.new(), pos)
			"V":
				if not Session.flag("vaun_beaten"):
					boss = _add(VaunBoss.new(), pos)
			"Ψ":
				if not Session.flag("beat_ruins"):
					boss = _add(Scarabrass.new(), pos)
			"Ω":
				if not Session.flag("beat_forge"):
					boss = _add(Anvilos.new(), pos)
			"Σ":
				if not Session.flag("curator_beaten"):
					boss = _add(Curator.new(), pos)
			"κ":
				var duel := int(meta.get(c, 1))
				if not Session.flag("kestrel%d" % duel):
					var ks := Kestrel.new()
					ks.duel = duel
					_add(ks, pos)
			"ς":
				_add(Scorpion.new(), pos)
			"|":
				var pg := Peg.new()
				pg.cell = c
				_add(pg, pos)
			"@":
				var cr := CrystalSwitch.new()
				cr.cell = c
				cr.switch_id = meta.get(c, "")
				cr.done = Session.marked(level_id, c)
				_add(cr, pos)
			"[":
				if raw_at(c) == "[":
					var sl := Prop.make("barrier", c)
					_add(sl, pos)
					seals[c] = sl
					Models.tint(sl, Color(0.85, 0.7, 0.45) if theme == "field" or theme == "sand" else Color(0.6, 0.45, 0.9), 0.6)
			"]":
				var cf := CrumbleTile.new()
				cf.cell = c
				_add(cf, pos)
			"&":
				var bl := Block.new()
				bl.cell = c
				bl.under = floor_char()
				_add(bl, pos)
			"+":
				var pl := Plate.new()
				pl.cell = c
				pl.switch_id = meta.get(c, "")
				_add(pl, pos)
				plates.append(pl)
			"Y":
				_add(Prop.make("pine", c), pos)
			"r":
				_add(Prop.make("rock", c), pos)
			"u":
				var bu := Bush.new()
				bu.cell = c
				_add(bu, pos)
			"0":
				_animal("dog", pos)
			"1":
				_animal("chicken", pos)
			"2":
				_animal("cow", pos)
			"3":
				_animal("rabbit", pos)
			"4":
				var mom := _animal("duck", pos)
				for i in 3:
					var dk := _animal("duckling", pos - Vector3(0, 0, 0.5 * (i + 1)))
					dk.leader = mom
					dk.set_meta("idx", i + 1)
			"5":
				for i in 2:
					_animal("butterfly", pos + Vector3(randf_range(-1, 1), 1.2, randf_range(-1, 1)))
			"6":
				for i in 4:
					_animal("bird", pos + Vector3(randf_range(-1.2, 1.2), 0, randf_range(-1.2, 1.2)))
			"7":
				_animal("frog", pos)
			"8":
				if not Session.marked(level_id, c) and not Session.flag("chicken_done"):
					var rc := _animal("runaway", pos)
					rc.set_meta("cell", c)
			"9":
				_animal("deer", pos)
	if theme == "snow" or theme == "temple":
		for e in get_children():
			if "frosty" in e and not (e is Rimewyrm):
				e.frosty = true
				Models.frostify(e)
	if level_id == "field" and Session.flag("horse"):
		horse = Horse.new()
		add_child(horse)
		var hp: Array = Session.data.get("horse_pos", [111.0, 63.0])
		horse.global_position = Vector3(hp[0], 0, hp[1])
		horse.global_position.y = ground_y(horse.global_position)
	if theme == "snow" or theme == "temple":
		_snowfall()
	_spawn_ally()
	_build_set_pieces()
	_build_champions()
	_build_roofs()
	_build_grass()
	_build_lawn()
	_build_forest_edge()
	_build_ground_details()
	_build_flowers()
	_build_water_life()


var horse: Horse
var ambushes: Array = []
var seals := {}


## Opens every '[' seal whose flag is `flag` (e.g. after a duel is won).
func open_seals(flag: String) -> void:
	for c in seals.keys():
		if str(meta.get(c, "act2")) == flag and is_instance_valid(seals[c]):
			set_cell(c, floor_char())
			Fx.burst(self, cell_center(c) + Vector3(0, 1, 0), Color(0.7, 0.5, 1.0), 20, 4.0, 0.14)
			seals[c].queue_free()
			seals.erase(c)
			sfx.play("secret", 0.0)
var ally: Ally

const ALLY_LEVELS := ["dunes", "ruins", "forge", "gallery", "keep", "crypt", "temple", "peaks", "spire"]


## The current companion (Mira, Vaun or Kestrel) follows Rook outside the village.
func _spawn_ally() -> void:
	var id: String = Session.data.get("ally", "")
	if id == "" or not ALLY_LEVELS.has(level_id):
		return
	ally = Ally.new()
	ally.ally_id = id
	add_child(ally)
	ally.global_position = player.global_position + Vector3(1.2, 0, 1.0)
	ally.global_position.y = ground_y(ally.global_position)


## Builds an enemy from its map character (used by ambush waves and champions).
func make_enemy(ch: String) -> Node3D:
	match ch:
		"e": return Blob.new()
		"s": return Sentry.new()
		"a": return Archer.new()
		"n": return Knight.new()
		"g": return Ghost.new()
		"v": return Bat.new()
		"U": return Brute.new()
		"z": return Spiker.new()
		"j": return Inkbug.new()
		"m": return Mage.new()
		"d": return Dangler.new()
		"y": return Wolf.new()
		"ς": return Scorpion.new()
		"<": return Gelid.new()
		"G":
			var kn := Knight.new()
			kn.elite = true
			return kn
	return null


func _build_set_pieces() -> void:
	for id in L.get("waves", {}):
		var wv: Dictionary = L["waves"][id]
		var r: Array = wv["rect"]
		var a := Ambush.new()
		a.id = id
		a.rect = Rect2i(r[0], r[1], r[2], r[3])
		for d in wv.get("doors", []):
			a.doors.append(Vector2i(d[0], d[1]))
		a.waves = wv["waves"]
		a.reward = wv.get("reward", "")
		a.title = wv.get("title", "Ambush!")
		if Session.marked(level_id, a.rect.position):
			a.done = true
		add_child(a)
		ambushes.append(a)
	start_chases("")


## Builds the chase set pieces (only those tied to `only_flag`, if given).
func start_chases(only_flag: String) -> void:
	for id in L.get("chases", {}):
		var ch: Dictionary = L["chases"][id]
		if only_flag != "" and ch.get("flag", "") != only_flag:
			continue
		if Session.marked(level_id, Vector2i(ch["rect"][0], ch["rect"][1])) and not ch.get("repeat", false):
			continue
		if ch.has("flag") and not Session.flag(ch["flag"]):
			continue
		if ch.has("unless") and Session.flag(ch["unless"]):
			continue
		var cz := Collapse.new()
		cz.setup(ch)
		add_child(cz)


func _build_champions() -> void:
	for c in L.get("champions", {}):
		var info: Array = L["champions"][c]
		if Session.flag("champ_" + str(info[1])):
			continue
		var e := make_enemy(str(info[0]))
		if e:
			add_child(e)
			e.global_position = cell_center(c)
			e.make_champion(str(info[1]))


## Whistle: Dapple comes running (overworld only).
func call_horse() -> void:
	if horse == null:
		hud.toast("Nothing answers your whistle here.", 1.5)
		sfx.play("deny")
		return
	sfx.play("charged", 0.0)
	hud.toast("Dapple is on her way!", 1.5)
	horse.call_to(player.global_position + player.facing * -2.0)


## Ice arrow: freeze a water cell into a walkable slab for a while.
func freeze_water(c: Vector2i) -> void:
	if not is_water(c):
		return
	var t := IceTile.new()
	t.cell = c
	t.was = raw_at(c)
	set_cell(c, "!")
	add_child(t)
	t.global_position = Vector3(c.x * S + 1.0, level_of(c) * LEVEL_H, c.y * S + 1.0)
	sfx.play("freeze", 0.0)
	Fx.burst(self, t.global_position + Vector3(0, 0.3, 0), Color(0.7, 0.92, 1.0), 12, 3.0, 0.1)


func _snowfall() -> void:
	var sn := CPUParticles3D.new()
	sn.amount = 160 if Session.settings.get("quality", "high") == "high" else 70
	sn.lifetime = 4.0
	sn.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	sn.emission_box_extents = Vector3(14, 0.5, 11)
	sn.direction = Vector3(0.3, -1, 0.1)
	sn.spread = 15.0
	sn.gravity = Vector3(0.2, -1.2, 0)
	sn.initial_velocity_min = 0.5
	sn.initial_velocity_max = 1.2
	var m := SphereMesh.new()
	m.radius = 0.05
	m.height = 0.1
	m.radial_segments = 4
	m.rings = 2
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1, 1, 1)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material = mat
	sn.mesh = m
	sn.name = "Snow"
	add_child(sn)


func _animal(kind: String, pos: Vector3) -> Animal:
	var a := Animal.new()
	a.kind = kind
	add_child(a)
	a.global_position = pos
	return a


func _add(n: Node3D, pos: Vector3) -> Node3D:
	add_child(n)
	n.global_position = pos
	return n


func _torch(c: Vector2i) -> void:
	for d in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
		if is_solid(c + d):
			continue
		var t := Models.torch()
		var root: Node3D = t["root"]
		add_child(root)
		root.global_position = cell_center(c) + Vector3(d.x, 0, d.y) * (S * 0.5 + 0.12) + Vector3(0, 1.15, 0)
		root.rotation.y = atan2(d.x, d.y)
		torches.append(t)
		return


func _build_grass() -> void:
	var cells := []
	for z in h:
		for x in w:
			if raw_at(Vector2i(x, z)) == "\"":
				cells.append(Vector2i(x, z))
	if cells.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Models.grass_tuft()
	mm.instance_count = cells.size() * 3
	for i in cells.size():
		var c: Vector2i = cells[i]
		grass_cells[c] = i
		for j in 3:
			var off := Vector3(randf_range(-0.55, 0.55), 0, randf_range(-0.55, 0.55))
			var t := Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * randf_range(0.8, 1.2)), cell_center(c) + off)
			mm.set_instance_transform(i * 3 + j, t)
	grass_mm = MultiMeshInstance3D.new()
	grass_mm.multimesh = mm
	var gm := ShaderMaterial.new()
	gm.shader = FOLIAGE
	gm.set_shader_parameter("albedo", Color(0.3, 0.6, 0.26))
	grass_mm.material_override = gm
	grass_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(grass_mm)


const FOLIAGE := preload("res://shaders/foliage.gdshader")


## A carpet of short swaying grass over every open meadow cell (one draw call).
func _build_lawn() -> void:
	if not (theme == "field" or theme == "sand" or theme == "snow"):
		return
	var per := 5 if theme == "field" else 2
	var cells := []
	for z in h:
		for x in w:
			var c := Vector2i(x, z)
			var ch := raw_at(c)
			if ch == "," or (ch == ":" and theme == "field" and (x * 7 + z * 13) % 5 == 0):
				if theme != "field" and (x * 31 + z * 17) % 3 != 0:
					continue
				cells.append(c)
	if cells.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = Models.grass_tuft()
	var n := 0
	var greens: Array
	match theme:
		"sand":
			greens = [Color(0.62, 0.6, 0.32), Color(0.7, 0.62, 0.36), Color(0.5, 0.55, 0.3)]
		"snow":
			greens = [Color(0.55, 0.65, 0.6), Color(0.7, 0.78, 0.78)]
		_:
			greens = [Color(0.32, 0.62, 0.27), Color(0.38, 0.68, 0.3), Color(0.28, 0.56, 0.25), Color(0.45, 0.7, 0.32)]
	mm.instance_count = cells.size() * per
	for c in cells:
		var path := raw_at(c) == ":"
		for j in per:
			var off := Vector3(randf_range(-0.95, 0.95), 0, randf_range(-0.95, 0.95))
			var hs := randf_range(0.35, 0.7) * (0.6 if path else 1.0)
			var t := Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3(randf_range(0.7, 1.1), hs, randf_range(0.7, 1.1))), cell_center(c) + off)
			mm.set_instance_transform(n, t)
			mm.set_instance_color(n, (greens[randi() % greens.size()] as Color).lightened(randf_range(-0.06, 0.08)))
			n += 1
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var gm := ShaderMaterial.new()
	gm.shader = FOLIAGE
	gm.set_shader_parameter("use_color", true)
	gm.set_shader_parameter("root_shade", 0.4)
	gm.set_shader_parameter("sway", 0.07)
	mi.material_override = gm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Scatter layer: pebbles, clover, fallen leaves, mushrooms, tiny wildflowers and
## stepping stones outdoors; rubble, twigs and old bones in the dungeons.
## Each kind is one MultiMesh, so it costs a handful of draw calls in total.
func _build_ground_details() -> void:
	var buckets := {}
	var near_tree := func(c: Vector2i) -> bool:
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1)]:
			var t := raw_at(c + d)
			if t == "T" or t == "Y":
				return true
		return false
	var near_wall := func(c: Vector2i) -> bool:
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if is_wallish(raw_at(c + d)):
				return true
		return false
	var add := func(kind: String, c: Vector2i, col: Color, sc := 1.0) -> void:
		if not buckets.has(kind):
			buckets[kind] = []
		var p := cell_center(c) + Vector3(randf_range(-0.85, 0.85), 0, randf_range(-0.85, 0.85))
		buckets[kind].append([p, col, sc])
	var leaf_cols := [Color(0.95, 0.55, 0.2), Color(0.85, 0.35, 0.2), Color(0.95, 0.78, 0.3), Color(0.6, 0.45, 0.25)]
	var bloom_cols := [Color(1, 1, 1), Color(1.0, 0.85, 0.3), Color(0.8, 0.65, 1.0), Color(1.0, 0.6, 0.7)]
	for z in h:
		for x in w:
			var c := Vector2i(x, z)
			var ch := raw_at(c)
			if theme == "field":
				if ch == ",":
					var r := randf()
					if r < 0.2:
						add.call("clover", c, Color(1, 1, 1), randf_range(0.8, 1.3))
					elif r < 0.3:
						add.call("bloom", c, bloom_cols[randi() % bloom_cols.size()], randf_range(0.8, 1.2))
					elif r < 0.36:
						add.call("pebble", c, Color(1, 1, 1), randf_range(0.7, 1.3))
					if near_tree.call(c):
						for k in 2:
							add.call("leaf", c, leaf_cols[randi() % leaf_cols.size()], randf_range(0.8, 1.2))
						if randf() < 0.25:
							add.call("mushroom", c, [Color(0.9, 0.25, 0.2), Color(0.85, 0.65, 0.4), Color(0.95, 0.9, 0.85)][randi() % 3], randf_range(0.8, 1.3))
						if randf() < 0.3:
							add.call("twig", c, Color(1, 1, 1))
				elif ch == ":":
					if randf() < 0.45:
						add.call("pebble", c, Color(0.95, 0.9, 0.85), randf_range(0.5, 1.0))
					if randf() < 0.08:
						add.call("stone", c, Color(1, 1, 1), randf_range(0.8, 1.1))
			elif theme == "sand":
				if ch == "," and randf() < 0.12:
					add.call("pebble", c, Color(0.85, 0.7, 0.55), randf_range(0.8, 1.6))
				if ch == "," and randf() < 0.04:
					add.call("bone", c, Color(1, 1, 1), randf_range(0.8, 1.3))
				if ch == "," and randf() < 0.06:
					add.call("twig", c, Color(0.85, 0.8, 0.7))
			elif theme == "snow":
				if ch == "," and randf() < 0.1:
					add.call("pebble", c, Color(0.7, 0.72, 0.8), randf_range(0.8, 1.5))
				if ch == "," and near_tree.call(c) and randf() < 0.4:
					add.call("twig", c, Color(0.8, 0.75, 0.7))
			elif is_floor(c) and ch != "!" and ch != "_":
				if near_wall.call(c) and randf() < 0.35:
					add.call("pebble", c, palette_floor().darkened(0.1), randf_range(0.6, 1.4))
				if (theme == "crypt" or theme == "ruins") and randf() < 0.03:
					add.call("bone", c, Color(1, 1, 1), randf_range(0.8, 1.2))
	var base_mat: ShaderMaterial = Models.mat(Color(1, 1, 1)).duplicate()
	base_mat.set_shader_parameter("use_vertex_color", true)
	base_mat.set_shader_parameter("rim_strength", 0.0)
	base_mat.next_pass = null
	for kind in buckets:
		var items: Array = buckets[kind]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = Models.clutter(kind)
		mm.instance_count = items.size()
		for i in items.size():
			var it: Array = items[i]
			var sc: float = it[2]
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * sc), it[0]))
			mm.set_instance_color(i, it[1])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = base_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)


## Dense woods beyond the map's edges, so the meadows feel tucked inside a real forest.
func _build_forest_edge() -> void:
	if not (theme == "field" or theme == "snow"):
		return
	var spots := []
	# the 2-cell rock border and a 7-cell ring outside the map
	for z in range(-7, h + 7):
		for x in range(-7, w + 7):
			var inside := x >= 0 and z >= 0 and x < w and z < h
			if inside:
				if x >= 2 and z >= 2 and x < w - 2 and z < h - 2:
					continue
				if raw_at(Vector2i(x, z)) != "#":
					continue
			if (x * 13 + z * 7) % 3 == 0 and inside:
				continue
			spots.append(Vector3(x * S + S * 0.5 + randf_range(-0.7, 0.7), 0.0, z * S + S * 0.5 + randf_range(-0.7, 0.7)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = Models.forest_tree(theme == "snow")
	mm.instance_count = spots.size()
	var tints := [Color(1, 1, 1), Color(0.9, 1.0, 0.85), Color(1.05, 1.05, 0.9), Color(0.85, 0.95, 0.95)]
	var y0 := 0.0
	for i in spots.size():
		var sp: Vector3 = spots[i]
		var gc := Vector2i(clampi(int(sp.x / S), 0, w - 1), clampi(int(sp.z / S), 0, h - 1))
		y0 = cell_center(gc).y
		var sc := randf_range(0.9, 1.45)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3(sc, sc * randf_range(0.9, 1.2), sc)), Vector3(sp.x, y0 + (WALL_H if raw_at(gc) == "#" else 0.0) - 0.1, sp.z)))
		mm.set_instance_color(i, tints[randi() % tints.size()])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var mt: ShaderMaterial = Models.mat(Color(1, 1, 1)).duplicate()
	mt.set_shader_parameter("use_vertex_color", true)
	mt.next_pass = null
	mi.material_override = mt
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Pitched roofs (with a chimney puffing smoke) over every block of house walls.
func _build_roofs() -> void:
	var seen := {}
	var palette := [Color(0.72, 0.28, 0.24), Color(0.3, 0.42, 0.7), Color(0.35, 0.55, 0.35), Color(0.6, 0.35, 0.6)]
	var idx := 0
	for z in h:
		for x in w:
			var c := Vector2i(x, z)
			if raw_at(c) != "H" or seen.has(c):
				continue
			var q := [c]
			seen[c] = true
			var mn := c
			var mx := c
			while not q.is_empty():
				var k: Vector2i = q.pop_back()
				mn = Vector2i(mini(mn.x, k.x), mini(mn.y, k.y))
				mx = Vector2i(maxi(mx.x, k.x), maxi(mx.y, k.y))
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var n: Vector2i = k + d
					if raw_at(n) == "H" and not seen.has(n):
						seen[n] = true
						q.append(n)
			var wx := (mx.x - mn.x + 1) * S
			var wz := (mx.y - mn.y + 1) * S
			var base := cell_center(mn)
			var center := Vector3(mn.x * S + wx * 0.5, base.y + 2.4, mn.y * S + wz * 0.5)
			var roof := Node3D.new()
			add_child(roof)
			roof.global_position = center
			var col: Color = palette[idx % palette.size()]
			idx += 1
			var along_x := wx >= wz
			var pr := PrismMesh.new()
			var rh := minf(wx, wz) * 0.42
			if along_x:
				pr.size = Vector3(wz + 0.7, rh, wx + 0.7)
				Models.part(roof, pr, Models.mat(col), Vector3(0, rh * 0.5, 0), Vector3(0, PI / 2, 0))
			else:
				pr.size = Vector3(wx + 0.7, rh, wz + 0.7)
				Models.part(roof, pr, Models.mat(col), Vector3(0, rh * 0.5, 0))
			# ridge cap and chimney
			var ridge_len := (wx if along_x else wz) + 0.8
			Models.part(roof, Models.box(Vector3(ridge_len, 0.14, 0.2) if along_x else Vector3(0.2, 0.14, ridge_len)), Models.mat(col.darkened(0.3)), Vector3(0, rh + 0.02, 0))
			var chim := Vector3(wx * 0.25, rh * 0.55, -wz * 0.15) if along_x else Vector3(-wx * 0.15, rh * 0.55, wz * 0.25)
			Models.part(roof, Models.box(Vector3(0.45, 1.1, 0.45)), Models.mat(Color(0.62, 0.42, 0.35)), chim + Vector3(0, 0.3, 0))
			var smoke := CPUParticles3D.new()
			smoke.amount = 8
			smoke.lifetime = 3.0
			smoke.direction = Vector3(0.2, 1, 0)
			smoke.spread = 12.0
			smoke.gravity = Vector3(0.25, 0.5, 0)
			smoke.initial_velocity_min = 0.4
			smoke.initial_velocity_max = 0.7
			smoke.scale_amount_min = 0.6
			smoke.scale_amount_max = 1.4
			var sm := SphereMesh.new()
			sm.radius = 0.22
			sm.height = 0.44
			sm.radial_segments = 6
			sm.rings = 3
			var smat := StandardMaterial3D.new()
			smat.albedo_color = Color(0.92, 0.92, 0.95, 0.55)
			smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			sm.material = smat
			smoke.mesh = sm
			smoke.position = chim + Vector3(0, 0.95, 0)
			roof.add_child(smoke)
			# a front door on the street side (south)
			var door_x := mn.x * S + wx * 0.5
			var door := Node3D.new()
			add_child(door)
			door.global_position = Vector3(door_x, base.y, mx.y * S + S + 0.02)
			Models.part(door, Models.box(Vector3(0.9, 1.5, 0.08)), Models.mat(Color(0.5, 0.32, 0.2)), Vector3(0, 0.75, 0))
			Models.part(door, Models.sphere(0.05), Models.mat(Color(1.0, 0.8, 0.3), 0.4), Vector3(0.3, 0.75, 0.06))
			Models.part(door, Models.box(Vector3(1.2, 0.12, 0.25)), Models.mat(Color(0.45, 0.3, 0.2)), Vector3(0, 1.6, 0.1))


## Flower beds: little coloured flower heads on stems, swaying in the wind.
func _build_flowers() -> void:
	var cells := []
	for z in h:
		for x in w:
			if raw_at(Vector2i(x, z)) == "*":
				cells.append(Vector2i(x, z))
	if cells.is_empty():
		return
	var per := 6
	var cols := [Color(1.0, 0.45, 0.55), Color(1.0, 0.9, 0.35), Color(0.65, 0.55, 1.0), Color(1.0, 1.0, 1.0), Color(1.0, 0.6, 0.3), Color(0.5, 0.8, 1.0)]
	var stems := MultiMesh.new()
	stems.transform_format = MultiMesh.TRANSFORM_3D
	stems.mesh = Models.grass_tuft()
	stems.instance_count = cells.size() * 2
	var heads := MultiMesh.new()
	heads.transform_format = MultiMesh.TRANSFORM_3D
	heads.use_colors = true
	heads.mesh = Models.flower_head()
	heads.instance_count = cells.size() * per
	for i in cells.size():
		var c: Vector2i = cells[i]
		var bed_col: Color = cols[(c.x * 7 + c.y * 3) % cols.size()]
		for j in 2:
			stems.set_instance_transform(i * 2 + j, Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3(1, 0.7, 1)), cell_center(c) + Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6))))
		for j in per:
			var t := Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * randf_range(0.8, 1.2)), cell_center(c) + Vector3(randf_range(-0.8, 0.8), 0, randf_range(-0.8, 0.8)))
			heads.set_instance_transform(i * per + j, t)
			heads.set_instance_color(i * per + j, bed_col if randf() < 0.7 else cols[randi() % cols.size()])
	var sm := ShaderMaterial.new()
	sm.shader = FOLIAGE
	sm.set_shader_parameter("albedo", Color(0.3, 0.62, 0.28))
	var hm := ShaderMaterial.new()
	hm.shader = FOLIAGE
	hm.set_shader_parameter("use_color", true)
	hm.set_shader_parameter("sway", 0.08)
	for pair in [[stems, sm], [heads, hm]]:
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = pair[0]
		mi.material_override = pair[1]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)


var water_cells: Array = []
var plates: Array = []
var reticle: Node3D
var reticle_target: Node3D
var _clear_t := 0.5


func set_reticle(t: Node3D) -> void:
	reticle_target = t
	if reticle == null:
		reticle = Node3D.new()
		add_child(reticle)
		for i in 4:
			var arm := Node3D.new()
			arm.rotation.y = i * PI / 2
			reticle.add_child(arm)
			var pr := PrismMesh.new()
			pr.size = Vector3(0.35, 0.3, 0.06)
			var tri := Models.part(arm, pr, Models.mat(Color(1.0, 0.35, 0.3), 1.5, false), Vector3(0, 0, 0.85), Vector3(-PI / 2, 0, 0))
			tri.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	reticle.visible = t != null


func _puzzles(delta: float) -> void:
	if reticle and reticle_target:
		if is_instance_valid(reticle_target):
			reticle.global_position = reticle_target.global_position + Vector3(0, 0.15, 0)
			reticle.rotation.y += delta * 3.0
			var s := 1.0 + sin(Time.get_ticks_msec() * 0.01) * 0.1
			reticle.scale = Vector3(s, 1, s)
		else:
			set_reticle(null)
	# floor switches: all plates of a group pressed -> open its bars
	if not plates.is_empty():
		var groups := {}
		for pl in plates:
			pl.update_state(self)
			if not groups.has(pl.switch_id):
				groups[pl.switch_id] = true
			if not pl.pressed:
				groups[pl.switch_id] = false
		for id in groups:
			if groups[id] and not Session.marked(level_id, plates.filter(func(q): return q.switch_id == id)[0].cell):
				trigger_switch(id, plates.filter(func(q): return q.switch_id == id)[0].cell)
	# defeat every enemy in a room to open its bars
	_clear_t -= delta
	if _clear_t <= 0.0 and L.has("clear"):
		_clear_t = 0.5
		for id in L["clear"]:
			var r: Rect2i = L["clear"][id]
			if Session.marked(level_id, r.position) or not r.has_point(cell_of(player.global_position)):
				continue
			var left := 0
			for e in get_tree().get_nodes_in_group("enemy"):
				if r.has_point(cell_of(e.global_position)):
					left += 1
			if left == 0:
				Session.mark(level_id, r.position)
				trigger_switch(id, r.position)
var _fish_t := 2.0
var fireflies: CPUParticles3D
var _spring_t := 0.0


## Lily pads on the lake, fish that jump, fireflies at night, sparkles on the spring.
func _build_water_life() -> void:
	for z in h:
		for x in w:
			if is_water(Vector2i(x, z)):
				water_cells.append(Vector2i(x, z))
	if L["outdoor"]:
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		for c in water_cells:
			if c.y >= 37 and rng.randf() < 0.12 and raw_at(c) == "~":
				var lp := Critters.lily_pad()
				add_child(lp)
				lp.global_position = cell_center(c) + Vector3(rng.randf_range(-0.5, 0.5), -0.24, rng.randf_range(-0.5, 0.5))
				lp.rotation.y = rng.randf() * TAU
		fireflies = CPUParticles3D.new()
		fireflies.amount = 40
		fireflies.lifetime = 5.0
		fireflies.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		fireflies.emission_box_extents = Vector3(12, 1.2, 9)
		fireflies.gravity = Vector3(0, 0.05, 0)
		fireflies.initial_velocity_min = 0.1
		fireflies.initial_velocity_max = 0.4
		fireflies.spread = 180.0
		var fm := SphereMesh.new()
		fm.radius = 0.05
		fm.height = 0.1
		fm.radial_segments = 4
		fm.rings = 2
		var fmat := StandardMaterial3D.new()
		fmat.albedo_color = Color(0.9, 1.0, 0.5)
		fmat.emission_enabled = true
		fmat.emission = Color(0.85, 1.0, 0.4)
		fmat.emission_energy_multiplier = 4.0
		fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fm.material = fmat
		fireflies.mesh = fm
		fireflies.emitting = false
		add_child(fireflies)
		for z in h:
			for x in w:
				if raw_at(Vector2i(x, z)) == "S" and raw_at(Vector2i(x - 1, z)) == "S" and raw_at(Vector2i(x + 1, z)) == "S" and raw_at(Vector2i(x, z - 1)) == "S":
					var sp := CPUParticles3D.new()
					sp.amount = 20
					sp.lifetime = 2.0
					sp.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
					sp.emission_box_extents = Vector3(2.5, 0.1, 2.5)
					sp.gravity = Vector3(0, 0.6, 0)
					sp.initial_velocity_min = 0.2
					sp.initial_velocity_max = 0.6
					var smesh := SphereMesh.new()
					smesh.radius = 0.06
					smesh.height = 0.12
					smesh.radial_segments = 4
					smesh.rings = 2
					var smat := StandardMaterial3D.new()
					smat.albedo_color = Color(1.0, 0.7, 0.95)
					smat.emission_enabled = true
					smat.emission = Color(1.0, 0.6, 1.0)
					smat.emission_energy_multiplier = 3.0
					smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
					smesh.material = smat
					sp.mesh = smesh
					add_child(sp)
					sp.global_position = cell_center(Vector2i(x, z)) + Vector3(0, 0.2, 0)
					var sl := OmniLight3D.new()
					sl.light_color = Color(1.0, 0.6, 1.0)
					sl.light_energy = 1.5
					sl.omni_range = 6.0
					add_child(sl)
					sl.global_position = cell_center(Vector2i(x, z)) + Vector3(0, 1.0, 0)


func _ambient_life(delta: float) -> void:
	if player == null:
		return
	if fireflies:
		fireflies.global_position = player.global_position + Vector3(0, 1.0, 0)
		fireflies.emitting = is_night()
	var snow := get_node_or_null("Snow")
	if snow:
		snow.global_position = player.global_position + Vector3(0, 7.0, 0)
	# fish jump now and then in nearby water
	_fish_t -= delta
	if _fish_t <= 0.0 and not water_cells.is_empty():
		_fish_t = randf_range(1.5, 4.0)
		for tries in 8:
			var c: Vector2i = water_cells[randi() % water_cells.size()]
			if cell_center(c).distance_to(player.global_position) < 12.0:
				FishJump.spawn(self, cell_center(c))
				break
	# the Paint Spring heals
	if raw_at(cell_of(player.global_position)) == "S" and player.st == Player.St.NORMAL:
		_spring_t -= delta
		player.energy = player.paint_max
		if _spring_t <= 0.0 and player.hp < player.max_hp:
			_spring_t = 0.4
			player.hp = min(player.max_hp, player.hp + 1)
			sfx.play("heal", 0.0, -6.0)
			Fx.burst(self, player.global_position + Vector3(0, 1.0, 0), Color(1.0, 0.6, 0.9), 6, 2.0, 0.08)


func cut_grass(center: Vector3, radius: float) -> void:
	var c0 := cell_of(center)
	var r := int(ceil(radius / S)) + 1
	for dz in range(-r, r + 1):
		for dx in range(-r, r + 1):
			var c := c0 + Vector2i(dx, dz)
			if not grass_cells.has(c) or raw_at(c) != "\"":
				continue
			if cell_center(c).distance_to(Vector3(center.x, 0, center.z)) > radius + 0.9:
				continue
			var i: int = grass_cells[c]
			for j in 3:
				grass_mm.multimesh.set_instance_transform(i * 3 + j, Transform3D(Basis().scaled(Vector3.ONE * 0.001), cell_center(c)))
			set_cell(c, floor_char())
			Fx.burst(self, cell_center(c) + Vector3(0, 0.4, 0), Color(0.4, 0.8, 0.35), 7, 3.0, 0.12)
			sfx.play("grass", 0.2, -10.0)
			var roll := randf()
			if roll < 0.22:
				Pickup.spawn(self, "coin", cell_center(c))
			elif roll < 0.27:
				Pickup.spawn(self, "heart", cell_center(c))
			elif roll < 0.31 and Session.has_item("bow"):
				Pickup.spawn(self, "arrows", cell_center(c))


# ------------------------------------------------------------------ settings
func apply_settings() -> void:
	var st := Session.settings
	AudioServer.set_bus_volume_db(0, 0.0)
	music.set_volume(float(st["music"]))
	sfx.volume = float(st["sfx"])
	var high: bool = st["quality"] == "high"
	sun.shadow_enabled = high
	env.glow_enabled = high
	get_viewport().scaling_3d_scale = 1.0 if high else 0.75
	InputSetup.apply_swap(st["swap_ab"])
	touch.scale_ui = float(st["touch_size"])
	CAM_OFFSET = CAM_CLASSIC if st.get("camera", "3d") == "classic" else CAM_3D
	if cam:
		cam.rotation = Vector3(-atan2(CAM_OFFSET.y, CAM_OFFSET.z), 0, 0)
	hud.show_fps = st["show_fps"]


# ------------------------------------------------------------------ loop
func _process(delta: float) -> void:
	_door_msg_cd -= delta
	var t := Time.get_ticks_msec() / 1000.0
	for i in torches.size():
		var l: OmniLight3D = torches[i]["light"]
		l.light_energy = 1.5 + sin(t * 9.0 + i * 1.7) * 0.15 + sin(t * 23.0 + i) * 0.08
	if L["outdoor"]:
		_day_night()
	if _hitstop > 0.0:
		_hitstop -= delta / max(Engine.time_scale, 0.01)
		if _hitstop <= 0.0:
			Engine.time_scale = 1.0
	match state:
		"play":
			Session.data["play_time"] += delta
			if Input.is_action_just_pressed("pause"):
				menu.open_pause()
			_check_hints()
			_ambient_life(delta)
			_puzzles(delta)
			_explore_t -= delta
			if _explore_t <= 0.0:
				_explore_t = 0.25
				_mark_explored()
			_check_warp()
	_update_camera(delta)


func _notification(what: int) -> void:
	if (what == NOTIFICATION_WM_GO_BACK_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED) and state == "play":
		menu.open_pause()


func is_playing() -> bool:
	return state == "play"


func _day_night() -> void:
	# 0 = dawn, 0.25 = noon, 0.5 = dusk, 0.75 = midnight
	var k := fmod(float(Session.data["play_time"]) / DAY_LENGTH + 0.1, 1.0)
	var day: float = clamp(sin(k * TAU) * 1.6 + 0.35, 0.0, 1.0)
	sun.light_energy = lerp(0.15, 0.75, day)
	sun.light_color = Color(0.55, 0.6, 1.0).lerp(Color(1.0, 0.93, 0.82), day)
	var dusk: float = clamp(1.0 - abs(sin(k * TAU)) * 3.0, 0.0, 1.0)
	sun.light_color = sun.light_color.lerp(Color(1.0, 0.6, 0.4), dusk * 0.6)
	sun.rotation_degrees = Vector3(-35 - 30 * day, 28 + k * 120.0, 0)
	env.background_color = Color(0.06, 0.07, 0.16).lerp(Color(0.45, 0.62, 0.85), day)
	env.ambient_light_color = Color(0.28, 0.32, 0.58).lerp(Color(0.5, 0.55, 0.78), day)
	for lp in lamps:
		lp.set_lit(day < 0.55)


func is_night() -> bool:
	return L["outdoor"] and sun.light_energy < 0.35


func _update_camera(delta: float) -> void:
	if player == null or state == "title":
		return
	var target := player.global_position + CAM_OFFSET
	target += Vector3(player.facing.x, 0, player.facing.z) * 1.2
	if player.target and is_instance_valid(player.target):
		var mid := (player.target.global_position - player.global_position) * 0.35
		target += Vector3(mid.x, 0, mid.z)
	elif boss and is_instance_valid(boss) and boss.is_in_group("enemy"):
		# boss camera: keep the boss in the shot as well as Rook
		var bm := (boss.global_position - player.global_position) * 0.4
		bm.y = 0.0
		target += bm.limit_length(5.0) + Vector3(0, 1.5, 1.5)
	RenderingServer.global_shader_parameter_set("player_pos", player.global_position)
	cam.global_position = cam.global_position.lerp(target, 1.0 - exp(-5.0 * delta))
	if shake > 0.0:
		shake = max(0.0, shake - delta)
		cam.global_position += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake * 0.8


func add_shake(amount: float) -> void:
	shake = max(shake, amount)


func hitstop(t: float) -> void:
	_hitstop = t
	Engine.time_scale = 0.05


func rumble(weak: float, strong: float, time: float) -> void:
	if not Session.settings.get("vibration", true):
		return
	for id in Input.get_connected_joypads():
		Input.start_joy_vibration(id, weak, strong, time)
	if Input.get_connected_joypads().is_empty() and OS.has_feature("mobile"):
		Input.vibrate_handheld(int(time * 1000.0))


func _check_hints() -> void:
	var c := cell_of(player.global_position)
	for hnt in L["hints"]:
		var r: Rect2i = hnt[0]
		if r.has_point(c) and not hints_shown.has(r):
			hints_shown[r] = true
			if str(hnt[1]).begins_with("scene:"):
				Story2.scene(self, str(hnt[1]).substr(6))
			elif hnt[1] == "boss":
				if boss and is_instance_valid(boss):
					boss.wake()
					boss_awake = true
					music.play_track("boss")
			else:
				hud.toast(hnt[1], 4.0)
	var near := ""
	for sc in sign_nodes:
		if player.global_position.distance_to(cell_center(sc)) < 2.4:
			near = meta.get(sc, "")
	hud.set_sign(near)


func _check_warp() -> void:
	var c := cell_of(player.global_position)
	if meta.has(c) and meta[c] is Array and player.st == Player.St.NORMAL:
		var dest: Array = meta[c]
		go_to(dest[0], dest[1])


## Saves and rebuilds the scene in another level.
func go_to(level: String, spawn: Vector2i, msg := "") -> void:
	if player.riding:
		player.dismount()
	if horse and level_id == "field":
		Session.data["horse_pos"] = [horse.global_position.x, horse.global_position.z]
	state = "cutscene"
	sync_player()
	Session.data["level"] = level
	Session.data["spawn"] = [spawn.x, spawn.y]
	Session.data["location"] = LevelData.get_level(level)["name"]
	Session.transition_msg = msg
	Engine.time_scale = 1.0
	await hud.fade_out()
	Session.save()
	get_tree().reload_current_scene()


## Copies the live player stats into the save data.
func sync_player() -> void:
	if player == null:
		return
	Session.data["hp"] = max(player.hp, 2)
	_store_explored()


# ------------------------------------------------------------------ explored map
func _load_explored() -> void:
	explored.resize(w * h)
	explored.fill(0)
	var s: String = Session.data["explored"].get(level_id, "")
	if s.length() == w * h:
		for i in s.length():
			explored[i] = 1 if s[i] == "1" else 0


func _store_explored() -> void:
	var s := ""
	for b in explored:
		s += "1" if b else "0"
	Session.data["explored"][level_id] = s


func _mark_explored() -> void:
	var c := cell_of(player.global_position)
	for dz in range(-4, 5):
		for dx in range(-5, 6):
			var p := c + Vector2i(dx, dz)
			if p.x >= 0 and p.y >= 0 and p.x < w and p.y < h:
				explored[p.y * w + p.x] = 1


func is_explored(c: Vector2i) -> bool:
	return explored[c.y * w + c.x] == 1


# ------------------------------------------------------------------ interaction
## Called when A is pressed: talk to NPCs or open chests in front of the hero.
func try_interact() -> bool:
	var p := player.global_position
	var f := player.facing
	if player.carrying == null:
		for pot in get_tree().get_nodes_in_group("pot"):
			var to: Vector3 = pot.global_position - p
			to.y = 0
			if to.length() < 1.8 and f.dot(to.normalized()) > 0.3:
				var vis := Models.pot()
				add_child(vis)
				vis.global_position = pot.global_position
				pot.queue_free()
				player.lift(vis)
				return true
	for n in npcs:
		var to: Vector3 = n.global_position - p
		to.y = 0
		if to.length() < 2.0 and (to.length() < 1.0 or f.dot(to.normalized()) > 0.2):
			Story.talk(self, n)
			return true
	for a in get_tree().get_nodes_in_group("interactable"):
		var to: Vector3 = a.global_position - p
		to.y = 0
		if a.visible and to.length() < 1.8 and (to.length() < 0.9 or f.dot(to.normalized()) > 0.0):
			a.interact()
			return true
	for c in chests:
		var ch: Chest = chests[c]
		var to: Vector3 = ch.global_position - p
		to.y = 0
		if not ch.opened and to.length() < 2.4 and f.dot(to.normalized()) > 0.3:
			open_chest(ch)
			return true
	return false


func open_chest(ch: Chest) -> void:
	state = "cutscene"
	ch.open()
	Session.mark(level_id, ch.cell)
	sfx.play("chest", 0.0)
	await get_tree().create_timer(0.4).timeout
	await give(ch.contents, true)
	state = "play"
	Session.save()


## Gives an item/reward. `fanfare` shows the hold-it-up pose and a message box.
func give(kind: String, fanfare := false) -> void:
	var msg := ""
	match kind:
		"bow":
			Session.give_item("bow")
			Session.data["arrows"] = max(int(Session.data["arrows"]), 20)
			msg = "You got the PAINT BOW!\nPress X to fire. Paint arrows hit eye switches and far-off foes. (Y switches items.)"
		"grapple":
			Session.give_item("grapple")
			msg = "You got the GRAPPLE BRUSH!\nIt paints a line to posts... or walls, and pulls you along. Hit a wall and you merge straight in!"
		"fire_arrows":
			Session.give_item("fire_arrows")
			Session.data["arrows"] = max(int(Session.data["arrows"]), 20)
			msg = "You got FIRE ARROWS!\nEquip them with Y. They light braziers, melt ice and burn bushes (costs paint)."
		"ice_arrows":
			Session.give_item("ice_arrows")
			msg = "You got ICE ARROWS!\nFreeze water into ice you can walk on, and freeze enemies solid (costs paint)."
		"ring":
			Session.give_item("ring")
			msg = "You got the PAINT RING!\nThrow it with X. It comes back! It stuns foes, hits far switches, cuts grass and fetches items. Pass it through a lit brazier to set it ablaze!"
		"hammer":
			Session.give_item("hammer")
			msg = "You got the FORGE HAMMER!\nPress X for a mighty POUND: stuns foes, flips shelled ones, smashes rocks and flattens wooden pegs."
		"ink_strike":
			Session.set_flag("ink_strike")
			msg = "You learned the INK STRIKE!\nWhile merged in a wall, press A to burst out with a slash."
		"whistle":
			Session.give_item("whistle")
			msg = "You got the HORSE WHISTLE!\nUse it (X) in the overworld to call Dapple. Press A next to her to ride."
		"bombs":
			Session.give_item("bombs")
			Session.data["bombs"] = max(int(Session.data["bombs"]), 5)
			msg = "You got INK BOMBS!\nPress X to drop one. They blast cracked walls."
		"map":
			Session.set_flag("map:" + level_id)
			msg = "You got the DUNGEON MAP!\nOpen the pause menu to see every room."
		"compass":
			Session.set_flag("compass:" + level_id)
			msg = "You got the COMPASS!\nThe map now shows chests and the boss."
		"key":
			Session.add_key(level_id, 1)
			msg = "You got a SMALL KEY!"
		"bosskey":
			Session.data["boss_key"][level_id] = true
			msg = "You got the BOSS KEY!"
		"heart_piece":
			Session.data["heart_pieces"] = int(Session.data["heart_pieces"]) + 1
			if int(Session.data["heart_pieces"]) % 4 == 0:
				Session.data["max_hp"] = int(Session.data["max_hp"]) + 2
				player.max_hp = int(Session.data["max_hp"])
				player.hp = player.max_hp
				msg = "You got a PIECE OF HEART!\nFour pieces... your life grows by one heart!"
			else:
				msg = "You got a PIECE OF HEART! (%d/4)" % (int(Session.data["heart_pieces"]) % 4)
		"heart_container":
			Session.data["max_hp"] = int(Session.data["max_hp"]) + 2
			player.max_hp = int(Session.data["max_hp"])
			player.hp = player.max_hp
			msg = "You got a HEART CONTAINER!\nYour life grows by one heart."
		"coins20":
			add_coins(20)
			msg = "You found 20 paint drops!"
		"coins50":
			add_coins(50)
			msg = "You found 50 paint drops!"
	if fanfare and msg != "":
		state = "cutscene"
		player.hold_up(kind)
		sfx.play("fanfare", 0.0, -3.0)
		await dialogue.say([["", msg]])
		player.hold_up("")
		state = "play"


func add_coins(n: int) -> void:
	Session.data["coins"] = min(999, int(Session.data["coins"]) + n)


# ------------------------------------------------------------------ doors, switches
func try_open_door(d: Door) -> void:
	if state != "play":
		return
	if d.boss_door:
		if Session.data["boss_key"].get(level_id, false):
			Session.data["boss_key"][level_id] = false
			_open(d)
		elif _door_msg_cd <= 0.0:
			_door_msg_cd = 2.0
			sfx.play("deny")
			hud.toast("A huge sealed door. You need this dungeon's Boss Key.", 2.0)
	else:
		if Session.keys_for(level_id) > 0:
			Session.add_key(level_id, -1)
			_open(d)
		elif _door_msg_cd <= 0.0:
			_door_msg_cd = 2.0
			sfx.play("deny")
			hud.toast("Locked. You need a small key.", 2.0)


func _open(d: Door) -> void:
	set_cell(d.cell, ".")
	Session.mark(level_id, d.cell)
	sfx.play("door", 0.0)
	add_shake(0.15)
	d.open()
	Session.save()


func trigger_switch(id: String, switch_cell: Vector2i) -> void:
	Session.mark(level_id, switch_cell)
	sfx.play("key", 0.0)
	hud.toast("Click! Something opened.", 2.0)
	for b in bars.get(id, []):
		if not is_instance_valid(b):
			continue
		set_cell(b.cell, floor_char())
		Session.mark(level_id, b.cell)
		b.open()
	Session.save()


func blast(center: Vector3, radius: float) -> void:
	add_shake(0.35)
	rumble(0.5, 0.8, 0.25)
	sfx.play("boom", 0.05)
	Fx.burst(self, center + Vector3(0, 0.5, 0), Color(0.55, 0.3, 0.9), 22, 7.0, 0.22)
	Fx.ring(self, center, Color(0.75, 0.5, 1.0), radius, 0.35)
	for n in get_tree().get_nodes_in_group("hittable"):
		if not is_instance_valid(n):
			continue
		var to: Vector3 = n.global_position - center
		to.y = 0
		if to.length() < radius + 0.4:
			if n.has_method("blast_hit"):
				n.blast_hit(to.normalized())
			else:
				n.take_hit(2, to.normalized())
	var pd := player.global_position - center
	pd.y = 0
	if pd.length() < radius:
		player.hurt(2, center)
	for rk in get_tree().get_nodes_in_group("rock"):
		if rk.global_position.distance_to(center) < radius + 0.6:
			rk.crumble()
	for cw in get_tree().get_nodes_in_group("cracked"):
		if cw.global_position.distance_to(center) < radius + 1.1:
			set_cell(cw.cell, floor_char())
			Session.mark(level_id, cw.cell)
			cw.crumble()
			sfx.play("secret", 0.0)
			hud.toast("A secret passage!", 2.0)
			Session.save()
	cut_grass(center, radius)


# ------------------------------------------------------------------ pickups / bosses
func collect(kind: String) -> void:
	match kind:
		"heart":
			player.hp = min(player.max_hp, player.hp + 2)
			sfx.play("pickup")
		"coin":
			add_coins(1)
			sfx.play("coin", 0.1)
		"coin5":
			add_coins(5)
			sfx.play("coin", 0.1)
		"arrows":
			Session.data["arrows"] = min(Session.arrow_cap(), int(Session.data["arrows"]) + 5)
			sfx.play("pickup")
		"bomb_drop":
			Session.data["bombs"] = min(Session.bomb_cap(), int(Session.data["bombs"]) + 2)
			sfx.play("pickup")
		"key":
			Session.add_key(level_id, 1)
			sfx.play("key", 0.0)
			hud.toast("Got a small key!", 2.0)
		"bosskey":
			Session.data["boss_key"][level_id] = true
			sfx.play("key", 0.0)
			hud.toast("Got the BOSS KEY!", 3.0)
		"heart_container":
			give("heart_container", true)
		"sunstone", "moonstone":
			Story.got_stone(self, kind)
		"prism":
			Story.got_prism(self)
		"ochre", "crimson":
			Story2.got_pigment(self, kind)
		"heart_piece":
			give("heart_piece", true)
		"hue":
			Session.data["hues"] = int(Session.data.get("hues", 0)) + 1
			sfx.play("secret", 0.0, -4.0)
			hud.toast("A LOST HUE! (%d/30)  Show Brushwick how many you've found." % int(Session.data["hues"]), 3.0)
			Session.save()


func boss_defeated(pos: Vector3) -> void:
	hud.set_boss(0, 0, "")
	boss_awake = false
	music.play_track(L["music"])
	if level_id == "spire_top":
		Story.vaun_defeated(self)
		return
	if level_id == "ruins" or level_id == "forge":
		Session.set_flag("beat_" + level_id)
		Session.save()
		Pickup.spawn(self, "heart_container", pos + Vector3(-2.5, 0, 2.0))
		Pickup.spawn(self, "ochre" if level_id == "ruins" else "crimson", pos + Vector3(0, 0, 2.0))
		return
	if level_id == "gallery":
		Session.set_flag("curator_beaten")
		Session.save()
		Story2.curator_defeated(self)
		return
	if level_id == "temple":
		Session.set_flag("beat_temple")
		Session.save()
		Pickup.spawn(self, "heart_container", pos + Vector3(-2.5, 0, 2.0))
		Pickup.spawn(self, "prism", pos + Vector3(0, 0, 2.0))
		return
	var stone := "sunstone" if level_id == "keep" else "moonstone"
	Session.set_flag("beat_" + level_id)
	Session.save()
	if level_id == "crypt":
		Story.rescue_mira(self)
	hud.toast("The guardian falls... a light appears!", 3.0)
	var at := cell_center(Vector2i(16, 6)) if level_id == "keep" else cell_center(Vector2i(18, 3))
	Pickup.spawn(self, "heart_container", at + Vector3(-2.0, 0, 1.0))
	Pickup.spawn(self, stone, at)


func game_over() -> void:
	state = "dead"
	music.stop()
	await get_tree().create_timer(1.2).timeout
	menu.open_game_over()


func continue_after_death() -> void:
	Session.data["hp"] = int(Session.data["max_hp"])
	_store_explored()
	await hud.fade_out()
	get_tree().reload_current_scene()
