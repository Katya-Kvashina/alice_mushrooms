extends Node

const HINT_DELAY := 15.0

var idle_seconds := 0.0
var message := ""
var message_seconds := 0.0


func tick(delta: float, blocked: bool, hint_enabled: bool) -> void:
	if blocked:
		return
	message_seconds = maxf(0.0, message_seconds - delta)
	if message_seconds == 0.0:
		message = ""
	if hint_enabled:
		idle_seconds += delta


func pulsing() -> bool:
	return idle_seconds >= HINT_DELAY


func mark_progress() -> void:
	idle_seconds = 0.0
	message = ""
	message_seconds = 0.0


func say(text: String) -> void:
	message = text
	message_seconds = 4.0


func objective(zone: int, nightmare: bool, puzzle, inventory) -> String:
	if zone == 0:
		return "Иди через каменную арку в Грибной лес." if puzzle.caterpillar_done else "Осмотрись и поговори с Гусеницей."
	if nightmare:
		return "Используй гриб, чтобы вернуться." if puzzle.key_taken else "Осмотри кошмарный лес. Здесь что-то спрятано."
	if puzzle.gate_open:
		return "Пройди через открытые ворота."
	if inventory.has_key:
		return "Выбери ключ в сумке и подойди к воротам."
	if inventory.mushrooms.size() < 2:
		return "Найди два гриба (%d/2)." % inventory.mushrooms.size()
	if not inventory.mushroom_enabled:
		return "Поговори с Чеширским Котом."
	return "Используй гриб в сумке, чтобы изменить мир."
