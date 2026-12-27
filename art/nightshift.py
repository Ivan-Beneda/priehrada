"""Moving plant for Night Watch. Run with a fresh Blender background process.

blender --background --factory-startup --disable-autoexec --python-exit-code 1 \
    --python art/nightshift.py -- path/to/new/output
Dimensions use metres. -Y faces the patrol. Pivots match Game/rig.gd.
"""
from pathlib import Path
from math import sin, cos, tau, pi
import sys
import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from foundry import (OUT, SCENE, Piece, optic, propeller, spin, tilt, issue,
                     X, Y, Z, INK, GUM, GUN, STEEL, TIN, PAPER, WHITE,
                     BRASS, GOLD, COPPER, OCHRE, CARMINE, RED, LAGOON, FOAM,
                     OCEAN, FLARE)

MINT = "75d695"
DARK = "284059"
ROSE = "fa5367"
ALARM = "d72f47"
SCENE.name = "Nočná smena"


def welder():
    """The maintenance unit has two hinged welding jaws and a spool of copper."""
    hull = Piece("Ihla")
    hull.shell('Y', [
        (-.56, 0, -.07, .55, .4, .11), (-.34, 0, 0, .85, .91, .21),
        (.22, 0, .02, .87, .92, .18), (.59, 0, .14, .416, .49, .1)], OCEAN)
    hull.rod((0, -.39, 0), (0, -.58, 0), .429, MINT, 14, .33, .038)
    optic(hull, "Needle", (0, -.606, .015), .276)
    for i in range(2):
        s = 2*i - 1
        hull.box((s*.44, .016, .06), (.20, .79, .58), PAPER, .055)
        hull.rod((s*.37, .1, .06), (s*.825, .009, .281), .106, STEEL, 10)
        hull.rod((s*.37, -.21, 0), (s*.807, -.049, .211), .068, INK, 10)
        propeller(hull, f"NeedleFan{i}", (s*.918, .023, .288), .414, 6)
        # Work lights, ceramic insulators and hoses.
        hull.box((s*.464, -.39, .219), (.11, .069, .067), FLARE, .01)
        hull.cable([(s*.341, .342, -.11), (s*.635, .37, -.097),
                    (s*.644, -.18, -.315), (s*.522, -.43, -.41)], .048, GUM)
        anchor = Vector((s*.398, -.139, -.278))
        jaw = Piece(f"Welder{i}", anchor, hull)
        jaw.rod(anchor - X*.147, anchor + X*.139, .144, DARK, 12, bevel=.018)
        elbow = Vector((s*.551, -.567, -.45))
        jaw.rod(anchor, elbow, .103, MINT, 8, .073)
        jaw.rod(anchor + Z*.091, elbow + Z*.091, .043, TIN, 8, .034)
        jaw.rod(elbow - X*.079, elbow + X*.083, .116, STEEL, 12)
        tip = Vector((s*.32, -.88, -.34))
        jaw.rod(elbow, tip, .098, BRASS, 10, .061)
        jaw.rod(tip, tip + Vector((-s*.107, -.11, .033)), .055, FOAM, 8, .024)
        hull.rod((s*.276, .349, .391), (s*.32, .754, .698), .026, INK, 8)
        hull.rod((s*.32, .754, .698), (s*.32, .784, .762), .04, MINT, 8)
    spool = Piece("Spool", (0, .093, .52), hull)
    spool.rod((-.304, .093, .52), (.304, .093, .52), .166, COPPER, 12)
    for i in range(8):
        spool.band((-.24 + i*.069, .093, .52), X, .193, .04, .046, GOLD, 12)
    for s in (-1, 1):
        spool.rod((s*.292, .093, .52), (s*.355, .093, .52), .231, GUN, 12)
        spool.box((s*.358, .093, .52), (.03, .097, .365), MINT, .01)
    issue("ihla", (-6, -2, 1.47))


def heron():
    """A narrow airborne water hammer with folding landing skids."""
    hull = Piece("Volavka")
    hull.shell('Z', [
        (-.795, 0, .01, .42, .48, .097), (-.38, 0, .02, .82, .91, .17),
        (.17, 0, .041, .87, .975, .224), (.625, 0, .162, .61, .65, .159)], DARK)
    hull.shell('Z', [
        (.078, 0, .021, .89, .99, .188), (.286, 0, .12, .92, .984, .18),
        (.574, 0, .171, .713, .765, .184), (.66, 0, .19, .477, .592, .114)], ALARM)
    optic(hull, "Heron", (0, -.532, -.028), .263)
    hull.box((0, -.459, .191), (.729, .193, .089), WHITE, .027)
    mortar = Piece("Hammer", (0, .188, .48), hull)
    mortar.rod((0, .188, .397), (0, .188, 1.11), .208, GUM, 12)
    mortar.rod((0, .188, .93), (0, .188, 1.33), .26, TIN, 12, .228, .021)
    for j in range(4):
        mortar.band((0, .188, .704 + .069*j), Z, .231, .033, .035, ROSE, 12)
    mortar.band((0, .188, 1.361), Z, .277, .098, .149, ALARM, 12)
    mortar.rod((0, .188, 1.322), (0, .188, 1.352), .167, INK, 12)
    for i in range(2):
        s = 2*i - 1
        p = Vector((s*.782, .119, .337))
        hull.box((s*.43, .14, .167), (.23, .671, .492), PAPER, .068)
        hull.rod((s*.341, -.098, .23), p, .119, STEEL, 8)
        hull.rod((s*.343, .371, -.146), p, .083, TIN, 8)
        propeller(hull, f"HeronFan{i}", p, .407, 5)
        for j in range(3):
            hull.box((s*.546, .01 + j*.121, .169), (.016, .05, .264), INK, rot=tilt(x=-19))
        root = Vector((s*.293, .134, -.498))
        knee = Vector((s*.724, .242, -.769))
        foot = Vector((s*.657, -.286, -1.071))
        skid = Piece(f"Skid{i}", root, hull)
        skid.rod(root, knee, .117, TIN, 8, .079)
        skid.rod(root + Z*.15, knee + Z*.08, .045, ALARM, 8)
        skid.rod(knee - X*.081, knee + X*.072, .124, ALARM, 10)
        skid.rod(knee, foot, .099, GUN, 8, .071)
        skid.rod(foot, foot - Y*.34 + Z*.161, .063, WHITE, 8, .044)
        skid.box(foot, (.172, .244, .14), BRASS, .036)
    issue("volavka", (-2.47, -2, 1.68))


def lock_keeper():
    """Rotating mechanical iris, two independent arms and flywheel banks."""
    hull = Piece("Stavidlo")
    hull.shell('Y', [
        (-1.24, 0, -.05, 2.26, 2.32, .563), (-.74, 0, .018, 3.28, 2.79, .559),
        (.71, 0, 0, 3.19, 2.38, .68), (1.598, 0, .32, 1.67, 1.51, .316)], DARK)
    hull.rod((0, .47, 0), (0, -1.29, 0), 1.194, OCEAN, 24, 1.293, .083)
    hull.band((0, -1.332, 0), Y, 1.378, .221, .347, PAPER)
    hull.band((0, -1.497, 0), Y, 1.382, .108, .078, COPPER)
    hull.band((0, -1.326, 0), Y, 1.124, .229, .164, INK)
    optic(hull, "Flood", (0, -1.398, 0), .718)
    iris = Piece("Iris", (0, -1.566, 0), hull)
    for i in range(12):
        mat = spin(i*tau/12, Y)
        p = Vector((0, -1.563, 0)) + mat @ (Z*1.026)
        iris.box(p, (.417, .194, .271), STEEL, .044, mat @ tilt(y=15))
        iris.box(p - Y*.104, (.227, .066, .096), FLARE if i%3==0 else RED, .016, mat)
        hull.rod(mat @ (Z*1.617) - Y*.442, mat @ (Z*1.579) - Y*1.131, .091, TIN, 8)
        hull.box(mat @ (Z*1.588) - Y*.917, (.327, .587, .299), OCHRE, .056, mat)
    for i in range(2):
        s = 2*i - 1
        hull.shell("Z", [
            (-.63, s*1.649, .034, .72, 1.742, .217),
            (.538, s*1.72, .138, .91, 1.892, .277),
            (1.493, s*1.582, .32, .711, 1.272, .238)], STEEL)
        hull.box((s*1.728, .162, .461), (.878, 2.086, .591), GOLD, .133)
        hull.box((s*1.713, -.931, .478), (.591, .134, .198), FLARE, .034)
        hull.rod((s*1.372, .228, .711), (s*2.554, .283, 1.014), .228, GUN, 12)
        hull.rod((s*1.277, 1.176, .623), (s*2.62, .32, 1.001), .148, TIN, 10)
        propeller(hull, f"FloodFan{i}", (s*2.721, .299, 1.123), .991, 8)
        hull.rod((s*1.634, .48, 1.31), (s*1.744, .586, 2.13), .141, OCHRE, 10, .101)
        hull.rod((s*1.744, .586, 2.13), (s*1.768, .613, 2.31), .135, WHITE, 10)
        hull.rod((s*1.775, .613, 2.312), (s*1.789, .624, 2.448), .127, ALARM, 10)
        for j in range(5):
            hull.box((s*1.745, -.861, .866 + j*.111), (.48, .271, .05), INK)
        arm = Piece(f"Rudder{i}", (s*1.281, .223, -.627), hull)
        elbow = Vector((s*2.221, .29, -1.061))
        arm.rod(arm.center, elbow, .296, STEEL, 12, .214, .021)
        arm.rod(arm.center - Y*.31, elbow - Y*.336, .116, TIN, 10)
        arm.rod(elbow - Y*.431, elbow + Y*.431, .399, BRASS, 12, bevel=.057)
        arm.rod(elbow - Y*.476, elbow - Y*.42, .282, INK, 12)
        arm.box((s*2.23, .03, -1.288), (.844, .911, .556), GUN, .098)
        for j in range(2):
            p = Vector((s*(2.047 + .403*j), -.934, -1.302))
            arm.rod(p, p + Y*1.188, .224, OCHRE, 12, .187)
            arm.band(p, Y, .231, .075, .163, TIN, 12)
            arm.rod(p - Y*.055, p, .152, GUM, 12)
            arm.rod(p - Y*.059, p - Y*.04, .091, FLARE, 12)
        arm.rod((s*2.221, .31, -1.316), (s*1.616, .524, -1.779), .229, TIN, 10, .151)
        arm.box((s*1.589, .414, -1.751), (.697, .84, .322), ALARM, .069, tilt(y=-s*17))
    issue("stavidlo", (3.647, 2, 2.7))


def lantern():
    """A self-propelled rescue light carrying a warm lamp and two flotation bags."""
    hull = Piece("Lucerna")
    hull.shell("Y", [
        (-.643, 0, -.021, .296, .267, .066), (-.31, 0, -.049, .761, .357, .099),
        (.367, 0, -.055, .761, .357, .096), (.537, 0, -.054, .531, .296, .071)], GOLD)
    hull.box((0, 0, .123), (.592, .773, .101), INK, .032)
    hull.rod((0, -.149, .156), (0, -.149, .229), .222, PAPER, 12)
    hull.rod((0, -.149, .224), (0, -.149, .407), .171, LAGOON, 12, .14)
    lamp = Piece("Lamp", (0, -.149, .356), hull)
    lamp.rod((0, -.149, .246), (0, -.149, .436), .145, FLARE, 14, .131)
    lamp.box((0, -.159, .441), (.31, .307, .067), PAPER, .024)
    lamp.box((0, -.329, .329), (.119, .098, .12), FOAM, .019)
    hull.rod((0, .262, .157), (0, .262, .739), .019, GUN, 8)
    hull.box((.126, .262, .649), (.229, .059, .131), RED)
    hull.box((.117, .262, .649), (.049, .069, .133), PAPER)
    for i in range(2):
        s = 2*i - 1
        hull.rod((s*.387, -.474, -.121), (s*.387, .433, -.121), .131, OCHRE, 12, .136, .049)
        for y in (-.299, .296):
            hull.band((s*.387, y, -.121), Y, .14, .061, .104, WHITE, 12)
        hull.rod((s*.263, .242, 0), (s*.608, -.034, .077), .046, INK, 8)
        propeller(hull, f"LampFan{i}", (s*.62, -.016, .073), .239, 5)
    issue("lucerna", (1.198, -3.72, .67))


def surveyor():
    """Adult surveyor in a flotation coat. Wrist and shoulder have separate pivots."""
    suit = Piece("Surveyor")
    suit.shell('Z', [(.792, 0, .013, .303, .20, .033), (.929, 0, 0, .338, .246, .041),
                     (1.317, 0, -.034, .43, .272, .067), (1.42, 0, -.034, .326, .202, .044)], DARK)
    suit.shell('Z', [(.993, 0, -.022, .374, .31, .06), (1.32, 0, -.053, .466, .374, .065),
                     (1.42, 0, -.046, .372, .266, .044)], OCHRE)
    suit.box((0, -.213, 1.17), (.037, .081, .36), INK, .009)
    for i in range(2):
        s = 2*i - 1
        knee = Vector((s*.139, -.059, .469))
        foot = Vector((s*.155, .024*i, .134))
        suit.rod((s*.092, .021, .841), knee, .112, DARK, 8, .086)
        suit.rod(knee, foot, .089, GUN, 8, .069)
        suit.rod(foot, foot + Z*.145, .081, INK, 8)
        suit.box(foot - Y*.047 - Z*.061, (.171, .273, .128), INK, .021)
        suit.box(foot - Y*.047 - Z*.116, (.172, .273, .035), GUM, .01)
        suit.box((s*.126, -.228, 1.287), (.096, .041, .16), FLARE, .01)
        suit.box((s*.116, -.194, 1.087), (.129, .044, .078), BRASS, .009)
    suit.box((0, .118, 1.25), (.29, .093, .289), PAPER, .037)
    left = Vector((.239, -.021, 1.322))
    elbow = Vector((.289, -.06, 1.03))
    suit.rod(left, elbow, .079, OCHRE, 10, .061)
    suit.rod(elbow, (.147, -.266, 1.123), .073, DARK, 10, .063)
    suit.box((.126, -.262, 1.14), (.103, .134, .116), GUM, .035)
    suit.box((.087, -.278, 1.195), (.109, .069, .159), INK, .015)
    suit.rod((.087, -.278, 1.265), (.087, -.278, 1.383), .01, INK, 6)
    anchor = Vector((-.198, -.035, 1.335))
    bend = Vector((-.396, -.083, 1.515))
    wrist = Vector((-.464, -.109, 1.739))
    arm = Piece("Sleeve", anchor, suit)
    arm.rod(anchor, bend, .091, OCHRE, 10, .076, .019)
    arm.rod(bend, wrist, .077, DARK, 10, .058)
    arm.rod(bend.lerp(wrist, .31), bend.lerp(wrist, .52), .076, FLARE, 10)
    glove = Piece("Glove", wrist, arm)
    glove.box(wrist + Z*.079, (.108, .083, .169), INK, .026, tilt(y=-9))
    glove.box(wrist + Vector((.046,-.024,.059)), (.055, .061, .082), GUN, .013)
    head = Piece("Helmet", (0, -.038, 1.463), suit)
    head.rod((0, -.043, 1.324), (0, -.043, 1.55), .104, DARK, 10)
    head.rod((0, -.043, 1.475), (0, -.043, 1.695), .127, GUM, 12, .142, .028)
    head.box((0, -.193, 1.573), (.244, .067, .099), OCEAN, .021)
    head.box((0, -.227, 1.594), (.166, .014, .014), FOAM)
    head.rod((0, -.043, 1.646), (0, -.043, 1.77), .166, WHITE, 14, .109, .019)
    head.rod((0, -.07, 1.637), (0, -.07, 1.672), .191, GOLD, 14)
    issue("merac", (-1.88, 2.92, 0))


def launch():
    """Workshop launch, carried home on the siren route with all tapes."""
    raft = Piece("Cln")
    raft.shell("Y", [(-1.847,0,.382,.312,.356,.073),(-1.114,0,.25,1.614,.622,.14),
                      (.536,0,.214,1.846,.634,.161),(1.43,0,.168,1.57,.571,.116)], OCEAN)
    raft.box((0, .078, .481), (1.327, 2.42, .167), GUN, .06)
    for s in (-1,1):
        for z in (-.69,.67):
            raft.rod((s*.764,z-.527,.456),(s*.764,z+.535,.456),.163, OCHRE,12)
            raft.band((s*.764,z,.456),Y,.177,.058,.13,WHITE,12)
        raft.rod((s*.747,-1.147,.459),(s*.051,-1.729,.529),.164,OCHRE,12,.139)
        raft.rod((s*.648,.21,.492),(s*.648,.21,.973),.032,TIN,8)
        raft.rod((s*.648,.21,.973),(s*.648,.983,.973),.032,TIN,8)
    raft.box((0,-.389,.66),(1.25,.285,.19),PAPER,.032)
    raft.box((0,.456,.616),(1.25,.261,.167),PAPER,.032)
    raft.box((0,1.47,.647),(.356,.347,.514),INK,.069)
    raft.box((0,1.49,.855),(.319,.374,.121),RED,.039)
    raft.rod((-.548,.59,.489),(-.548,.59,1.417),.033,TIN,8)
    raft.rod((-.548,.59,1.41),(-.548,.59,1.516),.068,FLARE,8)
    issue("cln", (-6.14, 3.78, .82))


if __name__ == "__main__":
    welder()
    heron()
    lock_keeper()
    lantern()
    surveyor()
    launch()
    library = OUT / "NocnaSmena.blend"
    assert not library.exists(), library
    bpy.data.libraries.write(str(library), {SCENE}, path_remap='NONE', fake_user=True, compress=False)
    raw = library.read_bytes()
    assert raw.startswith(b"BLENDER") and b":\\Users\\" not in raw and b":/Users/" not in raw
    print("PRIEHRADA night shift", len(SCENE.objects), "parts", len(raw), "bytes")
