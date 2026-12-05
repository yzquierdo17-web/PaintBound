class_name Sfx
extends Node
## Tiny synthesizer: all sound effects are generated at startup, no audio files needed.

const RATE := 22050
var sounds := {}
var players: Array[AudioStreamPlayer] = []
var next := 0
var volume := 0.9


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	sounds["swing"] = _make(0.14, func(t, k): return _noise() * (1.0 - k) * 0.5 * sin(k * PI))
	sounds["hit"] = _make(0.12, func(t, k): return (_sq(t, 180.0 - 120.0 * k) * 0.5 + _noise() * 0.5) * (1.0 - k))
	sounds["hurt"] = _make(0.3, func(t, k): return _sq(t, 320.0 - 220.0 * k) * (1.0 - k) * 0.6)
	sounds["pickup"] = _make(0.25, func(t, k): return sin(TAU * t * (880.0 if k < 0.5 else 1320.0)) * (1.0 - k) * 0.5)
	sounds["key"] = _make(0.45, func(t, k): return sin(TAU * t * [660.0, 880.0, 1100.0, 1320.0][int(k * 4.0) % 4]) * (1.0 - k * 0.7) * 0.45)
	sounds["merge_in"] = _make(0.35, func(t, k): return sin(TAU * t * (200.0 + 700.0 * k)) * sin(k * PI) * 0.5)
	sounds["merge_out"] = _make(0.3, func(t, k): return sin(TAU * t * (900.0 - 650.0 * k)) * sin(k * PI) * 0.5)
	sounds["door"] = _make(0.5, func(t, k): return (_sq(t, 70.0) * 0.4 + _noise() * 0.3) * (1.0 - k))
	sounds["slam"] = _make(0.6, func(t, k): return (sin(TAU * t * (60.0 - 30.0 * k)) + _noise() * 0.6) * (1.0 - k) * 0.8)
	sounds["shoot"] = _make(0.2, func(t, k): return _sq(t, 600.0 - 400.0 * k) * (1.0 - k) * 0.35)
	sounds["break"] = _make(0.25, func(t, k): return _noise() * (1.0 - k) * 0.6)
	sounds["fall"] = _make(0.7, func(t, k): return sin(TAU * t * (500.0 - 420.0 * k)) * (1.0 - k) * 0.5)
	sounds["deny"] = _make(0.18, func(t, k): return _sq(t, 140.0) * (1.0 - k) * 0.4)
	sounds["grass"] = _make(0.12, func(t, k): return _noise() * (1.0 - k) * 0.35)
	sounds["coin"] = _make(0.18, func(t, k): return sin(TAU * t * (1320.0 if k < 0.35 else 1760.0)) * (1.0 - k) * 0.4)
	sounds["chest"] = _make(0.4, func(t, k): return (_sq(t, 90.0 + 60.0 * k) * 0.3 + _noise() * 0.15) * (1.0 - k))
	sounds["fanfare"] = _make(1.1, func(t, k): return (sin(TAU * t * [523.0, 659.0, 784.0, 1046.0, 1046.0][min(4, int(k * 6.0))]) * 0.4 + _sq(t, [262.0, 330.0, 392.0, 523.0, 523.0][min(4, int(k * 6.0))]) * 0.1) * (1.0 - k * 0.6))
	sounds["boom"] = _make(0.7, func(t, k): return (sin(TAU * t * (70.0 - 40.0 * k)) * 0.6 + _noise() * 0.8 * (1.0 - k)) * (1.0 - k))
	sounds["secret"] = _make(0.9, func(t, k): return sin(TAU * t * [784.0, 740.0, 622.0, 440.0, 415.0, 659.0, 831.0, 1046.0][min(7, int(k * 8.0))]) * 0.4 * (1.0 - k * 0.5))
	sounds["bow"] = _make(0.15, func(t, k): return (_noise() * 0.4 + sin(TAU * t * (900.0 - 600.0 * k)) * 0.3) * (1.0 - k))
	sounds["grapple"] = _make(0.3, func(t, k): return _sq(t, 300.0 + 900.0 * k) * 0.25 * (1.0 - k * 0.5))
	sounds["hook"] = _make(0.12, func(t, k): return _sq(t, 1200.0) * 0.3 * (1.0 - k))
	sounds["clink"] = _make(0.1, func(t, k): return sin(TAU * t * 2400.0) * 0.4 * (1.0 - k))
	sounds["clang"] = _make(0.25, func(t, k): return (sin(TAU * t * 1800.0) * 0.4 + sin(TAU * t * 2650.0) * 0.3) * (1.0 - k))
	sounds["ghost"] = _make(0.5, func(t, k): return sin(TAU * t * (400.0 + sin(k * 30.0) * 60.0)) * sin(k * PI) * 0.35)
	sounds["charged"] = _make(0.25, func(t, k): return sin(TAU * t * (1200.0 + 800.0 * k)) * 0.3 * (1.0 - k))
	sounds["spin"] = _make(0.35, func(t, k): return (_noise() * 0.5 + sin(TAU * t * (300.0 + 500.0 * sin(k * PI)))) * 0.35 * (1.0 - k))
	sounds["select"] = _make(0.07, func(t, k): return _sq(t, 880.0) * 0.25 * (1.0 - k))
	sounds["blip"] = _make(0.04, func(t, k): return _sq(t, 660.0) * 0.2 * (1.0 - k))
	sounds["splash"] = _make(0.5, func(t, k): return _noise() * 0.5 * (1.0 - k) * sin(min(1.0, k * 8.0) * PI * 0.5))
	sounds["cluck"] = _make(0.18, func(t, k): return _sq(t, 700.0 + 400.0 * sin(k * 20.0)) * 0.25 * (1.0 - k))
	sounds["chirp"] = _make(0.12, func(t, k): return sin(TAU * t * (2400.0 + 1200.0 * sin(k * 18.0))) * 0.3 * (1.0 - k))
	sounds["croak"] = _make(0.25, func(t, k): return _sq(t, 110.0 + 30.0 * sin(k * 40.0)) * 0.3 * sin(k * PI))
	sounds["moo"] = _make(0.8, func(t, k): return (sin(TAU * t * (150.0 - 40.0 * k)) * 0.5 + _sq(t, 150.0 - 40.0 * k) * 0.12) * sin(k * PI))
	sounds["bark"] = _make(0.16, func(t, k): return (_sq(t, 420.0 - 200.0 * k) * 0.35 + _noise() * 0.15) * (1.0 - k))
	sounds["heal"] = _make(0.3, func(t, k): return sin(TAU * t * (880.0 + 880.0 * k)) * 0.25 * (1.0 - k))
	sounds["land"] = _make(0.15, func(t, k): return (sin(TAU * t * (90.0 - 40.0 * k)) * 0.6 + _noise() * 0.3) * (1.0 - k))
	sounds["lock"] = _make(0.12, func(t, k): return _sq(t, 1500.0 if k < 0.5 else 2000.0) * 0.2 * (1.0 - k))
	sounds["roll"] = _make(0.3, func(t, k): return _noise() * 0.35 * sin(k * PI))
	sounds["bonk"] = _make(0.22, func(t, k): return (sin(TAU * t * (160.0 - 80.0 * k)) * 0.7 + _noise() * 0.2) * (1.0 - k))
	sounds["lift"] = _make(0.15, func(t, k): return sin(TAU * t * (300.0 + 300.0 * k)) * 0.3 * (1.0 - k))
	sounds["push"] = _make(0.35, func(t, k): return (_noise() * 0.4 + _sq(t, 60.0) * 0.2) * sin(k * PI))
	sounds["parry"] = _make(0.35, func(t, k): return (sin(TAU * t * 2400.0) * 0.35 + sin(TAU * t * 3600.0) * 0.25) * (1.0 - k))
	sounds["neigh"] = _make(0.6, func(t, k): return _sq(t, 500.0 + 200.0 * sin(k * 30.0) - 250.0 * k) * 0.22 * sin(k * PI))
	sounds["fire"] = _make(0.4, func(t, k): return _noise() * 0.4 * (1.0 - k) * (0.6 + 0.4 * sin(t * 90.0)))
	sounds["freeze"] = _make(0.4, func(t, k): return sin(TAU * t * (2000.0 - 1200.0 * k)) * 0.25 * (1.0 - k) + _noise() * 0.1 * (1.0 - k))
	sounds["target"] = _make(0.15, func(t, k): return _sq(t, 1100.0 + 600.0 * k) * 0.25 * (1.0 - k))
	sounds["win"] = _make(1.2, func(t, k): return sin(TAU * t * [523.0, 659.0, 784.0, 1046.0][min(3, int(k * 5.0))]) * (1.0 - k * 0.8) * 0.45)


func play(name: String, pitch_var := 0.08, volume_db := -6.0) -> void:
	if not sounds.has(name):
		return
	var p := players[next]
	next = (next + 1) % players.size()
	p.stream = sounds[name]
	p.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
	p.volume_db = volume_db + linear_to_db(max(volume, 0.001))
	p.play()


func _make(length: float, f: Callable) -> AudioStreamWAV:
	var n := int(length * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / RATE
		var v: float = clamp(f.call(t, float(i) / n), -1.0, 1.0)
		data.encode_s16(i * 2, int(v * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = data
	return s


static func _noise() -> float:
	return randf_range(-1.0, 1.0)


static func _sq(t: float, freq: float) -> float:
	return 1.0 if fmod(t * freq, 1.0) < 0.5 else -1.0
