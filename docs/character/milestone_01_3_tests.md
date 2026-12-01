# Milestone 01.3 execution and evidence

## Preservation

- Original `google_drive/super Toast character.glb`: SHA-256 `aa2a23b71ff071d0e652e4a7b20476fa05df0ef193c37d9f1ea8e1ef985ae424`.
- Approved Idle `godot/assets/toast_idle_prototype.glb`: SHA-256 `e3b04742e7c32b9200fccd8ecd42bbe6a561de94742b1fa96bf1f3198e374bbc`.
- Preserved defective experiment `godot/assets/toast_core_motion_experimental.glb`: SHA-256 `17cbb9d8777479ab1bfaf89439f839d03eacb758be78eefcc446bfd33a115f6d`; existing scenes now label it defective. No clips created or edited during 01.3.
- No Blender or Blender-generated intermediate was used. Numerical probes read the source; direct-pose diagnostic stills are separate PNGs and do not create animations.

## Reproducible tests

Install Python requirements from `tools/gltf/requirements-rig.txt`. From repository root:

```sh
OPENBLAS_NUM_THREADS=1 python tools/gltf/test_anatomical_diagnosis.py
OPENBLAS_NUM_THREADS=1 python tools/gltf/test_rig_probe.py
OPENBLAS_NUM_THREADS=1 python tools/gltf/test_toast_pipeline.py
OPENBLAS_NUM_THREADS=1 python tools/gltf/test_core_motion.py
```

Results: respectively 4, 2, 3 and 4 tests passed. This includes regenerated, identical 29-joint/87-axis positive-five-degree numerical probes, regenerated weight report, hash and protected-output checks, and neutral/bind consistency. The experimental clip test also prints remaining foot penetration, not clearance approval. These are technical tests only.

Reproduce the weight report (writes only the report, not source/Idle/GLBs):

```sh
python tools/gltf/diagnose_weights.py --source "google_drive/super Toast character.glb" --output docs/character/anatomical_weight_diagnostics.json
```

For a single still, use `tools/gltf/render_review_still.py` with `--asset godot/assets/toast_original.glb --texture godot/assets/toast_original_Image_0.jpg --joint Bone_021 --axis X --angle 15 --view front --output <new.png>`; omit joint/axis/angle for the neutral baseline. Images are CPU approximations, not rendered by Godot; they are deliberately labelled by filename and report. No video or Godot frame sequence is supplied because graphical rendering was not available.

## Godot 4.7.2

A custom Linux Godot `4.7.2.stable.custom_build`, built without graphical backends, imported the project and ran:

```sh
godot --headless --path godot --editor --quit
godot --headless --path godot -s res://anatomical_diagnosis_smoke.gd
godot --headless --path godot -s res://rig_inspection_smoke.gd
godot --headless --path godot -s res://runtime_smoke.gd
```

The new scene smoke passed 29 joints, 87 isolated local-axis controls, stored-TRS resets, opposite-side switching, slow probe and four camera calls. Existing rig and Idle runtime smokes also passed. The import exited successfully but logged ten `Godot was compiled without fontconfig` errors due to the custom headless build and two editor theme color warnings. This does not establish GUI text rendering in a normal graphical build. No graphical rendering or user review was performed. Headless success is not anatomical or graphical approval.

## Acceptance and future work

Mapping is complete as an inventory, but anatomical assignments and weight suitability remain provisional. Existing experiments are rejected and remain unchanged. Examine individual joints in `AnatomicalDiagnosis.tscn` using a graphical Godot build; validate multi-angle moving deformation and review it personally before authorizing rig repair or movement reconstruction. No production-ready claim is made.
