#!/usr/bin/env python3
"""Data-level checks only; these are not visual or Godot runtime tests."""
import math
import unittest
from pathlib import Path
import toast_pipeline as pipeline

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'google_drive/super Toast character.glb'
PROTOTYPE = ROOT / 'godot/assets/toast_idle_prototype.glb'


class PrototypeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source_bytes = SOURCE.read_bytes()
        cls.source, cls.source_bin = pipeline.read_glb(cls.source_bytes)
        cls.output, cls.output_bin = pipeline.read_glb(PROTOTYPE.read_bytes())

    def test_original_hash_and_preserved_data(self):
        self.assertEqual(pipeline.sha(self.source_bytes), pipeline.EXPECTED_SHA)
        self.assertEqual(self.output_bin[:len(self.source_bin)], self.source_bin)
        for key in ('nodes', 'skins', 'meshes', 'materials', 'images', 'textures'):
            self.assertEqual(self.output.get(key), self.source.get(key), key)
        for key in ('accessors', 'bufferViews'):
            self.assertEqual(self.output[key][:len(self.source[key])], self.source[key])

    def test_animation_binding_and_loop(self):
        animation, = self.output['animations']
        self.assertEqual(animation['name'], 'idle_prototype')
        channel, = animation['channels']
        self.assertEqual(self.output['nodes'][channel['target']['node']]['name'], 'Bone_017')
        self.assertEqual(channel['target']['path'], 'rotation')
        sampler = animation['samplers'][channel['sampler']]
        times = pipeline.accessor(self.output, self.output_bin, sampler['input'])
        values = pipeline.accessor(self.output, self.output_bin, sampler['output'])
        self.assertEqual(len(times), 73)
        self.assertEqual(len(values), len(times))
        self.assertAlmostEqual(times[-1][0], 2.4, places=5)
        self.assertTrue(all(a[0] < b[0] for a, b in zip(times, times[1:])))
        self.assertEqual(values[0], values[-1])
        self.assertTrue(all(abs(math.sqrt(sum(x*x for x in q)) - 1) < 1e-6 for q in values))
        self.assertNotEqual(values[0], values[18])

    def test_skin_weights(self):
        result = pipeline.inspect(self.source, self.source_bin, self.source_bytes)
        self.assertEqual(len(result['joints']), 29)
        self.assertEqual(result['animations'], [])
        self.assertEqual(result['skinning']['zero_sum_vertices'], 0)
        self.assertAlmostEqual(result['skinning']['min_sum'], 1, places=5)
        self.assertAlmostEqual(result['skinning']['max_sum'], 1, places=5)


if __name__ == '__main__':
    unittest.main()
