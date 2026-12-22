class_name EnemyView
extends Control
## Показує ворога. Три способи, від найкращого:
##   аркуш мутантів (ряд на ворога: очікування, атака, шкода),
##   старий спрайт із двох кадрів поруч,
##   кольорова куля, якщо картинки немає.

const SPRITE_SCALE := 2
const FRAME_TIME := 0.45
const SHEET_FRAME := Vector2(320, 320)

var _color := Color.WHITE
var _sprite: Texture2D
var _sheet: Texture2D
var _row := 0
var _height := 140.0
var _pose := 0
var _time := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


func show_enemy(enemy: Dictionary) -> void:
	_color = enemy.color
	_sheet = Art.texture(enemy.sheet) if enemy.has("sheet") else null
	_sprite = null if _sheet else Art.texture("enemy_" + enemy.id)
	_row = enemy.get("row", 0)
	_height = enemy.get("height", 140.0)
	_pose = 0
	# Старі спрайти піксельні, нові — деталізовані.
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if _sheet else CanvasItem.TEXTURE_FILTER_NEAREST
	show()
	queue_redraw()


## Поза на якийсь час: 1 — атака, 2 — шкода.
func pose(index: int, seconds := 0.45) -> void:
	_pose = index
	await get_tree().create_timer(seconds).timeout
	if _pose == index:
		_pose = 0


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_time += delta
		queue_redraw()


func _draw() -> void:
	if _sheet:
		var shown := SHEET_FRAME * (_height / SHEET_FRAME.y)
		var bob := sin(_time * 2.0) * 2.0 if _pose == 0 else 0.0
		var lunge := 10.0 if _pose == 1 else 0.0
		var at := Vector2(-shown.x / 2, size.y - shown.y - 4 + bob + lunge)
		# На аркуші мутанти дивляться праворуч, а героїня стоїть ліворуч: віддзеркалюємо,
		# і атака тепер летить у бік героїні.
		draw_set_transform(Vector2(size.x / 2 - lunge, 0), 0.0, Vector2(-1, 1))
		draw_texture_rect_region(_sheet, Rect2(at, shown), Rect2(Vector2(_pose, _row) * SHEET_FRAME, SHEET_FRAME))
		draw_set_transform(Vector2.ZERO)
		return
	if _sprite:
		var frame_size := _sprite.get_size() / Vector2(2, 1)
		var frame := int(_time / FRAME_TIME) % 2
		var shown := frame_size * SPRITE_SCALE
		var at := Vector2((size.x - shown.x) / 2, size.y - shown.y - 8).round()
		draw_texture_rect_region(_sprite, Rect2(at, shown), Rect2(Vector2(frame * frame_size.x, 0), frame_size))
		return
	var center := size / 2
	draw_circle(center + Vector2(0, 8), 44, _color.darkened(0.35))
	draw_circle(center, 42, _color)
	for side: int in [-1, 1]:
		draw_circle(center + Vector2(side * 15, -6), 9, Color.WHITE)
		draw_circle(center + Vector2(side * 13, -4), 4, Color.BLACK)
	draw_rect(Rect2(center + Vector2(-14, 14), Vector2(28, 5)), Color("2a1020"))


func flash() -> void:
	modulate = Color(3, 3, 3)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.25)
