extends Node

signal changed

var mushrooms: Array[StringName] = []
var mushroom_enabled := false
var has_key := false
var key_selected := false


func add_mushroom(id: StringName) -> bool:
	if id not in [&"hollow_mushroom", &"log_mushroom"] or id in mushrooms:
		return false
	mushrooms.append(id)
	changed.emit()
	return true


func enable_mushroom() -> void:
	mushroom_enabled = true
	changed.emit()


func take_key() -> bool:
	if has_key:
		return false
	has_key = true
	changed.emit()
	return true


func toggle_key() -> void:
	if has_key:
		key_selected = not key_selected
		changed.emit()


func spend_key() -> void:
	has_key = false
	key_selected = false
	changed.emit()


func reset() -> void:
	mushrooms.clear()
	mushroom_enabled = false
	has_key = false
	key_selected = false
	changed.emit()
