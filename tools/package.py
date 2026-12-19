"""Package Godot 4.7.2 releases for an ordinary static host and Windows x64."""
import argparse
import gzip
import hashlib
import io
import json
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[1]
DIST = ROOT / 'dist'
GAME = ROOT / 'Game'
WEB = DIST / 'www'


def verified(path, content):
    path = path.resolve()
    if not path.is_relative_to(DIST) or path.is_symlink():
        raise ValueError(f'Outside dist: {path.name}')
    path.parent.mkdir(parents=True, exist_ok=True)
    if not path.exists() or path.read_bytes() != content:
        path.write_bytes(content)
    if path.read_bytes() != content:
        raise IOError(path)
    print(path.name, len(content), hashlib.sha256(content).hexdigest()[:16])


def notices(engine):
    raw = Path(engine).read_text('utf-8')
    if 'Godot' not in raw or 'MIT' not in raw or len(raw) < 20000:
        raise ValueError('Run tests/notices.gd with the export engine first.')
    text = 'PRIEHRADA  /  SPILLWAY\nGodot Engine 4.7.2\nhttps://godotengine.org/license/\n\n'
    for family in ['saira-condensed','ibm-plex-mono']:
        licence = (GAME / 'notices' / (family+'-OFL.txt')).read_text('utf-8')
        if 'SIL OPEN FONT LICENSE' not in licence:
            raise ValueError(family)
        text += family + '\nhttps://fontsource.org/fonts/' + family + '\n' + licence + '\n\n'
    return (text + raw).encode('utf-8')


def web(credits):
    native = ROOT / 'dist-web'
    shell = ROOT / 'web'
    loader = (native / 'priehrada.js').read_text('utf-8')
    target = 'return fetch(file).then(function (response) {'
    if loader.count(target) != 1:
        raise ValueError('Review the single-thread engine preloader first.')
    # Only the two game files are adapted. No global fetch override.
    verified(WEB/'priehrada.js',loader.replace(target,target.replace('fetch(file)','window.brezova.resource(file)')).encode())
    sizes = {}
    files = [
        ('priehrada.wasm','engine.bin',b'\x00asm'),
        ('priehrada.pck','brezova.bin',b'GDPC')
    ]
    for original, packed, magic in files:
        body = (native / original).read_bytes()
        if not body.startswith(magic):
            raise ValueError(original)
        sizes[original] = len(body)
        compressed = gzip.compress(body, compresslevel=8, mtime=0)
        if len(compressed) > 18_000_000 or gzip.decompress(compressed) != body:
            raise ValueError(packed)
        verified(WEB / packed, compressed)
    script = (shell/'player.js').read_text('utf-8')
    if script.count('__SIZES__') != 1:
        raise ValueError('Check the file size placeholder.')
    verified(WEB/'player.js', script.replace('__SIZES__', json.dumps(sizes)).encode('utf-8'))
    for file in ['index.html', 'quay.css', 'yard.webp']:
        verified(WEB/file, (shell/file).read_bytes())
    for file in ['priehrada.audio.position.worklet.js','priehrada.audio.worklet.js']:
        verified(WEB/file,(native/file).read_bytes())
    for language in ['latin','latin-ext']:
        face = f'saira-condensed-{language}-900-normal.woff2'
        verified(WEB/face,(GAME/'type'/face).read_bytes())
    verified(WEB/'icon.svg',(GAME/'icon.svg').read_bytes())
    verified(WEB/'THIRD-PARTY.txt',credits)


def windows(credits):
    native = ROOT / 'dist-win'
    payload = {name:(native/name).read_bytes() for name in ['Priehrada.exe','Priehrada.pck']}
    if not payload['Priehrada.exe'].startswith(b'MZ') or not payload['Priehrada.pck'].startswith(b'GDPC'):
        raise ValueError('Expected the x64 executable and its resource pack.')
    payload['THIRD-PARTY.txt'] = credits
    payload['START.txt'] = (ROOT / 'docs' / 'START.txt').read_bytes()
    version = json.loads((ROOT / 'package.json').read_text('utf-8'))['version']
    if f'config/version="{version}"' not in (GAME / 'project.godot').read_text('utf-8') or version.encode() not in payload['START.txt']:
        raise ValueError('Release numbers do not agree.')
    buffer = io.BytesIO()
    with ZipFile(buffer, 'w', compression=ZIP_DEFLATED, compresslevel=8) as archive:
        for name, data in payload.items():
            archive.writestr('Priehrada/' + name, data)
    filename = DIST / f'Priehrada-Windows-{version}.zip'
    verified(filename,buffer.getvalue())
    with ZipFile(filename) as archive:
        if archive.testzip() or any(archive.read('Priehrada/'+name) != body for name,body in payload.items()):
            raise IOError('Corrupt archive.')
    checksum = hashlib.sha256(buffer.getvalue()).hexdigest()
    verified(filename.with_suffix('.zip.sha256'), (checksum+'  '+filename.name+'\n').encode())
    print('SHA256',checksum)


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('platform',choices=['web','windows','both'])
    cli.add_argument('--notices',default=DIST/'Godot.txt',type=Path)
    args = cli.parse_args()
    terms = notices(args.notices)
    if args.platform in ['web','both']:
        web(terms)
    if args.platform in ['windows','both']:
        windows(terms)
