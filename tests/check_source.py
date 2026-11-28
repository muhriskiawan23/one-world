"""Static package integrity, not a substitute for executing Godot."""
from pathlib import Path
import re, unittest
ROOT = Path(__file__).resolve().parents[1]
class SourceChecks(unittest.TestCase):
    def test_project_entry(self):
        p=(ROOT/'project.godot').read_text()
        match=re.search(r'run/main_scene="res://([^\"]+)"',p)
        self.assertIsNotNone(match)
        self.assertTrue((ROOT/match[1]).is_file())
    def test_resource_links(self):
        for f in [*ROOT.rglob('*.gd'),*ROOT.rglob('*.tscn')]:
            for p in re.findall(r'res://([^"\s]+)',f.read_text()):
                self.assertTrue((ROOT/p).is_file(),f'{f}: {p}')
    def test_clock_design(self):
        s=(ROOT/'scripts/world_clock.gd').read_text()
        rate=int(re.search(r'RATE: int = (\d+)',s)[1]); day=int(re.search(r'SECONDS_PER_GAME_DAY: int = (\d+)',s)[1])
        self.assertEqual(3600*rate,day)
        self.assertEqual(7*86400*rate//day,168)
    def test_lab_namespace(self):
        s=(ROOT/'scripts/genesis.gd').read_text()
        self.assertIn('user://genesis_lab_v1.json',s)
        self.assertIn('DEVELOPMENT LAB',s)
        self.assertIn('no Google login or live world yet',s)
    def test_notice(self):
        s=(ROOT/'scripts/genesis.gd').read_text()
        for phrase in ('Your future is yours to decide','continue while you are offline','death is permanent','do not need to play every day'):
            self.assertIn(phrase,s)
    def test_no_external_services(self):
        for f in ROOT.rglob('*.gd'):
            self.assertNotRegex(f.read_text(),r'https?://|HTTPRequest|OS\.execute')
if __name__=='__main__': unittest.main(verbosity=2)
