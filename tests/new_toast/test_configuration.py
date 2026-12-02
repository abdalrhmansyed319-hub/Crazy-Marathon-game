"""Static regression checks; Godot runtime behavior is covered by new_toast_smoke.gd."""
import json
import re
import struct
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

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
        self.assertCountEqual(buttons, clips)
        self.assertEqual(len(buttons), 12)
        self.assertIn('[node name="Resume" type="Button"', scene)
        arena = (ROOT / 'godot/scripts/new_toast/arena.gd').read_text()
        self.assertIn('button.pressed.connect(_preview.bind(button.name))', arena)
        self.assertIn('player.preview_clip(String(clip))', arena)
        self.assertIn('player.resume_play()', arena)

    def test_second_running_clip_assigned(self):
        player = (ROOT / 'godot/scripts/new_toast/player.gd').read_text()
        self.assertIn('node.animation = clips["RunFast" if key == "Running" else key]', player)
        self.assertIn('desired = "Running" if inputs.running()', player)
        self.assertIn('animation_player.play(clips[key])', player)
        self.assertIn('playback.start("Idle", true)', player)

if __name__ == '__main__':
    unittest.main()
