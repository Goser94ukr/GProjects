class_name Player
extends Node2D
## Герой на карті: рухається по клітинках.

signal stepped(cell: Vector2i)

const SPEED := 130.0
const FEET_Y := 30.0
## Висота кадру на екрані. Аркуш деталізований, тож зменшуємо його зі згладжуванням.
const SHOWN_HEIGHT := 60.0
const ROWS := {Vector2i.DOWN: 0, Vector2i.UP: 1, Vector2i.RIGHT: 2, Vector2i.LEFT: 3}

var world: World
var cell := Vector2i.ZERO
var facing := Vector2i.DOWN
var active := true
var _moving := false
var _sprite := Art.texture("olivia_map")
# Аркуш: 3 кадри на 4 напрямки, розмір кадру може бути будь-яким.
var _frame_size := _sprite.get_size() / Vector2(3, 4)


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


func place(at: Vector2i) -> void:
	cell = at
	position = Vector2(cell * World.TILE)
	_moving = false
	queue_redraw()


func _process(delta: float) -> void:
	if not active:
		return
	if _moving:
		var target := Vector2(cell * World.TILE)
		position = position.move_toward(target, SPEED * delta)
		queue_redraw()
		if position != target:
			return
		_moving = false
		stepped.emit(cell)
		if not active or _moving:
			return
	var direction := _read_direction()
	if direction == Vector2i.ZERO:
		return
	if direction != facing:
		facing = direction
		queue_redraw()
	if world.is_walkable(cell + direction):
		cell += direction
		_moving = true


func _read_direction() -> Vector2i:
	var input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if input.length() < 0.4:
		return Vector2i.ZERO
	if absf(input.x) >= absf(input.y):
		return Vector2i(int(signf(input.x)), 0)
	return Vector2i(0, int(signf(input.y)))


func _draw() -> void:
	var row: int = ROWS[facing]
	var frame := 0
	if _moving:
		# Пів клітинки — крок, пів — стійка; ноги чергуються щоклітинки.
		var left := position.distance_to(Vector2(cell * World.TILE)) / World.TILE
		if left > 0.5:
			frame = 1 + posmod(cell.x + cell.y, 2)
	var size := _frame_size * (SHOWN_HEIGHT / _frame_size.y)
	draw_texture_rect_region(
		_sprite,
		Rect2(Vector2((World.TILE - size.x) / 2, FEET_Y - size.y), size),
		Rect2(Vector2(frame, row) * _frame_size, _frame_size),
	)
