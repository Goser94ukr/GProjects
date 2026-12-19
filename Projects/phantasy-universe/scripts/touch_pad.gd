extends CanvasLayer
## Екранний хрестик. Godot показує його лише на пристроях із тачскріном.

const SIZE := 48
const MARGIN := 14
const BUTTONS := {
	"ui_up": Vector2(1, 0),
	"ui_left": Vector2(0, 1),
	"ui_right": Vector2(2, 1),
	"ui_down": Vector2(1, 2),
}


func _ready() -> void:
	for action: String in BUTTONS:
		var button := TouchScreenButton.new()
		button.texture_normal = _square(Color(1, 1, 1, 0.3))
		button.texture_pressed = _square(Color(1, 1, 1, 0.6))
		button.action = action
		button.passby_press = true
		button.visibility_mode = TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
		button.position = BUTTONS[action] * SIZE
		add_child(button)
	get_viewport().size_changed.connect(_align)
	_align()


func _align() -> void:
	offset = Vector2(MARGIN, get_viewport().get_visible_rect().size.y - SIZE * 3 - MARGIN)


func _square(color: Color) -> Texture2D:
	var image := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	image.fill_rect(Rect2i(2, 2, SIZE - 4, SIZE - 4), color)
	return ImageTexture.create_from_image(image)
