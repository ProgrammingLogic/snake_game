# Classes

What the important classes do and where problems usually come up. AI agents maintain this file. Entries are in alphabetical order.

Add a class only if several systems use it, it has caused a bug, or it's hard to understand from its own file. Skip anything the code or its `##` comments already make clear.

## Entry format

```markdown
### ClassName

- **File:** `src/path/to/class_name.gd`
- **Checked against:** first 8 characters of `git hash-object src/path/to/class_name.gd`
- **Does:** one or two sentences
- **Used by:** the classes or scenes that depend on it
- **Common problems:** what goes wrong, the confirmed cause, and the source (test, commit, or issue)
- **Watch out for:** anything surprising about using or changing it
```

Leave out lines that don't apply. Label unconfirmed causes **Theory**.

## Entries

### Snake

- **File:** `src/game/snake/snake.gd`
- **Checked against:** `cbf34005`
- **Does:** steers while `move_left` or `move_right` is held, adds up the distance travelled each frame, shifts every part one cell per 64 pixels, and slides the parts between cells
- **Used by:** `game.tscn`
- **Watch out for:** cells are 64 pixels apart but not on a fixed grid, because the snake can face any angle. Steering turns the head right away, but its path only bends at the next shift (`test_steering_during_a_slide_keeps_the_cell`).
- **Watch out for:** `shift()` and `grow()` work in cells. After `shift()`, a part's `position` doesn't change until `_process()` slides it, so read `grid_position` to find out which cell a part is in.
- **Watch out for:** parts grown between the same two shifts share one cell until the next shift (`test_parts_grown_together_separate_on_the_next_shift`)

### SnakeBody

- **File:** `src/game/snake/snake_body.gd`
- **Checked against:** `2676efe1`
- **Does:** stores one part's current and previous cell and direction, and slides the part between the two cells
- **Used by:** `Snake`, `SnakeBodyFactory`, and the scenes `snake_body.tscn`, `snake_head.tscn`, and `default_snake_body.tscn`
- **Watch out for:** `previous_position` is the previous cell, not the last drawn position
