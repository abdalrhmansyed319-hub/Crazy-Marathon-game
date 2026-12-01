# Development controller architecture

The new showcase is **experimental**, not the future game's finished gameplay controller. The original `CharacterTest.tscn`, rig inspection scene and approved idle source are unchanged.

## Files and responsibilities

- `godot/PlayableToast.tscn`: derives from the existing original-GLB-backed character scene; enables a placeholder capsule and adds input and animation nodes.
- `godot/scripts/character/character_input.gd`: shared command boundary. Desktop uses WASD, Shift, Space, left mouse, E and R. Mobile UI can call `set_mobile_move(Vector2)`, `set_mobile_run(bool)`, `request_jump()`, `request_attack()`, `request_interact()` and `request_reset()` on `$CharacterInput`. No mobile UI has been built or device-tested. Stick Y=-1 means forward relative to the camera; combined inputs are clamped to length 1.
- `character_controller.gd`: `CharacterBody3D` collision, camera-relative movement, configurable walk/run speed, acceleration, gravity, jump strength and air control. Ground detection uses `is_on_floor()`, anticipation has a 0.16-second launch delay, and landing enters a 0.6-second recovery. `interaction_requested` is a signal only; there is no target, pickup, interaction animation, or combat system.
- `animation_driver.gd`: a single `AnimationPlayer` owns skeletal playback; it disables the base Idle `AnimationTree` before use. It copies clips from a hidden derived asset only after checking skeleton names, parents and rest transforms against the original, then frees the temporary source instances. It fills missing affected rotation/root-position tracks with in-memory rest keys to prevent old poses persisting, while preserving the Idle source asset. Animations use a 0.12-second default blend. This is not an implemented comprehensive `AnimationTree` state graph.
- `showcase.gd` and `CharacterShowcase.tscn`: temporary camera, floor, status and manual preview controls. `CharacterTest.tscn` and `RigInspection.tscn` remain independent.

## State and interruption policy

`ground` selects Idle, Walk or Run. Jump and basic attack requests are accepted only on the ground in `ground` state. Jump enters `anticipation`, then `air`; on ground contact it enters `landing`, then returns to `ground`. The same unapproved airborne loop represents rising and falling. Attack and landing temporarily block movement and reject jump/attack requests; they expire on timers matching clip lengths. Reset has priority, zeroes velocity and restores the start position. Interaction emits a signal even without an object or animation. Manual `preview` and `neutral` freeze horizontal movement until I resumes gameplay or R resets. Hit, death, victory, object handling and their priority rules are **not implemented**.

The controller owns world translation and rotation. Animation clips do not translate the `CharacterBody3D`; grounded experimental clips do animate a vertical skeleton root offset to reduce sampled foot penetration. This can produce floating and does not lock feet. Default walk/run speeds (0.36/0.90 glTF units per second) are rough half-cycle estimates based on sampled foot-centroid travel, not gameplay-tuned or verified slip-free speeds. The visible original's +Z face direction was inferred from an approximate CPU still and used for `VisualRoot` facing; check it in Godot.

## Testing controls

Open `godot/project.godot` in Godot 4.7.2, select `CharacterShowcase.tscn`, press **F6**. WASD moves, Shift runs, Space jumps, LMB plays the experimental attack, E emits interaction, R resets, and right-mouse drag orbits. Keys 1–6 preview Walk, Run, Jump Start, Air, Landing and Attack in place. N shows neutral; I resumes controller behavior. `CharacterTest.tscn` still previews the approved Idle, and `RigInspection.tscn` is the separate reversible bone tester.

The floor and lighting are a test fixture only. The capsule, desktop camera, mobile integration and animation timings need visual and gameplay tuning. The headless tests do not prove mouse input, visual foot contact, Android controls or performance.
