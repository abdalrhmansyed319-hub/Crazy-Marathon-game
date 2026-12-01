# SUPER TOAST — Blender-free rig inspection and idle prototype

This document supersedes older Blender-based instructions for the current workflow. **Milestone 00 is not complete.** This is a diagnostic asset and untested Godot integration, not an approved or polished animation.

## What was actually done

- Parsed the original GLB with the Python standard library. Full joint-local TRS, joint parents/children, inverse bind matrices (glTF column-major), mesh/skin definitions, per-joint weight statistics, materials, images and original animation channels are recorded in [`toast_gltf_inspection.json`](toast_gltf_inspection.json). There is one skin with 29 joints, one skinned primitive and no original animation channels. The glTF Y-up coordinate space is distinct from engine conventions.
- The original SHA-256 is `aa2a23b71ff071d0e652e4a7b20476fa05df0ef193c37d9f1ea8e1ef985ae424`. Each of 47,374 vertices has a positive weight sum; sums range approximately 0.9999998–1.0000001, and joint indices are within the 29-joint skin. These are data checks, not deformation tests.
- Generated `godot/assets/toast_idle_prototype.glb` as a **separate** file. Its original binary chunk remains an exact prefix, and the original nodes, skin, mesh, materials, images, textures, buffer views and accessors remain unchanged. Only new animation data and the buffer length are added. The original file was not overwritten.
- Ran three Python data tests covering the original hash and preserved data, normalized weights, clip binding, time ordering, quaternion normalization and identical loop endpoints. All passed.
- Ran Khronos `gltf-validator` against original and prototype: each reported **zero errors and two warnings**. Both warnings pre-existed in the source: a normal-mapped material has no supplied tangents (runtime-generated tangent spaces may differ), and the skinned mesh node is not a scene root (parent transforms do not affect a skinned mesh as ordinary node transforms would). Verify appearance and skin transforms in the target engine; these warnings are not proof of a defect or of correct rendering.

### Status by stage

| Stage | Status |
|---|---|
| Generated | Yes: one experimental glTF animation, `idle_prototype`, in a separate GLB. |
| Imported into Godot | Not yet. |
| Successfully loaded in Godot | Not yet. |
| Visually inspected | No. |
| Runtime tested | No. |

No Godot executable was installed in this environment. A download attempt for the official 4.7.2 Linux release could not reach GitHub's release-asset host; therefore neither the project nor scene or scripts have been validated in Godot. The standalone project targets Godot 4.7, not a previously existing game project. Earlier reports mentioning another tool describe historical investigation only and are not part of this workflow.

## Skeleton analysis and limitations

`Bone_000` is the root joint (under the non-joint armature node). The branching structure and joint locations suggest a central chain, two upper and two lower limb-like branches, as described in the prior GLB data report; **none is a confirmed anatomical mapping**. Character-facing direction, anatomical left/right, joint axes, safe ranges, and which joints drive the face, arms, knees, hands and feet remain unknown. No mapping should be used for retargeting until isolated joint perturbations are visually inspected and correlated with spatial weight influence. Bone names are generic; no Mixamo compatibility is assumed.

There are no morph targets or obvious branching finger chains. Independent finger or blink articulation cannot be assumed. All joints have some influence but numerical weights cannot establish whether elbows, knees, shoulders, face, butter, feet or bread deform acceptably. Broad influence around candidate shoulder/body joints warrants particular review. Thus the hierarchy suggests that some limb motion may be possible, but support for the requested walk, run, jumps, punches and kicks is **not yet established**. We have not evaluated foot contact, topology at joints, safe angles, material fidelity or mobile performance. The 79,676-triangle mesh and double-sided material need device profiling; the original must not be simplified without approval.

## Prototype design and generation choice

The reproducible Python writer appends glTF animation accessors to the original binary and adds a single rotation channel targeting existing joint `Bone_017`. The joint was selected because it is an interior weighted joint, **not** because its anatomical role is known. A ±1° local-X sinusoidal offset is composed with its existing rest quaternion; 73 samples at 30 Hz span 2.4 seconds with matching endpoints. It contains no root translation or root rotation channel. The small amplitude reduces risk but does **not** guarantee good deformation, foot contact, a visible breathing motion or an appealing idle. glTF itself does not define loop playback; the proposed Godot script sets loop mode. If visual testing reveals undesirable influence, do not ship it: revise or replace the channel only after identifying the skeleton.

This combination was chosen because it preserves the actual skin, uses standard glTF channels and has no dependency on a modeling application. Directly animating confirmed original joints avoids premature humanoid retargeting; more complex clips should be authored only after an evidence-based mapping and deformation review. A future Godot `AnimationTree` can blend approved clips; no invented humanoid assignments are required for this prototype.

Rebuild (Python 3; from the repository root):

```powershell
python tools/gltf/toast_pipeline.py --source "google_drive/super Toast character.glb" --output godot/assets/toast_idle_prototype.glb --report docs/toast_gltf_inspection.json
python tools/gltf/test_toast_pipeline.py
```

The writer requires the expected original hash and refuses output/report paths equal to the source; it overwrites the specified generated output/report if they already exist. Tests validate data, not visual or engine behavior. The two 11 MB GLBs remain separate; do not substitute one for the other.

## Proposed Godot integration

The self-contained `godot/` project includes `toast_character.tscn` (`CharacterBody3D`, collision shape, visual GLB instance, `AnimationTree`) and `toast_animation_test.tscn` (lighting, floor, four camera angles). The imported GLB is expected to provide `Skeleton3D` and `AnimationPlayer`. The character script looks those nodes up and builds an `AnimationNodeStateMachine` with an `Idle` state; it sets the imported animation to loop, then requests playback. If the import or clip name differs, the script is intended to show an error rather than silently use a different asset. This has **not been executed**; the exact Godot import structure, script API, state-machine setup, and clip binding still need verification. The capsule is placeholder test geometry, not approved gameplay collision. There is no movement controller, combat, jump, or additional animation state.

## Windows testing instructions (no modeling application required)

1. Obtain a standard Godot **4.7.x** Windows editor executable from [godotengine.org/download](https://godotengine.org/download/). Use the version appropriate for your system. This repository did not contain a Godot project; `godot/` is a new standalone test project, not your game's existing project.
2. Download or copy the entire repository, including `godot/assets/toast_idle_prototype.glb`. Do not replace it with the unanimated original for this test. Start Godot, choose **Import** in the Project Manager, select `godot/project.godot`, then **Import & Edit**. Let asset import finish. Note any import warnings and the exact Godot version.
3. Press **F5** to run the test scene. The intended display is a character, ground, and a status label. Press **1**, **2**, **3**, **4** to inspect from four approximate sides. None is guaranteed to be the character's front or the final gameplay camera. If the scene fails to import/load or reports an error, capture the full Output/Debugger messages; do not assume the prototype is running.
4. Check that the label identifies the clip and 29 bones. In the editor, inspect the imported scene's skeleton and AnimationPlayer and verify the clip's track targets `Bone_017`. Watch several cycles from all four angles, plus a behind-and-above gameplay-like view if you adjust the editor camera. Compare appearance against the original. Examine bread and butter, face, shoulders, hands, shoes, feet/ground and loop seam. Record if motion is too subtle, visually odd, causes tearing, sliding, texture differences, or disappears entirely. The status message alone does not prove animation is visually correct.
5. Share the Godot version, import/runtime logs, screenshots and preferably short video clips from the views. Record whether the character and textures loaded, whether the bone count and clip were found, and what actually moved. Check whether local paths in logs contain sensitive information before sharing.

## Remaining gates

- Confirm original appearance and import, joint mapping, local axes and deformation visually with Godot or another programmatic non-modeling viewer; develop safe isolated joint tests and weight visualization.
- Validate the prototype in Godot and decide whether it is usable; replace it if the motion is unsuitable. Tune contacts, timing and actual artistic appeal.
- Design and produce the other nine requested initial animations only after rig review, then verify transitions and in-place movement.
- Test real runtime integration and performance on target Android devices. No success at any of those stages is claimed here.
