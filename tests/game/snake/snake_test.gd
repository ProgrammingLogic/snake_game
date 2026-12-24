# ABOUTME: Unit tests for Snake: start, steering, movement over time, shifting, and growth.
# ABOUTME: Tests check cells with grid_position, because position lags behind it during a slide.
extends GdUnitTestSuite
## Unit tests for [Snake].
##
## Processing is off by default, so the snake only moves or turns when a test calls
## [method Snake.shift], [method _travel], or [method _steer].

const SNAKE_SCENE: PackedScene = preload("uid://dwiwrggoa3gp8")
const POSITION_TOLERANCE: Vector2 = Vector2(0.01, 0.01)
const DIRECTION_TOLERANCE: Vector2 = Vector2(0.001, 0.001)

var _snake: Snake


func before_test() -> void:
	_snake = auto_free(SNAKE_SCENE.instantiate())
	add_child(_snake)
	_snake.set_process(false)


## Held actions are global state, so they would leak into the next test.
func after_test() -> void:
	for action: String in ["move_left", "move_right"]:
		Input.action_release(action)


## The snake faces right before any input.
func test_starts_facing_right() -> void:
	assert_vector(_snake.direction).is_equal(Vector2.RIGHT)


## The head faces the same way as the snake, because parts grown behind it copy its direction.
func test_head_starts_facing_the_snakes_direction() -> void:
	assert_vector(_snake.head.direction).is_equal(_snake.direction)


## The head is the only part at first, so it is also the tail.
func test_starts_with_only_a_head() -> void:
	assert_array(_snake.body_parts).has_size(1)
	assert_object(_snake.body_parts.front()).is_same(_snake.head)
	assert_object(_snake.tail).is_same(_snake.head)


## Holding left turns the snake counterclockwise, and holding right turns it clockwise.
## Expected values are 30 degrees from facing right, where y points down.
func test_holding_a_steering_action_turns_the_snake(
	action: String,
	expected: Vector2,
	_test_parameters := [
		["move_left", Vector2(0.866025, -0.5)],
		["move_right", Vector2(0.866025, 0.5)],
	],
) -> void:
	Input.action_press(action)

	await _steer(30.0)

	assert_vector(_snake.direction).is_equal_approx(expected, DIRECTION_TOLERANCE)


## The turn is relative to where the snake faces, so it adds up for as long as the action is held.
func test_turn_adds_up_while_the_action_is_held() -> void:
	Input.action_press("move_left")

	await _steer(30.0)
	await _steer(30.0)

	assert_vector(_snake.direction).is_equal_approx(Vector2(0.5, -0.866025), DIRECTION_TOLERANCE)


## Releasing the action stops the turn and keeps the direction reached so far.
func test_releasing_the_action_stops_the_turn() -> void:
	Input.action_press("move_left")
	await _steer(30.0)

	Input.action_release("move_left")
	await _steer(30.0)

	assert_vector(_snake.direction).is_equal_approx(Vector2(0.866025, -0.5), DIRECTION_TOLERANCE)


## Holding both steering actions cancels them out.
func test_holding_both_steering_actions_keeps_direction() -> void:
	Input.action_press("move_left")
	Input.action_press("move_right")

	await _steer(30.0)

	assert_vector(_snake.direction).is_equal_approx(Vector2.RIGHT, DIRECTION_TOLERANCE)


## Pressing the grow action adds one part, and releasing it adds none.
func test_grow_action_adds_a_part_only_when_pressed() -> void:
	get_viewport().push_input(_create_action_event(&"grow", true))
	get_viewport().push_input(_create_action_event(&"grow", false))

	assert_array(_snake.body_parts).has_size(2)


## The snake moves one cell in the direction it faces after travelling one cell's length.
## Expected values are written out so a mistake in Snake's angles can't hide here.
## The last case is not a multiple of 90 degrees, because steering can reach any angle.
func test_travel_follows_direction(
	direction: Vector2,
	expected_offset: Vector2,
	_test_parameters := [
		[Vector2.RIGHT, Vector2(64, 0)],
		[Vector2.DOWN, Vector2(0, 64)],
		[Vector2.LEFT, Vector2(-64, 0)],
		[Vector2.UP, Vector2(0, -64)],
		[Vector2(0.6, 0.8), Vector2(38.4, 51.2)],
	],
) -> void:
	var start: Vector2 = _snake.head.grid_position
	_snake.direction = direction

	await _travel(80.0)

	assert_vector(_snake.head.grid_position).is_equal_approx(
		start + expected_offset,
		POSITION_TOLERANCE,
	)


## The next shift goes in the direction the snake was steered to.
func test_steering_sets_the_direction_of_the_next_shift() -> void:
	var start: Vector2 = _snake.head.grid_position
	Input.action_press("move_left")
	await _steer(30.0)
	Input.action_release("move_left")

	await _travel(80.0)

	assert_vector(_snake.head.grid_position).is_equal_approx(
		start + Vector2(55.4256, -32),
		POSITION_TOLERANCE,
	)


## Steering in the middle of a slide doesn't change the cell the head is sliding into.
func test_steering_during_a_slide_keeps_the_cell() -> void:
	var start: Vector2 = _snake.head.grid_position
	await _travel(80.0)
	Input.action_press("move_left")

	await _steer(30.0)

	assert_vector(_snake.head.grid_position).is_equal(start + Vector2(64, 0))
	assert_vector(_snake.head.position).is_equal_approx(start + Vector2(16, 0), POSITION_TOLERANCE)


## The snake stays in its cell until it has travelled a whole cell's length.
func test_travel_less_than_one_cell_does_not_shift() -> void:
	var start: Vector2 = _snake.head.grid_position

	await _travel(48.0)

	assert_vector(_snake.head.grid_position).is_equal(start)


## Distance left over from one frame counts toward the next shift, and sets how far parts slide.
func test_travel_keeps_leftover_distance() -> void:
	var start: Vector2 = _snake.head.grid_position

	await _travel(48.0)
	await _travel(48.0)

	assert_vector(_snake.head.grid_position).is_equal(start + Vector2(64, 0))
	assert_vector(_snake.head.position).is_equal_approx(start + Vector2(32, 0), POSITION_TOLERANCE)


## A single long frame shifts the snake once for every cell it covers.
func test_travel_shifts_several_times_in_one_long_frame() -> void:
	var start: Vector2 = _snake.head.grid_position

	await _travel(160.0)

	assert_vector(_snake.head.grid_position).is_equal(start + Vector2(128, 0))
	assert_vector(_snake.head.position).is_equal_approx(start + Vector2(96, 0), POSITION_TOLERANCE)


## A shift moves the head exactly one cell, whatever the length of the direction vector.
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
	var start: Vector2 = _snake.head.grid_position

	_snake.shift(shift_direction)

	assert_vector(_snake.head.grid_position).is_equal_approx(
		start + expected_offset,
		POSITION_TOLERANCE,
	)


## Every part behind the head takes the cell and direction of the part ahead of it.
## Turning between shifts catches parts that copy the head's movement instead of following it.
func test_shift_moves_each_part_to_where_the_part_ahead_was() -> void:
	_grow_after_shifting(2)
	_snake.shift(Vector2.DOWN)
	var cells_before: Array[Vector2] = _get_part_cells()
	var directions_before: Array[Vector2] = _get_part_directions()

	_snake.shift(Vector2.LEFT)

	assert_array(_get_part_cells().slice(1)).is_equal(cells_before.slice(0, -1))
	assert_array(_get_part_directions().slice(1)).is_equal(directions_before.slice(0, -1))


## Growing adds one tail part, in the cell and direction the old tail had before the last shift.
func test_grow_adds_one_part_where_the_tail_was() -> void:
	_snake.shift(Vector2.RIGHT)
	var old_tail_cell: Vector2 = _snake.tail.grid_position
	var old_part_count: int = _snake.body_parts.size()
	_snake.shift(Vector2.DOWN)

	_snake.grow()

	assert_array(_snake.body_parts).has_size(old_part_count + 1)
	assert_object(_snake.tail).is_same(_snake.body_parts.back())
	assert_object(_snake.tail.get_parent()).is_same(_snake)
	assert_vector(_snake.tail.grid_position).is_equal(old_tail_cell)
	assert_vector(_snake.tail.position).is_equal(old_tail_cell)
	assert_vector(_snake.tail.direction).is_equal(Vector2.RIGHT)


## Parts added between the same two shifts start in one cell, then separate on the next shift.
func test_parts_grown_together_separate_on_the_next_shift() -> void:
	_snake.shift(Vector2.RIGHT)
	var start: Vector2 = _snake.head.grid_position
	_snake.grow()
	_snake.grow()

	_snake.shift(Vector2.RIGHT)

	var expected_cells: Array[Vector2] = [start + Vector2(64, 0), start, start - Vector2(64, 0)]
	assert_array(_get_part_cells()).is_equal(expected_cells)


## Lets the snake process exactly one frame, at the speed that covers [param distance] pixels.
## The process_frame signal comes before nodes are processed, so the delta read here is the one
## the snake is about to receive.
func _travel(distance: float) -> void:
	await get_tree().process_frame
	_snake.base_speed = roundi(distance / get_process_delta_time())
	await _process_one_frame()


## Lets the snake process exactly one frame without moving, at the turn speed that covers
## [param degrees]. The snake only turns if a steering action is held.
func _steer(degrees: float) -> void:
	await get_tree().process_frame
	_snake.base_speed = 0
	_snake.base_turn_speed = roundi(degrees / get_process_delta_time())
	await _process_one_frame()


## Turns processing on for the frame that is about to be processed, then off again.
func _process_one_frame() -> void:
	_snake.set_process(true)
	await get_tree().process_frame
	_snake.set_process(false)


## Shifts right and grows, [param part_count] times.
func _grow_after_shifting(part_count: int) -> void:
	for _part_number: int in part_count:
		_snake.shift(Vector2.RIGHT)
		_snake.grow()


## Returns each part's cell, from head to tail.
func _get_part_cells() -> Array[Vector2]:
	var cells: Array[Vector2] = []
	for body_part: SnakeBody in _snake.body_parts:
		cells.append(body_part.grid_position)
	return cells


## Returns each part's direction, from head to tail.
func _get_part_directions() -> Array[Vector2]:
	var directions: Array[Vector2] = []
	for body_part: SnakeBody in _snake.body_parts:
		directions.append(body_part.direction)
	return directions


## Returns an input event that presses or releases [param action].
func _create_action_event(action: StringName, pressed: bool) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	return event
