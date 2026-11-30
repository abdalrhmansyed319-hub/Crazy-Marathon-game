# 3D Art Production Standard

**Status:** Proposed studio standard; approval required before asset production<br>
**Authority:** `STUDIO_CHARTER.md`, `docs/art/world_building_and_level_design_doctrine.md`, and the gameplay/animation handoff in `docs/systems/gameplay_programming_doctrine.md`<br>
**Scope:** Modeling, UVs, baking, PBR, rigging, skinning, animation, export, import, visual consistency, and in-engine acceptance. No game-specific asset is authorized by this document.

## Standards first

- Target engine is Godot **4.7.2-stable**, standard build, Forward+, with matching export templates. Asset handoff is **glTF 2.0**. Runtime assets live under `game/assets/`; editable DCC sources live under `source_assets/`, outside the Godot project.
- Locked transform convention: **1 unit = 1 meter**, right-handed, +Y up; camera/view forward −Z; glTF model front +Z. The DCC exporter converts axes once. Imported asset transforms are scale 1; no negative scale, hidden root rotations, or per-instance axis fixes. If an actor needs the gameplay basis bridge, use only the one explicit, reviewed `VisualRoot` model-front adapter defined by the gameplay doctrine; do not bake that correction into the asset.
- Base color and emission are color data (sRGB). Normal, roughness, metallic, AO, masks, and lightmaps are linear data. Tangent-space normals use glTF/OpenGL +Y green.
- Standard PBR channel pack is **ORM: R = ambient occlusion, G = roughness, B = metallic**. Alpha is reserved unless the material manifest explicitly assigns and validates it; BaseColor alpha may carry cutout/blend opacity, while ORM alpha is unused by default.
- No UDIMs in shipped Godot assets. Runtime maps are separate, named image files. High-poly, layered source, and any UDIM bake staging stay in `source_assets/` and are flattened to approved runtime sets before import.
- LOD0 triangle ceilings and lightmap texel densities align with the world doctrine. Per-asset material-slot caps here are equal to or stricter than its room guidance; the stricter applicable limit wins. Exceptions require an asset brief, reference-hardware capture, and owner before merge.

## 1. Asset pipeline — reference to validated Godot asset

Every stage has a recorded output. A stage may be marked **N/A** only when the brief gives a reason and replacement check (for example, no high-poly/bake for a geometry-only asset, or no rig/skin/animation for a static asset); no stage is silently skipped.

| Stage | “Done” means | Rejected when |
|---|---|---|
| **1. Reference** | Brief identifies asset ID/class, gameplay/story purpose, nearest/farthest camera distance, silhouette requirements, scale/pivot/front, target budgets, material zones, interaction/collision needs, source/licence, and one approved reference board. Reference images are annotated with what is being borrowed (shape, value, material, wear), not copied wholesale. | No primary function; unlicensed/unknown provenance; references conflict; scale or camera distance is unknown; one mood image is standing in for a material/shape specification. |
| **2. Blockout** | Low-cost silhouette at 1 m scale with pivot, bounding dimensions, and collision envelope. It reads in the target camera and against the intended background. Use neutral material and the scale mannequin. | Detail is used to compensate for weak silhouette; wrong scale/front; collision depends on sculpted detail; the intended interaction/attachment point is unclear. |
| **3. High-poly** | Sculpt/high-poly source develops only forms that will bake or affect silhouette. Primary, secondary, and micro forms are separated; source is saved and revisionable. | Random noise, unmotivated bevels, self-intersections, non-manifold bake regions, or micro detail with no expected screen-space contribution. High-poly does not fit the brief or cannot be baked cleanly. |
| **4. Low-poly** | Game mesh meets the class triangle ceiling, silhouette, deformation, and material-zone requirements. Triangulation is fixed before bake/export; no hidden duplicate/internal faces; transforms applied as specified. | Triangle budget exceeded without approved evidence; shading relies on unbaked high-poly geometry; long thin triangles, accidental poles, non-planar quads/ngons, duplicate faces, or needless material splits damage shading/performance. |
| **5. UV** | UV0 follows the single-tile/overlap rules below, meets texel-density target, and has predictable seams. Static LightmapGI assets also have non-overlapping UV1 with padding. Checker and density screenshots are saved for hero/kit assets. | Unique detail overlaps; mirrored UV causes a normal seam or mirrored text; lightmap UV overlaps/touches; UV islands cross 0–1; density changes arbitrarily across a kit; padding fails at final bake resolution. |
| **6. Bake** | Normal/AO/curvature or other approved maps bake from the approved high-poly to final triangulated low-poly with the agreed tangent basis. Cage, skew, seam, and normal tests pass under neutral moving light. | Wrong cage, mismatched triangulation/tangents, gradients or skew on silhouette edges, AO used as baked lighting, map seams, clipped rays, or a bake that hides bad low-poly topology. |
| **7. Texture** | Base color, normal, ORM, emission, and explicitly approved masks use correct color space, channel packing, texel density, and physically credible values. Source layers remain editable. | Lighting/shadows/highlights baked into base color; roughness/metalness painted into the wrong channel; pure noise; unmotivated edge wear; visible tile repetition; wrong normal Y convention; unapproved texture size. |
| **8. Material** | One or more shared Godot-compatible material definitions match the reference under the studio neutral-light test and the target level lighting. Slot count, shader, blend mode, and performance cost are recorded. | A material only works under one custom light; metalness is used as a brightness control; transparent blend is used where alpha scissor works; each instance has a unique material; unsupported graph/shader feature is not tested in Forward+. |
| **9. Rig** | Character/creature/animated prop has a clean root, joint locations, hierarchy, axis, deform/control separation, and bone budget. DCC control rig is retained in source; export skeleton contains only required bones. | Non-identity root scale, rotated armature root, ambiguous bone naming, duplicate joints, unused export bones, constraints/controllers leaking into glTF, or bone hierarchy incompatible with retargeting/import. |
| **10. Skin** | Weights are normalized, joints are placed at anatomical/mechanical pivots, deformation loops are clean, and stress poses pass. Weight and joint screenshots/pose tests are saved for hero rigs. | Pinching, candy-wrapper collapse, elbow/knee volume loss beyond style tolerance, stray influences, bad mirrored weights, vertex weights not summing to 1, or deformation requiring per-frame corrective hacks with no spec. |
| **11. Animate** | Clips follow the animation standard below; timing, loops, additive reference pose, root-motion ownership, and action markers are documented. All clips pass in the Godot AnimationTree handoff scene. | Foot sliding, loop pop, inconsistent locomotion root, unbaked DCC constraints, mismatched clip names/loop flags, gameplay displacement fighting root motion, or transitions that only work at one playback speed. |
| **12. Export** | Blender (default DCC) exports a selected collection to glTF 2.0 Separate at scale 1.0 with required meshes, normals, tangents, UVs, skins, clips, and external textures. Export log and manifest are clean. | FBX/OBJ runtime handoff; axis conversion applied twice; missing external maps/bin; hidden helper/camera/light; unbaked constraints; unwanted actions; invalid transforms; GLB texture-only handoff with no editable runtime map. |
| **13. Import** | The asset opens in the pinned Godot 4.7.2 editor. Import settings are explicit, per-file `.import` metadata is reviewed/versioned, and all materials, skin, animations, and LODs resolve. | Depends on editor-local defaults; missing `.import` metadata; material/animation path breaks after clean import; source is modified inside `.godot/imported`; import warnings are ignored. |
| **14. In-engine validation** | Asset passes the checklist in §8 inside a representative scene and release-like target build: scale, orientation, collision, material response, animation, LOD, visual hierarchy, memory, draw calls, and performance. | Only checked in DCC; wrong camera scale; visible normal/UV/lighting seam; missing LOD or collision; asset exceeds budgets; reference/licence/import/source relationship is absent. |

## 2. Topology and modeling by asset class

Triangle counts are LOD0 ceilings, excluding separate collision proxies. They are not targets. The World Design doctrine also sets per-room draw-call, material, and visibility budgets; an asset inside its own ceiling can still be rejected if the room budget fails.

| Asset class | LOD0 ceiling | Material slots | Modeling/topology standard |
|---|---:|---:|---|
| **Small clutter / minor prop** | **2,000 tris** | 1–2 | Silhouette and contact surfaces first. Merge hidden faces; use texture/normal data for sub-2 px detail. |
| **Hero prop** | **15,000 tris** | 2 default; 3 maximum with brief | Clean bevel-supported hard forms; separate only meaningful material zones; preserve silhouette at expected close camera. |
| **Environment module** | **2,000 tris** per 1–4 m piece | 1–2; 3 only by exception | Grid-aligned, watertight where required, simple UV/trim use, no hidden backs unless the piece is deliberately single-sided. Room/landmark HLOD chunk ceiling **25,000 tris**. |
| **Standard NPC character** | **20,000 tris** | 2 default; 3 maximum | Deformation loops at joints; no unseen body detail under clothes; LOD preserves face/silhouette and readable gear. |
| **Hero character** | **35,000 tris** | 2 default; 3 maximum with brief | Face, hands, and silhouette receive detail according to camera coverage. Full skeleton and facial data stay within §6. |
| **Standard creature** | **25,000 tris** | 2 default; 3 maximum | Loops follow limbs, jaw, wings/tail or other deforming forms; mechanical/hard plates are separate islands or materials only when needed. |
| **Hero creature** | **35,000 tris** | 2 default; 3 maximum with brief | Silhouette and primary deforming forms first; additional appendages must justify skin/animation cost and have LOD coverage. |
| **Foliage cluster** | **1,500 tris** per cluster | 1 shared atlas; 2 max | Use alpha scissor/cutout before alpha blend, shared atlas, MultiMesh/cluster instancing, and authored distant impostor where needed. |
| **VFX mesh** | **500 tris** per repeated mesh; **2,000** for one hero mesh | 1 | Favor billboard/particles for small transient forms; avoid high-frequency transparent silhouettes and unique materials per emitter. |

The art team reports triangles at the mesh/asset level and visible draw calls/materials at the room level. LOD reduction follows the world standard: LOD1 ≤50% of LOD0; LOD2 ≤40% of LOD1, while retaining silhouette and gameplay read. A landmark that needs more triangles is split into budgeted HLOD chunks and measured in its worst view.

### Edge flow, hard surfaces, and organic forms

- **Hard-surface:** topology follows silhouette, bevels, and bake needs. Add support loops only where they control a real bevel/shading contour. Use weighted/custom normals for planar surfaces; do not add dense loops to simulate a normal map.
- **Organic/deforming:** edge loops follow muscle/joint flow around shoulders, elbows, wrists, hips, knees, ankles, jaw, eyes, and any moving appendage. Keep poles away from elbow/knee flex zones and facial deformation zones. Quads are preferred where deformation occurs; triangulate and inspect the final low-poly before baking.
- **Smooth/hard edges:** default hard-surface smoothing angle is **60°**. Surfaces below that angle are smooth unless a designed crease/bevel requires a split; angles above it are marked hard. Organic forms are smooth across continuous anatomy and split only at actual material/shape breaks. The exported vertex normals/tangents—not a DCC “smoothing group” label—are authoritative in glTF.
- **Bevels:** standard visible bevel width is **0.01–0.03 m** at human scale. Use modeled bevel geometry when it changes silhouette or catches a critical highlight; use a normal/roughness detail for a bevel under 2 px at its nearest intended view. Do not bevel every edge uniformly.
- **Normals/tangents:** bake/export tangent data in MikkTSpace where possible; tangent-space maps use +Y green. Apply transforms and freeze triangulation before baking. A low-poly that shades incorrectly under a neutral rotating HDRI is not fixed by arbitrary material normal strength.
- **Mesh hygiene:** no non-manifold open edges on watertight props, internal faces, coplanar duplicates, zero-area faces, unused materials, un-applied negative scale, or hidden geometry that survives export. A mesh audit must report each exception by asset ID.

## 3. UV, texture, and material-slot standard

### Texel density and UV policy

| Use | Default density at source resolution | Exception |
|---|---:|---|
| Modular environment and standard props | **256 px/m** | 128 px/m for distant/large background; 512 px/m only for a close hero surface. |
| Character/creature body | **256 px/m** overall | Face/hands may reach 512 px/m if the camera fills the frame and the texture budget is approved. Keep density consistent across adjoining skin/clothing islands. |
| Hero prop close detail | **512 px/m** | 1,024 px/m only for a briefed macro close-up; no asset gets 1k density by default. |
| Large terrain / repeating materials | **128–256 px/m** base scale, then tile via the material | Use shared tileable surfaces and world-space macro variation rather than unique 8k textures. |

**Calculation:** texel density = texture pixels used by a UV span ÷ the corresponding physical meters. A 2.0 m prop face occupying 1,024 px across the texture has `1,024 / 2.0 = 512 px/m`. If the UV island uses only 75% of that width, its effective density is `1,024 × 0.75 / 2.0 = 384 px/m`. Compare against the class target with a checker at the intended Godot camera distance; do not infer density from texture resolution alone. Within each shared material set, **≥90% of the textured mesh surface area using UV0 must be within ±15%** of its class target; each deliberate exception is named in the asset manifest.

### Runtime texture-resolution and memory budget

A texture set is one equal-maximum-dimension **BaseColor + Normal + ORM** set; optional Emission/Mask maps are additional. Resolution is the longest side (e.g. 2k = 2,048 px). Runtime caps apply under `game/assets/`; layered or higher-resolution sources stay under `source_assets/`. Shared trim sheets/atlases count once and must be reused rather than copied per mesh.

| Asset class | Default runtime texture budget | Exception ceiling |
|---|---|---|
| Small clutter / minor prop | Shared atlas or one **1k** set | One **2k** set if its nearest gameplay view proves the need |
| Ordinary prop | One **1k** set | One **2k** set with camera/texel-density evidence |
| Hero prop | One **2k** set | One **4k** set for a briefed macro/close-up |
| Environment module | Shared kit trim/atlas, **2k** maximum; no unique set per module by default | One bespoke **2k** set when the brief requires unique baked detail |
| Standard NPC / creature | Up to two shared **2k** sets per actor (e.g. body and head/gear) | Three **2k** sets with a close-camera case, a project-defined actor texture-memory cap, and target capture |
| Hero character / creature | Up to two **2k** sets by default | Three **2k** sets with a close-camera case, a project-defined actor texture-memory cap, and target capture; any **4k** set requires an ADR and separate approval |
| Foliage cluster | One shared **2k** atlas per kit/biome | **4k** only when canopy coverage and target capture justify it |
| VFX | Shared **1k** atlas | One **2k** set for a hero effect with overdraw/GPU capture |
| Large terrain / repeating surface | Shared tileable sets up to **2k** per material family | **4k** only for a focal near-camera surface with profiling evidence |

Planning estimate for a 3-map set at **8 bits per pixel (bpp) per map**: **1k ≈4 MiB**, **2k ≈16 MiB**, **4k ≈64 MiB**, including a full mip chain. One additional 2k map adds about **5.3 MiB** on the same estimate. This is not a platform guarantee: imported VRAM size is measured on the named reference GPU, shared textures are counted once, and duplicated per-instance texture Resources are rejected.

- **UV0:** single 0–1 tile per material set. No runtime UDIM. Pack to use the target texel density, reserve consistent padding, and place seams on hard/material breaks or concealed surfaces where possible.
- **Overlap/mirroring:** allowed for symmetric, non-hero rigid parts when the shared side has no unique wear, lettering, directional grain, baked shadow, or asymmetric story detail. Never overlap unique face/skin, hero close-up detail, or a unique bake. Mirrored tangent normals must be tested after glTF import.
- **UV1/lightmap:** static LightmapGI assets require a separate, non-overlapping, non-mirrored UV1. At the final bake resolution, charts retain **≥8 px** padding. UV1 follows the world-lighting target: 16 texels/m general, 32 texels/m player-close, 64 only with an approved bake/memory reason.
- **Trim sheets:** preferred for modular architectural edges, frames, beams, and repeating hard-surface detail. Share one trim material across the kit and align UV shells to documented trim bands. Do not create one-off trim textures per module.
- **Atlases:** preferred for small props, foliage, and repeated clutter where unique UV islands reduce material slots/draw calls. Atlas padding is checked at the lowest mip; alpha-cutout foliage uses adequate edge dilation.
- **Texture map set:** separate base color, normal, ORM, and optional emission/mask files. Use ORM packing from §1. No baked lighting, cast shadow, ambient occlusion, or specular highlight in base color. AO is a data map and must not be painted into albedo.

### Material-slot limits

A surface slot is a draw/material boundary risk. Use shared Godot `.tres` materials and reuse them across meshes.

| Class | Standard slots | Hard maximum |
|---|---:|---:|
| Environment module | 1–2 | 3, only for a distinct structural or transparent surface |
| Ordinary prop | 1–2 | 2 |
| Hero prop | 1–2 | 3 with a briefed close-up or functional surface |
| Character / creature | 2 | 3 (body, eyes/face, one transparent/special surface) |
| Foliage cluster | 1 | 2 (opaque and cutout only) |
| VFX mesh | 1 | 1 per mesh; material variants are shared Resources, not duplicated instances |

More slots are not accepted because the mesh “looks more realistic.” The brief must identify a genuinely distinct shader/opacity/interaction need and include its room-level draw-call impact.

## 4. PBR material doctrine

### Channels and color

- **Base color:** sRGB albedo/reflectance only. No baked illumination, shadows, cavity/AO, rim light, or painted specular. Keep texture values inside plausible measured/reference ranges; avoid clipping whole surfaces to pure black/white. Validate under the neutral studio HDRI and the target WorldEnvironment.
- **Normal:** linear tangent-space map, MikkTSpace, +Y green. Default `normal_scale = 1.0`; acceptable material adjustment range is **0.5–1.0**. Values above 1.0 require an approved close-up capture because they amplify bake noise and create unstable lighting. Do not invert green per asset.
- **ORM:** R = AO (linear), G = roughness (linear), B = metallic (linear). Use metallic 0 for dielectrics and 1 for conductors; gray is for a coverage blend/composite, not a brightness slider. Alpha is unused unless the material manifest defines its meaning.
- **Emission:** sRGB color input plus an authored energy/value; emissive pixels do not light nearby objects unless a separately budgeted light/GI solution is present.
- **Opacity:** prefer opaque or alpha-scissor/cutout. Alpha-blend is reserved for surfaces that physically need it and must pass overdraw review.
- **AO:** use restrained contact/occlusion data. AO is not directional lighting and must not make a surface uniformly dirty or black in open areas.

### Starting roughness/metalness values

These are inspection baselines, not a substitute for material reference. Confirm each under the neutral HDRI and a moving key light. Metalness describes material class, not perceived brightness.

| Surface | Metallic | Roughness starting range | Authoring note |
|---|---:|---:|---|
| Raw/weathered concrete | 0.0 | **0.80–0.95** | Separate stains/aggregate from lighting; avoid uniform gray noise. |
| Smooth plaster / painted wall | 0.0 | **0.65–0.90** | Painted color remains dielectric; edge wear is localized and causal. |
| Unfinished wood | 0.0 | **0.55–0.80** | Grain scale follows actual board dimensions; do not bake gloss streaks. |
| Varnished wood | 0.0 | **0.25–0.45** | Clear coat is a material response, not metalness. |
| Rubber / tire | 0.0 | **0.75–0.95** | Fine bump only at the closest intended view. |
| Woven fabric | 0.0 | **0.70–1.00** | Fiber detail belongs in normal/roughness at sufficient scale. |
| Plastic | 0.0 | **0.25–0.55** | Molded plastic is dielectric; vary roughness by finish. |
| Painted metal | 0.0 | **0.35–0.70** | Paint is dielectric; exposed chips reveal a separate metallic substrate layer. |
| Brushed steel | 1.0 | **0.30–0.50** | Brushed direction follows the manufactured surface; no metallic gray. |
| Polished steel/chrome | 1.0 | **0.10–0.25** | Environment reflections must be controlled; do not use as a default accent. |
| Aluminum | 1.0 | **0.25–0.45** | Anodized/painted aluminum is represented as a dielectric coating over metal. |
| Brass / copper | 1.0 | **0.20–0.45** | Color belongs in metallic base color; oxidation is a separate dielectric layer. |
| Rust / oxide | 0.0 | **0.70–0.95** | Blend over metal substrate; corrosion is not itself a metal value. |
| Glass | 0.0 | **0.02–0.15** | Use only where transmission/reflection is visible; glass must have a transparent-material budget. |
| Water | 0.0 | **0.02–0.12** | Surface roughness/normal describes water; shoreline foam is a separate mask/effect. |
| Skin | 0.0 | **0.35–0.60** | Use skin shading/SSS only if the renderer/target budget supports it; no waxy specular. |

### Worked material: weathered concrete

**Target:** a 4 m × 3 m structural wall, 256 px/m, standard kit material.

- Base color: 1,024 × 768 sRGB texture or a shared tileable equivalent. Paint concrete pigment, exposed aggregate, and localized stains only; do not paint the directional shadow, AO under trim, or a sunlit gradient.
- Normal: 1,024 × 768 linear OpenGL/MikkTSpace map. Bake large chips only if they affect silhouette; use the normal map for shallow aggregate. Default `normal_scale = 0.8` after checking under a moving key light.
- ORM: R = restrained crevice AO, G = roughness **0.85** for the body with localized **0.70–0.95** variation, B = **0.0**. Do not encode a metallic concrete gray.
- Godot material: shared `StandardMaterial3D`, base color/normal/ORM textures, opaque, mipmaps on, VRAM-compressed as appropriate for Forward+, no clearcoat/transparency. If a wet strip is required, use a documented mask and roughness layer; do not duplicate the entire wall material.
- Acceptance: inspect at 1 m, 5 m, and the room's farthest approach; no obvious tile repeat at 10 m; grayscale read remains consistent with the room lighting; no baked shading remains when the key light rotates.

## 5. Procedural materials and Godot shader costs

`StandardMaterial3D` is the default for ordinary assets. Use `ShaderMaterial`/VisualShader only for a documented repeated world effect that cannot be authored cleanly with shared maps. Shader complexity is measured in the worst view; sample count is a cost indicator, not a substitute for profiling.

| Technique | Approved use | Texture-fetch cost per shaded pixel (single-layer PBR baseline = 3 reads) | Guard |
|---|---|---:|---|
| Two-layer vertex blend | Terrain, rock-to-soil, concrete-to-dirt where the transition improves large surfaces. Encode blend weights in vertex color when possible. | **6 total (+3)** when each layer samples base color + normal + ORM; a separate blend mask adds **+1**. | Limit to 2 layers by default. No vertex blend on every prop. Test vertex-color resolution and seams. |
| Three-layer vertex blend | A specific terrain transition that cannot be expressed with two layers. | **9 total (+6)** plus any separately sampled masks, roughly 3× the base PBR reads. | Requires a room capture and GPU approval; do not use in screen-filling surfaces without profiling. |
| Triplanar mapping | Rocks, cliffs, and terrain with no practical UV layout. | One PBR set projected on 3 axes: approximately **9 total (+6)** (3 maps × 3 projections); two triplanar layers can reach **18 total**. | Reserve for large rocky surfaces; blend projection normals correctly; avoid on characters/ordinary props; profile the visible coverage. |
| Wetness | Local puddle/contact/runoff masks using vertex color or one packed mask. | Vertex-color mask: **+0**; separate mask: **+1**; a full second PBR layer: **+3** (about **6 total**). | Wetness darkens/lowers roughness in a motivated mask. No world-wide glossy toggle without a data mask. |
| Snow | Upper-facing/height mask or authored vertex color; optional snow PBR layer. | Procedural slope/height mask: ALU only; sampled mask **+1**; full snow layer **+3** plus mask. | Snow follows upward-facing surfaces/accumulation pockets; avoid horizontal snow masks on vertical walls. |
| Detail normal layering | Fine surface detail on a close hero/environment material. | **+1** normal fetch per detail normal. | Maximum two active normals (base + detail); use a reoriented normal blend, not raw RGB addition; distance-fade detail where available. |
| Macro variation | Break repeated tiling on large surfaces with low-frequency color/roughness noise. | **+1** low-resolution noise fetch, or **+0** when using vertex color. | Seed/offset deterministically; no high-frequency noise that competes with route readability. |

### Procedural-material invariants

- A shader keeps the same ORM/channel, normal, color-space, and material naming contract as a texture-authored surface.
- Vertex blends use enough mesh vertex density to avoid visible blocky transitions; if a module cannot support that density within its triangle budget, use a mask/trim/decals instead.
- Triplanar mapping must use world/object scale consistently across adjoining modules; no visible scale jump at a snap seam.
- Wetness/snow is driven by a named mask/height/slope parameter and can be disabled or reduced in the low-quality tier. No per-frame material duplication for each instance; use shared shader parameters/instance data with documented ownership.
- Any procedural layer above the two-layer default has a GPU capture and visual comparison against a simpler material. If the quality gain cannot be identified at gameplay distance, remove the layer.

## 6. Character and creature rigging / skinning

### Rig limits and export shape

| Class | Exported deform-bone budget | Facial/morph budget | Rule |
|---|---:|---:|---|
| Crowd/standard biped | **≤50** | 0–8 if needed | Export only required joints; use shared rig/retargetable proportions where possible. |
| Hero biped | **≤65** | **≤24** blend shapes by default; 32 hard cap with approval | Face, hands, and secondary motion justify extra data; keep DCC controls out of export. |
| Standard creature | **≤60** | 0–16 if needed | Spend bones on actual deformation, not decorative control rigs. |
| Hero creature | **≤80** | **≤24** blend shapes by default | Additional limbs/wings/tail require animation and performance evidence. |
| Animated prop | **≤8** | 0 | Prefer pivots/scene nodes for simple doors/levers; rig only when deformation or authored motion requires it. |

Bone budgets count exported deform joints. DCC control, pole targets, rig helpers, and non-deform handles do not export. Every extra bone/morph target adds skinning or morph data and animation work; exceptions state the close-up, deformation, or acting requirement.

### Joint placement and weights

- Place joints at the real pivot/center of rotation: shoulder, elbow, wrist, hip, knee, ankle, jaw, and appendage roots. A neutral pose and joint-axis diagram are part of the rig handoff.
- Deformation edge loops are concentrated around joint bend zones. The elbow/knee gets enough support loops to preserve volume without pinching; loops outside the flex zone remain economical.
- Maximum **4 joint influences per vertex**. Weights sum to **1.0 ±0.01** after export. Rigid accessories use a single dominant bone; no vertex is weighted to a DCC control/non-deform bone.
- Weight transitions are smooth over the intended bend region and hard only at a true rigid boundary. Test shoulders, elbows, wrists, hips, knees, ankles, fingers, jaw, and the asset's extreme poses; do not accept default bind-pose inspection alone.
- Mirrored weights are a starting point, not sign-off. Correct asymmetry for gear, anatomy, and handed animation. Freeze transforms before skinning; no negative or non-uniform scale in the exported armature hierarchy.

### IK/FK and facial approach

- DCC rigs may use IK/FK controls for authoring. Exported glTF animations are baked skeletal transforms; DCC constraints, control shapes, scripts, and IK targets are removed from runtime.
- Author both FK and IK poses where they materially improve acting/foot placement; bake the selected motion per clip. Runtime IK is off by default. Any runtime foot/hand IK is a separately budgeted gameplay feature with an actor-count/CPU capture and an explicit enable range.
- Facial motion uses **blend shapes/morph targets by default** for expressions and lip shapes, with jaw/eye bones for broad motion. Keep facial targets localized to the head mesh, named, and limited to a reviewed set. Face/body morph separation avoids evaluating face targets on the full body.
- Exceeding **24** exported facial shapes or **80** creature deform bones requires a profiler/memory capture at the expected simultaneous character count. Disable or reduce facial targets on distant LODs; do not leave high-cost face animation active off-screen without a reason.

### glTF skeleton handoff

- One clean skeleton root; identity armature transforms; no DCC-only constraint/helper bones; stable bone names; applied mesh transforms; correct Y-up export; model front +Z.
- Export skin weights at four influences/vertex and required morph targets only. Tangents/normals are generated consistently with the low-poly mesh.
- Export animations in a separate glTF library or with the character asset only as specified in the manifest. No cameras/lights/helpers; no animation action is omitted or renamed silently.
- Run the imported skeleton in a Godot test scene with neutral lighting, test pose, locomotion clips, facial clips, and a stress pose. Confirm no rest-pose offset or scale drift.

## 7. Animation standards and gameplay handoff

### Timing, loops, and naming

- DCC authoring and standard export sampling: **30 frames per second**. Authoritative gameplay physics remains at the Charter's 60 Hz; animation evaluation uses the configured AnimationPlayer/AnimationTree process mode and does not change gameplay state timing. Use 60 fps sampling only for fast mechanical motion or a close-up where a 30 fps bake visibly fails; record the reason and profile size.
- Animation clip names are lowercase `snake_case` and match the AnimationTree state/clip contract: `idle_loop`, `walk`, `sprint_loop`, `jump_start`, `fall`, `land`, `crouch_idle`, `crouch_move`, `interact_start`, `interact_loop`, `interact_end`. No spaces, DCC action prefixes, or `final` suffixes in exported clips.
- Loop clips have matching first/last pose, facing, root displacement, and velocity; the end key does not add a duplicate dwell. Walk/run cycles are checked at their intended playback rates for foot contact/sliding. Additive clips use an explicit reference pose and an `add_` name (e.g. `add_aim_upper`).
- Animation events are named and documented; they notify the presentation/gameplay bridge through authored tracks or explicit signals. Events are not used to decide authoritative movement, collision, damage, or save state.

### In-place versus root motion

- **Default locomotion is in-place.** `CharacterMotor` owns world displacement, slopes, collision, and jump. Walk/run/sprint animation speed is driven by measured local planar speed; foot contact is tuned to the expected playback rate.
- Root motion is restricted to a specifically declared cinematic, finisher, vault, or scripted move. Its state owns displacement for the duration, reports a root-motion profile to the controller, and returns authority cleanly at exit. `CharacterMotor` and extracted root motion never translate the same actor simultaneously.
- Root-motion animations preserve translation on the designated root track and do not also key an animated model-root offset that duplicates the path. Export/import validates root-motion extraction in Godot, not only in Blender.

### AnimationTree handoff

The gameplay doctrine's default `AnimationTree` root is an `AnimationNodeStateMachine`; root playback is cached from `parameters/playback`. Imported clip and state IDs use the same lowercase names. `PlayerAnimationBridge` is the sole writer to animation parameters and consumes motor facts (grounded, crouched, local planar speed, vertical speed, jump/land), not raw inputs.

- Deliver an animation manifest per character: clip name, loop flag, additive flag/reference pose, root-motion flag/root track, intended playback rate, required transitions, and optional event markers.
- Required locomotion states are `idle_loop`, `walk`, `sprint_loop`, `jump_start`, `fall`, `land`, `crouch_idle`, and `crouch_move` where the character supports those actions. Unsupported states are marked N/A in the manifest, not left as silent missing clips.
- `AnimationManifest` is a typed Resource (or a schema-validated table where a project explicitly standardizes that format). Each `AnimationClipSpec` records `clip_id: StringName`, `loop: bool`, `additive: bool`, `reference_pose: StringName` (required for additive clips), `root_motion: bool`, `root_track: NodePath` (required for root-motion clips), `playback_rate: float`, permitted transitions/interruption policy, and named event markers. Validation fails on duplicate IDs, a missing imported clip, a loop-flag mismatch, an additive clip without a reference pose, or root motion without an owning state/track.
- **Micro-example:** `sprint_loop` is `loop=true`, `additive=false`, `root_motion=false`; `PlayerAnimationBridge` selects/blends it from `CharacterMotor`'s measured local planar speed. The state machine owns discrete transitions such as `jump_start → fall → land`; no `AnimationPlayer` event moves the body or declares a landing.
- One-shot actions declare permitted interruptions and return-to-locomotion behavior. The bridge never writes body velocity and gameplay never reads animation state as its sole source of truth.
- Validation scene tests all transitions at 0.75×, 1×, and 1.25× playback speed; root-motion clips are tested at the profile speed and through interruption/exit.

## 8. Godot import contract and shippable asset QA

### Export settings

Default DCC is Blender; alternate tools must meet the same outputs. Use **glTF 2.0 Separate** (`.gltf` + `.bin` + external maps) to keep maps independently importable. `.glb` is permitted only for a documented single-file handoff; it is not the default source of editable texture maps.

- Export selected collections only; metric units; scale **1.0**; glTF Y-up conversion performed once; model front +Z.
- Apply transforms; no negative scale; apply required modifiers; freeze final triangulation before bake/export; export normals/tangents and UV0. Export UV1 only for LightmapGI assets and keep it non-overlapping/non-mirrored.
- Export PBR metallic-roughness slots and external BaseColor, Normal, ORM, and optional Emission/Mask textures. Confirm ORM channel values and normal convention after import.
- Export only approved animation actions and skin/morph data. Bake constraints to supported channels; remove DCC cameras, lights, helpers, controls, and unused bones. Preserve stable object, material, skeleton, and clip names.
- Export collision proxies as a separately named `_collision.gltf` only when required by the asset manifest. Render mesh and collision mesh are never assumed identical.

### Godot import defaults by asset type

| Asset type | Import default | Collision / LOD rule |
|---|---|---|
| Static environment/kit | Scale 1.0; preserve named mesh/material slots; no animation unless explicit; keep external maps; track reviewed `.import`. Author UV1/lightmap UV in DCC for static LightmapGI pieces. | Final collision is an explicit wrapper or dedicated proxy. Use static concave only for fixed world geometry. Provide LODs/HLOD per world standard. |
| Rigid prop | Scale 1.0; one imported mesh scene; shared `.tres` material overrides in the wrapper when needed. | Primitive/convex collision for movable props; static concave only for truly static props. Never use high-poly render mesh as movable collision. |
| Character/creature | Preserve skeleton, skin, required morph targets, and named animation library. Import clip loop/root-motion settings from manifest and verify in test scene. | Capsule/primitive/convex gameplay collision is authored separately. LOD meshes preserve skeleton/bone mapping; facial morphs reduce/disable at distance. |
| Foliage | Mipmapped cutout texture; use alpha scissor where feasible; shared atlas/material; instanced scenes/MultiMesh for repeated placement. | Simple/no per-leaf collision; only authored trunk/large obstacle collision. LOD/impostor required for dense or long-range foliage. |
| VFX mesh | Material is shared, transparent only where necessary, no imported animation/camera/light unless explicitly required. | No gameplay collision by default. Mesh and overdraw budgets are validated in a stress scene. |
| Texture: base color/emission | sRGB, mipmaps on for 3D, VRAM-compressed where quality passes; alpha border fixed for cutout. | 2D/UI follows the separate lossless/no-mipmap baseline in the Charter. |
| Texture: normal | Linear, imported as normal map, mipmaps on, +Y green, VRAM normal compression where quality passes. | Verify under moving light; no sRGB. |
| Texture: ORM/masks | Linear, channel packing preserved, mipmaps on for minified 3D use, VRAM-compressed only if precision passes. | Precision-critical masks use lossless; no color correction. |
| Texture: HDR/light data | Linear/HDR import; no lossy SDR conversion. | Test exposure/range and memory on reference renderer. |

Godot may generate LODs or collision only when explicitly requested in the asset manifest and the result is repeatable/visually reviewed. Production does not rely on implicit collider suffix magic or an artist's editor defaults. `.import` and `.uid` sidecars are reviewed and committed; `.godot/imported/` is ignored. References use `res://`/UID through scenes/resources, never absolute paths or import-cache paths.

### Asset shippable checklist

An asset is accepted only when all applicable items pass:

- [ ] Asset ID, owner, source path, licence/provenance, use/camera distance, class, budget, and manifest are recorded.
- [ ] Source file is under `source_assets/3d/`, tracked with LFS where binary; runtime deliverables are under `game/assets/`; there is no editable DCC source in the Godot import root.
- [ ] Scale is 1 m = 1 unit; orientation is right-handed Y-up/model-front +Z; root transform is intentional; no negative scale or hidden axis correction remains.
- [ ] Triangle/bone/material-slot limits pass; low-poly triangulation is fixed; normal/tangent shading passes a neutral HDRI turntable.
- [ ] UV0 density/overlap/seams pass; UV1 is unique and padded for baked assets; UDIM is not shipped.
- [ ] Base color contains no baked lighting; ORM channel order and data color space validate; normal map uses +Y green; mip/compression settings are reviewed.
- [ ] Rig weights sum to 1.0 ±0.01 with ≤4 influences; joint stress poses pass; clips follow naming, frame-rate, loop, additive, and root-motion policy.
- [ ] Godot 4.7.2 import is clean from a fresh cache; `.import` metadata is versioned; no missing resource, invalid animation, material slot, or texture reference remains.
- [ ] Collision, LOD/LOD transitions, shadows, alpha overdraw, draw-call/material cost, and scale are checked in a representative level camera.
- [ ] Performance passes in a release-like build on the named reference hardware; source-to-runtime relationship and screenshots/capture are recorded.

## 9. Visual style discipline

### Palette, silhouette, and material language

- Each project/biome has one approved style sheet with a sampled palette, value hierarchy, shape vocabulary, material references, lighting references, and texture density. Individual levels may vary within it; they do not invent a competing palette or roughness range.
- Per key vista, use the World Design default **70/20/10** composition guide: roughly 70% dominant environment family, 20% secondary family, 10% focal accent. The exact color roles and sample swatches are in the style sheet; it is checked on entry screenshots, not applied as a literal pixel ratio.
- Navigation hues remain limited to the three semantic roles in the World Design doctrine and are reinforced by placement/shape/light/sound. Do not reuse the same accent color for route, hazard, and collectible in one world.
- The project defines a silhouette vocabulary (for example, broad/rounded vs. narrow/angular) and maps each form language to a documented gameplay/story role. The mapping is project-specific; consistency is measured by a reference board and a grayscale silhouette review, not by copying another game's style.
- Material language uses the shared PBR ranges in §4, common bevel widths, repeat scales, and slot limits. A painted-metal surface is still dielectric paint; metal response appears only where bare conductor is exposed.
- At each asset review, place the asset beside two approved neighbors from the same kit and compare at the intended camera distance, grayscale, neutral HDRI, and final world lighting. A single asset may not solve inconsistency by increasing saturation, emission, or material complexity alone.

### Reference board policy

- Maintain one canonical board per project/world under `docs/art/reference_boards/<project_or_world>/`; every new directory gets a README describing scope and source rules.
- Each reference has source URL/creator, access date, licence/use status, and a short annotation: “shape”, “palette/value”, “material”, “lighting”, “wear”, or “animation”. Do not present a collage with no labels or use unlicensed images as texture source.
- Board sections are: scale/silhouette; material/PBR; palette/value; lighting/atmosphere; wear/story; character/animation where relevant. A reference must answer a production question.
- The art director owns the approved board and style sheet. When a new visual direction is accepted, update the canonical board first and identify which previous rules it replaces. Artists do not maintain competing private “source of truth” boards.

## 10. Named issues — quality/performance killers and guards

| Issue | Silent damage | Studio guard / rejection test |
|---|---|---|
| Double axis conversion or wrong model front | Assets face backward, mirrored animation, per-instance rotation fixes multiply. | Ruler/axis test in DCC and clean Godot import; +Y up, model front +Z, scale 1; no corrective root rotation. |
| Triangulation/tangent mismatch | Baked normals seam or shimmer after import. | Freeze triangulation before bake; MikkTSpace; turntable in Godot; inspect seams at grazing light. |
| Baked lighting in base color | Asset fights dynamic/baked level light and looks dirty in other scenes. | Neutral HDRI/light rotation test; albedo review with lighting/AO removed; reject painted shadows/highlights. |
| ORM/color-space swap | Surface becomes metallic plastic, chalk, or noisy specular. | Automated channel manifest + grayscale/channel inspection; R=AO/G=roughness/B=metal, linear. |
| UV overlap where unique bake is required | Unique text/wear/AO vanishes or mirrors; baked lighting leaks. | UV overlap validator by map purpose; UV1 always unique; hero/face UV0 exceptions listed. |
| Excess material slots/unique materials | Draw-call and shader-state count rises silently. | Slot caps; shared `.tres`; worst-room `RENDER_TOTAL_DRAW_CALLS_IN_FRAME` capture. |
| Texture oversizing/no mip/compression review | VRAM spikes, aliasing, blurry mips, platform-specific artifacts. | Texel-density calculation, 3D import preset, mip inspection at distance, memory capture. |
| Over-modeled micro detail | Triangles/shadows cost without visible contribution. | Nearest intended view at 1080p; <2 px and no silhouette/collision/shadow role becomes texture/normal data. |
| Poor weights or leaked control rig | Joint collapse, runtime skeleton clutter, expensive skinning. | Bone count check, 4-influence/normalized weight validator, stress poses, glTF skeleton inspection. |
| Root motion and motor both move actor | Double displacement, foot sliding, collision mismatch. | Clip manifest names one authority; in-engine motion capture; default in-place locomotion. |
| Alpha blend used for foliage/debris | Overdraw and sorting artifacts dominate GPU. | Alpha scissor/cutout first; overlay view; foliage stress capture and transparent-layer cap. |
| Procedural shader stack creep | Shader cost explodes across large visible surfaces. | Fetch-count budget, two-layer default, per-technique A/B GPU capture, low-tier fallback. |
| Imported collision equals render mesh | Static physics slows; moving props collide erratically. | Explicit collision proxy; static vs. movable policy; collision debug view at player scale. |
| Unreviewed generated LOD | Silhouette pops, animation/bone mapping breaks, target disappears. | LOD screenshots at each threshold, animation/skin LOD test, manifest and worst-view check. |
| Tileable surface repeats visibly | Large world looks synthetic and directional repetition becomes a navigation distraction. | 10 m and 20 m tiling test; macro variation/rotation/atlas policy; no unique large textures as first fix. |

## Proposed asset naming scheme and folder contract — approval required

### Naming proposal

Use a stable lowercase `snake_case` **asset ID** of `<class>_<descriptive_name>[_<variant>]`. Class prefixes: `env`, `prop`, `char`, `creature`, `foliage`, `vfx`, and `kit`. No dates, artist initials, `final`, `final2`, or semantic version numbers in filenames; revision history belongs in Git.

| File/object | Proposed pattern | Example |
|---|---|---|
| Asset ID | `<class>_<name>[_<variant>]` | `prop_generator_small_a` |
| Editable Blender source | `<asset_id>_source.blend` | `prop_generator_small_a_source.blend` |
| Runtime model | `<asset_id>_lod0.gltf` (`_lod1`, `_lod2` as required) | `prop_generator_small_a_lod0.gltf` |
| Kit module ID | `kit_<set>_<family>_<form>_<size>_<variant>` | `kit_service_wall_straight_4x3m_a` |
| Collision source | `<asset_id>_collision.gltf` | `prop_generator_small_a_collision.gltf` |
| Texture map | `<asset_id>_<map>[_<resolution>].<ext>`; include resolution only when variants coexist | `prop_generator_small_a_base_color_1k.png` (one of multiple resolutions) |
| Godot material Resource | `mat_<asset_id>_<surface>.tres` | `mat_prop_generator_small_a_painted_body.tres` |
| Animation library/clip | library `<asset_id>_animations`; clip lowercase `snake_case` | `char_runner_animations`; `sprint_loop` |
| DCC collections/objects | `hp_<asset_id>`, `lp_<asset_id>`, `col_<asset_id>`, `socket_<role>` | `lp_prop_generator_small_a` |

The asset ID does not change when the asset is re-exported. A genuinely different silhouette/material function is a distinct variant ID, not a suffix such as `new` or `final`. The `kit_<set>_...` specialization preserves the World Design doctrine's kit IDs; this proposal makes `_lod0` explicit in the runtime filename to match the Charter's model example. If approved, harmonize the World Design doctrine's illustrative base-kit filenames (currently shown without `_lod0`) before kit production.

### Folder contract proposal

```text
source_assets/3d/<domain>/<asset_id>/
├── README.md                  # Ownership, source/edit workflow, licence, export command.
├── <asset_id>_source.blend    # Editable high/low, UVs, rig, and authored actions as applicable.
└── references/
    └── README.md              # Provenance; only licensed/approved working files are kept here.

game/assets/models/<domain>/<asset_id>/
├── README.md                  # Runtime import contract, asset ID, version/profile, validation.
├── <asset_id>_lod0.gltf       # Default glTF Separate mesh/skeleton/clip source.
├── <asset_id>_lod0.bin        # glTF buffer; Git LFS.
├── <asset_id>_<map>[_<res>].* # External maps referenced by the glTF; resolution suffix only for coexisting variants; Git LFS.
├── <asset_id>_lod1.gltf       # Optional reviewed LOD(s), with matching .bin when Separate.
├── <asset_id>_collision.gltf  # Optional explicit collision source, with matching .bin when Separate.
└── *.import                  # Godot import settings; versioned.

game/assets/materials/<domain>/
├── README.md                  # Shared material library contract and PBR channel policy.
└── mat_<asset_id>_<surface>.tres

game/assets/animations/<domain>/<asset_id>/  # Only when clips are deliberately split/shared.
├── README.md                  # Library ownership, source mapping, and validation.
└── <asset_id>_animations.tres # Optional extracted/reusable library; otherwise clips stay in the glTF.
```

Every tracked directory in this contract has a README. Source DCC files and Godot import sources remain separate. Shared textures may stay beside a model package when relative glTF URIs require it; standalone/shared textures follow `game/assets/textures/`. Godot cache remains ignored and is never part of the contract.

**Approval request:** Approve or revise the naming scheme and folder contract above. No 3D asset has been produced in this pass; production starts only after your approval.
