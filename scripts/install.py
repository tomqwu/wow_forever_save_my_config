"""Install packaged source bytes; refuse unexpected local edits or extra files.

With --scan the installed Registry.lua is then regenerated from the TOC declarations of the
addons in that client folder, so the local registry survives each update.
"""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
from package import ADDON, ROOT
import registry
from sync_accounts import MARKER as GENERATED


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def install(target, manifest, scan=False):
    files = {p.relative_to(ADDON).as_posix(): p for p in ADDON.rglob('*') if p.is_file()}
    previous = json.loads(manifest.read_text()) if manifest.exists() else {}
    # Shared.lua written by sync_accounts.py holds the other accounts' profiles: leave it in place.
    shared = target / 'Shared.lua'
    keep = set()
    if shared.is_file():
        with shared.open('rb') as handle:
            if handle.read(len(GENERATED)) == GENERATED.encode():
                keep.add('Shared.lua')
    if target.exists():
        for path in target.rglob('*'):
            if not path.is_file():
                continue
            relative = path.relative_to(target).as_posix()
            if relative in keep:
                continue
            if relative not in files or (digest(path) != digest(files[relative]) and digest(path) != previous.get(relative)):
                raise SystemExit(f'Preserving unexpected local file/edit: {path}')
    for relative, source in files.items():
        if relative in keep:
            continue
        destination = target / relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, destination)
        assert destination.read_bytes() == source.read_bytes()
    digests = {name: digest(source) for name, source in sorted(files.items()) if name not in keep}
    scanned = None
    if scan:
        # TOC declarations only. Scan before writing so a refused folder leaves the bundled registry.
        entries = registry.scan(target.parent)
        if entries:
            local = target / 'Registry.lua'
            local.write_text(registry.render(entries), encoding='utf-8')
            digests['Registry.lua'] = digest(local)
            scanned = (len(entries), sum(map(len, entries.values())))
    manifest.parent.mkdir(parents=True, exist_ok=True)
    manifest.write_text(json.dumps(digests, indent=2)+'\n')
    print(f'Installed and byte-verified {len(files)} files at {target}')
    if scanned:
        print(f'Local registry: {scanned[0]} addons / {scanned[1]} saved variables.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('addons', type=Path)
    parser.add_argument('--scan', action='store_true', help='Regenerate the installed registry from this folder')
    args = parser.parse_args()
    install(args.addons / 'ForeverSaveMyConfig', ROOT / '.local/install-manifest.json', args.scan)
