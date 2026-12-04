import hashlib
import json
import unittest
from pathlib import Path
from test_kenney_catalog import ROOT, gltf

class HeroAssets(unittest.TestCase):
    def test_source_dependencies_and_prepared_textures(self):
        catalog = json.loads((ROOT / 'docs/assets/catalog.json').read_text())
        heroes = [r for r in catalog['records'] if r['id'].startswith('hero:')]
        self.assertEqual(len(heroes), 8)
        for row in heroes:
            path = ROOT / row['local_path']
            self.assertEqual(hashlib.sha256(path.read_bytes()).hexdigest(), row['sha256'])
            if ':source:' in row['id']:
                data = json.loads(path.read_text())
                for dep in data.get('buffers', []) + data.get('images', []):
                    self.assertTrue((path.parent / dep['uri']).is_file(), dep['uri'])
            else:
                data = gltf(path)
                self.assertTrue(data.get('images'))
                for image in data['images']:
                    self.assertIn('bufferView', image)
                    self.assertNotIn('uri', image)
        scene = (ROOT / 'godot/worlds/butter_kingdom/reference_world/scripts/reference_world.gd').read_text()
        self.assertIn('HERO_DRESSING.instantiate()', scene)

if __name__ == '__main__': unittest.main()
