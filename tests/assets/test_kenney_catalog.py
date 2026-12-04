import hashlib
import json
import struct
import unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
CATALOG=ROOT/'docs/assets/catalog.json'

def gltf(path):
    data=path.read_bytes()
    magic,version,total=struct.unpack_from('<4sII',data)
    assert magic==b'glTF' and version==2 and total==len(data)
    n,t=struct.unpack_from('<II',data,12)
    assert t==0x4e4f534a
    return json.loads(data[20:20+n])

class AssetRegister(unittest.TestCase):
    def test_catalog_records_and_hashes(self):
        c=json.loads(CATALOG.read_text())
        self.assertGreaterEqual(len(c['records']),14)
        for row in c['records']:
            path=ROOT / row['local_path']
            self.assertTrue(path.is_file(),row['local_path'])
            self.assertEqual(hashlib.sha256(path.read_bytes()).hexdigest(),row['sha256'])
            self.assertEqual(row['license'],'CC0-1.0')
            self.assertTrue((ROOT / row['license_file']).is_file())
    def test_working_copies_self_contained(self):
        base=ROOT/'godot/assets/external/kenney/fantasy-town-kit'
        for name in ('cart','lantern','fence-broken'):
            src=gltf(base/(name+'.glb'))
            dst=gltf(base/'prepared'/(name+'.glb'))
            self.assertEqual(src['images'][0]['uri'],'Textures/colormap.png')
            self.assertEqual(dst['images'][0]['mimeType'],'image/png')
            self.assertIn('bufferView',dst['images'][0])
            self.assertNotIn('uri',dst['images'][0])
            self.assertEqual(src['meshes'],dst['meshes'])
    def test_reference_scene_has_dressing(self):
        scene=ROOT/'godot/worlds/butter_kingdom/reference_world/scripts/reference_world.gd'
        self.assertIn('KENNEY_DRESSING.instantiate()',scene.read_text())

if __name__=='__main__': unittest.main()
