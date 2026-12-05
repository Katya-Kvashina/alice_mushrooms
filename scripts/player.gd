extends CharacterBody2D

signal arrived

const SPEED := 300.0

@onready var art: Sprite2D = $Art

var route := PackedVector2Array()
var walking := false
var step_phase := 0.0


func walk(points: PackedVector2Array) -> void:
	route = points
	walking = true


func stop() -> void:
	route.clear()
	velocity = Vector2.ZERO
	walking = false


func _physics_process(delta: float) -> void:
	if not walking:
		art.position.y = -56.0
		art.rotation = 0.0
		return
	var budget := SPEED * delta
	while budget > 0.01 and not route.is_empty():
		var offset := route[0] - position
		if absf(offset.x) > 0.5:
			art.flip_h = offset.x < 0.0
		var distance := offset.length()
		var motion := offset.limit_length(budget)
		if move_and_collide(motion) != null:
			stop()
			return
		if distance <= budget:
			route.remove_at(0)
		budget -= motion.length()
	if route.is_empty():
		stop()
		arrived.emit()
		return
	step_phase += delta * 15.0
	art.position.y = -56.0 - absf(sin(step_phase)) * 3.2
	art.rotation = sin(step_phase) * 0.025
