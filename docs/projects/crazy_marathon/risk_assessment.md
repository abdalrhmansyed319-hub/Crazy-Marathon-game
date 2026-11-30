# CRAZY MARATHON — Risk Assessment

**Status:** Initial risk register. Review every two-week cycle and at each gate. Severity: H = gate risk, M = material, L = monitor.

| Risk | Sev. | Evidence/trigger | Mitigation and gate |
|---|---:|---|---|
| Movement is not fun or responsive | H | New players cannot repeat the core action or struggle with camera/landing | M01 graybox, five uncoached testers, two-week timebox; tune before adding systems; redefine/kill after two failed iterations. |
| Multiplayer physics/desync is too costly | H | Bump, moving platforms, thrown objects, and falls diverge across clients | M01a two-client authoritative spike; simplify physical interactions or design server-owned outcomes before content scale. No fake online. |
| Scope grows beyond a small-team content rate | H | New modes/maps/characters appear without equal cuts | One slice; estimate from measured repeated units; 20% reserve; feature additions trade scope 1:1; Producer owns scope. |
| Chaos becomes unfair or grief-heavy | H | Long stun, camping, unavoidable knockback, spawn abuse | Telegraphed Bump, whiff cost, short stagger, immunity/recovery, checkpoint protection; test 4/5 route/movement gates and adversarial play. |
| 3D rendering/physics misses target | H | Worst-view GPU/CPU or 8–16-player stress exceeds Charter | Name reference PC before acceptance; profile at 1080p release-like build; LOD, material and draw-call budgets; cut effects/content before frame budget. |
| Backend/hosting cost or operations is unknown | H | Authentication, matchmaking, region, moderation, persistence have no owner/cost | Keep adapters service-neutral; no paid provider until approved; deployment and cost model required for M03. |
| Visual identity lacks usable source references | M | Four cited images unavailable in current repo/message | Request/attach or replace with licensed annotated board before final art direction; graybox and layout work can proceed. |
| Art/content pipeline is slower than plan | H | Slice requires bespoke pieces or repeated one-off materials | Use a representative modular kit and full import path; measure cycle time; no map library until throughput proven. |
| Save/economy exploitation or data loss | M | Client-sourced rewards, invalid profiles, migration failure | Local versioned saves offline; server-side online grant/transaction authority; migration/corruption tests before economy release. |
| Accessibility/localization is late | M | HUD relies on color, small text, or fixed-width English | Semantic cues, remappable input, localization-ready UI from prototype; RTL and expansion QA before beta. |
| Toolchain unverified in current workspace | H | Godot/LFS unavailable; no game reference GPU | Pin 4.7.2; CI/engine installation and LFS setup are M00/M01 blockers; no test/performance claims until actual tool/host available. |
| Rights or moderation risk | M | Unlicensed references/brand likeness, abusive names, online harassment | Track provenance; original design; moderation/reporting/privacy plan before public online tests. |

## Kill or redefine triggers

Cancel or redefine if: core fun fails twice; the online pillar cannot be delivered within budget/operations capacity; legal/rights/platform constraints block release; measured art/engineering throughput cannot fit the minimum game; or performance misses the hard target after reasonable scope reduction. Do not use overtime, sunk cost, or content volume as a substitute for evidence.
