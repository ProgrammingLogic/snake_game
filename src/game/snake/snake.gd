class_name Snake
extends Node2D
## The player's snake. Moves constantly and turns while move_left or move_right is held.

const BODY_PART_SIZE := 64 ## size of each body part in pixels
const WRAP_MARGIN: float = BODY_PART_SIZE * sqrt(2.0) / 2.0 ## hides a part at any angle

var direction: Vector2 = Vector2.RIGHT ## the direction the head faces and moves in
var body_parts: Array[SnakeBody] = [] ## the snake's parts, from head to tail
var tail: SnakeBody ## the last body part in the snake
var bounds: Rect2 = Rect2() ## the bounds of where the snake can go

var _path := Curve2D.new() ## where the head has been, from oldest to newest point

@onready var head: SnakeBody = %SnakeHead ## the first body part of the snake

@export var base_speed := 320 ## base move speed in pixels/second
@export var base_turn_speed := 200 ## base turn speed in degrees/second


## adds one part to the path, one part's length behind the tail
func grow() -> void:
	var new_body_part: SnakeBody = SnakeBodyFactory.create()
	body_parts.append(new_body_part)
	add_child(new_body_part)
	tail = new_body_part
	_place_body_parts()


## sets the bounds the snake wraps around in, from the size of the screen
## adds a margin, so each part is fully hidden before it wraps
func set_bounds(bound_size: Vector2) -> void:
	bounds = Rect2(-position, bound_size)
	bounds = bounds.grow(WRAP_MARGIN)


## starts the snake as a single head, facing right
## gives the path one part's length behind the head, so the snake can grow before it moves
func _ready() -> void:
	body_parts = [head]
	tail = head
	head.rotation = direction.angle()
	_path.add_point(head.position - direction * BODY_PART_SIZE)
	_path.add_point(head.position)


## steers the snake, moves the head, then places the other parts along its path
func _process(delta: float) -> void:
	_steer(delta)
	_move_head(base_speed * delta)
	_trim_path()
	_place_body_parts()


## moves the head the way it faces, adds its position to the path, and wraps both at the bounds
func _move_head(distance: float) -> void:
	var unwrapped_position: Vector2 = head.position + direction * distance
	_path.add_point(unwrapped_position)
	head.position = _wrap_position(unwrapped_position)
	if not head.position.is_equal_approx(unwrapped_position):
		_shift_path(head.position - unwrapped_position)


## places each part behind the head, one part's length apart along the path
func _place_body_parts() -> void:
	var path_length: float = _path.get_baked_length()
	for index: int in range(1, body_parts.size()):
		var distance_behind_head: float = index * BODY_PART_SIZE
		var part_transform: Transform2D = _path.sample_baked_with_rotation(
			path_length - distance_behind_head,
		)
		part_transform.origin = _wrap_position(part_transform.origin)
		body_parts[index].transform = part_transform


## returns the position moved to the opposite edge if it is outside the wrap area
func _wrap_position(unwrapped_position: Vector2) -> Vector2:
	if not bounds.has_area():
		return unwrapped_position
	var distance_from_corner: Vector2 = unwrapped_position - bounds.position
	return bounds.position + distance_from_corner.posmodv(bounds.size)


## moves every point on the path by the same amount, so its shape doesn't change
func _shift_path(offset: Vector2) -> void:
	for index: int in _path.point_count:
		_path.set_point_position(index, _path.get_point_position(index) + offset)


## removes old points, but keeps one spare part's length behind the tail for growing
func _trim_path() -> void:
	var length_to_keep: float = body_parts.size() * BODY_PART_SIZE
	while _path.get_baked_length() - _get_oldest_segment_length() >= length_to_keep:
		_path.remove_point(0)


## returns the distance between the two oldest points on the path
func _get_oldest_segment_length() -> float:
	return _path.get_point_position(0).distance_to(_path.get_point_position(1))


## adds a part with the grow action
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("grow"):
		grow()


## turns the snake while move_left or move_right is held
func _steer(delta: float) -> void:
	var turn: float = Input.get_axis("move_left", "move_right")
	direction = direction.rotated(deg_to_rad(base_turn_speed) * turn * delta)
	head.rotation = direction.angle()
