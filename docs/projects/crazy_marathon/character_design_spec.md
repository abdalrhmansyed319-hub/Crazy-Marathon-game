# CRAZY MARATHON — Character Design Specification

**Status:** Pre-production character direction; no final character asset exists.

## Read and personality

Racers are readable, expressive competitors before they are costume mannequins. Keep a distinctive head/torso silhouette, clear limb separation in motion, visible hands for pickup/shove actions, and a readable facing direction. Comedy comes from anticipation, pose, timing, and recovery—not injury detail. Character colors support team/readability but never replace names, shape, or UI cues.

## Build and customization

Use one standard body rig and shared animation contract for the first release roster where proportions allow. Cosmetics are modular, cosmetic-only attachments with explicit sockets and clipping tests. Clothing may not obscure hitboxes, hand/foot contact, or key animation reads; visual variants may not alter collision, speed, visibility, or gameplay advantage. Reuse materials/atlases; no per-item shader explosion.

## Rig and animation budgets

Follow `docs/art/3d_art_production_standard.md`: standard biped ≤50 deform bones, hero biped ≤65; maximum 4 influences/vertex with weights normalized to 1.0 ±0.01. Facial blend shapes default ≤24, with a project/profiled approval for more. DCC controls never export. Default locomotion is in-place and motor-owned; root motion is a specifically declared state only.

Required readable clip families: idle, walk/run/sprint, jump start/fall/land, slide, stumble/knockdown/recover, bump, pickup, throw, victory/defeat, and menu idle as needed. Each clip has loop/additive/root-motion metadata and passes transitions at 0.75×, 1×, and 1.25× playback. A controlled stumble is preferred over unrestricted ragdoll so input recovery and multiplayer state remain predictable.

## First-playable policy

Use a capsule plus simple colored mesh only. It must communicate height, forward direction, contact, and slide posture; no cosmetic system or final character production until movement and hit reaction pass playtests.
