class_name Snake
extends CharacterBody2D
## The player's snake. Moves constantly and turns with the move_* input actions.

@export var speed := 256 ## speed in pixels/second
@onready var _snake_head: Node2D = %SnakeHead # The snake's head
## directions the snake can be going
enum Directions {
	LEFT,
	UP,
	RIGHT,
	DOWN,
}
## directions mapped to how many degrees to turn the snake body
var _direction_mappings: Dictionary[Directions, int] = {
	Directions.RIGHT: 0,
	Directions.DOWN: 90,
	Directions.LEFT: 180,
	Directions.UP: 270,
}
var direction: Directions ## the direction the snake is facing


func _ready() -> void:
	_change_direction(Directions.RIGHT)


func _physics_process(_delta: float) -> void:
	var angle: float = deg_to_rad(_direction_mappings[direction])
	velocity = Vector2.from_angle(angle) * speed
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_up"):
		_change_direction(Directions.UP)
	elif event.is_action_pressed("move_right"):
		_change_direction(Directions.RIGHT)
	elif event.is_action_pressed("move_down"):
		_change_direction(Directions.DOWN)
	elif event.is_action_pressed("move_left"):
		_change_direction(Directions.LEFT)


## change the snake's direction
func _change_direction(new_direction: Directions):
	assert(new_direction in _direction_mappings.keys())
	direction = new_direction
	_snake_head.rotation_degrees = _direction_mappings[new_direction]
