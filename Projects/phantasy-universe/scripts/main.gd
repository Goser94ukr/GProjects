extends Node2D
## Зв'язує локації, героя та бої.

const ENCOUNTER_CHANCE := 0.15
const SAFE_STEPS := 3
const FADE_TIME := 0.2
const WASD := {"ui_up": KEY_W, "ui_left": KEY_A, "ui_down": KEY_S, "ui_right": KEY_D}

var hero := Hero.new()
var _steps_since_battle := 0

@onready var world: World = $World
@onready var player: Player = $Player
@onready var camera: Camera2D = $Player/Camera
@onready var status: Label = $Hud/Status
@onready var touch_pad: CanvasLayer = $TouchPad
@onready var battle: Battle = $Battle
@onready var music: Music = $Music
@onready var fade: ColorRect = $Fade/Black


func _ready() -> void:
	for action: String in WASD:
		var key := InputEventKey.new()
		key.physical_keycode = WASD[action]
		InputMap.action_add_event(action, key)
	RenderingServer.set_default_clear_color(Color.BLACK)
	player.world = world
	player.stepped.connect(_on_player_stepped)
	battle.finished.connect(_on_battle_finished)
	battle.won.connect(_on_battle_won)
	get_viewport().size_changed.connect(_fit_camera)
	go_to(Maps.START_MAP, Maps.START_CELL)
	_update_status(Maps.INTRO)


func go_to(map_id: String, cell: Vector2i) -> void:
	world.load_map(map_id)
	player.place(cell)
	_fit_camera()
	_steps_since_battle = 0
	_update_status(world.map.name)
	music.play_track(world.map.music)


## Камера не виходить за карту, а локацію, меншу за екран, ставить по центру.
func _fit_camera() -> void:
	var area := world.pixel_size()
	var view := Vector2i(get_viewport_rect().size)
	var margin := (view - area).max(Vector2i.ZERO) / 2
	camera.limit_left = -margin.x
	camera.limit_top = -margin.y
	camera.limit_right = maxi(area.x, view.x - margin.x)
	camera.limit_bottom = maxi(area.y, view.y - margin.y)


func _on_player_stepped(cell: Vector2i) -> void:
	if cell in world.map.exits:
		var exit: Array = world.map.exits[cell]
		_travel(exit[0], exit[1])
	elif world.tile_at(cell) in ["H", "+"]:
		hero.restore()
		_update_status("Сили відновлено!")
	elif cell in world.map.get("notes", {}):
		_update_status(world.map.notes[cell])
	elif world.has_encounters(cell):
		_steps_since_battle += 1
		if _steps_since_battle > SAFE_STEPS and randf() < ENCOUNTER_CHANCE:
			start_battle()


func _travel(map_id: String, cell: Vector2i) -> void:
	player.active = false
	await create_tween().tween_property(fade, "color:a", 1.0, FADE_TIME).finished
	go_to(map_id, cell)
	await create_tween().tween_property(fade, "color:a", 0.0, FADE_TIME).finished
	player.active = true


func start_battle() -> void:
	_steps_since_battle = 0
	player.active = false
	touch_pad.hide()
	music.play_track("battle", false, true)
	battle.start(hero, world.map.enemies, world.map.backdrop)


func _on_battle_won() -> void:
	music.play_fanfare("victory", world.map.music)


func _on_battle_finished(outcome: Battle.Outcome) -> void:
	if outcome == Battle.Outcome.LOST:
		hero.restore()
		go_to(Maps.RESPAWN_MAP, Maps.RESPAWN_CELL)
		_update_status("Олівія отямилася на Базі.")
	else:
		_update_status()
		music.play_track(world.map.music, true)
	touch_pad.show()
	player.active = true


func _update_status(note := "") -> void:
	status.text = "%s  Рів. %d   HP %d/%d   TP %d/%d   Досвід %d/%d" % [
		hero.name, hero.level, hero.hp, hero.max_hp, hero.tp, hero.max_tp,
		hero.experience, hero.exp_to_next(),
	]
	if note:
		status.text += "\n" + note
