# SUPER TOAST — new-character test arena

## Windows: run the project

1. Obtain the **Godot 4.7.2 standard editor for Windows**, unzip it, and run the editor. No Blender or plugins are needed.
2. In Godot's Project Manager choose **Import**, browse to this repository's `godot/project.godot`, and open it. Wait for the initial asset import to finish; the original GLB includes embedded images and all clips.
3. Press **F6** with `NewToastArena.tscn` open, or **F5** to run the project (the arena is the main scene). Click into the game if necessary to capture the mouse.
4. WASD moves, mouse orbits, Shift runs, Space jumps, left click requests attack, R resets, Escape pauses/resumes. Tab releases or captures the mouse so you can use the twelve source-clip buttons; click Idle / reset preview & resume gameplay to return to the controller.

The UI exposes 12 source clip buttons and three unapproved jump-candidate buttons for inspection; preview locks horizontal movement and is not a gameplay action. The arena is a separate test scene, not a campaign level. Mobile input can be supplied through `CharacterInput.set_mobile_move`, `set_mobile_run`, `request_jump` and `request_attack`; no mobile UI or mobile performance validation is included.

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

All clips sample at approximately 30 Hz. The locomotion clips have near-zero net hip translation across their cycles; the controller never applies animation root motion to physics. Other clips have substantial hip displacement, including Boxing_Practice and Dead; they remain preview-only. There is no clearly named jump, airborne or landing clip. A separately authored jump candidate now supplies takeoff, air and landing poses; Space still performs a physics jump. Boxing_Practice appears attack-related by name, but is a long practice sequence with displacement, not an established responsive attack; left-click reports the limitation instead of faking an attack. Dead exists but no death mechanic is part of the arena; it can be previewed. No automatic retargeting or skeleton modification was performed. The three new clips are in a separate candidate GLB, not the source GLB. Runtime duplicates of animation resources only set loop modes; they do not edit the GLB.

## Pose inspection and second run

The source order contains **three** run-labelled clips: `Running`, `RunFast`, then `Run_03`. The second is **`RunFast`**, now used by the gameplay `Running` state. It is a visibly faster alternating-leg cycle in the sampled poses; the first and third are also running cycles. The source itself was not altered.

All 12 clips were examined using CPU-skinned front-view stills at 0%, 25%, 50%, 75% and 100% of each timeline. The test is a coarse pose-and-sequence review, not continuous playback or a Godot render. `Idle` and `Alert` turn/look while standing; `Walking` and `Slow_Orc_Walk` step; the three run clips cycle strides; `Arise` gets up from lying down; `Dead` collapses; `Boxing_Practice` performs standing boxing motions; `Skill_01` bends and leans backward; and `Skill_03` leans, rises and lunges. **No complete suitable jump, fall, or landing clip was found in those samples.** A fleeting airborne stride or a death collapse is not a jump/landing sequence, so no unrelated source clip was mapped to jumping. The newly authored candidate is described below. Visual continuous-motion review on Windows remains advisable.

## Custom jump candidate — unapproved

This is a first-pass candidate, **not a professional-quality or visually approved result**. The changed controller and candidate have passed the headless smoke test described below, but not graphical review. `godot/assets/new_toast/jump_candidate/toastie_jump_candidate.glb` is a separate generated copy: the original source, its mesh, weights, hierarchy, materials and 12 animations remain unchanged. The candidate retains the same mesh/skeleton for matching import track paths and contains three new clips:

- `Jump_Start` (0.36 s): knee/hip compression followed by extension and arms lifting; launch is delayed 0.12 s for anticipation.
- `Jump_Loop` (0.8 s): looped bent-leg, arms-out pose with small movement; supports long falls.
- `Jump_Land` (0.48 s): impact compression and recovery; jump input during recovery is queued rather than interrupting it.

Clips animate the skeleton only. A small local Hips Y offset represents compression; no animation drives the CharacterBody3D or camera. Godot gravity and `jump_velocity` remain solely responsible for gameplay translation. An AnimationTree crossfades these clips with Idle/Walking/RunFast, falling enters the loop, and landing finishes before locomotion resumes. Preview buttons select each clip; Idle/reset restores gameplay. The code has a physical-jump fallback if the candidate library cannot be found. Godot strips `_Loop` when importing the GLB, so the controller explicitly remaps the imported `Jump` name to `Jump_Loop`. The headless test checks that every candidate track resolves to a bone on the original skeleton. This does not establish that the animation looks natural.

The joint hierarchy, spatial weighted centroids and isolated CPU joint probes were checked for hips, spine, neck/head, upper arms/forearms/hands and upper legs/shins/feet/toes; the named joints moved their expected regions in sampled stills. Existing Idle, Walking and RunFast were reviewed from prior 5-phase CPU skinning samples. Candidate evidence is `jump_candidate_cpu_pose_samples.jpg`: four samples of each phase from front and side, rendered by the approximate CPU skinning tool, not a Godot screenshot or continuous playback. `jump_candidate_floor_metrics.json` records source-frame sole-region minima: Start −0.0046 m, Loop +0.0505 m, Land −0.00026 m. The start has visible-risk penetration, the landing contains up to 0.022 m elevation of the lowest foot point, A coarse sole-centroid sample shifts up to 0.020 m across the full takeoff clip (including airborne frames); contact sliding and the in-engine blend have not been verified. No guarantee of contact quality is implied. Reproduce the candidate with `python tools/new_toast/generate_jump_candidate.py`, and the floor samples with `python tools/new_toast/jump_candidate_floor_sample.py` (NumPy required).

## Validation and limitations

- **Implementation:** jump candidate, 15 preview buttons and controller phase integration added and headless-tested. Existing follow camera, capsule, locomotion and arena retained.
- **Import/runtime:** Godot `4.7.2.stable.custom_build` (headless, graphics disabled) imported a clean copy and passed `godot/new_toast_smoke.gd`. It checks 15 clips and buttons, all candidate track paths against original bones, changing bone poses without moving the physics body, 32 bones, mesh/skin and textures, walk and RunFast, the jump phase transitions, queued repeat jump after landing, short and long falls, reset and pause. It does **not** exercise real mouse input, actual rendering, camera obstruction, all obstacles, foot sliding or visual transition quality.
- **Numerical:** CPU skinning of all source frames in the three mapped clips estimates minimum foot-region Y relative to the rest floor: Idle −0.042 m, Walking −0.082 m, Running −0.081 m. These indicate potential visible penetration, not proof of rendered quality; no offsets or root corrections were added to conceal it. See `floor_sample_metrics.json`; reproduce with `python tools/gltf/new_toast_floor_sample.py` (NumPy required).
- **Graphical/user approval:** unavailable in this environment. Face/limb deformation, foot sliding and penetration, character facing, camera behavior, ramps, collision and transitions must be reviewed in a graphical Godot 4.7.2 session. These are not certified as production-ready or user-approved. The rendered Windows experience and performance have not been tested.
