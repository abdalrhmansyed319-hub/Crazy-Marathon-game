# Test contract

Automated tests and deterministic fixtures for CRAZY MARATHON live here. `run_all.gd` currently defines eight profile-validation assertions; use Godot 4.7.2-stable headless for project import/parse and the local test runner. `validate_scene_resources.py` is an engine-independent check for text-scene/resource paths, IDs, `load_steps`, the entry scene, and referenced InputMap actions. Keep pure rules separate from scene/physics integration tests. Each test reports a stable test name and exits nonzero on failure.

Manual playtest, network, visual, and reference-hardware checklists live in `docs/projects/crazy_marathon/testing_strategy.md`. Do not describe static lint or the Python preflight as a Godot runtime test.
