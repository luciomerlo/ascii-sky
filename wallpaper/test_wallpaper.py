"""python3 -B wallpaper/test_wallpaper.py"""

import json
import unittest
from datetime import datetime, timedelta, timezone
from importlib.machinery import SourceFileLoader
from importlib.util import module_from_spec, spec_from_loader
from pathlib import Path

HERE = Path(__file__).resolve().parent
loader = SourceFileLoader("wallpaper", str(HERE / "ascii-sky-wallpaper"))
wallpaper = module_from_spec(spec_from_loader("wallpaper", loader))
loader.exec_module(wallpaper)

TOML = '[font]\nbase-size = 13\n\n[bar]\nbackground-alpha = 0.9\ntext = "#fff" # mine\n\n[menu]\ntext = "#abc"\n'


class ShellToml(unittest.TestCase):
    def test_sets_only_the_named_keys(self):
        new = wallpaper.with_section(TOML, "bar", {"text": '"#000"', "active": '"#111"'})
        self.assertIn('text = "#000"', new)
        self.assertIn("background-alpha = 0.9", new)
        self.assertIn('[menu]\ntext = "#abc"', new)
        self.assertNotIn("#fff", new)

    def test_restores_what_was_there(self):
        for before in (TOML, ""):
            values = {"bar": {"text": '"#000"', "active": '"#111"'}, "popups": {"text": '"#222"'}}
            kept = {name: wallpaper.section_values(before, name, keys) for name, keys in values.items()}
            text = before
            for name, keys in values.items():
                text = wallpaper.with_section(text, name, keys)
            self.assertNotEqual(text, before)
            for name, keys in kept.items():
                text = wallpaper.with_section(text, name, keys)
            self.assertEqual(sorted(text.split("\n")), sorted(before.split("\n")))


def contrast(one, other):
    def light(colour):
        parts = [int(colour[i:i + 2], 16) / 255 for i in (1, 3, 5)]
        parts = [p / 12.92 if p <= 0.04045 else ((p + 0.055) / 1.055) ** 2.4 for p in parts]
        return 0.2126 * parts[0] + 0.7152 * parts[1] + 0.0722 * parts[2]
    low, high = sorted((light(one), light(other)))
    return (high + 0.05) / (low + 0.05)


class Colours(unittest.TestCase):
    def test_everything_written_is_readable(self):
        for theme, sky in wallpaper.SKIES.items():
            for key in ("text", "accent", "urgent", "warning"):
                self.assertGreaterEqual(contrast(sky[key], sky["background"]), 4.5, f"{theme} {key}")
            for key in ("text", "urgent"):
                self.assertGreaterEqual(contrast(sky[key], sky["bar"]), 4.5, f"{theme} bar {key}")


class Auto(unittest.TestCase):
    def at(self, hour, minute=0):
        when = datetime(2026, 12, 25, hour, minute, tzinfo=timezone(timedelta(hours=-3)))
        return wallpaper.sky_at(when, (-34.6, -58.45))  # Buenos Aires

    def test_follows_the_sun(self):
        self.assertEqual([self.at(4), self.at(6), self.at(12), self.at(18), self.at(20), self.at(21)],
                         ["dark", "light", "light", "light", "sunset", "dark"])


class Languages(unittest.TestCase):
    def test_every_catalog_is_complete(self):
        catalogs = list((HERE.parent / "i18n").glob("*.json"))
        self.assertGreaterEqual(len(catalogs), 50)
        for path in catalogs:
            strings = json.loads(path.read_text())
            for key in ("day", "sunset", "night", "auto", "uninstall", "uninstallConfirm", "yes", "no"):
                self.assertTrue(strings.get(key, "").strip(), f"{path.name}: {key}")


if __name__ == "__main__":
    unittest.main()
