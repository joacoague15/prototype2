extends Node2D
class_name Game

@export var grid_size: Vector2i = Vector2i(10, 10)
@export var cell_size: Vector2i = Vector2i(64, 64)

@export var grid_color := Color(1, 1, 1, 0.06)

# Paleta fija
@export var palette := {
	"azul": Color(0.20, 0.60, 1.00, 0.25),
	"amarillo": Color(1.00, 0.90, 0.10, 0.25),
	"rojo": Color(1.00, 0.25, 0.25, 0.25),
	"verde": Color(0.20, 0.95, 0.45, 0.25),
}

var rng := RandomNumberGenerator.new()

# Persistencia de revelado: { Vector2i: Color }
var highlighted: Dictionary = {}

# --- Vela ---
var candle_value: int = 10

# --- Puerta ---
var door_cell: Vector2i

func _radius_for_candle(v: int) -> int:
	if v >= 6:
		return 2
	if v >= 3:
		return 1
	return 0

# ---------------- utilidades de grilla ----------------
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
	
# ---------------- ciclo de vida ----------------
func _ready() -> void:
	rng.randomize()
	door_cell = Vector2i(9, grid_size.y - 1)

	var player := $Player
	if player:
		player.moved.connect(_on_player_moved)

		# Revelado inicial según valor de vela
		var r := _radius_for_candle(candle_value)
		_reveal_radius(player.cell, r)
		
		if not highlighted.has(door_cell):
			highlighted[door_cell] = Color(1, 1, 1, 0.6)

	queue_redraw()

func _on_player_moved(new_cell: Vector2i) -> void:
	candle_value = max(candle_value - 1, 0)

	# Revelar con el radio correspondiente al valor actual
	var r := _radius_for_candle(candle_value)
	_reveal_radius(new_cell, r)
	
	if new_cell == door_cell:
		_on_player_reached_door()
	
func _on_player_reached_door() -> void:
	print("Llegaste a la puerta! Fin del nivel.") 

# ---------------- revelado persistente ----------------
func reveal_once(c: Vector2i) -> void:
	if is_cell_walkable(c) and not highlighted.has(c):
		highlighted[c] = _random_palette_color()

func _reveal_radius(center: Vector2i, radius: int) -> void:
	var q: Array = []                 # cola
	var visited := {}                 # Dictionary
	q.push_back({"c": center, "d": 0})
	visited[center] = true

	while q.size() > 0:
		var item = q.pop_front()
		var c: Vector2i = item["c"]
		var d: int = item["d"]

		reveal_once(c)

		if d >= radius:
			continue

		var dirs: Array[Vector2i] = [Vector2i(0,-1), Vector2i(0,1), Vector2i(-1,0), Vector2i(1,0)]
		for dir in dirs:
			var n: Vector2i = c + dir
			if is_cell_walkable(n) and not visited.has(n):
				visited[n] = true
				q.push_back({"c": n, "d": d + 1})

	queue_redraw()

func _random_palette_color() -> Color:
	var names := palette.keys()
	var idx := rng.randi_range(0, names.size() - 1)
	return palette[names[idx]]

# ---------------- dibujo ----------------
func _draw() -> void:
	# 1) Grilla
	for y in range(grid_size.y):
		for x in range(grid_size.x):
			var top_left := Vector2(x * cell_size.x, y * cell_size.y)
			draw_rect(Rect2(top_left, cell_size), grid_color, false, 1.0)

	# 2) Revelado persistente
	for c in highlighted.keys():
		var top_left := Vector2(c.x * cell_size.x, c.y * cell_size.y)
		var col: Color = highlighted[c]
		draw_rect(Rect2(top_left, cell_size), col, true)

	# 3) (Opcional) HUD simple de la vela
	var f = get_viewport().get_theme_default_font()
	if f:
		draw_string(f, Vector2(800, 18), "Vela: %d" % candle_value)
