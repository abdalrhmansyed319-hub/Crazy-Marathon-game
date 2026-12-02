# SUPER TOAST — new-character test arena

## Windows: run the project

1. Obtain the **Godot 4.7.2 standard editor for Windows**, unzip it, and run the editor. No Blender or plugins are needed.
2. In Godot's Project Manager choose **Import**, browse to this repository's `godot/project.godot`, and open it. Wait for the initial asset import to finish; the original GLB includes embedded images and all clips.
3. Press **F6** with `NewToastArena.tscn` open, or **F5** to run the project (the arena is the main scene). Click into the game if necessary to capture the mouse.
4. WASD moves, mouse orbits, Shift runs, Space jumps, left click requests attack, R resets, Escape pauses/resumes. Tab releases or captures the mouse so you can use the twelve source-clip buttons; click Idle / reset preview & resume gameplay to return to the controller.

The UI exposes a dedicated button for every imported clip for inspection; preview locks horizontal movement and is not a gameplay action. The arena is a separate test scene, not a campaign level. Mobile input can be supplied through `CharacterInput.set_mobile_move`, `set_mobile_run`, `request_jump` and `request_attack`; no mobile UI or mobile performance validation is included.

## Source and observations

`godot/assets/new_toast/toastie_source.glb` is an unchanged copy of the Drive file `Meshy_AI_Toastie_Drizzle_20261202_animate (1).glb`, SHA-256 `c8c9552bd6ed083d484f599bc3594ca19d7f6741258dc42db4bceebd5b2a04ad`. It is the original source; Godot's generated `.godot/imported` files are separate, disposable caches. No old source, approved Idle or previous experiment was overwritten. The GLB contains a single 53,801-vertex skinned mesh, 89,388 triangles, one material, three embedded textures and one 32-joint skin. Its rest-pose bounds are approximately 0.86 × 1.70 × 0.48 units, with the rest feet at Y=0. `asset_inspection.json` records the actual skeleton hierarchy, per-clip targets, sample rates, durations, and hip translation. Weights sum to within 0.0001 of one, indices are in range, with no negative/nonfinite weights. All clip targets are in the skin; each clip animates 24 of 32 joints, leaving eight listed auxiliary/end joints untracked (they can inherit parent movement). This is structural inspection, not proof of correct deformation.

| Clip | Duration (s) | Use |
|---|---:|---|
| Idle | 4.000 | gameplay idle, looping |
| Walking | 1.033 | gameplay walk, looping |
| Running | 0.633 | preview only, looping |
| RunFast | 0.467 | gameplay run, looping |
| Run_03 | 0.800 | preview only, looping |
| Slow_Orc_Walk | 5.500 | preview only, looping |
| Alert | 4.000 | preview only, one-shot |
| Arise | 1.833 | preview only, one-shot |
| Boxing_Practice | 6.833 | preview only, one-shot |
| Dead | 2.967 | preview only, one-shot |
| Skill_01 | 1.067 | preview only, one-shot |
| Skill_03 | 1.633 | preview only, one-shot |

All clips sample at approximately 30 Hz. The locomotion clips have near-zero net hip translation across their cycles; the controller never applies animation root motion to physics. Other clips have substantial hip displacement, including Boxing_Practice and Dead; they remain preview-only. There is no clearly named jump, airborne or landing clip. Airborne movement displays Idle instead of inventing a clip; Space still performs a physics jump. Boxing_Practice appears attack-related by name, but is a long practice sequence with displacement, not an established responsive attack; left-click reports the limitation instead of faking an attack. Dead exists but no death mechanic is part of the arena; it can be previewed. No automatic retargeting, new clips or skeleton modification was performed. Runtime duplicates of animation resources only set loop modes; they do not edit the GLB.

## Pose inspection and second run

The source order contains **three** run-labelled clips: `Running`, `RunFast`, then `Run_03`. The second is **`RunFast`**, now used by the gameplay `Running` state. It is a visibly faster alternating-leg cycle in the sampled poses; the first and third are also running cycles. The source itself was not altered.

All 12 clips were examined using CPU-skinned front-view stills at 0%, 25%, 50%, 75% and 100% of each timeline. The test is a coarse pose-and-sequence review, not continuous playback or a Godot render. `Idle` and `Alert` turn/look while standing; `Walking` and `Slow_Orc_Walk` step; the three run clips cycle strides; `Arise` gets up from lying down; `Dead` collapses; `Boxing_Practice` performs standing boxing motions; `Skill_01` bends and leans backward; and `Skill_03` leans, rises and lunges. **No complete suitable jump, fall, or landing clip was found in those samples.** A fleeting airborne stride or a death collapse is not a jump/landing sequence, so no unrelated clip was mapped to jumping. Space still performs a physical jump and uses Idle in the air. Visual continuous-motion review on Windows remains advisable.

## Validation and limitations

- **Implementation:** controller, follow camera with SpringArm collision, collision capsule, source-clip picker, AnimationTree locomotion crossfades and separate arena implemented.
- **Earlier import/runtime:** Godot `4.7.2.stable.custom_build` (headless, graphics disabled) imported a clean copy and ran the previous version of `godot/new_toast_smoke.gd` before the twelve-button and RunFast changes. The current checkout environment no longer has that executable; the revised runtime smoke test is provided but has not yet been run in this environment. The earlier test checked 12 clips, 32 bones, mesh/skin and base/normal textures; sampled changing bone poses for each clip; tested walk/run via the shared input interface, physics jump/landing, and pause. It also checked a clean project import. It did **not** exercise real mouse input, actual rendering, camera obstruction, all obstacles, or visual transition quality.
- **Numerical:** CPU skinning of all source frames in the three mapped clips estimates minimum foot-region Y relative to the rest floor: Idle −0.042 m, Walking −0.082 m, Running −0.081 m. These indicate potential visible penetration, not proof of rendered quality; no offsets or root corrections were added to conceal it. See `floor_sample_metrics.json`; reproduce with `python tools/gltf/new_toast_floor_sample.py` (NumPy required).
- **Graphical/user approval:** unavailable in this environment. Face/limb deformation, foot sliding and penetration, character facing, camera behavior, ramps, collision and transitions must be reviewed in a graphical Godot 4.7.2 session. These are not certified as production-ready or user-approved. The rendered Windows experience and performance have not been tested.
