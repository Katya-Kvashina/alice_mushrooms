extends Node

signal changed
signal finished(id: StringName)

const LINES := {
	&"caterpillar": [
		["Алиса", "Где я? Как мне отсюда выбраться?"],
		["Гусеница", "Ты видишь лишь то, что этот мир позволяет тебе видеть. Отправляйся в Грибной лес. Там растут грибы, способные показать истинную суть вещей."],
	],
	&"early_cat": [
		["Чеширский Кот", "Поищи два гриба. Один прячется у дупла, другой — под поваленным деревом."],
	],
	&"cat": [
		["Чеширский Кот", "О, ты нашла их. Съешь один. Что тебе терять?"],
		["Алиса", "А что со мной случится?"],
		["Чеширский Кот", "Возможно, ты наконец проснёшься."],
	],
	&"nightmare_cat": [
		["Чеширский Кот", "Ничего не изменилось. Оно всегда было таким. Загляни в дупло. Здесь скрыто то, чего не существует в твоём прекрасном мире."],
	],
}

var current: StringName = &""
var index := 0


func is_active() -> bool:
	return current != &""


func line() -> Array:
	return LINES[current][index] if is_active() else []


func begin(id: StringName) -> void:
	if is_active():
		return
	current = id
	index = 0
	changed.emit()


func advance() -> void:
	if not is_active():
		return
	index += 1
	if index == LINES[current].size():
		var completed := current
		reset()
		finished.emit(completed)
	else:
		changed.emit()


func reset() -> void:
	current = &""
	index = 0
	changed.emit()
