extends SceneTree
## Переводить намальовані аркуші з assets/source/ (JPG на чорному тлі) у кадри для гри.
## Чорне тло стає прозорим, світіння — напівпрозорим. Кожен кадр вирівнюється по ногах
## і по центру стегон, а весь аркуш зменшується одним масштабом, щоб пропорції не плавали.
##
## Запуск:
##   Godot_v4.7.2-stable_win64_console.exe --headless --path . -s res://assets/import_art.gd

const SHEETS := [
	# Олівія на мапі: ряди вниз, угору, праворуч, ліворуч.
	# Стовпці в грі: стійка, крок, крок (в аркуші стійка посередині).
	{"source": "olivia_map", "grid": Vector2i(3, 4), "frame": Vector2i(128, 128), "height": 120, "order": [1, 0, 2]},
	# Олівія в бою: очікування, удар, техніка, шкода/поразка/перемога.
	{"source": "olivia_battle", "grid": Vector2i(3, 4), "frame": Vector2i(256, 256), "height": 240, "order": [0, 1, 2]},
	# Мутанти: повзун, крилань, брут; кадри: очікування, атака, шкода.
	{"source": "mutants", "grid": Vector2i(3, 3), "frame": Vector2i(320, 320), "height": 300, "order": [0, 1, 2], "fit": true},
]
## Тло: темні пікселі, з'єднані з краями кадру.
const BACKGROUND := 0.07
## Світіння: насичені кольори (кристали, іскри) поруч із тлом. Тьмяні напівпрозорі.
const GLOW_SATURATION := 0.55
const GLOW_SOLID := 0.35
## Замкнені дірки в тлі (між рукою й тулубом): майже чистий чорний, велика пляма.
const HOLE := 0.04
const HOLE_MIN_PIXELS := 200


func _initialize() -> void:
	for sheet: Dictionary in SHEETS:
		_import(sheet)
	quit()


func _import(sheet: Dictionary) -> void:
	var image := Image.load_from_file(ProjectSettings.globalize_path("res://assets/source/%s.jpg" % sheet.source))
	image.convert(Image.FORMAT_RGBA8)
	var grid: Vector2i = sheet.grid
	var cell := image.get_size() / grid
	var frames: Array[Image] = []
	var tallest := 0
	var widest := 0
	for row in grid.y:
		for col in grid.x:
			var frame := image.get_region(Rect2i(Vector2i(col, row) * cell, cell))
			_key_out(frame)
			frames.append(frame)
			var used := frame.get_used_rect()
			tallest = maxi(tallest, used.size.y)
			widest = maxi(widest, used.size.x)
	var target: Vector2i = sheet.frame
	var scale := float(sheet.height) / tallest
	if sheet.get("fit", false):
		scale = minf(scale, float(target.x - 8) / widest)
	var out := Image.create_empty(target.x * grid.x, target.y * grid.y, false, Image.FORMAT_RGBA8)
	for row in grid.y:
		for col in grid.x:
			var order: Array = sheet.order
			var frame := frames[row * grid.x + order[col]]
			var used := frame.get_used_rect()
			if used.size == Vector2i.ZERO:
				continue
			var hips := _hips_x(frame, used)
			var piece := frame.get_region(used)
			var size := Vector2i((Vector2(used.size) * scale).round())
			piece.resize(maxi(size.x, 1), maxi(size.y, 1), Image.INTERPOLATE_LANCZOS)
			var cell_origin := Vector2i(col, row) * target
			var x := cell_origin.x + int(round(target.x / 2.0 - (hips - used.position.x) * scale))
			var y := cell_origin.y + target.y - size.y - 2
			_blit_clipped(out, piece, Vector2i(x, y), Rect2i(cell_origin, target))
	out.save_png(ProjectSettings.globalize_path("res://assets/%s.png" % sheet.source))
	print("saved assets/%s.png %s, scale %.2f" % [sheet.source, out.get_size(), scale])


## Робить прозорим лише чорне тло, з'єднане з краями кадру, і світіння поруч із ним.
## Усе всередині контуру фігури лишається непрозорим, навіть темний комбінезон.
func _key_out(frame: Image) -> void:
	var size := frame.get_size()
	var reached := {}
	var stack: Array[Vector2i] = []
	for x in size.x:
		stack.append(Vector2i(x, 0))
		stack.append(Vector2i(x, size.y - 1))
	for y in size.y:
		stack.append(Vector2i(0, y))
		stack.append(Vector2i(size.x - 1, y))
	while not stack.is_empty():
		var p: Vector2i = stack.pop_back()
		if p.x < 0 or p.y < 0 or p.x >= size.x or p.y >= size.y or reached.has(p):
			continue
		var c := frame.get_pixel(p.x, p.y)
		var v := maxf(c.r, maxf(c.g, c.b))
		var glow := c.s > GLOW_SATURATION and v < GLOW_SOLID
		if v > BACKGROUND and not glow:
			continue
		reached[p] = true
		if v <= BACKGROUND:
			frame.set_pixel(p.x, p.y, Color(0, 0, 0, 0))
		else:
			# Світіння лежало на чорному: прозорість за яскравістю, колір відновлюємо.
			var a := clampf((v - BACKGROUND) / (GLOW_SOLID - BACKGROUND), 0.0, 1.0)
			frame.set_pixel(p.x, p.y, Color(minf(c.r / a, 1.0), minf(c.g / a, 1.0), minf(c.b / a, 1.0), a))
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			stack.append(p + step)
	_clear_holes(frame)


## Центр мас на висоті стегон, щоб фігура не «гуляла» по кадру.
func _hips_x(frame: Image, used: Rect2i) -> float:
	var top := used.end.y - int(used.size.y * 0.5)
	var bottom := used.end.y - int(used.size.y * 0.38)
	var sum := 0.0
	var count := 0
	for y in range(top, bottom):
		for x in range(used.position.x, used.end.x):
			if frame.get_pixel(x, y).a > 0.8:
				sum += x
				count += 1
	return sum / count if count else used.get_center().x


func _blit_clipped(out: Image, piece: Image, at: Vector2i, bounds: Rect2i) -> void:
	var area := Rect2i(at, piece.get_size()).intersection(bounds)
	if area.size.x <= 0 or area.size.y <= 0:
		return
	out.blend_rect(piece, Rect2i(area.position - at, area.size), area.position)


## Тло, замкнене всередині фігури, не з'єднане з краями. Тонкий контур і тіні
## не чіпаємо: прибираємо лише великі плями майже чистого чорного.
func _clear_holes(frame: Image) -> void:
	var size := frame.get_size()
	var seen := {}
	for y in size.y:
		for x in size.x:
			var start := Vector2i(x, y)
			if seen.has(start) or not _is_hole(frame, start):
				continue
			var region: Array[Vector2i] = [start]
			seen[start] = true
			var index := 0
			while index < region.size():
				var p := region[index]
				index += 1
				for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					var next := p + step
					if next.x < 0 or next.y < 0 or next.x >= size.x or next.y >= size.y:
						continue
					if seen.has(next) or not _is_hole(frame, next):
						continue
					seen[next] = true
					region.append(next)
			if region.size() >= HOLE_MIN_PIXELS:
				for p in region:
					frame.set_pixel(p.x, p.y, Color(0, 0, 0, 0))


func _is_hole(frame: Image, p: Vector2i) -> bool:
	var c := frame.get_pixel(p.x, p.y)
	return c.a > 0.0 and maxf(c.r, maxf(c.g, c.b)) <= HOLE
