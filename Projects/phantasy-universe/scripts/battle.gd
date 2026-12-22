class_name Battle
extends CanvasLayer
## Покроковий бій один на один.

signal finished(outcome: Outcome)
## Ворога переможено, але екран бою ще показує нагороду.
signal won

enum Outcome { WON, LOST, FLED }

const TECH_COST := 3
const PAUSE := 0.7
const ENEMIES := {
	"chick": {"name": "Пискун", "hp": 14, "attack": 6, "defence": 1, "exp": 4, "color": Color("d9c84a")},
	"mole": {"name": "Печерник", "hp": 18, "attack": 7, "defence": 3, "exp": 6, "color": Color("5f7396")},
	"stag": {"name": "Рогач", "hp": 26, "attack": 9, "defence": 3, "exp": 11, "color": Color("a8562f")},
	"toad": {"name": "Жаба-дракон", "hp": 36, "attack": 10, "defence": 4, "exp": 18, "color": Color("9a6fd0")},
	# Мутанти Матки, аркуш assets/mutants.png.
	"crawler": {"name": "Повзун", "hp": 16, "attack": 7, "defence": 2, "exp": 6, "color": Color("c8a890"), "sheet": "mutants", "row": 0, "height": 150.0},
	"flyer": {"name": "Крилань", "hp": 14, "attack": 8, "defence": 1, "exp": 7, "color": Color("c8a890"), "sheet": "mutants", "row": 1, "height": 165.0},
	"brute": {"name": "Брут", "hp": 40, "attack": 11, "defence": 4, "exp": 22, "color": Color("c8a890"), "sheet": "mutants", "row": 2, "height": 185.0},
}

var hero: Hero
var enemy := {}
var enemy_hp := 0
var _guarding := false
var _view: EnemyView
var _hero_view: HeroView
var _field := TextureRect.new()
var _message: Label
var _stats: Label
var _buttons: Array[Button] = []


func _ready() -> void:
	_build_ui()


func start(with_hero: Hero, enemy_ids: Array, backdrop: String) -> void:
	hero = with_hero
	var id: String = enemy_ids.pick_random()
	enemy = ENEMIES[id].merged({"id": id})
	enemy_hp = enemy.hp
	_view.show_enemy(enemy)
	_hero_view.hold("idle")
	_field.texture = Art.texture(backdrop)
	show()
	_message.text = "З'являється %s!" % enemy.name
	_begin_turn()


func _begin_turn() -> void:
	_guarding = false
	_hero_view.hold("idle")
	_update_stats()
	for button in _buttons:
		button.disabled = false
	_buttons[1].disabled = hero.tp < TECH_COST
	_buttons[2].disabled = hero.tp < TECH_COST
	_buttons[0].grab_focus()


func _act(action: String) -> void:
	for button in _buttons:
		button.disabled = true
	match action:
		"attack":
			await _hero_view.play("attack")
			_hit_enemy("%s атакує" % hero.name, _damage(hero.attack, enemy.defence))
		"fire":
			hero.tp -= TECH_COST
			await _hero_view.play("tech")
			_hit_enemy("Вогняна техніка", _damage(hero.attack + 6, 0))
		"heal":
			hero.tp -= TECH_COST
			await _hero_view.play("tech")
			var healed := mini(15 + hero.level * 2, hero.max_hp - hero.hp)
			hero.hp += healed
			_message.text = "%s відновлює %d HP." % [hero.name, healed]
		"guard":
			_guarding = true
			_hero_view.hold("guard")
			_message.text = "%s захищається." % hero.name
		"flee":
			if randf() < 0.6:
				_message.text = "Вдалося втекти!"
				await _pause()
				_end(Outcome.FLED)
				return
			_message.text = "Втекти не вдалося!"
	_update_stats()
	await _pause()
	if enemy_hp <= 0:
		await _win()
		return
	await _enemy_turn()
	_update_stats()
	await _pause()
	if hero.hp <= 0:
		_hero_view.hold("down")
		_message.text = "%s втрачає свідомість..." % hero.name
		await _pause()
		_end(Outcome.LOST)
		return
	_begin_turn()


func _enemy_turn() -> void:
	_view.pose(1)
	await get_tree().create_timer(0.25).timeout
	var damage := _damage(enemy.attack, hero.defence)
	if _guarding:
		damage = maxi(1, damage / 2)
	hero.hp = maxi(0, hero.hp - damage)
	_hero_view.play("hurt")
	_message.text = "%s б'є у відповідь: %d шкоди." % [enemy.name, damage]


func _win() -> void:
	won.emit()
	_view.hide()
	_hero_view.hold("victory")
	var leveled := hero.gain_exp(enemy.exp)
	_message.text = "Перемога! Досвід: +%d." % enemy.exp
	if leveled:
		_message.text += " Новий рівень: %d!" % hero.level
	_update_stats()
	await _pause()
	await _pause()
	_end(Outcome.WON)


func _end(outcome: Outcome) -> void:
	hide()
	finished.emit(outcome)


func _hit_enemy(prefix: String, damage: int) -> void:
	enemy_hp = maxi(0, enemy_hp - damage)
	_message.text = "%s: %d шкоди." % [prefix, damage]
	_view.flash()
	_view.pose(2)


func _damage(attack: int, defence: int) -> int:
	return maxi(1, attack - defence + randi_range(-2, 2))


func _pause() -> void:
	await get_tree().create_timer(PAUSE).timeout


func _update_stats() -> void:
	_stats.text = "%s  Рів. %d    HP %d/%d    TP %d/%d        %s  HP %d/%d" % [
		hero.name, hero.level, hero.hp, hero.max_hp, hero.tp, hero.max_tp,
		enemy.name, enemy_hp, enemy.hp,
	]


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	_field.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_field.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_field.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(_field)


	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	column.add_theme_constant_override("separation", 8)
	root.add_child(column)

	_message = _make_label(column, 18)
	_view = EnemyView.new()
	_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	# Ворог зникає після перемоги, а місце під нього лишається.
	var stage := MarginContainer.new()
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.add_child(_view)
	column.add_child(stage)
	# Героїня внизу ліворуч, спиною до гравця, як у Phantasy Star II.
	_hero_view = HeroView.new()
	_hero_view.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_hero_view.size_flags_vertical = Control.SIZE_SHRINK_END
	stage.add_child(_hero_view)
	_stats = _make_label(column, 14)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	column.add_child(row)
	_add_button(row, "Атака", "attack")
	_add_button(row, "Вогонь (%d)" % TECH_COST, "fire")
	_add_button(row, "Зцілення (%d)" % TECH_COST, "heal")
	_add_button(row, "Захист", "guard")
	_add_button(row, "Втеча", "flee")


func _make_label(parent: Node, font_size: int) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_constant_override("outline_size", 5)
	label.add_theme_color_override("font_outline_color", Color("10122a"))
	parent.add_child(label)
	return label


func _add_button(parent: Node, text: String, action: String) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 52
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 14)
	button.pressed.connect(_act.bind(action))
	parent.add_child(button)
	_buttons.append(button)
