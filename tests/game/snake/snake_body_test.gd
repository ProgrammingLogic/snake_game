# ABOUTME: Unit tests for SnakeBody: placing a part, moving it between cells, and sliding it.
# ABOUTME: Uses a bare SnakeBody without its scene, because none of this logic needs child nodes.
extends GdUnitTestSuite
## Unit tests for [SnakeBody].

const START_CELL: Vector2 = Vector2(64, 128)
const NEXT_CELL: Vector2 = Vector2(128, 128)
const OTHER_CELL: Vector2 = Vector2(256, 0)

var _body_part: SnakeBody


func before_test() -> void:
	_body_part = auto_free(SnakeBody.new())
	_body_part.place_at(START_CELL, Vector2.UP)


## Placing a part puts it in the cell immediately, facing the given direction.
func test_place_at_sets_cell_position_and_direction() -> void:
	assert_vector(_body_part.grid_position).is_equal(START_CELL)
	assert_vector(_body_part.position).is_equal(START_CELL)
	assert_vector(_body_part.direction).is_equal(Vector2.UP)


## Placing a part forgets its earlier move, so it has nowhere to slide from.
func test_place_at_resets_previous_cell_and_direction() -> void:
	_body_part.move_to(NEXT_CELL, Vector2.RIGHT)

	_body_part.place_at(OTHER_CELL, Vector2.DOWN)

	assert_vector(_body_part.previous_position).is_equal(OTHER_CELL)
	assert_vector(_body_part.previous_direction).is_equal(Vector2.DOWN)


## Moving a part updates its cell and direction, and remembers the ones it left.
func test_move_to_remembers_previous_cell_and_direction() -> void:
	_body_part.move_to(NEXT_CELL, Vector2.RIGHT)

	assert_vector(_body_part.grid_position).is_equal(NEXT_CELL)
	assert_vector(_body_part.direction).is_equal(Vector2.RIGHT)
	assert_vector(_body_part.previous_position).is_equal(START_CELL)
	assert_vector(_body_part.previous_direction).is_equal(Vector2.UP)


## A part moved in the middle of a slide remembers its cell, not the point it had slid to.
func test_move_to_during_a_slide_remembers_the_cell() -> void:
	_body_part.move_to(NEXT_CELL, Vector2.RIGHT)
	_body_part.slide(0.5)

	_body_part.move_to(NEXT_CELL + Vector2(64, 0), Vector2.RIGHT)

	assert_vector(_body_part.previous_position).is_equal(NEXT_CELL)


## Sliding places a part between the cell it left and the cell it is entering.
func test_slide_moves_between_previous_and_current_cell(
	progress: float,
	expected: Vector2,
	_test_parameters := [
		[0.0, Vector2(64, 128)],
		[0.25, Vector2(80, 128)],
		[1.0, Vector2(128, 128)],
	],
) -> void:
	_body_part.move_to(NEXT_CELL, Vector2.RIGHT)

	_body_part.slide(progress)

	assert_vector(_body_part.position).is_equal(expected)
