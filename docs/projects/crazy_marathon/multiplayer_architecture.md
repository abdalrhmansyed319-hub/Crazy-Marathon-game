# CRAZY MARATHON — Multiplayer Architecture

**Status:** Architecture proposal, not an online service claim. Online implementation begins only after a two-client risk spike and budget/platform decisions.

## Authority model

Target a dedicated authoritative Godot server. Clients send bounded input intent; the server simulates race-critical movement and owns collision outcomes, checkpoint sequence, finish time/rank, pickups, attack cooldowns, prop ownership, rewards, and match state. A client never declares its own win, currency, inventory, or leaderboard record. Remote runners use interpolated snapshots; local prediction is restricted to responsive presentation and reconciled to server state. Any prediction/lag compensation must be justified by captured latency tests.

## Candidate transport and service boundary

First candidate: Godot high-level `MultiplayerAPI` with `ENetMultiplayerPeer` to a dedicated server. Godot physics remains 60 Hz; initial network snapshot target is 20 Hz, configurable after bandwidth/latency profiling. Test 8-player load first, stress to 16; do not promise 16 until measured. ENet gameplay traffic is not assumed encrypted; session authorization uses short-lived server-validated tokens over a secure backend channel, and no long-lived secret is sent in game packets.

Separate game sessions from backend services. Define narrow adapters for authentication, player profile, presence, friend invites, lobby/matchmaking, room codes, persistence, and leaderboard. No vendor has been chosen because region, operating cost, platform, privacy, and operational ownership are unknown; there is no permission for paid services. Until selection, only interfaces and local/offline flows exist.

## Session and failure rules

A lobby moves through `CREATED → OPEN → READY → STARTING → RUNNING → RESULTS → CLOSED`. Only the server advances state. Room capacity is configuration; initial target 8, stress 16. A disconnected participant gets one bounded reconnect window while the server preserves race state; after expiry they are marked DNF. Server migration is not in first release unless a chosen host model requires it and a dedicated test proves correctness. A private room code is random, rate-limited, and never treated as authentication.

The server validates movement envelopes, jump/slide timing, checkpoint order, cooldowns, object pickup/drop ownership, finish path/time, and reward calculations. Rate-limit inputs and requests; sanitize all names/profile payloads; log authoritative match events. Ranked play, global leaderboards, and economy grants remain disabled until anti-cheat, persistence, privacy, and operations tests pass.

## Risk spikes and acceptance

During M01/M01a, run two independent processes against one test server over local LAN and then a controlled latency/loss profile. Verify start/countdown, movement snapshots, bump/prop interaction, checkpoint recovery, disconnect/rejoin, and server-only finish ranking. Record RTT, jitter, loss, bandwidth per client, server CPU, desync correction, and packet loss behavior. No locally simulated bot counts as a multiplayer test.

Release acceptance includes separate-machine testing, an 8-client stress scene, loss/jitter injection, reconnect/disconnect, server restart, exploit attempts, server-side result validation, and cost/region/monitoring/incident runbooks. Matchmaking/provider choice and deployment cost remain an explicit production-gate dependency.
