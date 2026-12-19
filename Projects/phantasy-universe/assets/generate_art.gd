extends SceneTree
## Малює весь піксель-арт гри й зберігає його в PNG.
## Запуск: godot --headless --path . --script res://assets/generate_art.gd
## Увага: перезаписує PNG у цій теці, тож ручні правки зникнуть.

const T := 16
const HERO_COLORS := {
	"K": "112", "R": "411", "r": "632", "S": "765", "s": "643", "E": "114",
	"W": "777", "w": "445", "G": "751", "T": "155", "t": "033", "P": "334", "B": "421",
}
const HEAD: Array[String] = [
	"................",
	".....KKKKKK.....",
	"....KrrRrrrK....",
	"...KrrrrrrrRK...",
	"...KrrRrrrrRK...",
	"..KrrRrrRrrRRK..",
]
const LEGS: Array[String] = [
	"....KPPKKPPK....",
	"....KBBKKBBK....",
	"....KBBKKBBK....",
	".....KK..KK.....",
]
const DOWN: Array[String] = [
	"..KrRSSrSSrRRK..",
	"..KRGGGGGGGGRK..",
	"..KRSESSSSESRK..",
	"..KRSESSSSESRK..",
	"...KsSSSSSSsK...",
	"....KsSSSSsK....",
	"...KTWGGGGWTK...",
	"..KTGWWWWWWGTK..",
	"..KTWwWWWWwWTK..",
	"..KTSwWWWWwSTK..",
	"..KTSKGGGGKSTK..",
	"..KTtKWwwWKtTK..",
	"..KTtKPPPPKtTK..",
	"...KtPPKKPPtK...",
]
const UP: Array[String] = [
	"..KrRrrRrrrRRK..",
	"..KRGGGGGGGGRK..",
	"..KRrRrrRrrRRK..",
	"..KRRrRrRrRRRK..",
	"...KRRrRRrRRK...",
	"....KRRRRRRK....",
	"...KTTGTTGTTK...",
	"..KTTTTTTTTTTK..",
	"..KTTtTTTTtTTK..",
	"..KTTtTTTTtTTK..",
	"..KTTtTTtTtTTK..",
	"..KTTtTTtTtTTK..",
	"..KTtTTTTTTtTK..",
	"..KttttttttttK..",
]
const SIDE: Array[String] = [
	"................",
	".....KKKKKK.....",
	"....KrrrrrrK....",
	"...KrrRrrrrrK...",
	"..KrrRrrrrrrK...",
	"..KrRrrrrRrRK...",
	"..KRrrrRSSrSK...",
	"..KRRGGGGGGGK...",
	"..KRrRRSSSESK...",
	"..KRRrRsSSESK...",
	"...KRRRsSSSK....",
	"....KRKsSSK.....",
	"....KTTGGWK.....",
	"...KTTTGWWWK....",
	"...KTTtSwWWK....",
	"..KTTTtSwWWK....",
	"..KTTtKSGGGK....",
	"..KTTtKwWWwK....",
	"..KTtKPPPPK.....",
	"..KttKPPPPK.....",
]
const SIDE_STAND: Array[String] = [
	"...KKKPPPK......",
	".....KBBBK......",
	".....KBBBBK.....",
	"......KKKK......",
]
const SIDE_STEP: Array[String] = [
	"...KKPPKPPK.....",
	"...KBBK.KBBK....",
	"...KBBK.KBBBK...",
	"....KK...KKK....",
]

var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	rng.seed = 3
	_save(_hero(), "hero")
	_save(_tiles(), "tiles")
	_save(_tree(), "tree")
	_save(_house(), "house")
	_save(_castle(), "castle")
	_save(_battle_field(), "battle_field")
	_save(_battle_desert(), "battle_desert")
	_save(_battle_cave(), "battle_cave")
	_save(_places(), "tiles_places")
	_save(_props(), "props")
	_save(_cave_entrance(), "cave_entrance")
	_save(_gate(), "gate")
	quit()


## Колір у 9-бітній палітрі Mega Drive: три цифри RGB від 0 до 7.
func c(code: String) -> Color:
	return Color(int(code[0]) / 7.0, int(code[1]) / 7.0, int(code[2]) / 7.0)


func _new(w: int, h: int) -> Image:
	return Image.create_empty(w, h, false, Image.FORMAT_RGBA8)


func _save(image: Image, file: String) -> void:
	var error := image.save_png("res://assets/%s.png" % file)
	print(file, " ", image.get_size(), " ", error_string(error))


func _px(image: Image, x: int, y: int, code: String) -> void:
	if x >= 0 and y >= 0 and x < image.get_width() and y < image.get_height():
		image.set_pixel(x, y, c(code))


func _rect(image: Image, x: int, y: int, w: int, h: int, code: String) -> void:
	image.fill_rect(Rect2i(x, y, w, h), c(code))


## Прямокутник із темним контуром.
func _box(image: Image, x: int, y: int, w: int, h: int, fill: String, line := "112") -> void:
	_rect(image, x, y, w, h, line)
	_rect(image, x + 1, y + 1, w - 2, h - 2, fill)


# --- Герой: рядки — вниз, вгору, вправо, вліво; стовпці — стоїть, крок, крок ---

func _hero() -> Image:
	var sheet := _new(T * 3, 24 * 4)
	for frame in 3:
		_stamp(sheet, frame, 0, _front_pose(HEAD + DOWN, frame))
		_stamp(sheet, frame, 1, _front_pose(HEAD + UP, frame))
		var side := SIDE + (SIDE_STAND if frame == 0 else SIDE_STEP)
		_stamp(sheet, frame, 2, side)
		var mirrored: Array[String] = []
		for row in side:
			mirrored.append(row.reverse())
		_stamp(sheet, frame, 3, mirrored)
	return sheet


func _front_pose(body: Array[String], frame: int) -> Array[String]:
	var rows: Array[String] = body.duplicate()
	for i in LEGS.size():
		var lifted := LEGS[i + 2] if i + 2 < LEGS.size() else "................"
		match frame:
			0: rows.append(LEGS[i])
			1: rows.append(lifted.left(8) + LEGS[i].right(8))
			2: rows.append(LEGS[i].left(8) + lifted.right(8))
	return rows


func _stamp(sheet: Image, column: int, row: int, art: Array[String]) -> void:
	if art.size() != 24:
		push_error("Кадр має %d рядків" % art.size())
	for y in art.size():
		if art[y].length() != T:
			push_error("Рядок %d має довжину %d" % [y, art[y].length()])
		for x in art[y].length():
			if art[y][x] != ".":
				_px(sheet, column * T + x, row * 24 + y, HERO_COLORS[art[y][x]])


# --- Тайли ---
# Рядок 0: 0-3 трава, 4-5 вода, 6-7 дорога, 8-9 висока трава, 10 джерело
# Рядок 1: краї (північ, схід, південь, захід): 0-3 дорога, 4-7 вода

func _tiles() -> Image:
	var sheet := _new(T * 11, T * 2)
	for i in 4:
		_grass(sheet, i)
	for i in 2:
		_water(sheet, 4 + i, i)
		_path(sheet, 6 + i)
		_tall_grass(sheet, 8 + i, i)
	_spring(sheet, 10)
	for side in 4:
		_edge(sheet, side, side, ["251", "141", "531"])
		_edge(sheet, 4 + side, side, ["642", "421", "124"])
	return sheet


func _grass(sheet: Image, column: int) -> void:
	var x0 := column * T
	_rect(sheet, x0, 0, T, T, "251")
	for i in 5 + column * 2:
		var x := x0 + rng.randi_range(1, 13)
		var y := rng.randi_range(2, 14)
		_px(sheet, x, y, "141")
		_px(sheet, x + 1, y - 1, "362")
	if column == 3:
		for spot: Vector2i in [Vector2i(4, 5), Vector2i(11, 10)]:
			for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				_px(sheet, x0 + spot.x + d.x, spot.y + d.y, "756")
			_px(sheet, x0 + spot.x, spot.y, "760")


func _water(sheet: Image, column: int, frame: int) -> void:
	var x0 := column * T
	_rect(sheet, x0, 0, T, T, "135")
	for wave: Vector2i in [Vector2i(1, 2), Vector2i(9, 5), Vector2i(3, 9), Vector2i(11, 13)]:
		for i in 5:
			var x := (wave.x + i + frame * 3) % T
			var y := wave.y + (1 if i == 0 or i == 4 else 0)
			_px(sheet, x0 + x, y, "357")
			_px(sheet, x0 + x, (y + 1) % T, "124")


func _path(sheet: Image, column: int) -> void:
	var x0 := column * T
	_rect(sheet, x0, 0, T, T, "642")
	for i in 9:
		var x := x0 + rng.randi_range(1, 12)
		var y := rng.randi_range(1, 13)
		_rect(sheet, x, y, 2, 1, "753")
		_rect(sheet, x, y + 1, 2, 1, "531")


func _tall_grass(sheet: Image, column: int, shift: int) -> void:
	var x0 := column * T
	_rect(sheet, x0, 0, T, T, "131")
	for row in 4:
		for i in 4:
			var x := i * 4 + (row + shift) % 2 * 2
			var y := row * 4 + 3
			for part: Array in [[0, 0, "251"], [0, -1, "251"], [1, -2, "462"], [2, -1, "362"], [2, 0, "251"], [1, 0, "021"]]:
				_px(sheet, x0 + (x + part[0]) % T, maxi(0, y + part[1]), part[2])


func _spring(sheet: Image, column: int) -> void:
	for y in T:
		for x in T:
			var d := Vector2(x - 7.5, y - 7.5).length()
			if d > 7.9:
				continue
			var code := "112"
			if d < 3.0: code = "577"
			elif d < 4.6: code = "267"
			elif d < 5.4: code = "134"
			elif d < 7.0: code = "666" if x + y < 15 else "444"
			_px(sheet, column * T + x, y, code)
	_rect(sheet, column * T + 6, 5, 2, 2, "777")


## Нерівна кромка вздовж одного боку тайла. Порожня решта лишається прозорою.
func _edge(sheet: Image, column: int, side: int, codes: Array) -> void:
	var depths := [2, 3, 3, 2, 2, 1, 2, 3, 2, 2, 3, 3, 2, 1, 2, 2]
	for i in T:
		var depth: int = depths[i]
		for j in depth + 2:
			var code: String = codes[0] if j < depth else codes[1 + j - depth]
			var at: Vector2i = [Vector2i(i, j), Vector2i(15 - j, i), Vector2i(i, 15 - j), Vector2i(j, i)][side]
			_px(sheet, column * T + at.x, T + at.y, code)


func _tree() -> Image:
	var image := _new(T, 24)
	_box(image, 5, 16, 6, 8, "421")
	_rect(image, 6, 17, 2, 6, "532")
	# Шари крони: від темного контуру до світла ліворуч угорі.
	for layer: Array in [[0.0, "021"], [1.0, "031"], [2.6, "141"], [4.4, "252"]]:
		var inset: float = layer[0]
		for blob: Array in [[8, 6, 6.2], [5, 12, 5.4], [10.5, 12, 5.4], [8, 14, 5.0]]:
			var center := Vector2(blob[0] - inset * 0.35, blob[1] - inset * 0.45)
			var radius: float = blob[2] - inset
			for y in 20:
				for x in T:
					if Vector2(x + 0.5, y + 0.5).distance_to(center) < radius:
						_px(image, x, y, layer[1])
	for leaf: Vector2i in [Vector2i(6, 3), Vector2i(8, 5), Vector2i(3, 10), Vector2i(5, 12), Vector2i(9, 10), Vector2i(11, 12)]:
		_rect(image, leaf.x, leaf.y, 2, 1, "463")
		_px(image, leaf.x + 1, leaf.y + 1, "031")
	return image


# --- Будівлі ---

func _stone(image: Image, x: int, y: int, w: int, h: int) -> void:
	_box(image, x, y, w, h, "555")
	for row in range(1, h - 1, 4):
		_rect(image, x + 1, y + row, w - 2, 1, "666")
		if row > 1:
			_rect(image, x + 1, y + row - 1, w - 2, 1, "334")
		for column in range(4 if row % 8 == 1 else 8, w - 1, 8):
			_rect(image, x + column, y + row, 1, mini(3, h - 1 - row), "334")
	_rect(image, x + w - 3, y + 1, 2, h - 2, "334")


func _battlements(image: Image, x: int, y: int, w: int) -> void:
	for i in range(0, w - 3, 6):
		_box(image, x + i, y, 5, 6, "666")


func _window(image: Image, x: int, y: int) -> void:
	_box(image, x, y, 6, 8, "146")
	_rect(image, x + 1, y + 1, 4, 3, "367")
	_px(image, x + 1, y + 1, "777")


func _cone(image: Image, x: int, y: int, w: int, h: int) -> void:
	for row in h:
		var half := (row + 1) * w / 2.0 / h
		for column in w:
			var offset := column + 0.5 - w / 2.0
			if absf(offset) > half:
				continue
			var code := "136" if offset < half * 0.3 else "024"
			if offset < -half * 0.4: code = "257"
			if absf(offset) > half - 1.0 or row == h - 1: code = "112"
			elif row % 4 == 3: code = "024"
			_px(image, x + column, y + row, code)


func _house() -> Image:
	var image := _new(48, 48)
	_stone(image, 3, 22, 42, 26)
	# Двосхилий дах із рядами черепиці.
	for row in 26:
		var left := maxi(0, 9 - row / 2)
		var width := 48 - left * 2
		_rect(image, left, row, width, 1, "112")
		if row == 0 or row == 25:
			continue
		for x in range(left + 1, left + width - 1):
			var code := "532" if row % 5 else "311"
			if row % 5 == 1: code = "643"
			if (x + row / 5 * 3) % 6 == 0: code = "311"
			_px(image, x, row, code)
	_box(image, 8, 1, 6, 9, "444")
	_box(image, 18, 31, 12, 17, "321")
	_rect(image, 20, 33, 3, 14, "432")
	_rect(image, 25, 33, 3, 14, "432")
	_px(image, 27, 40, "760")
	_window(image, 8, 32)
	_window(image, 34, 32)
	return image


func _castle() -> Image:
	var image := _new(112, 80)
	# Центральна вежа, стіни, бічні вежі, брама.
	_stone(image, 38, 24, 36, 40)
	_battlements(image, 38, 19, 36)
	_cone(image, 43, 0, 26, 21)
	_window(image, 45, 30)
	_window(image, 61, 30)
	_stone(image, 14, 42, 84, 38)
	_battlements(image, 22, 37, 70)
	for x: int in [0, 88]:
		_stone(image, x, 30, 24, 50)
		_battlements(image, x, 25, 24)
		_cone(image, x + 2, 4, 20, 22)
		_window(image, x + 9, 38)
		_window(image, x + 9, 56)
	_box(image, 45, 50, 22, 30, "666")
	_box(image, 48, 54, 16, 26, "321")
	for x: int in [51, 55, 59]:
		_rect(image, x, 55, 1, 24, "532")
	for y: int in [60, 68, 75]:
		_rect(image, 49, y, 14, 1, "445")
	# Кристал над брамою: стародавня техніка серед каменю.
	for row in 9:
		var half := 4 - absi(row - 4)
		_rect(image, 56 - half - 1, 43 + row, half * 2 + 2, 1, "112")
		if half > 0:
			_rect(image, 56 - half, 43 + row, half * 2, 1, "267")
			_rect(image, 56 - half, 43 + row, half, 1, "577")
	for x: int in [31, 73]:
		_box(image, x, 50, 8, 17, "511")
		_rect(image, x + 3, 53, 2, 8, "750")
	return image


# --- Тло бою ---

func _battle_field() -> Image:
	var image := _new(320, 180)
	var sky := ["013", "024", "135", "246", "457", "667"]
	for y in 96:
		for x in 320:
			_px(image, x, y, _dithered(sky, y / 96.0, x, y))
	for moon: Array in [[250, 26, 13, "776", "554"], [280, 46, 6, "765", "543"]]:
		for y in 70:
			for x in range(220, 300):
				var at := Vector2(x, y)
				if at.distance_to(Vector2(moon[0], moon[1])) < moon[2]:
					var lit: bool = at.distance_to(Vector2(moon[0] - 4, moon[1] - 3)) < moon[2]
					_px(image, x, y, moon[3] if lit else moon[4])
	_ridge(image, 62, 18, 0.021, "346", "457")
	_ridge(image, 78, 12, 0.037, "134", "245")
	# Далекий замок.
	_rect(image, 52, 70, 34, 24, "123")
	for tower: Array in [[48, 60], [64, 50], [82, 60]]:
		_rect(image, tower[0], tower[1], 8, 94 - tower[1], "123")
		for i in 8:
			_rect(image, tower[0] + 4 - i / 2 - 1, tower[1] - 8 + i, i / 2 * 2 + 2, 1, "123")
		_rect(image, tower[0] + 3, tower[1] + 5, 2, 3, "750")
	for x in 320:
		var top := 90 - int(3 * absf(sin(x * 0.19)) + 2 * absf(sin(x * 0.47)))
		_rect(image, x, top, 1, 97 - top, "021")
	var field := ["131", "141", "251", "252", "141", "031"]
	for y in range(96, 180):
		for x in 320:
			_px(image, x, y, _dithered(field, (y - 96) / 84.0, x, y))
	for i in 170:
		var y := rng.randi_range(99, 176)
		var x := rng.randi_range(0, 317)
		var size := 1 + (y - 96) / 22
		for side: int in [-1, 1]:
			for j in size + 1:
				_px(image, x + side * j / 2, y - j, "362" if side < 0 else "031")
	return image


func _ridge(image: Image, base: int, height: int, scale: float, dark: String, light: String) -> void:
	for x in 320:
		var y := base - int(height * (absf(sin(x * scale)) + 0.35 * absf(sin(x * scale * 3.7 + 1))))
		_rect(image, x, y, 1, 97 - y, dark)
		_rect(image, x, y, 1, 2 + (x * 7) % 4, light)


## Перехід між кольорами шаховим растром, як на 16-бітних консолях.
func _dithered(codes: Array, amount: float, x: int, y: int) -> String:
	const BAYER := [0.1, 0.6, 0.85, 0.35]
	var at := clampf(amount, 0, 0.999) * (codes.size() - 1)
	var index := int(at)
	return codes[index + (1 if at - index > BAYER[x % 2 + y % 2 * 2] else 0)]


# --- Локації: підлоги та стіни ---
# 0-1 камінь, 2 килим, 3-4 стіна замку (бік, верх), 5 дошки, 6 стіна будинку, 7-8 печера,
# 9-10 скеля печери, 11-12 пісок, 13 дюни, 14 каміння, 15-16 скеля пустелі

func _places() -> Image:
	var sheet := _new(T * 17, T)
	for i in 2:
		_slabs(sheet, i)
		_speckle(sheet, 7 + i, "223", "334", "112", 7)
		_speckle(sheet, 11 + i, "764", "775", "653", 6)
	_rect(sheet, T * 2, 0, T, T, "511")
	for y in T:
		for x in T:
			if (x + y) % 8 == 0 or posmod(x - y, 8) == 0:
				_px(sheet, T * 2 + x, y, "611")
	for i in 4:
		_px(sheet, T * 2 + 4 + i % 2 * 8, 4 + i / 2 * 8, "750")
	_brick_face(sheet, 3)
	_speckle(sheet, 4, "112", "223", "001", 3)
	for y in T:
		for x in T:
			var seam := y % 4 == 3 or x == (y / 4 * 5 + 2) % T
			_px(sheet, T * 5 + x, y, "421" if seam else ("643" if y % 4 == 0 else "532"))
	_rect(sheet, T * 6, 0, T, T, "764")
	_rect(sheet, T * 6, 11, T, 5, "432")
	_rect(sheet, T * 6, 11, T, 1, "543")
	_rect(sheet, T * 6, 0, T, 2, "321")
	_rect(sheet, T * 6, 0, 2, T, "321")
	_rect(sheet, T * 6, 15, T, 1, "211")
	_cliff(sheet, 9, ["112", "223", "334", "446"])
	_speckle(sheet, 10, "112", "223", "001", 5)
	_dunes(sheet, 13)
	_speckle(sheet, 14, "223", "334", "112", 4)
	for stone: Vector2i in [Vector2i(2, 3), Vector2i(10, 1), Vector2i(6, 8), Vector2i(12, 10), Vector2i(1, 12)]:
		_rect(sheet, T * 14 + stone.x, stone.y, 4, 3, "112")
		_rect(sheet, T * 14 + stone.x, stone.y, 3, 2, "445")
		_px(sheet, T * 14 + stone.x, stone.y, "667")
	_cliff(sheet, 15, ["321", "532", "643", "754"])
	_speckle(sheet, 16, "532", "643", "421", 6)
	return sheet


func _speckle(sheet: Image, column: int, base: String, light: String, dark: String, count: int) -> void:
	_rect(sheet, column * T, 0, T, T, base)
	for i in count:
		var x := column * T + rng.randi_range(1, 12)
		var y := rng.randi_range(1, 13)
		_rect(sheet, x, y, 2, 1, light)
		_rect(sheet, x + 1, y + 1, 2, 1, dark)


func _slabs(sheet: Image, column: int) -> void:
	var x0 := column * T
	_rect(sheet, x0, 0, T, T, "445")
	for slab: Vector2i in [Vector2i(0, 0), Vector2i(8, 0), Vector2i(0, 8), Vector2i(8, 8)]:
		_rect(sheet, x0 + slab.x, slab.y, 8, 1, "556")
		_rect(sheet, x0 + slab.x, slab.y, 1, 8, "556")
		_rect(sheet, x0 + slab.x, slab.y + 7, 8, 1, "334")
		_rect(sheet, x0 + slab.x + 7, slab.y, 1, 8, "334")
	if column == 1:
		for i in 5:
			_px(sheet, x0 + 3 + i, 2 + i / 2, "334")


func _brick_face(sheet: Image, column: int) -> void:
	var x0 := column * T
	for y in T:
		for x in T:
			var joint := y % 4 == 3 or (x + y / 4 % 2 * 4) % 8 == 7
			_px(sheet, x0 + x, y, "334" if joint else ("667" if y % 4 == 0 else "556"))
	_rect(sheet, x0, 0, T, 2, "777")
	_rect(sheet, x0, 2, T, 1, "223")
	_rect(sheet, x0, 15, T, 1, "112")


## Скелясте урвище: стовпи каменю зі світлим лівим боком.
func _cliff(sheet: Image, column: int, codes: Array) -> void:
	var x0 := column * T
	for x in T:
		var local := x % 8 if x < 8 else (x - 8) % 5
		for y in T:
			var code: String = codes[2]
			if local == 0: code = codes[0]
			elif local == 1: code = codes[3]
			elif local >= 4: code = codes[1]
			if y < 2 + (x * 5) % 3: code = codes[3]
			elif (y + x / 3 * 5) % 9 == 0: code = codes[0]
			if y == 15: code = codes[0]
			_px(sheet, x0 + x, y, code)


func _dunes(sheet: Image, column: int) -> void:
	var x0 := column * T
	_rect(sheet, x0, 0, T, T, "753")
	for y in range(2, T, 5):
		for x in T:
			var crest := y + roundi(1.4 * sin((x + y * 3) * TAU / T))
			_px(sheet, x0 + x, posmod(crest, T), "775")
			_px(sheet, x0 + x, posmod(crest + 1, T), "642")
			if x % 2:
				_px(sheet, x0 + x, posmod(crest + 2, T), "642")


# --- Предмети 16×32 ---
# колона, трон, світильник, ліжко, стіл, шафа, кактус, камінь, кристали, обеліск

func _props() -> Image:
	var sheet := _new(T * 10, T * 2)
	_box(sheet, 3, 3, 10, 26, "556")
	for i: Array in [[4, "777"], [5, "667"], [9, "445"], [10, "334"], [11, "334"]]:
		_rect(sheet, i[0], 4, 1, 24, i[1])
	_box(sheet, 1, 0, 14, 5, "667")
	_box(sheet, 1, 27, 14, 5, "667")

	_box(sheet, T + 2, 3, 12, 26, "640")
	_box(sheet, T + 4, 6, 8, 13, "511")
	_box(sheet, T + 1, 18, 14, 12, "640")
	_rect(sheet, T + 4, 19, 8, 5, "611")
	_rect(sheet, T + 3, 4, 10, 1, "763")
	_box(sheet, T + 6, 0, 4, 6, "367")

	var x := T * 2
	_box(sheet, x + 6, 17, 4, 13, "445")
	_box(sheet, x + 4, 28, 8, 4, "445")
	_gem(sheet, x + 8, 11, 4, 8)

	x = T * 3
	_box(sheet, x + 1, 6, 14, 26, "532")
	_rect(sheet, x + 2, 9, 12, 21, "777")
	_rect(sheet, x + 2, 17, 12, 13, "236")
	_rect(sheet, x + 2, 17, 12, 2, "357")
	_rect(sheet, x + 4, 10, 8, 5, "667")

	x = T * 4
	_box(sheet, x + 2, 24, 3, 8, "421")
	_box(sheet, x + 11, 24, 3, 8, "421")
	_box(sheet, x, 17, 16, 9, "643")
	_rect(sheet, x + 1, 18, 14, 1, "754")
	_box(sheet, x + 6, 13, 5, 7, "367")

	x = T * 5
	_box(sheet, x, 2, 16, 30, "421")
	for shelf in 3:
		var y := 5 + shelf * 9
		_rect(sheet, x + 2, y, 12, 7, "211")
		for i in 5:
			var short := (i + shelf) % 2
			var book: String = ["611", "257", "760", "363", "666"][(i * 2 + shelf) % 5]
			_rect(sheet, x + 3 + i * 2, y + 1 + short, 2, 6 - short, book)

	x = T * 6
	_box(sheet, x + 5, 7, 6, 24, "252")
	_box(sheet, x + 1, 13, 4, 9, "252")
	_box(sheet, x + 11, 10, 4, 9, "252")
	_rect(sheet, x + 3, 18, 3, 3, "252")
	_rect(sheet, x + 10, 15, 3, 3, "252")
	for y in range(9, 29, 3):
		_px(sheet, x + 7, y, "574")
		_px(sheet, x + 9, y + 1, "131")
	_rect(sheet, x + 6, 6, 3, 2, "735")

	x = T * 7
	for y in range(18, 32):
		for column in T:
			var d := Vector2((column - 7.5) / 8.0, (y - 25.5) / 7.0).length()
			if d < 1.0:
				var code := "543"
				if d > 0.86: code = "211"
				elif column + y * 2 < 54: code = "654"
				elif column > 10: code = "432"
				_px(sheet, x + column, y, code)

	x = T * 8
	_gem(sheet, x + 4, 23, 3, 8)
	_gem(sheet, x + 12, 24, 3, 7)
	_gem(sheet, x + 8, 18, 4, 13)

	x = T * 9
	for y in range(1, 32):
		var half := 3 + y / 12 if y > 4 else maxi(1, y - 1)
		_rect(sheet, x + 8 - half - 1, y, half * 2 + 2, 1, "112")
		_rect(sheet, x + 8 - half, y, half * 2, 1, "345")
		_rect(sheet, x + 8 - half, y, 1, 1, "567")
	for rune: Vector2i in [Vector2i(7, 9), Vector2i(8, 13), Vector2i(7, 17), Vector2i(8, 21)]:
		_rect(sheet, x + rune.x - 1, rune.y, 3, 1, "277")
		_rect(sheet, x + rune.x, rune.y, 1, 3, "277")
	return sheet


## Кристал із центром у (cx, cy).
func _gem(image: Image, cx: int, cy: int, half_width: int, half_height: int) -> void:
	for dy in range(-half_height, half_height + 1):
		var half := roundi(half_width * (1.0 - absf(dy) / half_height))
		for dx in range(-half, half + 1):
			var code := "577" if dx < 0 else "257"
			if absi(dx) == half: code = "023"
			elif dx == 0: code = "777"
			_px(image, cx + dx, cy + dy, code)


func _cave_entrance() -> Image:
	var image := _new(80, 48)
	for x in 80:
		var top := maxi(0, int(30 * pow(absf(x - 39.5) / 40.0, 2.2) + 2 * sin(x * 0.9)) + 2)
		for y in range(top, 48):
			var code := "643"
			var facet := (x + y / 3) % 13
			if facet == 0: code = "421"
			elif facet < 4: code = "754"
			elif facet > 8: code = "532"
			if (y + x / 5 * 7) % 15 == 0: code = "421"
			if y < top + 2 or y == 47 or x == 0 or x == 79: code = "211"
			_px(image, x, y, code)
	for y in range(17, 48):
		for x in range(26, 54):
			var d := Vector2((x - 39.5) / 13.5, minf(0, y - 31) / 14.0).length()
			if d < 1.0:
				_px(image, x, y, "001" if d < 0.82 else "211")
	for side: int in [24, 55]:
		_gem(image, side, 40, 2, 6)
	return image


func _gate() -> Image:
	var image := _new(48, 32)
	_box(image, 0, 0, 48, 32, "234")
	_rect(image, 1, 1, 46, 2, "456")
	_box(image, 7, 5, 34, 27, "345")
	_rect(image, 23, 6, 2, 26, "112")
	for x: int in [10, 28]:
		_box(image, x, 8, 10, 10, "234")
		_rect(image, x + 2, 12, 6, 2, "277")
		_box(image, x, 21, 10, 8, "234")
	_gem(image, 24, 15, 5, 6)
	for x: int in [3, 43]:
		for y in range(6, 30, 6):
			_rect(image, x, y, 2, 3, "277")
	return image


func _battle_desert() -> Image:
	var image := _new(320, 180)
	_gradient(image, 0, 96, ["223", "334", "534", "743", "764"])
	for y in 80:
		for x in range(40, 110):
			if Vector2(x, y).distance_to(Vector2(74, 48)) < 17:
				_px(image, x, y, "775")
	_ridge(image, 86, 16, 0.016, "532", "643")
	for obelisk: Array in [[196, 40], [222, 54], [248, 34], [276, 58]]:
		for y in range(obelisk[1], 97):
			var half: int = mini(5, y - obelisk[1])
			if half > 0:
				_rect(image, obelisk[0] - half, y, half * 2, 1, "323")
				_rect(image, obelisk[0] - half, y, 1, 1, "543")
		_rect(image, obelisk[0] - 1, obelisk[1] + 10, 2, 6, "277")
	_gradient(image, 96, 180, ["642", "753", "764", "775", "764"])
	for i in 16:
		for x in 320:
			if sin(x * 0.03 + i * 2.1) > 0.1:
				_px(image, x, 100 + i * 5 + int(2 * sin(x * 0.05 + i)), "642")
	return image


func _battle_cave() -> Image:
	var image := _new(320, 180)
	_gradient(image, 0, 104, ["001", "112", "113", "224"])
	_ridge(image, 100, 34, 0.024, "113", "224")
	for x in 320:
		var drop := int(14 + 26 * pow(absf(sin(x * 0.11)), 6) + 10 * absf(sin(x * 0.031)))
		_rect(image, x, 0, 1, drop, "112")
		_rect(image, x, drop - 2, 1, 2, "334")
	_gradient(image, 97, 180, ["112", "223", "224", "334", "223"])
	for i in 90:
		var y := rng.randi_range(102, 176)
		var x := rng.randi_range(0, 312)
		var size := 1 + (y - 100) / 18
		_rect(image, x, y, size * 2, size, "112")
		_rect(image, x, y, size * 2 - 1, maxi(1, size - 1), "445")
	for gem: Array in [[30, 84, 6, 20], [42, 92, 5, 13], [20, 93, 4, 11], [282, 82, 7, 23], [296, 91, 5, 14], [268, 93, 4, 11], [150, 93, 3, 9]]:
		_gem(image, gem[0], gem[1], gem[2], gem[3])
	return image


func _gradient(image: Image, from: int, to: int, codes: Array) -> void:
	for y in range(from, to):
		for x in 320:
			_px(image, x, y, _dithered(codes, float(y - from) / (to - from), x, y))
