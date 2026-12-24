class_name Snake
extends Node2D
## The player's snake. Moves constantly and turns with the move_* input actions.

## directions the snake can be going
enum Directions {
	LEFT,
	UP,
	RIGHT,
	DOWN,
}

const BODY_PART_SIZE := 64 ## size of each body part in pixels

var body_parts: Array[SnakeBody] = [] ## the snake's parts, from head to tail
var tail: SnakeBody ## the last body part in the snake
var _unshifted_distance: float = 0.0 # distance saved up toward the next shift

@onready var head: SnakeBody = %SnakeHead ## the first body part of the snake

@export var speed := 512 ## speed in pixels/second

## directions mapped to how many degrees to turn the snake body
var _direction_mappings: Dictionary[Directions, int] = {
	Directions.RIGHT: 0,
	Directions.DOWN: 90,
	Directions.LEFT: 180,
	Directions.UP: 270,
}
var direction: Directions ## the direction the snake is facing


## starts the snake as a single head, facing right
func _ready() -> void:
	body_parts = [head]
	tail = head
	head.place_at(head.position, Vector2.RIGHT)
	_change_direction(Directions.RIGHT)


## shifts the snake once per body part of distance covered, then slides parts by what's left over
func _process(delta: float) -> void:
	_unshifted_distance += speed * delta
	while _unshifted_distance >= BODY_PART_SIZE:
		_unshifted_distance -= BODY_PART_SIZE
		shift(Vector2.from_angle(deg_to_rad(_direction_mappings[direction])))
	for body_part: SnakeBody in body_parts:
		body_part.slide(_unshifted_distance / BODY_PART_SIZE)


## moves the head one body part, then moves each part to where the part ahead was
## changes grid_position right away, but position only catches up as parts slide
func shift(shift_direction: Vector2) -> void:
	head.move_to(
		head.grid_position + shift_direction.normalized() * BODY_PART_SIZE,
		shift_direction,
	)

	for index: int in range(1, body_parts.size()):
		body_parts[index].move_to(
			body_parts[index - 1].previous_position,
			body_parts[index - 1].previous_direction,
		)


## adds one part where the tail was before the last shift
func grow() -> void:
	var new_body_part: SnakeBody = SnakeBodyFactory.create()
	body_parts.append(new_body_part)
	add_child(new_body_part)
	new_body_part.place_at(tail.previous_position, tail.previous_direction)
	tail = new_body_part


## turns with the move_* actions and adds a part with the grow action
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_up"):
		_change_direction(Directions.UP)
	elif event.is_action_pressed("move_right"):
		_change_direction(Directions.RIGHT)
	elif event.is_action_pressed("move_down"):
		_change_direction(Directions.DOWN)
	elif event.is_action_pressed("move_left"):
		_change_direction(Directions.LEFT)
	elif event.is_action_pressed("grow"):
		grow()


## change the snake's direction
func _change_direction(new_direction: Directions):
	assert(new_direction in _direction_mappings.keys())
	direction = new_direction
	head.rotation_degrees = _direction_mappings[new_direction]
