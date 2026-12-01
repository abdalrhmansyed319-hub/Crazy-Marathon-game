# SUPER TOAST — Milestone 01.1 rig discovery report

**Decision: not yet validated for production.** The user has approved the existing Idle; this does not establish an anatomical mapping or approve other animations. No walk, run, jump or landing was generated. The original GLB and approved idle were not modified.

## Evidence and coordinate conventions

- Read-only source `google_drive/super Toast character.glb`, SHA-256 `aa2a23b71ff071d0e652e4a7b20476fa05df0ef193c37d9f1ea8e1ef985ae424`. The copied visible original has the same hash. The approved idle prototype retains SHA-256 `e3b04742e7c32b9200fccd8ecd42bbe6a561de94742b1fa96bf1f3198e374bbc`.
- The original contains one skin and 29 joint nodes, 47,374 vertices, four weight slots per vertex and no original clips. Exact hierarchy is in [`milestone_00_glb_inspection.md`](milestone_00_glb_inspection.md); the machine-readable [`milestone_01_1_rig_probe.json`](milestone_01_1_rig_probe.json) provides every parent/child, local and global rest matrix, world position, global local-axis directions, inverse bind matrix, child-joint distance, weight centroid/bounds and X/Y/Z probe results.
- glTF coordinates are right-handed, Y-up, in glTF units. Forward and the character's anatomical left/right are **not established**. Positive/negative X in the table describes a spatial branch, not anatomical side. Godot's own coordinate convention does not prove which way the face points.
- A glTF joint has no explicit tail; reported parent-to-child joint distances in the JSON are measurable edge distances, **not verified anatomical bone lengths**. Terminal length is unknown. No joint was deleted or renamed.
- `rig_probe.py` uses the source local transforms, inverse bind matrices, joint weights and descendants to compute CPU linear-blend skinning. A 5° positive rotation around each joint's **local** X, Y and Z was compared with a mathematically evaluated rest mesh. The per-axis outputs report how many vertices moved >0.001 glTF unit and spatial bounds of those vertices. The rest reconstruction maximum error is 4.82e-07 units. A separate full recomputation agrees for `Bone_010` local X; automated tests pass. The numerical probes do not detect facial distortion, joint breakage, slipping, contact, visual quality or appropriate ranges.
- All joint rows below have three numerical probe results. `X/Y/Z moved` counts include the tested joint's descendants and are **not** the number of directly weighted vertices. `Direct` means vertices with that bone's direct weight >0.05; the centroid is weighted from those vertices. This is evidence of influence, not proof of anatomy.

## Proposed mapping — not a verified retarget map

Every role is a candidate and requires isolated, visually reviewed deformation tests. The table deliberately does not assign anatomical left/right. `H` = high confidence of the hierarchy-root fact only; `L` = low confidence of anatomical role. `Numeric only` means the probe ran, **not** a visually passed deformation test.

| Bone | Parent | Candidate role | Confidence | Rest joint XYZ | Direct centroid XYZ; vertices | +5° X/Y/Z moved vertices | Child distances | Validation |
|---|---|---|---|---|---|---|---|---|
| `Bone_000` | `SmartRigArmature` | Joint hierarchy root; possible pelvis influence | high for root; low for pelvis | (0.003, 0.554, 0.003) | (0.026, 0.473, 0.009); 1306 | 47372/47373/47373 | Bone_001 0.072 | Numeric only; visual pending |
| `Bone_001` | `Bone_000` | Pelvis / branching base candidate | low | (0.070, 0.554, -0.023) | (0.070, 0.510, -0.191); 818 | 47365/47363/47359 | Bone_005 0.106, Bone_010 0.123, Bone_015 0.246 | Numeric only; visual pending |
| `Bone_005` | `Bone_001` | Lower central / torso candidate | low | (0.003, 0.634, -0.003) | (-0.044, 0.690, -0.188); 774 | 32635/32676/32608 | Bone_004 0.100 | Numeric only; visual pending |
| `Bone_004` | `Bone_005` | Central torso candidate | low | (0.003, 0.734, -0.003) | (-0.043, 0.790, -0.282); 966 | 32618/32629/32619 | Bone_003 0.113 | Numeric only; visual pending |
| `Bone_003` | `Bone_004` | Central torso candidate | low | (-0.003, 0.847, -0.003) | (-0.057, 0.861, 0.232); 2200 | 32602/32711/32707 | Bone_002 0.125 | Numeric only; visual pending |
| `Bone_002` | `Bone_003` | Upper torso branch candidate | low | (-0.050, 0.893, 0.103) | (-0.047, 0.911, 0.225); 2123 | 32753/32743/32550 | Bone_018 0.139, Bone_023 0.166, Bone_028 0.240 | Numeric only; visual pending |
| `Bone_018` | `Bone_002` | Upper-body / possible neck base candidate | low | (-0.010, 0.973, -0.003) | (0.012, 1.040, 0.126); 1165 | 17302/17665/17106 | Bone_017 0.199 | Numeric only; visual pending |
| `Bone_017` | `Bone_018` | Upper-body/head region candidate; approved idle target | low | (-0.010, 1.172, -0.010) | (-0.007, 1.303, 0.091); 17218 | 17476/17513/17537 | Bone_016 0.275 | Numeric only; visual pending |
| `Bone_016` | `Bone_017` | Uppermost body/head candidate | low | (-0.030, 1.444, -0.043) | (0.002, 1.496, -0.002); 12483 | 13688/13514/13797 | terminal: unknown | Numeric only; visual pending |
| `Bone_023` | `Bone_002` | Negative-X shoulder / proximal arm candidate | low | (-0.156, 0.953, -0.010) | (-0.311, 0.931, 0.012); 16509 | 19022/19044/18727 | Bone_022 0.305 | Numeric only; visual pending |
| `Bone_022` | `Bone_023` | Negative-X upper-arm / elbow candidate | low | (-0.442, 0.847, -0.010) | (-0.504, 0.791, -0.009); 114 | 2481/2322/2483 | Bone_021 0.080 | Numeric only; visual pending |
| `Bone_021` | `Bone_022` | Negative-X elbow / forearm candidate | low | (-0.475, 0.774, -0.010) | (-0.528, 0.653, 0.002); 2128 | 2402/2203/2416 | Bone_020 0.183 | Numeric only; visual pending |
| `Bone_020` | `Bone_021` | Negative-X wrist / hand candidate | low | (-0.535, 0.601, -0.010) | (-0.552, 0.547, -0.001); 1826 | 1417/1568/1559 | Bone_019 0.065 | Numeric only; visual pending |
| `Bone_019` | `Bone_020` | Negative-X hand-end candidate | low | (-0.561, 0.548, 0.017) | (-0.570, 0.507, 0.007); 1557 | 1110/1188/1108 | terminal: unknown | Numeric only; visual pending |
| `Bone_028` | `Bone_002` | Positive-X shoulder / proximal arm candidate | low | (0.149, 0.966, -0.010) | (0.303, 0.998, 0.062); 12128 | 14725/14763/14458 | Bone_027 0.305 | Numeric only; visual pending |
| `Bone_027` | `Bone_028` | Positive-X upper-arm / elbow candidate | low | (0.435, 0.860, -0.010) | (0.490, 0.814, -0.009); 113 | 2846/2732/2896 | Bone_026 0.080 | Numeric only; visual pending |
| `Bone_026` | `Bone_027` | Positive-X elbow / forearm candidate | low | (0.468, 0.787, -0.010) | (0.522, 0.673, -0.004); 2243 | 2703/2644/2775 | Bone_025 0.185 | Numeric only; visual pending |
| `Bone_025` | `Bone_026` | Positive-X wrist / hand candidate | low | (0.535, 0.614, -0.010) | (0.555, 0.550, 0.002); 1862 | 1456/1527/1538 | Bone_024 0.078 | Numeric only; visual pending |
| `Bone_024` | `Bone_025` | Positive-X hand-end candidate | low | (0.554, 0.541, 0.010) | (0.567, 0.504, 0.006); 1423 | 1059/1126/990 | terminal: unknown | Numeric only; visual pending |
| `Bone_010` | `Bone_001` | Positive-X hip / proximal leg candidate | low | (0.183, 0.515, 0.003) | (0.260, 0.463, 0.011); 4627 | 9568/9781/9830 | Bone_009 0.207 | Numeric only; visual pending |
| `Bone_009` | `Bone_010` | Positive-X knee / lower leg candidate | low | (0.196, 0.309, 0.023) | (0.186, 0.215, -0.016); 1350 | 5955/5987/5950 | Bone_008 0.113 | Numeric only; visual pending |
| `Bone_008` | `Bone_009` | Positive-X distal leg / ankle candidate | low | (0.216, 0.203, -0.010) | (0.247, 0.115, 0.034); 6024 | 5923/5928/5897 | Bone_007 0.289 | Numeric only; visual pending |
| `Bone_007` | `Bone_008` | Positive-X foot candidate | low | (0.369, 0.010, 0.143) | (0.450, 0.036, 0.206); 374 | 1266/1564/1547 | Bone_006 0.072 | Numeric only; visual pending |
| `Bone_006` | `Bone_007` | Positive-X foot-end candidate | low | (0.369, 0.070, 0.183) | (0.359, 0.079, 0.239); 1663 | 1060/1491/1429 | terminal: unknown | Numeric only; visual pending |
| `Bone_015` | `Bone_001` | Negative-X hip / proximal leg candidate | low | (-0.169, 0.501, 0.003) | (-0.234, 0.501, -0.003); 9215 | 14354/14440/14533 | Bone_014 0.202 | Numeric only; visual pending |
| `Bone_014` | `Bone_015` | Negative-X knee / lower leg candidate | low | (-0.189, 0.302, 0.030) | (-0.174, 0.211, -0.030); 951 | 6094/6120/6083 | Bone_013 0.108 | Numeric only; visual pending |
| `Bone_013` | `Bone_014` | Negative-X distal leg / ankle candidate | low | (-0.203, 0.203, -0.010) | (-0.241, 0.118, 0.033); 6170 | 6060/6068/6049 | Bone_012 0.293 | Numeric only; visual pending |
| `Bone_012` | `Bone_013` | Negative-X foot candidate | low | (-0.349, 0.010, 0.156) | (-0.429, 0.039, 0.230); 588 | 1556/1660/1670 | Bone_011 0.062 | Numeric only; visual pending |
| `Bone_011` | `Bone_012` | Negative-X foot-end candidate | low | (-0.355, 0.070, 0.169) | (-0.379, 0.087, 0.217); 2035 | 1374/1596/1470 | terminal: unknown | Numeric only; visual pending |


## Important risks and suitability

- The negative-X upper branch `Bone_023` moves 19,022 vertices above the threshold for a +5° local-X probe, with affected rest bounds crossing the center (X -0.649 to +0.152) and reaching Y 1.623. The corresponding positive-X branch `Bone_028` moves 14,725 and crosses X -0.172. Those broad weighted responses are **risk indicators, not evidence of broken skinning**; inspect bread, face and butter while posing the joints.
- The two proximal lower candidates `Bone_010` and `Bone_015` affect 9,568 and 14,354 vertices respectively for the same probe. Their influence bounds extend well above the feet. Their child chains and lower positions support *candidate* leg classification, but neither exact hip/knee/ankle identity nor usable rotation axis is confirmed. The foot-like chains have nonzero influence and can be probed, but this is not proof of clean foot rotation or stable sole contact.
- No evident finger branching or facial morph targets were found. Independent finger articulation and blinking cannot be assumed. The 79,676-triangle mesh and materials need device profiling.
- **Walk/run/jump/landing suitability remains undetermined**. The hierarchy and numerical deformation make further review possible; they do not prove the rig suitable or unsuitable. In particular, joint roles, forward direction, safe axes and angular ranges, knee/ankle bending, skin quality and foot contacts remain unknown. Do not create production motion or approve this mapping on counts alone. If visual review reveals inadequate weights or articulation, preserve the original and evaluate a separately versioned, minimally modified rig/weight working copy only with approval; do not replace the character.

## Godot visual inspection procedure

1. Open `godot/project.godot` in Godot 4.7.2. Open `res://RigInspection.tscn` and press **F6** (Run Current Scene). This is a separate diagnostic scene; `CharacterTest.tscn` and approved Idle remain unchanged.
2. The scene loads the original GLB, lists the hierarchy and displays joint markers, parent lines, bone labels and the selected joint's axes: red X, green Y, blue Z. Use **1–4** for four views, and toggle labels if they obscure the mesh. These views are numbered, not asserted to be anatomical front or side.
3. Select a bone, select local X/Y/Z and move the slider by a small angle (try +5°, then -5° separately). It always restores the saved neutral pose before applying a single rotation. Observe the actual mesh from all angles; use **R** or the reset button before another probe. Selecting a different joint or axis also resets. The scene never exports or edits a GLB. Record selected bone, axis, angle, screenshots before/after, unexpected affected areas and foot contact. Repeat for both leg branches, both arm branches and central chain. Do not treat numerical centroids as screenshots.
4. Inspect face and feet closely and determine which direction the face actually points. Compare X-positive/negative branches against the character's own left/right. Share screenshots or video and observations so the mapping and safe ranges can be reviewed and approved. If labels/lines or import fail, capture Godot Output/Debugger errors rather than guessing.

## Reproduction and test status

Requires Python 3 and NumPy (install in your own environment with `python -m pip install -r tools/gltf/requirements-rig.txt`):

```text
python tools/gltf/rig_probe.py --source "google_drive/super Toast character.glb" --output docs/milestone_01_1_rig_probe.json
python tools/gltf/test_rig_probe.py
```

The tool refuses a different source hash or source/output path collision; it overwrites only the specified report output. Both numerical tests and the existing three source/idle data tests passed.

A custom **Godot 4.7.2-stable headless Linux build** imported the project and ran `godot --headless --path godot --script res://rig_inspection_smoke.gd`: the scene loaded the original 29-bone skeleton, created 29 hierarchy entries and markers, exercised all 87 joint/axis combinations at +5°, and restored the stored local position, rotation and scale values exactly after each probe. The existing idle runtime smoke test also passed. The editor emitted two non-asset `<null>_color` theme warnings. These tests did **not** render the scene or visually assess the markers, deformation, contact, anatomy or UI usability. Godot visual validation and screenshots remain pending. Never use a modeling-application-dependent workflow for this project.
