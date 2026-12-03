"""Structural checks only; headless Godot smoke and visual tests are separate."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[2]
LEVEL = ROOT / 'godot/worlds/butter_kingdom/level_01_butter_meadows'

class ButterMeadowsFiles(unittest.TestCase):
    def test_level_resources_exist(self):
        level = (LEVEL / 'ButterMeadows.tscn').read_text()
        self.assertIn('scripts/meadows.gd', level)
        for name in ('ButterTerrain', 'GreatTree', 'Creamfall', 'OldChurn', 'Cottage', 'ButterFlower', 'Mushroom', 'Bridge', 'TimedCreamVent'):
            self.assertTrue((LEVEL / 'scenes' / f'{name}.tscn').exists(), name)
        for texture in ('butter.png', 'wood.png', 'stone.png'):
            self.assertTrue((LEVEL / 'textures' / texture).exists(), texture)
    def test_reuses_gameplay(self):
        code = (LEVEL / 'scripts/meadows.gd').read_text()
        self.assertIn('extends "res://scripts/world/meadow.gd"', code)
        self.assertIn('super._physics_process(delta)', code)
        self.assertIn('_gate_and_puzzle()', code)
        self.assertIn('_plant_beds()', code)
        self.assertIn('MultiMeshInstance3D.new()', code)
        self.assertTrue((ROOT / 'godot/assets/butter_soldier/butter_brigade_source.glb').exists())

if __name__ == '__main__': unittest.main()
