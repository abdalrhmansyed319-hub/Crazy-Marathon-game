#!/usr/bin/env python3
"""Numerical consistency checks; not a visual or anatomical validation."""
import json
import math
import unittest
from pathlib import Path
import numpy as np
import toast_pipeline as gltf
import rig_probe

ROOT = Path(__file__).resolve().parents[2]

class ProbeTests(unittest.TestCase):
    def test_source_and_complete_report(self):
        original = (ROOT / 'google_drive/super Toast character.glb').read_bytes()
        report = json.loads((ROOT / 'docs/milestone_01_1_rig_probe.json').read_text())
        self.assertEqual(gltf.sha(original), gltf.EXPECTED_SHA)
        self.assertEqual(report['source_sha256'], gltf.EXPECTED_SHA)
        self.assertEqual(len(report['joints']), 29)
        self.assertLess(report['neutral_max_skin_reconstruction_error'], 1e-5)
        self.assertEqual(len({b['name'] for b in report['joints']}), 29)
        self.assertTrue(all(set(b['probe_positive_5_degrees']) == {'X', 'Y', 'Z'} for b in report['joints']))

    def test_independent_skin_evaluation(self):
        data = (ROOT / 'google_drive/super Toast character.glb').read_bytes()
        doc, binary = gltf.read_glb(data); skin = doc['skins'][0]; nodes = doc['nodes']; ids = skin['joints']
        parent = {c: i for i, n in enumerate(nodes) for c in n.get('children', [])}
        target = next(i for i,n in enumerate(nodes) if n['name'] == 'Bone_010')
        report = json.loads((ROOT / 'docs/milestone_01_1_rig_probe.json').read_text())
        expected = next(b for b in report['joints'] if b['name'] == 'Bone_010')['probe_positive_5_degrees']['X']
        attrs = doc['meshes'][0]['primitives'][0]['attributes']
        positions = np.asarray(gltf.accessor(doc,binary,attrs['POSITION']),dtype=np.float64)
        positions = np.column_stack((positions, np.ones(len(positions))))
        indices = np.asarray(gltf.accessor(doc,binary,attrs['JOINTS_0']))
        weights = np.asarray(gltf.accessor(doc,binary,attrs['WEIGHTS_0']))
        binds = [np.array(a).reshape((4,4),order='F') for a in gltf.accessor(doc,binary,skin['inverseBindMatrices'])]
        def compute(perturb):
            cache = {}
            def world(i):
                if i not in cache:
                    m = rig_probe.transform(nodes[i])
                    if perturb and i == target: m = m @ rig_probe.rot('X', math.radians(5))
                    cache[i] = world(parent[i]) @ m if i in parent else m
                return cache[i]
            vertex = np.zeros((len(positions),4))
            for j,n in enumerate(ids):
                w = np.sum(np.where(indices == j, weights, 0),axis=1)
                vertex += w[:,None] * ((world(n) @ binds[j] @ positions.T).T)
            return vertex[:,:3]
        dist = np.linalg.norm(compute(True)-compute(False),axis=1)
        self.assertEqual(int((dist > 0.001).sum()), expected['vertices_displaced_over_0_001_units'])
        self.assertAlmostEqual(float(dist.max()), expected['max_displacement'], places=8)

if __name__ == '__main__': unittest.main()
