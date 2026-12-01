# SUPER TOAST — final character report (partial delivery)

> Historical report for the previous prototype; root correction and speed figures below were superseded. See [Milestone 01.2](milestone_01_2_report.md) for the current asset and tests.

**Master Milestone 01 is not complete.** The approved Idle is preserved; the experimental motion and controller provide a test foundation but do not satisfy the commercial animation quality or full catalog requirements. The source GLB was not changed. The repository's prior rig-inspection checkpoint was retained before this work.

## Delivered

- Original model `google_drive/super Toast character.glb` and byte-identical game copy `godot/assets/toast_original.glb`; approved Idle `godot/assets/toast_idle_prototype.glb` unchanged.
- [Rig mapping and limitations](rig_mapping.md), with full [29-joint numeric mapping](../milestone_01_1_rig_mapping.md) and raw [probe results](../milestone_01_1_rig_probe.json). +Z facing is supported by an approximate CPU diagnostic still, not a graphical Godot review. Detailed anatomical bone assignment and joint ranges remain unverified.
- A separate `godot/assets/toast_core_motion_experimental.glb` with six skeletal review clips and [clip details](animation_library.md). These are not polished or approved. The `tools/gltf/` scripts reproduce the asset, data tests and CPU diagnostic stills without modifying the original.
- `godot/PlayableToast.tscn`, `godot/CharacterShowcase.tscn`, and the `godot/scripts/character/` input, controller, animation driver and showcase scripts. Existing `CharacterTest.tscn` and `RigInspection.tscn` are retained. See [controller architecture](controller_architecture.md).
- A single-AnimationPlayer state coordinator for idle, walk, run, anticipation, air, landing and basic attack. Future mobile UI can send joystick/button inputs through the same input object as desktop. No mobile UI, game combat or interactions are implemented.
- [QA results](quality_assurance.md), headless tests and CPU-generated diagnostic stills under `docs/character/review/`. These are not Godot screenshots and do not establish visual approval.

## Exact status of every requested animation

| Requested animation | Exact status |
|---|---|
| Idle | Available; user approved original. |
| Walk | Experimental `walk`; not approved. |
| Run | Experimental `run`; not approved. |
| Start Walking | Not produced. |
| Stop Walking | Not produced. |
| Start Running | Not produced. |
| Stop Running | Not produced. |
| Turn Left | Not produced. |
| Turn Right | Not produced. |
| Quick Direction Change | Not produced. |
| Jump Anticipation | Part of experimental `jump_start`; not an independent clip. |
| Jump Takeoff | Part of experimental `jump_start`; not an independent clip. |
| Rising | Experimental `jump_loop` used as a placeholder; not a distinct clip. |
| Airborne Loop | Experimental `jump_loop`; not approved. |
| Falling | Experimental `jump_loop` used as a placeholder; not a distinct falling clip. |
| Landing | Experimental `landing`; not approved. |
| Hard Landing | Not produced. |
| Small Hop | Not produced. |
| Light Hit Reaction | Not produced. |
| Heavy Hit Reaction | Not produced. |
| Knockback | Not produced. |
| Stumble | Not produced. |
| Recover From Stumble | Not produced. |
| Surprise | Not produced. |
| Victory | Not produced. |
| Defeat | Not produced. |
| Death | Not produced. |
| Basic Attack | Experimental `basic_attack`; not approved. |
| Alternate Attack | Not produced; arm articulation remains unverified. |
| Attack Recovery | Not produced; controller blends back to locomotion. |
| Push | Not produced. |
| Pull | Not produced. |
| Pick Up | Not produced; grip and hand articulation unverified. |
| Hold Object | Not produced; no attachment/grip system. |
| Throw | Not produced. |
| Interact | Not produced; controller emits a request signal only. |

## Tests and limitations

The source/idle preservation tests (3), rig numerical tests (2), and experimental animation data/ground-sample tests (4) passed. The experimental GLB passed Khronos validation with zero errors and two pre-existing source warnings. A custom headless Linux Godot 4.7.2-stable build imported the project and passed rig, Idle and development-controller smoke tests. See [QA](quality_assurance.md) for scope and exact limitations.

Graphical Godot runtime, actual multi-angle animated review, material fidelity, full foot contact and sliding, Android performance and user approval of the new clips remain unverified. Static CPU imagery shows a weak jump/attack silhouette; root lift reaches 0.052/0.076 units for walk/run, and no stance locking exists. The original rig's shoulder weights are broad, anatomical roles and limits are still uncertain, and no finger or facial morph controls were confirmed. These are substantive blockers, not minor polish tasks.

## How to open

Open `godot/project.godot` in Godot 4.7.2. Select `CharacterShowcase.tscn` and press F6. WASD moves, Shift runs, Space jumps, LMB previews the experimental attack, E emits an interaction request, R resets, and right-drag orbits. Keys 1–6 preview the six experimental clips, N restores neutral, I resumes controller behavior. `CharacterTest.tscn` is the earlier Idle test; `RigInspection.tscn` probes individual joints. [Detailed instructions](controller_architecture.md).

Only the existing SUPER TOAST branch is used; `main` is not changed. Inspect the final Git commit and remote branch for synchronization information rather than interpreting this document as proof of a push.
