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
- **Checked against:** `10441050`
- **Does:** steers while `move_left` or `move_right` is held, moves the head the way it faces every frame, records the head's path in a `Curve2D`, places the other parts along that path, 64 pixels apart, and wraps each part around `bounds`
- **Used by:** `Game`, which calls `set_bounds()` at the start and when the viewport changes size
- **Watch out for:** the path keeps only one spare part's length behind the tail. Parts grown faster than the snake covers 64 pixels share the end of the path until it moves on, because `Curve2D` clamps offsets below 0.
- **Watch out for:** `_trim_path()` must always keep more than 0 pixels. The loop only ends because at least one part's length is kept, which also leaves at least two points on the path.
- **Watch out for:** `bounds` is in the snake's local coordinates and is larger than the screen by `WRAP_MARGIN` on every side. `set_bounds()` reads the snake's position once, so call it again if the `Snake` node moves. If `bounds` is empty, nothing wraps.
- **Watch out for:** when the head wraps, `_shift_path()` moves the whole path with it. Points on the path can be outside `bounds`, so pass any position read from it through `_wrap_position()`.
- **Watch out for:** no test fails if the path is never trimmed. It would only show as a path that keeps growing.
