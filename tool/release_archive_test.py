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


class ReleaseArchiveTest(unittest.TestCase):
    def test_archive_installs_from_its_root_and_retains_executable_payload(self):
        with tempfile.TemporaryDirectory() as work:
            root = Path(work)
            plugin = root / 'plugin'
            plugin.mkdir()
            (plugin / 'plugin.json').write_text(json.dumps({
                'shortName': 'context', 'version': '0.1.1',
                'program': 'context.exe',
            }))
            (plugin / 'context.exe').write_bytes(b'compiled program')
            (plugin / 'context.exe').chmod(0o755)
            window = plugin / 'einstellungsfenster'
            window.mkdir()
            (window / 'kontext_einstellungen').write_bytes(b'compiled window')
            (window / 'kontext_einstellungen').chmod(0o755)
            skill = plugin / 'skills' / 'context'
            skill.mkdir(parents=True)
            (skill / 'SKILL.md').write_text('Context skill')
            subprocess.run([
                sys.executable, str(Path(__file__).with_name('release_archive.py')),
                str(plugin), 'linux_x64', str(root / 'dist'),
            ], check=True)
            archive = root / 'dist' / 'context_linux_x64_0.1.1.moocp'
            with zipfile.ZipFile(archive) as zipped:
                self.assertEqual(set(zipped.namelist()), {
                    'plugin.json', 'context.exe',
                    'einstellungsfenster/kontext_einstellungen',
                    'skills/context/SKILL.md',
                })
                self.assertEqual(zipped.read('context.exe'), b'compiled program')
                executables = ['context.exe']
                if os.name != 'nt':
                    executables.append('einstellungsfenster/kontext_einstellungen')
                for name in executables:
                    self.assertTrue(stat.S_IMODE(zipped.getinfo(name).external_attr >> 16) & 0o111)
            self.assertEqual(archive.with_name(archive.name + '.sha256').read_text(),
                             f'{hashlib.sha256(archive.read_bytes()).hexdigest()}  {archive.name}\n')

    @unittest.skipIf(os.name == 'nt', 'Framework links are built on macOS')
    def test_macos_bundle_retains_relative_framework_links_after_unzip(self):
        with tempfile.TemporaryDirectory() as work:
            root = Path(work)
            plugin = root / 'plugin'
            framework = plugin / 'einstellungsfenster/kontext_einstellungen.app/Contents/Frameworks/App.framework'
            version = framework / 'Versions/A'
            version.mkdir(parents=True)
            (plugin / 'plugin.json').write_text('{"shortName":"context","version":"0.1.1"}')
            (version / 'App').write_bytes(b'framework binary')
            (version / 'App').chmod(0o755)
            (framework / 'Versions/Current').symlink_to('A', target_is_directory=True)
            (framework / 'App').symlink_to('Versions/Current/App')
            subprocess.run([
                sys.executable, str(Path(__file__).with_name('release_archive.py')),
                str(plugin), 'macos_arm64', str(root / 'dist'),
            ], check=True)
            archive = root / 'dist/context_macos_arm64_0.1.1.moocp'
            prefix = 'einstellungsfenster/kontext_einstellungen.app/Contents/Frameworks/App.framework/'
            with zipfile.ZipFile(archive) as zipped:
                self.assertEqual(set(zipped.namelist()), {
                    'plugin.json', prefix + 'Versions/A/App',
                    prefix + 'Versions/Current', prefix + 'App',
                })
                for name, target in [('Versions/Current', b'A'), ('App', b'Versions/Current/App')]:
                    self.assertTrue(stat.S_ISLNK(zipped.getinfo(prefix + name).external_attr >> 16))
                    self.assertEqual(zipped.read(prefix + name), target)
            extracted = root / 'installed'
            subprocess.run(['unzip', '-q', str(archive), '-d', str(extracted)], check=True)
            installed = extracted / prefix
            self.assertEqual(os.readlink(installed / 'Versions/Current'), 'A')
            self.assertEqual(os.readlink(installed / 'App'), 'Versions/Current/App')
            self.assertEqual((installed / 'App').read_bytes(), b'framework binary')
            self.assertTrue((installed / 'App').stat().st_mode & 0o111)


if __name__ == '__main__':
    unittest.main()
