extends Node

signal started
signal changed
signal finished

enum World { NORMAL, NIGHTMARE }

const DURATION := 1.5

var world := World.NORMAL
var transitioning := false
var elapsed := 0.0


func request(in_forest: bool, enabled: bool, in_dialogue: bool) -> bool:
	if not in_forest or not enabled or in_dialogue or transitioning:
		return false
	transitioning = true
	elapsed = 0.0
	started.emit()
	return true


func tick(delta: float) -> void:
	if not transitioning:
		return
	var before := elapsed
	elapsed = minf(DURATION, elapsed + delta)
	if before < DURATION / 2.0 and elapsed >= DURATION / 2.0:
		world = World.NIGHTMARE if world == World.NORMAL else World.NORMAL
		changed.emit()
	if elapsed >= DURATION:
		transitioning = false
		finished.emit()


func veil_opacity() -> float:
	if not transitioning:
		return 0.0
	return sin(PI * elapsed / DURATION)


func reset() -> void:
	world = World.NORMAL
	transitioning = false
	elapsed = 0.0
	changed.emit()
