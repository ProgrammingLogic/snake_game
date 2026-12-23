# Godot project template
Template for making games with Godot

## install pre-commit
pre-commit hooks are used to automatically lint and format Godot code. They don't run the unit tests: see [CONTRIBUTING.md](CONTRIBUTING.md) for the required checks.

```bash
# on Bazzite OS // macOS, pipx isn't installed, so brew is used
brew install pre-commit
# otherwise you can use pipx
pipx install pre-commit

pre-commit autoupdate
pre-commit install
pre-commit run --all-files
```

