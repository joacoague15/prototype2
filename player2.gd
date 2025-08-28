# Player2.gd
extends Node2D
class_name Player2

signal moved(cell: Vector2i)

const MOVE_TIME := 0.12
var moving := false
var cell: Vector2i

var game: Game = null
var goal_cell: Vector2i = Vector2i.ZERO

func _ready() -> void:
	# Encontrar el nodo Game en la jerarquía (evita agarrar Window)
	game = get_parent() as Game if get_parent() is Game else get_parent().get_parent_of_type(Game)
	if game == null:
		push_error("Player2: no se encontró un nodo Game en la jerarquía.")
		return

	# Inicializar celda y posición
	cell = game.to_cell(global_position)
	global_position = game.to_world(cell)

	# Objetivo: esquina inferior-derecha
	goal_cell = Vector2i(game.grid_size.x - 1, game.grid_size.y - 1)

	# Revelar desde el inicio
	moved.emit(cell)

func _unhandled_input(event: InputEvent) -> void:
	if moving or game == null:
		return

	# Flechas/WASD mapeados a ui_* mueven ortogonalmente 1 celda
	if event.is_action_pressed("ui_up"):
		try_move(Vector2i(0, -1))
	elif event.is_action_pressed("ui_down"):
		try_move(Vector2i(0, 1))
	elif event.is_action_pressed("ui_left"):
		try_move(Vector2i(-1, 0))
	elif event.is_action_pressed("ui_right"):
		try_move(Vector2i(1, 0))

	# Click ortogonal a 1 celda
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var clicked_cell: Vector2i = game.to_cell(get_global_mouse_position())
		var delta := clicked_cell - cell
		if abs(delta.x) + abs(delta.y) == 1:
			try_move(delta)

func _manhattan(a: Vector2i, b: Vector2i) -> int:
	return abs(a.x - b.x) + abs(a.y - b.y)

func try_move(dir: Vector2i) -> void:
	if dir == Vector2i.ZERO:
		return

	var next := cell + dir
	if not game.is_cell_walkable(next):
		return

	# Regla: solo moverse si nos ACERCA al objetivo (distancia Manhattan estrictamente menor)
	var dist_now := _manhattan(cell, goal_cell)
	var dist_next := _manhattan(next, goal_cell)
	if dist_next >= dist_now:
		return

	# (Opcional) Si ya estamos en la meta, no moverse
	if cell == goal_cell:
		return

	moving = true
	cell = next
	var tween := create_tween()
	tween.tween_property(self, "global_position", game.to_world(cell), MOVE_TIME)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tween.finished
	moving = false
	moved.emit(cell)
