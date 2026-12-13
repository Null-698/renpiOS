import unittest
from types import SimpleNamespace

from Scripts import playback_settings as playback


class BatterySaverTests(unittest.TestCase):
    def tearDown(self):
        playback.reset()

    def test_cap_and_restore_between_games(self):
        for previous, expected in [(None, 30), (0, 30), (120, 30), (24, 24)]:
            with self.subTest(previous=previous):
                config = SimpleNamespace(gl_framerate=previous)
                playback.begin({"battery": True})
                playback.configure(SimpleNamespace(config=config))
                self.assertEqual(config.gl_framerate, expected)
                playback.reset()
                self.assertEqual(config.gl_framerate, previous)

    def test_unsupported_engine(self):
        config = SimpleNamespace()
        playback.begin({"battery": True})
        playback.configure(SimpleNamespace(config=config))
        self.assertFalse(hasattr(config, "gl_framerate"))

    def test_off_keeps_game_preference(self):
        config = SimpleNamespace(gl_framerate=60)
        playback.begin({"battery": False})
        playback.configure(SimpleNamespace(config=config))
        self.assertEqual(config.gl_framerate, 60)
