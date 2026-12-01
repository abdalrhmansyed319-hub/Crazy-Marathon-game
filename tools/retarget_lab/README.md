# Internal retarget and skin-weight diagnostics — unapproved

These tools generate diagnostic outputs only. The provisional mapping is not an approved anatomical map; results are not production animation. No Blender or external interactive service is used. Source motion: Quaternius Universal Animation Library Standard, [glTF distribution at commit e24c23c](https://github.com/J-Ponzo/gltf-universal-animation-library/tree/e24c23cf2a1323488a3faa226ea7ea21f644b73e), CC0 1.0 according to that repository. It is not bundled in this project.

Test inputs used:

- `AnimationLibrary_Godot_Standard.gltf`: SHA-256 `0ff075c7ad6855c5c2c37a171592ee8f0d6ab2f58259e2be77a9b63dd8027765`.
- `AnimationLibrary_Godot_Standard.bin`: SHA-256 `6e65377d81558333c4093dbb144a48fd19019343d82b1a3a7992a98ec0e0543c`.

The npm dependencies are version-locked and are not checked in. After obtaining the two files from the above repository (one may use GitHub's API on each file's git blob) and installing Python requirements from `tools/gltf/requirements-rig.txt`:

```sh
cd tools/retarget_lab && npm ci && cd ../..
python tools/retarget_lab/prepare_skeleton.py /tmp/new-target-skeleton.json
node tools/retarget_lab/canonical_check.mjs /tmp/new-target-skeleton.json
node tools/retarget_lab/retarget_trial.mjs /tmp/AnimationLibrary_Godot_Standard.gltf /tmp/AnimationLibrary_Godot_Standard.bin /tmp/new-target-skeleton.json /tmp/new-retarget-trial.json
OPENBLAS_NUM_THREADS=1 python tools/retarget_lab/analyze_trial.py /tmp/new-retarget-trial.json
OPENBLAS_NUM_THREADS=1 python tools/retarget_lab/weight_trial.py /tmp/new-weight-trial.glb
OPENBLAS_NUM_THREADS=1 python tools/retarget_lab/test_weight_trial.py
OPENBLAS_NUM_THREADS=1 python tools/retarget_lab/test_idle_compatibility.py
```

Both generators refuse to overwrite existing outputs. `weight_trial.py` produces an experimental derived GLB and never edits the original. The derived candidate included in the project is explicitly marked unapproved. Results, skin-change assumptions and limitations are in `docs/character/character_recovery_report.md`.
