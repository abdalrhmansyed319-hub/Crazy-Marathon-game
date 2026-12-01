#!/usr/bin/env python3
"""Regression checks for diagnostic data, not validation of anatomy or visuals."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
import toast_pipeline as gltf

ROOT=Path(__file__).resolve().parents[2]
SOURCE=ROOT/'google_drive/super Toast character.glb'
REPORT=ROOT/'docs/character/anatomical_weight_diagnostics.json'

class DiagnosisTests(unittest.TestCase):
    def test_reproducible_weight_report(self):
        with tempfile.TemporaryDirectory() as d:
            out=Path(d)/'weights.json'
            subprocess.run([sys.executable,str(ROOT/'tools/gltf/diagnose_weights.py'),'--source',str(SOURCE),'--output',str(out)],cwd=ROOT,check=True,capture_output=True)
            actual=json.loads(out.read_text());expected=json.loads(REPORT.read_text())
            self.assertEqual(actual,expected)
            self.assertEqual(len(actual['rows']),29)
            self.assertLess(abs(actual['weight_sum_min']-1),1e-5)
            self.assertLess(abs(actual['weight_sum_max']-1),1e-5)
            for row in actual['rows']:
                self.assertLess(row['bind_identity_max_abs_error'],1e-5)
                self.assertLess(row['global_basis_orthonormal_max_abs_error'],1e-5)
    def test_all_single_joint_axis_probes_reproduce(self):
        with tempfile.TemporaryDirectory() as d:
            out=Path(d)/'probes.json'
            subprocess.run([sys.executable,str(ROOT/'tools/gltf/rig_probe.py'),'--source',str(SOURCE),'--output',str(out)],cwd=ROOT,check=True,capture_output=True)
            actual=json.loads(out.read_text())
            expected=json.loads((ROOT/'docs/milestone_01_1_rig_probe.json').read_text())
            self.assertEqual(actual,expected)
            self.assertEqual(sum(len(row['probe_positive_5_degrees']) for row in actual['joints']),87)

    def test_protect_assets(self):
        for dest in [SOURCE,ROOT/'godot/assets/toast_original.glb', ROOT/'godot/assets/toast_idle_prototype.glb']:
            result=subprocess.run([sys.executable,str(ROOT/'tools/gltf/diagnose_weights.py'),'--source',str(SOURCE),'--output',str(dest)],cwd=ROOT,capture_output=True,text=True)
            self.assertNotEqual(result.returncode,0)
            self.assertIn('Protected asset output',result.stderr)
        self.assertEqual(gltf.sha(SOURCE.read_bytes()),gltf.EXPECTED_SHA)
        self.assertEqual(gltf.sha((ROOT/'godot/assets/toast_idle_prototype.glb').read_bytes()),'e3b04742e7c32b9200fccd8ecd42bbe6a561de94742b1fa96bf1f3198e374bbc')
    def test_map_covers_source(self):
        doc,_=gltf.read_glb(SOURCE.read_bytes());text=(ROOT/'docs/character/milestone_01_3_anatomical_map.md').read_text()
        for i,n in enumerate(doc['skins'][0]['joints']):
            self.assertIn('### %s — skin %d, node %d' %(doc['nodes'][n]['name'],i,n),text)

if __name__=='__main__':unittest.main()
