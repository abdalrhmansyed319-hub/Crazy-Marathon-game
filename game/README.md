# CRAZY MARATHON Godot project

**Engine:** Godot 4.7.2-stable standard/non-.NET, Forward+<br>
**Current stage:** M01 graybox handoff; verification pending, not accepted.<br>
**Main scene:** `res://scenes/main/race_test_course.tscn`

## Open and run

Open `game/project.godot` with the pinned Godot 4.7.2 editor, then run the main scene (F6/F5). The current scene is a local graybox time trial; it is not an online demo or a finished game.

Controls are shown in the in-game HUD and mapped through semantic InputMap actions. Use keyboard/mouse or a standard controller. `Esc` pauses/unpauses and releases/captures the mouse (after finish/timeout it releases the cursor); `R` or controller Back reloads the course at any time.

## Architecture

- `scripts/actors/runner_motor.gd`: 60 Hz movement/physics authority.
- `scripts/actors/runner_input_adapter.gd`: semantic input → one reused `CharacterIntent`.
- `scripts/components/third_person_camera_rig.gd`: camera follow/orbit only.
- `scripts/systems/race_session.gd`: scene-owned countdown/timer/finish state.
- `scripts/obstacles/`: typed obstacle components and profile-backed primitives.
- `data/`: typed Resources for movement, camera, race, props, and obstacles.
- `scenes/`: explicit scene compositions; no global service locator.

No autoload is registered in the prototype. Runtime and offline code do not claim online functionality. See the project hub under `docs/projects/crazy_marathon/` for scope, risks, test gates, and production decisions.

## Verification status

Static checks completed: gdtoolkit 4.5.0 parsed and linted all 20 GDScript files, and `python3 game/tests/validate_scene_resources.py` passed on all 21 `.tscn`/`.tres` files, resource paths/IDs, `load_steps`, the main scene path, and referenced InputMap actions. The Godot `SceneTree` profile suite currently defines eight assertions, but **has not been run**. No Godot executable is installed in the workspace and the official release asset could not be fetched through the sandbox's allowed hosts. Import, engine-level parse/type checks, scene loading, runtime, controller, gameplay, and performance remain **unverified** until the pinned editor is available. Git LFS is also absent; no binary art is included.

The engine-independent preflight can be repeated with:

```sh
python3 game/tests/validate_scene_resources.py
```

With Godot 4.7.2 available, import once in headless editor mode and run the profile suite with:

```sh
godot --headless --editor --path game --quit
godot --headless --path game --script res://tests/run_all.gd
```
