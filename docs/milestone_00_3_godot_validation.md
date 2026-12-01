# SUPER TOAST — Godot runtime idle validation

**Diagnostic prototype; not an approved animation.** This standalone test project uses no modeling application. No other animations have been started.

## What is in the project

- `godot/CharacterTest.tscn` is the main test scene. It has a floor, light, camera, status text and a reusable `CharacterBody3D` scene (`toast_character.tscn`).
- The visible character is imported from `godot/assets/toast_original.glb`, a **byte-identical copy** of `google_drive/super Toast character.glb`. Both SHA-256 hashes are `aa2a23b71ff071d0e652e4a7b20476fa05df0ef193c37d9f1ea8e1ef985ae424`.
- `godot/assets/toast_idle_prototype.glb` is a separate, generated GLB used only as an animation source. At runtime its scene is hidden; the script copies its imported animation onto the original character's skeleton after checking bone names, parents and rest transforms match. It constructs an `AnimationPlayer` library and an `AnimationTree` state machine for Idle. The original asset is not overwritten or edited.
- **I** restarts Idle; **N** stops the tree and restores the original imported bone poses; **1–4** select approximate side views. The collision capsule is disabled and the floor is visual only: this is not a movement/ground-contact physics test.
- The on-screen status shows setup failures found by the script. If a scene, script, engine import or rendering error prevents the scene from starting at all, see Godot's **Output** and **Debugger** panels; no in-game label can report errors before the scene loads.

## Actual validation performed

The official 4.7.2 release binary was not downloadable in this environment because its release-asset host was inaccessible. Instead, a **custom headless Linux Godot build from the 4.7.2-stable source tag**, with graphical backends disabled, was compiled and run. Its reported version is `4.7.2.stable.custom_build`; this is not the official Windows binary or a visual test.

| Question | Result and evidence |
|---|---|
| Does the GLB import successfully? | **Yes, headless:** the editor imported both GLBs and exited 0. It emitted two editor-theme warnings about a missing `<null>_color`; no GLB import error appeared. Prior Khronos validation reported zero errors and two source warnings: missing supplied tangents for normal mapping and a non-root skinned mesh. |
| Does the skeleton load correctly? | **Partially verified:** headless runtime loaded the scene with 29 bones. Prototype/original bone names, parent indices and local rest transforms matched in Godot. This does not confirm anatomical mapping, visual rest pose, or deformations. |
| Does the animation play? | **Yes, headless:** `AnimationTree` started Idle, and a test observed the selected bone pose change by about 0.0168 radians after 0.6 seconds. This checks actual runtime state, not a rendered image. |
| Are the correct bones moving? | The imported channel targets `Bone_017`; the smoke test saw its local rotation change while other bones' **local** poses remained unchanged at the sample time. Descendants can move in world space through inheritance. Whether this is anatomically appropriate is unknown. |
| Mesh deformation correct? | **Unverified visually.** Skin deformation, material appearance, proportions, face, hands and feet require graphical inspection. Source geometry/material/skin data were preserved in the original, but Godot's rendering and imports may differ. |
| Unexpected rotations or translations? | **Partially tested:** at one sample, the target bone's translation and the `CharacterBody3D` transform stayed unchanged, and no other local bone poses changed. This does not rule out all-frame or inherited motion issues. |
| Remains grounded? | **Unverified.** No visual contact check or physical ground collision test was performed. |
| Smooth loop? | Playback remained in Idle and wrapped after 2.6 seconds; source animation's first and last quaternion keys match. Visual smoothness, foot sliding and transition quality remain unverified. |

Headless commands used, from repository root (replace the executable with your Godot 4.7.2 binary):

```text
godot --headless --path godot --editor --import
godot --headless --path godot --script res://runtime_smoke.gd
godot --headless --path godot --quit-after 120
```

The smoke test and main-scene run exited 0. The smoke test verified runtime animation binding, a sampled target-joint rotation, neutral restore, no sampled root/target local translation and a time wrap. It is not a visual test.

## Windows test procedure

1. Install the standard **Godot 4.7.2** Windows editor from [godotengine.org/download](https://godotengine.org/download/) and confirm its version in the editor. Obtain the complete repository/workspace, including both GLB files in `godot/assets`. No other application is required.
2. In Godot Project Manager choose **Import**, select `godot/project.godot`, then **Import & Edit**. Wait for the two GLBs and embedded textures to import. If import fails, copy the messages from the Output and Debugger panels, along with your exact Godot version. On first import Godot may generate texture files and a `.godot` cache; don't modify the original GLB.
3. Press **F5**. The project is configured to run `CharacterTest.tscn`. The character should be in frame above a simple floor with an on-screen diagnostic status. **I** plays/restarts Idle; **N** restores neutral; **1–4** switch camera angles. An error status is a failure to investigate, not a pass. If nothing appears, inspect the Output/Debugger panel as well as the on-screen label.
4. From each angle compare Idle and Neutral, including the character's face, bread, butter, arms, legs, hands and shoes. Watch several loops at normal speed, and look for facial distortion, unexpected limbs or root movement, intersections, shoe movement and any mismatch against the original. The 1° diagnostic motion can be subtle. Camera angles are not identified as character front/back until the model's facing direction is visually confirmed.
5. Capture full-character screenshots from all four views in neutral and idle, and a short video covering multiple loops. Windows **Win + Shift + S** captures the screen; use a screen recorder for motion. Include the on-screen status and a clear view of the feet/floor. Note whether the entire character stays framed and whether any defects appear.
6. Share images/video, Godot version, and any Output/Debugger errors. If visual fidelity or ground contact is wrong, do not approve the rig or proceed to the other animations. This headless test does not substitute for the visual review or Android-device testing.

The earlier experimental report is historical; its statement that Godot could not be run reflects the previous milestone and is superseded by the headless results above.
