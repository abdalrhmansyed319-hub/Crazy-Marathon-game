# Paceforge Interactive — Studio Charter

**Status:** Awaiting approval<br>
**Charter version:** 1.0<br>
**Effective date:** 2026-11-30<br>
**Scope:** Every production Godot project, system, level, UI screen, and shipped asset.

This is the studio's technical authority. Deviations require a written Architecture Decision Record (ADR) approved by the Technical Director before implementation. This charter defines the standard; it does not create a game project or authorize gameplay implementation.

## 1. Studio identity

**Name:** Paceforge Interactive<br>
**Positioning:** We make responsive, readable 3D games with the technical discipline to ship and run well on real hardware.

### Quality pillars

1. **Responsive feel** — Input, movement, feedback, and state changes are immediate, consistent, and fair. A control that feels unreliable is a defect.
2. **Readable worlds** — Camera, silhouette, lighting, animation, effects, and UI make the important information clear at a glance. Visual spectacle never obscures play.
3. **Technical integrity** — Every system is documented, measurable, maintainable, and within its performance and platform budgets. “It works on my machine” is not acceptance evidence.

## 2. Technical operating model

### Engine and language

- **Standard engine:** Godot **4.7.2-stable**, standard (non-.NET) build, with matching 4.7.2 export templates. This is the highest stable release on the charter date; the official archive lists 4.7.2 as stable and 4.8 as a release candidate, so 4.8 is not production-approved [1](https://godotengine.org/download/archive/) [2](https://godotengine.org/download/archive/4.8-rc1/) [3](https://godotengine.org/download/archive/4.7.2-stable/).
- Pin the editor, CI image, and export templates to that exact patch. Do not open and save the production project in a different engine version without an approved upgrade ADR, compatibility pass, and benchmark run.
- **Renderer:** Forward+ is the default. Mobile or Compatibility is allowed only when the declared platform target requires it and a written ADR demonstrates acceptable visual parity and measured performance.
- **Primary language:** GDScript, using static typing as the default: explicitly typed variables, parameters, return values, signals, and `@export` properties; typed `@onready` references; explicit types for custom Resources. Keep `Variant`-heavy and dynamically typed code out of performance-sensitive paths.
- **C# exception:** C# is prohibited by default. It may be introduced only when a documented requirement cannot be met reasonably in GDScript and a measured prototype proves the need. It must remain behind a narrow, typed boundary with a named owner, build/runtime implications, and an ADR. It is not a second general-purpose gameplay language.

### Architecture rules

- Build from scenes, Resources, and small scripts. Prefer composition over inheritance; inherit only for an engine base class or a stable, justified “is-a” contract.
- One script has one responsibility. A controller, persistence service, UI presenter, and domain rule do not become one `Manager` script.
- Use typed signals for cross-component events and keep dependencies explicit. Direct node references are acceptable inside a deliberately composed scene; cross-system coupling must not depend on undocumented scene-tree searches or global state.
- Keep autoloads to the smallest useful set. The initial allowlist is `GameState` (session state), `SceneRouter` (scene transitions), `AudioService` (global audio requests/buses), and `SaveService` (persistence), and each is added only if the project needs it. Every additional singleton requires an ADR. Autoloads are not service locators, object registries, or homes for gameplay logic.
- Tuneable values belong in typed Resources; larger tables belong in validated JSON/CSV. Do not scatter balance values or magic numbers through scripts. Constants are appropriate for algorithmic invariants, not designer-facing tuning.
- Every system gets a short spec **before code**. The spec records purpose, non-goals, public API/events, data shape, dependencies, ownership, performance budget, and tests. Store it in `docs/systems/`.

### Performance contract

- Target **sustained 60 FPS at 1920×1080 on the project's named mid-range reference hardware**. 60 FPS provides a 16.67 ms end-to-end frame budget.
- Engineering target at feature/content lock is P95 frame time ≤13.3 ms (20% headroom). The non-negotiable release gate is P95 ≤16.67 ms, P99 ≤25 ms, main-thread CPU ≤8 ms P95, and GPU ≤12 ms P95. If CPU and GPU overlap, validate end-to-end frame time rather than adding their budgets; a system may not consume the full frame allowance by itself.
- Each project records its exact reference CPU, GPU, RAM, operating system, driver, resolution, render settings, and benchmark scene in `docs/performance/`. “Mid-range” without a named test machine is not a ship gate.
- No per-frame heap/object/resource allocations in hot `_process` or `_physics_process` paths. Cache node/resource references, reuse collections, and profile any exception. Pool frequently created transient objects only when profiling shows that pooling is warranted; pooling is not automatic ceremony.
- Every level and system must respect the shared budget. Author LODs by projected size and validate transitions; use occlusion culling where blocked views make it useful, then profile its cost. Control draw calls, shadow casters, shader complexity, and transparent overdraw. Evidence comes from release-like builds on target hardware, not editor-only FPS readings.

### World and asset coordinates

- **Scale:** 1 Godot unit = 1 meter.
- **Coordinate basis:** right-handed, +Y up. For cameras/view logic, +X is right and forward is local **−Z**. Oriented glTF assets present their model front along local **+Z** (so the model-local right axis is −X); this is the Godot/glTF model-front convention, not a per-asset exception. Use the model-front basis explicitly in orientation logic; do not confuse it with camera-forward or patch individual models with unexplained 180° rotations. Godot documents this distinction in its model export guidance, and glTF defines its asset front and units in the specification [1](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/model_export_considerations.html) [3](https://registry.khronos.org/glTF/specs/2.0/glTF-2.0.html).
- Runtime orientation is represented by unit quaternions. Angles at engine/API boundaries use radians. A DCC exporter performs axis conversion once; never compensate with a second root rotation, mirrored scale, or per-instance fix.
- Tangent-space normal maps use the glTF/OpenGL convention (+Y green channel). A different convention is not accepted without a documented conversion step.

## 3. Canonical repository and Godot project structure

The Godot project root is `game/`. Editable DCC/source files live beside it under `source_assets/`, never inside the Godot project. The following is the canonical target layout, not a request to materialize these folders now. A directory is created only when needed, and its README is added in the same change.

```text
repo/
├── README.md                         # Repository entry point and quick-start contract.
├── STUDIO_CHARTER.md                 # Studio-wide technical standards.
├── .gitignore                        # Generated, local, and unsafe-to-track file rules.
├── .gitattributes                    # Text normalization and Git LFS policy.
├── docs/                             # Reviewed project and production documentation.
│   ├── README.md                     # Documentation index and authoring contract.
│   ├── architecture/
│   │   └── README.md                 # Architecture maps and cross-system constraints.
│   ├── decisions/
│   │   └── README.md                 # Accepted/rejected ADRs and rationale.
│   ├── systems/
│   │   └── README.md                 # System specifications required before code.
│   ├── art/
│   │   └── README.md                 # Art direction, asset briefs, and content rules.
│   ├── qa/
│   │   └── README.md                 # Test plans, acceptance records, and known issues.
│   └── performance/
│       └── README.md                 # Reference hardware, budgets, captures, and results.
├── source_assets/                    # Editable originals; outside the Godot import root.
│   ├── README.md                     # Source ownership, licensing, and handoff contract.
│   ├── 3d/
│   │   └── README.md                 # Blender/DCC scenes, rigs, and editable 3D originals.
│   ├── textures/
│   │   └── README.md                 # Layered and high-resolution texture originals.
│   ├── audio/
│   │   └── README.md                 # Editable audio sessions and source recordings.
│   └── reference/
│       └── README.md                 # Approved visual references and provenance.
├── tools/                            # Validation and packaging tools; no runtime code.
│   └── README.md                     # Tool invocation, inputs, outputs, and ownership.
└── game/                             # The sole Godot project root.
    ├── README.md                     # Engine pin, open/run/test/export instructions.
    ├── project.godot                 # Versioned engine, renderer, input, and layer settings.
    ├── export_presets.cfg            # Non-secret, reviewed platform export presets.
    ├── addons/                       # Approved third-party/editor extensions only.
    │   └── README.md                 # Add-on versions, licenses, and update policy.
    ├── assets/                       # Approved runtime-ready Godot import sources only.
    │   ├── README.md                 # Import-source and reference contract.
    │   ├── models/
    │   │   └── README.md             # glTF scene/mesh delivery; each asset package documents itself.
    │   ├── textures/
    │   │   └── README.md             # Standalone/shared engine texture sources.
    │   ├── materials/
    │   │   └── README.md             # Reusable, explicit Godot material Resources.
    │   ├── animations/
    │   │   └── README.md             # Reusable animation libraries and clips.
    │   ├── audio/
    │   │   └── README.md             # Runtime audio files and import rules.
    │   └── fonts/
    │       └── README.md             # Runtime font files and fallback families.
    ├── autoloads/
    │   └── README.md                 # Approved global services and their boundaries.
    ├── config/
    │   └── README.md                 # Quality, input, audio, and project configuration Resources.
    ├── data/
    │   └── README.md                 # Typed .tres data and validated JSON/CSV tables.
    ├── levels/
    │   └── README.md                 # Complete playable level scenes and level-specific data.
    ├── scenes/                       # Reusable scene compositions, not complete level flows.
    │   ├── README.md                 # Scene ownership, composition, and instancing rules.
    │   ├── actors/
    │   │   └── README.md             # Reusable actor scenes.
    │   ├── components/
    │   │   └── README.md             # Reusable, single-purpose scene components.
    │   ├── props/
    │   │   └── README.md             # Reusable prop scenes and wrappers.
    │   └── environment/
    │       └── README.md             # Reusable environment and lighting compositions.
    ├── scripts/                      # GDScript organized by domain; scene-bound scripts stay close to owners.
    │   ├── README.md                 # Script style, ownership, and dependency rules.
    │   ├── core/
    │   │   └── README.md             # Small engine-independent domain utilities/types.
    │   ├── actors/
    │   │   └── README.md             # Actor behavior and actor-facing adapters.
    │   ├── components/
    │   │   └── README.md             # Reusable component behavior.
    │   ├── systems/
    │   │   └── README.md             # System orchestration and system-owned logic.
    │   └── ui/
    │       └── README.md             # UI presentation and input-flow logic.
    ├── shaders/
    │   └── README.md                 # Reviewed shaders and material support code.
    ├── localization/
    │   └── README.md                 # Source strings, translation files, and locale QA.
    └── tests/
        └── README.md                 # Automated tests, fixtures, and reproducible test commands.
```

Every tracked directory, including per-asset packages, must contain a `README.md` explaining what belongs there, what does not, who owns it, and how it is validated. Generated/cache directories such as `game/.godot/` are excluded from that rule and must be ignored by Git. Godot-generated `.import` and `.uid` sidecars are source-control metadata and are **not** ignored.

## 4. Naming conventions

Use lowercase `snake_case` for paths and files unless the table calls for a typed class or autoload node name. No spaces, `final_final`, unexplained abbreviations, or numeric versions in filenames. Use version control history for revisions.

| Item | Rule | Example |
|---|---|---|
| Scenes | Descriptive noun/role, lowercase `snake_case`, `.tscn`. Complete levels live in `levels/`; reusable compositions live in `scenes/`. | `runner_character.tscn`, `level_01_start.tscn` |
| Scripts | Filename is lowercase `snake_case.gd`; `class_name` is `PascalCase`; variables/functions are `snake_case`; constants are `UPPER_SNAKE_CASE`. | `runner_movement.gd` / `RunnerMovement` |
| Resources | Prefer text `.tres`; name `<domain>_<concept>_<variant>.tres`. Custom Resource class names are `PascalCase`. Binary `.res` requires a documented reason. | `movement_profile_default.tres` / `MovementProfile` |
| Textures | `<asset>_<map>[_<resolution>].<ext>`. Use map suffixes `base_color`, `normal`, `orm`, `emission`, `mask`, or `height`; add resolution only when variants coexist. | `runner_body_base_color_2k.png`, `runner_body_normal.png` |
| Models | glTF 2.0 only for interchange; lowercase asset name plus explicit LOD/collision role. | `track_barrier_lod0.gltf`, `track_barrier_collision.gltf` |
| Materials | Godot material Resource files use `mat_<asset>_<surface>.tres`. | `mat_runner_body_shell.tres` |
| Animations | Clip names are lowercase `snake_case`, state/action plus qualifier; reusable libraries follow the asset name. | `idle_loop`, `sprint_start`, `runner_locomotion.tres` |
| Signals | Typed, lowercase `snake_case`, event/result-oriented; prefer past-tense completion/change names. | `signal health_changed(current: float, maximum: float)`, `run_completed` |
| Autoloads | Autoload node names are `PascalCase`; backing script filenames remain `snake_case.gd`. | `GameState` → `game_state.gd` |
| Groups | Use a scoped `<domain>_<role_or_capability>` name; groups do not replace typed references. | `actor_player`, `physics_hazard`, `ui_focusable` |
| Input actions | Semantic lowercase `snake_case`; actions describe intent, not a physical key/button. Keep Godot `ui_*` navigation actions separate. | `move_forward`, `jump`, `interact`, `pause`, `ui_accept` |

## 5. Formal Definition of Done

A task is **not done** because it runs locally. The relevant checklist below must be satisfied, reviewed, and recorded. Any exception requires an ADR.

### Code feature

- A reviewed system spec exists before implementation and defines acceptance behavior, public API/signals, dependencies, data ownership, failure cases, tests, and performance budget.
- Work is isolated to one feature branch. GDScript is statically typed; scripts have one responsibility; signals are typed; dependencies are explicit; only approved autoloads are used.
- Tuneable values are Resources or validated data tables. No unexplained magic values, embedded player-facing strings, raw key checks, hidden scene-tree searches, or unapproved global state.
- Automated unit/integration tests cover the behavior where feasible. Any behavior that cannot be automated has a reproducible manual test checklist. Existing tests and the exact-version headless import/parse pass.
- No new warnings, errors, orphaned nodes/resources, or broken references. Any intentional warning or limitation is recorded with an owner and resolution date.
- Hot-path changes have a release-like profiler capture on reference hardware and show no per-frame allocations. The feature has not caused a performance or memory regression against the system budget.
- Required folder READMEs, system documentation, test evidence, and user-facing change notes are updated. A reviewer other than the author approves the change.

### Playable level

- The level brief defines player intent, critical route, expected pacing, start/end state, failure/retry behavior, and any checkpoints or progression rules.
- The level can be entered, completed, failed/recovered, and replayed from a clean launch. No softlocks, unreachable required content, missing collision, invalid spawn, or debug-only dependency remains.
- Navigation, camera sightlines, affordances, lighting, audio cues, enemy/hazard readability, and player feedback have been checked in motion, not only in the editor.
- All assets are final or explicitly approved placeholders; all external references resolve; level-specific choices and exceptions are documented.
- Playtests include a first-time player and a regression pass. The level meets the 60 FPS/1080p budget in a release-like build on the named reference hardware, with capture evidence in `docs/performance/`.
- QA verifies supported quality settings, input devices, and display layouts; sign-off is recorded in the level test record.

### 3D asset

- An approved brief sets intended use, owner/license/provenance, scale, pivot/front, topology and material-slot expectations, LOD/collision requirements, texture limits, and runtime budget.
- Editable originals are retained under `source_assets/` and tracked with LFS where binary. The delivered Godot import source is glTF 2.0 under `game/assets/`; no editable DCC source is copied into the Godot project.
- Scale is real-world (1 unit = 1 meter), transforms and pivots are intentional, front/axes follow the charter, normals/tangents and UVs are validated, and collision geometry is appropriately simple.
- Texture maps use the agreed color-space/channel convention and import class. Required LODs and visibility behavior are checked at target camera distances.
- The asset imports cleanly in Godot 4.7.2, its `.import` metadata is reviewed and versioned, materials/animations look correct in a representative scene, and no absolute/local-cache reference is present.
- The asset passes visual review and its documented draw-call, memory, texture, and triangle budgets on target hardware. License/provenance and source-to-export relationship are recorded.

### UI screen

- A screen spec covers purpose, state flow, empty/loading/error/success states, input/focus rules, hierarchy, and exit/back behavior.
- Layout is container/anchor driven and validated at 1920×1080, 1280×720, and every additional supported aspect ratio/window mode. Essential content is not clipped or hidden behind safe areas.
- Keyboard, mouse, and controller paths are usable; focus order, selection/disabled feedback, remapping, and back navigation are tested. No required action depends on a mouse-only interaction.
- All player-visible text is translatable, uses stable translation keys, handles long strings and plural forms, and has been tested with English plus the project's required RTL locale(s), including Arabic when Arabic is in scope.
- Contrast, text scale, color independence, animation/motion, and audio/visual feedback meet the project's accessibility checklist. Screen-reader behavior is tested where the target platform supports or requires it.
- A reviewer verifies visual consistency, localization, interaction states, and performance in a release-like build. No debug copy, hard-coded player text, or unapproved font/material remains.

## 6. Asset pipeline — external source to runtime reference

### Pipeline stages

1. **Brief and budget.** Record intended use, screen coverage, target device, scale/pivot/front, LOD/collision needs, animation needs, texture/memory limits, material requirements, license, and reviewer in `docs/art/` before production.
2. **Author source.** Blender is the default 3D DCC; another DCC is acceptable if it exports the same standard. Use Substance Painter or an equivalent for PBR texture authoring and a layered 2D tool for source images. Editable `.blend`, layered `.psd`/`.kra`, high-resolution masters, and audio sessions live under `source_assets/`, outside the Godot project. Track binary source with Git LFS.
3. **Validate the source scene.** Use metric units, deliberate origins/pivots, clean object/material names, applied or intentionally preserved transforms, no negative scale, clean topology, required UVs, and only the objects needed for the deliverable. Keep high-poly/source meshes separate from runtime collision proxies. Remove hidden helper geometry, unused materials, test lights, and cameras unless explicitly required.
4. **Export interchange.** glTF 2.0 is the interchange contract. Default to **glTF Separate** (`.gltf` JSON + `.bin` + external image files) so maps remain individually importable and versionable. Use `.glb` only for a documented single-file handoff or where a platform requires it; do not make an embedded texture blob the only editable/runtime texture source. Do not use FBX or OBJ as the production runtime interchange format.
5. **Publish to the Godot project.** Copy only approved, runtime-ready deliverables to `game/assets/<category>/`. A model package lives under `game/assets/models/<domain>/<asset>/`; its `.gltf`, `.bin`, and externally referenced maps stay together so relative glTF URIs remain valid. Standalone/shared textures go under `game/assets/textures/`. Do not manually patch exported glTF JSON; fix the source or the deterministic export step instead.
6. **Import in Godot.** Open/import with the pinned 4.7.2 editor. Review scene import flags, scale, root type, material handling, animation clips, LODs, and collision separately for each asset class. For a GLB with embedded images, extract textures on import so their texture settings can be reviewed independently. Godot documents both per-texture import controls and extraction of embedded glTF textures [1](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_images.html) [5](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html).
7. **Reference and verify.** Reference the delivered source path/UID through a reviewed `.tscn`, `.tres`, or typed resource load. Use a wrapper scene when a model needs gameplay collision, lighting, or composition. Never reference `.godot/imported/`, a machine-specific absolute path, or an editor cache. Verify scale/orientation, normal maps, compression, animation, LOD transitions, and a release export on target hardware.
8. **Version the result.** Commit the editable source, final import source, and reviewed `.import`/`.uid` metadata as applicable. Never commit `.godot/` caches. A change to an imported asset is made at its source and re-exported; generated import caches are never edited by hand.

### glTF 2.0 export settings

- Export the selected asset collection only; keep one asset package per output root. Preserve meaningful hierarchy, object names, skeleton names, material slots, and animation clip names.
- Use meters. Let the DCC glTF exporter perform the one required axis conversion; exported glTF is Y-up. Oriented model front is +Z. Do not rotate the whole scene by hand to “fix” an import.
- Apply object transforms where the asset brief requires clean root transforms. Use no negative scale; avoid non-uniform scale in rigs and physics bodies. Origins must match the intended placement/attachment pivot.
- Export normals and tangents. Generate tangents in the DCC when possible; Godot's glTF import guidance likewise recommends source tangents when available [5](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html). Export UV0 for material maps; add UV1 only when the asset needs baked lighting. Avoid unused UV sets and unused vertex attributes.
- Use glTF metallic-roughness PBR. Base color/emission are color data; normal/roughness/metallic/AO are linear data. When packing ORM, use **R = AO, G = roughness, B = metallic**. Keep texture files external by default. Tangent-space normals use +Y green (OpenGL/glTF).
- Bake supported modifiers before export. Export only required skeletons and clips; bake constraints/procedural DCC animation into supported channels. Animation clip names follow the table in §4. Preserve an intentional rest pose and document root-motion ownership.
- Supply explicit LOD meshes and collision proxies when the brief calls for them. Collision proxies are low-complexity and are not render meshes. A project may generate LODs or collision at import only when the result is reviewed and reproducible.
- Cameras, lights, editor helpers, and DCC-only nodes are excluded unless an approved asset spec specifically needs them.

### Godot texture import classes

These are studio defaults. Apply and review them as per-file import settings; commit the generated `.import` sidecar. Do not rely on an artist's local editor defaults. Godot's guidance recommends mipmaps for 3D use and warns that VRAM compression can produce visible artifacts in 2D, which is why the 2D and 3D policies differ [1](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_images.html).

| Class | Color treatment | Mipmaps | Compression/import mode | Studio rule |
|---|---|---|---|---|
| 3D base color / emission | sRGB | On | VRAM-compressed; high-quality mode where supported and visually justified | Fix alpha borders for cutout maps. Review gradients and translucent edges. |
| Tangent normal | Linear; import as normal map | On | VRAM-compressed normal-map/RGTC path | Use +Y green. Validate under moving light; never apply sRGB to normal data. |
| ORM, roughness, metallic, AO, masks | Linear/data | On when minified in 3D; otherwise document the exception | VRAM-compressed only if channel precision remains acceptable; use lossless for precision-critical masks | Preserve channel packing exactly; never color-correct data maps. |
| 2D/UI color | sRGB | Off by default; enable only for a demonstrated scaling/zoom need | Lossless; no VRAM compression by default | Preserve crisp text-adjacent edges, gradients, and alpha. |
| HDR environment/light data | Linear HDR | As required by the environment workflow | HDR-aware import; no lossy SDR conversion | Validate range, alpha needs, and lighting after import. |

## 7. Engine Configuration Baseline

### Renderer and display

- Forward+ is the desktop/default renderer. A move to Mobile requires a mobile GPU target; a move to Compatibility requires a defined older-GPU/web/platform constraint. Either change needs a renderer-parity test, visual review, performance capture, and ADR.
- Reference output is 1920×1080 at 60 FPS. Use responsive UI containers/anchors and project-defined window/stretch behavior; do not make gameplay or UI depend on one fixed physical display size.
- Renderer, viewport, and quality-tier decisions are project settings, committed and reviewed. Local editor preferences are not the project standard.

### Physics

- Physics tick rate: **60 ticks per second**. Enable physics interpolation for rendered motion between physics ticks.
- Apply forces, move physics bodies, and make authoritative collision decisions on the fixed physics tick. Variable-frame presentation and camera/UI animation must not mutate authoritative physics state.
- Collision layers classify what an object *is*; masks declare what it tests. Use only the named slots below. Unassigned slots remain reserved until a documented project need is approved.

| 3D layer | Canonical name | Typical membership |
|---:|---|---|
| 1 | `world_static` | Static level geometry |
| 2 | `world_dynamic` | Movable physical props |
| 3 | `player_body` | Player body collider |
| 4 | `npc_body` | NPC/AI body colliders |
| 5 | `player_attack` | Player attack/hitbox Areas |
| 6 | `npc_attack` | NPC attack/hitbox Areas |
| 7 | `world_hazard` | Damage/death hazard Areas or bodies |
| 8 | `interactable` | Interaction target Areas |
| 9 | `trigger` | Checkpoint, level, and scripted trigger Areas |
| 10 | `player_projectile` | Player-owned projectile bodies/Areas |
| 11 | `npc_projectile` | NPC-owned projectile bodies/Areas |
| 12–32 | reserved | No ad hoc assignment; extend via a reviewed layer map. |

Each system's spec contains its collision matrix and query masks. Ray casts and overlap queries select only the categories they need. Do not enable every mask “to make sure.”

### Input map

- The Input Map expresses semantic actions, never device-specific implementation. Gameplay consumes intent such as `move_forward`, `jump`, `sprint`, `interact`, and `pause`; keyboard, mouse, and controller bindings map onto those same actions.
- Keep `ui_accept`, `ui_cancel`, and other `ui_*` navigation actions separate from gameplay actions. Do not inspect raw keycodes in gameplay/UI logic.
- Provide keyboard/mouse and controller bindings for supported platforms; plan for rebinding. Keep sensitivity and deadzone values in settings/data, not scattered in scripts. Initial analog-stick deadzone is 0.15 and must be play-tested and user-configurable. Digital inputs do not inherit analog tuning.

### Localization readiness

- English is the source locale. All player-visible text is externalized through stable translation keys and Godot translation resources (`.po` preferred; CSV accepted for flat tables). No UI copy is embedded in scripts or scene literals without an explicit technical reason.
- Support translation expansion, plural forms, locale-aware numbers/dates, font fallback, and right-to-left layout. Validate an RTL layout, Arabic shaping when Arabic is in scope, and long-string wrapping before release. Never build a sentence by concatenating translated fragments.
- Localization QA includes extraction completeness, missing-key reporting, clipping, focus order, punctuation, and screenshots from the target build.

### Standard debug/build profiles

| Profile | Use | Required characteristics |
|---|---|---|
| `dev` | Editor work and local iteration | Debug editor/export, breakpoints and remote inspector enabled, useful diagnostics, test fixtures available, no secrets. |
| `qa` | Regression, acceptance, performance comparison | Release-like project settings and target renderer; diagnostics/profiling markers available; reproducible build/version; no editor-only dependencies. |
| `release` | Candidate and shipping artifact | Release export template, no debug UI or remote debugging, signed through CI secret storage, symbols archived separately, asset/import/test checks complete, build ID and artifact checksum recorded. |

Export presets are explicit per target and versioned only without credentials. Signing keys, passwords, and other secrets come from CI secret storage, never the repository. CI and local release validation use the pinned engine/export templates.

## 8. Version control and documentation policy

### Git workflow

- Git is authoritative. Use one feature per feature branch and one reviewable feature-sized change per commit; do not bundle unrelated code, art, and cleanup. Branch patterns are `feature/<ticket>-<slug>`, `fix/<ticket>-<slug>`, and `content/<ticket>-<slug>`; each branch has one declared scope.
- Commit messages use Conventional Commit types: `feat`, `fix`, `content`, `level`, `ui`, `perf`, `refactor`, `test`, `docs`, or `chore`, with a focused scope. Examples: `docs(charter): define engine and asset standards`, `feat(input): add remappable action map`.
- Pull requests state purpose, tested engine/build profile, test evidence, performance impact, and known limits. Keep generated builds, exports, editor caches, and credentials out of Git.

### Git LFS, ignore, and attributes

Git LFS is mandatory for binary source and runtime assets. Track at minimum: `*.blend`, `*.psd`, `*.kra`, `*.tif`, `*.tiff`, `*.exr`, `*.hdr`, `*.glb`, `*.bin`, `*.png`, `*.jpg`, `*.jpeg`, `*.webp`, `*.wav`, `*.ogg`, `*.mp3`, `*.flac`, `*.ttf`, and `*.otf`. Add other non-diffable binary formats before committing them. Keep text glTF (`*.gltf`), Godot text scenes/resources (`*.tscn`, `*.tres`), GDScript, JSON, CSV, PO, `.import`, and `.uid` in normal Git with LF line endings. Prefer text `.tres` over binary `.res`.

The committed `.gitignore` must exclude at least `game/.godot/`, `game/export/`, root `build/` and `dist/`, OS/editor temp files, backups, and DCC autosave files such as `*.blend1`/`*.blend2`. It must **not** ignore `source_assets/`, `*.import`, `*.uid`, `project.godot`, scenes, Resources, or export presets. The committed `.gitattributes` declares `filter=lfs diff=lfs merge=lfs -text` for binary asset patterns and `text eol=lf` for source/document formats. Every contributor and CI runner must have Git LFS installed and hydrated before import/test/export.

### Documentation gates

- Every tracked folder has a README with its contract; generated caches are the explicit exception.
- Every system has a brief spec before implementation. System specs live in `docs/systems/`; architectural exceptions and renderer/language/version decisions live in `docs/decisions/` as ADRs.
- Specs and READMEs state the owning team/role, accepted inputs/outputs, dependencies, validation command/checklist, performance budget, and content that is prohibited in that directory/system.

## 9. Studio-wide invariants — rejection criteria

Work is rejected and returned for correction if any of these are violated:

1. The project is opened, built, or exported with an unapproved engine patch/template, or a release-candidate engine is used.
2. Forward+ is changed without an approved platform rationale, renderer parity check, and benchmark evidence.
3. GDScript is left dynamically typed in production paths, a C# subsystem lacks its documented proof/boundary, or a script has multiple unrelated responsibilities.
4. Code starts before its system spec; a tracked folder lacks its README; or an exception has no ADR/owner.
5. Editable DCC/source files are mixed into `game/`, a runtime model is delivered outside glTF 2.0, or an asset violates the scale, axis, front, rotation, or color-space convention.
6. Tuneable values, player-facing text, or input/device assumptions are hard-coded instead of using typed data, localization, and semantic actions.
7. A hot path allocates per frame, a system misses its measured budget, or required LOD/occlusion/performance validation is absent.
8. A global/autoload dependency is added without approval, a collision layer is assigned ad hoc, or cross-system coupling is undocumented.
9. A binary asset is committed outside Git LFS, generated caches/builds are committed, import metadata is missing, or credentials appear in Git.
10. A feature, level, asset, or UI screen fails its Definition of Done, test evidence, or review gate.

**Approval requested:** Confirm this charter as the studio baseline. Once confirmed, the next role can proceed under it; no game, level, asset, or gameplay implementation has been started in this turn.
