import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'frontend-qt'))

from nspb_qt import build_mods  # noqa: E402


class BuildModsDiscovery(unittest.TestCase):
    def test_discovers_mods_beside_and_inside_the_game_folder(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            game = root / 'Game'
            for rel in ('mods/Alpha/exefs/a.pchtxt', 'mods/Beta/b.ips', 'mods/loose.ips32'):
                f = root / rel
                f.parent.mkdir(parents=True, exist_ok=True)
                f.write_text('x', encoding='utf-8')
            for rel in ('mods/Gamma/exefs_patches/g.ips', 'mods/Empty/readme.txt'):
                f = game / rel
                f.parent.mkdir(parents=True, exist_ok=True)
                f.write_text('x', encoding='utf-8')
            game.mkdir(exist_ok=True)

            self.assertEqual(build_mods.discovered_names(game), ['loose', 'Alpha', 'Beta', 'Gamma'])
            self.assertEqual(
                build_mods.choices(['Alpha', 'all']),
                ['all', 'off', 'exefs', 'slot1', 'slot2', 'slot3', 'Alpha', 'all_mod'],
            )
            self.assertEqual(build_mods.discovered_names(''), [])


if __name__ == '__main__':
    unittest.main()
