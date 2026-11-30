# Gameplay Programming Doctrine and Reusable Systems Library

**Status:** Proposed; awaiting approval of the module build order<br>
**Authority:** `STUDIO_CHARTER.md`<br>
**Scope:** Product-agnostic Godot 4.7.2 gameplay capability. This document defines contracts; it does not implement the game or the library.

## Governing decisions

- No charter conflict is identified. The player motor remains typed GDScript and CharacterBody3D-based; content values live in Resources; the communication default is explicit typed signals; a global EventBus remains opt-in and ADR-gated because it would add an autoload beyond the charter's initial allowlist.
- These systems are composed from scenes, Resources, and one-responsibility scripts. They do not assume the design of Crazy Marathon or any particular game's mechanics.
- All time values, movement values, caps, radii, and scoring curves are typed Resource properties. Numeric values below are proposed starter defaults or profiling gates, not literals to scatter through runtime scripts.
- **No executable gameplay/library scripts are included in this pass.** Code samples are illustrative contracts for future approved modules, not production files.

## 1. 3D player controller

### Short spec

The player motor is the sole authority for player-body motion. It consumes semantic intent, performs grounded 3D locomotion in `_physics_process()`, reports movement state, and exposes presentation data to camera and animation components. Input device interpretation, animation evaluation, interaction actions, and UI presentation are separate responsibilities.

The standard reusable view is a third-person orbit rig with collision-aware spring arm. A game may select another camera profile without rewriting the motor. Forward/view logic uses the Charter's Godot camera basis (−Z); imported visual models use the glTF model-front basis (+Z) behind one explicit, reviewed model-front adapter.

### Scene and class contract

```text
PlayerActor.tscn
PlayerActor             CharacterBody3D — CharacterMotor.gd; sole physics/motion authority
├── PlayerController    Node — player enable/lockout/lifecycle orchestration
│   └── InputAdapter    Node — maps InputMap actions into a reused CharacterIntent
├── CollisionShape3D    CapsuleShape3D; standing/crouched shape source
├── CameraRig           Node3D — yaw, independent from visual animation
│   └── PitchPivot      Node3D
│       └── SpringArm3D — camera obstruction handling
│           └── Camera3D
├── VisualRoot          Node3D — imported model-front adapter
│   ├── AnimationPlayer imported clips only
│   ├── AnimationTree  presentation graph
│   └── AnimationBridge Node — the sole writer to AnimationTree parameters
├── GroundProbe         ShapeCast3D/RayCast3D only if the motor profile needs it
└── StepResolver        optional; absent unless level design requires custom step-up
```

| Contract element | Standard |
|---|---|
| Tuning Resource | `PlayerMovementProfile`: walk/sprint/crouch speeds, ground/air acceleration, braking, gravity, jump speed, coyote window, jump buffer, floor angle/snap, crouch dimensions, and optional step height. Use typed `@export` fields and inspector ranges; validate cross-field constraints. |
| Input Resource | `PlayerInputProfile`: semantic `StringName` actions (`move_*`, `look`, `jump`, `sprint`, `crouch`) plus hold/toggle preferences. Physical bindings stay in Project Settings/Input Map. |
| `CharacterIntent` | Preallocated typed intent object with `move: Vector2`, `jump_pressed: bool`, `sprint_requested: bool`, and `crouch_requested: bool`. Player and AI update/reuse it; the motor copies its values into cached fields and consumes edge flags once. |
| Player controller | Owns player-specific control enable/lockout and forwards semantic intent to the motor. Public API: `set_control_enabled(enabled: bool) -> void`; it does not write velocity or run collision movement. |
| Input adapter | Reads semantic InputMap actions, creates/owns one `CharacterIntent` instance, mutates it in place, and supplies look input. No raw keycodes and no per-frame intent-object creation. |
| Motor public API | `set_intent(intent: CharacterIntent) -> void`; `apply_external_impulse(impulse: Vector3) -> void`; `reset_motion() -> void` for explicit lifecycle operations. Other systems do not set `velocity` directly. |
| Signals | Motor: `grounded_changed(is_grounded: bool)`, `jumped()`, `landed(floor_normal: Vector3)`, `posture_changed(is_crouched: bool)`. Player controller: `control_enabled_changed(is_enabled: bool)`. |
| Camera API | `CameraRig.set_look_intent(look_delta: Vector2) -> void`; camera tuning is a typed `PlayerCameraProfile`. Mouse capture/release belongs to an input/UI owner, not the motor. |
| Animation adapter | `PlayerAnimationBridge` receives grounded state, posture, local planar speed, vertical speed, and jump/land events. It does not read InputMap or change body velocity. |

### Movement doctrine

- Call `move_and_slide()` once per physics step after applying intent, gravity, and vertical/horizontal acceleration. Use `is_on_floor()` and the collision normal after movement as the authoritative grounded result. A foot probe may anticipate an edge or landing, but it does not override CharacterBody3D collision state.
- Keep floor behavior explicit in the profile: grounded motion mode, `floor_max_angle`, `floor_snap_length`, and `floor_constant_speed`. The default profile aims for predictable, constant commanded speed on traversable slopes; any gravity-driven slide is a separate design requirement. `floor_snap_length` must be scale-appropriate and must not glue the actor to a wall or steep face.
- Maintain coyote and jump-buffer windows as physics-time countdowns owned by the motor. Proposed starting values are 0.10 s coyote and 0.12 s buffer, editable through `PlayerMovementProfile`. Refresh the coyote window only from the preceding valid floor result; consume both windows on a successful jump. A press is buffered until the next eligible physics step or expiry. The input adapter normalizes mouse-motion and stick input into one look intent. The test suite must cover the update order at 60 Hz, including press-before-landing and leaving a ledge.
- Sprint is a ground speed mode/modifier, not a second movement implementation. Default activation is hold-to-sprint; stamina is a separate component only if the game design requires it. Crouch is a posture with its own speed and capsule shape; a stand request is rejected while an upward clearance query is blocked. Preserve the capsule's ground contact when changing height.
- Use CharacterBody3D floor/slope handling first. There is no custom step-up solver by default. If level design requires discrete step traversal, add a separate `StepResolver` with a typed maximum rise: detect the low forward obstruction, test upward headroom, sweep forward at the raised height, then sweep down to a valid floor. Accept only a valid floor normal and a rise within budget. It must be independently tested and disabled when not needed.
- Run authoritative body movement and jump decisions at 60 Hz. Camera rotation may consume look input at render cadence, but its transform must remain interpolation-safe. Do not allocate arrays, temporary nodes, query objects, or Resources in the motor hot path.
- Animation is downstream presentation. The `AnimationTree` receives motor state, not input intent. Root motion is off by default. If an animation-driven game later enables root motion, that animation mode becomes the sole displacement authority for its declared states; code velocity and root-motion displacement must never both move the same actor.

Illustrative `CharacterMotor` jump-window logic (not a source file):

```gdscript
var _jump_buffer_remaining_s: float = 0.0
var _coyote_remaining_s: float = 0.0

func _queue_jump(buffer_seconds: float) -> void:
    _jump_buffer_remaining_s = maxf(_jump_buffer_remaining_s, buffer_seconds)

func _try_consume_jump(grounded_before_move: bool, delta_s: float, coyote_seconds: float) -> bool:
    if grounded_before_move:
        _coyote_remaining_s = coyote_seconds

    # Check before decrement so a press between physics ticks gets one eligibility check.
    if _jump_buffer_remaining_s > 0.0 and (grounded_before_move or _coyote_remaining_s > 0.0):
        _jump_buffer_remaining_s = 0.0
        _coyote_remaining_s = 0.0
        return true

    _jump_buffer_remaining_s = maxf(_jump_buffer_remaining_s - delta_s, 0.0)
    if not grounded_before_move:
        _coyote_remaining_s = maxf(_coyote_remaining_s - delta_s, 0.0)
    return false
```

Transfer each `CharacterIntent` jump edge into `_queue_jump()` once, then call `_try_consume_jump()` once per physics tick with the floor result from the previous `move_and_slide()`. On `true`, set vertical launch speed before the next `move_and_slide()` and do not also apply gravity on that launch step. This ordering is covered by fixed-step tests.

### Invariants

1. Only the motor (or an explicitly specified root-motion mode) writes the player body's velocity and calls movement APIs.
2. Input, camera, animation, interaction, and motor have separate contracts and are testable independently.
3. Grounding is determined by physics; camera collision and visual animation never decide whether a jump is legal.
4. Jump windows, crouch shape changes, and slope/step tuning are data-driven and deterministic at 60 Hz.
5. The visual model's +Z front is converted once at the visual boundary; the controller does not accumulate per-model yaw corrections.

### Failure modes and verification

- **Likely failures:** double jump due to stale floor state; missed buffered jump from timer ordering; wall/ceiling snap; stand-up clipping; slope jitter; step solver lifting through ceilings; camera clipping through walls; visual facing opposite movement; animation root motion fighting code movement.
- **Automated checks:** fixed-step motor test scene for grounded acceleration, air control, slope limit, coyote expiry, buffered landing, crouch-clearance rejection, and impulse/reset behavior. Run with the same 60 Hz tick as production.
- **Manual QA:** walk/run on flat ground and both slope directions; test ledges at varied frame rates; press jump just before landing and just after leaving an edge; crouch beneath a low ceiling and attempt to stand; traverse the tallest approved step and a taller rejected obstacle; rotate camera through spring-arm obstructions; confirm model front, run direction, and animation remain aligned.

## 2. Gameplay state machine and animation state convention

### Short spec

Use a small enum when a state is a closed, local value with simple transitions and no per-state behavior/data. Use a node-composed FSM when states have distinct entry/exit effects, timers, owned data, interruption policy, or independently testable behavior. Do not choose a node FSM merely to replace a `match`; do not keep a sprawling `match` after state behavior has become independently meaningful.

The AnimationTree is a presentation graph. It never becomes the authority for health, locomotion, AI intent, or interaction eligibility.

### Class/scene contract

| Contract element | Standard |
|---|---|
| Simple state | A typed enum or a few explicitly named booleans for orthogonal facts (grounded, crouched, sprint requested). Use separate axes when states can coexist; do not create a combinatorial enum such as `SPRINTING_CROUCHED_AIRBORNE`. |
| Node FSM | `GameplayStateMachine` Node owns child `GameplayState` Nodes. Each state has `enter(previous: GameplayState)`, `handle_input(event: InputEvent)`, `physics_update(delta: float)`, and `exit(next: GameplayState)` contracts. The machine alone changes the active state and supplies an explicit typed context. |
| FSM public API | `request_transition(next_state: GameplayState, reason: StringName) -> void`; `current_state` is read-only to other systems. Invalid transitions are rejected and reported. |
| FSM signals | `state_changed(previous_id: StringName, current_id: StringName)`; optional `transition_rejected(from_id: StringName, to_id: StringName, reason: StringName)`. |
| Animation scene | `AnimationPlayer` owns imported clips; `AnimationTree` owns blend/state graph; `PlayerAnimationBridge` or `ActorAnimationBridge` is the sole script writer to animation parameters. |
| Animation graph | Default `AnimationTree.tree_root` is an `AnimationNodeStateMachine`; its root playback is cached from `parameters/playback`. State/clip names use lowercase `snake_case` (`idle_loop`, `walk`, `sprint_loop`, `jump_start`, `fall`, `land`, `crouch_idle`). Use a BlendSpace node for continuous speed/direction and explicit transitions for discrete actions. Nested state machines use named, documented parameter paths; do not construct them dynamically. |
| Animation API | Bridge accepts an `ActorMotionSnapshot`/typed values and updates cached parameter paths; `play_action(action_id: StringName) -> bool` is reserved for one-shot authored actions. It never receives a raw input event. |

### Invariants

- State ownership is singular; only the FSM changes the current state.
- A transition has explicit preconditions, entry/exit ordering, and interruption policy. Same-state requests are no-ops unless the state declares a re-entry action.
- State IDs are stable `StringName`s for diagnostics, not unvalidated arbitrary strings.
- Animation graph changes cannot cause gameplay state transitions. Gameplay signals can request animation; animation completion can notify an owning action but cannot silently mutate global state.
- `AnimationTree` parameter paths are cached on ready and validated once. Never build parameter-path strings or search the scene tree every frame.
- Root-motion ownership is mutually exclusive with code-driven displacement per state.

### Failure modes and verification

- **Likely failures:** state transition reentrancy; forgotten exit cleanup; stale timer after interruption; duplicate state ownership; animation graph path typo; animation lock preventing a land/death transition; `AnimationTree` disabled or uninitialized; root motion double-applied.
- **Automated checks:** transition-table tests for allowed/denied edges, interruption cleanup, and same-state requests; scene smoke test verifies required AnimationTree parameters exist and graph playback is active.
- **Manual QA:** force every state transition, interrupt each one-shot with landing/hit/death where allowed, verify no animation dead-ends, verify crouch/sprint/jump blends at minimum and maximum speed, and compare collision/visual facing in every locomotion state.

## 3. Interaction system

### Short spec

Default target acquisition is a center-screen `RayCast3D` from the active camera, limited by an `InteractionProfile` and collision layer `interactable` (layer 8). The ray is authoritative for focus and use. Area overlap is allowed for proximity-only interactions or candidate discovery, but it must resolve to the same interface and deterministic target-selection rules; an Area alone does not silently authorize an interaction through a wall.

Common interactables are assembled from a reusable component, an `InteractionDefinition` Resource, and existing action Resources. Designers can add and tune instances without writing code when the required action already exists in the library. A genuinely new behavior requires a programmer-owned action/system spec first.

### Class/scene contract

```text
InteractableProp.tscn
InteractableRoot        Node3D or appropriate body
├── VisualRoot          visual scene/materials
├── CollisionShape3D    physical collision, if needed
├── InteractionArea     Area3D, layer 8, used by the camera ray
│   └── CollisionShape3D
└── Interactable        InteractableComponent with an explicit hit-area reference

PlayerActor
└── InteractionController
    ├── RayCast3D       camera-aligned query; collide with Areas, layer 8 only
    └── PromptPresenter UI-facing signal adapter; actual HUD remains in UI scenes
```

| Contract element | Standard |
|---|---|
| `InteractionProfile` | Typed Resource: range, collision mask, hold/cooldown policy, target priority rules, input action name, and optional angle tolerance. Defaults are tuned per project, not embedded in script. |
| `InteractionDefinition` | Typed Resource: stable `interaction_id`, localized prompt/verb keys, hold duration, one-shot/repeatable policy, and a typed `InteractionAction` Resource. No raw player-facing text. |
| `InteractionContext` | Immutable, request-scoped typed data: actor, target component, target stable ID, and any explicitly authorized source data. Constructed on interaction requests, never per frame. |
| `InteractionAction` | Immutable, stateless Resource for a supported reusable action; typed execution contract `execute(context: InteractionContext) -> InteractionResult`. Hold progress, cooldown, and per-instance status belong to the controller/component, never the shared Resource. New action types are code-owned and spec-first. |
| `InteractableComponent` | Node attached to a target; explicit `@export` references to definition and hit Area; stable instance ID where save persistence is required. Contract: `can_interact(context: InteractionContext) -> bool`, `begin_interaction(context) -> void`, `cancel_interaction(context, reason: StringName) -> void`, `complete_interaction(context) -> InteractionResult`. |
| `InteractionController` | Owns focus, LOS, range, input request, hold progress, cancellation, and revalidation at completion. Public API: `set_enabled(enabled: bool) -> void`, `request_interaction() -> void`, `cancel_current_interaction(reason: StringName) -> void`. |
| Signals | `focus_changed(previous: InteractableComponent, current: InteractableComponent)`; `prompt_changed(prompt_key: StringName, hold_seconds: float)`; `interaction_started(target_id: StringName)`; `interaction_completed(target_id: StringName)`; `interaction_failed(target_id: StringName, reason: StringName)`. |
| Prompt UI | Receives focus/progress/result signals through a presenter or direct scene-local connection. It resolves translation keys and displays progress; it does not call the target's action directly. |
| Designer extension | Configure an existing `InteractionAction` Resource (e.g. open, collect, activate, read dialogue), prompt keys, hold time, and save ID. New reusable action types require code review; new content instances do not. |

### Invariants

- Focus selection, visibility, range, enabled state, and permissions are checked again when interaction completes. A stale prompt is never authority.
- Only the interaction controller issues a request; an interactable owns its action and reports a typed result.
- The player-facing prompt is localized and is not an interaction dependency. Missing UI cannot prevent a valid action; missing action configuration must fail closed.
- Holding actions have explicit begin/complete/cancel semantics. Leaving range, losing LOS, releasing input, disabling control, or target destruction cancels them deterministically.
- No `get_nodes_in_group()` scan per frame. Use the ray target, a bounded overlap set, or an explicitly owned registry.

### Failure modes and verification

- **Likely failures:** ray hits a decorative collider instead of the Area; parent resolution picks the wrong component; target disappears during a hold; prompt persists after LOS loss; two targets tie for focus; action fires twice; a designer leaves an invalid action Resource or missing translation key.
- **Automated checks:** range/LOS/disabled/hold-cancel tests; one-shot action is invoked exactly once; missing definition/action is rejected by the data validator.
- **Manual QA:** target two overlapping objects and verify deterministic selection; occlude the target; move out of range during a hold; disable the target between prompt and request; test keyboard/controller input; verify localized prompt, progress, cooldown, and failure state.

## 4. Events, signals, groups, and EventBus policy

### Short spec

Signals are the default communication mechanism. Dependencies stay visible in scene composition and typed references. Groups classify nodes or support bounded discovery; groups are not a hidden dependency-injection system. The library does **not** install a global EventBus by default.

An EventBus is considered only for low-frequency, completed domain facts with at least three independently owned listeners and no response expected. If it must be a global autoload, it is an additional singleton and requires an ADR under the Studio Charter.

### Class/scene contract

| Mechanism | Contract |
|---|---|
| Direct typed signal | Default for owner/child, sibling, or known system communication. Connect in `_ready()` or at composition time. Prefer explicit connection ownership and document who disconnects persistent listeners. |
| Groups | Use charter names such as `actor_player`, `physics_hazard`, `ui_focusable`. Query only at lifecycle boundaries or through an owned cache; narrow by layer/type after discovery. |
| Optional `GameEvents` | Not present in the initial allowlist. If an ADR approves it, expose a finite catalog of typed signals such as `level_completed(level_id: StringName, result: LevelResult)`. No `emit(event_name: StringName, payload: Dictionary)`, stringly typed message bus, or unrestricted event registry. |
| Public API | Commands/requests are direct typed method calls. Signals/events report facts; they do not return values or promise synchronous transaction ordering. |

### EventBus is forbidden when

- The sender expects a return value, authorization decision, or completion acknowledgment.
- A direct typed reference or signal connection is already available inside the composed scene.
- There is one known receiver, the event is high-frequency/per-frame, or ordering/lifetime is correctness-critical.
- The bus would hide a required dependency, replace an interface, broadcast mutable `Node` state, or route arbitrary commands.
- The event is an implementation detail that should remain local to one system.

An ADR must identify the domain fact, independent producers/consumers, expected frequency, ordering/lifetime semantics, tests, and why direct signals are insufficient. The bus owner maintains a typed catalog and removes unused events.

### Invariants and failure modes

- **Invariants:** typed payloads; explicit ownership; no dynamic event-name dispatch; no per-frame broadcast; bus subscribers do not become hidden prerequisites; groups are not the command path.
- **Likely failures:** signal connected twice; listener lifetime longer than intended; event emitted before listener setup; hidden ordering assumption; group lookup misses newly spawned nodes; bus event name/payload changes without compile-time failure.
- **Automated checks:** connect/disconnect lifecycle tests; assert group membership for registered scene types; compile-time typed signal connections; bus contract tests only if an ADR has approved one.
- **Manual QA:** change scenes while listeners are active; spawn/free grouped nodes; verify one event has one intended effect; confirm a failed listener cannot block the producer; confirm event log is absent from shipping builds.

## 5. Data-driven gameplay Resources

### Short spec

Runtime definitions are immutable typed Resources edited in the Godot Inspector. Designers create `.tres` instances; GDScript owns behavior and validation. JSON/CSV is reserved for bulk/tabular data and must pass schema validation before use. Runtime state is separate from shared definition Resources; never mutate a shared definition to represent one actor's current state.

### Standard Resource catalog

| Resource type | Inspector-owned fields (typed examples) | References and validation |
|---|---|---|
| `WeaponDefinition` | Stable ID, display-name key, icon, damage, cooldown, range, fire mode, projectile/effect scene, tags. | Require unique ID; positive timing/range; nonnegative damage; valid scene type; localized key exists. |
| `EnemyDefinition` | Stable ID, actor `PackedScene`, health/movement profile, AI profile, perception profile, loot table, tags. | Scene root has expected actor contract; values in allowed ranges; references resolve; IDs unique. |
| `LootDefinition` / `LootTable` | Item definition, quantity bounds, weighted entries, guaranteed/optional drops. | Positive weights; valid min/max; no missing item IDs; probability/weight policy declared; deterministic seed policy documented. |
| `DialogueGraph` / `DialogueNodeData` | Stable graph/node IDs, speaker key, line translation key, typed choices, conditions/actions by known ID. | Unique node IDs; all edges resolve; no invalid required start node; localization keys exist; unreachable nodes reported; cycles allowed only where intentional. |
| `SpawnTable` / `SpawnEntry` | Actor definition, weight, count limits, spawn tags/conditions, cooldowns, optional seed. | Positive weights; references valid; per-level caps present; total active-spawn budget is explicit. |
| `PlayerMovementProfile`, `AIProfile`, `InteractionDefinition`, `SaveSchema` | System tuning/config described in their respective sections. | Reuse the central validator; no duplicated magic values in scripts. |

Use `@export_range`, typed enums, typed arrays, and typed Resource references to make valid content easy to author. Inspector ranges improve authoring but are not the validation boundary; cross-resource constraints still require the validator.

### Illustrative GDScript — typed definition pattern

This is a contract example, not a committed implementation file:

```gdscript
class_name WeaponDefinition
extends Resource

# Stable IDs survive renames and are the key used by saves and content tables.
@export var id: StringName = &""
@export var display_name_key: StringName = &""
@export_range(0.0, 1000.0, 0.1) var damage: float = 0.0
@export_range(0.01, 60.0, 0.01) var cooldown_seconds: float = 0.25
@export var projectile_scene: PackedScene

func validate_data() -> PackedStringArray:
    var errors: PackedStringArray = PackedStringArray()
    if id == &"":
        errors.append("id is required")
    if display_name_key == &"":
        errors.append("display_name_key is required")
    if damage < 0.0:
        errors.append("damage cannot be negative")
    if cooldown_seconds <= 0.0:
        errors.append("cooldown_seconds must be positive")
    return errors
```

### Validation and invariants

- `ResourceCatalogValidator` runs from a deliberate editor command and in headless CI. It walks approved content roots, checks IDs, ranges, required references, type contracts, localization keys, graph edges, and spawn/loot constraints; it returns file/resource/field paths in every error.
- Validation is read-only. It must not silently rewrite artist/designer data. Warnings have a reason; error-level findings fail CI and prevent a content commit from being accepted.
- Definition Resources are immutable after load. Per-instance health, cooldown, ownership, random state, and current dialogue node live in runtime components/snapshots.
- Runtime systems load/cache definitions at setup, not every physics frame. Do not parse JSON/CSV or allocate transient Resource duplicates in a hot path.

### Failure modes and verification

- **Likely failures:** duplicate IDs; broken PackedScene; invalid weights; dialogue edge typo; translation key missing; shared Resource mutated by one enemy; wrong scene root type; JSON table parsed with a different schema.
- **Automated checks:** validator fixture set with valid and invalid Resources; run it headlessly; test Resource load and round-trip for each schema; test stable-ID uniqueness.
- **Manual QA:** create/edit each Resource type in Inspector; verify ranges/tooltips and referenced subresources; intentionally break one ID, one reference, and one translation key and confirm precise actionable errors; confirm invalid content does not partially enter play.

## 6. Save/load architecture

### Short spec

`SaveService` is the only filesystem owner for player save slots. It serializes explicit, versioned value snapshots to JSON under `user://`; it does not serialize the scene tree, arbitrary Objects, or live Node references. The current scene/session composes a typed `SaveSnapshot` from participating systems and passes it to the service.

### Class contract

| Contract element | Standard |
|---|---|
| `SaveSnapshot` | Typed value DTO with schema version, stable player/progression/settings data, and maps keyed by stable content/persistent IDs. It contains no Node, Object, RID, instance ID, or cached Resource pointer. |
| `SaveService` | Charter-allowlisted autoload only when persistence is required. Public API: `save_slot(slot_id: StringName, snapshot: SaveSnapshot) -> SaveResult`; `load_slot(slot_id: StringName) -> SaveLoadResult`; `has_slot(slot_id: StringName) -> bool`; `delete_slot(slot_id: StringName) -> SaveResult`. |
| `SaveCoordinator` | Scene/session-owned component exposes `capture_snapshot() -> SaveSnapshot` and `restore_snapshot(snapshot: SaveSnapshot) -> RestoreResult` through explicit participant contracts. It does not ask the SaveService to crawl the live scene tree. |
| Signals | `save_completed(slot_id: StringName)`; `save_failed(slot_id: StringName, reason: StringName)`; `load_completed(slot_id: StringName)`; `load_failed(slot_id: StringName, reason: StringName)`. Results carry a typed snapshot/error code, not a generic mutable dictionary. |
| File envelope | JSON with `schema_version`, `slot_id`, build/save metadata, and a validated payload. Slot paths are constructed from a validated ID under `user://saves/`; never accept arbitrary file paths from content or UI. |

### Serialization and migration rules

- **Serialize:** progression/unlocks, inventory IDs and quantities, settings and rebinds, selected difficulty, checkpoint/scene ID, and persistent world-object state keyed by stable authored IDs. Save only the fields a system's spec declares durable.
- **Do not serialize:** live nodes, NodePaths, instance IDs, physics RIDs, velocities, animation blend/current frame, navigation paths, transient cooldowns/timers, projectiles/particles, cached resources, or state derivable from definitions. Save an RNG seed only if a specific feature requires deterministic continuation.
- Every file has an integer `schema_version`. Migrations are pure, deterministic, one-version-at-a-time transformations (`v1 → v2 → v3`), each tested against a checked-in fixture. Never skip a migration or edit a fixture to match broken code.
- Unknown newer schemas fail closed: preserve the source file, report an actionable unsupported-version result, and do not overwrite it. Corrupt/truncated data is retained for recovery; it is never silently replaced with a new-game save.
- Write a validated temporary file, flush, preserve a last-known-good backup, and atomically replace the slot where the platform supports it. A failed write must not destroy the previous valid save. Saves occur at explicit lifecycle points or debounced user-setting changes, never every frame.
- JSON is untrusted input. The codec maps typed snapshots to JSON-safe scalars, arrays, and dictionaries (for example, `StringName` IDs to strings and `Vector3` values to fixed three-number arrays in meters). Parse and validate types, IDs, ranges, counts, and payload size before applying state. Do not use object-capable binary deserialization for player save files.

### Invariants, failure modes, and verification

- **Invariants:** only SaveService performs save-file IO; the caller owns snapshot composition; IDs are stable; migrations are sequential/pure; a valid previous save survives a failed write; no save mutation is applied until the full payload validates.
- **Likely failures:** disk full/permission denial; interrupted write; malformed/schema-mismatched payload; older migration fixture regresses; a renamed ID loses progress; corrupt file overwrites the backup; restore order applies world state before its scene exists.
- **Automated checks:** save/load round-trip; migrations for every prior schema; corrupt/empty/unknown-newer payloads; duplicate/invalid stable IDs; simulated write/rename failures; verify source file and backup preservation.
- **Manual QA:** save/load each slot from title and in-level states; update from each supported old schema; terminate during a write; test a read-only/full storage location; verify a failed/corrupt load offers recovery and does not erase the last good save.

## 7. 3D AI: navigation, perception, decision, and population

### Short spec

AI chooses intent; the shared CharacterMotor owns physical movement. Default decision-making is **utility scoring**, not a generic behavior tree. It fits reactive 3D agents with competing goals and can be profiled/data-tuned without a deep node hierarchy. Behavior trees are an exception for explicitly authored, long, branching sequences (e.g. a scripted encounter), not the default combat/ambient brain.

### Class/scene contract

```text
AIActor.tscn
AIActor                 CharacterBody3D — shared CharacterMotor / collision authority
├── NavigationAgent3D   path query and optional avoidance
├── PerceptionSensor    vision/hearing, layer masks from AIProfile
├── UtilityBrain        selects an AIAction from perceived facts
├── AIActionHost        runs one selected action; emits a reused CharacterIntent
└── VisualRoot          animation presentation driven from motor state

LevelRoot
└── SpawnDirector       level-owned budgets, spawn tables, relevance/despawn policy
```

| Contract element | Standard |
|---|---|
| `AIProfile` Resource | Decision interval, scoring curves/weights, hysteresis, action cooldowns, sight/hearing ranges, FOV, perception masks, navigation layers/tolerances, stuck thresholds, movement profile, and active-tier policy. Typed and validated. |
| `NavigationAgent3D` | `target_position` changes only when goal/target meaningfully changes. Call `get_next_path_position()` once per physics tick while navigating. Move the CharacterBody3D toward the returned path point; the NavigationAgent does not move the actor. Enable avoidance only where measurements and collision behavior justify it. Consume `velocity_computed` when avoidance is enabled. |
| `PerceptionSensor` | Vision candidate filtering by range/FOV and layer/group, then occlusion ray query; hearing receives a bounded `NoiseStimulus` (source ID, position, intensity, channel). Emits `stimulus_sensed(stimulus: PerceptionStimulus)` and `target_visibility_changed(target_id: StringName, is_visible: bool)`; it reports facts, not decisions. |
| `UtilityBrain` | Public API `set_context(context: AIContext) -> void`; signal `action_changed(previous_id: StringName, current_id: StringName)`. Scores actor-owned `AIAction`s at the profile's decision interval (proposed default 0.2 s / 5 Hz); path following remains physics-rate. Current action persists unless interrupted or a challenger exceeds it by configured hysteresis. Tie-break is deterministic. |
| `AIActionDefinition` / `AIAction` | Immutable Resource stores stable action ID and scoring/tuning data. An actor-owned `AIAction` Node implements `score(context: AIContext) -> float`; `begin(context) -> void`; `tick(context, delta: float) -> ActionStatus`; `end(reason: StringName) -> void`. Runtime action state is never stored on the shared definition Resource. The action requests `CharacterIntent`; it never writes body velocity. |
| `SpawnDirector` | Level-owned Node with typed `SpawnTable` and `SpawnBudget` Resources. `SpawnBudget` defines active total/per-zone caps, spawn rate, and relevance-tier distances from benchmarked project limits. API: `request_spawn(entry_id: StringName, transform: Transform3D) -> SpawnResult`; emits `spawned(actor_id: StringName)` and `spawn_denied(reason: StringName)`. |

### Navigation and perception rules

- Ensure the navigation map/regions are synchronized before requesting a path. A target must be valid and inside a navigable region; report no-path/stuck states rather than repeatedly resetting the same target each frame.
- `get_next_path_position()` is sampled on the fixed physics tick. The motor follows a bounded desired velocity and resolves collision. Navigation completion, path invalidation, and stuck detection have explicit time/distance thresholds in `AIProfile`.
- Vision checks are staggered across agents and have a query budget. First filter by distance/FOV and target category; only then raycast occlusion. Do not cast one ray per agent per render frame.
- Hearing uses world/level-scoped stimuli and range/intensity checks; it does not become a global high-frequency EventBus. Noise producers expose a typed API and the level's perception relay distributes only to relevant sensors.
- Utility scores are normalized and inspected in dev builds. Hysteresis and minimum action commitment prevent action flapping. A high-priority interrupt (death, damage, target lost) is an explicit fact/transition, not a hidden score side effect.

### Spawn/despawn budget

- No universal “safe enemy count” is assumed. Each project measures its maximum active agents in the reference stress scene and stores a hard cap in `SpawnBudget`.
- Spawn requests are rate-limited (default maximum one activation per physics frame unless a measured/approved batch is required), checked against per-level and per-zone caps, and use a seeded selection policy where reproducibility matters.
- AI runs in explicit relevance tiers: full perception/decision/navigation near active play; reduced decision/perception at medium relevance; abstract or dormant state outside relevance. Dormant agents do not keep full-rate physics/path queries.
- Despawn only when the actor is outside its relevance policy and has no required persistent state, encounter role, audible/visible consequence, or save obligation. Persist stable state before release. Pool only after churn is measured and lifecycle reset is tested.

### Invariants, failure modes, and verification

- **Invariants:** AI intent never bypasses the shared motor; decisions are lower-rate than physics; target/path changes are event/threshold-driven; perception and spawn budgets are explicit; action switching is deterministic and debounced.
- **Likely failures:** nav map not ready; agent has no path; repeated target reset; avoidance velocity never consumed; target seen through a wall; utility oscillation; hearing flood; spawn bursts; despawn loses mission state; dormant AI retains active timers.
- **Automated checks:** score ordering/tie-break/hysteresis; action begin/end exactly once; no-path/stuck state; vision FOV/occlusion and hearing threshold; spawn cap/rate-limit; save-persistent actor survives deactivation/reload.
- **Manual QA:** bake/reload navigation; block and unblock routes; place targets at FOV/range boundaries; verify occlusion and sound investigation; provoke competing goals to check hysteresis; stress the spawn cap, pause/resume, unload a level, and verify no relevant actor disappears or duplicates.

## 8. Debug overlay, cheat console, gizmos, and editor tools

### Short spec

Developer tooling is a separate, opt-in `DeveloperToolsRoot` present only in `dev` and approved `qa` profiles. It is not an always-on global service and is excluded from `release`. Tools observe and command through explicit typed APIs; they do not become production dependencies.

### Class/scene contract

| Component | Contract |
|---|---|
| `DebugOverlay` | `CanvasLayer`/Control scene. `@export` sample interval and visible monitor list; updates at a bounded cadence (default 4 Hz), not every rendered frame. Shows frame-time percentiles/counters, active gameplay state, and selected actor data. |
| `DebugCommandRegistry` | Fixed typed command descriptors: name, argument schema, permission/profile, handler. Public API `execute(command_line: String) -> DebugCommandResult`; no arbitrary GDScript `Expression`, `eval`, shell, or reflection execution. |
| `CheatConsole` | Dev-only UI that parses text into registered commands, validates argument count/types, and reports results. Developer cheat commands are absent from shipping artifacts, not merely hidden by a UI toggle. |
| `DebugDraw3D` | Dev-only bounded line/shape/path renderer for FOV, rays, navigation paths, collision, and spawn volumes. Reuses geometry/material buffers and has a per-frame primitive cap/expiry policy. |
| `EditorAuditPlugin` / `@tool` validators | Explicit, read-only editor actions for scale/pivot, physics-layer assignment, spawn markers, Resource references, localization keys, and LOD metadata. No automatic scene mutation on load or per-property edit. |

### Invariants, failure modes, and verification

- **Invariants:** tools are mounted/registered only in authorized profiles and excluded from release exports; a runtime visibility flag is not the release barrier. No secret or user data is exposed; command handlers use typed validation; debug draw has a hard cap; editor audits report but do not silently rewrite.
- **Likely failures:** cheat console leaked into shipping; command parser accepts unsafe input; overlay itself distorts profiling; gizmo geometry allocates without bound; `@tool` saves an unintended scene change; audit scans wrong root.
- **Automated checks:** inspect release export for debug scenes/command registry; test command argument/type validation; cap debug primitives; run validators on fixture scenes and assert no resource modification.
- **Manual QA:** toggle overlay under load and check its cost; invoke valid/invalid cheat commands; confirm debug draw expires and is bounded; run each editor audit on clean and intentionally broken fixtures; verify no debug shortcut or console exists in `release`.

## 9. Performance profiling and redesign gates

### Short spec

Performance is a release requirement and a per-system design input. The benchmark is a named, deterministic gameplay scenario on the project's documented reference hardware, in a release-like build at 1920×1080. The Godot Profiler locates script/process costs; monitors and a visual/GPU profiler validate whole-frame behavior. No optimization is accepted without before/after evidence from the same scenario.

### Tool contract and workflow

| Tool/element | Contract |
|---|---|
| `PerformanceProbe` | Dev/QA-only Node or component. Samples a fixed allowlist of `Performance` monitors at a configured interval, stores a bounded ring buffer, and exports a capture on explicit request. It is not an autoload by default. |
| Godot Profiler | Capture script function/self time, process vs physics time, frame time, and call count. Use the visual profiler for render-pass attribution. Profile editor/debug for attribution, then confirm the result in release-like output. |
| Runtime monitors | Track `TIME_PROCESS`, `TIME_PHYSICS_PROCESS`, `TIME_NAVIGATION_PROCESS`, `OBJECT_COUNT`, `OBJECT_NODE_COUNT`, `RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, `RENDER_TOTAL_OBJECTS_IN_FRAME`, `RENDER_VIDEO_MEM_USED`, `MEMORY_STATIC`, `PHYSICS_3D_ACTIVE_OBJECTS`, `PHYSICS_3D_COLLISION_PAIRS`, and relevant Navigation 3D counts. |
| External tools | Use platform CPU/GPU profilers when Godot's profiler cannot identify driver, allocation, or GPU bottlenecks. Record tool/build/driver versions with the capture. |

### Numbers and redesign rules

- Project target: P95 frame ≤13.3 ms engineering target; hard release gate P95 ≤16.67 ms and P99 ≤25 ms. Main-thread CPU P95 ≤8 ms and GPU P95 ≤12 ms. These are the Studio Charter limits, not goals to spend in every feature.
- **Default investigation trigger:** a recurring subsystem costs more than 0.83 ms P95 on CPU in the common gameplay scene, consumes more than 5% of the relevant GPU allowance, regresses project P95 frame time by 5% or more, creates monotonic memory/object growth after warm-up, or violates a stated system budget. The owner must profile and either remove the cause or request a revised budget before merge.
- **Redesign trigger:** a system cannot meet its approved budget after the measured bottleneck is addressed, has unbounded work per frame, requires per-frame allocations in a hot path, causes repeatable >33 ms stalls in the benchmark, or makes the global release gate fail. The remedy may be a lower-rate update, bounded work queue, pooling when churn is proven, data/model redesign, or reduced feature scope; micro-optimizing unrelated code is not an acceptable substitute.
- Warm shaders/assets before capture, run a fixed route/stress case for at least five minutes, compare p50/p95/p99 and peak values, and capture the exact scene/config/commit. Do not compare a profiler-attached debug session with a prior release build as if they were equivalent.

### Invariants, failure modes, and verification

- **Invariants:** release-build measurements are authoritative; every system has an allocated budget; profiler captures are reproducible; monitoring is sampled/bounded; no optimization adds hidden complexity without measurable benefit.
- **Likely failures:** measuring shader compilation instead of steady state; profiler overhead mistaken for shipping cost; GPU bottleneck attacked with script micro-optimization; averages hide long frame spikes; monitor collection allocates or changes the workload.
- **Automated checks:** performance smoke scene, monitor thresholds for broad regressions, no unbounded actor/spawn count, and build-profile assertion that probes are absent from release.
- **Manual QA:** run the 5-minute reference route and stress scene on recorded hardware; compare captures before/after; test minimum supported quality tier; inspect CPU, GPU, physics, navigation, draw calls, and memory trends; verify no repeated >33 ms hitch.

## 10. Gameplay testing and manual QA standard

### Short spec

Use the engine's built-in GDScript `assert()` and a small in-house headless runner; no third-party testing framework is required for the initial library. Pure rules are tested without scenes where practical. Physics, navigation, interaction, and animation integration are tested in small deterministic headless scenes. A manual checklist remains mandatory for feel, readability, visual transitions, and platform behavior.

### Class/scene contract

| Element | Contract |
|---|---|
| `tests/run_all.gd` | Headless `SceneTree` entry point. Discovers/loads only approved test suites, aggregates failures, prints resource/test identifiers, and exits nonzero on any failure. |
| Test suites | Pure GDScript suites for Resources, state transitions, scoring, serialization, and migrations; separate minimal `.tscn` fixtures for physics, interaction, animation, and navigation integration. |
| Assertions | Use built-in `assert(condition, message)` for programmer invariants. Tests use a tiny in-house `expect_*` assertion helper to record test names and increment a failure count; the runner exits with status 1 when any expectation fails. CI must not rely on an editor breakpoint or assume a failed assertion automatically sets a nonzero process code. Runtime validation still handles untrusted save/content/player input explicitly—assertions are not input validation. |
| CI commands | With Godot 4.7.2: headless editor import/parse, then `--headless --path game --script res://tests/run_all.gd`. A release-like export smoke test follows for supported targets. Commands and output are recorded in `game/README.md`/CI configuration when implemented. |
| Test data | Stable fixtures for schemas/migrations and deliberately invalid Resources. Deterministic seeds and fixed physics ticks; no real user saves, private data, or editor cache as test input. |

### Manual QA checklist per system

| System | Manual release/QA checklist |
|---|---|
| Player controller | Slopes, floor edge, coyote and buffered jump timing, crouch under/clear of ceiling, max approved step, sprint transitions, camera collision, interpolation/jitter, visual model front, animation synchronization. |
| State machine / AnimationTree | Exercise every legal transition, denied transition, interruption, one-shot completion, missing animation/parameter failure, and return to locomotion; verify no state lock or double root motion. |
| Interaction | Focus priority, range, LOS, occlusion, disabled target, held/cancelled action, target destroyed mid-hold, one-shot action count, localized prompt/progress, keyboard and controller paths. |
| Signals / groups / EventBus | Scene reload/free with listeners connected, spawn/free group members, repeated signal delivery, ordering assumptions, optional bus has only approved facts/subscribers, no bus in release if not approved. |
| Data Resources | Edit each Resource in Inspector, test invalid ranges/IDs/references/translations, missing action/profile, duplicate IDs, and scene-type mismatch; verify validator errors point to the field. |
| Save/load | Round-trip each slot, old-version migration, corrupted/truncated/newer schema, interrupted write, full/read-only storage, stable world IDs, backup recovery, and restore ordering. |
| AI/navigation/spawning | Unbaked/late map, blocked and reopened path, no-path/stuck recovery, sight FOV/occlusion, hearing response, action hysteresis, spawn cap/rate limit, relevance-tier wake/sleep, persistent actor restore. |
| Debug and editor tools | Overlay/console/draw caps under load, invalid command, all `@tool` audit fixtures, no scene mutation, and absence of tooling/cheat commands in release export. |
| Performance | Named reference hardware/build, fixed 5-minute route/stress scene, P95/P99 and CPU/GPU budgets, draw calls/physics/navigation/memory, quality-tier regression, no repeated >33 ms hitch. |
| Test infrastructure | Run headless import and test runner from a clean checkout; prove an intentionally failing test returns nonzero; prove deterministic seed/physics fixture; run target export smoke test. |

### Testing invariants and failure modes

- **Invariants:** tests run on exact engine version; failures have stable names and actionable output; the runner exits nonzero; pure logic is isolated; tests do not rely on frame rate, editor state, or machine-local files.
- **Likely failures:** assertions disappear or do not fail CI; physics fixture is nondeterministic; async navigation is tested before map sync; tests share mutable Resource fixtures; a test passes only because editor cache is warm; manual checklist not repeated after controller/animation changes.
- **Automated checks:** clean import, parser/error scan, test runner, data validator, migration fixtures, and release smoke export on CI. A test that cannot run headlessly has an owner and a written reason, not a silent exemption.

## Proposed module build order — approval required

The order minimizes cross-system rework. Every module still receives its own accepted short spec and tests before code. No module is implemented until this order is approved.

| Order | Module | Dependencies | Exit gate |
|---:|---|---|---|
| 0 | Project and headless-test foundation | None | Exact-version `game/project.godot`, `README.md`, `.gitignore`, `.gitattributes`, required folder READMEs, and a deterministic headless runner exist; clean import/parse is repeatable. No game content is added. |
| 1 | Typed gameplay data contracts and validator | 0 | Weapon/enemy/loot/dialogue/spawn/profile Resources validate, stable IDs and fixtures are in place, Inspector workflow is documented, and invalid data fails CI. |
| 2 | Input profiles and CharacterMotor/player controller | 0, 1 | 60 Hz motor passes movement/jump/crouch/slope/camera integration tests and the manual checklist; no hot-path allocations. |
| 3 | State machine and animation bridge | 0, 2 | Enum-vs-node policy is demonstrated by tests; AnimationTree contract/parameter validation and all interruption cases pass. |
| 4 | Interaction and prompt presentation | 0, 1, input profile | Raycast/LOS/hold/cancel behavior is deterministic; content uses existing InteractionAction Resources; HUD stays decoupled. |
| 5 | Save snapshot, codec, migrations, SaveService | 0, 1 | Sequential migrations, corruption handling, atomic replace/backup behavior, and save fixtures pass. |
| 6 | AI perception, utility brain, navigation, SpawnDirector | 0, 1, 2 | AI drives the shared motor; nav/perception/spawn budgets and relevance tiers pass stress tests on reference hardware. |
| 7 | Developer overlay, command console, debug draw, editor audits | 0, 2, 6 as needed | Tools are bounded and validated in dev/QA, absent from release, and editor audits are read-only. |
| — | Global EventBus | None by default; ADR required | Not in initial build. Add only after a real domain fact meets the policy in §4 and the extra singleton is approved. |

**Approval request:** Approve or revise this module order. Implementation will begin only after your approval; the first deliverable will be module 0, not game content.
