# ABOUTME: Unit tests for Snake: starting state, input, movement over time, shifting, and growth.
# ABOUTME: Tests check cells with grid_position, because position lags behind it during a slide.
extends GdUnitTestSuite
## Unit tests for [Snake].
##
## Processing is off by default, so the snake only moves when a test calls [method Snake.shift]
## or [method _travel].

const SNAKE_SCENE: PackedScene = preload("uid://dwiwrggoa3gp8")
const POSITION_TOLERANCE: Vector2 = Vector2(0.01, 0.01)

var _snake: Snake


func before_test() -> void:
	_snake = auto_free(SNAKE_SCENE.instantiate())
	add_child(_snake)
	_snake.set_process(false)


## The snake faces right before any input.
func test_starts_facing_right() -> void:
	assert_int(_snake.direction).is_equal(Snake.Directions.RIGHT)


## The head is the only part at first, so it is also the tail.
func test_starts_with_only_a_head() -> void:
	assert_array(_snake.body_parts).has_size(1)
	assert_object(_snake.body_parts.front()).is_same(_snake.head)
	assert_object(_snake.tail).is_same(_snake.head)


## Pressing a move action turns the snake that way.
## Each case starts at a right angle to the new direction, so it is a legal turn in Snake.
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


## Only the press turns the snake, not the release.
func test_move_action_release_keeps_direction() -> void:
	get_viewport().push_input(_create_action_event(&"move_up", false))

	assert_int(_snake.direction).is_equal(Snake.Directions.RIGHT)


## Actions the snake doesn't use leave its direction alone.
func test_unrelated_action_keeps_direction() -> void:
	get_viewport().push_input(_create_action_event(&"ui_accept", true))

	assert_int(_snake.direction).is_equal(Snake.Directions.RIGHT)


## Pressing the grow action adds one part, and releasing it adds none.
func test_grow_action_adds_a_part_only_when_pressed() -> void:
	get_viewport().push_input(_create_action_event(&"grow", true))
	get_viewport().push_input(_create_action_event(&"grow", false))

	assert_array(_snake.body_parts).has_size(2)


## The snake moves one cell in the direction it faces after travelling one cell's length.
## Expected values are written out so a mistake in Snake's angles can't hide here.
func test_travel_follows_direction(
	direction: Snake.Directions,
	expected_offset: Vector2,
	_test_parameters := [
		[Snake.Directions.RIGHT, Vector2(64, 0)],
		[Snake.Directions.DOWN, Vector2(0, 64)],
		[Snake.Directions.LEFT, Vector2(-64, 0)],
		[Snake.Directions.UP, Vector2(0, -64)],
	],
) -> void:
	var start: Vector2 = _snake.head.grid_position
	_snake.direction = direction

	await _travel(80.0)

	assert_vector(_snake.head.grid_position).is_equal_approx(
		start + expected_offset,
		POSITION_TOLERANCE,
	)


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
	_snake.speed = roundi(distance / get_process_delta_time())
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
