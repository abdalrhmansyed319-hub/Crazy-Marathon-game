# CRAZY MARATHON — Core Gameplay Specification

**Status:** Prototype contract. Values are initial tunables; playtest decides whether they stay.<br>
**Owner:** Design Lead; Technical Director owns movement/physics acceptance.

## Player intent and authority

The runner moves via `CharacterBody3D` at 60 Hz. `RunnerInputAdapter` maps semantic InputMap actions into one reused typed `CharacterIntent`. `RunnerMotor` is the sole authority over body velocity, floor state, jump windows, posture, fall recovery, and movement signals. `ThirdPersonCameraRig` owns view rotation/follow; it never decides grounded state. `RaceSession` owns countdown, elapsed time, and terminal race state; `RunnerMotor` stores the active checkpoint transform, updated by `RaceCheckpoint`. Bump/prop components receive typed requests; they do not write race results.

## First-playable controls

| Intent | Default action | Result |
|---|---|---|
| Move | WASD / left stick | Camera-relative planar direction |
| Look | Mouse / right stick | Orbit camera; pitch is clamped |
| Sprint | Hold Shift / controller trigger | Higher target speed; no stamina economy in prototype |
| Jump | Space / controller south | Buffered, coyote-tolerant jump |
| Slide | Ctrl / controller east | Brief low profile and momentum-preserving ground slide |
| Bump | Q / controller left shoulder | Forward shove; M01 has a timed windup but no visible tell yet |
| Interact / throw | E / controller west | Pick up a profile-backed prop or throw held prop |
| Pause / release mouse | Escape / controller start | Pauses local practice and returns cursor |
| Restart test course | R / controller Back | Reloads the current graybox course |

Gameplay code reads semantic actions only. The InputMap uses default keyboard/controller bindings; an in-game rebinding UI is not implemented in M01.

## Initial movement tuning hypothesis

Movement tuning values live in `RunnerMovementProfile`; the current validator checks speed ordering and capsule dimensions. Starting values: capsule height 1.8 m, radius 0.35 m; walk 4.0 m/s, run 6.5 m/s, sprint 9.0 m/s; ground acceleration 18 m/s², air acceleration 6 m/s²; gravity 18 m/s², jump speed 7.2 m/s; coyote and buffer windows 0.10 s; slide duration 0.70 s and slide capsule height 0.95 m. These are starting points for a human-scale third-person party runner, not shipping balance.

Slide keeps the capsule's floor contact and cannot stand while a full-height clearance cast is blocked. Jump buffering and coyote time are bounded timers. A fall below the course kill plane returns the runner to the last checkpoint, zeroes velocity, and grants brief recovery protection. No action may disable control indefinitely.

## State and interactions

Movement states: grounded, airborne, sliding, staggered/recovering. State ownership is singular in `RunnerMotor`; animation is downstream. Landing/jump/grounded/posture transitions emit typed signals. Vault, climb, ledge hang, wall jump, double jump, and ragdoll are out of first-playable scope pending tests.

The current M01 Bump code performs a forward shape cast after the profile-backed windup and applies profile-backed prop impulse or runner knockback/stagger/immunity. In this solo scene it can only be verified against the crate; no other runner is present. The M01 action has no visual/audio windup tell, recovery presentation, cooldown UI, or attacker speed penalty on a whiff; those acceptance items remain unverified/not implemented and must not be claimed. It does not own checkpoints, finish order, or persistent state. Online authority is not implemented.

`ThrowableProp` is a reusable `RigidBody3D` scene with typed profile data for mass, throw impulse, and pickup range. Pickup disables collision while held; release restores the saved collision configuration before applying an impulse. Damage, durability, and direct impact knockback are not implemented. The single-runner prototype does not validate multiplayer ownership/arbitration.

## Race state

`WAITING → COUNTDOWN → RUNNING → FINISHED | TIMEOUT`. `RaceCheckpoint` updates the active spawn transform stored by `RunnerMotor`; `RaceSession` owns countdown, elapsed time, and terminal race state. Only the active runner can finish the local prototype. Online authority is not implemented. A race must never leave a player permanently stuck: a recovery/respawn path is authored in M01 but remains unverified until the Windows/runtime handoff passes.

## Acceptance tests

- Flat acceleration, sprint transition, braking, camera-relative direction, and rotation are repeatable at 60 Hz.
- Jump buffer/coyote boundaries, landing signal, slide clearance under a low gate, blocked stand-up, and air control pass in a deterministic test course.
- A missed jump/fall resets to the last checkpoint with no residual velocity; at least 9/10 standard jump attempts succeed for required gaps before level design depends on them.
- Bump has visible windup/recovery, valid range/cooldown, no permanent lockout, and meaningful whiff cost; throwable pickup/release restores collision and cannot duplicate ownership.
- Race countdown, timer, checkpoint, finish, timeout, restart, and pause work from a clean launch.
- Fresh-player tests meet the GDD thresholds; if not, change the verb/tuning, not add content.
