"""Make a separate high-resolution source copy for Godot Movie Maker.

This does not need a local editor cache or a player save. Import the copy
with the same Godot build as the release, then record tests/film.gd.
"""
import argparse
from pathlib import Path
import hashlib
import shutil

ROOT = Path(__file__).resolve().parents[1]


def digest(path):
    with path.open('rb') as src:
        return hashlib.file_digest(src,'sha256').digest()


def prepare(name):
    if not name.replace('-', '').isalnum():
        raise ValueError('Use a simple capture label.')
    source = ROOT / 'Game'
    output = ROOT / 'dist' / name / 'Game'
    if output.exists():
        raise FileExistsError('Use a fresh destination.')
    for item in source.rglob('*'):
        rel = item.relative_to(source)
        if not item.is_file() or any(piece.startswith('.') for piece in rel.parts):
            continue
        if rel.name in ('override.cfg','export_credentials.cfg') or item.suffix in ('.uid','.import'):
            continue
        if item.is_symlink() or not item.resolve().is_relative_to(source):
            raise ValueError(rel)
        dest = output / rel
        if not dest.resolve().is_relative_to(ROOT / 'dist'):
            raise ValueError(dest)
        dest.parent.mkdir(parents=True,exist_ok=True)
        if rel.name == 'project.godot':
            settings = item.read_text('utf-8')
            for key, old, target in [('width',1320,1920),('height',792,1080)]:
                flag = 'window/size/viewport_' + key + '='
                if settings.count(flag+str(old)) != 1:
                    raise ValueError('Check project resolution.')
                settings = settings.replace(flag+str(old),flag+str(target))
            dest.write_text(settings,encoding='utf-8',newline='\n')
            if dest.read_text('utf-8') != settings:
                raise IOError(rel)
        else:
            shutil.copyfile(item,dest)
            if digest(item) != digest(dest):
                raise IOError(rel)
    print('1920 x 1080 source checked', name)


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('name',nargs='?',default='capture-1920')
    prepare(cli.parse_args().name)
