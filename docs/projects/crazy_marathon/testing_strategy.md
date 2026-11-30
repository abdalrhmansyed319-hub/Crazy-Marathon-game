# CRAZY MARATHON — Testing Strategy

**Status:** M00 test plan. Test tooling and data are designed before online/AI systems expand.

## Test order

1. **Pure rules and data:** typed Resource ranges, IDs, race-state transitions, reward formulas, save schema/migrations; deterministic tests with invalid fixtures.
2. **Motor/physics:** fixed 60 Hz acceleration, camera-relative motion, jump buffer/coyote, landing, slide clearance, moving platform, knockback, fall reset, and no residual velocity.
3. **Race integration:** clean launch, countdown, checkpoints, timer, finish, timeout, restart, pause, HUD, and no stuck route.
4. **First-time playtest:** five target players, no coaching. Test goal/control comprehension, core action, challenge/failure/recovery, then route, pacing, and readability. For level gates use 4/5 route identification within 10 seconds, 4/5 mandatory movement success within 3 attempts, median time ±20% of target, and zero softlocks.
5. **Art/readability:** neutral lighting, grayscale, low-quality setting, 1080p and 720p captures, safe landing visibility, hit/windup/cooldown, and repeated-material inspection. Final art is not part of the current blockout gate.
6. **Online, only after the network spike:** separate processes/machines; authority, packet loss/jitter/latency, snapshots, checkpoint/finish order, interaction ownership, disconnect/rejoin, server restart, exploit attempts, and 8/16-player stress.
7. **Release/performance:** pinned engine/export templates, clean import, headless tests, release-like 1080p on a named reference CPU/GPU/RAM/OS/driver, worst course view and stress race. Record P50/P95/P99, CPU/GPU, draw calls, memory, network bandwidth/RTT, and build hash.

## Playtest record

For every test record: hypothesis and threshold, build/hash, engine/profile, target hardware, participant alias/consent and relevant experience, task, observation, time, route/attempts/retries, failures, performance faults, exact quote, interpretation, decision, owner, and retest date. Do not collect unnecessary personal data. No leading questions before observed behavior.

A single reproducible crash, softlock, security issue, or Charter violation blocks the gate. A repeated pattern in ≥3/5 participants gets a design decision. Isolated preference is logged, not automatically built. Five-player tests are qualitative signals, not a statistical market claim.

## Current test limitations

No Godot binary, Git LFS client, reference GPU, or supplied image references were found in the workspace audit. The current static result is gdtoolkit 4.5.0 parsing/linting 20 GDScript files and `game/tests/validate_scene_resources.py` passing on 21 text scenes/resources, their `res://` paths, resource IDs, `load_steps`, main scene path, and referenced InputMap actions. The Godot `SceneTree` profile suite defines eight assertions; it has not been executed. Static checks cannot be described as Godot import, engine type checks, gameplay, network, or performance tests.
