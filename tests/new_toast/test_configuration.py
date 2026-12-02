"""Static regression checks; Godot runtime behavior is covered by new_toast_smoke.gd."""
import json
import hashlib
import re
import struct
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools/gltf"))
import toast_pipeline

class ArenaConfiguration(unittest.TestCase):
    def test_each_source_clip_has_its_own_button(self):
        data = (ROOT / 'godot/assets/new_toast/toastie_source.glb').read_bytes()
        length, kind = struct.unpack_from('<I4s', data, 12)
        self.assertEqual(kind, b'JSON')
        gltf = json.loads(data[20:20 + length])
        clips = [x['name'] for x in gltf['animations']]
        self.assertEqual(len(clips), 12)
        self.assertEqual([n for n in clips if n.startswith('Run')], ['Running', 'RunFast', 'Run_03'])
        scene = (ROOT / 'godot/NewToastArena.tscn').read_text()
        buttons = re.findall(r'\[node name="([^"]+)" type="Button" parent="HUD/Panel/Margin/Rows/ClipButtons"\]', scene)
        self.assertCountEqual(buttons, clips + ["Jump_Start", "Jump_Loop", "Jump_Land"])
        self.assertEqual(len(buttons), 15)
        self.assertIn('[node name="Resume" type="Button"', scene)
        arena = (ROOT / 'godot/scripts/new_toast/arena.gd').read_text()
        self.assertIn('button.pressed.connect(_preview.bind(button.name))', arena)
        self.assertIn('player.preview_clip(String(clip))', arena)
        self.assertIn('player.resume_play()', arena)

    def test_candidate_preserves_source_structure_and_only_uses_bone_tracks(self):
        def unpack(path):
            data = path.read_bytes()
            length, kind = struct.unpack_from('<I4s', data, 12)
            self.assertEqual(kind, b'JSON')
            doc = json.loads(data[20:20 + length])
            start = 20 + length
            binary_len, chunk_type = struct.unpack_from('<I4s', data, start)
            self.assertEqual(chunk_type, b'BIN\0')
            return data, doc, data[start + 8:start + 8 + binary_len]
        source_data, source, source_bin = unpack(ROOT / 'godot/assets/new_toast/toastie_source.glb')
        _, candidate, candidate_bin = unpack(ROOT / 'godot/assets/new_toast/jump_candidate/toastie_jump_candidate.glb')
        self.assertEqual(hashlib.sha256(source_data).hexdigest(), 'c8c9552bd6ed083d484f599bc3594ca19d7f6741258dc42db4bceebd5b2a04ad')
        self.assertEqual(candidate_bin[:len(source_bin)], source_bin)
        for key in ('nodes', 'skins', 'meshes', 'materials', 'images', 'textures'):
            self.assertEqual(source.get(key), candidate.get(key), key)
        self.assertEqual([a['name'] for a in candidate['animations']], ['Jump_Start', 'Jump_Loop', 'Jump_Land'])
        joints = set(candidate['skins'][0]['joints'])
        for animation in candidate['animations']:
            for channel in animation['channels']:
                self.assertIn(channel['target']['node'], joints)
                self.assertIn(channel['target']['path'], ('rotation', 'translation', 'scale'))

    def test_jump_tracks_do_not_translate_gameplay_root_and_loop_closes(self):
        path = ROOT / 'godot/assets/new_toast/jump_candidate/toastie_jump_candidate.glb'
        doc, binary = toast_pipeline.read_glb(path.read_bytes())
        joints = set(doc['skins'][0]['joints'])
        for animation in doc['animations']:
            for channel in animation['channels']:
                node = channel['target']['node']
                self.assertIn(node, joints)
                sampler = animation['samplers'][channel['sampler']]
                values = toast_pipeline.accessor(doc, binary, sampler['output'])
                if animation['name'] == 'Jump_Loop':
                    self.assertTrue(all(abs(a-b) < 1e-6 for a,b in zip(values[0], values[-1])))
                if channel['target']['path'] == 'translation':
                    if doc['nodes'][node]['name'] == 'mixamorig:Hips':
                        self.assertTrue(all(abs(v[0]-values[0][0]) < 1e-6 and abs(v[2]-values[0][2]) < 1e-6 for v in values))
                        self.assertLessEqual(max(abs(v[1]-values[0][1]) for v in values), 0.08)
                    else:
                        self.assertTrue(all(v == values[0] for v in values))

    def test_second_running_clip_assigned(self):
        player = (ROOT / 'godot/scripts/new_toast/player.gd').read_text()
        self.assertIn('node.animation = clips["RunFast" if key == "Running" else key]', player)
        self.assertIn('desired = "Running" if inputs.running()', player)
        self.assertIn('animation_player.play(clips[key])', player)
        self.assertIn('playback.start("Idle", true)', player)

if __name__ == '__main__':
    unittest.main()
