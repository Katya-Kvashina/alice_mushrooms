extends SceneTree

const Reality := preload("res://scripts/reality_switch.gd")
const Feedback := preload("res://scripts/feedback.gd")

var game
var checks := 0
var failures := 0
var capture := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	if capture:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_module_checks()
	game = root.get_node("Game")
	_check(change_scene_to_file("res://scenes/awakening_garden.tscn") == OK, "Стартовая сцена загружается")
	await process_frame
	await process_frame
	var garden := current_scene
	_check(game.zone == game.Zone.GARDEN and game.inventory.mushrooms.is_empty(), "Начальное состояние")
	var player: CharacterBody2D = garden.get_node("Player")
	var ui = garden.get_node("HUD/Interface")
	_check(root.get_camera_2d().position == Vector2(640, 360), "Фиксированная камера")
	var start := player.position
	await _click_button(ui.mushroom_button)
	_click(Vector2(340, 659))
	await _wait(0.1)
	_check(player.position == start, "Пустой слот и панель задачи перехватывают ЛКМ")
	_escape()
	await process_frame
	_check(game.blocked() and ui.menu.visible, "Esc открывает паузу")
	_click(Vector2(520, 504))
	await _wait(0.15)
	_check(player.position == start, "Пауза перехватывает клик по земле")
	_escape()
	await process_frame
	_check(not game.blocked() and not ui.menu.visible, "Повторное Esc возвращает управление")
	await _snapshot("garden")

	_click(Vector2(520, 504))
	await _wait(1.5)
	_check(player.position.distance_to(Vector2(528, 504)) <= 16.0, "Клик по земле перемещает Алису")
	_click(Vector2(800, 504))
	var detoured := false
	var crossed_obstacle := false
	var solid: Rect2 = garden.blocked_ground
	for sample in 90:
		await physics_frame
		detoured = detoured or player.position.y > solid.end.y
		crossed_obstacle = crossed_obstacle or solid.has_point(player.position)
	_check(detoured and not crossed_obstacle and player.position.distance_to(Vector2(800, 504)) < 1.0, "Маршрут огибает физическое препятствие")

	_click(Vector2(1117, 345))
	await _wait(1.7)
	_check(game.zone == game.Zone.GARDEN and not game.puzzle.caterpillar_done and not game.feedback.message.is_empty(), "Арка закрыта до завершения диалога")
	_click(Vector2(390, 432))
	await _wait(3.4)
	_check(game.dialogue.current == &"caterpillar", "ЛКМ приводит Алису к Гусенице и открывает диалог")
	var talking_position := player.position
	_click(Vector2(1170, 530))
	await _wait(0.25)
	_check(player.position == talking_position, "Диалог блокирует ходьбу")
	await _click_button(ui.next_button)
	_check(not game.puzzle.caterpillar_done, "Первая реплика не открывает выход")
	await _click_button(ui.next_button)
	_check(game.puzzle.caterpillar_done, "Завершение разговора открывает выход")
	_click(Vector2(1117, 345))
	await _wait(3.2)
	if not _check(game.zone == game.Zone.FOREST, "Арка переводит в лес"):
		_finish()
		return

	var forest := current_scene
	player = forest.get_node("Player")
	ui = forest.get_node("HUD/Interface")
	var key: Sprite2D = forest.get_node("Hotspots/Key")
	_check(not key.visible and not key.hit(key.position), "Ключ скрыт и не принимает клик в обычном мире")
	game.interact(&"key")
	_check(not game.inventory.has_key, "Обычный мир не выдаёт ключ")
	await _snapshot("forest")

	_click(Vector2(640, 352))
	await _wait(2.35)
	_check(game.dialogue.current == &"early_cat", "Ранний диалог даёт подсказку о грибах")
	await _click_button(ui.next_button)
	_click(Vector2(352, 454))
	await _wait(1.5)
	_click(Vector2(352, 454))
	await _wait(0.2)
	_check(game.inventory.mushrooms.size() == 1, "Первый гриб подбирается один раз")
	await _click_button(ui.mushroom_button)
	_check(not game.reality.transitioning, "Одного гриба недостаточно")
	_click(Vector2(798, 454))
	await _wait(2.0)
	_check(game.inventory.mushrooms.size() == 2, "Второй гриб уникален")
	await _click_button(ui.mushroom_button)
	_check(not game.reality.transitioning, "Два гриба без диалога не активируют смену мира")

	_click(Vector2(640, 352))
	await _wait(0.9)
	_check(game.dialogue.current == &"cat", "После двух грибов Кот предлагает съесть гриб")
	await _click_button(ui.next_button)
	_check(not game.inventory.mushroom_enabled, "Сумка ждёт завершения всех реплик")
	await _click_button(ui.next_button)
	await _click_button(ui.next_button)
	_check(game.inventory.mushroom_enabled, "Гриб разблокирован")
	game.interact(&"gate")
	_check(not game.puzzle.gate_open, "Без переключения ворота открыть невозможно")
	await _wait(15.1)
	_check(game.feedback.pulsing() and ui.mushroom_button.modulate != Color.WHITE, "Через 15 секунд без прогресса кнопка гриба пульсирует")
	var shift_position := player.position

	await _click_button(ui.mushroom_button)
	_check(game.reality.transitioning, "Кнопка гриба запускает переход")
	_click(Vector2(810, 600))
	await _click_button(ui.mushroom_button)
	await _wait(0.38)
	_check(game.reality.transitioning and not game.nightmare(), "Повторный ввод блокируется, переход ещё длится")
	await _wait(1.2)
	_check(game.nightmare() and not game.reality.transitioning and player.position == shift_position, "Переход сохраняет позицию и блокирует ходьбу")
	_check(key.visible and key.hit(key.position), "Дупло отдаёт клики ключу только в кошмаре")
	_check(ui.reality_label.text.contains("Кошмарная"), "HUD показывает текущую реальность")
	await _snapshot("nightmare")

	_click(Vector2(640, 352))
	await _wait(0.12)
	_check(game.dialogue.current == &"nightmare_cat", "В кошмаре Кот подсказывает про дупло")
	await _click_button(ui.mushroom_button)
	_check(not game.reality.transitioning and game.nightmare() and game.dialogue.is_active(), "Гриб заблокирован во время диалога")
	await _click_button(ui.next_button)
	_click(Vector2(358, 381))
	await _wait(1.5)
	_check(game.inventory.has_key and game.puzzle.key_taken and not key.visible, "Ключ подобран и исчезает")
	await _click_button(ui.key_button)
	game.interact(&"gate")
	_check(not game.puzzle.gate_open and game.inventory.has_key, "Выбранный ключ не подходит в кошмаре")
	await _click_button(ui.mushroom_button)
	await _wait(1.6)
	_check(not game.nightmare() and game.inventory.mushrooms.size() == 2, "Возврат в обычный мир без расхода грибов")
	await _click_button(ui.key_button)
	game.interact(&"gate")
	_check(not game.puzzle.gate_open, "Невыбранный ключ не подходит")
	await _click_button(ui.mushroom_button)
	await _wait(1.6)
	_check(game.nightmare() and not key.visible, "Повторное переключение не восстанавливает ключ")
	await _click_button(ui.mushroom_button)
	await _wait(1.6)
	await _click_button(ui.key_button)
	_click(Vector2(1136, 375))
	await _wait(3.3)
	_check(game.puzzle.gate_open and not game.inventory.has_key and game.zone == game.Zone.FOREST, "ЛКМ по воротам открывает их и расходует выбранный ключ")
	_click(Vector2(1136, 375))
	await _wait(0.18)
	if not _check(game.zone == game.Zone.CLEARING, "Повторный клик переводит на поляну"):
		_finish()
		return
	await _snapshot("clearing")
	var final_ui = current_scene.get_node("HUD/Interface")
	_check(final_ui.ending.visible and not final_ui.hud.visible, "Финальный экран виден")
	_check(final_ui.veil.color.a == 0.0 and current_scene.get_node("Background").texture != null, "Финальная завеса не перекрывает фон поляны")
	await _click_button(current_scene.get_node("HUD/Interface").restart_button)
	await _wait(0.25)
	_check(game.zone == game.Zone.GARDEN and not game.puzzle.gate_open and not game.puzzle.caterpillar_done and not game.puzzle.key_taken and not game.nightmare() and game.inventory.mushrooms.is_empty() and not game.inventory.has_key and not game.inventory.mushroom_enabled, "Финальная кнопка сбрасывает весь прогресс")
	_finish()


func _module_checks() -> void:
	var reality := Reality.new()
	_check(not reality.request(false, true, false), "За пределами леса смена мира заблокирована")
	_check(not reality.request(true, true, true), "Контроллер блокирует смену мира в диалоге")
	_check(reality.request(true, true, false) and not reality.request(true, true, false), "Контроллер отсекает повторный запрос")
	reality.tick(0.74)
	_check(reality.world == Reality.World.NORMAL, "На 0,74 с ещё виден обычный мир")
	reality.tick(0.01)
	_check(reality.world == Reality.World.NIGHTMARE and reality.transitioning, "На 0,75 с под затемнением меняется мир")
	reality.tick(0.74)
	_check(reality.transitioning, "На 1,49 с ввод всё ещё заблокирован")
	reality.tick(0.01)
	_check(not reality.transitioning and reality.elapsed == 1.5, "Ввод разблокируется ровно на 1,5 с")
	reality.free()

	var feedback := Feedback.new()
	feedback.tick(14.9, false, true)
	feedback.tick(30.0, true, true)
	_check(not feedback.pulsing() and is_equal_approx(feedback.idle_seconds, 14.9), "Таймер подсказки стоит при блокировке")
	feedback.tick(0.1, false, true)
	_check(feedback.pulsing(), "Пульсация начинается через 15 секунд")
	feedback.mark_progress()
	_check(not feedback.pulsing() and feedback.idle_seconds == 0.0, "Прогресс сбрасывает таймер")
	feedback.free()


func _escape() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_ESCAPE
	event.pressed = true
	root.push_input(event, true)


func _click(point: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion, true)
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.pressed = pressed
		root.push_input(event, true)


func _click_button(button: Button) -> void:
	_click(button.get_global_rect().get_center())
	await process_frame
	await process_frame


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _snapshot(name: String) -> void:
	if capture:
		await RenderingServer.frame_post_draw
		var screenshot := root.get_texture().get_image()
		if screenshot:
			screenshot.save_png("res://.godot/preview_%s.png" % name)


func _check(value: bool, label: String) -> bool:
	checks += 1
	if value:
		print("OK  ", label)
	else:
		failures += 1
		printerr("FAIL  ", label)
	return value


func _finish() -> void:
	print("Проверок: %d, ошибок: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
