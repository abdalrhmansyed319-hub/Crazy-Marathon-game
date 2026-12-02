# SUPER TOAST — rig repair versus replacement

## Decision and acceptance status

**Choose further repair of the existing 29-joint rig over the replacement tested here. Neither candidate is game-ready or approved.** The test demonstrated that a fresh hierarchy and bind matrices alone do not remove the original skinning problems. The replacement has no measured advantage on the matched tests, discards independent controls, and would require separate handling of the approved Idle. This is a choice for the next engineering path, not proof that the existing rig can already deliver production-quality motion. Other replacement rigs with genuinely different placement and independently reconstructed weights have not been ruled out.

The source GLB and approved Idle were not changed. The 29-joint partial repair remains `godot/assets/toast_skin_repair_diagnostic_unapproved.glb`. A new 17-joint **diagnostic only** replacement is `godot/assets/toast_replacement_rig_diagnostic_unapproved.glb`; it contains no animations and is not a production asset. No walk, run, jump, landing or attack was created because the rig quality gates remain unmet.

## What was actually tested

The original 29-joint hierarchy, parentage, local/global rest transforms, inverse binds, joint axis probes and each joint's direct weights were analyzed previously in [the full anatomical inventory](milestone_01_3_anatomical_map.md) and [machine-readable probe](../milestone_01_1_rig_probe.json). Roles remain provisional. The original has 47,374 vertices; skin weights around candidate elbows/knees, hips, torso, shoulder and face are documented there and in [weight data](anatomical_weight_diagnostics.json). Its near-neutral CPU reconstruction maximum error is 4.83e-7 units. That does not prove the rest orientations or anatomy are artistically correct.

**Option A — existing rig.** The previous partial repair removes same-side hip-joint influence from 1,761 selected arm-side vertices. The original hierarchy, bind matrices, mesh and materials remain unchanged. On a separate candidate, +15° isolated hip probes reduced displacement of the affected arm-region vertices from mean 0.00365/0.00421 to approximately 0.00000012/0.00000017 units. This addresses one demonstrable cross-weight defect, not all skinning errors. The 73-key approved Idle CPU test agreed with original skinning within 2.36e-7 units; graphical equivalence is not established. See [prior recovery report](character_recovery_report.md).

**Option B — replacement rig.** Constructed a separate 17-joint hierarchy with explicit parent links and identity-oriented world rest axes. Joint positions derive from the measured existing candidate joint positions—not invented from numeric names. The new inverse bind matrices are translations to those rest positions. All 29 source-weight joint assignments are mapped exactly once onto the new joints, merging duplicate influences and retaining four slots; original mesh geometry, UVs, material and embedded textures are unchanged. The input weights are from the partial existing-rig repair. This is a real glTF skin rebind, but **not a clean-sheet geometric reweight**; the names and roles of the replacement joints remain hypotheses and it is not evidence of a fully anatomically correct rig. It deliberately tests whether a different hierarchy/rest-axis basis can fix the defects while retaining measured weights. It cannot answer whether an independently reweighted replacement would work better.

The replacement weight grouping (all 29 originals covered) is: `Root←000`; `Pelvis←001`; `Torso←005,004`; `Chest←003,002`; `Head←018,017,016`; negative-X arm `ArmPos←023,022`, `ElbowPos←021`, `HandPos←020,019`; positive-X arm `ArmNeg←028,027`, `ElbowNeg←026`, `HandNeg←025,024`; positive-X leg `HipPos←010`, `KneePos←009`, `FootPos←008,007,006`; negative-X leg `HipNeg←015`, `KneeNeg←014`, `FootNeg←013,012,011`. `ArmPos`/`ArmNeg` names are arbitrary experiment labels, not anatomical sides. The mapping loses separate upper chest/neck, toe and some distal arm controls. In particular, merging `Bone_017` with other head-area weights means the approved Idle clip cannot simply be attached to the replacement and assumed identical; it remains preserved independently on the original asset.

### Identical isolated tests

Both candidates were evaluated by CPU linear blend skinning at neutral and +15° rotations around the same **source-world** axis through matched pivots, at zero world/root translation. The 29-joint rig and 17-joint rig have matching sampled effects within numerical precision for these isolated cases because the replacement's weights were merged from the same source branches. The front-upper-face metric is a geometric region (Y > .75, Z > .21, |X| < .4), not a semantic facial mask. Large face displacement can include rigid head motion; here it occurs while only a shoulder candidate rotates, indicating cross-influence risk.

| Probe | Existing 29 / replacement 17 | Observation |
|---|---|---|
| Neutral max reconstruction error | 4.83e-7 / 2.93e-7 | Both reconstruct original rest mesh numerically. |
| Negative-X shoulder: mean / 95th percentile face-region displacement | 0.01769 / 0.05001 units on **both** | Broad face/bread response from shoulder remains. |
| Positive-X shoulder: mean / 95th percentile face-region displacement | 0.01399 / 0.04219 units on **both** | Same problem on opposite side. |
| Both elbow candidates | 3,023 / 3,546 affected vertices >0.001 units, on **both** | Some distal limb response, but a convincing elbow bend and joint connectivity are not established. |
| Both hip candidates | Near-ground minima −0.04548 / −0.04671 units, on **both** | Single fixed-root poses cross the floor; this is not a locomotion contact or IK test. |
| Both knee candidates | Near-ground minima −0.04734 / −0.04662 units, on **both** | Single fixed-root poses cross the floor; actual gait contact remains untested. |
| Torso candidate | Face-region mean displacement 0.07832 units, on **both** | A torso rotation affects the upper body as expected from the hierarchy; facial deformation appropriateness is not established. |

Full numbers and definitions are in [rig_decision_metrics.json](rig_decision_metrics.json). These are fixed single-pose comparisons, not runtime animation or a proof of quality; signs of penetration in isolated poses cannot be extrapolated into a gait. The diagnostic scene also contains a deliberately small **simultaneous pose oscillation** across hips, shoulders and torso; it is not a walk, animation clip, or validated coordinated performance.

## Evidence

`godot/RigDecisionComparison.tscn` shows the partially repaired existing rig on the left and replacement trial on the right. 1–5 select shoulder, elbow, hip, knee and torso probes; 6 selects a simultaneous pose, 7–0 select the opposite shoulder, elbow, hip and knee, Space oscillates slowly, R restores neutral. It has no gameplay or animation clips. The comparison uses matched world-rest axes. Graphical usability and actual motion have not been verified in this environment.

The following are approximate **CPU** diagnostic images, not Godot captures, and cannot certify quality. Their triangulated texture sampling and painter-style occlusion are approximate:

| Test | Existing | Replacement |
|---|---|---|
| Neutral | [existing](rig_decision_evidence/neutral_existing.png) | [replacement](rig_decision_evidence/neutral_replacement.png) |
| Shoulder | [existing](rig_decision_evidence/shoulder_existing.png) | [replacement](rig_decision_evidence/shoulder_replacement.png) |
| Elbow | [existing](rig_decision_evidence/elbow_existing.png) | [replacement](rig_decision_evidence/elbow_replacement.png) |
| Elbow side | [existing](rig_decision_evidence/elbow_existing_side.png) | [replacement](rig_decision_evidence/elbow_replacement_side.png) |
| Knee side | [existing](rig_decision_evidence/knee_existing_side.png) | [replacement](rig_decision_evidence/knee_replacement_side.png) |
| Hip | [existing](rig_decision_evidence/hip_existing.png) | [replacement](rig_decision_evidence/hip_replacement.png) |
| Knee | [existing](rig_decision_evidence/knee_existing.png) | [replacement](rig_decision_evidence/knee_replacement.png) |
| Torso | [existing](rig_decision_evidence/torso_existing.png) | [replacement](rig_decision_evidence/torso_replacement.png) |
| Simultaneous diagnostic pose | [existing](rig_decision_evidence/full_existing.png) | [replacement](rig_decision_evidence/full_replacement.png) |

## Validation and known limits

- `test_replacement_probe.py`: four tests passed: protected hashes, geometry/material preservation, 17-joint/weights integrity, deterministic generation and overwrite guards, and comparison baseline. `test_weight_trial.py`: five passed; `test_anatomical_diagnosis.py`: four passed. These are numerical/integrity tests, not visual acceptance.
- Khronos glTF validator for replacement: zero errors and two inherited warnings: missing tangents and non-root skinned mesh.
- Original SHA-256 `aa2a23b71ff071d0e652e4a7b20476fa05df0ef193c37d9f1ea8e1ef985ae424`; approved Idle `e3b04742e7c32b9200fccd8ecd42bbe6a561de94742b1fa96bf1f3198e374bbc`; replacement trial `741a4e3e965f421ee8b7e03cb7dc88fdf58341d25335697cdca23a8062f72c7e`.
- **Graphical rendering was not available.** No rendered Godot motion, user approval, dynamic foot contact, screen-space seam assessment, performance or mobile evaluation can be claimed. The shoulder/face weights, provisional elbows/knees, broad torso influences, and isolated floor penetration remain blockers. No complete rig repair has been proven and no animation production should start until the user-specified articulation gates are met.

## Godot 4.7.2 status

See the final runtime results appended below. A successful import is only file compatibility, not movement quality.

A freshly compiled custom Godot `4.7.2.stable.custom_build` headless editor imported both candidates; the dedicated `rig_decision_smoke.gd` passed, finding 29/17 skeleton joints, 47,374 matching imported positions and UVs, 17 replacement skin binds, all ten diagnostic controls and exact rotation resets. Previous skin-comparison and approved Idle runtime smokes also passed. Import completed with exit code zero but logged ten errors stating that the custom headless build lacked fontconfig, plus two editor theme warnings. The build has no graphics backend: this verifies import and control behavior only, **not** rendered articulation, surface shading, appearance, animation or visual approval.

Reproduction:

```sh
OPENBLAS_NUM_THREADS=1 python tools/retarget_lab/test_replacement_probe.py
OPENBLAS_NUM_THREADS=1 python tools/retarget_lab/test_weight_trial.py
OPENBLAS_NUM_THREADS=1 python tools/gltf/test_anatomical_diagnosis.py
OPENBLAS_NUM_THREADS=1 python tools/retarget_lab/compare_rigs.py /tmp/new-rig-comparison.json
godot --headless --path godot --editor --quit
godot --headless --path godot -s res://rig_decision_smoke.gd
```

`build_replacement_probe.py` produces only a new explicitly named output and refuses to overwrite existing files. The source and prior partial-repair candidate must be present; regenerate the diagnostic asset only at a new path.
