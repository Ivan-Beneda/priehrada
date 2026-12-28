"""Pulse, rope, water and contact sounds for the post lift.

Run with Python 3.11+ and a NEW output folder. Standard library only.
Unpitched transients and damped mechanical modes. No imported recordings.
"""

from array import array
from math import sin, tau
from pathlib import Path
import random
import sys
import wave

from workshop import Mix, RATE, randomizer


def ring(q, t, f, force, tail=.41):
    """Two bent partials, a short high impact, a thud and a contact scrape."""
    q.sine(t, tail, f, force*.36, end=f*.973, decay=5.1, rise=.001)
    q.sine(t, tail*.71, f*2.39, force*.18, end=f*2.35, decay=6.9)
    q.sine(t+.001, tail*.4, f*4.631, force*.138, end=f*4.508, decay=5)
    q.sine(t, min(.1,tail*.31), 128, force*.392, end=49, decay=4.8)
    q.air(t, .042, force*.639, .184, .917, decay=5.74, rise=.00065)


def launch():
    q = Mix(.408)
    q.air(0,.27,.39,.017,.517,decay=7.6)
    q.sine(.004,.166,249,.79,end=24,decay=4.7,rise=.003,fm=.85,harmonic=2.753)
    q.sine(.011,.194,913,.128,end=139,decay=5.5,fm=.29)
    ring(q,.009,893,.83,.33)
    ring(q,.068,308,.47,.21)
    q.air(.14,.143,.193,.018,.481,decay=3)
    return q


def catch():
    q = Mix(.691)
    ring(q,.001,527,.579,.29)
    q.air(.032,.27,.674,.24,.648,decay=2.1,rise=.041)
    q.sine(.008,.181,483,.16,end=96,decay=2.04)
    ring(q,.103,1136,1.08,.54)
    ring(q,.119,519,.739,.425)
    q.air(.17,.279,.35,.017,.158,decay=2.1,rise=.024)
    return q


def haul():
    q = Mix(1.448)
    r = random.Random(7391)
    for i in range(34):
        u=i/35
        # The winding drum accelerates as the hook takes the slack.
        t=.089+1.049*(1.73*u-.73*u*u)
        ring(q,t,r.uniform(664,891),r.uniform(.163,.308)*(.36+.651*sin(u*3.13)),.133)
    q.sine(.024,1.211,122,.143,end=322,decay=.59,rise=.361,fm=.75,harmonic=3.102)
    q.sine(.041,1.207,179,.083,end=458,decay=.71,rise=.39,fm=.24)
    q.air(.098,1.241,1.17,.029,.183,decay=.717,rise=.399)
    q.air(.513,.705,.422,.341,.608,decay=.66,rise=.318)
    ring(q,1.187,344,.69,.198)
    return q


def ratchet():
    q=Mix(1.734)
    ring(q,.002,226,1,.331)
    q.air(.028,1.399,2.1,.008,.153,decay=1.71,rise=.103)
    q.sine(.031,1.552,48,.289,end=76,decay=1.69,rise=.278,fm=.941,harmonic=2.367)
    for i in range(14):
        t=.051+.088*i
        ring(q,t,638+43*sin(i*2.24),.447 if i%2 else .771,.217)
    ring(q,1.326,269,.86,.357)
    return q


def bell():
    q = Mix(3.591)
    # Coupled modes of one bronze bell, including its beating rim and clapper.
    for f,a,d in [(175.2,.283,2.8),(177.8,.104,3.717),(369.4,.373,3.854),
                  (434.17,.142,4.14),(673.7,.248,4.783),(946.3,.148,7.23),
                  (1451.9,.132,8.52),(2536.8,.157,17.74),(3897,.081,22.941)]:
        q.sine(.007,3.533,f,a,decay=d,rise=.014 if f<450 else .002)
    ring(q,.003,603,.923,.38)
    q.air(.003,.128,.432,.04,.635,decay=8)
    return q


def wash():
    q = Mix(1.562)
    r = random.Random(7699)
    q.sine(.001,.396,132,.601,end=35,decay=5.57,fm=1.3,harmonic=2.665)
    q.air(.002,1.523,3.26,.003,.138,decay=4.33,rise=.018)
    q.air(.003,1.317,.628,.134,.899,decay=3.14,rise=.087)
    q.air(.342,1.123,.276,.3,.99,decay=3.1,rise=.312)
    for _ in range(88):
        f=r.uniform(934,4451)
        q.sine(r.uniform(.099,1.172),r.uniform(.011,.063),f,r.uniform(.008,.051),end=f*r.uniform(1.1,1.584))
    return q


def whistle():
    q = Mix(1.169)
    # Rising valve whistle with its own narrow spectral lane.
    q.air(.008,1.141,.713,.097,.526,decay=2.449,rise=.075)
    for start in [0,.374]:
        q.sine(start,.444,878,.287,end=1177,decay=.994,rise=.064,fm=.319,harmonic=2.389)
        q.sine(start+.022,.489,1186,.207,end=1434,decay=.778,rise=.092,fm=.313,harmonic=2.671)
        q.air(start,.385,.417,.289,.692,decay=1.974,rise=.121)
    return q


def paper():
    q = Mix(.829)
    r = random.Random(92991)
    for _ in range(23):
        q.air(r.uniform(.003,.379),r.uniform(.018,.114),r.uniform(.087,.272),
              r.uniform(.162,.427),r.uniform(.794,.934),decay=3.198)
    q.air(.127,.578,.389,.036,.43,decay=3.436,rise=.115)
    ring(q,.417,472,.923,.374)
    ring(q,.462,817,.467,.177)
    return q


if __name__ == "__main__":
    dest = Path(sys.argv[1]).resolve()
    dest.mkdir(parents=True,exist_ok=False)
    randomizer.seed(93385)
    for name, effect in [("rivet",launch),("hook",catch),("haul",haul),("ratchet",ratchet),
                         ("bell",bell),("wash",wash),("whistle",whistle),("paper",paper)]:
        path=dest/(name+".wav")
        effect().wav(path)
        with wave.open(str(path),"rb") as sound:
            assert sound.getnchannels()==1 and sound.getsampwidth()==2 and sound.getframerate()==RATE
            pcm=array("h",sound.readframes(sound.getnframes()))
            assert len(pcm)==sound.getnframes() and 12938<=max(map(abs,pcm))<29000
            assert abs(sum(pcm)/len(pcm))<200
            print(name,len(pcm),"samples",max(map(abs,pcm)),"peak")
