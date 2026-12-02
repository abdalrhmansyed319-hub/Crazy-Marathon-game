# Character Factory: work in progress, not a production release

## State and safeguards

The original and approved Idle are unchanged. `tools/character_factory/intake.py` is read-only triage for GLB/glTF, recording meshes, materials, bounds, joints and parent relations, skin weight summaries, and animation channel/timing checks. It intentionally classifies anatomy as **unknown**; dimensions alone are not reliable anatomical evidence. It does not generate or repair a rig, retarget, assess visual quality, or approve an asset. Sparse/unbacked accessors and remote/outside-folder buffers are unsupported. Run with `python tools/character_factory/intake.py model.glb --output new-report.json`; dependencies are numpy, trimesh and pygltflib. No Blender.

A separately generated synthetic unrigged two-piece model was inspected in the automated tests; it is correctly marked unskinned without animation / unknown anatomy. This is an intake demonstration only, **not** an auto-rig demonstration. Rig generation, robust archetype inference, general-purpose seam-aware skinning, retargeting and automated graphical QA remain unimplemented. Inventory is not a full glTF conformance or safety validator.

## Face-region repair experiment

`toast_face_weight_trial_unapproved.glb` is a duplicate of the earlier partial skin repair, not a production model. Configuration and reversible generator are in `configs/character_factory/toast_face_weight_trial.json` and `tools/character_factory/weight_region_transfer.py`. The guarded transfer uses a geometric box, not face segmentation, and preserves unrelated influences by merging overflow donor weight into the target when four slots are full. This can introduce abrupt weight changes and distort adjacent surfaces. 9,463 vertices changed; aggregate donor mass merged because of the slot limit was 315.83 (a sum over vertices, not a percentage). No mesh, skeleton, material or animation data was intentionally changed. Output SHA-256: `1dff5624647e883bb15d8a37058b577e504b46d72c630176125de148bb95382d`.

The first unprotected trial dropped fifth-slot mass and failed the strict sampled Idle comparison (maximum deformation delta 0.0001591293). It is retained separately as `toast_face_weight_unprotected_rejected.glb`, SHA-256 `c518f05acf17c6e372d5b5c1e75ef2d825e9b3f273aa58f5baae4e2d3203f452`. That failure is consistent with removing some `Bone_017` influence, the approved Idle's animated bone. The revised transfer retains unrelated joint weights, and its 73-frame CPU comparison passes the existing threshold with max delta `2.3546532714207357e-07`. This is numerical sampling, not proof of exact or visual equivalence.

The fixed-root 15-degree isolated shoulder probes show face-heuristic mean displacement dropping from 0.017690 to 0.001120 on one side and 0.013986 to 0.000356 on the other. Face-heuristic p95 drops from 0.050012 to 0.005229 and 0.042194 to 0.001009. The measurements use a bounding-box face approximation, not a semantic face or motion-quality test. Reproduce `face_weight_trial_metrics.json` using `python tools/retarget_lab/compare_rigs.py --candidate godot/assets/toast_face_weight_trial_unapproved.glb NEW.json`. Tests: `python tools/character_factory/test_factory.py -v`. Reproduction uses the partial repair asset as input; never overwrite it.

## Acceptance status

- Implemented: conservative intake and experimental weight-transfer tools; existing diagnostic controller and input architecture remain experimental.
- Numerically checked: revised candidate weights and sampled approved-Idle deformation; isolated probes only. Synthetic unrigged intake was tested.
- Imported / Godot 4.7.2 runtime for this new candidate: **not yet tested**. Earlier partial-repair comparisons were headless tested, not this asset.
- Graphically reviewed / user approved: **no**. There are no graphical Godot motion results, seam assessment, articulation acceptance, complete playable approved clip set, transition acceptance or mobile device performance measurements. Walk/run/jump/attack prototypes remain rejected and are not approved production animations.

Do not promote either candidate until independent surface and motion evidence (including shoulder, elbow, hips, knees, torso, pelvis), approved Idle preservation, Godot graphical runtime review, coherent movement transitions, and representative mobile profiling pass. Complete animation creation and playable delivery only after articulation is accepted.

To rerun the revised sampled Idle comparison: `python tools/retarget_lab/test_idle_compatibility.py --candidate godot/assets/toast_face_weight_trial_unapproved.glb`. This specialized test assumes the same original topology, joint order, rest transforms, inverse binds and animation layout; it is not a general rig-equivalence test.
