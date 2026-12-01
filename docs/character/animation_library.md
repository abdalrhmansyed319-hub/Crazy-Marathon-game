# Animation library and exact status

**Quality reset: all six experimental clips are defective, rejected for production, and preserved only for historical reference. Do not use them as approved movement.** The current work is [Milestone 01.3 rig diagnosis](milestone_01_3_anatomical_map.md).

**The milestone is not complete.** The original, user-approved `idle_prototype` remains unchanged. Six new clips are **experimental, not approved**, and were generated on a separate derived GLB from provisional joint interpretations. They have passed data and headless playback tests; they have not been reviewed as moving animations in graphical Godot or on Android. Static CPU diagnostic stills are approximate, not Godot screenshots or proof of polish.

## Available clips

| Clip | Seconds | Loop | Targeted effect / status |
|---|---:|---|---|
| `idle_prototype` | 2.4 | yes | User-approved source Idle; original clip asset unchanged. Runtime adds in-memory reset tracks for cross-clip cleanup; that integration needs visual review. |
| `walk` | 1.2 | yes | Experimental alternating lower-branch/upper-branch rotation; rotation-only sampled sole fitting. Not approved. |
| `run` | 0.8 | yes | Experimental stronger/faster version; rotation-only sampled sole fitting. Not approved. |
| `jump_start` | 0.5 | no | Experimental single anticipation/takeoff clip; launch is controller timed at 0.16 s. Not two independent clips. |
| `jump_loop` | 0.8 | yes | Experimental airborne placeholder for both rising and falling; not approved. Godot's importer calls it `jump`, mapped back to `jump_loop` in the driver. |
| `landing` | 0.6 | no | Experimental landing placeholder. Not approved. |
| `basic_attack` | 0.7 | no | Experimental upper-limb action; CPU stills show a weak silhouette. Not approved and no damage/combat system exists. |

Data in `godot/assets/toast_core_motion_experimental.glb` is derived from the original. Source nodes, mesh, materials, textures, joints and weights are unchanged. The six clips contain only rotation tracks; no root translation correction is used. Sampled soles still penetrate and contact, sliding, and quality remain unverified visually. See [Milestone 01.2](milestone_01_2_report.md) for current measurements and limitations.

## Requested catalog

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

Generating the remaining clips from low-confidence mappings or duplicating generic curves would not meet the requested quality standard. Resolve actual axes, deformation and foot contact in graphical review first.

## Regeneration

With Python 3 and `pip install -r tools/gltf/requirements-rig.txt`:

```text
python tools/gltf/build_core_motion.py --source "google_drive/super Toast character.glb" --mapping docs/milestone_01_1_rig_probe.json --output godot/assets/toast_core_motion_experimental.glb
python tools/gltf/test_core_motion.py
```

The generator checks the original's SHA-256 and never writes it. It overwrites only the specified **derived** output. Reimport in Godot after rebuilding; preserve the approved idle GLB.
