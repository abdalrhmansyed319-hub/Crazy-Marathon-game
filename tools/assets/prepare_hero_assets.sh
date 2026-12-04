#!/usr/bin/env bash
# Requires locally installed gltf-transform 4.2.1. No network or Blender required.
set -euo pipefail
cd "$(dirname "$0")/../.."
cli=${GLTF_TRANSFORM:-gltf-transform}
for src in godot/assets/external/kaykit-forest/source/*.gltf; do
  "$cli" copy "$src" "godot/assets/external/kaykit-forest/prepared/$(basename "${src%.gltf}").glb"
done
"$cli" simplify godot/assets/external/polyhaven-boulder-01/source/boulder_01_1k.gltf godot/assets/external/polyhaven-boulder-01/prepared/boulder_01.glb --ratio 0.15 --error 0.01
