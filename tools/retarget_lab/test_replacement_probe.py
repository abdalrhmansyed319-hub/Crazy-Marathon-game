#!/usr/bin/env python3
"""Integrity and reproducibility only; these tests cannot establish movement quality."""
import json,sys,unittest,subprocess,tempfile
from pathlib import Path
import numpy as np
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'tools/gltf'));import toast_pipeline as g
class ReplacementTests(unittest.TestCase):
 @classmethod
 def setUpClass(cls):
  cls.source=(ROOT/'google_drive/super Toast character.glb').read_bytes();cls.sd,cls.sb=g.read_glb(cls.source);cls.rd,cls.rb=g.read_glb((ROOT/'godot/assets/toast_replacement_rig_diagnostic_unapproved.glb').read_bytes());cls.ad,cls.ab=g.read_glb((ROOT/'godot/assets/toast_skin_repair_diagnostic_unapproved.glb').read_bytes())
 def test_original_and_approved_idle(self):
  self.assertEqual(g.sha(self.source),g.EXPECTED_SHA);self.assertEqual(g.sha((ROOT/'godot/assets/toast_idle_prototype.glb').read_bytes()),'e3b04742e7c32b9200fccd8ecd42bbe6a561de94742b1fa96bf1f3198e374bbc')
 def test_geometry_materials_skeleton(self):
  for key in ('materials','images','textures','samplers'):self.assertEqual(self.sd.get(key),self.rd.get(key))
  a=self.sd['meshes'][0]['primitives'][0];b=self.rd['meshes'][0]['primitives'][0];self.assertEqual(a['indices'],b['indices']);self.assertEqual(a['material'],b['material'])
  for key in ('POSITION','NORMAL','TEXCOORD_0'):self.assertEqual(a['attributes'][key],b['attributes'][key]);self.assertEqual(g.accessor(self.sd,self.sb,a['attributes'][key]),g.accessor(self.rd,self.rb,b['attributes'][key]))
  self.assertEqual(len(self.rd['skins'][0]['joints']),17);self.assertNotIn('animations',self.rd)
  weights=np.array(g.accessor(self.rd,self.rb,b['attributes']['WEIGHTS_0']));ids=np.array(g.accessor(self.rd,self.rb,b['attributes']['JOINTS_0']));self.assertLess(np.max(abs(weights.sum(axis=1)-1)),1e-5);self.assertTrue(np.all(ids<17));self.assertTrue(np.all(weights>=0))
 def test_regenerate_and_no_overwrite(self):
  script=ROOT/'tools/retarget_lab/build_replacement_probe.py'
  for p in [ROOT/'godot/assets/toast_original.glb',ROOT/'godot/assets/toast_idle_prototype.glb',ROOT/'godot/assets/toast_replacement_rig_diagnostic_unapproved.glb']:
   r=subprocess.run([sys.executable,str(script),str(p)],capture_output=True,text=True);self.assertNotEqual(r.returncode,0)
  with tempfile.TemporaryDirectory() as d:
   p=Path(d)/'trial.glb';subprocess.run([sys.executable,str(script),str(p)],check=True,capture_output=True);self.assertEqual(p.read_bytes(),(ROOT/'godot/assets/toast_replacement_rig_diagnostic_unapproved.glb').read_bytes())
 def test_comparison_baseline(self):
  r=json.loads((ROOT/'docs/character/rig_decision_metrics.json').read_text());a=r['toast_skin_repair_diagnostic_unapproved.glb'];b=r['toast_replacement_rig_diagnostic_unapproved.glb'];self.assertLess(a['neutral_max_error'],1e-5);self.assertLess(b['neutral_max_error'],1e-5)
  for case in ('shoulder_neg','shoulder_pos','elbow_neg','elbow_pos','hip_pos','hip_neg','knee_pos','knee_neg','torso'):
   self.assertAlmostEqual(a[case]['face_heuristic_mean_displacement'],b[case]['face_heuristic_mean_displacement'],places=6)
if __name__=='__main__':unittest.main()
