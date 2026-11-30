# Documentation

This directory contains reviewed project specifications, decisions, art briefs, QA records, and performance evidence. Keep documentation versioned with the work it governs; every subdirectory has its own README describing its contract.

## Standards

- [3D art production standard](art/3d_art_production_standard.md)
- [World-building and level design doctrine](art/world_building_and_level_design_doctrine.md)
- [Gameplay programming doctrine](systems/gameplay_programming_doctrine.md)

## Rules

- A system spec is approved before code begins and lives under `systems/`.
- Cross-system or standards exceptions are recorded as ADRs under `decisions/` before implementation.
- Specs name an owner, inputs/outputs, dependencies, validation steps, failure cases, and performance budget.
- Do not store generated captures, exports, or private credentials here. Link to approved artifact storage when required.
