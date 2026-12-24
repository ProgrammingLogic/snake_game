# Style guide

The Godot and GDScript standards for this project. They apply to everyone, human or AI.

Follow the [official GDScript style guide](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html). The formatter and linter don't catch everything in it, so check these by eye when writing and reviewing code.

The formatter decides layout: whatever it changes, its output is correct. For things it doesn't touch, such as names and code structure, match the surrounding code when it differs from this guide.

Where this file is stricter than the official guide, it says so.

## Naming

| Item | Convention | Example |
|---|---|---|
| Files and folders | `snake_case` | `health_component.gd` |
| Classes, nodes, and scripts loaded into a constant | `PascalCase` | `HealthComponent` |
| Functions and variables | `snake_case` | `take_damage` |
| Private functions and variables | `_snake_case` | `_current_health` |
| Signals | `snake_case`, past tense | `health_changed` |
| Constants and enum members | `CONSTANT_CASE` | `MAX_HEALTH` |
| Enums | `PascalCase`, singular | `DamageType` |

## Script order

1. `@tool`, `@icon`, `@static_unload`
2. `class_name` (with `@abstract` before it if needed), then `extends`
3. `##` class doc comment
4. Signals, enums, constants
5. Static variables, `@export` variables, regular variables, `@onready` variables
6. `_static_init()`, then other static methods
7. Built-in virtual methods: `_init()`, `_enter_tree()`, `_ready()`, `_process()`, `_physics_process()`, then the rest
8. Overridden custom methods, then all other methods
9. Inner classes

Within each group, public comes before private. If a file has `ABOUTME: ` comment lines, they go above all of this. AGENTS.md requires them in files that AI agents write.

## Types

- Type every variable, parameter, and return value, including `-> void`. This is stricter than the official guide, which says to omit a type hint when it's redundant.
- Use `:=` only when the type is obvious on the same line: `var direction := Vector3(1, 2, 3)`, but `var health: int = 0`
- Give node references an explicit type: `@onready var health_bar: ProgressBar = $HealthBar`

## Formatting

- Indent with tabs. Indent continuation lines by two levels, but arrays, dictionaries, and enums by one.
- Keep lines under 100 characters, and under 80 where practical
- Write one statement per line. Put two blank lines around functions and classes.
- Write `and`, `or`, and `not`, never `&&`, `||`, or `!`
- Use double quotes, unless single quotes avoid escaping
- Wrap long conditions in parentheses, with `and`/`or` at the start of each line. Otherwise, leave out unneeded parentheses.
- Put a trailing comma after the last item of multi-line arrays, dictionaries, and enums, and put each enum member on its own line
- Write `0.5` and `13.0`, never `.5` or `13.`
- Start comments with a space (`# Comment`), but not disabled code (`#print("off")`)
- Document public classes, signals, exported variables, and methods with `##`

## Godot practices

- Check the engine version in `project.godot`. Use only Godot 4 APIs that exist in that version, and check the class reference when unsure.
- Call down, signal up: parents call methods on their children, and children emit signals
- Scenes should run on their own. If one needs something from outside, its parent provides it.
- Use an autoload only for a system that is truly global and owns its own data
- Reference scenes, scripts, and other resources in code by `uid://`, never by `res://` path: `preload("uid://dwiwrggoa3gp8")`. Copy the UID from the first line of the `.tscn` or `.tres` file, or from the `.uid` or `.import` file next to the resource. Folders have no UIDs, so command-line arguments such as `res://tests` still use paths.
- Resources are shared by reference. Watch for instances that accidentally share state.
- NEVER edit `.godot/`, `*.import`, or `*.uid` files by hand
