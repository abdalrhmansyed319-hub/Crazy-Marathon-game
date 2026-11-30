# CRAZY MARATHON — Development Roadmap

**Status:** Proposed sequencing; production is not green-lit. M00/M01 work is bounded to this repository branch.

| Gate | Deliverable | Exit criteria / decision |
|---|---|---|
| **M00 — Pre-production** | GDD, core gameplay spec, TDD, visual/character/environment guides, multiplayer/economy/UI plans, risk register, test strategy, roadmap. | Pitch and scope are testable; unknowns and dependencies have owners; reference-image gap is recorded. |
| **M01 — Playable core prototype** | Local graybox race; responsive camera, run/jump/slide, basic Bump and prop pickup/throw, moving obstacle, checkpoint/respawn, timer, finish/results. | Clean start-to-finish loop; 5-player core-fun test; no softlock; tuning is Resource-backed. No production art or fake opponents. |
| **M01a — Network risk spike** | Two independent game instances exchange input/state against a server-authoritative test race. | Real clients; server owns checkpoint/finish; latency/loss/packet and physics risks are measured. No matchmaking claims. If this fails, revise architecture before art scale-up. |
| **M02 — Vertical slice** | One representative 10–15 minute race with final-quality environment/character slice, multiple routes, AI opponent(s), race flow, checkpoints, results, basic rewards, sound/UI, and import pipeline. | At least 4/5 first-time testers understand/repeat the core loop; route/movement targets pass; reference-hardware frame budgets pass; content throughput and cost measured. |
| **M03 — Production green-light** | Full content/system inventory, effort estimates based on slice throughput, staffing/cost/schedule, risk plan, release/platform assumptions. | Game Director + Producer approve; Technical Director accepts technical plan; 20% reserve remains. Otherwise redefine or cancel. |
| **M04 — Production / Alpha** | Approved race content and core systems integrated; feature complete. Offline campaign/practice and AI added; online architecture deployed behind verified server authority. | End-to-end play, stable saves, no new systems after feature lock, all content tracked against plan. |
| **M05 — Beta** | Launch content locked; UI, audio, progression, online rooms/matchmaking, accessibility/localization, security/performance passes. | Regression, multiplayer loss/reconnect, data validation, target hardware, and release profile pass. Only fixes/approved cuts. |
| **M06 — Release Candidate / Ship** | Signed/reproducible candidate, support/operations plan, rollback and known-issue list. | No blocker/critical defect; all gates evidenced; Game Director and Producer sign ship decision. Postmortem and live-service commitment are explicit. |

**Cadence:** two-week work cycles after M01; every cycle ends in a runnable build, test notes, risk update, and scope decision. Plan no more than 80% of team capacity; the 20% reserve is protected for integration, QA, and unknowns. A slipped gate triggers scope reduction, not automatic overtime.
