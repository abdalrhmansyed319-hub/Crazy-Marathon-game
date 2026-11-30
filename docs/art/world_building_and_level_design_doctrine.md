# World-Building and Level Design Doctrine

**Status:** Proposed studio standard<br>
**Authority:** `STUDIO_CHARTER.md` and `docs/systems/gameplay_programming_doctrine.md`<br>
**Scope:** How Paceforge plans, blocks out, builds, lights, tells stories through, and optimizes 3D spaces. This document defines production rules and templates only; it does not create a specific world, level, or asset.

## Doctrine first

A level is a playable sequence of decisions, not a set of screenshots. Every space must communicate where the player can go, why it matters, and what can happen there. The playable route, collision, landmarks, and performance envelope are designed before decoration. Art may clarify a route; it may not conceal a broken one.

A rule in this document is accepted only if a designer or reviewer can verify it in a map, scene, capture, profiler, or playtest record. “Looks right” without a stated check is not a production gate.

### Non-negotiable world rules

1. **Plan before editor work.** An approved LDD, scaled paper map, and route/sightline plan are entry gates for greybox work.
2. **Blockout proves play.** The level passes blind navigation, movement-envelope, pacing, and collision checks in greybox before art replaces it.
3. **Space follows the motor.** All dimensions use the 1 m = 1 Godot unit scale and the tested `CharacterMotor` profile. A visual jump is not a valid jump until the motor test proves it.
4. **Guidance is in the world.** Critical routes use landmark, silhouette, shape, light, and/or sound cues. Color alone and UI arrows alone never carry critical navigation.
5. **Every placed detail has a job.** It guides, frames, enables play, supports a story, or is removed. Clutter that narrows clearance or competes with a landmark is a defect.
6. **Lighting and geometry are budgeted.** Forward+ is the default; static world detail is baked or instanced where appropriate; every room is checked in the named reference build.
7. **A room has a story.** Its LDD answers “who was here, what happened, and what visible evidence proves it?”
8. **Changes return to the right gate.** A route/clearance change after playtest returns to blockout and playtest. A visual or lighting change that obscures guidance reopens readability QA. Optimization lock is real; reopening it requires a new measured pass.

## 1. Level-design workflow and stage gates

No stage exits on elapsed time or screenshot approval alone. Each gate produces reviewable evidence. If an exit gate fails, the work stays in the current stage or returns to its named earlier stage.

| Stage | Entry criteria | Work and required evidence | Exit criteria |
|---|---|---|---|
| **1. Concept** | An approved project/feature brief identifies the intended player experience and target platform. | One-page level pitch: level role in the larger pacing arc; primary player verb; objective and stakes; intended emotion; unique spatial idea; known mechanics; target duration; platform/performance constraints; success/failure/retry. Include one measurable design hypothesis (for example, “first-time players find the exit without a map”). | Design lead accepts the pitch; the core verb and objective fit the game; no untested mechanic or platform assumption is hidden. The LDD owner, intended duration, player profile, and test hypothesis are named. |
| **2. Paper map** | Concept approved. The current `CharacterMotor` traversal envelope is available or explicitly marked as a dependency. | Top-down map with scale bar and north/forward convention; room/space IDs; dimensions and elevations; entry/exit/checkpoints; critical and optional routes; locks/gates; jump/step requirements; encounter and rest beats; landmark hierarchy; sightlines from decision points; intended occlusion/reveal points. Add a beat sheet with space types and intensity score. | A reviewer can trace the critical path with a finger from spawn to exit; every branch rejoins or has a documented destination; every required jump/door/corridor is dimensioned; every decision point has a next cue; an independent designer can explain the intended route without an oral briefing. Map is approved before scene work. |
| **3. Greybox / blockout** | Paper map approved; standard movement test envelope recorded; relevant level rules and layer assignments specified. | Build with simple, collision-correct geometry and scale references. Use greybox colors only to identify route class, hazard, and interactable placeholder. Add playable start/end, checkpoints, test targets, cover, ramps/stairs, jump pads, and room exits. No final props, lighting tricks, decals, or expensive materials. | Every route is traversable or intentionally blocked; doors, jump gaps, cover, and sightlines meet the metric table; no fall-through, softlock, unintended shortcut, or collision ambiguity; blockout checklist is 100% complete; scene imports/runs under the pinned engine. No unresolved spatial decision is handed to art. |
| **4. Playtest pass** | Functional blockout and a test build with the current motor/camera/input. | Run a no-HUD, no-verbal-coaching test with at least **5 first-time players**. Record completion time, wrong turns, hesitation at junctions, failed mandatory jumps, deaths, skipped/hidden story beats, and post-beat intensity ratings. Test the intended route and at least one optional route. | At least **4/5** identify the critical route at each major decision point within **10 seconds**; at least **4/5** complete each mandatory movement challenge within **3 attempts**; no player can softlock; median completion time is within **±20%** of the LDD target; every unplanned pause over **5 seconds** and every wrong turn has a recorded cause and disposition. Any failure returns to blockout, not an art workaround. |
| **5. Art pass** | Playtest gate passed and route/topology are locked. Source/export/import pipeline and kit manifest exist for selected assets. | Replace blockout pieces with approved modular kit and final assets. Preserve playable clearances, collision, routes, camera sightlines, jump distances, and cover. Add only documented story clusters and set dressing. Record kit variants and any bespoke exception. | All key spaces use approved dimensions/pivots/material rules; collision remains equivalent to blockout; required landmarks and interactables keep their silhouette and contrast; no clearance shrinks below the metric table; source and runtime assets resolve through the Charter pipeline. Any changed critical route reopens stages 3–4. |
| **6. Lighting pass** | Art pass imported and material palette/UV/lightmap readiness reviewed. | Establish the level's sun/moon, environment fill, key/fill/rim hierarchy, baked/dynamic split, fog decision, shadow range, quality-tier behavior, and lightmap density. Review the critical route in grayscale and at the lowest supported quality tier. Capture worst-view GPU data. | Players can distinguish walkable path, hazards, cover, interactables, and landmark hierarchy without UI; no required geometry disappears in shadow/fog; one key light and local shadow budgets are respected; static lightmap seams are accepted; level meets the lighting GPU budget. No new route or mechanic enters at this stage. |
| **7. Polish** | Lighting pass approved; all rooms have story answers and route cues. | Add audio landmarks, minimal decals, readable VFX, transition timing, collision polish, checkpoints, and story evidence. Check accessibility, localization-safe geometry, camera framing, and reset/death flows. Close or disposition the bug list. | LDD acceptance checks pass in a full playthrough; all remaining issues have severity/owner and none block release; story evidence is readable; no placeholder is unapproved; performance is within the project budget before the final lock. New space or route features return to earlier gates. |
| **8. Optimization lock** | Content, art, light, and polish gates passed; release-like build and benchmark route are stable. | Run the named reference hardware/build for at least **5 minutes** through the worst view and stress encounter. Capture P50/P95/P99 frame time, CPU/GPU, draw calls, geometry, physics, memory, texture/lighting, LOD and occlusion behavior. Test minimum supported quality settings and target exports. | Meet the Charter: P95 frame ≤**13.3 ms** engineering target, hard release gate ≤**16.67 ms**, P99 ≤**25 ms**, CPU P95 ≤**8 ms**, GPU P95 ≤**12 ms**. Room budgets below pass; no repeated >**33 ms** hitch; no broken LOD/occlusion or missing collision. After lock, any content change that affects geometry, visibility, light, collision, or assets reopens the affected gate and requires a new capture. |

### Stage transition rules

- A change to critical route, room dimensions, jump/step/cover geometry, or sightline after stage 4 returns to stage 3 and repeats the affected blind-playtest checks.
- An art asset that changes silhouette, collision, or occlusion is reviewed as a geometry change, not a harmless material swap.
- A fog, shadow, color-grade, or light change that masks a cue reopens readability QA.
- Optimization is not a final cleanup bucket. Each art/lighting change is profiled at its stage; stage 8 confirms the whole level.

## 2. Metric-driven human-scale standard

All measurements use meters, right-handed Y-up, Godot/glTF conventions, and the project `CharacterMotor` profile. The table is the default for human-scale actors. A non-human-scale game may apply one named scale profile, then rerun every clearance and traversal test; mixed unrecorded scale factors are prohibited.

| Feature | Studio default | Verification rule |
|---|---:|---|
| Standing human/player reference | Capsule height **1.80 m**, radius **0.35 m**, standing eye/camera height **1.60 m** above the walking surface. | Place the approved scale mannequin in every kit validation scene; compare camera and collision, not only rendered mesh. |
| Crouched reference | Capsule height **1.20 m**, crouched eye/camera height **1.10 m**. | Stand/crouch under every minimum-clearance opening; verify capsule bottom remains on the floor and stand-up is blocked by ceiling collision. |
| Standard clear doorway | **1.20 m wide × 2.20 m high**; clear width is measured between final collision surfaces, not trim. | Pass the player capsule through at walking and sprint speed with camera/collision enabled. Door leaves, handles, and props do not intrude into the clearance. |
| Combat/large-prop doorway | **1.50 m wide × 2.40 m high**. | Verify two-way sightline and any carried/escorted object fits its declared envelope. |
| Intentional squeeze opening | Minimum **0.90 m wide × 2.00 m high**, one-way and explicitly authored as a squeeze. | Mark it in the LDD; verify no mandatory combat, passing, or crouch-stand action occurs inside it. No accidental sub-0.90 m pinch. |
| Standard clear corridor | **2.00 m** unobstructed width; ceiling **2.70 m** minimum. | Measure at the narrowest point after props, collision, and door swing are included. Check the player camera and turn radius. |
| Combat / passing corridor | **3.00 m** clear width; ceiling **3.00 m** minimum. | Two actors can pass without collision or camera pinning; combat cover and sightlines are testable from both directions. |
| Intentional narrow passage | **1.50 m** clear width; maximum uninterrupted length **5.00 m** before a decision, widening, or clear exit. | LDD labels the squeeze. Blind playtest confirms it reads as intentional, not a collision mistake. |
| Ordinary stair | Riser **0.16 m**; tread **0.30 m**; repeated riser variation ≤**0.01 m**. | Walk and sprint ascent/descent test; no collision snag or visual/collision mismatch. Use a stair scene for repeated steps. |
| Walkable single step | ≤**0.20 m** without custom step handling. Optional approved `StepResolver` cap: **0.25 m**. | Test from both directions with the production collision shape. Above the cap, use ramp/stair/jump or mark as non-walkable. |
| Ordinary ramp | **0–15°**. Deliberate steep route: **>15–25°** with visual cue. | Check at the actual floor angle setting. Above **25°** is not an unmarked route; >**40°** is not a normal walkable floor unless a movement spec proves otherwise. |
| Low/peek cover | Top at **0.90 m**. | Standing view can read over it; crouch behavior and projectile/visibility rules are tested separately. Do not label it full concealment. |
| Crouch-conceal cover | Top at **1.25 m**. | A crouched reference capsule and eye point are fully hidden from the defined enemy eye height at the intended angle; verify in a sightline test. |
| Full-height cover | Top at **1.90 m** or greater. | Blocks the authored sightline from standing eye height; doorways and flanks remain intentional. |
| Primary walking route | **1.50 m** clear width minimum; **2.00 m** for sprinting/two-way traffic. | The full collision path stays clear after final dressing. Decorative props never consume the measured width. |

### Jump and fall envelope

Jump reach depends on the shipped motor, input latency, and landing width; it cannot be set by an artist's guess. Every project keeps a `TraversalTest` with **1.0, 1.5, 2.0, 2.5, and 3.0 m** horizontal gaps and **0.25 m** rise increments. Run it with the pinned `PlayerMovementProfile`, 60 Hz physics, standard camera, and a **2.0 m** marked run-up. Record the longest horizontal gap and vertical rise each completed in at least **9 of 10** attempts as `D90` and `H90`.

- Mandatory jumps: gap ≤**0.70 × D90** and rise ≤**0.70 × H90**.
- Optional skill jumps: gap/rise ≤**0.85 × D90/H90** and have a safe retry or recovery route.
- No progression-critical jump exceeds those limits. Anything closer to the measured limit is an explicit design exception with a checkpoint/fail-recovery rationale and blind-playtest evidence.
- Landing pads for required jumps provide at least **1.50 m** clear width along the landing axis unless the motor test proves a smaller target has ≥9/10 success and the LDD calls it out.
- Any change to jump speed, gravity, air control, camera, input buffering, or collision shape invalidates the recorded envelope until the test is rerun.

## 3. Modular kit philosophy

### Grid and snapping

- **Primary structural grid:** **1.00 m**.
- **Secondary snap grid:** **0.50 m** for door centers, half-widths, trim, and common offsets.
- **Detail grid:** **0.25 m** only for non-structural attachments, handrails, and set dressing. Structural seams may not rely on 0.25 m offsets.
- Every structural dimension is a multiple of 0.50 m; standard room bays and long spans use 1.00 m increments. Rotate structural pieces in **90°** increments unless the piece is a specifically authored ramp/curve.
- Do not scale imported kit instances in a level to make them fit. Use the correct kit variant or submit a new piece. Negative scale and mirrored geometry are not kit variants.
- Snapping is tested in a kit validation scene: place two copies of every mating edge/corner/opening, inspect seams at grazing light, and run collision through the join. No visible gap, collision lip, duplicate surface, or light leak is allowed on a standard join.

### Standard kit dimensions and taxonomy

The standard structural bay is **4.00 m wide × 3.00 m high**. Smaller and larger pieces remain grid multiples. A kit must contain compatible mating pieces, not only attractive hero modules.

| Family | Required piece types | Common dimensions / rule |
|---|---|---|
| Floors/ceilings | Square tile, edge tile, transition tile, opening/cap, ceiling panel. | **2×2 m** and **4×4 m** modules; openings have explicit collision and trim variants. |
| Walls | Straight solid, window, doorway, inner/outer corner, end cap, T-junction, cross-junction, pillar/column. | Width **1, 2, or 4 m**, height **3 m** by default, thickness documented in the manifest. Use openings that match the metric door table. |
| Transitions | Stairs, ramps, step/ledge, bridge, catwalk, rail, lift/height change. | Widths in **0.5 m** increments; rise, run, railing, collision and motor-limit values stated in the LDD. |
| Cover/encounter pieces | Low, crouch-conceal, full-height cover; flankable divider; arena entry/exit. | Top heights match the cover table; each cover piece records whether it blocks sight, projectiles, both, or neither. |
| Trim/structural detail | Base trim, corner trim, cap, beam, support, reveal, window/door frame. | Trim lengths in **0.5 m** increments. Trim may hide a designed seam but may not hide a collision mismatch. |
| Props | Functional, story, and dressing props, separately tagged. | Each prop has an interaction/collision need, ground/attachment pivot, material slots, LOD and budget class. |
| Decals | Wear, signage symbols, impact, leak, dirt/water, narrative evidence. | Authored as separate, budgeted decal assets; never used to fake required collision or core silhouette. |

### Pivots, axes, and asset names

- World convention remains Charter-locked: 1 unit = 1 m; right-handed Y-up; camera forward −Z; glTF oriented model front +Z. The DCC exporter converts axes once.
- **Floor modules:** pivot at the center of the finished top/walking plane; extents are symmetric on local X/Z. Floor top is at the documented grid elevation. **Ceiling modules:** pivot at the center of the finished underside plane, using the same X/Z extents and grid alignment.
- **Wall modules:** pivot at the center of the bottom face; wall length runs along local +X, height along +Y, thickness is centered on local Z. Rotate by 90° around Y to orient the wall along Z. Model front/surface face is explicitly marked; do not repair an import with per-instance rotation.
- **Corners/intersections:** pivot at the floor-plane grid intersection used by the map. Every connection face has a named snap locator.
- **Props:** pivot at the ground-contact center or the authored attachment point (hinge, handle, socket, wall mount). The pivot name and intended transform are in the manifest; no unexplained origin at mesh center for a mounted prop.
- **Snap locators:** use stable names such as `SOCKET_END_A`, `SOCKET_END_B`, `SOCKET_TOP`, `SOCKET_FLOOR`, and `SOCKET_WALL`. They are authoring/import metadata, not decorative meshes.
- **Model names:** `kit_<set>_<family>_<form>_<size>_<variant>.gltf`, all lowercase `snake_case`. Examples: `kit_service_wall_straight_4x3m_a.gltf`, `kit_service_floor_tile_2x2m_a.gltf`, `kit_service_corner_inner_2x3m_a.gltf`. LOD files append `_lod1`, `_lod2`; collision exports append `_collision`. `a/b/c` means a real shape variant, not an undocumented “final” version.
- Each kit package includes a `README.md` and a text `KitManifest` (typed Resource or validated table) with kit ID, grid, dimensions, pivot, snap locators, collision policy, material slots, lightmap UV status, LOD thresholds, triangle budget, ownership, source path, and approved variants.

### Keeping a kit consistent across the world

- A kit has one approved scale mannequin, material/roughness palette, texel-density target, bevel language, trim vocabulary, collision policy, and lightmap/LOD policy. Record them once in the manifest and kit validation scene.
- Reuse the same `StandardMaterial3D` Resources and texture sets across pieces. Do not make a new material for every wall instance or recolor pieces ad hoc in a level.
- A new piece is accepted only after it snaps against the existing floor, wall, corner, and opening test set; matches camera-scale references; and passes the same collision/lighting/LOD inspection.
- World-specific variants preserve base dimensions, pivots, snap sockets, and material slots. Any change that breaks a mating face increments the kit contract and triggers a full snap-scene validation.
- Editable DCC files remain in `source_assets/`; Godot receives approved glTF 2.0 and runtime maps in `game/assets/`. Track binaries with Git LFS and commit reviewed import metadata, as required by the Charter.

## 4. Readability and guidance without UI

### Landmark hierarchy

Every major segment defines three levels of visual information:

1. **Primary landmark / weenie:** the long-range destination or dominant objective that motivates movement. One primary landmark per major vista. Its silhouette and value contrast survive fog, common backgrounds, and the lowest supported quality tier.
2. **Secondary landmark:** the next route stage, entrance, or large contextual clue. Use no more than **two** competing secondary landmarks in a single decision view.
3. **Local cue:** the near-term door, light, shape, sound, material transition, or safe path edge that resolves the next turn. A player is never asked to infer a hidden route from a distant landmark alone.

**Check:** At every critical junction, stand on the approach mark and record the player-camera view. The required branch has a visible cue, or a documented sound/shape cue, before the player commits. If the next leg is intentionally hidden, its reveal point and intermediate cue are annotated in the map. In blind tests, ≥4/5 first-time players choose the intended branch within 10 seconds.

### Contrast, color, silhouette, and affordance

- In a single view, keep one dominant route/goal attractor. A reviewer counts high-contrast focal elements in the entry screenshot; more than three competing focal elements require reduction or hierarchy evidence.
- Critical path, hazards, cover, exits, and interactables differ from their immediate background by silhouette, value, material response, or motion. **Color is never the only signal.** Run a grayscale capture and a color-vision simulation; required geometry and path cues remain distinguishable in both.
- Navigation colors are limited to **three semantic roles per world palette**, documented in the LDD/style guide. Each role is reinforced by shape, placement, light, or sound; colors do not change meaning between rooms.
- Interactable affordance is consistent: the object has a readable approach side, interaction volume is not hidden inside unrelated collision, and state change is observable through animation, light, sound, or material state. A text prompt may confirm intent but cannot be the only reason the player knows what is usable.
- Preserve a clean silhouette around player-sized passages, jump edges, cover tops, and landmarks. Set dressing must not merge a safe ledge with a hazard edge at the camera angle used for play.
- Critical route edges and the first landing surface remain visible at the quality tier that has the lowest shadow/fog detail. Lighting cannot be the sole way to distinguish walkable from non-walkable surfaces.

### Teach mechanics through space

Use the four-beat pattern **Show → Invite → Confirm → Combine**:

- **Show:** present the mechanic in a safe, unmistakable composition. The player can observe the affordance without text or threat.
- **Invite:** place a low-cost opportunity to try it, with an obvious success surface or response.
- **Confirm:** show a measurable world response that confirms the action worked (door opens, route lights, target changes state).
- **Combine:** only after a safe isolated example, combine the mechanic with a second known demand.

The LDD identifies the four spaces/beats and the expected observation. A first-time playtest records whether the tester performs the intended action without a verbal hint. Failure returns the sequence to blockout; adding an instruction panel is not the default fix.

## 5. Pacing architecture

### Space types and intensity

Every space has one primary type in its LDD. Hybrid spaces name a primary and secondary type so their intent remains testable.

| Type | Primary job | Required check |
|---|---|---|
| **Arena** | A readable bounded combat/competition problem with entry, exit, cover, flanks, and sightlines. | Mark all entries/exits, primary threat lanes, at least two viable player positions/routes, and cover state. No high-threat spawn is hidden behind a mandatory blind camera turn. |
| **Traversal** | Movement rhythm, obstacle sequencing, and spatial flow. | Mark takeoff/landing surfaces, clearances, recovery/fall state, and the next visual cue. Required jumps stay within the measured motor envelope. |
| **Discovery** | Reveal a destination, shortcut, view, optional reward, or environmental story. | Identify the reveal point, primary landmark, evidence cluster, and whether the player can safely stop and inspect. |
| **Rest/narrative** | Lower demand, clarify stakes, support observation/recovery, or communicate history. | No mandatory precision challenge or uninterruptible reading task under active high threat. Preserve a clear route onward. |

Rate each beat from **0–5** in the beat sheet: 0 = safe recovery; 1 = orientation/low demand; 2 = standard traversal/discovery; 3 = combined or sustained challenge; 4 = major encounter/set piece; 5 = climax/boss/irreversible high-pressure event. The score is assigned before playtest and checked against tester-reported intensity after each major beat.

### Default rhythm constraints

- Plot an intensity curve against distance or target minutes in the LDD. Each rise, peak, and recovery has a named space and design reason.
- Do not schedule more than **two consecutive beats at intensity 4–5** without a written gauntlet rationale and a recovery option. A recovery/discovery beat of intensity **0–1** follows every planned peak pair.
- Teach a new movement/interaction mechanic at intensity **≤1** before the first beat where it is required at intensity **3+**.
- A critical combat encounter is not immediately followed by another critical encounter by default; insert traversal, discovery, or rest that changes the player's attention and lets feedback resolve. If the intent is a continuous gauntlet, label it and measure fatigue/failure rates in playtest.
- Narrative content that requires reading or close inspection is placed in a safe/rest space or delivered in interruptible form. Do not put mandatory reading over a precision jump, active combat, or an unpausable threat.
- Optional exploration branches rejoin at a mapped point or have a documented terminal reward. The critical route never requires unmarked backtracking through more than one completed space.

**Check:** Compare the planned intensity curve with the playtest log. If two consecutive spaces are rated ≥4 by a majority of testers where the LDD predicted <4, or median intensity differs by more than **2 points**, revise the sequence rather than retitling the spaces.

## 6. Lighting and atmosphere doctrine

### World light hierarchy: key, fill, rim

“Three-point lighting” is a reasoning model for the world, not three dynamic shadowed lights attached to every object.

- **Key:** one motivated primary source establishes direction, time, and form. Outdoors, that is one `DirectionalLight3D` sun or moon per level. Do not run two competing shadow-casting suns. Indoors, the key is the motivated practical/window source or baked directional light.
- **Fill:** skylight, WorldEnvironment ambient, baked indirect light, and broad non-shadowing sources preserve readable values in shadow. Fill prevents a gameplay silhouette from collapsing; it does not erase the key direction.
- **Rim/separation:** contrast against the background, a selective edge source, or motivated bounce separates a landmark/character silhouette. Rim is applied to focal compositions, not indiscriminately to every prop. Do not use an unmotivated rim to outline an otherwise unclear route.

### Setup and measurable readability

- Each level owns one reviewed `WorldEnvironment`/sky/exposure setup and one sun/moon direction. Record color temperature/palette, exposure, shadow distance, ambient/fill, GI approach, and quality-tier fallbacks in the LDD. Lightmap texel density defaults to **16 texels/m** for general static surfaces and **32 texels/m** for player-close focal surfaces; **64 texels/m** requires a visible bake-quality defect and a memory capture. Adjacent pieces share density unless the seam is hidden by a documented boundary.
- Use a **2:1 to 4:1** key-to-fill luminance relationship on the focal surface as the starting world-lighting range; verify the actual output with a calibrated grayscale capture, not inspector energy numbers alone.
- On a 1080p grayscale capture, sample the critical object/route and its immediate background in linearized, normalized luminance (0–1): require an absolute difference of at least **0.15**, or a continuous, traceable silhouette edge across at least **80%** of the visible contour at both 1080p and 720p. If neither passes, change composition/material/light before adding a glowing outline.
- Critical geometry remains readable with shadows disabled and with the minimum supported quality tier. Use this as a diagnostic pass, not as a demand that final art work without lighting.
- Shadows serve shape, grounding, and threat readability. Their cascade/range ends before irrelevant distant geometry; a shadow map is not an excuse to light every object dynamically.

### Baked versus dynamic lighting

| Content condition | Default decision | Verification |
|---|---|---|
| Fixed static interior or fixed-time exterior | Bake static world lighting with `LightmapGI`; use approved lightmap UVs and shared texel density. Dynamic actors receive only the required runtime key/direct light and contact shadow. | Inspect seams, dark/light leaks, moving actor response, bake time, texture memory, and worst-view GPU capture. |
| Moving gameplay light, destructible geometry, or changing day/night | Use dynamic lighting only for the elements that must react. Any real-time GI method is an exception and must meet the same measured lighting budget. | A/B capture with the feature on/off; confirm animated geometry and characters remain lit correctly at the lowest quality tier. |
| Small practical bulbs or decoration | Bake or use non-shadowing local light; emissive material is not itself a light source. | Verify no light/shadow pass explosion and no blown-out path cue. |
| Dynamic local shadow light | Only for a gameplay-relevant moving/interactive source. Maximum **two shadow-casting local lights** may affect the player camera at once, in addition to the single sun/moon key. | Count in the worst view and profile shadow cost; remove/disable excess sources. |

Do not layer LightmapGI, real-time GI, many shadowed local lights, and fog simply because each is individually attractive. Choose one static-world solution and the smallest dynamic supplement that expresses play.

### Volumetric fog and god rays

- Volumetric fog is **off by default**. Enable it only when it improves depth, scale, or a specific sightline reveal. Fog may not hide a floor edge, hazard, exit, cover silhouette, or required landmark within the critical traversal range.
- God rays are a motivated consequence of the sun/moon and visible atmosphere, not a permanent screen filter. Use occlusion geometry and one focal direction; never put the strongest rays across an aiming/route-reading surface.
- Fog and god-ray A/B cost may not exceed **0.75 ms GPU P95** in the approved worst-view capture. The complete environment-lighting budget (GI, shadowing, volumetric effects) is **3.0 ms GPU P95** on reference hardware. If either is exceeded, first reduce fog/quality/range, shadowed local lights, or dynamic GI; do not trade away the global 60 FPS gate.
- Every atmospheric effect has a low-quality fallback and is checked with grayscale and contrast tests. No world relies on volume density to hide missing geometry or poor composition.

### “Expensive” appearance at fixed cost

Prioritize large-scale composition, material response, baked indirect light, silhouette layering, shared shader/material resources, and selective focal effects. Use emissive surfaces for readable color without pretending they illuminate the whole scene; use decals for local evidence rather than wall-to-wall noise. Bake static work, reserve dynamic shadows for moving/important subjects, and profile one representative view before multiplying a light or effect across a kit.

## 7. Environment storytelling

Every named room answers four questions in its LDD:

1. **Who was here?** (occupant, owner, faction, worker, traveler, or creature)
2. **What were they doing?** (routine, objective, or conflict)
3. **What happened?** (change, failure, departure, damage, or aftermath)
4. **What visible evidence lets the player infer it?** (arrangement, missing object, wear, light state, path, or damage)

### Density and evidence rules

- Mark a room's dressing density as **sparse**, **standard**, or **dense** in the LDD. Each room has one primary evidence cluster containing **1–3 focal props** and up to **6 supporting pieces** before a review is required. Large rooms may add another cluster only if it tells a distinct beat and does not compete in the same entry view.
- Preserve the metric clear width of all routes and at least **80% of the intended route floor area** free of non-interactive dressing collision. Decorative objects do not create accidental cover, step-ups, or snag points.
- Every high-contrast prop, damage mark, or decal in a critical view has a recorded purpose: route cue, affordance, story evidence, gameplay read, or focal composition. Remove “random fill” that has no role.
- Wear follows a cause: hand/contact height, foot traffic, load path, water/runoff direction, heat, impact, repair, or neglect. A decal's direction/height must agree with that cause. Do not apply uniform grime decals to every surface as a substitute for material variation.
- Decals never repair bad geometry, define a required collision edge, or imply an interactable without the actual interaction volume. Overlapping decal layers are kept to the performance budget in §8.
- Story clues support the main route's emotional context without blocking it. If evidence is optional, the space remains navigable without reading every prop.

**Check:** Review the entry screenshot and the room from the normal player eye height. A reviewer must be able to point to the primary story cluster and answer “who/what happened” from the arrangement or documented reveal. If the answer requires a text label not in the design, revise the evidence composition.

## 8. World-art performance standards

All numbers below are art-side review limits for the 1080p mid-range reference configuration. They do not supersede the Charter's global frame, CPU, or GPU budgets. A documented exception needs a target-hardware capture and an owner before merge.

### Occlusion culling

- Use `OccluderInstance3D`/approved static occluder geometry on broad, opaque walls, floors, cliffs, and building masses that actually block player views. Put occluders at room boundaries, turns, and terrain ridges; keep them simple and slightly conservative.
- Do not use transparent, thin, animated, foliage, fence, prop, or sub-room decorative geometry as an occluder. An occluder must cover enough screen area to hide meaningful work; small props are not visibility systems.
- Split static environment meshes at room/visibility boundaries. Do not merge a whole level into one unoccludable mesh. For adjacent rooms, validate doorway/corridor views with both rooms visible.
- Test with the engine's occlusion debug visualization and a controlled A/B capture. Keep occlusion only when it reduces visible objects/draw calls or GPU time without causing popping. Check every door open/closed state and moving blocker.
- Occlusion never disables required collision or AI perception; render visibility and gameplay query masks remain separate.

### LOD and HLOD chains

LOD thresholds use projected screen height at the expected camera FOV, not a universal meter distance. The following is the starting threshold table; each asset manifest records actual thresholds and screenshots.

| Asset class | LOD policy | Hiding/merge rule |
|---|---|---|
| Hero character / focal prop | LOD0 above **20%** screen height; LOD1 at **5–20%**; LOD2 at **1–5%**. Preserve silhouette, face/readable feature, and shadow shape. | Below **1%**, use a tested impostor or cull if not a gameplay cue. Never cull a required target/landmark. |
| Landmark / large architecture | At least **3** silhouette-checked levels or a room-scale HLOD; LOD transition when component falls below **5%** screen height. | Merge repeated detail into HLOD/texture only if the main silhouette and route cue remain visible. Keep occlusion boundaries intact. |
| Medium prop | At least **2** LODs; switch around **10%** screen height, with LOD1 at **2–10%**. | Cull below **2%** when non-interactive and not a story/nav cue. |
| Small clutter | Geometry only while its silhouette/contact meaning is visible; share/merge with an atlas or decal when below **2 px** at the nearest intended camera distance. | Cull below **1%** screen height unless needed to identify a route or story clue. |
| Foliage / repeated set dressing | Use `MultiMeshInstance3D` for dense repeated instances; provide mesh/cluster/impostor stages as needed. | Fade/merge by screen coverage and distance; validate alpha overdraw and silhouette at each tier. |

LOD0 → LOD1 target is **≤50%** triangles; LOD1 → LOD2 target is **≤40%** of LOD1 while preserving silhouette. Use authored LODs for hero/landmark assets; generated LODs are accepted only after visual review. Keep shadow LOD/culling consistent with the visible mesh.

### Draw-call, material, and geometry ceilings

| Metric | Target | Hard review limit |
|---|---:|---:|
| Visible environment draw calls attributable to one room in its worst player view | **≤350** | **450** |
| Total visible 3D draw calls in the worst gameplay view, including actors/effects | **≤600** | **800** |
| Shared material Resources visible in one room | **≤32** | Any increase requires a captured justification |
| Surface materials per standard architectural module | **1–2** | **3** |
| Surface materials per ordinary prop | **≤2** | **4** for a documented hero prop only |
| Overlapping Decal instances on one visible surface | **≤2** | No stack of 3+ without review |

Count with `RENDER_TOTAL_DRAW_CALLS_IN_FRAME` and a camera-locked worst-view capture. These are not an argument to merge across occlusion boundaries; use room HLODs/instancing deliberately.

Triangle ceilings are per asset at LOD0 and are ceilings, not targets:

| Asset class | LOD0 triangle ceiling |
|---|---:|
| 1–4 m structural kit piece (wall/floor/corner/trim) | **2,000** |
| Small clutter prop | **2,000** |
| Medium functional/story prop | **5,000** |
| Hero prop | **15,000** |
| One landmark HLOD chunk | **25,000** |
| Animated hero character | **35,000** |
| One foliage cluster | **1,500**; repeated placement uses MultiMesh/impostor policy |

Static collision uses simple shapes or a reviewed static concave shape. Movable bodies use primitive/convex collision, never the decorative render mesh by default. A detailed bevel, bolt, seam, or screw becomes texture/normal/roughness data when it is **<2 pixels** at its nearest intended view and does not change silhouette, collision, shadow, or interaction. Model it when any of those four conditions requires real geometry. The acceptance screenshot is taken at the nearest intended view at 1080p.

### The three biggest performance traps

1. **Material and draw-call explosion.** Modular variants each receive a new material, unique texture, or surface slot. **Prevention:** shared `.tres` materials, atlas/trim sheets where they preserve readability, 1–2 surfaces per structural module, kit-manifest budgets, and a per-room draw-call capture.
2. **Overdraw and dynamic-light multiplication.** Layered transparencies, decals, particles, volumetric fog, and many shadow-casting lights all cover the same pixels. **Prevention:** two-layer decal cap, no fog by default, one sun/moon plus at most two local shadow lights in view, selective transparency, GPU A/B captures, and a low-quality-tier review.
3. **Unbounded visible geometry.** High-poly clutter, no LOD/HLOD, merged visibility regions, or no useful occluders make the GPU process detail the player cannot see. **Prevention:** triangle ceilings, screen-space LODs, room/terrain occluders, visibility-aware mesh splitting, and a view-locked draw/primitive/occlusion capture.

## 9. Reusable Level Design Document template

Copy this template for every level. Fill and review it **before opening the editor**. A level without the required route, metric, intensity, story, performance, and test fields is not ready for blockout.

```markdown
# LDD — [LEVEL_ID] — [Working Title]

## 0. Ownership and status
- Owner / reviewer:
- Revision / date:
- Project / build / target platform:
- Stage gate: Concept | Paper Map | Blockout | Playtest | Art | Lighting | Polish | Optimization Lock
- Related system/profile versions (CharacterMotor, input, AI, interaction):

## 1. Player promise
- Level role in the larger experience:
- Primary player verb:
- Objective / stakes / success condition:
- Failure, retry, checkpoint, and recovery behavior:
- Intended emotional arc:
- Unique spatial idea (one sentence):
- First-time-player hypothesis and measurement:
- Target completion time and acceptable range:

## 2. Scale and traversal contract
- Unit scale: 1 unit = 1 meter
- CharacterMotor / PlayerMovementProfile version:
- D90 / H90 and test build:
- Allowed jump/step/slope values for this level:
- Minimum doorway/corridor/route/ceiling clearances:
- Camera FOV/profile and known visibility constraints:

## 3. Paper map and route topology
- Scaled top-down map attachment (scale bar and orientation):
- Start / exit / checkpoint / reset points:
- Critical route (ordered space IDs):
- Optional branches and where they rejoin/end:
- Gates, keys, prerequisites, and one-way transitions:
- Required jumps, cover, ramps, stairs, and collision risks:
- Sightline/reveal points and occlusion reasons:
- Primary / secondary / local landmark at each decision:

## 4. Beat sheet and pacing
| Beat ID | Space ID/type | Target duration | Intensity 0–5 | Player goal | Challenge/mechanic | Landmark/cue | Rest/story beat | Exit condition |
|---|---|---:|---:|---|---|---|---|---|
| | | | | | | | | |
- Planned intensity curve attachment:
- Recovery beat after each peak / peak pair:
- Mechanic teach sequence (Show → Invite → Confirm → Combine):

## 5. Space cards
Repeat for each room/segment:
- Space ID, dimensions (W×D×H), floor elevations, and type:
- Entry/exit and expected player camera view:
- Main route and minimum clear width:
- Landmark hierarchy / next cue:
- Encounter, traversal, discovery, or narrative function:
- Cover, threat lanes, hazards, fall recovery, and spawn volumes:
- Who was here / what happened / visible evidence:
- Kit pieces, props, decals, and collision policy:
- Lighting, shadow, fog, audio, and quality-tier fallback:
- LOD/HLOD and occlusion boundary:
- Expected visible draw calls/materials/triangles:

## 6. Readability and accessibility checks
- No-HUD guidance route and first cue per junction:
- Grayscale capture and color-vision simulation result:
- Critical silhouettes/edges at 1080p and minimum quality:
- Camera blockage, safe stopping points, and motion-sensitive effects:
- Required reading/audio accessibility or localization concerns:

## 7. Art and environment story
- Palette/material/kit manifest IDs:
- Primary evidence cluster per named room:
- Prop-density map (sparse / standard / dense):
- Wear/grime causes and decal budget:
- Landmark silhouette and expected reveal distance:
- Asset/source/license dependencies:

## 8. Performance and technical plan
- Reference hardware / renderer / quality tier:
- Worst-view camera marks and stress encounter:
- Draw-call/material/triangle budgets and current estimate:
- Dynamic lights, shadow casters, GI, fog, and A/B budget:
- Occluders, LOD/HLOD thresholds, and collision simplification:
- Performance capture path / owner:

## 9. Risks and dependencies
| Risk / dependency | Severity | Test or mitigation | Owner | Gate due |
|---|---|---|---|---|
| | | | | |

## 10. Acceptance and QA
- Blind-playtest participants / build / test date:
- Route success (target ≥4/5 within 10 s at critical junctions):
- Mandatory challenge success (target ≥4/5 within 3 attempts):
- Median completion time vs target (within ±20%):
- Softlocks, wrong turns, pauses >5 s, deaths, and disposition:
- Collision/scale/lighting/readability checklist result:
- Performance capture and Charter budget result:
- Open issues / owner / severity:
- Design, art, engineering, and QA sign-off:
```

## 10. Blockout checklist

A designer or reviewer checks every item before requesting the playtest gate. Mark **Pass / Fail / N/A with reason**; blanks are failures.

### Map and route
- [ ] Paper map is approved, has a scale bar, room IDs, dimensions, elevations, start/exit, checkpoints, and critical/optional route.
- [ ] Every branch has an intentional destination/rejoin; no accidental one-way drop or mandatory backtrack exists.
- [ ] Every decision junction has a recorded next cue and camera-position screenshot.
- [ ] Every jump, step, slope, doorway, corridor, cover height, and ceiling clearance is measured against §2 and the active motor profile.

### Collision and movement
- [ ] Greybox collision matches visible blockout; no render-only wall, invisible blocker, floor crack, snag edge, or unintended climbable face.
- [ ] Player can enter, traverse, fail/recover, checkpoint, and exit from a clean launch.
- [ ] Mandatory jumps are ≤0.70 D90/H90; optional skill jumps are ≤0.85; landing pads meet width standard.
- [ ] Grounding, slopes, steps, crouch/stand clearance, camera obstruction, and fall reset are tested at 60 Hz.
- [ ] All route clear widths remain valid after collision shapes are included.

### Readability and pacing
- [ ] A no-HUD walk identifies the critical route, hazard boundaries, cover, and exit through spatial cues alone.
- [ ] Each major vista has one primary landmark, no more than two competing secondary landmarks, and a local next cue.
- [ ] Grayscale and color-vision simulation preserve route and hazard distinctions; color is not the only signal.
- [ ] New mechanics follow Show → Invite → Confirm → Combine before high-pressure use.
- [ ] Beat sheet classifies each space and plots 0–5 intensity; peaks have recovery and narrative reading is not placed over high-threat precision play.

### Story, art readiness, and performance
- [ ] Each named room answers who was here, what happened, and what visible evidence proves it.
- [ ] Dressing has an intentional density; route floor/corridor clearance is not occupied by decorative collision.
- [ ] Greybox uses no final art, expensive shader, volumetric fog, or unbudgeted dynamic shadow light to disguise spatial issues.
- [ ] Kit placeholders snap on the 0.5 m grid; no per-instance scaling or unexplained pivot offsets.
- [ ] Worst-view marks, initial draw-call estimate, occlusion boundaries, and performance test route are identified.

### Test and gate
- [ ] At least five first-time playtesters can be scheduled; no verbal guidance is planned during the test.
- [ ] Completion-time range, route-success target, mandatory-jump success target, and telemetry notes are defined before playtest.
- [ ] Every failure has a reproducible location/condition and owner; no “fix with a sign” is accepted without retesting the space.
- [ ] LDD and checklist are versioned; reviewer approves the blockout before art pass begins.

## Proposed first three modular kit archetypes — approval required

These are functional archetypes, not a choice of biome, story, or specific world. They maximize reusable validation of movement, kit snapping, sightlines, lighting, and performance.

1. **Traversal foundation kit** — floors/platforms, steps, stairs, ramps, gaps/landings, bridges, rails, and low/crouch/full cover. Produce first because it validates the CharacterMotor scale, jump envelope, collision, and blockout-to-final metric chain. It is also the fastest kit to reuse in any game mode.
2. **Structural enclosure kit** — straight walls, inner/outer corners, end caps, T/cross junctions, doors/windows, ceilings, columns, and trims. Produce second because it validates grid/pivot/socket conventions, interior sightlines, occlusion, baked lighting, and room budgets.
3. **Outdoor terrain and landmark kit** — cliffs/ridges, slopes, rock masses, path edges, bridge/terrain transitions, and a small family of silhouette-first landmarks. Produce third because it tests non-grid terrain joins, long-range guidance, LOD/HLOD, occlusion, sun/fog decisions, and readable outdoor scale without committing to a particular setting.

**Approval request:** Approve or revise the three archetypes and their order. No kit asset, world, or level has been created in this pass; production begins only after approval.
