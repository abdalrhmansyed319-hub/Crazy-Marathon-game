#!/usr/bin/env python3
import json,sys,tempfile,unittest
from pathlib import Path
import numpy as np
import trimesh
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(Path(__file__).parent));sys.path.insert(0,str(ROOT/'tools/gltf'))
from intake import inspect
from weight_region_transfer import transfer
import toast_pipeline as gltf

class FactoryTests(unittest.TestCase):
 def test_unrigged_synthetic_is_unknown(self):
  with tempfile.TemporaryDirectory() as td:
   p=Path(td)/'synthetic_character.glb';s=trimesh.Scene();s.add_geometry(trimesh.creation.box(extents=[1,.8,.3]));s.add_geometry(trimesh.creation.icosphere(radius=.2),transform=trimesh.transformations.translation_matrix([.5,0,0]));p.write_bytes(s.export(file_type='glb'));r=inspect(p)
   self.assertEqual(r['classification']['rig_state'],'unskinned_no_animation');self.assertEqual(r['classification']['archetype'],'unknown');self.assertEqual(r['mesh_count'],2);self.assertEqual(len(r['skins']),0)
 def test_real_unrigged_alien(self):
  path=ROOT/'tests/fixtures/character_factory/kenney_space_alien.glb'
  before=path.read_bytes();r=inspect(path)
  self.assertEqual(r['classification']['rig_state'],'unskinned_no_animation');self.assertEqual(r['classification']['archetype'],'unknown');self.assertGreater(r['mesh_count'],0);self.assertEqual(path.read_bytes(),before)
 def test_input_untouched_and_weight_preservation(self):
  source=ROOT/'godot/assets/toast_skin_repair_diagnostic_unapproved.glb';cfg=ROOT/'configs/character_factory/toast_face_weight_trial.json';before=source.read_bytes()
  with tempfile.TemporaryDirectory() as td:
   out=Path(td)/'candidate.glb';summary=transfer(source,cfg,out);self.assertGreater(summary['changed_vertices'],0);self.assertEqual(source.read_bytes(),before)
   a,ab=gltf.read_glb(before);b,bb=gltf.read_glb(out.read_bytes());self.assertEqual(a,b)
   attrs=a['meshes'][0]['primitives'][0]['attributes'];j0=np.array(gltf.accessor(a,ab,attrs['JOINTS_0']));w0=np.array(gltf.accessor(a,ab,attrs['WEIGHTS_0']));j1=np.array(gltf.accessor(b,bb,attrs['JOINTS_0']));w1=np.array(gltf.accessor(b,bb,attrs['WEIGHTS_0']));self.assertLess(np.max(np.abs(w1.sum(axis=1)-1)),3e-7);self.assertTrue(np.isfinite(w1).all());self.assertGreaterEqual(w1.min(),0)
   names=[a['nodes'][n].get('name') for n in a['skins'][0]['joints']];protected=names.index('Bone_017');self.assertLess(np.max(abs(np.where(j0==protected,w0,0).sum(axis=1)-np.where(j1==protected,w1,0).sum(axis=1))),1e-7)
   for field in ('POSITION','NORMAL','TEXCOORD_0'):
    self.assertTrue(np.array_equal(gltf.accessor(a,ab,attrs[field]),gltf.accessor(b,bb,attrs[field])))
   with self.assertRaises(ValueError):transfer(source,cfg,out)
   with self.assertRaises(ValueError):transfer(source,cfg,source)
 def test_hash_mismatch_is_rejected(self):
  with tempfile.TemporaryDirectory() as td:
   cfg=Path(td)/'config.json';data=json.loads((ROOT/'configs/character_factory/toast_face_weight_trial.json').read_text());data['source_sha256']='not-a-real-hash';cfg.write_text(json.dumps(data))
   with self.assertRaises(ValueError):transfer(ROOT/'godot/assets/toast_skin_repair_diagnostic_unapproved.glb',cfg,Path(td)/'out.glb')
if __name__=='__main__':unittest.main()
