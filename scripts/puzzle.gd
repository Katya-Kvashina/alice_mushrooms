extends Node

enum GateResult { LOCKED, WRONG_WORLD, SELECT_KEY, UNLOCKED, EXIT }

var caterpillar_done := false
var key_taken := false
var gate_open := false


func finish_dialogue(id: StringName, inventory) -> bool:
	if id == &"caterpillar" and not caterpillar_done:
		caterpillar_done = true
		return true
	if id == &"cat" and not inventory.mushroom_enabled:
		inventory.enable_mushroom()
		return true
	return false


func cat_dialogue(nightmare: bool, mushroom_count: int) -> StringName:
	if nightmare:
		return &"nightmare_cat"
	return &"cat" if mushroom_count == 2 else &"early_cat"


func key_available(nightmare: bool) -> bool:
	return nightmare and not key_taken


func collect_key(nightmare: bool, inventory) -> bool:
	if not key_available(nightmare):
		return false
	key_taken = true
	return inventory.take_key()


func use_gate(nightmare: bool, inventory) -> GateResult:
	if nightmare:
		return GateResult.WRONG_WORLD
	if gate_open:
		return GateResult.EXIT
	if not inventory.has_key:
		return GateResult.LOCKED
	if not inventory.key_selected:
		return GateResult.SELECT_KEY
	gate_open = true
	inventory.spend_key()
	return GateResult.UNLOCKED


func reset() -> void:
	caterpillar_done = false
	key_taken = false
	gate_open = false
