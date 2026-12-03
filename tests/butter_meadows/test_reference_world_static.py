from pathlib import Path
import unittest
ROOT = Path(__file__).resolve().parents[2] / 'godot'
WORLD = ROOT / 'worlds/butter_kingdom/reference_world'
class ReferenceWorldStructure(unittest.TestCase):
    def test_isolated_scenes_and_main(self):
        self.assertTrue((WORLD / 'ButterKingdomEnvironment.tscn').is_file())
        self.assertTrue((ROOT / 'worlds/butter_kingdom/art_production/ButterMeadowsArt.tscn').is_file())
        self.assertTrue((ROOT / 'worlds/butter_kingdom/level_01_butter_meadows/ButterMeadows.tscn').is_file())
        self.assertIn('reference_world/ButterKingdomEnvironment.tscn', (ROOT / 'project.godot').read_text())
    def test_library_and_no_enemy_spawn(self):
        for name in ['Castle','Windmill','VillageHouse','Tower','TraversalCapsule']:
            self.assertTrue((WORLD / 'scenes' / (name + '.tscn')).is_file())
        script = (WORLD / 'scripts/reference_world.gd').read_text()
        self.assertIn('func _spawn_encounters() -> void:\n\tpass', script)
        self.assertIn('CAPSULE.instantiate()', script)
        self.assertIn('func _animate_landmark', script)
if __name__ == '__main__': unittest.main()
