# ABOUTME: Unit tests for Snake: its starting direction, turning, velocity, shifting, and growth.
# ABOUTME: Movement tests check the velocity Snake sets, not Godot's physics.
extends GdUnitTestSuite

const SNAKE_SCENE: PackedScene = preload("uid://dwiwrggoa3gp8")
const TEST_SPEED: int = 100
const POSITION_TOLERANCE: Vector2 = Vector2(0.01, 0.01)
const VELOCITY_TOLERANCE: Vector2 = Vector2(0.01, 0.01)

var _snake: Snake


func before_test() -> void:
	_snake = auto_free(SNAKE_SCENE.instantiate())
	add_child(_snake)


func test_starts_facing_right() -> void:
	assert_int(_snake.direction).is_equal(Snake.Directions.RIGHT)


# Each case starts at a right angle to the new direction, so it is a legal turn in Snake.
func test_move_action_press_sets_direction(
	action: String,
	start: Snake.Directions,
	expected: Snake.Directions,
	_test_parameters := [
		["move_up", Snake.Directions.RIGHT, Snake.Directions.UP],
		["move_down", Snake.Directions.RIGHT, Snake.Directions.DOWN],
		["move_left", Snake.Directions.UP, Snake.Directions.LEFT],
		["move_right", Snake.Directions.UP, Snake.Directions.RIGHT],
	],
) -> void:
	_snake.direction = start

	get_viewport().push_input(_create_action_event(action, true))

	assert_int(_snake.direction).is_equal(expected)


func test_move_action_release_keeps_direction() -> void:
	get_viewport().push_input(_create_action_event(&"move_up", false))

	assert_int(_snake.direction).is_equal(Snake.Directions.RIGHT)


func test_unrelated_action_keeps_direction() -> void:
	get_viewport().push_input(_create_action_event(&"ui_accept", true))

	assert_int(_snake.direction).is_equal(Snake.Directions.RIGHT)


# Expected values are written out so a mistake in Snake's angles can't hide here.
func test_velocity_follows_direction_and_speed(
	direction: Snake.Directions,
	expected: Vector2,
	_test_parameters := [
		[Snake.Directions.RIGHT, Vector2(100, 0)],
		[Snake.Directions.DOWN, Vector2(0, 100)],
		[Snake.Directions.LEFT, Vector2(-100, 0)],
		[Snake.Directions.UP, Vector2(0, -100)],
	],
) -> void:
	_snake.speed = TEST_SPEED
	_snake.direction = direction

	await _wait_for_physics_step()

	assert_vector(_snake.velocity).is_equal_approx(expected, VELOCITY_TOLERANCE)


func test_changing_speed_changes_velocity() -> void:
	_snake.speed = TEST_SPEED
	await _wait_for_physics_step()

	_snake.speed = TEST_SPEED * 2
	await _wait_for_physics_step()

	assert_float(_snake.velocity.length()).is_equal_approx(200.0, 0.01)


func test_shift_moves_head_one_body_part(
	shift_direction: Vector2,
	expected_offset: Vector2,
	_test_parameters := [
		[Vector2.RIGHT, Vector2(64, 0)],
		[Vector2.DOWN, Vector2(0, 64)],
		[Vector2.LEFT, Vector2(-64, 0)],
		[Vector2.UP, Vector2(0, -64)],
		[Vector2(5, 0), Vector2(64, 0)],
	],
) -> void:
	var start: Vector2 = _snake.head.position

	_snake.shift(shift_direction)

	assert_vector(_snake.head.position).is_equal_approx(start + expected_offset, POSITION_TOLERANCE)


# Turning between shifts catches parts that copy the head's movement instead of following it.
func test_shift_moves_each_part_to_where_the_part_ahead_was() -> void:
	_grow_after_shifting(2)
	var positions_before: Array[Vector2] = _get_part_positions()

	_snake.shift(Vector2.DOWN)

	var positions_after: Array[Vector2] = _get_part_positions()
	assert_array(positions_after.slice(1)).is_equal(positions_before.slice(0, -1))


func test_grow_adds_one_part_where_the_tail_was() -> void:
	_snake.shift(Vector2.RIGHT)
	var old_tail_position: Vector2 = _snake.tail.position
	var old_part_count: int = _snake.body_parts.size()
	_snake.shift(Vector2.DOWN)

	_snake.grow()

	assert_int(_snake.body_parts.size()).is_equal(old_part_count + 1)
	assert_object(_snake.tail).is_same(_snake.body_parts.back())
	assert_object(_snake.tail.get_parent()).is_same(_snake)
	assert_vector(_snake.tail.position).is_equal_approx(old_tail_position, POSITION_TOLERANCE)


func _grow_after_shifting(part_count: int) -> void:
	for _part_number: int in part_count:
		_snake.shift(Vector2.RIGHT)
		_snake.grow()


func _get_part_positions() -> Array[Vector2]:
	var positions: Array[Vector2] = []
	for body_part: SnakeBody in _snake.body_parts:
		positions.append(body_part.position)
	return positions


# The physics_frame signal comes before nodes are processed, so one full step takes two.
func _wait_for_physics_step() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame


func _create_action_event(action: StringName, pressed: bool) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	return event
