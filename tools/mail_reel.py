"""Movie Maker to the full postcard cut, a web copy and a silent preview.

No other footage or audio input. Only the twelve mixer drain frames and
one terminal presentation frame lie beyond the 1,140 playable frames.
Use a fresh destination. The two-pass log stays in the work folder.
"""
import argparse
from hashlib import sha256
import os
from pathlib import Path
import subprocess


def run(command):
    flags = subprocess.CREATE_NO_WINDOW if os.name == 'nt' else 0
    subprocess.run(command, creationflags=flags, check=True)


def render(ffmpeg, avi, work, name, size, kbps=0, audio=0):
    dst = work / (name + '.mp4')
    flags = [ffmpeg, '-hide_banner', '-nostdin', '-n', '-v', 'error']
    filters = [
        f'scale={size}:flags=lanczos:in_range=pc:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709',
        'format=yuv420p'
    ]
    if not audio:
        filters.insert(0, 'fps=24')
    command = flags + [
        '-ss', '0' if audio else '28.7', '-threads', '3', '-i', str(avi),
        '-t', '38' if audio else '5', '-map_metadata', '-1', '-map', '0:v:0',
        '-vf', ','.join(filters), '-color_primaries', 'bt709', '-color_trc', 'bt709',
        '-colorspace', 'bt709', '-pix_fmt', 'yuv420p', '-c:v', 'libx264', '-threads', '4',
        '-preset', 'medium', '-g', '60' if audio else '48', '-profile:v', 'high'
    ]
    if kbps:
        command += ['-b:v', f'{kbps}k', '-passlogfile', str(work / ('pass-' + name))]
        run(command + ['-pass', '1', '-an', '-f', 'null', '-'])
        command += ['-pass', '2']
    else:
        command += ['-crf', '19', '-maxrate', '9400k', '-bufsize', '15400k']
    if audio:
        command += [
            '-map', '0:a:0', '-c:a', 'aac', '-b:a', f'{audio}k',
            '-af', 'volume=6.8dB,afade=t=in:st=0:d=0.07,afade=t=out:st=37.42:d=0.58'
        ]
    else:
        command += ['-an']
    run(command + ['-movflags', '+faststart', str(dst)])
    run(flags + ['-xerror', '-threads', '3', '-i', str(dst), '-f', 'null', '-'])
    data = dst.read_bytes()
    if data[4:8] != b'ftyp' or not 0 < data.find(b'moov') < data.find(b'mdat'):
        raise RuntimeError(f'Check progressive layout {name}')
    header = data[:data.find(b'mdat')]
    if (b'mp4a' in header) != bool(audio) or b'avc1' not in header:
        raise RuntimeError(f'Check stream presence {name}')
    print(dst.name, len(data), sha256(data).hexdigest())


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('avi', type=Path)
    cli.add_argument('work', type=Path)
    cli.add_argument('--ffmpeg', default='ffmpeg')
    args = cli.parse_args()
    if not args.avi.is_file() or args.work.exists():
        cli.error('Supply a Movie Maker AVI and a new folder for the cut and logs.')
    args.work.mkdir(parents=True)
    render(args.ffmpeg, args.avi, args.work, 'priehrada-mail-small', '960:540', 837, 80)
    render(args.ffmpeg, args.avi, args.work, 'priehrada-mail-loop', '768:432', 632)
    render(args.ffmpeg, args.avi, args.work, 'priehrada-mail', '1920:1080', audio=160)
