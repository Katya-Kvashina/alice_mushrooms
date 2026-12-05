extends Node2D

const GRID_ORIGIN := Vector2(48, 488)
const GRID_STEP := 16
const GRID_SIZE := Vector2i(75, 11)
const BODY_MARGIN := 11.0

@export_enum("Сад", "Лес", "Поляна") var zone: int
@export var blocked_ground: Rect2
@export var nightmare_background: Texture2D

@onready var player = get_node_or_null("Player")
@onready var ui = $HUD/Interface
@onready var background: Sprite2D = $Background
@onready var normal_background := background.texture
@onready var gate = get_node_or_null("Hotspots/Gate")
@onready var cat = get_node_or_null("Hotspots/Cat")

var normal_cat: Texture2D
var closed_gate: Texture2D
var navigation := AStarGrid2D.new()
var pending: Node2D


func _ready() -> void:
	if zone != Game.Zone.CLEARING:
		_setup_navigation()
		player.arrived.connect(_arrived)
	if cat:
		normal_cat = cat.texture
		closed_gate = gate.texture
	Game.updated.connect(_refresh)
	Game.enter_scene(zone)


func _setup_navigation() -> void:
	navigation.region = Rect2i(Vector2i.ZERO, GRID_SIZE)
	navigation.cell_size = Vector2(GRID_STEP, GRID_STEP)
	navigation.offset = GRID_ORIGIN
	navigation.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	navigation.update()
	for y in GRID_SIZE.y:
		for x in GRID_SIZE.x:
			var cell := Vector2i(x, y)
			if blocked_ground.grow(BODY_MARGIN).has_point(navigation.get_point_position(cell)):
				navigation.set_point_solid(cell)


func _process(delta: float) -> void:
	if zone == Game.Zone.CLEARING:
		return
	var hovered := _hotspot_at(get_global_mouse_position()) if not Game.blocked() and not ui.covers_mouse() else null
	for spot in $Hotspots.get_children():
		spot.highlight(spot == hovered)
	ui.present(hovered.caption if hovered else "", delta)


func _unhandled_input(event: InputEvent) -> void:
	if zone == Game.Zone.CLEARING or Game.blocked():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var point: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		var spot := _hotspot_at(point)
		if spot or Rect2(GRID_ORIGIN, Vector2(GRID_SIZE * GRID_STEP)).has_point(point):
			_walk_to(spot.approach if spot else point, spot)
			get_viewport().set_input_as_handled()


func _hotspot_at(point: Vector2) -> Node2D:
	for spot in $Hotspots.get_children():
		if spot.hit(point):
			return spot
	return null


func _walk_to(point: Vector2, spot: Node2D) -> void:
	var start := _nearest_cell(player.position)
	var end := _nearest_cell(point)
	pending = spot
	player.walk(navigation.get_point_path(start, end))


func _nearest_cell(point: Vector2) -> Vector2i:
	var nearest := Vector2i.ZERO
	var best_distance := INF
	for y in GRID_SIZE.y:
		for x in GRID_SIZE.x:
			var cell := Vector2i(x, y)
			if navigation.is_point_solid(cell):
				continue
			var distance := point.distance_squared_to(navigation.get_point_position(cell))
			if distance < best_distance:
				best_distance = distance
				nearest = cell
	return nearest


func _arrived() -> void:
	var target := pending
	pending = null
	if target and target.visible:
		Game.interact(target.action)


func _refresh() -> void:
	if zone == Game.Zone.CLEARING:
		ui.refresh()
		return
	if Game.blocked():
		player.stop()
		pending = null
	for spot in $Hotspots.get_children():
		spot.visible = Game.available(spot.action)
	if zone == Game.Zone.FOREST:
		background.texture = nightmare_background if Game.nightmare() else normal_background
		cat.texture = cat.alternate if Game.nightmare() else normal_cat
		gate.texture = gate.opened if Game.puzzle.gate_open else closed_gate
		gate.self_modulate = Color.WHITE
		gate.modulate = Color("#c29a93") if Game.nightmare() else Color.WHITE
		gate.caption = "Открытые ворота" if Game.puzzle.gate_open else "Ворота"
	ui.refresh()
