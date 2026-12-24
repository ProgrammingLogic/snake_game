# Code map

Where things live and how the main systems connect. AI agents maintain this file and read it at the start of every session (Claude Code loads it automatically), so keep it under 100 lines.

## Systems

One row per system. Details about a single class go in `classes.md`.

| System | Path | What it does | Main classes | Talks to |
|---|---|---|---|---|
| Snake | `src/game/snake/` | Moves the snake every frame, steers it left and right, places its parts along the path the head took, and grows it | `Snake`, `SnakeBody`, `SnakeBodyFactory` | Nothing else yet. `game.tscn` contains it. |

## How systems connect

Autoloads, important signals, and the order things start up. Add a line only when it isn't obvious from one file.
