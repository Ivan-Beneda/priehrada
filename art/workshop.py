"""Synthesize the original score, water bed and mechanical transients.

python art/workshop.py NEW_OR_EMPTY_SOUND_DIRECTORY --ffmpeg ffmpeg
Python standard library plus FFmpeg with libvorbis. No sampled instruments.
"""
import argparse
import array
import math
import os
import pathlib
import random
import subprocess
import sys
import wave
from math import exp, sin, tau

RATE = 24000
Note = lambda m: 440 * 2 ** ((m - 69) / 12)
randomizer = random.Random(9711)
noise = lambda: randomizer.uniform(-1, 1)


class Mix:
    def __init__(self, duration):
        self.n = round(duration * RATE)
        self.samples = array.array('f', [0]) * self.n

    def sine(self, start, duration, freq, gain, end=None, decay=4, rise=.002, fm=0, harmonic=1.99):
        begin = round(start * RATE)
        length = max(1, round(duration * RATE))
        end = end if end is not None else freq
        for k in range(length):
            t = k / RATE
            u = k / length
            phase = tau * (freq + (end - freq) * .5 * u) * t
            mod = fm * exp(-5.4 * u) * sin(phase * harmonic)
            amplitude = min(1, t / rise, (1 - u) * 28) * exp(-decay * u)
            self.samples[(begin + k) % self.n] += gain * amplitude * sin(phase + mod)

    def air(self, start, duration, gain, lo=.023, hi=.69, decay=4, rise=.003):
        begin = round(start * RATE)
        length = max(1, round(duration * RATE))
        low = high = 0
        for k in range(length):
            v = noise()
            low += lo * (v - low)
            high += hi * (v - high)
            u = k / length
            envelope = min(1, (k / RATE) / rise, (1 - u) * 24)
            self.samples[(begin + k) % self.n] += (high - low) * gain * exp(-decay * u) * envelope

    def note(self, start, duration, midi, level, ring=False):
        f = Note(midi)
        self.sine(start, duration, f, level, rise=.006, decay=3.3, fm=.47 if ring else .06)
        if ring:
            for n, portion in [(2.007, .38), (3.987, .139), (6.981, .054)]:
                self.sine(start, duration * .79, f * n, level * portion, rise=.004)
            self.sine(start + .278, duration * .91, f * .999, level * .19, rise=.018)
            self.sine(start + .556, duration * .78, f * 2.007, level * .061, rise=.027)
        else:
            self.sine(start, duration * .86, f * 1.99, level * .184, rise=.013)

    def wav(self, path, peak=.74):
        assert not path.exists(), path
        scale = peak * 32752 / max(abs(v) for v in self.samples)
        pcm = array.array('h', (round(n * scale) for n in self.samples))
        if sys.byteorder != 'little':
            pcm.byteswap()
        with wave.open(str(path), 'wb') as audio:
            audio.setparams((1, 2, RATE, self.n, 'NONE', ''))
            audio.writeframes(pcm.tobytes())
        with wave.open(str(path), 'rb') as audio:
            assert audio.readframes(self.n) == pcm.tobytes()
        print('PRIEHRADA audio', path.name, self.n, path.stat().st_size, flush=True)


def score():
    # D Dorian, 108 BPM. The suspended fourth resolves in the next loop.
    beat = 60 / 108
    song = Mix(64 * beat)
    bars = [
        (38, 53, 57, 60), (38, 53, 57, 64), (43, 53, 59, 62), (43, 53, 57, 62),
        (41, 52, 57, 60), (36, 52, 55, 62), (40, 50, 55, 59), (33, 50, 55, 60),
    ]
    melody = [
        [(0, 69), (.75, 72), (1.5, 76), (3.25, 74)],
        [(0, 69), (1.5, 67)], [(0, 71), (.5, 74), (2, 69), (3.5, 67)],
        [(1.25, 62)], [(0, 69), (1.5, 72), (2.5, 76), (3.25, 77)],
        [(.25, 76), (1, 72), (2.5, 67)], [(0, 71), (2.25, 67), (3, 64)],
        [(.75, 62), (1.5, 64), (3, 60)]
    ]
    for bar in range(16):
        root, *chord = bars[bar % 8]
        start = bar * beat * 4
        for j in range(4):
            t = start + j * beat
            if j in (0, 2):
                song.sine(t, .088, 125, .32, 41, decay=1.7)
                song.sine(t + .042, .21, 54, .24, 44)
                song.air(t, .048, .11)
            else:
                song.air(t, .19, .23, .046, .42)
                song.sine(t, .14, 183, .091, 131)
                song.air(t+.013, .071, .095, .32, .94)
            song.air(t+.5*beat, .084, .118, .479, .987)
            if bar >= 8:
                song.air(t+.77*beat, .047, .084, .448, .91)
            pitch = root + (12 if j == 3 else 0)
            song.note(t, beat*.92, pitch, .237)
            if j in (0, 3) or bar > 7:
                song.note(t + beat*.744, beat*.24, pitch + (7 if j == 3 else 0), .088)
            for i, tone in enumerate(chord):
                song.sine(t + .5 * beat + i*.019, beat*.432, Note(tone), .049, decay=1.81, rise=.023)
                if j == 0:
                    song.sine(t, beat*3.93, Note(tone)*.999, .057, rise=.36, decay=1.27)
        for t, pitch in melody[bar % 8]:
            song.note(start + t*beat, beat * 2.37, pitch, .154, True)
            if bar >= 8:
                song.note(start + (t + .25)*beat, beat*.83, pitch-12, .094, True)
        if bar in (3, 7, 11):
            for i in range(4):
                song.air(start+(3+i*.25)*beat, .073, .059+i*.019, .064, .43)
    return song


def water():
    bed = Mix(16)
    a = b = c = 0
    for i in range(bed.n):
        t = i / RATE
        v = noise()
        a += .014 * (v - a)
        b += .083 * (v - b)
        c += .47 * (v - c)
        swell = .7 + .13 * sin(t*math.pi) + .09 * sin(t*math.pi * .625)
        bed.samples[i] = (a * .89 + b * .27 + c * .039) * swell + .018 * sin(tau * 66 * t)
    for i in range(45):
        t = randomizer.random() * 16
        f = randomizer.uniform(235, 862)
        bed.sine(t, .17, f, .021, f * 1.56)
        bed.air(t+.03, .41, .18, .08, .227, rise=.029)
    return bed


def noises():
    for name, strength, tone in [('step', .21, 102), ('metal', .25, 216), ('land', .43, 77)]:
        m = Mix(.324)
        m.air(0, .116, strength, .009, .136)
        m.air(.052, .207, .173, .037, .28, rise=.016)
        m.sine(.004, .154, tone, .139, tone*.47)
        if name == 'metal':
            m.sine(.027, .27, 619, .036, fm=.47)
        yield name, m
    m = Mix(.393)
    m.air(0, .021, .52, .03, .82)
    m.sine(0, .076, 421, .39, 67, decay=2.14, fm=.78)
    m.sine(.002, .142, 118, .45, 59, decay=2.71)
    m.sine(.02, .317, 936, .136, 154, decay=5.1)
    m.air(.013, .351, .47, .001, .26)
    m.sine(.09, .129, 188, .145, 319, fm=1.17)
    yield 'pulse', m
    for name, delay, peak in [('blast', .39, 631), ('damage', .42, 212), ('wave', .95, 119), ('crash', .771, 152)]:
        m = Mix(delay)
        m.air(0, delay, .91, .001, .168)
        m.sine(0, delay * .73, peak, .42, 43, fm=2.81)
        m.sine(.011, delay * .68, 96, .44, 37, decay=3.22)
        if name == 'wave':
            m.air(.08, .745, .64, .011, .59, rise=.093)
        if name == 'crash':
            for j in range(11):
                m.sine(.08 + j * .037, .163, randomizer.uniform(306, 1952), .179, fm=2.6)
                m.air(.09 + j * .037, .077, .38)
        yield name, m
    for name, length, pitch in [('dash',.39,184),('vent',1.22,538),('hop',.22,92),
                                ('pump',1.24,102),('wheel',.72,296),('shield',.43,420)]:
        m = Mix(length)
        m.air(.017, length * .91, .52, .013, .41 if name == 'vent' else .17, 1.62, rise=.038)
        m.sine(.014, length * .91, pitch*(2 if name=='vent' else .61), .19, pitch, rise=.024)
        if name in ('wheel','pump'):
            for j in range(7):
                m.sine(length * .121 * j, .094, 209, .18, 102, fm=1.77)
                m.air(length * .121 * j, .097, .29, .039, .4)
        yield name, m
    for name, pitch in [('strike',801), ('clang',319), ('break',396), ('parry',1027), ('tap',587)]:
        m = Mix(.31)
        m.sine(0, .158, pitch, .32, pitch*.73, fm=2.29)
        m.air(0, .124, .37)
        m.sine(.014, .241, pitch*1.52, .17, fm=.49)
        if name == 'parry':
            m.sine(.04, .23, 781, .29, 1827)
        yield name, m
    for name, notes, period in [
        ('join',[50,57],.117),('buoy',[74,76,81],.127),('horn',[38,45],.39),
        ('clear',[55,62,69],.143),('finish',[50,57,62,65,69,76,74],.175),
        ('fail',[50,49,43,38],.237),('crest',[52,59,64,59],.194),
        ('warning',[66,66],.149),('empty',[48,41],.141)
    ]:
        length = .92 if name in ('finish','fail','horn','buoy') else .31
        if name == 'horn':
            length = 1.97
        m = Mix((len(notes)-1) * period + length + .031)
        for j, pitch in enumerate(notes):
            if name == 'horn':
                for i in range(4):
                    m.sine(j*period, length, Note(pitch)*(i+1), .474/(i+1), decay=1.39, rise=.19, fm=.63)
            else:
                m.note(j*period, length, pitch, .53, True)
        yield name, m


def encode(track, path, encoder):
    source = path.with_suffix('.wav')
    track.wav(source)
    assert not path.exists()
    params = [encoder, '-n', '-v', 'error', '-i', str(source), '-map_metadata', '-1',
              '-c:a', 'libvorbis', '-q:a', '5', str(path)]
    if os.name == 'nt':
        subprocess.run(params, check=True, creationflags=subprocess.CREATE_NO_WINDOW)
    else:
        subprocess.run(params, check=True)
    data = path.read_bytes()
    assert data.startswith(b'OggS') and len(data) > 4000
    print('PRIEHRADA stream', path.name, round(track.n/RATE,2), len(data), flush=True)


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('destination', type=pathlib.Path)
    cli.add_argument('--ffmpeg', default='ffmpeg')
    args = cli.parse_args()
    args.destination.mkdir(parents=True, exist_ok=True)
    for key, sample in noises():
        sample.wav(args.destination / (key + '.wav'))
    encode(water(), args.destination / 'water.ogg', args.ffmpeg)
    encode(score(), args.destination / 'reservoir.ogg', args.ffmpeg)
