"""Posledná pošta • a separate Blender scene of moving postal lift parts.

In a clean background Blender process, pass the path of a new output folder
after --. One Blender unit equals one metre. Facing -Y on machinery, +Y up
the bore of the service gun and along the bow. Runtime pivots in post_rig.gd.
"""
from pathlib import Path
from math import sin, cos, pi, tau, radians
import sys
import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from foundry import (OUT, SCENE, Piece, optic, propeller, spin, tilt, issue,
                     X, Y, Z, INK, GUM, GUN, STEEL, TIN, PAPER, WHITE,
                     BRASS, GOLD, COPPER, OCHRE, CARMINE, RED, LAGOON, FOAM,
                     OCEAN, FLARE)

SCENE.name = "Posledná pošta"
SOOT, OIL, DIESEL, LINDEN, STONE = '151f28', '19373e', '175c60', '64aba9', 'ae9c88'
LACQUER, TERRA, BRONZE, GILT, LEMON = 'a82e23', 'ea521f', '93552a', 'dfa459', 'ffd54a'
HONEY, CHALK, INDIGO, MOSS, FOG = 'ffbd39', 'f7efcd', '25354a', '587169', 'a4d5cb'
WOOD, KNOT, LEATHER, JACK, RUST = '954c2b', '552b1d', '773a26', '172635', '693327'


def bolt(q, at, r, ink=TIN, depth=.45):
    p = Vector(at)
    q.rod(p - Y*depth*r, p + Y*depth*r, r, ink, 6)


def nipple(q, at, r, ink=GILT):
    p = Vector(at)
    q.rod(p-Z*r*.64, p+Z*r*.61, r, ink, 6)


def wheel(q, center, r, ink, number, rim=.131):
    p = Vector(center)
    q.band(p, Y, r, r*rim, r*.25, ink, 32)
    q.band(p-Y*r*.118, Y, r*.962, r*.049, r*.053, GILT, 32)
    q.rod(p-Y*r*.22, p+Y*r*.21, r*.287, SOOT, 16, bevel=.041*r)
    q.rod(p-Y*r*.266, p-Y*r*.22, r*.196, GILT, 12, bevel=.012*r)
    for i in range(number):
        a = spin(tau*i/number,Y)
        q.box(p + a@(X*r*.545), Vector((.729,.147,.089))*r, ink, 0, a@tilt(y=10))
        bolt(q, p + a@(X*r*.923) - Y*r*.168, .053*r)


def winch():
    frame = Piece("Navijak")
    # Forged yoke, tapered enamel case, stamped retaining tabs.
    frame.shell("Y", [
        (.308,0,-.013,.191,.144,.035),(.351,0,-.005,.229,.191,.038),
        (.481,0,-.004,.225,.188,.034),(.57,0,-.014,.18,.147,.027),
        (.747,0,-.02,.148,.144,.023)], DIESEL)
    frame.shell("Y", [
        (.333,0,-.005,.224,.188,.038),(.351,0,-.005,.239,.2,.038),
        (.372,0,-.005,.236,.195,.037)], GILT)
    frame.box((0,.48,-.112),(.168,.378,.064), SOOT,.011)
    for s in (-1,1):
        frame.box((s*.106,.446,-.004),(.026,.191,.125),SOOT,.011)
        frame.box((s*.116,.45,-.005),(.017,.137,.092),BRONZE,.006)
        for k in range(5):
            frame.box((s*.125,.401+.024*k,-.004),(.006,.013,.067),GILT if k in (0,4) else OIL,.002,tilt(x=-14))
        frame.rod((s*.084,.45,.04),(s*.074,.965,.04),.022,GUN,10)
        frame.rod((s*.075,.581,.04),(s*.071,.83,.04),.024,TIN,10)
        frame.cable([(s*.059,.42,.056),(s*.101,.488,.093),(s*.117,.596,.111),
                     (s*.109,.768,.105),(s*.067,.83,.043)],.007,GOLD,6)
    # A full mechanical scale. At rest the needle points to the cool stop.
    box = Vector((0,.306,-.011))
    frame.rod(box,box+Y*.019,.092,SOOT,32)
    frame.band(box-Y*.003,Y,.086,.009,.012,GILT,40)
    frame.band(box-Y*.008,Y,.077,.003,.009,TIN,40)
    frame.rod(box-Y*.009,box,.073,INDIGO,36)
    face = box-Y*.0115
    for i in range(26):
        turn = spin(radians(-125+10*i),Y)
        major = i%5 == 0
        frame.box(face + turn@(Z*(.058 if major else .061)),(.004 if major else .002,.001,.017 if major else .009),
                  FOAM if i<17 else LEMON if i<21 else TERRA,0,turn)
    # A tiny embossed post horn in the clear lower sector.
    frame.band(face-Z*.031,Y,.012,.003,.0025,GILT,14)
    frame.rod(face+Vector((-.008,0,-.04)),face+Vector((.019,0,-.023)),.0016,GILT,5,.0048)
    dial = Piece("Temperature", face-Y*.0025, frame)
    dial.rod(dial.center-Z*.009,dial.center+Z*.056,.0046,LEMON,6,.0012)
    dial.rod(dial.center-Y*.004,dial.center+Y*.003,.009,GILT,12)
    # Knurled service shaft. A physical coil on the winding drum lies across
    # the receiver, so that pulling and winding are visible in first person.
    frame.rod((-.137,.566,.091),(.137,.566,.091),.022,INK,12)
    hub = Vector((0,.566,.091))
    spool = Piece("Capstan",hub,frame)
    for i in range(11):
        x = -.076+i*.0152
        spool.rod(hub+X*(x-.0076),hub+X*(x+.0076),.066 if i not in (0,10) else .056,
                  HONEY if i%2 else LEMON,18,bevel=.004)
    for s in (-1,1):
        p = hub+X*(s*.091)
        spool.rod(p-X*.007,p+X*.007,.079,SOOT,20,bevel=.004)
        spool.rod(p+s*X*.006,p+s*X*.011,.066,GILT,20)
        spool.band(p+s*X*.011,X,.061,.008,.004,CHALK,20)
        for i in range(8):
            rot = spin(tau*i/8,X)
            c = p+s*X*.013 + rot@(Z*.043)
            spool.rod(c-s*X*.002,c+s*X*.002,.009,OIL,6)
        frame.rod(hub+s*X*.113,hub+s*X*.125,.038,DIESEL,12,bevel=.003)
        frame.box((s*.113,.571,.037),(.029,.062,.123),DIESEL,.008,tilt(x=9))
        frame.rod(hub+s*X*.125,hub+s*X*.138,.018,GILT,6)
    # Guide roller, locking carriage and two folding hooks.
    frame.rod((0,.565,-.01),(0,1.008,-.01),.068,GUN,16)
    frame.rod((0,.685,-.01),(0,.876,-.01),.077,SOOT,16)
    for i in range(6):
        frame.band((0,.714+i*.029,-.01),Y,.081,.009,.011,GILT if i%3==0 else DIESEL,16)
    frame.rod((-.045,.897,.116),(.045,.897,.116),.021,STEEL,10)
    frame.rod((-.026,.897,.116),(.026,.897,.116),.024,GILT,12)
    frame.cable([(0,.567,.156),(0,.89,.142),(0,.926,.127),(0,.98,.054)],.0066,LEMON)
    for s in (-1,1):
        frame.rod((s*.041,.878,.027),(s*.042,.897,.116),.012,SOOT,8)
    barrel = Piece("Ram",(0,.935,-.01),frame)
    for y,r,t,ink in [(.89,.088,.022,INK),(.92,.094,.046,DIESEL),(.947,.095,.013,LEMON),
                       (.984,.082,.062,SOOT),(1.021,.076,.022,TIN),(1.044,.078,.026,GILT)]:
        barrel.rod((0,y-t/2,-.01),(0,y+t/2,-.01),r,ink,18,bevel=.003)
    for i,s in enumerate((-1,1)):
        tip = Piece("Barb"+str(i),(s*.098,.904,.027),barrel)
        tip.rod((s*.065,.904,.027),(s*.119,.904,.027),.033,TIN,10)
        a,b,c = Vector((s*.099,.904,.027)),Vector((s*.132,1.106,.02)),Vector((s*.033,1.18,.025))
        tip.rod(a,b,.023,LACQUER,7,.034)
        tip.rod(b,c,.036,TIN,7,.008)
        tip.rod(a+Z*.019,b+Z*.019,.011,LEMON,7)
        frame.box((s*.072,.428,.071),(.024,.089,.017),SOOT,.004,tilt(y=27*s))
        for j in range(3):
            frame.box((s*.073,.401+j*.027,.082),(.019,.016,.005),FOAM,0,tilt(y=27*s))
    # Wet leather glove, contrasting seam, folded cuff of a postal coat.
    frame.rod((-.096,.782,-.098),(-.113,.767,-.244),.036,KNOT,10)
    frame.box((0,.438,-.185),(.09,.109,.212),GUM,.012,tilt(x=-11))
    a,b = Vector((-.793,.167,-.357)),Vector((-.169,.712,-.171))
    for lo,hi,r,k,ink in [
        (0,.79,.135,.099,JACK),(.42,.52,.123,.119,HONEY),(.535,.57,.121,.113,CHALK),
        (.63,.742,.115,.107,DIESEL),(.738,.861,.107,.094,JACK),(.86,.939,.094,.084,LEATHER),
        (.893,.921,.097,.097,STONE),(.919,1,.084,.069,KNOT)]:
        frame.rod(a.lerp(b,lo),a.lerp(b,hi),r,ink,12,k,.009)
    frame.box((-.146,.737,-.163),(.106,.117,.127),LEATHER,.027,tilt(x=18,y=-17,z=22))
    frame.box((-.185,.73,-.125),(.07,.089,.054),KNOT,.015,tilt(x=13,y=-22,z=24))
    frame.box((-.178,.733,-.11),(.071,.077,.043),LEATHER,.013,tilt(x=11,y=-22,z=24))
    for j in range(4):
        z=-.108-j*.031
        frame.box((-.096,.788,z),(.102,.054,.03),LEATHER,.009,tilt(y=3,z=12))
        frame.box((-.141,.793,z),(.034,.04,.027),WOOD,.006,tilt(y=5))
    frame.box((-.103,.716,-.099),(.094,.052,.041),KNOT,.015,tilt(x=18,y=7,z=-18))
    frame.rod((.208,.166,-.265),(.071,.403,-.191),.113,LEATHER,10,.072,.012)
    issue("navijak",(-3,-8,1.48))


def clasp():
    hull = Piece("Svorka")
    hull.shell("Y",[
        (-.65,0,-.01,.71,.65,.14),(-.37,0,.03,1.18,1.17,.23),
        (.38,0,.14,1.02,1.18,.23),(.86,0,.19,.63,.74,.12)],SOOT)
    hull.rod((0,-.627,0),(0,.37,0),.547,BRONZE,16)
    optic(hull,"Pupil",(0,-.68,0),.406)
    hull.box((0,.28,.66),(.37,.86,.221),GILT,.04)
    for i,s in enumerate((-1,1)):
        hull.rod((s*.31,.2,.27),(s*1.04,.13,.61),.138,DIESEL,9,.096)
        hull.rod((s*.37,-.27,.27),(s*1.06,-.12,.54),.083,STEEL,9,.059)
        propeller(hull,"Rotor"+str(i),(s*1.16,.19,.59),.542,7)
        p = Vector((s*.561,-.221,.084))
        plate = Piece("Shell"+str(i),p,hull)
        plate.rod(p-Z*.507,p+Z*.527,.081,TIN,10)
        plate.box((s*.484,-.626,.005),(.494,.88,1.19),LACQUER,.108,tilt(z=-s*17))
        plate.box((s*.31,-.946,.003),(.582,.33,1.39),GILT,.103)
        for k in range(5):
            plate.box((s*.302,-1.119,-.436+k*.217),(.476,.043,.115),JACK,.009,tilt(y=19*s))
        plate.box((s*.098,-1.13,0),(.068,.086,1.136),LEMON,.021)
        plate.box((s*.698,-.37,.024),(.213,.462,.736),SOOT,.051)
        plate.rod((s*.295,-1.188,0),(s*.295,-1.102,0),.117,WHITE,8)
        plate.cable([(s*.484,-.224,-.421),(s*.649,-.287,-.739),(s*.702,-.97,-.707),
                     (s*.453,-1.007,-.476)],.057,OIL)
    issue("svorka",(0,-8,1.75))


def bridge():
    """Seventeen metre trolley with flywheel shutters and an iris."""
    body = Piece("Hoist")
    body.shell('Y', [
        (-1.6,0,.24,5.72,5.61,1.3),(-1.06,0,.25,7.14,6.43,1.44),
        (1.51,0,.3,7.51,6.45,1.4),(2.21,0,.36,5.28,5.19,.982)], SOOT)
    body.rod((0,-1.83,0),(0,1.14,0),2.88,LACQUER,32,3.39,.148)
    body.band((0,-1.82,0),Y,2.77,.132,.32,GILT,36)
    body.rod((0,-1.91,0),(0,-1.72,0),2.61,OIL,32)
    optic(body,'Aperture',(0,-2.14,0),1.25)
    drum = Piece("Governor",(0,-1.98,0),body)
    drum.band(drum.center,Y,2.49,.861,.291,DIESEL,36)
    drum.band(drum.center-Y*.165,Y,1.76,.154,.181,GILT,36)
    for i in range(24):
        r = spin(tau*i/24,Y)
        p = drum.center + r@(X*2.236)-Y*.14
        drum.box(p,(.52,.17,.23),CHALK if i%6==0 else GILT,0,r@tilt(y=13))
        bolt(drum,p-Y*.106,.088,SOOT)
    for i,s in enumerate((-1,1)):
        mask = Piece("Lid"+str(i),(0,-2.77,0),body)
        mask.box((s*.818,-2.62,0),(1.641,.524,3.57),BRONZE,.18)
        mask.box((s*.849,-2.94,0),(1.407,.194,3.31),LACQUER,.077)
        for k in range(5):
            mask.box((s*.862,-3.04,-1.21+k*.61),(1.35,.061,.163),JACK,.025,tilt(y=-15*s))
            bolt(mask,(s*1.478,-3.09,-1.32+k*.647),.074)
        mask.box((s*.122,-3.056,0),(.156,.141,3.28),LEMON,.021)
        mask.rod((s*.286,-3.11,0),(s*.286,-3.016,0),.321,SOOT,14)
        mask.rod((s*.286,-3.17,0),(s*.286,-3.11,0),.142,LEMON,8)
        body.box((s*4.31,.11,1.48),(4.36,2.64,1.27),DIESEL,.217)
        body.box((s*4.53,.03,-.52),(3.1,2.03,1.55),INDIGO,.17)
        body.rod((s*3.13,-1.44,1.01),(s*5.31,-1.37,1.01),.191,GILT,9)
        body.rod((s*2.87,-1.473,-.12),(s*5.13,-1.38,.42),.246,STEEL,9)
        body.rod((s*2.9,-1.536,1.49),(s*5.82,-1.44,1.51),.111,TIN,8)
        body.box((s*4.34,-1.33,1.78),(2.31,.137,.29),HONEY,.04)
        body.box((s*4.36,-1.418,1.78),(1.88,.069,.129),CHALK)
        body.box((s*3.09,-.167,3.057),(1.73,2.823,1.667),JACK,.167)
        body.box((s*3.09,-.181,3.163),(1.77,2.856,.483),TERRA,.062)
        for j in range(2):
            body.band((s*(2.72+j*.738),.081,3.952),X,.816,.224,.438,BRONZE,20)
            body.rod((s*(2.34+j*.738),.081,3.952),(s*(3.092+j*.738),.081,3.952),.606,OIL,14)
        for j in range(3):
            body.cable([(s*2.98,.2+j*.217,-1.42),(s*3.42,-.19+j*.251,-2.24),
                        (s*4.75,-.29+j*.293,-2.64),(s*5.46,.17+j*.295,-1.38),
                        (s*5.59,.18+j*.246,-.42)],.119,SOOT if j!=2 else BRONZE)
        for k in range(6):
            body.box((s*(3.16+.44*k),-1.189,-.64),(.231,.184,1.046),RUST if k%2 else LACQUER,0,tilt(y=14*s))
    for k in (-1,0,1):
        body.box((0,-.496,3.26+k*.272),(3.73,2.1,.134),STONE,.034)
    issue("zeriav",(0,8,4.418))


def talon():
    root = Piece("Talon")
    root.rod((0,.24,0),(0,2.62,0),1.77,SOOT,24,1.414,.112)
    root.rod((0,.18,0),(0,1.65,0),1.89,LACQUER,24,1.876,.133)
    root.band((0,.132,0),Y,1.853,.21,.317,HONEY,24)
    root.band((0,.318,0),Y,1.539,.22,.635,INDIGO,24)
    wheel(Piece("Traction",(0,.094,0),root),(0,.094,0),1.382,GILT,9)
    optic(root,'Hub',(0,-.248,0),.48)
    for i,s in enumerate((-1,1)):
        flap = Piece("Shield"+str(i),(s*1.24,0,0),root)
        flap.box((s*.684,-.596,0),(1.383,.373,2.45),DIESEL,.163)
        flap.box((s*.711,-.792,0),(1.248,.101,1.99),GILT,.04)
        flap.box((s*.155,-.878,0),(.22,.241,1.75),SOOT,.038)
        for k in (-1,0,1):
            flap.box((s*.762,-.872,k*.503),(.793,.079,.228),LACQUER,.015,tilt(y=21*s))
        flap.rod((s*.39,-.967,0),(s*.39,-.751,0),.212,LEMON,8)
        hinge = Vector((s*1.29,.738,-1.39))
        tooth = Piece("Pincer"+str(i),hinge,root)
        tooth.rod(hinge-Y*.93,hinge+Y*.72,.586,OIL,14,bevel=.097)
        tooth.rod(hinge-Y*1.059,hinge-Y*.916,.307,GILT,10)
        elbow = Vector((s*1.55,.492,-2.76))
        nail = Vector((s*.225,-.364,-3.51))
        tooth.rod(hinge,elbow,.507,LACQUER,7,.447,.086)
        tooth.rod(elbow,nail,.474,BRONZE,7,.137)
        tooth.rod(elbow-Y*.314,nail-Y*.042,.173,SOOT,6,.097)
        tooth.rod(elbow.lerp(nail,.67),nail,.271,STEEL,7,.113)
        tooth.rod(hinge+Z*.168-X*s*.47,elbow-X*s*.368,.144,TIN,8)
        for k in range(3):
            point = elbow.lerp(nail,.319+.176*k)
            tooth.rod(point,point+Z*(.67-.12*k),.182,HONEY,6,.057)
        root.rod((s*1.2,1.08,-.78),(s*2.07,1.18,1.281),.19,TIN,8)
        root.rod((s*1.2,1.08,-.78),(s*1.77,1.18,.821),.311,SOOT,8)
        root.rod((s*1.886,1.08,.876),(s*1.978,1.197,1.174),.282,LEMON,8)
    issue("klieste",(10,8,4.4))


def hammer():
    root = Piece("Stamp")
    root.rod((0,0,.282),(0,0,1.527),2.24,SOOT,12,2.292,.063)
    root.rod((0,0,.012),(0,0,.357),2.192,STEEL,12,bevel=.122)
    root.rod((0,0,.596),(0,0,.936),2.284,TERRA,12)
    root.rod((0,0,1.359),(0,0,2.783),2.347,LACQUER,12,1.325,.103)
    root.rod((0,0,2.68),(0,0,3.639),1.171,GILT,12,.791,.101)
    root.band((0,0,3.652),Y,1.18,.427,.671,STEEL,20)
    for i in range(12):
        turn = spin(tau*i/12,Z)
        p = turn @ (Y*2.197)
        root.box(p+Z*1.13,(.741,.063,.389),LEMON,0,turn@tilt(y=24))
        root.box(p+Z*.781,(.632,.099,.085),CHALK,0,turn)
        nipple(root,p*.796+Z*2.221,.104)
    for s in (-1,1):
        root.rod((s*1.25,0,1.82),(s*1.25,0,3.48),.17,SOOT,7)
        root.rod((s*1.25,0,3.44),(s*1.25,0,3.66),.192,FLARE,7)
    issue("raznik",(-11,7,0))


def rosette():
    root = Piece("Rosette")
    root.rod((0,.176,0),(0,.456,0),.917,SOOT,16,.984,.101)
    root.band((0,.112,0),Y,.941,.147,.162,GILT,20)
    root.band((0,.031,0),Y,.867,.129,.124,LEMON,20)
    root.rod((0,.035,0),(0,.247,0),.72,DIESEL,16)
    root.band((0,-.055,0),Y,.574,.116,.156,CHALK,20)
    root.rod((-.362,.168,0),(-.362,-.246,0),.11,STEEL,8)
    root.rod((.362,.168,0),(.362,-.246,0),.11,STEEL,8)
    root.rod((-.463,-.235,0),(.463,-.235,0),.149,LEMON,10)
    root.rod((-.257,-.235,0),(.257,-.235,0),.153,OIL,10)
    for i in range(8):
        r = spin(tau*i/8,Y)
        bolt(root,r@(X*.817)-Y*.054,.063,SOOT)
    root.box((0,.264,-1.298),(.471,.46,1.152),SOOT,.061)
    root.box((0,.264,-1.372),(.508,.51,.184),LEMON,.023)
    issue("kotva",(3.43,-8,2.02))


def catch():
    handle = Piece("Catch")
    handle.box((0,.24,0),(1.75,.433,1.75),SOOT,.138)
    handle.box((0,.003,0),(1.72,.167,1.746),TERRA,.051)
    handle.box((0,-.066,0),(1.484,.181,1.483),GUM,.062)
    handle.band((0,-.147,0),Y,.671,.12,.128,BRONZE,20)
    wheel(Piece("Valve",(0,-.263,0),handle),(0,-.263,0),.587,LEMON,6)
    optic(handle,'Fuse',(0,-.376,0),.177)
    for x in (-1,1):
        for z in (-1,1):
            bolt(handle,(x*.631,-.181,z*.631),.077)
    issue("zapadka",(6.43,-8,1.65))


def paper(q, center, size):
    p = Vector(center)
    def v(x,y,z):
        return p+Vector((x,y,z))*size
    q.box(p,Vector((1.1,.132,.737))*size,CHALK,.048*size)
    q.box(v(0,-.071,0),Vector((1.047,.031,.678))*size,PAPER,0)
    for s in (-1,1):
        q.rod(v(.52*s,-.098,.305),v(0,-.098,-.056),.018*size,BRONZE,6)
        q.rod(v(.52*s,-.093,-.31),v(.148*s,-.093,.011),.009*size,BRONZE,6)
    q.rod(v(0,-.142,-.042),v(0,-.079,-.042),.145*size,LACQUER,13,.138*size,.013*size)
    q.band(v(0,-.145,-.042),Y,.094*size,.016*size,.008*size,GILT,14)
    bolt(q,v(0,-.154,-.042),.033*size,GILT)


def stamp():
    q = Piece("Envelope")
    paper(q,(0,0,0),.81)
    q.box((0,.091,.081),(.956,.087,.593),DIESEL,.014,tilt(y=7))
    q.box((0,.077,.072),(.929,.092,.592),CHALK,.012,tilt(y=7))
    q.box((.13,-.152,-.204),(.521,.062,.168),DIESEL,.011,tilt(y=-8))
    # A small hand perforated ticket protrudes from the letter.
    for i in range(7):
        bolt(q,(-.092+.069*i,-.192,-.217),.012,LEMON)
    # A seal, the distinctive bar obliterator and twine across the back.
    q.band((-.274,-.091,-.093),Y,.081,.014,.024,LACQUER,18)
    q.band((-.274,-.094,-.093),Y,.059,.009,.021,BRONZE,16)
    for i in range(3):
        q.box((-.277,-.108,-.122+i*.026),(.086,.007,.008),BRONZE)
    q.box((0,.149,.046),(.056,.026,.713),LACQUER)
    q.box((0,.152,-.037),(.914,.014,.032),TERRA)
    q.band((0,.168,-.037),Y,.072,.014,.036,BRONZE,14)
    issue("list",(8.38,-8,1.31))


def bell():
    q = Piece("Mast")
    for s in (-1,1):
        q.box((s*.82,0,1.316),(.171,.216,2.64),WOOD,.031)
        q.box((s*.82,0,1.836),(.207,.249,.39),GUM,.026)
        q.box((s*.82,0,.378),(.226,.253,.735),GUM,.022)
        for k in range(3):
            bolt(q,(s*.82,-.124,.186+k*.181),.039)
        q.rod((s*.819,-.697,.047),(s*.818,0,1.17),.062,BRONZE,8)
        q.rod((s*.819,.697,.047),(s*.818,0,1.17),.062,BRONZE,8)
        q.rod((s*.824,0,2.233),(s*.824,0,2.72),.046,HONEY,8)
    q.box((0,0,2.56),(2.12,.312,.192),DIESEL,.031)
    q.box((0,0,2.693),(2.125,.342,.087),CHALK,.017)
    q.rod((-.966,0,2.111),(.966,0,2.111),.108,STEEL,10)
    pivot = Vector((0,0,2.108))
    vessel = Piece("Belfry",pivot,q)
    vessel.box(pivot,(1.091,.267,.207),SOOT,.038)
    vessel.band((0,0,1.941),Y,.214,.078,.115,GILT,14)
    f = [(.618,.653),(.693,.654),(.766,.561),(.925,.461),(1.24,.386),(1.503,.376),(1.682,.299),(1.761,.108)]
    wall = [[Vector((cos(tau*i/20)*r,sin(tau*i/20)*r,z)) for i in range(20)] for z,r in f]
    vessel.loft(wall,BRONZE,cap=False)
    vessel.loft([[w*.918+Z*.046 for w in ring] for ring in reversed(wall)],KNOT,cap=False)
    for z,r,d in [(.65,.667,.083),(.738,.61,.039),(1.24,.394,.033),(1.382,.389,.038),(1.548,.383,.082)]:
        vessel.band((0,0,z),Z,r,.057,d,GILT,20)
    vessel.band((0,-.412,1.117),Y,.091,.027,.063,HONEY,14)
    tongue = Piece("Tongue",(0,0,1.658),vessel)
    tongue.rod((0,0,.495),(0,0,1.664),.033,STEEL,8)
    tongue.rod((0,0,.363),(0,0,.642),.112,SOOT,8,bevel=.054)
    issue("zvon",(-6.43,-8,0))


def parcel(q, center, w):
    p = Vector(center)
    q.box(p,Vector((1,.721,.731))*w,WOOD,.064*w)
    q.box(p+Z*.216*w,Vector((1.05,.752,.237))*w,LEATHER,.043*w)
    q.box(p+Z*.28*w,Vector((1.073,.779,.106))*w,WOOD,.044*w)
    for s in (-1,1):
        q.box(p+X*.323*s*w,Vector((.091,.826,.763))*w,SOOT,.023*w)
        q.box(p+Vector((.323*s,-.428,.11))*w,Vector((.087,.076,.124))*w,GILT,.014*w)
    q.box(p+Vector((0,-.391,.02))*w,Vector((.39,.048,.215))*w,CHALK,0)
    for i in range(2):
        q.box(p+Vector((-.032,-.417,.058-i*.053))*w,Vector((.262-.023*i,.015,.017))*w,WOOD,0)


def steamer():
    """Late lake post launch. Oak rails, leaded wheelhouse, smoke hood."""
    q = Piece("Launch")
    keel = [(-3.48,.79,-.193),(-3.28,1.082,-.292),(-2.87,1.26,-.358),(-1.79,1.366,-.401),
            (.031,1.42,-.467),(1.74,1.31,-.381),(2.733,.963,-.173),(3.48,.41,.031),(3.869,.049,.297)]
    def hull(offset, width):
        return [Vector((x*r*width,y,z*.474+offset)) for x in (-1,1) for y,r,z in (keel if x==1 else reversed(keel))]
    q.loft([hull(-.56,.74),hull(.052,.873),hull(.114,.913)],LACQUER)
    q.loft([hull(.094,.91),hull(.264,.963),hull(.739,1.004)],DIESEL)
    q.loft([hull(.738,1.021),hull(.859,1.027)],CHALK)
    q.loft([hull(.875,1.012),hull(.947,1.033)],KNOT)
    q.loft([hull(.931,1.006),hull(.956,1.008)],WOOD)
    q.box((0,-.481,.822),(2.381,4.463,.193),WOOD,.034)
    for s in (-1,1):
        for j in range(6):
            q.box((s*(.113+.216*j),-.459,.924),(.027,4.181,.021),KNOT)
        q.cable([Vector((s*r*.979,y,z*.474+.498)) for y,r,z in keel],.056,GILT)
        q.cable([Vector((s*r*1.012,y,z*.474+.779)) for y,r,z in keel],.053,STONE)
        for j in (2,3,4,5,6):
            y,r,z = keel[j]
            q.rod((s*r,y,.61),(s*r,y,1.341),.026,BRONZE,8)
            q.rod((s*r,y,1.314),(s*r,y,1.411),.053,GILT,8)
        q.cable([Vector((s*r,y,1.352)) for y,r,z in keel[2:7]],.029,CHALK)
        for k in range(3):
            at = Vector((1.411*s,-1.693+1.543*k,.352))
            q.band(at,X,.302,.129,.143,GUM,16)
            q.rod(at+Z*.178,at+Z*.619,.028,CHALK,6)
    # Copper rails and the pilot box with four mullioned windows.
    q.box((0,.687,1.231),(1.871,1.838,.716),OIL,.083)
    q.box((0,.683,1.494),(1.929,1.879,.199),DIESEL,.023)
    q.box((0,.687,2.171),(1.793,1.621,1.217),INDIGO,.093)
    q.box((0,.715,2.831),(2.178,2.098,.263),CHALK,.086)
    q.box((0,.715,2.972),(2.183,2.108,.109),GILT,.054)
    for y in (-.148,1.519):
        q.box((0,y,2.182),(1.67,.022,1.019),OCEAN)
        for a in range(4):
            q.box((-.841+a*.558,y,2.163),(.069,.096,1.231),WOOD,.019)
    for s in (-1,1):
        q.box((s*.892,.68,2.181),(.039,1.47,.968),OCEAN)
        for a in range(3):
            q.box((s*.908,-.048+a*.73,2.169),(.063,.084,1.196),WOOD,.016)
        # Life rings with split white cork, stowed under the lamps.
        p = Vector((s*.968,.742,1.369))
        q.band(p,X,.337,.109,.081,TERRA,20)
        for a in range(4):
            m = spin(pi*a/2,X)
            q.box(p+m@(Y*.273),(.109,.13,.124),CHALK,.023,m)
        q.rod((s*1.01,.851,2.909),(s*1.01,.851,3.271),.056,GUM,8)
        q.rod((s*1.01,.851,3.168),(s*1.01,.851,3.263),.069,LAGOON if s==1 else TERRA,8)
    q.rod((0,.197,2.931),(0,.197,3.938),.227,GUM,16)
    q.rod((0,.197,3.339),(0,.197,3.716),.237,HONEY,16)
    q.rod((0,.197,3.837),(0,.197,4.014),.278,SOOT,16,bevel=.039)
    q.rod((0,1.35,2.975),(0,1.35,3.751),.048,WOOD,8)
    q.rod((0,1.416,3.32),(0,1.671,3.32),.127,GILT,12,.183)
    q.rod((0,1.651,3.32),(0,1.703,3.32),.168,FLARE,12)
    # Removable bags and their lit sorting lanterns.
    trunk = Piece("Cargo",(0,-1.98,.936),q)
    parcel(trunk,(0,-2.36,1.393),1.238)
    parcel(trunk,(.751,-1.452,1.232),.783)
    paper(trunk,(0,-2.907,1.422),.476)
    for s in (-1,1):
        trunk.rod((s*.911,-2.49,.873),(s*.911,-2.49,1.99),.051,SOOT,8)
        trunk.rod((s*.911,-2.49,1.681),(s*.911,-2.49,1.928),.117,LEMON,8)
        trunk.rod((s*.911,-2.49,1.917),(s*.911,-2.49,2.023),.147,SOOT,8,.074)
    q.rod((0,-3.15,.88),(0,-3.15,3.889),.046,BRONZE,8)
    pennant = Piece("Flag",(0,-3.15,3.734),q)
    pennant.box((-.468,-3.151,3.489),(.956,.059,.488),TERRA,.018)
    pennant.box((-.457,-3.193,3.496),(.542,.033,.237),CHALK,.016)
    pennant.rod((-.714,-3.221,3.602),(-.447,-3.22,3.481),.019,TERRA,6)
    pennant.rod((-.199,-3.221,3.602),(-.447,-3.22,3.481),.019,TERRA,6)
    issue("postovka",(0,0,.857))


def ema():
    """The last postmistress. Weathered yellow cape, braid, brass service pin."""
    q = Piece("Ema")
    skin, cheek, cocoa = 'd79469','b85a4e','533033'
    q.shell('Z',[(.507,0,.032,.519,.344,.076),(.731,0,.01,.424,.301,.073),
                 (1.157,0,0,.421,.307,.083),(1.28,0,.005,.456,.299,.081),
                 (1.36,0,0,.212,.244,.064)],HONEY)
    q.box((0,.013,.841),(.441,.338,.081),KNOT,.016)
    q.box((0,-.168,.841),(.124,.037,.089),GILT,.009)
    q.rod((0,-.163,1.277),(0,-.156,.91),.018,KNOT,6)
    for j in range(3):
        bolt(q,(.046,-.158,1.215-j*.103),.017,SOOT)
    q.rod((.169,-.153,1.305),(-.199,-.163,.849),.023,LEATHER,7)
    parcel(q,(-.216,-.099,.71),.268)
    q.rod((0,0,1.293),(0,0,1.49),.084,skin,10)
    q.rod((0,0,1.263),(0,0,1.384),.181,TERRA,12,.142,.025)
    q.box((.078,-.151,1.264),(.109,.117,.086),LACQUER,.025)
    q.box((.128,-.172,1.15),(.084,.053,.219),LACQUER,.012,tilt(y=-14))
    for i,s in enumerate((-1,1)):
        q.rod((s*.11,0,.115),(s*.105,0,.71),.084,INDIGO,10,.101)
        q.rod((s*.109,0,.027),(s*.112,0,.316),.089,SOOT,9,.096)
        q.box((s*.111,-.048,.069),(.159,.278,.119),SOOT,.039)
        q.rod((s*.111,0,.281),(s*.111,0,.347),.106,KNOT,8)
        at=Vector((s*.207,0,1.231))
        elbow=Vector((s*.334,-.057,1.007))
        tip=Vector((s*.267,-.221,.827))
        arm=Piece("Sleeve"+str(i),at,q)
        arm.rod(at,elbow,.103,HONEY,10,.086,.029)
        arm.rod(elbow,tip,.093,HONEY,10,.078,.022)
        arm.rod(elbow.lerp(tip,.723),tip,.087,CHALK,10,.082,.009)
        arm.box(tip+Vector((0,-.027,-.058)),(.099,.109,.156),KNOT,.032)
        arm.box(tip+Vector((-s*.056,-.041,-.052)),(.067,.093,.091),LEATHER,.018)
    head = Piece("Face",(0,0,1.421),q)
    head.shell('Z',[(1.381,0,-.048,.128,.145,.041),(1.431,0,-.042,.193,.193,.057),
                   (1.523,0,-.018,.247,.233,.072),(1.63,0,0,.246,.239,.062),
                   (1.694,0,0,.171,.187,.041)],skin)
    head.rod((0,.052,1.433),(0,.041,1.672),.127,cocoa,12,.143,.029)
    head.rod((0,.163,1.289),(0,.111,1.55),.042,cocoa,8,.087)
    head.box((0,-.139,1.495),(.035,.044,.052),skin,.012,tilt(x=-17))
    head.box((0,-.14,1.444),(.05,.011,.012),cheek,.004)
    for s in (-1,1):
        head.box((s*.052,-.132,1.532),(.028,.014,.024),SOOT,.006)
        head.box((s*.053,-.143,1.537),(.008,.003,.008),WHITE)
        head.box((s*.051,-.131,1.564),(.051,.016,.011),cocoa,.003,tilt(y=7*s))
        head.box((s*.064,-.127,1.481),(.04,.013,.016),cheek,.003)
        head.rod((s*.101,.05,1.51),(s*.148,-.011,1.625),.038,cocoa,7)
        head.rod((s*.125,-.023,1.472),(s*.131,-.023,1.517),.023,skin,8)
        bolt(head,(s*.128,-.042,1.464),.014,LEMON)
    head.rod((0,0,1.594),(0,0,1.683),.151,INDIGO,14,.179,.014)
    head.rod((0,0,1.674),(0,0,1.727),.18,DIESEL,14,.133,.012)
    head.box((0,-.103,1.599),(.278,.187,.029),SOOT,.012,tilt(x=8))
    bolt(head,(0,-.167,1.654),.036,LEMON)
    issue("ema",(3.413,-1.495,0))


if __name__ == "__main__":
    for job in [winch, clasp, bridge, talon, hammer, rosette, catch, stamp, bell, steamer, ema]:
        job()
    library = OUT / "PoslednaPosta.blend"
    assert not library.exists(), library
    bpy.data.libraries.write(str(library), {SCENE}, path_remap='NONE', fake_user=True, compress=False)
    raw = library.read_bytes()
    assert raw.startswith(b"BLENDER") and b":\\Users\\" not in raw and b":/Users/" not in raw
    print("PRIEHRADA last mailboat", len(SCENE.objects), "parts",len(raw),"bytes")
