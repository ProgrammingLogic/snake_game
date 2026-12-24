class_name SnakeBody
extends Node2D
## One segment of the snake.

var previous_position: Vector2 ## where this part was before its last move
var previous_direction: Vector2 ## the direction this part was facing before it's last move
var direction: Vector2 ## the direction this part is facing
var grid_position: Vector2 ## the cell this part is in, or sliding into


## puts this part in a cell without sliding
func place_at(new_position: Vector2, new_direction: Vector2) -> void:
	grid_position = new_position
	direction = new_direction
	previous_position = new_position
	previous_direction = new_direction
	position = new_position
	update_rotation()


## moves this part to a new cell and remembers where it was
func move_to(new_position: Vector2, new_direction: Vector2) -> void:
	previous_position = grid_position
	previous_direction = direction
	grid_position = new_position
	direction = new_direction
	update_rotation()


## draws this part between its last cell (0.0) and its current one (1.0)
func slide(progress: float) -> void:
	position = previous_position.lerp(grid_position, progress)


## turns this part to face its direction
func update_rotation() -> void:
	rotation = direction.angle()
