# Reference resources by UID

Never use a `res://` path to reference a scene, script, or other resource in code. Use its `uid://` instead. This applies to game code, tests, tools, and sample code, including `preload()`, `load()`, and `change_scene_to_file()`.

```gdscript
const SNAKE_SCENE: PackedScene = preload("uid://dwiwrggoa3gp8")
```

- Find a UID in the first line of a `.tscn` or `.tres` file, in the `.uid` file next to a script or shader, or in the `.import` file of an imported asset.
- Copy the UID from the file. Never make one up.
- If a resource has no UID, stop and ask instead of using its path.
- Folders have no UIDs, so command-line arguments such as `res://tests` still use paths.
