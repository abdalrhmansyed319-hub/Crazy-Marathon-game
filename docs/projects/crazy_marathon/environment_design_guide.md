# CRAZY MARATHON — Environment Design Guide

**Status:** The first map is a measured graybox hypothesis. Kit archetypes and final art direction remain subject to review.

## First map: The Stacked Block (working title)

A giant residential courtyard folds upward through balconies, stairs, walkways, and a lobby that seems to lead back above the start. The first test course uses one safe, longer courtyard/stair route and one risky, shorter balcony route. The route decision must be understandable from the approach; the shortcut is dangerous because of width, gap, or timing—not because its collision is unclear. A moving lift, low lintel, and recovery checkpoint test movement verbs. The finish is visible as a long-range landmark, with a local cue at every hidden turn.

This environment was chosen to validate verticality and route choice. The current M01 scene is a simplified test: a moving-platform crossing versus a narrow fixed bridge, with a hurdle, slide gate, crate, checkpoint, and finish; the full stair/balcony layout above is not built. It is not yet verified in Godot. This does not commit the project to a single biome or authorize final art. The four named visual references were not available in the workspace.

## Environment families and gameplay identity

- **Impossible residential city:** stacked homes, balconies, bridges, rooftops; vertical shortcut choice and sightline management.
- **Giant courtyard:** scale contrast, multi-level routes, underground return paths, climbing.
- **Endless office:** corridors, desks, elevators, stairwells; loop reading, cover/obstruction, route memory.
- **Giant red ballroom:** large sightlines, multiple floors, moving platforms, high-risk crossings.
- **Future families:** malls, hotels, playgrounds, rooftop neighborhoods, parking, factories, impossible staircases, supermarkets, and floating structures. Each must add a distinct race grammar.

## Level gates

Every level has an approved LDD, scaled paper map, route/sightline plan, and traversal envelope before editor work. Greybox uses collision-correct primitive geometry. Five first-time players test route and movement before art. Art preserves clearance, collision, silhouette, landmarks, and route. Lighting preserves grayscale readability and low-quality fallback. The worst view is measured in a release-like build before lock.

Retain existing world standards: human-scale clearance; 1 m = 1 unit; 0.5 m structural snap grid; jump limits derived from 9/10 traversal tests; mandatory jumps ≤0.70 of D90/H90, optional ≤0.85; room draw-call and per-asset triangle budgets; LOD/HLOD and occlusion verified at camera distances. Decorative collision may not reduce the route or create accidental cover.

## Reusable obstacle content

Obstacle scenes expose typed Resources for timing, amplitude, speed, collision layer, hazard state, and reset policy. First reusable primitives: static blocker, low slide gate, gap/landing, moving platform, checkpoint, finish trigger, and throwable prop. Each has a debug/readability state and collision test. Designers compose scenes/data; one-off scripts per obstacle are rejected.
