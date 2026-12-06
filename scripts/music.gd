class_name Music
extends Node
## Procedural chiptune: each track is composed from a seed (chords, melody, bass,
## arpeggio, drums), rendered once in a background thread and cached for the session.

const RATE := 16000

static var cache := {}       # track name -> AudioStreamWAV
static var building := {}    # track name -> task id
static var mutex := Mutex.new()

var player: AudioStreamPlayer
var want := ""
var volume := 0.7

const TRACKS := {
	"title":    {"bpm": 92,  "root": 57, "minor": false, "chords": [0, 5, 3, 4], "seed": 7,  "drums": false, "lead": 0.5},
	"field":    {"bpm": 118, "root": 60, "minor": false, "chords": [0, 4, 5, 3, 0, 4, 3, 4], "seed": 21, "drums": true, "lead": 0.25},
	"dungeon":  {"bpm": 100, "root": 57, "minor": true,  "chords": [0, 5, 3, 4], "seed": 33, "drums": true, "lead": 0.5},
	"dungeon2": {"bpm": 88,  "root": 55, "minor": true,  "chords": [0, 3, 5, 4], "seed": 48, "drums": false, "lead": 0.5},
	"boss":     {"bpm": 150, "root": 52, "minor": true,  "chords": [0, 0, 5, 4], "seed": 66, "drums": true, "lead": 0.25},
	"snow":     {"bpm": 96,  "root": 62, "minor": true,  "chords": [0, 3, 4, 0, 5, 3, 4, 4], "seed": 77, "drums": false, "lead": 0.5},
	"temple":   {"bpm": 104, "root": 59, "minor": true,  "chords": [0, 5, 0, 4], "seed": 82, "drums": true, "lead": 0.5},
	"dunes":    {"bpm": 112, "root": 62, "minor": true,  "chords": [0, 1, 0, 5, 0, 1, 3, 4], "seed": 103, "drums": true, "lead": 0.25},
	"ruins":    {"bpm": 96,  "root": 57, "minor": true,  "chords": [0, 1, 4, 0], "seed": 111, "drums": true, "lead": 0.5},
	"forge":    {"bpm": 132, "root": 50, "minor": true,  "chords": [0, 0, 3, 4, 0, 0, 5, 4], "seed": 127, "drums": true, "lead": 0.25},
	"gallery":  {"bpm": 90,  "root": 59, "minor": true,  "chords": [0, 5, 3, 4, 0, 5, 4, 0], "seed": 139, "drums": false, "lead": 0.5},
	"rival":    {"bpm": 160, "root": 55, "minor": true,  "chords": [0, 3, 0, 4], "seed": 151, "drums": true, "lead": 0.25},
	"escape":   {"bpm": 176, "root": 53, "minor": true,  "chords": [0, 4, 3, 4], "seed": 163, "drums": true, "lead": 0.25},
	"final":    {"bpm": 156, "root": 50, "minor": true,  "chords": [0, 5, 1, 4, 0, 5, 3, 4], "seed": 177, "drums": true, "lead": 0.25},
	"ending":   {"bpm": 84,  "root": 60, "minor": false, "chords": [0, 4, 5, 3, 0, 4, 3, 0], "seed": 91, "drums": false, "lead": 0.5},
}


func _ready() -> void:
	player = AudioStreamPlayer.new()
	add_child(player)


func set_volume(v: float) -> void:
	volume = v
	if player:
		player.volume_db = linear_to_db(max(v, 0.001)) - 8.0


func play_track(name: String) -> void:
	want = name
	if _cached(name):
		_start(name)
	elif not building.has(name):
		building[name] = WorkerThreadPool.add_task(_build.bind(name))


func stop() -> void:
	want = ""
	player.stop()


static func _cached(name: String) -> bool:
	mutex.lock()
	var ok := cache.has(name)
	mutex.unlock()
	return ok


func _start(name: String) -> void:
	mutex.lock()
	var stream: AudioStreamWAV = cache[name]
	mutex.unlock()
	if player.stream == stream and player.playing:
		return
	player.stream = stream
	set_volume(volume)
	player.play()


func _process(_d: float) -> void:
	if want != "" and not player.playing and _cached(want):
		_start(want)
	for n in building.keys():
		if WorkerThreadPool.is_task_completed(building[n]):
			WorkerThreadPool.wait_for_task_completion(building[n])
			building.erase(n)


# ------------------------------------------------------------------ synthesis
static func _build(name: String) -> void:
	var t: Dictionary = TRACKS.get(name, TRACKS["field"])
	var rng := RandomNumberGenerator.new()
	rng.seed = t["seed"]
	var beat := 60.0 / float(t["bpm"])
	var chords: Array = t["chords"]
	var bars := chords.size()
	var total := int(bars * 4 * beat * RATE)
	var buf := PackedFloat32Array()
	buf.resize(total)
	var scale := [0, 2, 3, 5, 7, 8, 10] if t["minor"] else [0, 2, 4, 5, 7, 9, 11]
	var root: int = t["root"]
	# melody: a seeded walk over the scale, phrased in 2-bar motifs that repeat with variation
	var motif := []
	var deg := 4
	var step := 0.0
	while step < 8.0:
		var dur: float = [0.5, 0.5, 1.0, 1.0, 1.5, 0.5][rng.randi() % 6]
		deg = clamp(deg + [-2, -1, -1, 1, 1, 2, 0][rng.randi() % 7], 0, 11)
		motif.append([step, dur, deg, rng.randf() < 0.12])
		step += dur
	for b in bars:
		var ch: int = chords[b]
		var bar_t := b * 4 * beat
		var chord_notes := [scale[ch % 7], scale[(ch + 2) % 7] + (12 if ch + 2 >= 7 else 0), scale[(ch + 4) % 7] + (12 if ch + 4 >= 7 else 0)]
		# bass: root on every beat, octave hop on the off-beat
		for k in 4:
			var bn: int = root - 24 + chord_notes[0]
			_note(buf, bar_t + k * beat, beat * 0.45, _freq(bn), 0.22, "tri")
			_note(buf, bar_t + (k + 0.5) * beat, beat * 0.4, _freq(bn + 12), 0.14, "tri")
		# arpeggio
		for k in 8:
			var an: int = root + chord_notes[k % 3] + (12 if k >= 4 else 0)
			_note(buf, bar_t + k * beat * 0.5, beat * 0.42, _freq(an), 0.045, "sq25")
		# drums
		if t["drums"]:
			for k in 8:
				var at := bar_t + k * beat * 0.5
				_noise(buf, at, 0.04 if k % 2 == 1 else 0.02, 0.06)
				if k % 4 == 0:
					_kick(buf, at, 0.35)
				if k % 4 == 2:
					_noise(buf, at, 0.12, 0.13)
		# lead: motif over two bars, varied on the second pass
		var half := (b % 2) * 4.0
		for n in motif:
			var st: float = n[0]
			if st < half or st >= half + 4.0:
				continue
			if n[3]:
				continue
			var d: int = n[2] + (1 if b >= bars / 2 and b % 2 == 1 and int(st) % 2 == 0 else 0)
			var mn: int = root + 12 + scale[d % 7] + 12 * (d / 7)
			_note(buf, bar_t + (st - half) * beat, n[1] * beat * 0.9, _freq(mn), 0.1, "sq50", true)
	var data := PackedByteArray()
	data.resize(total * 2)
	for i in total:
		data.encode_s16(i * 2, int(clamp(buf[i], -1.0, 1.0) * 30000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = data
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = total
	mutex.lock()
	cache[name] = s
	mutex.unlock()


static func _freq(midi: int) -> float:
	return 440.0 * pow(2.0, (midi - 69) / 12.0)


static func _note(buf: PackedFloat32Array, start: float, dur: float, f: float, amp: float, wave: String, vibrato := false) -> void:
	var i0 := int(start * RATE)
	var n := int(dur * RATE)
	var ph := 0.0
	var inc := f / RATE
	for i in n:
		var idx := i0 + i
		if idx >= buf.size():
			return
		var env := 1.0
		if i < 80:
			env = i / 80.0
		elif i > n - 400:
			env = max(0.0, (n - i) / 400.0)
		var p := ph
		if vibrato and i > 2400:
			p += sin(i * 0.0035) * 0.004 * f / 100.0
		var x := fmod(p, 1.0)
		var v := 0.0
		match wave:
			"tri":
				v = 4.0 * abs(x - 0.5) - 1.0
			"sq25":
				v = 1.0 if x < 0.25 else -1.0
			_:
				v = 1.0 if x < 0.5 else -1.0
		buf[idx] += v * amp * env
		ph += inc


static func _noise(buf: PackedFloat32Array, start: float, dur: float, amp: float) -> void:
	var i0 := int(start * RATE)
	var n := int(dur * RATE)
	for i in n:
		var idx := i0 + i
		if idx >= buf.size():
			return
		buf[idx] += randf_range(-1.0, 1.0) * amp * (1.0 - float(i) / n)


static func _kick(buf: PackedFloat32Array, start: float, amp: float) -> void:
	var i0 := int(start * RATE)
	var n := int(0.12 * RATE)
	var ph := 0.0
	for i in n:
		var idx := i0 + i
		if idx >= buf.size():
			return
		var k := float(i) / n
		ph += (120.0 - 80.0 * k) / RATE
		buf[idx] += sin(ph * TAU) * amp * (1.0 - k)
