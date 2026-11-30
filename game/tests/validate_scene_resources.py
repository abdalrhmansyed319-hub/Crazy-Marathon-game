#!/usr/bin/env python3
"""Check Godot text-scene dependencies without requiring a Godot executable."""

from __future__ import annotations

import re
import sys
from pathlib import Path

GAME_DIR = Path(__file__).resolve().parents[1]
PROJECT_FILE = GAME_DIR / "project.godot"
RESOURCE_FILES = sorted((*GAME_DIR.rglob("*.tscn"), *GAME_DIR.rglob("*.tres")))


def main() -> int:
    errors: list[str] = []
    for resource_file in RESOURCE_FILES:
        text = resource_file.read_text(encoding="utf-8")
        load_steps_match = re.search(r"^\[\w+_scene load_steps=(\d+)", text, re.MULTILINE)
        if not load_steps_match:
            load_steps_match = re.search(r"^\[gd_resource[^\]]*load_steps=(\d+)", text, re.MULTILINE)
        external_count = len(re.findall(r"^\[ext_resource\b", text, re.MULTILINE))
        subresource_count = len(re.findall(r"^\[sub_resource\b", text, re.MULTILINE))
        if load_steps_match:
            declared = int(load_steps_match.group(1))
            expected = external_count + subresource_count + 1
            if declared != expected:
                errors.append(
                    f"{resource_file.relative_to(GAME_DIR)}: load_steps={declared}, expected {expected}"
                )

        resource_ids = re.findall(
            r'^\[(?:ext_resource|sub_resource)\b[^\]]*\bid="([^"]+)"',
            text,
            re.MULTILINE,
        )
        if len(resource_ids) != len(set(resource_ids)):
            errors.append(f"{resource_file.relative_to(GAME_DIR)}: duplicate resource IDs")

        for relative_path in re.findall(r'\bpath="res://([^"]+)"', text):
            target = (GAME_DIR / relative_path).resolve()
            if not target.is_relative_to(GAME_DIR.resolve()):
                errors.append(
                    f"{resource_file.relative_to(GAME_DIR)}: resource path escapes game/: {relative_path}"
                )
            elif not target.is_file():
                errors.append(
                    f"{resource_file.relative_to(GAME_DIR)}: missing res://{relative_path}"
                )

    project_text = PROJECT_FILE.read_text(encoding="utf-8")
    main_scene_match = re.search(r'^run/main_scene="res://([^"]+)"', project_text, re.MULTILINE)
    if not main_scene_match:
        errors.append("project.godot: run/main_scene is missing or malformed")
    else:
        main_scene = GAME_DIR / main_scene_match.group(1)
        if not main_scene.is_file():
            errors.append(f"project.godot: main scene does not exist: {main_scene_match.group(1)}")

    input_section_match = re.search(
        r"^\[input\](.*?)(?=^\[|\Z)", project_text, re.MULTILINE | re.DOTALL
    )
    if not input_section_match:
        errors.append("project.godot: [input] section is missing")
    else:
        input_section = input_section_match.group(1)
        declared_actions = set(
            re.findall(r"^([a-z][a-z0-9_]*)=\{", input_section, re.MULTILINE)
        )
        used_actions: set[str] = set()
        for script_file in GAME_DIR.rglob("*.gd"):
            script_text = script_file.read_text(encoding="utf-8")
            for arguments in re.findall(r"Input\.get_vector\(([^)]*)\)", script_text):
                used_actions.update(re.findall(r'"([^"]+)"', arguments))
            used_actions.update(
                re.findall(
                    r'Input\.is_action_(?:pressed|just_pressed|just_released)\("([^"]+)"',
                    script_text,
                )
            )
        for missing_action in sorted(used_actions - declared_actions):
            errors.append(f"project.godot: InputMap action is not declared: {missing_action}")

    if errors:
        print("Scene/resource preflight failed:", file=sys.stderr)
        for error in errors:
            print(f"- {error}", file=sys.stderr)
        return 1

    print(
        f"Scene/resource preflight passed: {len(RESOURCE_FILES)} .tscn/.tres files, "
        "resource paths, IDs, load_steps, main scene, and script InputMap actions."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
