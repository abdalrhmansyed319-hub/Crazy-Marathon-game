# CRAZY MARATHON — Game Design Document

**Status:** Pre-production draft; all numeric values are tuning hypotheses until tested.<br>
**Length contract:** ≤12 pages or 4,000 words, whichever comes first. Detailed specs are linked, not pasted here.

## 1. Product promise

A third-person multiplayer party race through impossible, enormous spaces. Players read a changing course, improvise parkour, and use brief, funny interference to gain a position—without turning a stumble into a permanent lockout. The fun is skillful movement colliding with social chaos, not driving or random punishment.

**Target player:** players who enjoy readable, replayable party competition, expressive movement, short matches, and stories worth sharing. **Primary platform:** PC first; other platforms require a measured port plan. **Match target:** 8 players initially, with a 16-player stress target. **Race length:** 3–5 minutes as a starting pacing target.

## 2. Pillars and anti-pillars

1. **Movement creates the race.** Route choice, timing, landing, and recovery matter more than stat upgrades.
2. **Chaos is legible and recoverable.** Attacks and hazards telegraph; a hit can change position but cannot permanently deny play.
3. **Every course changes decisions.** Architecture creates different routes, heights, sightlines, and obstacles; a palette swap is not a new map.

**Refuse to be:** a conventional lap racer; a luck-only physics toy; a violent combat game; a pay-to-win progression game; an open-world content treadmill; or a fake-online demo.

## 3. Core loop

Read the next section of course, choose a route, chain run/jump/slide, decide whether to bump or throw an object, recover if the decision fails, and pursue the finish. Safe routes trade time for reliability; shortcuts trade skill and risk for time. No stamina bar or inventory system enters the first playable unless a test proves it improves this loop.

## 4. Player and control

Third-person, camera-relative movement. Keyboard/mouse and controller share semantic actions and are remappable. Initial action set: move, look, sprint, jump, slide, bump, interact/throw, pause. Run, jump and slide are the first movement verbs; vaulting, ledge grab, climb, wall jump, and double jump are candidates, not assumptions. Camera obstruction, input latency, and readable landing surfaces are acceptance issues, not polish tasks.

## 5. Race and interference

A race has lobby/readiness, countdown, active race, checkpoint recovery, finish, and results states. Initial prototype is a solo time trial in a compact course; it validates movement and race flow before opponent simulation. Initial race rule is first valid finish wins; after the round limit, rank unfinished racers by progress then elapsed time. No elimination mode until recovery and fairness are proven.

The first competitive action is a telegraphed **Bump**: short range, cooldown, forward commitment, brief stagger, and post-hit protection. Whiffing costs the attacker time. Throwable props have authored profiles; they are not universal instant knockouts. Repeated hits, spawn camping, and object spam are prevented by cooldowns, short stagger, checkpoint protection, and server-side validation online. Tuning lives in Resources.

## 6. Course structure and modes

The first course hypothesis, **The Stacked Block**, is an impossible residential courtyard with one safe stair/courtyard route and one risky balcony shortcut, a gap, one low passage, a moving lift, and a clear finish landmark. M01 currently authors only a simplified gap test (moving platform versus narrow fixed bridge), plus a hurdle, slide gate, crate, checkpoint, and finish; the full stair/balcony route is not built. The scene is not yet imported or runtime-verified. This is a blockout test, not a final art commitment.

Later mode candidates: multi-route race, vertical climb race, checkpoint race, survival/elimination (only after fairness tests), team race, and time trial. Offline practice and AI are planned; bots must use the same movement constraints and route choices, not teleport or follow a single hidden spline. Online and offline may share race rules but not authority: the server owns online results.

## 7. World, presentation, and progression

Environment families include the impossible residential city, giant courtyard, office complex, red ballroom, mall, hotel, playground, rooftop neighborhood, parking structure, factory, supermarket, and original spaces. Each family earns inclusion through a distinct route/obstacle grammar.

Visual direction: surreal civic spaces with believable materials and impossible adjacency, oversized landmarks, layered vertical paths, readable silhouettes, and authored composition. The four cited inspiration images were not available in the workspace; the visual guide is text-derived until they are supplied or replaced by an approved board.

Progression is cosmetic-only. XP, soft currency, cosmetics, achievements, ranks, and leaderboards are planned in phases. No cosmetic changes collision, speed, visibility advantage, or hitbox. Paid services, real-money purchases, seasons, and loot boxes are not in scope without a separate business/compliance decision.

## 8. Product, UX, and success

Offline single-player is a complete mode and must work without internet. Online private rooms and matchmaking are release pillars, but are implemented only after a real authoritative multi-client architecture and deployment path are validated. UI must communicate route/state, countdown, checkpoint, finish, results, network state, remapping, accessibility, and failure/reconnect states. No dead buttons.

Core loop success is behavioral: in a five-player uncoached test, at least four understand the objective/action and voluntarily repeat the activity after receiving feedback. For a level junction, at least four of five identify the intended route within 10 seconds; required movement challenges are completed by four of five within three attempts; median completion time is within ±20% of target; no softlock. Five participants reveal usability signals, not market size.

## 9. Scope, assumptions, and exclusions

First playable: one graybox course, one runner profile, run/jump/slide, one moving obstacle, one Bump target, one throwable prop, one checkpoint/respawn, timer, and finish/results. One complete 5–10 minute test session. No AI, online lobby, shop, cosmetics, account system, extra modes, final art, or procedural content volume.

The vertical slice is one 10–15 minute representative race at target quality and with the production asset pipeline. Full feature/content scope is estimated only from measured slice throughput. Every addition after production green-light trades for an equal-or-greater cut. See the [roadmap](development_roadmap.md) and [risk register](risk_assessment.md).

## 10. Design decisions and open questions

**Locked for prototype:** third-person camera-relative movement; local playable test; one route-choice course; short recoverable Bump; 60 Hz authoritative physics; Godot 4.7.2-stable, Forward+.

**Open:** exact art style after reference review; Bump tuning; final minimum hardware; dedicated-server vendor and operating cost; launch price/business model; supported platforms beyond PC; whether elimination/team modes add more fun than scope. Each open item has an owner and gate in the linked documents.
