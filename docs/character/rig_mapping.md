# Character rig mapping — evidence and limits

**Status: preliminary, not a validated production humanoid map.** Read the [full 29-joint mapping table and test method](../milestone_01_1_rig_mapping.md) and [machine-readable transforms and probes](../milestone_01_1_rig_probe.json). Those contain all joint names, parents/children, local and global rest matrices, inverse bind matrices, positions, local axes, child distances and affected-vertex statistics. No changes were made to the source skin or skeleton.

## New observations

The original GLB's source coordinate system is right-handed with +Y up. A **CPU-generated diagnostic rest still**, using the actual skinned positions and base-color texture, shows the face from the +Z side: [rest_front.png](review/rest_front.png). Thus +Z is the candidate visual forward direction. This is not a Godot render: it samples one texture color per triangle and uses approximate painter sorting, without PBR. Confirm facing and camera setup in the actual renderer. With the usual character-centric convention, +X would be the character's left when facing +Z; negative X would be its right. This side label remains provisional pending the Godot review.

`Bone_000` is objectively the joint root. The following roles are informed by topology, rest positions, direct weight centroids, and 87 numerical +5° skinning probes, **not names alone**. Spatial branch labels do not assert confirmed anatomical articulation:

| Branch | Candidate interpretation | Evidence | Confidence |
|---|---|---|---|
| `Bone_001` | pelvis/base | central root branch feeding torso and both lower branches | low |
| `Bone_005` → `004` → `003` → `002` | torso chain | central stacked positions; descendants encompass upper body | low |
| `Bone_018` → `017` → `016` | upper body/head | upper centered positions and weights; `017` drives approved idle | low |
| `Bone_028` → `027` → `026` → `025` → `024` | +X, possible left arm | outward upper branch, descending weighted region | low |
| `Bone_023` → `022` → `021` → `020` → `019` | -X, possible right arm | mirrored outward upper branch | low |
| `Bone_010` → `009` → `008` → `007` → `006` | +X, possible left leg/foot | lower branch and ground-near weighted region | low |
| `Bone_015` → `014` → `013` → `012` → `011` | -X, possible right leg/foot | mirrored lower branch | low |

The individual assignments for shoulder, upper arm, forearm, hand, hip, thigh, knee, ankle and foot are **not yet confirmed**. The source contains joint nodes rather than explicit bone tails; the recorded joint-to-child distances are not anatomical bone lengths. No safe joint limits have been established. The numerical probe uses each joint's local axes; experimental clip generation converts the global-rest X direction into each candidate joint's local coordinates. Godot's inspector displays the current local axes in red/green/blue. No finger branches or facial morph targets were identified.

The shoulder candidates have broad body influence; for +5° local X, `Bone_023` affects 19,022 vertices and `Bone_028` 14,725 above a 0.001-unit threshold. This is not by itself proof of a defect, but makes shoulder-driven actions risky. Sampled CPU stills reveal that the current experimental attack and jump silhouettes are weak. They must not be treated as production-ready. Walk/run contact and slide remain unresolved. A visually verified skinning review and potentially a separately versioned, minimally adjusted derived rig are needed before any production-quality conclusion; do not alter the original.

Open `godot/RigInspection.tscn` and press F6, select a joint and rotate each axis modestly; R restores stored local TRS. The scene is headlessly exercised, but marker visibility, deformation and camera views still need graphical Godot validation. The approved Idle source remains untouched.
