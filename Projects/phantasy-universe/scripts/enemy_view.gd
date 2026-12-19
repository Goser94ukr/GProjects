class_name EnemyView
extends Control
## Показує ворога: спрайт із двох кадрів поруч, а якщо його немає — кольорову кулю.

const SPRITE_SCALE := 2
const FRAME_TIME := 0.45

var _color := Color.WHITE
var _sprite: Texture2D
var _time := 0.0


func show_enemy(enemy: Dictionary) -> void:
	_color = enemy.color
	_sprite = Art.texture("enemy_" + enemy.id)
	show()
	queue_redraw()


func _process(delta: float) -> void:
	if _sprite and is_visible_in_tree():
		_time += delta
		queue_redraw()


func _draw() -> void:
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
