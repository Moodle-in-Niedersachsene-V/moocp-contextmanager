"""Packt einen fertig gebauten Plugin-Ordner als .moocp (innen ein Zip) samt Prüfsumme."""

import argparse
import hashlib
import json
import os
import shutil
import stat
from pathlib import Path
import zipfile


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('plugin', type=Path)
    parser.add_argument('system', choices=['linux_x64', 'windows_x64', 'macos_arm64'])
    parser.add_argument('ziel', type=Path)
    args = parser.parse_args()
    manifest = json.loads((args.plugin / 'plugin.json').read_text(encoding='utf-8'))
    args.ziel.mkdir(parents=True, exist_ok=True)
    archive = args.ziel / f"{manifest['shortName']}_{args.system}_{manifest['version']}.moocp"
    # ZipInfo.from_file speichert die Unix-Rechte der gebauten Programme mit.
    # Verknüpfungen im macOS-Bündel bleiben Links, statt ihr Ziel zu kopieren.
    with zipfile.ZipFile(archive, 'w', compression=zipfile.ZIP_DEFLATED) as zipped:
        for path in sorted(args.plugin.rglob('*')):
            if path.is_symlink():
                info = zipfile.ZipInfo(path.relative_to(args.plugin).as_posix())
                info.create_system = 3
                info.external_attr = (stat.S_IFLNK | 0o777) << 16
                zipped.writestr(info, os.fsencode(os.readlink(path)))
            elif path.is_file():
                info = zipfile.ZipInfo.from_file(path, path.relative_to(args.plugin).as_posix())
                # Windows kennt kein Unix-Ausführungsbit. Die exe-Endung wird
                # deshalb auch in den portablen ZIP-Rechten abgebildet.
                if os.name == 'nt':
                    info.create_system = 3
                    mode = 0o100755 if path.suffix.lower() == '.exe' else 0o100644
                    info.external_attr = mode << 16
                info.compress_type = zipfile.ZIP_DEFLATED
                with path.open('rb') as source, zipped.open(info, 'w') as target:
                    shutil.copyfileobj(source, target)
    digest = hashlib.sha256()
    with archive.open('rb') as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b''):
            digest.update(chunk)
    with archive.with_name(f'{archive.name}.sha256').open('w', encoding='utf-8', newline='\n') as checksum:
        checksum.write(f'{digest.hexdigest()}  {archive.name}\n')
    print(archive)


if __name__ == '__main__':
    main()
