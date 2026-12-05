extends Node

signal updated

enum Zone { GARDEN, FOREST, CLEARING }

const SCENES := [
	"res://scenes/awakening_garden.tscn",
	"res://scenes/mushroom_forest.tscn",
	"res://scenes/hatter_clearing.tscn",
]

var inventory := preload("res://scripts/inventory.gd").new()
var reality := preload("res://scripts/reality_switch.gd").new()
var puzzle := preload("res://scripts/puzzle.gd").new()
var dialogue := preload("res://scripts/dialogue.gd").new()
var feedback := preload("res://scripts/feedback.gd").new()
var zone := Zone.GARDEN
var loading_zone := false
var menu_open := false


func _ready() -> void:
	for module in [inventory, reality, puzzle, dialogue, feedback]:
		add_child(module)
	inventory.changed.connect(updated.emit)
	dialogue.changed.connect(updated.emit)
	dialogue.finished.connect(_finish_dialogue)
	reality.started.connect(updated.emit)
	reality.changed.connect(_progress)
	reality.finished.connect(updated.emit)


func _process(delta: float) -> void:
	# Count time before advancing the transition, so its final frame is paused too.
	feedback.tick(delta, blocked(), hint_enabled())
	if not menu_open:
		reality.tick(delta)


func blocked() -> bool:
	return menu_open or loading_zone or dialogue.is_active() or reality.transitioning


func nightmare() -> bool:
	return reality.world == reality.World.NIGHTMARE


func hint_enabled() -> bool:
	return zone == Zone.FOREST and inventory.mushroom_enabled


func set_menu_open(value: bool) -> void:
	menu_open = value
	updated.emit()


func enter_scene(id: int) -> void:
	zone = id as Zone
	loading_zone = false
	updated.emit()


func available(id: StringName) -> bool:
	if id in [&"hollow_mushroom", &"log_mushroom"]:
		return zone == Zone.FOREST and not nightmare() and id not in inventory.mushrooms
	if id == &"key":
		return zone == Zone.FOREST and puzzle.key_available(nightmare())
	return true


func use_mushroom() -> void:
	if blocked():
		return
	if not reality.request(zone == Zone.FOREST, inventory.mushroom_enabled, dialogue.is_active()):
		feedback.say("Пока рано. Поговори с Котом, когда найдёшь оба гриба.")
		updated.emit()


func select_key() -> void:
	if not blocked():
		inventory.toggle_key()
		if inventory.key_selected:
			feedback.say("Ключ выбран. Нажми на ворота.")


func interact(id: StringName) -> void:
	if blocked() or not available(id):
		return
	if zone == Zone.GARDEN:
		match id:
			&"caterpillar":
				dialogue.begin(&"caterpillar")
			&"arch":
				if puzzle.caterpillar_done:
					_change_zone(Zone.FOREST)
				else:
					feedback.say("Сначала поговори с Гусеницей.")
	elif zone == Zone.FOREST:
		match id:
			&"hollow_mushroom", &"log_mushroom":
				if inventory.add_mushroom(id):
					_progress()
			&"cat":
				dialogue.begin(puzzle.cat_dialogue(nightmare(), inventory.mushrooms.size()))
			&"key":
				if puzzle.collect_key(nightmare(), inventory):
					_progress()
			&"gate":
				_interact_gate()
	updated.emit()


func _interact_gate() -> void:
	match puzzle.use_gate(nightmare(), inventory):
		puzzle.GateResult.WRONG_WORLD:
			feedback.say("Здесь ворота не поддаются. Вернись в обычный мир.")
		puzzle.GateResult.LOCKED:
			feedback.say("Ворота заперты. Нужен ключ.")
		puzzle.GateResult.SELECT_KEY:
			feedback.say("Сначала выбери ключ в сумке.")
		puzzle.GateResult.UNLOCKED:
			_progress()
			feedback.say("Ворота открыты. Нажми на проход ещё раз.")
		puzzle.GateResult.EXIT:
			_change_zone(Zone.CLEARING)


func _finish_dialogue(id: StringName) -> void:
	if puzzle.finish_dialogue(id, inventory):
		_progress()


func _progress() -> void:
	feedback.mark_progress()
	updated.emit()


func _change_zone(destination: Zone) -> void:
	loading_zone = true
	feedback.mark_progress()
	var error := get_tree().change_scene_to_file(SCENES[destination])
	if error != OK:
		loading_zone = false
		push_error("Не удалось открыть сцену: %s" % SCENES[destination])


func restart() -> void:
	puzzle.reset()
	inventory.reset()
	dialogue.reset()
	reality.reset()
	_change_zone(Zone.GARDEN)
