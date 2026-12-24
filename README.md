# snake_game

An implementation of the classic game Snake, made with [Godot](https://godotengine.org/) 4.8 and GDScript.

The project is in early development. The snake moves, steers left and right with A and D or the arrow keys, grows by one part when you press Q, and wraps around the edges of the screen. There is no food, score, or game over yet.

## Open the project

1. Install Godot 4.8
2. Clone this repository
3. In the Godot Project Manager, import `project.godot`

## Contributing

- [CONTRIBUTING.md](CONTRIBUTING.md): setup, workflow, required checks, and releases
- [STYLE.md](STYLE.md): GDScript and Godot standards
- [AGENTS.md](AGENTS.md): rules for AI agents

### Install pre-commit

pre-commit hooks are used to automatically lint and format Godot code. They don't run the unit tests: see [CONTRIBUTING.md](CONTRIBUTING.md) for the required checks.

```bash
# on Bazzite OS // macOS, pipx isn't installed, so brew is used
brew install pre-commit
# otherwise you can use pipx
pipx install pre-commit

pre-commit install
pre-commit run --all-files
```

## License

[MIT](LICENSE). Add-ons in `addons/` have their own licenses.
