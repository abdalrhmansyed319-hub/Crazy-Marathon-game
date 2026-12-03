"""Static checks; runtime behavior is covered by godot/world_meadow_smoke.gd."""
import pathlib, unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]

class MeadowFiles(unittest.TestCase):
    def test_scene_and_shared_platform_resolve(self):
        scene = (ROOT / 'godot/worlds/butter_kingdom/ButterMeadowsPrototype.tscn').read_text()
        self.assertIn('res://scripts/world/meadow.gd', scene)
        script = (ROOT / 'godot/scripts/world/meadow.gd').read_text()
        self.assertIn('res://NewToastPlayer.tscn', script)
        self.assertIn('res://scenes/world/Platform.tscn', script)
        self.assertTrue((ROOT / 'godot/scenes/world/Platform.tscn').is_file())
        for capability in ['func _respawn()', 'controls.consume("interact")', 'gate.queue_free()', 'func _crumb(', 'func _joystick_input(', 'func _add_touch_buttons(']:
            self.assertIn(capability, script)

    def test_meadow_is_main_and_test_arena_is_preserved(self):
        project = (ROOT / 'godot/project.godot').read_text()
        self.assertIn('run/main_scene="res://worlds/butter_kingdom/reference_world/ButterKingdomEnvironment.tscn"', project)
        self.assertTrue((ROOT / "godot/NewToastArena.tscn").is_file())

if __name__ == '__main__':
    unittest.main()
