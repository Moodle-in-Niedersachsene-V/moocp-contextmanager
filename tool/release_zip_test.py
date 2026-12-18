"""Prüft die ausgelieferten Archive über die Kommandozeile."""

import hashlib
import json
import os
from pathlib import Path
import stat
import subprocess
import sys
import tempfile
import unittest
import zipfile


class ReleaseZipTest(unittest.TestCase):
    def test_zip_installs_from_its_root_and_retains_executable_payload(self):
        with tempfile.TemporaryDirectory() as work:
            root = Path(work)
            plugin = root / 'plugin'
            plugin.mkdir()
            (plugin / 'plugin.json').write_text(json.dumps({
                'kurzname': 'context', 'version': '0.1.1',
                'programm': 'context.exe',
            }))
            (plugin / 'context.exe').write_bytes(b'compiled program')
            (plugin / 'context.exe').chmod(0o755)
            window = plugin / 'einstellungsfenster'
            window.mkdir()
            (window / 'kontext_einstellungen').write_bytes(b'compiled window')
            (window / 'kontext_einstellungen').chmod(0o755)
            (plugin / 'einstellungsfenster.zip').write_bytes(b'nested Mac bundle')
            skill = plugin / 'skills' / 'context'
            skill.mkdir(parents=True)
            (skill / 'SKILL.md').write_text('Context skill')
            subprocess.run([
                sys.executable, str(Path(__file__).with_name('release_zip.py')),
                str(plugin), 'linux_x64', str(root / 'dist'),
            ], check=True)
            archive = root / 'dist' / 'context_linux_x64_0.1.1.zip'
            with zipfile.ZipFile(archive) as zipped:
                self.assertEqual(set(zipped.namelist()), {
                    'plugin.json', 'context.exe',
                    'einstellungsfenster/kontext_einstellungen',
                    'einstellungsfenster.zip', 'skills/context/SKILL.md',
                })
                self.assertEqual(zipped.read('context.exe'), b'compiled program')
                executables = ['context.exe']
                if os.name != 'nt':
                    executables.append('einstellungsfenster/kontext_einstellungen')
                for name in executables:
                    self.assertTrue(stat.S_IMODE(zipped.getinfo(name).external_attr >> 16) & 0o111)
                self.assertEqual(zipped.read('einstellungsfenster.zip'), b'nested Mac bundle')
            self.assertEqual(archive.with_suffix('.zip.sha256').read_text(),
                             f'{hashlib.sha256(archive.read_bytes()).hexdigest()}  {archive.name}\n')


if __name__ == '__main__':
    unittest.main()
