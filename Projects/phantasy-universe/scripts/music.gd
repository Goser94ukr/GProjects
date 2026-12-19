class_name Music
extends AudioStreamPlayer
## Фонова музика. Треки створює music/generate_music.gd. Клавіша M вимикає звук.

const VOLUME_DB := -8.0

var _track := ""
var _next := ""
var _positions := {}


func _ready() -> void:
	volume_db = VOLUME_DB
	finished.connect(_on_finished)


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_M:
		var master := AudioServer.get_bus_index("Master")
		AudioServer.set_bus_mute(master, not AudioServer.is_bus_mute(master))


## Вмикає трек. Якщо він уже грає — нічого не змінює, якщо звучить фанфара — чекає її кінця.
## resume продовжує трек з місця, де його перервали.
## interrupt перебиває фанфару.
func play_track(track: String, resume := false, interrupt := false) -> void:
	if interrupt:
		_next = ""
	if _next:
		_next = track
		return
	if track == _track:
		return
	if playing:
		_positions[_track] = get_playback_position()
	_track = track
	stream = load("res://music/%s.res" % track)
	play(_positions.get(track, 0.0) if resume else 0.0)


## Грає коротку фанфару, а після неї — трек next.
func play_fanfare(fanfare: String, next: String) -> void:
	play_track(fanfare)
	_next = next


func _on_finished() -> void:
	var track := _next
	_next = ""
	if track:
		play_track(track, true)
