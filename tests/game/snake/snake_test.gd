# ABOUTME: Unit tests for Snake: start, steering, movement, path following, growth, and wrapping.
# ABOUTME: Each test lets the snake process single frames that cover a known distance or angle.
extends GdUnitTestSuite
## Unit tests for [Snake].
##
## Processing is off by default, so the snake only moves or turns when a test calls
## [method _travel] or [method _steer].

const SNAKE_SCENE: PackedScene = preload("uid://dwiwrggoa3gp8")
## Speeds are whole numbers, so each frame of travel is off by a tiny amount that adds up.
const POSITION_TOLERANCE: Vector2 = Vector2(0.1, 0.1)
const DIRECTION_TOLERANCE: Vector2 = Vector2(0.001, 0.001)
const ROTATION_TOLERANCE: float = 0.001
## The head starts in the center. The sides differ, so mixing up the axes changes the result.
const BOUNDS: Rect2 = Rect2(-200, -150, 400, 300)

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


## The head is drawn facing the way the snake will move.
func test_head_starts_facing_the_snakes_direction() -> void:
	assert_float(_snake.head.rotation).is_equal_approx(_snake.direction.angle(), ROTATION_TOLERANCE)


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


## The head moves the full distance travelled, in the direction it faces.
## Expected values are written out so a mistake in Snake's angles can't hide here.
## The last case is not a multiple of 90 degrees, because steering can reach any angle.
func test_travel_follows_direction(
	direction: Vector2,
	expected_offset: Vector2,
	_test_parameters := [
		[Vector2.RIGHT, Vector2(80, 0)],
		[Vector2.DOWN, Vector2(0, 80)],
		[Vector2.LEFT, Vector2(-80, 0)],
		[Vector2.UP, Vector2(0, -80)],
		[Vector2(0.6, 0.8), Vector2(48, 64)],
	],
) -> void:
	var start: Vector2 = _snake.head.position
	_snake.direction = direction

	await _travel(80.0)

	assert_vector(_snake.head.position).is_equal_approx(start + expected_offset, POSITION_TOLERANCE)


## The head moves on every frame, even when the distance is much shorter than a body part.
func test_head_moves_every_frame() -> void:
	var start: Vector2 = _snake.head.position

	await _travel(10.0)
	assert_vector(_snake.head.position).is_equal_approx(start + Vector2(10, 0), POSITION_TOLERANCE)

	await _travel(10.0)
	assert_vector(_snake.head.position).is_equal_approx(start + Vector2(20, 0), POSITION_TOLERANCE)


## Steering bends the path right away, not after the snake has covered a body part's length.
func test_head_moves_in_the_direction_it_was_just_steered() -> void:
	await _travel(10.0)
	var turning_point: Vector2 = _snake.head.position
	Input.action_press("move_left")
	await _steer(30.0)
	Input.action_release("move_left")

	await _travel(20.0)

	assert_vector(_snake.head.position).is_equal_approx(
		turning_point + Vector2(17.3205, -10),
		POSITION_TOLERANCE,
	)


## Parts stay one part's length apart along the path, so they go around a corner, not across it.
## The head ends 96 pixels past the corner, which leaves the last part 32 pixels before it.
func test_parts_follow_the_heads_path_around_a_corner() -> void:
	_snake.grow()
	await _travel(64.0)
	_snake.grow()
	await _travel(64.0)
	var corner: Vector2 = _snake.head.position

	_snake.direction = Vector2.DOWN
	await _travel(96.0)

	_assert_part(_snake.body_parts[0], corner + Vector2(0, 96), Vector2.DOWN)
	_assert_part(_snake.body_parts[1], corner + Vector2(0, 32), Vector2.DOWN)
	_assert_part(_snake.body_parts[2], corner + Vector2(-32, 0), Vector2.RIGHT)


## Growing adds one part to the end of the snake, and that part becomes the tail.
func test_grow_adds_one_tail_part() -> void:
	_snake.grow()

	assert_array(_snake.body_parts).has_size(2)
	assert_object(_snake.tail).is_same(_snake.body_parts.back())
	assert_object(_snake.tail.get_parent()).is_same(_snake)


## The snake can grow before it has moved, so there is already a path behind the head.
func test_grow_before_moving_adds_the_part_behind_the_head() -> void:
	var start: Vector2 = _snake.head.position

	_snake.grow()

	_assert_part(_snake.tail, start - Vector2(64, 0), Vector2.RIGHT)


## A part appears on the path one part's length behind the old tail, before the next frame.
## Short steps give the snake old path to trim, which must leave enough for the added part.
func test_grow_adds_the_part_on_the_path_behind_the_tail() -> void:
	_snake.grow()
	await _travel_in_steps(32.0, 6)
	var corner: Vector2 = _snake.head.position
	_snake.direction = Vector2.DOWN
	await _travel_in_steps(32.0, 3)

	_snake.grow()

	_assert_part(_snake.tail, corner + Vector2(-32, 0), Vector2.RIGHT)


## Crossing an edge moves the head to the opposite edge, plus the distance it went past the edge.
## The other axis keeps its value. The last case crosses two edges in one frame.
func test_head_wraps_to_the_opposite_edge_without_losing_distance(
	direction: Vector2,
	distance: float,
	expected: Vector2,
	_test_parameters := [
		[Vector2.RIGHT, 230.0, Vector2(-170, 0)],
		[Vector2.LEFT, 230.0, Vector2(170, 0)],
		[Vector2.DOWN, 180.0, Vector2(0, -120)],
		[Vector2.UP, 180.0, Vector2(0, 120)],
		[Vector2(0.6, 0.8), 200.0, Vector2(120, -140)],
		[Vector2(0.6, 0.8), 350.0, Vector2(-190, -20)],
	],
) -> void:
	_snake.bounds = BOUNDS
	_snake.direction = direction

	await _travel(distance)

	assert_vector(_snake.head.position).is_equal_approx(expected, POSITION_TOLERANCE)


## The bounds reach past the screen by half a part's diagonal, so a part is hidden at any angle
## before it wraps. They are relative to the snake's own position.
func test_set_bounds_adds_a_margin_that_hides_a_whole_part() -> void:
	_snake.position = Vector2(100, 50)

	_snake.set_bounds(Vector2(400, 300))

	assert_vector(_snake.bounds.position).is_equal_approx(
		Vector2(-145.2548, -95.2548),
		POSITION_TOLERANCE,
	)
	assert_vector(_snake.bounds.size).is_equal_approx(
		Vector2(490.5097, 390.5097),
		POSITION_TOLERANCE,
	)


## Each part wraps when it reaches the edge itself, not when the head does.
func test_parts_wrap_one_at_a_time() -> void:
	_snake.bounds = BOUNDS
	_snake.grow()

	await _travel(230.0)
	_assert_part(_snake.head, Vector2(-170, 0), Vector2.RIGHT)
	_assert_part(_snake.tail, Vector2(166, 0), Vector2.RIGHT)

	await _travel(64.0)
	_assert_part(_snake.head, Vector2(-106, 0), Vector2.RIGHT)
	_assert_part(_snake.tail, Vector2(-170, 0), Vector2.RIGHT)


## Wrapping doesn't change the path's length, so parts keep their spacing if the head then turns.
## The head ends 32 pixels past the corner, which leaves the tail 32 pixels before it.
func test_parts_follow_a_turn_made_after_wrapping() -> void:
	_snake.bounds = BOUNDS
	_snake.grow()
	await _travel(230.0)

	_snake.direction = Vector2.DOWN
	await _travel(32.0)

	_assert_part(_snake.head, Vector2(-170, 32), Vector2.DOWN)
	_assert_part(_snake.tail, Vector2(198, 0), Vector2.RIGHT)


## A part added while the snake crosses an edge appears on the side the path came from.
func test_grow_after_the_head_wraps_adds_the_part_before_the_edge() -> void:
	_snake.bounds = BOUNDS
	await _travel(230.0)

	_snake.grow()

	_assert_part(_snake.tail, Vector2(166, 0), Vector2.RIGHT)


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


## Travels [param step_distance] pixels per frame, for [param step_count] frames.
func _travel_in_steps(step_distance: float, step_count: int) -> void:
	for _step: int in step_count:
		await _travel(step_distance)


## Checks where [param body_part] is and which way it faces.
func _assert_part(
	body_part: SnakeBody,
	expected_position: Vector2,
	expected_direction: Vector2,
) -> void:
	assert_vector(body_part.position).is_equal_approx(expected_position, POSITION_TOLERANCE)
	assert_vector(Vector2.from_angle(body_part.rotation)).is_equal_approx(
		expected_direction,
		DIRECTION_TOLERANCE,
	)


## Returns an input event that presses or releases [param action].
func _create_action_event(action: StringName, pressed: bool) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	return event
