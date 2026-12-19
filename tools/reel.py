"""Encode two portfolio cuts from the 1920 x 1080 Windows Movie Maker AVI."""
import argparse
import hashlib
import os
from pathlib import Path
import subprocess


def render(ffmpeg, source, output, *, soundtrack):
    seek, length = ('0.1', '35.5') if soundtrack else ('23.41', '7.4')
    size = '1600:900' if soundtrack else '1024:576'
    transform = f'scale={size}:flags=lanczos:in_range=pc:out_range=tv:out_color_matrix=bt709,format=yuv420p'
    params = [
        '-ss', seek, '-i', source, '-t', length, '-map_metadata', '-1', '-map', '0:v:0',
        '-vf', transform, '-color_primaries', 'bt709', '-colorspace', 'bt709', '-color_trc', 'bt709',
        '-c:v', 'libx264', '-threads', '5', '-preset', 'fast', '-crf', '20' if soundtrack else '22',
        '-maxrate', '3300k' if soundtrack else '1900k', '-bufsize', '4700k', '-g', '60'
    ]
    if soundtrack:
        params += [
            '-map', '0:a:0', '-c:a', 'aac', '-b:a', '144k', '-af',
            'volume=7dB,afade=t=out:st=34.81:d=0.64'
        ]
    else:
        params += ['-an']
    options = [ffmpeg, '-nostdin', '-n', '-v', 'error']
    flags = subprocess.CREATE_NO_WINDOW if os.name == 'nt' else 0
    subprocess.run(options + params + ['-movflags', '+faststart', output], check=True, creationflags=flags)
    subprocess.run(options + ['-xerror', '-i', output, '-f', 'null', '-'], check=True, creationflags=flags)
    data = output.read_bytes()
    if not (400_000 < len(data) < 18_000_000 and data[4:8] == b'ftyp' and 0 < data.find(b'moov') < data.find(b'mdat')):
        raise RuntimeError(f'Check the cut and streaming layout for {output.name}')
    if (b'mp4a' in data[:data.find(b'mdat')]) != soundtrack:
        raise RuntimeError(f'Unexpected audio track in {output.name}')
    print(output.name, len(data), hashlib.sha256(data).hexdigest())


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('avi', type=Path)
    cli.add_argument('folder', type=Path)
    cli.add_argument('--ffmpeg', default='ffmpeg')
    args = cli.parse_args()
    if not args.avi.is_file():
        cli.error('Provide the Movie Maker AVI.')
    clip, loop = (args.folder / name for name in ['priehrada.mp4', 'priehrada-loop.mp4'])
    if clip.exists() or loop.exists():
        cli.error('Use a new folder for the two cuts.')
    args.folder.mkdir(parents=True, exist_ok=True)
    render(args.ffmpeg, args.avi, clip, soundtrack=True)
    render(args.ffmpeg, args.avi, loop, soundtrack=False)
