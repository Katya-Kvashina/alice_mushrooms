extends Control

const MUSHROOM := preload("res://assets/items/mushroom.svg")
const KEY := preload("res://assets/items/key.svg")
const INK := Color("#f4e6ca")
const GOLD := Color("#e8c58b")
const MUTED := Color("#c7b49c")
const PANEL_INK := Color(0.10, 0.07, 0.09, 0.94)

var hud: Control
var location: Label
var reality_label: Label
var objective: Label
var message: Label
var hover_name: Label
var inventory_bar: PanelContainer
var mushroom_button: Button
var key_button: Button
var dialogue_panel: PanelContainer
var speaker: Label
var line_text: Label
var next_button: Button
var ending: ColorRect
var restart_button: Button
var menu: ColorRect
var veil: ColorRect
var pulse_phase := 0.0


func _ready() -> void:
	_build_hud()
	_build_dialogue()
	_build_modal_layers()
	refresh()


func _build_hud() -> void:
	hud = _overlay(Color.TRANSPARENT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var heading := _panel(Rect2(28, 24, 392, 83), PANEL_INK, hud)
	var title_stack := _column(heading)
	title_stack.add_child(_label("АЛИСА  /  ГРИБНАЯ ТРОПА", 13, GOLD))
	location = _label("", 29)
	title_stack.add_child(location)

	var world_panel := _panel(Rect2(1010, 26, 241, 45), PANEL_INK, hud)
	reality_label = _label("", 16, GOLD)
	reality_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	world_panel.add_child(reality_label)

	var quest := _panel(Rect2(28, 627, 636, 69), PANEL_INK, hud)
	var quest_stack := _column(quest)
	quest_stack.add_child(_label("ЗАДАЧА", 13, GOLD))
	objective = _label("", 19)
	quest_stack.add_child(objective)

	hover_name = _label("", 18)
	hover_name.position = Vector2(28, 120)
	hover_name.add_theme_constant_override("outline_size", 7)
	hover_name.add_theme_color_override("font_outline_color", Color("#171018"))
	hud.add_child(hover_name)

	message = _label("", 20, GOLD)
	message.position = Vector2(28, 590)
	message.add_theme_constant_override("outline_size", 7)
	message.add_theme_color_override("font_outline_color", Color("#171018"))
	hud.add_child(message)

	inventory_bar = _panel(Rect2(885, 607, 366, 89), PANEL_INK, hud)
	var bag_stack := _column(inventory_bar)
	bag_stack.add_child(_label("СУМКА", 13, GOLD))
	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 8)
	bag_stack.add_child(slots)
	mushroom_button = _button("Пусто", Game.use_mushroom)
	mushroom_button.custom_minimum_size = Vector2(166, 41)
	mushroom_button.add_theme_constant_override("icon_max_width", 28)
	slots.add_child(mushroom_button)
	key_button = _button("Ключ", Game.select_key)
	key_button.custom_minimum_size = Vector2(130, 41)
	key_button.add_theme_constant_override("icon_max_width", 28)
	key_button.icon = KEY
	slots.add_child(key_button)


func _build_dialogue() -> void:
	dialogue_panel = _panel(Rect2(132, 508, 724, 178), Color("#201721"))
	var stack := _column(dialogue_panel)
	speaker = _label("", 20, GOLD)
	stack.add_child(speaker)
	line_text = _label("", 21)
	line_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line_text.custom_minimum_size.y = 57
	stack.add_child(line_text)
	next_button = _button("Далее  ›", Game.dialogue.advance)
	next_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	stack.add_child(next_button)


func _build_modal_layers() -> void:
	veil = _overlay(Color(0.075, 0.035, 0.063, 0.0))
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ending = _overlay(Color(0.05, 0.03, 0.06, 0.21))
	var final_card := _panel(Rect2(294, 472, 692, 218), Color("#201721"), ending)
	var final_stack := _column(final_card)
	var final_zone := _label("ПОЛЯНА БЕЗУМНОГО ШЛЯПНИКА", 15, GOLD)
	final_zone.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	final_stack.add_child(final_zone)
	var final_words := _label("Ты увидела лишь начало.\nНастоящее безумие ещё впереди…\nПродолжение следует", 24)
	final_words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	final_stack.add_child(final_words)
	restart_button = _button("Начать заново", Game.restart)
	restart_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	final_stack.add_child(restart_button)

	menu = _overlay(Color(0.035, 0.025, 0.04, 0.74))
	var menu_card := _panel(Rect2(449, 252, 382, 216), Color("#201721"), menu)
	var menu_stack := _column(menu_card)
	var title := _label("Пауза", 30, GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_stack.add_child(title)
	menu_stack.add_child(_button("Продолжить", _toggle_menu))
	menu_stack.add_child(_button("Начать заново", _restart_from_menu))
	menu_stack.add_child(_button("Выйти из игры", get_tree().quit))
	menu.hide()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_toggle_menu()
		get_viewport().set_input_as_handled()


func _toggle_menu() -> void:
	menu.visible = not menu.visible
	Game.set_menu_open(menu.visible)


func _restart_from_menu() -> void:
	_toggle_menu()
	Game.restart()


func covers_mouse() -> bool:
	var hovered := get_viewport().gui_get_hovered_control()
	return hovered != null and is_ancestor_of(hovered)


func refresh() -> void:
	ending.visible = Game.zone == Game.Zone.CLEARING
	hud.visible = not ending.visible
	if ending.visible:
		return
	var in_forest := Game.zone == Game.Zone.FOREST
	location.text = "Грибной лес" if in_forest else "Сад пробуждения"
	reality_label.text = "◇  Кошмарная реальность" if Game.nightmare() else "◇  Обычный мир"
	reality_label.modulate = Color("#ff9f9f") if Game.nightmare() else Color.WHITE
	objective.text = Game.feedback.objective(Game.zone, Game.nightmare(), Game.puzzle, Game.inventory)
	var count := Game.inventory.mushrooms.size()
	mushroom_button.text = "Гриб  ×%d" % count if count else "Пусто"
	mushroom_button.icon = MUSHROOM if count else null
	mushroom_button.disabled = count == 0 or Game.blocked()
	mushroom_button.tooltip_text = "Сменить реальность" if Game.inventory.mushroom_enabled else "Гриб пока недоступен"
	key_button.visible = Game.inventory.has_key
	key_button.disabled = Game.blocked()
	key_button.text = "Ключ ✓" if Game.inventory.key_selected else "Ключ"
	dialogue_panel.visible = Game.dialogue.is_active()
	if dialogue_panel.visible:
		var line: Array = Game.dialogue.line()
		speaker.text = line[0]
		line_text.text = line[1]
		var last: bool = Game.dialogue.index == Game.dialogue.LINES[Game.dialogue.current].size() - 1
		next_button.text = "Завершить" if last else "Далее  ›"


func present(hovered: String, delta: float) -> void:
	hover_name.text = hovered
	message.text = "" if Game.dialogue.is_active() else Game.feedback.message
	veil.color.a = Game.reality.veil_opacity()
	pulse_phase += delta * 5.0
	var pulse := 0.25 + 0.20 * sin(pulse_phase)
	var show_hint: bool = Game.feedback.pulsing() and not Game.blocked() and Game.hint_enabled()
	mushroom_button.modulate = Color(1.0 + pulse, 1.0 + pulse, 0.83) if show_hint else Color.WHITE
	if show_hint:
		mushroom_button.tooltip_text = "Используй гриб, чтобы сменить реальность."


func _style(fill: Color, border: Color, corner: int, inset: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(1)
	box.set_corner_radius_all(corner)
	box.content_margin_left = inset
	box.content_margin_right = inset
	box.content_margin_top = inset / 2.0
	box.content_margin_bottom = inset / 2.0
	return box


func _panel(rect: Rect2, fill := PANEL_INK, parent: Control = self) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.position = rect.position
	panel.size = rect.size
	panel.add_theme_stylebox_override("panel", _style(fill, Color("#80664b"), 7, 14))
	parent.add_child(panel)
	return panel


func _column(parent: Control) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	parent.add_child(column)
	return column


func _label(value: String, font_size: int, shade := INK) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", shade)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _button(value: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = value
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.custom_minimum_size.y = 38
	button.add_theme_color_override("font_color", INK)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_disabled_color", MUTED)
	button.add_theme_stylebox_override("normal", _style(Color("#382931"), Color("#8d7055"), 5, 11))
	button.add_theme_stylebox_override("hover", _style(Color("#564039"), GOLD, 5, 11))
	button.add_theme_stylebox_override("pressed", _style(Color("#6a483b"), GOLD, 5, 11))
	button.add_theme_stylebox_override("disabled", _style(Color("#292128"), Color("#53443c"), 5, 11))
	button.pressed.connect(action)
	return button


func _overlay(tint: Color) -> ColorRect:
	var layer := ColorRect.new()
	layer.color = tint
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(layer)
	return layer
