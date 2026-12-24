class_name Game
extends Node2D
## The gameplay scene. Contains the snake.

@onready var snake: Snake = %Snake


## keeps the snake's wrap area matched to the screen
func _ready() -> void:
	get_viewport().size_changed.connect(_update_wrap_area)
	_update_wrap_area()


## sets the wrap area to the screen plus a hidden margin, in the snake's local coordinates
func _update_wrap_area() -> void:
	var screen_size := get_viewport_rect().size
	snake.set_bounds(screen_size)
