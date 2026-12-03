"""Structural checks only; gameplay requires Godot runtime tests."""
import hashlib, json, struct, unittest
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
class SourceAsset(unittest.TestCase):
    def test_source_integrity_and_scene(self):
        path = ROOT / 'godot/assets/butter_soldier/butter_brigade_source.glb'
        data = path.read_bytes()
        self.assertEqual(hashlib.sha256(data).hexdigest(), '238a05b973063985b175ac2aae507048a792ec999b8e8146ea7fec7593049d17')
        length, chunk = struct.unpack_from('<I4s', data, 12)
        self.assertEqual(chunk, b'JSON')
        model = json.loads(data[20:20+length])
        self.assertEqual([a['name'] for a in model['animations']], ['Running','Walking','Alert','Boxing_Practice','Dead','Run_03'])
        self.assertEqual((len(model['meshes']),len(model['skins']),len(model['materials'])), (1,1,1))
        scene = (ROOT / 'godot/scenes/enemies/ButterSoldier.tscn').read_text()
        self.assertIn('res://assets/butter_soldier/butter_brigade_source.glb', scene)
    def test_meadow_spawns_original_soldiers(self):
        scene = (ROOT / 'godot/scripts/world/meadow.gd').read_text()
        self.assertIn('res://scenes/enemies/ButterSoldier.tscn', scene)
        self.assertEqual(scene.count('_spawn_soldier(Vector3('), 5)
        self.assertIn('controls.consume("attack")', scene)
if __name__ == '__main__': unittest.main()
