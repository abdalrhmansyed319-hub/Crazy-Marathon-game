# CRAZY MARATHON — project hub

**Status:** Milestone 00 drafted; M01 graybox implementation assembled and statically checked, but not imported or played in Godot. Not a production green-light.<br>
**Project owner:** Game Director / Creative Producer<br>
**Branch:** `arena/ebf99984-crazy-marathon-game`<br>
**Engine target:** Godot 4.7.2-stable, standard non-.NET, Forward+<br>
**Scope now:** A graybox third-person race that tests movement, route choice, slide/jump, shove/throw, fall recovery, checkpoint, and finish. No production art or live online service is authorized by this milestone.

## Workspace audit

- Repository started at `a5e5c64` with a two-line root README and the studio charter/art/gameplay proposals; no Godot project, scripts, scenes, tests, runtime assets, or 3D source were present.
- No reference images or art source files are attached to this workspace. The visual brief below is based on the written direction; final art review waits for the four references or an approved replacement board.
- No Godot executable or Git LFS client is installed. The 4.7.2 Linux binary's GitHub release redirect was blocked by the sandbox's host allowlist, so engine import/runtime/performance tests cannot yet be claimed. The available sandbox is a 2-vCPU Xeon container with about 3.8 GiB RAM and no GPU; it is not the named game reference machine.
- No existing project assets were overwritten; the root README was expanded and the previous Charter/doctrine documents were preserved. No external multiplayer, matchmaking, account, payment, or hosting service has been chosen or configured.

## First design decisions (testable, not sacred)

- **Player promise:** survive an absurdly vertical race by choosing lines, chaining clean movement, and using short, readable, non-lethal interference without losing the chance to recover.
- **Core loop:** read the course → choose a safe or risky route → run/jump/slide through it → make one timely interference/prop decision → recover from mistakes → race to the finish.
- **First environment:** a graybox test of an impossible stacked-residential courtyard. The current route-choice hypothesis is a wide moving crossing versus a narrow fixed bridge that requires lateral setup; route readability and actual time/risk tradeoffs still require in-engine playtests.
- **Online target:** 8 players for the initial release target; stress and profile 16 before claiming 16-player support. Network authority is a later gate, never simulated locally and called online.
- **Out of scope for the first playable:** matchmaking, accounts, AI roster, economy/shop, seasons, multiple race modes, final art, large content library, and paid services.

## Documents

- [Game Design Document](game_design_document.md)
- [Core Gameplay Specification](core_gameplay_spec.md)
- [Technical Design Document](technical_design_document.md)
- [Visual Identity Guide](visual_identity_guide.md)
- [Character Design Specification](character_design_spec.md)
- [Environment Design Guide](environment_design_guide.md)
- [Multiplayer Architecture](multiplayer_architecture.md)
- [Progression and Economy](progression_economy.md)
- [UI/UX Specification](ui_ux_specification.md)
- [Development Roadmap](development_roadmap.md)
- [Risk Assessment](risk_assessment.md)
- [Testing Strategy](testing_strategy.md)
- [First Playable / Vertical Slice Brief](vertical_slice_brief.md)
- [Windows M01 Verification Handoff](windows_m01_verification_guide.md)

**Gate policy:** this draft authorizes only the bounded local prototype work listed above. No paid service, irreversible architecture, external distribution, or final-art production is authorized. Review the decision log and remaining blockers before the vertical-slice/production green-light.
