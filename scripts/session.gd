class_name Session
## Everything that persists: the active save slot (3 JSON files in user://), the
## settings file, and the level/spawn to load next. The scene is rebuilt from this
## data every time the hero changes level, dies or loads a save.

const SLOTS := 3
const SETTINGS_PATH := "user://settings.json"

static var slot := -1
static var data := {}
static var settings := {}
static var transition_msg := ""
static var _settings_loaded := false


static func default_data() -> Dictionary:
	return {
		"version": 2,
		"level": "field",
		"spawn": [9, 30],
		"hp": 8,
		"max_hp": 8,
		"paint_max": 100.0,
		"coins": 0,
		"arrows": 0,
		"bombs": 0,
		"items": [],
		"cur_item": "",
		"keys": {},
		"boss_key": {},
		"marks": {},
		"flags": {},
		"heart_pieces": 0,
		"play_time": 0.0,
		"explored": {},
		"location": "Brushwick Village",
	}


static func default_settings() -> Dictionary:
	return {
		"music": 0.7,
		"sfx": 0.9,
		"vibration": true,
		"touch_size": 1.0,
		"swap_ab": false,
		"quality": "high",
		"show_fps": false,
		"camera": "3d",
	}


# ------------------------------------------------------------------ slots
static func path(s: int) -> String:
	return "user://save_%d.json" % s


static func slot_summary(s: int) -> Dictionary:
	if not FileAccess.file_exists(path(s)):
		return {}
	var f := FileAccess.open(path(s), FileAccess.READ)
	if f == null:
		return {}
	var d = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}


static func new_game(s: int) -> void:
	slot = s
	data = default_data()
	save()


static func load_slot(s: int) -> bool:
	var d := slot_summary(s)
	if d.is_empty():
		return false
	slot = s
	data = default_data()
	data.merge(d, true)
	return true


static func erase(s: int) -> void:
	if FileAccess.file_exists(path(s)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path(s)))


static func save() -> void:
	if slot < 0:
		return
	var f := FileAccess.open(path(slot), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))


# ------------------------------------------------------------------ helpers
static func flag(name: String) -> bool:
	return data.get("flags", {}).get(name, false)


static func set_flag(name: String, v := true) -> void:
	data["flags"][name] = v


static func mark_key(level: String, c: Vector2i) -> String:
	return "%s:%d,%d" % [level, c.x, c.y]


## Remembers that something at a cell (door, chest, cracked wall, key...) is used up.
static func mark(level: String, c: Vector2i) -> void:
	data["marks"][mark_key(level, c)] = true


static func marked(level: String, c: Vector2i) -> bool:
	return data["marks"].has(mark_key(level, c))


static func keys_for(level: String) -> int:
	return int(data["keys"].get(level, 0))


static func add_key(level: String, n: int) -> void:
	data["keys"][level] = keys_for(level) + n


static func arrow_cap() -> int:
	return 99 if flag("quiver") else 50


static func bomb_cap() -> int:
	return 40 if flag("bombbag") else 20


static func has_item(item: String) -> bool:
	return item in data["items"]


static func give_item(item: String) -> void:
	if not has_item(item):
		data["items"].append(item)
	if data["cur_item"] == "":
		data["cur_item"] = item


# ------------------------------------------------------------------ settings
static func load_settings() -> void:
	if _settings_loaded:
		return
	_settings_loaded = true
	settings = default_settings()
	if FileAccess.file_exists(SETTINGS_PATH):
		var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f else null
		if d is Dictionary:
			settings.merge(d, true)


static func save_settings() -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(settings))
