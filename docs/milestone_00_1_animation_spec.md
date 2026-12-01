# SUPER TOAST — animation production specification (proposal)

**Design targets only.** No animation has been authored or visually validated. All body-part references below are performance intentions, not claims about this rig's bone assignments. Before keying, verify joint roles, skinning, direction, proportions, contacts, and permitted deformation. Do not scale the mesh or introduce facial motion unless appropriate controls and deformation are validated. If the rig cannot support a pose, document the limitation and get approval rather than forcing it.

## Common production rules

- Author at **30 fps**, with time in seconds. A duration of N frames means N/30 seconds between keys at frame 0 and frame N. For loops, frame N repeats frame 0; play [0, N), so the endpoint is not held twice. Other key timings below are intended relative beats, not mandatory timing.
- All clips are in-place: preserve the character root's horizontal position and yaw. The controller supplies translation, facing and jump trajectory. Local pelvis/body offsets are permitted only after evaluating skinning and ground contact; reset at appropriate boundaries. Animation must not change character scale or leave persistent root displacement.
- Left/right and forward are **performance directions**, to be resolved after the visual rig review. Counterpose is preferred where physically supported. No separate finger animation is assumed. Only add blinking when real controls exist and are verified; there are no GLB morph targets in the initial inspection.
- Inspect at actual gameplay camera, plus front, back, and both sides. Keep arms and attack lines readable against the bread silhouette, avoid face/butter clipping, and check soles, hip height, knees and elbows. For locomotion, match controller speed to measured stride distance / cycle time; rework keys or retime when sliding appears. Avoid stretching the original silhouette or changing skin weights without explicit technical review.
- Loop clips require matched first/last pose and tangent continuity, including contact phase; one-shots need explicit follow-through and a safe exit pose. Transition times below are initial targets to tune after visual testing. Do not blend out before a critical contact or attack-impact pose unless interrupted.

## Clip design

Durations are initial targets; animators may revise with gameplay review. Transition and movement entries apply to both limbs even when a limb is described as bracing.

| Clip / duration at 30 fps / loop | Key poses and body action | Arms and legs | Root and transition target |
|---|---|---|---|
| `idle` — 72f / 2.40s, loop | Neutral → gentle rise/weight shift → settle. Subtle breathing-like motion without deforming face. | Hands relax with delayed follow-through; both feet planted. | Fixed root; blend from locomotion or recovery in 0.12–0.20s. |
| `walk` — 36f / 1.20s, loop | Contact → down → passing → up for each half cycle; small body bob. | Alternating legs with planted contact; arms counter-swing, shoulders lag. | Fixed root; blend idle/run at compatible foot phase, 0.12–0.20s. |
| `run` — 24f / 0.80s, loop | Contact → compression → push → flight; energetic forward intent without moving the root. | Alternating stride and clear flight; opposite arm drives, recover with overlap. | Fixed root; enter via start or walk, blend 0.10–0.16s; sync phase where possible. |
| `run_start` — 12f / 0.40s, once | Anticipate → lean → first drive. | Lead foot pushes, other steps; arms counterbalance. | Fixed root; idle → start → run, match first run contact; interruptible by jump/hit. |
| `run_stop` — 15f / 0.50s, once | Brace → compress → recover upright. | One foot plants then other closes; arms swing through and settle. | Fixed root; run → stop → idle, choose plant phase; controller handles deceleration. |
| `jump_start` — 12f / 0.40s, once | Anticipation crouch → extend → takeoff silhouette. | Both legs compress then extend; arms sweep for lift. | Fixed root; grounded → start → airborne, launch gameplay impulse at agreed takeoff marker; interruptible by hit. |
| `jump_loop` — 18f / 0.60s, loop | Airborne upward pose with small controlled overlap. | Legs tuck slightly, arms spread for balance. | Fixed root; after takeoff → loop, then fall at apex or double jump; crossfade 0.08–0.12s. |
| `double_jump` — 18f / 0.60s, once | Gather in air → distinctive upward burst → open silhouette. No unverified somersault. | Knees draw in then extend; arms pull in then open. | Fixed root; airborne → double jump → fall; gameplay supplies second impulse at agreed marker. |
| `fall` — 24f / 0.80s, loop | Downward readable pose; restrained body drift. | Legs hang staggered; arms balance with delayed movement. | Fixed root; airborne → fall → landing on floor contact; blend 0.08–0.12s. |
| `land` — 15f / 0.50s, once | Contact → compression → recover. | Feet plant; knees absorb; arms overshoot then settle. | Fixed root; fall → land → idle/walk, controller handles ground collision; start on contact. |
| `land_hard` — 24f / 0.80s, once | Contact → deeper compression/hold → slower recovery. | Both feet brace; arms spread to counterbalance. | Fixed root; triggered on contact above a controller-defined impact threshold; recover → idle. |
| `crouch_enter` — 12f / 0.40s, once | Lower center → settle. | Knees flex as feet remain planted; arms move clear of body. | Fixed root; idle/run → enter → crouch idle; controller owns collision shape. |
| `crouch_idle` — 60f / 2.00s, loop | Compressed hold with subtle shift. | Feet planted, arms held with small overlap. | Fixed root; enter or crouch walk → idle; blend 0.12s. |
| `crouch_walk` — 36f / 1.20s, loop | Low contact → passing → opposite contact. | Short alternating steps with counterbalancing arms; preserve ground contact. | Fixed root; crouch idle ↔ walk; exit to locomotion after controller checks standing clearance. |
| `dodge_left` / `dodge_right` — each 18f / 0.60s, once | Wind up opposite direction → lateral evasion pose → brace and recover; mirrored performance, not assumed symmetric joints. | Lead leg steps/extends, other supports; arms counterbalance. | Fixed root; controller supplies lateral displacement; movement → dodge → recovery, hit may interrupt. |
| `turn_left` / `turn_right` — each 15f / 0.50s, once | Anticipate → turn intent → settle facing. | Feet step/pivot; arms lag. | No animated root yaw: controller rotates the character; author feet to match tested turn speed; idle → turn → idle. |
| `punch_1` — 15f / 0.50s, once | Draw back → impact at ~8f → recoil. | Lead arm strikes clearly, opposite guards; feet brace. | Fixed root; idle/run → punch → next punch or recovery; controller owns movement. |
| `punch_2` — 15f / 0.50s, once | Counter-windup → opposite impact ~8f → recoil. | Rear arm extends, lead arm guards; legs transfer weight. | Fixed root; chain only from approved punch-1 window, else recovery. |
| `punch_3` — 21f / 0.70s, once | Larger anticipation → strong impact ~11f → follow-through. | Distinct finishing arm trajectory; planted support and counterbalance. | Fixed root; punch-2 chain → attack recovery. Impact timing is a future gameplay marker, not implemented here. |
| `kick_1` — 21f / 0.70s, once | Windup → impact ~11f → retract. | One leg kicks while support foot stays planted; arms counterbalance. | Fixed root; idle/run → kick → attack recovery; verify leg range. |
| `kick_2` — 24f / 0.80s, once | Different windup → broader kick impact ~13f → recover. | Opposite or differently angled kicking leg, support foot anchored; arms counterbalance. | Fixed root; optional chain from kick 1 or independent entry → recovery. |
| `aerial_attack` — 18f / 0.60s, once | Airborne gather → strike ~9f → open. | Strike with one limb, remaining limbs retain readable air balance. | Fixed root; airborne → aerial attack → fall; landing can interrupt safely. |
| `attack_recovery` — 12f / 0.40s, once | Follow-through → return to neutral guard. | Retract attacking limb, rebalance both feet and arms. | Fixed root; attack → recovery → idle/run according to controller intent. |
| `hit_reaction` — 15f / 0.50s, once | Impact recoil → small overshoot → recover. | Arms flinch, feet brace or step in place; avoid face/body intersections. | Fixed root; interrupt eligible movement/attack → reaction → recovery; gameplay handles interruption policy. |
| `knockback` — 21f / 0.70s, once | Strong recoil → off-balance → brace. | Limbs flail in controlled arcs, feet recover under body. | Fixed root; controller applies knockback displacement; → recovery or death. |
| `death` — 45f / 1.50s, once, hold last | Impact/weakness → collapse → final readable hold. | Arms fall with overlap; legs buckle within safe range. | Fixed root; interrupt allowed states → death, no automatic exit; controller handles gameplay and collision. |

## Review and transition gates

1. Inspect every clip at 0.25× and normal speed, from front, rear gameplay camera and sides; record defects and corrections. Review face, bread, butter, hands, shoes, joint bending, silhouettes, and clipping at mobile scale.
2. Measure actual foot-world movement while controller moves at target speed and evaluate planted frames; loop endpoint must match, and one-shots must recover to a compatible pose. Test full transitions rather than isolated clips alone.
3. Define and implement gameplay markers only after timing review (takeoff, impact, chain window, exit). Animation alone does not apply impulses or damage.
4. No acceptance until imported in the chosen Godot version and verified both interactively and on representative Android hardware. No previews or validation results currently exist.
