extends Node2D

@export var grid_size: Vector2i = Vector2i(10, 10)
@export var cell_size: Vector2i = Vector2i(64, 64)

@export var grid_color := Color(1, 1, 1, 0.06)

# Paleta fija: azul, amarillo, rojo, verde (con alpha suave)
@export var palette := {
	"azul": Color(0.20, 0.60, 1.00, 0.25),
	"amarillo": Color(1.00, 0.90, 0.10, 0.25),
	"rojo": Color(1.00, 0.25, 0.25, 0.25),
	"verde": Color(0.20, 0.95, 0.45, 0.25),
}

var rng := RandomNumberGenerator.new()

# ahora guardamos color por celda: { Vector2i: Color }
var highlighted: Dictionary = {}

func to_cell(p: Vector2) -> Vector2i:
	return Vector2i(
		int(floor(p.x / float(cell_size.x))),
		int(floor(p.y / float(cell_size.y)))
	)

func to_world(c: Vector2i) -> Vector2:
	return Vector2(c.x * cell_size.x, c.y * cell_size.y)

func in_bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < grid_size.x and c.y < grid_size.y

func is_cell_walkable(c: Vector2i) -> bool:
	return in_bounds(c)

func _ready() -> void:
	rng.randomize()
	var player := $Player
	if player:
		player.moved.connect(_on_player_moved)
		_set_adjacent_highlight(player.cell)
	queue_redraw()

func _on_player_moved(new_cell: Vector2i) -> void:
	_set_adjacent_highlight(new_cell)

func _set_adjacent_highlight(center: Vector2i) -> void:
	highlighted.clear()
	var dirs := [Vector2i(0,-1), Vector2i(0,1), Vector2i(-1,0), Vector2i(1,0)]
	for d in dirs:
		var c = center + d
		if is_cell_walkable(c):
			highlighted[c] = _random_palette_color()
	queue_redraw()

func _random_palette_color() -> Color:
	var names := palette.keys()
	var idx := rng.randi_range(0, names.size() - 1)
	return palette[names[idx]]

func _draw() -> void:
	for y in range(grid_size.y):
		for x in range(grid_size.x):
			var top_left := Vector2(x * cell_size.x, y * cell_size.y)
			draw_rect(Rect2(top_left, cell_size), grid_color, false, 1.0)

	for c in highlighted.keys():
		var top_left := Vector2(c.x * cell_size.x, c.y * cell_size.y)
		var col: Color = highlighted[c]
		draw_rect(Rect2(top_left, cell_size), col, true)
