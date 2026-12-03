from pathlib import Path
import unittest
ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / 'godot/worlds/butter_kingdom/art_production'

class ProductionArtFiles(unittest.TestCase):
    def test_scene_and_rollback_exist(self):
        self.assertTrue((ART / 'ButterMeadowsArt.tscn').is_file())
        self.assertTrue((ART.parent / 'level_01_butter_meadows/ButterMeadows.tscn').is_file())
        self.assertIn('extends "res://worlds/butter_kingdom/level_01_butter_meadows/scripts/meadows.gd"', (ART / 'scripts/art_meadows.gd').read_text())
    def test_mesh_library_and_texture_sets(self):
        for kind in ('Tree','Cascade','Churn','Cottage','Plants','Mushroom','Ridge','Barrel','Bridge','Sign','Debris'):
            self.assertTrue((ART / 'scenes' / (kind + '.tscn')).is_file(), kind)
        for name in ('fresh_butter','aged_butter','cream','bark','wood','stone','leaf','metal','caramel','fabric'):
            for map_type in ('albedo','normal','roughness'):
                self.assertTrue((ART / 'textures' / (name + '_' + map_type + '.png')).is_file())

if __name__ == '__main__': unittest.main()
