# CRAZY MARATHON — UI/UX Specification

**Status:** Flow and acceptance proposal; first prototype uses only a minimal race HUD.

## Information hierarchy

During a race, show the next action/route cue in the world first; HUD confirms start/countdown, race time, checkpoint/recovery, interaction readiness/cooldown, position only when authoritative, and finish state. Avoid clutter that obscures landings or hazards. A hit must have readable anticipation, impact, recovery, and a clear immunity state without relying on color alone.

## Screen flow

Launch → main menu → choose offline practice or online → (online: room browser/private code/friends/readiness) → map/settings → countdown → race HUD → results/rewards → rematch/lobby. Pause exposes resume, settings/remapping, restart/leave with confirmation. Disconnected, matchmaking failure, full room, invalid code, save error, and unavailable service each have actionable states. No visible button may be a no-op; unavailable features are hidden or explicitly disabled with reason.

Planned screens: main/play, offline/time trial, online/lobby/private room, customization/inventory/shop, profile/statistics/leaderboard, settings/accessibility, pause, race HUD, results/rewards. Implementation is milestone-gated; the first build needs only HUD, pause/restart, and finish results.

## Accessibility and device support

Keyboard/mouse and controller use semantic InputMap actions, remapping, sensitivity and deadzone data. UI supports keyboard/controller focus order, clear selected/disabled states, readable text scaling, non-color-only signals, motion reduction, separate audio sliders, and safe pause/recovery. Test 1920×1080, 1280×720, ultrawide/supported aspect ratios, and Arabic/RTL layout when localization enters scope. All player text is externalizable; no script-embedded copy.

## Acceptance

Every flow has loading, empty, error, success, and return/back states as relevant. Focus order, remapping, pause, resolution scaling, text expansion, audio feedback, color-independent race cues, and all disabled controls are manually checked. Online UI is not called functional until real clients and services are configured and tested.
