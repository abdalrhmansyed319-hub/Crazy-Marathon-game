# CRAZY MARATHON — First Playable and Vertical Slice Brief

**Status:** M01/M02 design; the simplified M01 graybox course is authored but not imported or runtime-verified. M01 is not accepted. The M02 slice is not built or approved for full production.

## M01: playable core proof

**Question:** Is camera-relative movement through an obstacle course satisfying before opponents, cosmetics, or content volume are added?

**Playable scope:** one runner, one short solo time trial, one gap with a moving platform and narrow fixed alternative, one hurdle, one slide gate, one throwable crate, one Bump action, one checkpoint, fall recovery, countdown, timer, finish trigger, result time, and a one-key course restart. Capsule/box geometry and a small diagnostic palette are explicit graybox. No AI, online, final character, production map art, unlocks, shop, or extra race mode.

**Route beats:**
1. Start courtyard: landmark and forward direction are visible; sprint is introduced without a popup.
2. Hurdle: jump timing and landing response are tested.
3. Low gate: slide posture and stand-clearance rejection are tested.
4. Gap: the moving lift is the wider but timed crossing; the narrow fixed bridge is stable but requires a lateral setup and precise footing. A missed attempt has a checkpoint recovery.
5. Crate approach: optional pickup/throw and Bump interaction test responsiveness; neither is required to finish.
6. Finish straight: timer, finish trigger, and final race-state transition are tested.

**Pass evidence:** clean start-to-finish run; required jump ≥9/10 on the test build; no blocked slide/stand softlock; fall returns to checkpoint; race timer and finish state correct; five fresh players meet core-loop comprehension/replay signal. A single softlock or reproducible physics defect blocks the gate.

## M02: vertical slice proof

**Purpose:** prove that the game is still fun at representative production quality and that the team can repeat the pipeline. Target one 10–15 minute race experience, not an entire game.

**Include:** one original residential-city environment set built through the full source→glTF→Godot import path; one finished runner with required locomotion/stumble/recovery animations; three route decisions (safe/fast/high-risk); one moving obstacle family; one AI opponent using the same movement constraints; one optional non-lethal interference/prop interaction; countdown, checkpoint, recovery, timer, results, sample reward presentation, audio, and readability/accessibility settings. AI must not use hidden teleporting or privileged route data.

**Explicitly exclude:** multiple biomes, complete cosmetic roster/shop, seasons, ranked matchmaking, paid service, 16-player promise, branching campaign, and final content library. An online two-client architecture spike is separate and must pass before claims of online readiness.

**M02 exit:** 4/5 first-time testers understand and voluntarily repeat the central activity; at least 4/5 choose the intended route within 10 seconds at decision points; required movement succeeds in ≤3 attempts for 4/5; no softlock; median time within ±20% of target; representative import and source revision are repeatable; reference-hardware performance gates pass; measured content/asset cycle time supports a feasible production plan. Otherwise revise the slice, reduce scope, or stop.
