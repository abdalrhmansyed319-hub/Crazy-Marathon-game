# Character QA — executed results and open failures

> Historical report for the previous prototype; root correction and speed figures below were superseded. See [Milestone 01.2](milestone_01_2_report.md) for the current asset and tests.

## Executed here

- Python `test_toast_pipeline.py`: **3 passed** (original asset hash, data preservation, Idle binding/loop data and weight sanity).
- Python `test_rig_probe.py`: **2 passed** (29-joint report and an independently recomputed 5° skinning probe). Prior runtime rig-inspection test was repeated in this work.
- Python `test_core_motion.py`: **4 passed** (original and approved Idle hashes unchanged, source glTF structures/binary preserved in derived asset, generator refuses protected outputs, six named clips contain varying skeletal tracks, loop endpoints, no horizontal root translation, and sampled near-ground vertices). At 30 Hz, measured minimum for the checked grounded foot-region vertices was about +0.0001 glTF units for walk, run, jump start, landing and basic attack. This only tests sampled vertices/frames, not in-between interpolation or physical contacts.
- Khronos glTF Validator on the experimental asset: **0 errors, 2 warnings**, matching original warnings: missing explicit tangents for the normal-mapped material and non-root skinned mesh. Engine appearance is not thereby verified.
- Godot `4.7.2.stable.custom_build`, Linux headless with graphical backends disabled: imported the GLBs; the editor logged two `<null>_color` editor-theme warnings. `rig_inspection_smoke.gd` passed 29 bones, 87 local-axis changes and exact stored-TRS reset. `runtime_smoke.gd` passed the original Idle smoke test. `character_controller_smoke.gd` passed floor collision, four camera-relative directions, shared desktop jump/mouse attack event routing, mobile API walk/run switching, jump launch and landing recovery, attack lock and recovery, interaction signal, six clip preview starts with sampled target-bone rotation changes, clip duration/loop modes, neutral and reset, and prior locomotion-pose clearing. Godot process exits and output were checked; initial script parse and importer-name errors were fixed before the passing run.

Re-run from the repository root:

```text
python -m pip install -r tools/gltf/requirements-rig.txt
python tools/gltf/test_toast_pipeline.py
python tools/gltf/test_rig_probe.py
python tools/gltf/test_core_motion.py
godot --headless --path godot --editor --import
godot --headless --path godot --script res://rig_inspection_smoke.gd
godot --headless --path godot --script res://runtime_smoke.gd
godot --headless --path godot --script res://character_controller_smoke.gd
```

## Visual evidence and deficiencies

`review/*.png` are **CPU rasterized diagnostic stills**, not screenshots from Godot. They use actual skinned positions, a coarse base-color sample per triangle and painter sorting; they lack proper PBR, normal maps, transparency, accurate occlusion, and time continuity. Their purpose is to identify gross appearance and candidate facing. The face appears on +Z. A small selection of frames was inspected: the body remains broadly recognizable, but the attack silhouette and jump anticipation appear weak, and the stills cannot establish smooth motion. They are not artistic approval.

The preliminary walk/run's positive-X near-ground foot centroid travels approximately 0.217/0.362 units in Z over a cycle, while vertical root corrections reach approximately 0.052/0.076 units. Speed estimates were adjusted to about 0.36/0.90 units/s, but there is no verified stance phase or IK foot lock: **sliding and floating remain expected risks**. The source has broad shoulder/body skin influence, and animated poses can affect the bread/face. Do not ship this motion library as polished.

## Not tested or not implemented

- Graphical Godot rendering, real camera readability, moving animation, ground contact, mesh normals/material fidelity, mouse interaction, visual transitions and art direction.
- Full anatomical mapping, specific knee and arm limits, joint deformation at full production angles, hands/finger articulation, or facial control. See [rig mapping](rig_mapping.md).
- Android builds, touch UI integration, GPU/CPU/frame-time measurements, memory or mobile-device profiling. Existing source mesh has about 79,676 triangles and a double-sided material.
- Full requested animation catalog, hit/death/victory systems, object handling, controller animation priorities for those missing actions, and release-level tests. See [animation status](animation_library.md).

None of the experimental clips is user-approved. The user explicitly approved the original Idle only. Never interpret a headless pass or a still as validation of animation quality.
