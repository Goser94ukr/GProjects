extends SceneTree
## Пише музику гри: FM-синтез у дусі звукового чипа Mega Drive, ноти в SONGS.
## Запуск: godot --headless --path . --script res://music/generate_music.gd [-- назва треку]
##
## Мелодія: "нота+октава:довжина", довжина в шістнадцятих, "-" пауза, "|" межа такту.
## Бас: [крок, довжина, ступінь акорду]; ступені: 0 тоніка, 1 терція, 2 квінта, 3 октава.

const RATE := 32000
const STEPS := 16
const SEMITONES := {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}

## Чотири оператори двома парами (модулятор -> носій), як алгоритм 4 у YM2612.
## pair: [множник модулятора, глибина, спад модулятора, множник носія, гучність]
const INSTRUMENTS := {
	"lead": {"pairs": [[1.0, 1.9, 3.0, 1.0, 0.6], [2.0, 1.0, 5.0, 1.003, 0.4]], "feedback": 0.5,
		"attack": 0.012, "decay": 1.2, "sustain": 0.6, "release": 0.12, "vibrato": 0.005},
	"brass": {"pairs": [[1.0, 2.4, 1.5, 1.0, 0.6], [1.0, 1.6, 2.5, 1.005, 0.4]], "feedback": 0.7,
		"attack": 0.035, "decay": 0.8, "sustain": 0.75, "release": 0.12, "vibrato": 0.004},
	"flute": {"pairs": [[2.0, 0.5, 2.0, 1.0, 0.75], [1.0, 0.4, 3.0, 2.0, 0.2]], "feedback": 0.2,
		"attack": 0.05, "decay": 0.5, "sustain": 0.8, "release": 0.18, "vibrato": 0.006},
	"pluck": {"pairs": [[3.0, 1.8, 9.0, 1.0, 0.6], [1.0, 1.3, 7.0, 2.0, 0.3]], "feedback": 0.3,
		"attack": 0.003, "decay": 4.5, "sustain": 0.0, "release": 0.15, "vibrato": 0.0},
	"bell": {"pairs": [[3.5, 1.6, 2.5, 1.0, 0.6], [7.0, 0.7, 5.0, 2.0, 0.3]], "feedback": 0.0,
		"attack": 0.002, "decay": 1.8, "sustain": 0.0, "release": 0.9, "vibrato": 0.0},
	"bass": {"pairs": [[1.0, 2.6, 8.0, 1.0, 0.75], [2.0, 1.2, 12.0, 1.0, 0.25]], "feedback": 0.6,
		"attack": 0.004, "decay": 2.5, "sustain": 0.35, "release": 0.05, "vibrato": 0.0},
	"pad": {"pairs": [[1.0, 0.8, 0.4, 1.0, 0.5], [2.0, 0.5, 0.3, 1.006, 0.5]], "feedback": 0.2,
		"attack": 0.25, "decay": 0.3, "sustain": 0.8, "release": 0.5, "vibrato": 0.003},
}

const SONGS := {
	"village": {
		"bpm": 100, "loop": true,
		"chords": "G D Em C G D C D Em Bm C G Am Em C D",
		"lead": "flute", "lead_volume": 0.5,
		"melody": "D5:4 G5:6 A5:2 B5:4 | A5:8 F#5:4 D5:4 | E5:4 G5:6 F#5:2 E5:4 | E5:4 D5:4 C5:8 |
			D5:4 G5:6 A5:2 B5:4 | D6:6 C6:2 A5:8 | G5:4 E5:4 G5:4 C6:4 | A5:12 -:4 |
			B5:6 A5:2 G5:4 E5:4 | F#5:8 D5:4 F#5:4 | G5:6 F#5:2 E5:4 C5:4 | D5:12 B4:4 |
			C5:4 E5:4 A5:6 G5:2 | G5:4 F#5:4 E5:8 | E5:4 G5:4 C6:4 B5:4 | A5:8 F#5:4 -:4",
		"arp": [0, 1, 2, 1, 3, 2, 1, 2], "arp_volume": 0.22, "arp_instrument": "pluck",
		"pad_volume": 0.1,
		"bass": [[0, 6, 0], [6, 2, 0], [8, 4, 2], [12, 4, 0]],
		"hat": "..h...h...h...h.", "kick": "k.......k.......", "snare": "................",
	},
	"castle": {
		"bpm": 84, "loop": true,
		"chords": "D Bm G A D F#m G A Bm G A D",
		"lead": "brass", "lead_volume": 0.4,
		"melody": "F#5:8 E5:4 D5:4 | D5:6 C#5:2 B4:8 | B4:4 D5:4 G5:8 | E5:12 A4:4 |
			F#5:4 A5:8 G5:4 | F#5:6 E5:2 C#5:8 | D5:4 B4:4 D5:4 G5:4 | A5:8 G5:4 E5:4 |
			F#5:8 D5:4 F#5:4 | G5:6 F#5:2 D5:4 B4:4 | C#5:4 E5:4 A5:4 G5:4 | F#5:12 -:4",
		"arp": [0, 2, 3, 2, 1, 2, 3, 2], "arp_volume": 0.2, "arp_instrument": "pluck",
		"pad_volume": 0.13,
		"bass": [[0, 8, 0], [8, 4, 2], [12, 4, 0]],
		"hat": "................", "kick": "k...............", "snare": "............s.ss",
		"snare_volume": 0.12,
	},
	"desert": {
		"bpm": 112, "loop": true,
		"chords": "E E F F E Dm F E Am G F E Am Dm F E",
		"lead": "lead", "lead_volume": 0.36,
		"melody": "E5:6 F5:2 G#5:4 E5:4 | B5:8 A5:2 G#5:2 F5:2 E5:2 | F5:6 G5:2 A5:4 C6:4 | A5:8 F5:4 C5:4 |
			E5:6 F5:2 G#5:4 B5:4 | A5:4 F5:4 D5:8 | C5:4 F5:4 A5:4 G5:2 F5:2 | E5:12 -:4 |
			A5:6 B5:2 C6:4 A5:4 | B5:6 A5:2 G5:4 D5:4 | A5:6 G5:2 F5:4 C5:4 | G#5:4 B5:4 E5:8 |
			C6:4 B5:2 A5:2 E5:8 | F5:4 A5:4 D6:4 C6:4 | A5:6 G5:2 F5:4 A5:4 | G#5:8 E5:4 -:4",
		"arp": [0, 2, 3, 2, 0, 2, 1, 2], "arp_volume": 0.2, "arp_instrument": "pluck",
		"pad_volume": 0.08,
		"bass": [[0, 3, 0], [3, 3, 0], [6, 4, 2], [10, 2, 0], [12, 4, 3]],
		"hat": "h.hhh.h.h.hhh.h.", "kick": "k..k..k...k.....", "snare": "........s.....s.",
	},
	"cave": {
		"bpm": 72, "loop": true,
		"chords": "Cm Cm Ab Cm Ab Fm Cm Db G",
		"lead": "bell", "lead_volume": 0.42, "echo": 6,
		"melody": "G5:4 -:4 Eb5:4 -:4 | G5:6 Eb5:2 C5:8 | -:4 C6:4 Ab5:8 | G5:8 -:4 C5:4 |
			Eb5:6 C5:2 Ab4:8 | F5:4 Ab5:4 C6:8 | G5:4 Eb5:4 C5:8 | F5:8 Ab5:4 F5:4 | G5:4 B5:4 D5:8",
		"arp": [], "pad_volume": 0.2,
		"bass": [[0, 10, 0], [12, 4, 0]],
		"hat": "......h.......h.", "kick": "k.k.............", "snare": "................",
	},
	"battle": {
		"bpm": 150, "loop": true,
		"chords": "Em Em C D Em Em C B Am Em C D Am C B B",
		"lead": "lead", "lead_volume": 0.4,
		"melody": "E5:2 -:1 E5:1 G5:4 F#5:2 E5:2 B4:4 | E5:2 G5:2 B5:6 A5:2 G5:2 F#5:2 | G5:6 E5:2 C5:4 E5:4 | F#5:6 G5:2 A5:8 |
			E5:2 -:1 E5:1 G5:4 F#5:2 E5:2 B4:4 | E5:2 G5:2 B5:6 D6:2 B5:4 | C6:6 B5:2 G5:4 E5:4 | F#5:4 D#5:4 B5:8 |
			C6:4 A5:2 B5:2 C6:4 E6:4 | B5:8 G5:4 E5:4 | E5:2 G5:2 C6:4 B5:4 G5:4 | A5:6 B5:2 A5:2 F#5:2 D5:4 |
			C6:6 B5:2 A5:4 E5:4 | G5:4 C6:4 E6:4 C6:4 | D#6:6 C#6:2 B5:8 | F#5:4 A5:4 B5:4 D#5:4",
		"arp": [3, 2, 1, 2, 3, 2, 1, 2], "arp_volume": 0.15, "arp_instrument": "brass",
		"pad_volume": 0.06,
		"bass": [[0, 2, 0], [2, 2, 0], [4, 2, 3], [6, 2, 0], [8, 2, 0], [10, 2, 3], [12, 2, 2], [14, 2, 0]],
		"hat": "h.h.h.h.h.h.h.hh", "kick": "k.....k.k.k.....", "snare": "....s.......s..s",
	},
	"victory": {
		"bpm": 160, "loop": false,
		"chords": "C C",
		"lead": "brass", "lead_volume": 0.5,
		"melody": "C5:2 C5:1 C5:1 E5:4 G5:4 A5:2 B5:2 | C6:14 -:2",
		"arp": [0, 1, 2, 3, 2, 1, 2, 3], "arp_volume": 0.15, "arp_instrument": "pluck",
		"pad_volume": 0.1,
		"bass": [[0, 4, 0], [4, 4, 2], [8, 8, 0]],
		"hat": "................", "kick": "k...k...k.......", "snare": "..ss....s.......",
	},
}

var _left := PackedFloat32Array()
var _right := PackedFloat32Array()
var _loop := true
var _cache := {}
var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	var wanted := OS.get_cmdline_user_args()
	for title: String in SONGS:
		if wanted.is_empty() or title in wanted:
			_rng.seed = 7
			_cache.clear()
			_render(title, SONGS[title])
	quit()


func _render(title: String, song: Dictionary) -> void:
	var chords: PackedStringArray = song.chords.split(" ")
	var step: float = 60.0 / song.bpm / 4.0 * RATE
	_loop = song.loop
	# Короткій фанфарі лишаємо місце на затихання, а в циклі хвіст переходить на початок.
	var length := int(chords.size() * STEPS * step) + (0 if _loop else RATE)
	_left.resize(length)
	_right.resize(length)
	_left.fill(0)
	_right.fill(0)

	_melody(title, song, chords, step)
	for bar in chords.size():
		_accompany(song, _chord(chords[bar]), bar * STEPS, step)
		for drum: String in ["kick", "snare", "hat"]:
			var pattern: String = song[drum]
			for i in STEPS:
				if pattern[i] != ".":
					var volume: float = {"kick": 0.55, "snare": song.get("snare_volume", 0.28), "hat": 0.07}[drum]
					_mix(_drum(drum), int((bar * STEPS + i) * step), volume, 0.0 if drum != "hat" else 0.3)
	_save(title)


func _melody(title: String, song: Dictionary, chords: PackedStringArray, step: float) -> void:
	var at := 0
	var echo: int = song.get("echo", 3)
	for token: String in song.melody.replace("\n", " ").replace("\t", " ").split(" ", false):
		if token == "|":
			if at % STEPS:
				push_error("%s: такт %d має зайві чи відсутні кроки" % [title, at / STEPS + 1])
			continue
		var parts := token.split(":")
		var steps := int(parts[1])
		if parts[0] != "-":
			var sound := _note(song.lead, _pitch(parts[0]), steps * step)
			_mix(sound, int(at * step), song.lead_volume, -0.1)
			_mix(sound, int((at + echo) * step), song.lead_volume * 0.3, 0.8)
		at += steps
	if at != chords.size() * STEPS:
		push_error("%s: мелодія має %d кроків замість %d" % [title, at, chords.size() * STEPS])


func _accompany(song: Dictionary, chord: Array, start: int, step: float) -> void:
	for hit: Array in song.bass:
		_mix(_note("bass", chord[hit[2]] - 24, hit[1] * step * 0.92), int((start + hit[0]) * step), 0.42, 0.0)
	var arp: Array = song.arp
	for i in arp.size():
		var sound := _note(song.arp_instrument, chord[arp[i]], step * 1.8)
		_mix(sound, int((start + i * 2) * step), song.arp_volume, -0.6 if i % 2 else 0.6)
	for i in 3:
		_mix(_note("pad", chord[i], STEPS * step), int(start * step), song.pad_volume, (i - 1) * 0.7)


## Номер ноти MIDI: "F#5" -> 78.
func _pitch(text: String) -> int:
	var number: int = SEMITONES[text[0]] + (int(text.right(1)) + 1) * 12
	if "#" in text: number += 1
	if "b" in text: number -= 1
	return number


## Тоніка, терція, квінта та октава акорду навколо середньої октави.
func _chord(text: String) -> Array:
	var minor := text.ends_with("m")
	var root := _pitch(text.trim_suffix("m") + "4")
	if root > 66:
		root -= 12
	return [root, root + (3 if minor else 4), root + 7, root + 12]


func _note(instrument: String, midi: int, samples: float) -> PackedFloat32Array:
	var key := "%s %d %d" % [instrument, midi, int(samples)]
	if key in _cache:
		return _cache[key]
	var patch: Dictionary = INSTRUMENTS[instrument]
	var a: Array = patch.pairs[0]
	var b: Array = patch.pairs[1]
	var base := TAU * 440.0 * pow(2.0, (midi - 69) / 12.0) / RATE
	var held := int(samples)
	var tail := int(patch.release * RATE)
	var out := PackedFloat32Array()
	out.resize(held + tail)
	var attack := maxi(1, int(patch.attack * RATE))
	var fall := exp(-patch.decay / RATE)
	var depth_a: float = a[1]
	var depth_b: float = b[1]
	var fall_a := exp(-a[2] / RATE)
	var fall_b := exp(-b[2] / RATE)
	var body := 1.0
	var phase := 0.0
	var last := 0.0
	var feedback: float = patch.feedback
	var sustain: float = patch.sustain
	var vibrato: float = patch.vibrato
	var ratio_ma: float = a[0]
	var ratio_ca: float = a[3]
	var volume_a: float = a[4]
	var ratio_mb: float = b[0]
	var ratio_cb: float = b[3]
	var volume_b: float = b[4]
	for i in out.size():
		# Вібрато з'являється не одразу, як у живого виконавця.
		var sway := 0.0
		if vibrato > 0.0 and i > 8000:
			sway = vibrato * minf(1.0, (i - 8000) / 6000.0) * sin(i * TAU * 5.5 / RATE)
		phase += base * (1.0 + sway)
		last = sin(phase * ratio_ma + last * feedback)
		var value := volume_a * sin(phase * ratio_ca + last * depth_a) \
			+ volume_b * sin(phase * ratio_cb + sin(phase * ratio_mb) * depth_b)
		depth_a = a[1] * 0.35 + (depth_a - a[1] * 0.35) * fall_a
		depth_b = b[1] * 0.35 + (depth_b - b[1] * 0.35) * fall_b
		var level := sustain + (1.0 - sustain) * body
		body *= fall
		if i < attack:
			level *= float(i) / attack
		if i >= held:
			var left := 1.0 - float(i - held) / tail
			level *= left * left
		out[i] = value * level
	_cache[key] = out
	return out


## Ударні грубо дискретизовані, бо на приставці вони грали з 8-бітних семплів.
func _drum(kind: String) -> PackedFloat32Array:
	if kind in _cache:
		return _cache[kind]
	var out := PackedFloat32Array()
	out.resize(int(RATE * {"kick": 0.2, "snare": 0.18, "hat": 0.05}[kind]))
	var phase := 0.0
	var held := 0.0
	var previous := 0.0
	for i in out.size():
		var t := float(i) / RATE
		var fade := 1.0 - float(i) / out.size()
		match kind:
			"kick":
				phase += TAU * (48.0 + 150.0 * exp(-t * 32.0)) / RATE
				held = sin(phase) * fade
			"snare":
				if i % 3 == 0:
					phase += TAU * 185.0 * 3 / RATE
					held = (_rng.randf_range(-1, 1) * 0.75 + sin(phase) * 0.5) * exp(-t * 18.0) * fade
			"hat":
				var noise := _rng.randf_range(-1, 1)
				held = (noise - previous) * exp(-t * 70.0) * fade
				previous = noise
		out[i] = roundf(held * 64.0) / 64.0 if kind != "hat" else held
	_cache[kind] = out
	return out


## pan: -1 ліворуч, 1 праворуч.
func _mix(sound: PackedFloat32Array, start: int, volume: float, pan: float) -> void:
	var left := volume * minf(1.0, 1.0 - pan)
	var right := volume * minf(1.0, 1.0 + pan)
	var length := _left.size()
	for i in sound.size():
		var at := start + i
		if at >= length:
			if not _loop:
				return
			at %= length
		_left[at] += sound[i] * left
		_right[at] += sound[i] * right


func _save(title: String) -> void:
	_soften(_left)
	_soften(_right)
	var peak := 0.0
	for i in _left.size():
		peak = maxf(peak, maxf(absf(_left[i]), absf(_right[i])))
	var data := PackedByteArray()
	data.resize(_left.size() * 4)
	var gain := 0.85 / peak * 32767.0
	for i in _left.size():
		data.encode_s16(i * 4, int(_left[i] * gain))
		data.encode_s16(i * 4 + 2, int(_right[i] * gain))
	var raw := AudioStreamWAV.new()
	raw.format = AudioStreamWAV.FORMAT_16_BITS
	raw.mix_rate = RATE
	raw.stereo = true
	raw.data = data
	var temporary := "user://%s.wav" % title
	raw.save_to_wav(temporary)
	# QOA зменшує файл уп'ятеро.
	var packed := AudioStreamWAV.load_from_file(temporary, {"compress/mode": 2})
	DirAccess.remove_absolute(temporary)
	if _loop:
		packed.loop_mode = AudioStreamWAV.LOOP_FORWARD
		packed.loop_begin = 0
		packed.loop_end = _left.size()
	var error := ResourceSaver.save(packed, "res://music/%s.res" % title)
	print("%s: %.1f с, %s" % [title, float(_left.size()) / RATE, error_string(error)])


## М'який зріз верхів, як на аналоговому виході приставки.
func _soften(channel: PackedFloat32Array) -> void:
	var amount := 1.0 - exp(-TAU * 5500.0 / RATE)
	# Починаємо зі стану кінця треку, щоб на межі циклу не клацало.
	var value := channel[channel.size() - 1] if _loop else 0.0
	for i in channel.size():
		value += (channel[i] - value) * amount
		channel[i] = value
