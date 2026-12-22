class_name World
extends Node2D
## Малює поточну локацію й відповідає, що де стоїть. Самі карти — у maps.gd.

const TILE := 32
const ART := 16
const WATER_FRAME_TIME := 0.6
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const ENCOUNTER_TILES := [",", "d", "x"]
## Сусіди, біля яких дорога не має трав'яної кромки.
const ROAD_LIKE: Array[String] = ["_", "H", "#", "D", ""]
## Клітинки на підлозі печери, які малюються окремо від тайлів.
const CAVE_MARKS := ["M", "+"]
## Стовпці в tiles_places.png.
const FLOORS := {
	"f": [0, 1], "r": [2], "e": [2], "o": [5], ":": [7, 8], "u": [7],
	"x": [14], "a": [11, 12], "d": [13],
}
## Стіни: [верх, лицьовий бік].
const WALLS := {"W": [4, 3], "B": [4, 6], "R": [10, 9], "S": [16, 15]}
## Стовпці в props.png: предмети 16×32, нижня половина стоїть на клітинці.
const PROPS := {"p": 0, "k": 1, "l": 2, "b": 3, "t": 4, "s": 5, "y": 6, "q": 7, "v": 8, "i": 9}

var map := {}
var _rows: Array = []
var _water_frame := 0
var _tiles := Art.texture("tiles")
var _places := Art.texture("tiles_places")
var _props := Art.texture("props")
var _tree := Art.texture("tree")
var _buildings := {
	"h": Art.texture("house"),
	"C": Art.texture("castle"),
	"E": Art.texture("cave_entrance"),
	"G": Art.texture("gate"),
}
var _overlay := Node2D.new()


func _ready() -> void:
	# Верхівки дерев і предметів малюються над героєм, щоб він міг зайти за них.
	_overlay.z_index = 1
	_overlay.draw.connect(_draw_overlay)
	add_child(_overlay)
	var timer := Timer.new()
	timer.wait_time = WATER_FRAME_TIME
	timer.autostart = true
	timer.timeout.connect(_animate_water)
	add_child(timer)


func load_map(id: String) -> void:
	map = Maps.ALL[id]
	_rows = map.rows
	queue_redraw()
	_overlay.queue_redraw()


## Символ клітинки; за межами карти — порожній рядок.
func tile_at(cell: Vector2i) -> String:
	if cell.y < 0 or cell.y >= _rows.size() or cell.x < 0 or cell.x >= _rows[cell.y].length():
		return ""
	return _rows[cell.y][cell.x]


func is_walkable(cell: Vector2i) -> bool:
	var tile := tile_at(cell)
	return not (tile in ["", "T", "~", "#", "M"] or tile in WALLS or tile in PROPS or tile in _buildings)


func has_encounters(cell: Vector2i) -> bool:
	return tile_at(cell) in ENCOUNTER_TILES


func pixel_size() -> Vector2i:
	return Vector2i(_rows[0].length(), _rows.size()) * TILE


func _animate_water() -> void:
	_water_frame = 1 - _water_frame
	queue_redraw()


func _each_cell(action: Callable) -> void:
	for y in _rows.size():
		for x in _rows[y].length():
			action.call(Vector2i(x, y), _rows[y][x])


func _draw() -> void:
	_each_cell(_draw_ground)
	_each_cell(_draw_object)


func _draw_object(cell: Vector2i, tile: String) -> void:
	var at := Vector2(cell * TILE)
	var square := Rect2(at, Vector2(TILE, TILE))
	if tile in _buildings:
		var texture: Texture2D = _buildings[tile]
		draw_texture_rect(texture, Rect2(at, texture.get_size() * TILE / ART), false)
	elif tile == "T":
		draw_texture_rect_region(_tree, square, Rect2(0, 8, ART, ART))
	elif tile in PROPS:
		draw_texture_rect_region(_props, square, Rect2(PROPS[tile] * ART, ART, ART, ART))
	elif tile == "+":
		_draw_rest_point(at + Vector2(TILE, TILE) / 2.0)
	elif tile == "M":
		_draw_mother_crystal(at + Vector2(TILE / 2.0, TILE))


## Тимчасова графіка, поки немає справжньої: світне коло точки відпочинку.
func _draw_rest_point(center: Vector2) -> void:
	var glow := 0.25 + 0.15 * _water_frame
	draw_circle(center, TILE * 0.45, Color(0.3, 1.0, 0.7, glow))
	draw_circle(center, TILE * 0.3, Color(0.4, 1.0, 0.8, 0.5), false, 2.0)
	draw_circle(center, TILE * 0.1, Color(0.8, 1.0, 0.9))


## Тимчасова графіка: великий кристал, що ледь світиться. base — середина низу клітинки.
func _draw_mother_crystal(base: Vector2) -> void:
	var glow := 0.18 + 0.1 * _water_frame
	draw_circle(base + Vector2(0, -TILE), TILE * 1.4, Color(0.3, 0.9, 1.0, glow * 0.5))
	draw_circle(base + Vector2(0, -TILE), TILE * 0.9, Color(0.4, 0.95, 1.0, glow))
	var shards := [
		[Vector2(-14, 0), Vector2(-20, -30), Vector2(-10, -44), Vector2(-4, -6)],
		[Vector2(14, 0), Vector2(22, -26), Vector2(12, -38), Vector2(4, -6)],
		[Vector2(-9, 0), Vector2(-11, -52), Vector2(0, -78), Vector2(11, -52), Vector2(9, 0)],
	]
	for points: Array in shards:
		var polygon := PackedVector2Array()
		for point: Vector2 in points:
			polygon.append(base + point)
		draw_colored_polygon(polygon, Color(0.35, 0.85, 0.95, 0.9))
		polygon.append(polygon[0])
		draw_polyline(polygon, Color(0.8, 1.0, 1.0), 1.5)
	draw_line(base + Vector2(-2, -8), base + Vector2(0, -70), Color(1, 1, 1, 0.7), 2.0)


func _draw_overlay() -> void:
	_each_cell(_draw_top)


func _draw_top(cell: Vector2i, tile: String) -> void:
	var at := Vector2(cell * TILE)
	if tile == "T":
		_overlay.draw_texture_rect_region(
			_tree, Rect2(at - Vector2(0, TILE / 2.0), Vector2(TILE, TILE / 2.0)), Rect2(0, 0, ART, 8))
	elif tile in PROPS:
		_overlay.draw_texture_rect_region(
			_props, Rect2(at - Vector2(0, TILE), Vector2(TILE, TILE)), Rect2(PROPS[tile] * ART, 0, ART, ART))


func _draw_ground(cell: Vector2i, tile: String) -> void:
	if tile in PROPS or tile in _buildings or tile in ["#", "D", "T"] or tile in CAVE_MARKS:
		tile = map.ground
	var variant := posmod(cell.x * 7 + cell.y * 13 + cell.x * cell.y, 11)
	if tile in WALLS:
		var below := tile_at(cell + Vector2i.DOWN)
		var is_top := below == "" or below in WALLS
		_draw_art(_places, cell, Vector2i(WALLS[tile][0 if is_top else 1], 0))
		return
	if tile in FLOORS:
		var columns: Array = FLOORS[tile]
		_draw_art(_places, cell, Vector2i(columns[variant % columns.size()], 0))
		return
	match tile:
		"~":
			_draw_art(_tiles, cell, Vector2i(4 + _water_frame, 0))
			_draw_edges(cell, 4, ["~"])
		"_":
			_draw_art(_tiles, cell, Vector2i(6 + variant % 2, 0))
			_draw_edges(cell, 0, ROAD_LIKE)
		"H":
			_draw_art(_tiles, cell, Vector2i(6, 0))
			_draw_edges(cell, 0, ROAD_LIKE)
			_draw_art(_tiles, cell, Vector2i(10, 0))
		",":
			_draw_art(_tiles, cell, Vector2i(8 + variant % 2, 0))
		_:
			# Квіти (варіант 3) трапляються рідко.
			_draw_art(_tiles, cell, Vector2i(3 if variant == 0 else variant % 3, 0))


## Малює кромку з боків, де сусідня клітинка іншого типу.
func _draw_edges(cell: Vector2i, first_column: int, same: Array[String]) -> void:
	for i in SIDES.size():
		if not tile_at(cell + SIDES[i]) in same:
			_draw_art(_tiles, cell, Vector2i(first_column + i, 1))


func _draw_art(sheet: Texture2D, cell: Vector2i, art: Vector2i) -> void:
	draw_texture_rect_region(
		sheet,
		Rect2(Vector2(cell * TILE), Vector2(TILE, TILE)),
		Rect2(Vector2(art * ART), Vector2(ART, ART)),
	)
