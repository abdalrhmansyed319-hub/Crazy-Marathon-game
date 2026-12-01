# Milestone 01.2 — experimental refinement, not approved

## Review and scope

The user-approved Idle asset is unchanged. Only the six existing experimental clips were edited; no animation names were added. `AnimationReview.tscn` provides one fixed camera and light setup for N neutral, I Idle, 1–6 walk, run, jump start, jump loop, landing and attack; pressing a key again restarts the clip. It is separate from the gameplay showcase. Review the actual moving character in graphical Godot 4.7.2; the available custom engine was headless, so **none of the revised clips has received graphical motion review or approval**. Numerical skinning and approximate CPU stills do not establish appealing motion or acceptable deformation. Camera, appearance, transitions and mobile behavior remain unverified graphically.

## Evidence and changes

Existing Godot rig inspection exposes 29 named joints and reversible axes. The original hierarchy, bind transforms, skin weights and +5° numerical probes are recorded in `docs/milestone_01_1_rig_probe.json`. Additional isolated ±15° X/Z CPU still probes suggest that 010→009→008→007 and 015→014→013→012 influence opposite legs/soles, and 023/021 and 028/026 influence opposite arms. The latter probes also noticeably deform the bread body: 023 and 028 have broad skin influence. These are mesh responses, not verified anatomical names or safe joint limits; sides, twists and other roles remain provisional. CPU rasterization and occlusion are not an animation review.

Walk/run now fit four leg-chain rotations per side to sampled heel/toe sole points for a 58% rearward stance and lifted swing, with opposite phases and corresponding counter-swing arm tracks. The solver works in source coordinates and has no runtime IK. No generated clip translates the root: the earlier vertical root lift was removed rather than masking deformation. Default controller speeds 0.144/0.259 units/s approximate the stance target under steady straight travel; they are intentionally conservative and not gameplay tuned. Acceleration, turning, blend intervals, terrain, interpolation and mesh outside the sampled sole invalidate any guarantee of contact or slip-free gameplay.

| Clip | Changes and actual status |
|---|---|
| walk | Rotation-only fitted leg cycle and paired arm motion; sampled contact improved numerically, but minimum foot-region Y is -0.001986 units. Silhouette, foot sliding, deformation and balance are not visually verified. |
| run | Same method with faster/larger target; sampled minimum Y -0.003139. The motion and speed may read as a fast walk rather than a run; no flight-phase or visual validation. |
| jump_start | Retimed anticipation and takeoff poses toward the controller's 0.16-second launch rather than the end of the 0.5-second clip; root lift removed. Actual perception and transition, including the 0.12-second blend, are unverified. Sampled minimum Y approximately zero. |
| jump_loop | Existing airborne placeholder retained with root-free rotation and equal endpoints. The airborne silhouette and rise/fall distinction remain unverified; no separate fall clip. |
| landing | Existing recovery poses retained, root lift removed; sampled minimum Y -0.000433. Recovery timing, contact and transition back to locomotion need visual review. |
| basic_attack | Increased opposing action/anticipation arm keys and removed the leg track that caused penetration; sampled minimum approximately zero. Silhouette and impact remain unverified; there is no damage system or impact event. |

## Technical results

- Sampled 30 Hz full near-ground mesh region: minima above, excluding airborne loop. The test records penetration rather than claiming clearance. It does not examine every in-between time or pose; negative values are known defects.
- For the solver's sampled sole points, 30 Hz target fit maximum Z error was 0.000018 walk / 0.000058 run; maximum steady-stance centroid velocity residual against the nominal controller speed was 0.000102 / 0.000358 units/s. These are **offline point-sample diagnostics**, not actual runtime foot-lock tests. Key endpoints are equal for all looping clips, but derivative continuity and visible loop seams are not proven.
- Preservation and source/Idle SHA checks, clip names, normalized quaternions, loop endpoints, root-free channels and numerical ground diagnostics: `test_core_motion.py` 4 passed; original pipeline 3 passed, rig probe 2 passed.
- glTF validator: 0 errors; 2 inherited warnings (generated tangent space and non-root skinned mesh).
- Custom Godot 4.7.2 headless import; review scene smoke (clip keys/neutral); controller smoke (movement, state, jump, attack, preview, reset); rig inspector and Idle runtime smoke passed. Headless tests verify data and behavior, not graphical quality.
- Original SHA-256 `aa2a23b71ff071d0e652e4a7b20476fa05df0ef193c37d9f1ea8e1ef985ae424`; approved Idle SHA-256 `e3b04742e7c32b9200fccd8ecd42bbe6a561de94742b1fa96bf1f3198e374bbc`. Experimental asset SHA-256 `17cbb9d8777479ab1bfaf89439f839d03eacb758be78eefcc446bfd33a115f6d`.

The remaining known penetration, possible broad body distortion, loop/transition quality, gait speed and review limitations block a production-quality or milestone-complete claim. Do not ship these as approved animations without actual moving, multi-angle graphical review and correction of defects.
