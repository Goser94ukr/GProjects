class_name HeroView
extends Control
## Героїня в бою, як у Phantasy Star II: велика, видно зі спини, з анімацією дій.
## Аркуш assets/olivia_battle.png: 3 кадри × 4 ряди по 256 px.

const FRAME := Vector2(256, 256)
## Розмір кадру на екрані.
const SHOWN := 176.0
const STEP := 0.16
const POSES := {
	"idle": [Vector2i(0, 0), Vector2i(1, 0)],
	"guard": [Vector2i(2, 0)],
	"attack": [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
	"tech": [Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2)],
	"hurt": [Vector2i(0, 3)],
	"down": [Vector2i(1, 3)],
	"victory": [Vector2i(2, 3)],
}

var _sheet := Art.texture("olivia_battle")
var _pose := "idle"
var _time := 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(SHOWN * 0.8, SHOWN * 0.6)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


## Поза, яка тримається, доки її не змінять (захист, поразка, перемога).
func hold(pose: String) -> void:
	_pose = pose
	_time = 0.0


## Програє дію й повертається до очікування. Чекати можна через await.
func play(pose: String) -> void:
	_pose = pose
	_time = 0.0
	if pose == "hurt":
		modulate = Color(2.2, 0.8, 0.8)
		create_tween().tween_property(self, "modulate", Color.WHITE, 0.35)
	var frames: Array = POSES[pose]
	await get_tree().create_timer(STEP * frames.size() + 0.2).timeout
	if _pose == pose:
		_pose = "idle"
		_time = 0.0


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_time += delta
		queue_redraw()


func _draw() -> void:
	if _sheet == null:
		return
	var frames: Array = POSES[_pose]
	var index := mini(int(_time / STEP), frames.size() - 1)
	var bob := 0.0
	if _pose == "idle":
		index = int(_time / 0.7) % frames.size()
		bob = sin(_time * 2.4) * 1.5
	var frame: Vector2i = frames[index]
	# Ноги стоять на низу поля, а сама фігура може виходити за його межі вгору.
	var at := Vector2(-SHOWN * 0.1, size.y - SHOWN + bob)
	draw_texture_rect_region(_sheet, Rect2(at, Vector2(SHOWN, SHOWN)), Rect2(Vector2(frame) * FRAME, FRAME))
