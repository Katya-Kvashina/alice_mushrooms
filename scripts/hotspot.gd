extends Sprite2D

@export var action: StringName
@export var caption: String
@export var hit_size := Vector2(80, 80)
@export var approach: Vector2
@export var alternate: Texture2D
@export var opened: Texture2D

var highlighted := false


func hit(point: Vector2) -> bool:
	return visible and Rect2(position - hit_size / 2.0, hit_size).has_point(point)


func highlight(value: bool) -> void:
	if value == highlighted:
		return
	highlighted = value
	self_modulate = Color(1.32, 1.23, 1.08) if value else Color.WHITE
	queue_redraw()


func _draw() -> void:
	if highlighted or action == &"arch":
		var anchor := Vector2(0, (hit_size.y / 2.0 + 7.0) / scale.y)
		var size := 6.0 / scale.y
		var diamond := PackedVector2Array([
			anchor + Vector2(0, -size), anchor + Vector2(size, 0),
			anchor + Vector2(0, size), anchor + Vector2(-size, 0),
		])
		draw_colored_polygon(diamond, Color("#ffe3a4") if highlighted else Color("#d0ad70"))
