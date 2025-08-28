extends Node2D

signal moved(cell: Vector2i)

const MOVE_TIME := 0.12
var moving := false
var cell: Vector2i

@onready var game := get_parent()

func _ready() -> void:
	cell = game.to_cell(global_position)
	global_position = game.to_world(cell)
	moved.emit(cell) # <- revelamos adyacentes al empezar

func _unhandled_input(event: InputEvent) -> void:
	if moving:
		return

	if event.is_action_pressed("ui_up"):
		try_move(Vector2i(0, -1))
	elif event.is_action_pressed("ui_down"):
		try_move(Vector2i(0, 1))
	elif event.is_action_pressed("ui_left"):
		try_move(Vector2i(-1, 0))
	elif event.is_action_pressed("ui_right"):
		try_move(Vector2i(1, 0))
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var clicked_cell: Vector2i = game.to_cell(get_global_mouse_position())
		var delta := clicked_cell - cell
		if abs(delta.x) + abs(delta.y) == 1:
			try_move(delta)

func try_move(dir: Vector2i) -> void:
	var next := cell + dir
	if game.is_cell_walkable(next):
		moving = true
		cell = next
		var tween := create_tween()
		tween.tween_property(self, "global_position", game.to_world(cell), MOVE_TIME)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await tween.finished
		moving = false
		moved.emit(cell)
