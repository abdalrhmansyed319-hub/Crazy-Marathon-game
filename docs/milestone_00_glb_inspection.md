# SUPER TOAST — Milestone 00: initial GLB inspection

**Status: initial data inspection only; animation production and visual validation are not complete.** No mesh, bone, bind pose, or weight data has been edited. The original downloaded file is `google_drive/super Toast character.glb`.

## Source and environment

- Source: the original Google Drive file supplied for this milestone, downloaded via the connected Drive account.
- SHA-256: `aa2a23b71ff071d0e652e4a7b20476fa05df0ef193c37d9f1ea8e1ef985ae424`; 11,464,860 bytes.
- glTF binary version 2; exporter identifies itself as `Khronos glTF Blender I/O v4.5.51`. This is the exporter version, **not** a project Godot version.
- The repository initially contains only a README, with no `project.godot`. No actual project Godot version can be established. Neither Blender nor Godot was available on the inspection PATH. No rendered, interactive, or engine import tests have been performed.

## Inventory

- One scene, one armature node, one skinned mesh node, one skin, **29 joint nodes**, and no animation clips.
- One mesh primitive: 47,374 vertices and 79,676 triangles. This is a potentially significant mobile budget; do not simplify the original without approval and profiling.
- One double-sided material with embedded base-color JPEG, normal PNG, and metallic-roughness PNG. Appearance has not been visually checked.
- The mesh has position, normal, UV, joint and weight attributes. There are no mesh morph targets or existing animation clips in this GLB. Thus no blend-shape blinking control is present; whether other plausible facial control exists needs a visual and deformation inspection. No dedicated facial joint is identifiable from names alone.
- Four joint influence slots per vertex. All 47,374 weight sums are approximately 1 (range 0.9999998–1.0000001), with no zero-sum vertices; all joint indices are in range. This is a numerical sanity check, **not** proof of good deformation.
- Position bounds in mesh space: X -0.6490 to 0.6490, Y approximately 0 to 1.7000, Z -0.3129 to 0.3129. glTF uses Y-up and metres by convention; the intended game scale and visual facing direction still need confirmation. The character geometry is about 1.7 glTF units tall in the exported rest geometry.

## Exact exported hierarchy

Joint names are generic. Indentation indicates parenting; mesh is a sibling of the root joint under `SmartRigArmature`.

```text
SmartRigArmature
├── Mesh_0 [skin: SmartRigArmature]
└── Bone_000
    └── Bone_001
        ├── Bone_005
        │   └── Bone_004
        │       └── Bone_003
        │           └── Bone_002
        │               ├── Bone_018
        │               │   └── Bone_017
        │               │       └── Bone_016
        │               ├── Bone_023
        │               │   └── Bone_022
        │               │       └── Bone_021
        │               │           └── Bone_020
        │               │               └── Bone_019
        │               └── Bone_028
        │                   └── Bone_027
        │                       └── Bone_026
        │                           └── Bone_025
        │                               └── Bone_024
        ├── Bone_010
        │   └── Bone_009
        │       └── Bone_008
        │           └── Bone_007
        │               └── Bone_006
        └── Bone_015
            └── Bone_014
                └── Bone_013
                    └── Bone_012
                        └── Bone_011
```

`Bone_000` is the root of the skin's joint hierarchy; `SmartRigArmature` is its non-joint parent. The skin contains inverse bind matrices for all 29 joints. Local rotations are nontrivial and differ across branches; do not treat their local axes as a standard humanoid rig or alter their rest pose merely to fit a template. Bone head positions below are derived by composing the GLB node transforms; they do not establish joint tails or safe rotation axes.

## Preliminary bone mapping — hypotheses, not a Godot retarget map

Roles below are inferred only from topology and rest-space positions, not from actual deformation or visual anatomy. Positive/negative X refers to model space, **not** verified character left/right. Confirm each joint by isolating its influence and rotating it in Blender before assigning a Godot `BoneMap` or authoring clips.

| Joint(s) in parent-to-child order | Preliminary role / head positions (X, Y, Z) |
|---|---|
| `Bone_000` → `Bone_001` | Root / possible pelvis, at (0.003, 0.554, 0.003) → (0.070, 0.554, -0.023) |
| `Bone_005` → `Bone_004` → `Bone_003` → `Bone_002` | Candidate central torso chain, heads near Y 0.634, 0.734, 0.847, 0.893; exact spine/chest roles unverified |
| `Bone_018` → `Bone_017` → `Bone_016` | Candidate upper body/head chain, heads near Y 0.973, 1.172, 1.444; neck/head roles unverified |
| `Bone_023` → `Bone_022` → `Bone_021` → `Bone_020` → `Bone_019` | Negative-X upper-limb candidate; heads progress from (-0.156, 0.953, -0.010) to (-0.561, 0.548, 0.017). Exact shoulder, upper arm, forearm, hand, and end assignments unverified |
| `Bone_028` → `Bone_027` → `Bone_026` → `Bone_025` → `Bone_024` | Positive-X upper-limb candidate; heads progress from (0.149, 0.966, -0.010) to (0.554, 0.541, 0.010). Exact anatomical assignments unverified |
| `Bone_010` → `Bone_009` → `Bone_008` → `Bone_007` → `Bone_006` | Positive-X lower-limb candidate, descending to ground vicinity. Hip, knee, ankle, foot, and end assignments unverified |
| `Bone_015` → `Bone_014` → `Bone_013` → `Bone_012` → `Bone_011` | Negative-X lower-limb candidate, descending to ground vicinity. Anatomical assignments unverified |

There are no obvious branching finger chains in the hierarchy. Independent finger articulation is therefore not evident; hands and feet may still rotate as whole regions, but the actual range and quality of articulation must be tested. The terminal joints are skin joints and have weighted vertices; they must not be discarded as mere end markers without further inspection.

## Skinning risk that requires visual investigation

Some apparently limb-related joints have unexpectedly broad influences. For example, `Bone_023` is the strongest influence for 8,338 vertices and `Bone_028` for 4,951; `Bone_017` is strongest for 7,695. Conversely `Bone_022`, `Bone_027`, `Bone_009`, `Bone_014`, `Bone_007`, and `Bone_012` each influence vertices but are not the strongest influence for any vertex. These counts alone do not show a defect or prove the inferred anatomy: inspect weight distributions spatially and rotate joints to see if the bread, face, limbs, and footwear deform appropriately. Numerical weight normalization does not establish acceptable elbow, knee, shoulder, or foot deformation.

## Remaining work and acceptance gates

1. Open the unchanged original in Blender; document visible rest pose, exact facing direction, local joint axes, bone lengths, surface appearance and any actual facial controls. Capture front, back, side and gameplay-camera views.
2. Inspect weights and controlled joint rotations for each inferred chain, especially shoulder/body influence and foot contact. Validate any Godot humanoid mapping against observed anatomy; do not assume Mixamo compatibility. Explain rig limitations before designing motion that relies on missing articulation.
3. Establish the actual Godot 4.x project version with the project owner before making a reusable integration scene. Import and verify appearance, skin, rest pose, skeleton, and materials in that version.
4. Author and review all requested animation clips in place, then configure AnimationPlayer, AnimationTree/state machine and a dedicated test scene. Validate transitions, looping, ground contact and deformations from multiple angles including the intended gameplay camera. None of these deliverables or tests has been completed yet.

This report is based on parsing the GLB JSON and binary accessors, not on a visual render, Blender evaluation, or Godot runtime test. No movement has been claimed to work.
