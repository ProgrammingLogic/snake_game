class_name Snake
extends Node2D
## The player's snake. Moves constantly and turns while move_left or move_right is held.

const BODY_PART_SIZE := 64 ## size of each body part in pixels

var direction: Vector2 = Vector2.RIGHT ## the direction the next shift will move the head
var body_parts: Array[SnakeBody] = [] ## the snake's parts, from head to tail
var tail: SnakeBody ## the last body part in the snake
var _unshifted_distance: float = 0.0 # distance saved up toward the next shift

@onready var head: SnakeBody = %SnakeHead ## the first body part of the snake

@export var base_speed := 320 ## base move speed in pixels/second
@export var base_turn_speed := 200 ## base turn speed in degrees/second


## starts the snake as a single head, facing right
func _ready() -> void:
	body_parts = [head]
	tail = head
	head.place_at(head.position, direction)


## steers the snake, then shifts it once per body part of distance covered
## slides parts by what's left over
func _process(delta: float) -> void:
	_steer(delta)
	_unshifted_distance += base_speed * delta
	while _unshifted_distance >= BODY_PART_SIZE:
		_unshifted_distance -= BODY_PART_SIZE
		shift(direction)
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


## adds a part with the grow action
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("grow"):
		grow()


## turns the snake while move_left or move_right is held
func _steer(delta: float) -> void:
	var turn: float = Input.get_axis("move_left", "move_right")
	direction = direction.rotated(deg_to_rad(base_turn_speed) * turn * delta)
	head.rotation = direction.angle()
