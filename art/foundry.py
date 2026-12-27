"""Generate all moving models for Priehrada in a fresh Blender background session.

blender --background --factory-startup --disable-autoexec --python-exit-code 1 \
    --python art/foundry.py -- /path/to/empty/output
Each rigid part has a local mechanical pivot. Sizes in metres. +Y follows the
bore on the hand tool. The approach side of each machine faces -Y.
"""

from math import cos, sin, tau, pi, radians
from pathlib import Path
import bpy
import sys
import json
import struct
from mathutils import Vector, Matrix, Euler


OUT = Path(sys.argv[sys.argv.index("--") + 1]).resolve()
OUT.mkdir(parents=True, exist_ok=True)
bpy.ops.object.select_all(action="DESELECT")
SCENE = bpy.data.scenes.new("Brezová")
bpy.context.window.scene = SCENE
SCENE.unit_settings.system = "METRIC"
SCENE.display.shading.color_type = "VERTEX"
SCENE.display.shading.light = "STUDIO"
STOCK = []
X, Y, Z = Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))
INK, GUM, GUN, STEEL, TIN = "101d2c", "1a2934", "344756", "597687", "a6bcc2"
PAPER, WHITE, SAND = "f1dec0", "fff5dc", "c4a982"
BRASS, GOLD, COPPER = "da7938", "ffb42c", "a84b28"
OCHRE, CARMINE, RED = "f45a22", "912b30", "e03128"
OCEAN, LAGOON, FOAM = "14606c", "16b7ab", "95ffea"
EYE, FLARE = "ff4b32", "fff082"


def spin(angle, axis):
    return Matrix.Rotation(angle, 3, axis)


def tilt(x=0, y=0, z=0):
    return Euler(tuple(map(radians, (x, y, z)))).to_matrix()


def plane(normal):
    n = Vector(normal).normalized()
    u = n.orthogonal().normalized()
    return u, n.cross(u)


def orbit(u, v, t):
    return u * cos(t) + v * sin(t)


def colour(hex_code):
    return tuple(int(hex_code[j:j + 2], 16) / 255 for j in (0, 2, 4)) + (1.0,)


class Piece:
    def __init__(self, label, center=(0, 0, 0), parent=None):
        self.label = label
        self.center = Vector(center)
        self.parent = parent
        self.verts = []
        self.faces = []
        self.tint = []
        STOCK.append(self)

    def mesh(self, points, faces, ink):
        base = len(self.verts)
        self.verts.extend(Vector(p) - self.center for p in points)
        self.faces.extend(tuple(base + i for i in face) for face in faces)
        if isinstance(ink, str):
            self.tint.extend([ink] * len(faces))
        else:
            assert len(ink) == len(faces)
            self.tint.extend(ink)

    def loft(self, loops, ink, cap=True, closed=False):
        count = len(loops[0])
        assert all(len(loop) == count for loop in loops)
        faces = []
        for i in range(len(loops) if closed else len(loops) - 1):
            j = (i + 1) % len(loops)
            for a in range(count):
                b = (a + 1) % count
                faces.append((i*count+a, i*count+b, j*count+b, j*count+a))
        if cap:
            faces += [tuple(reversed(range(count))), tuple(range((len(loops)-1)*count, len(loops)*count))]
        self.mesh([p for loop in loops for p in loop], faces, ink)

    def box(self, pos, size, ink=GUN, bevel=0, rot=None):
        u, v, w = (X, Y, Z) if rot is None else (rot @ X, rot @ Y, rot @ Z)
        a, b, h = Vector(size) / 2
        d = min(bevel, a * .72, b * .72, h * .72)
        def ring(z, trim):
            i, j = a - trim, b - trim
            r = max(.08 * d, d - trim * .55)
            corners = [(-i,-j), (i,-j), (i,j), (-i,j)] if not d else [
                (-i+r,-j), (i-r,-j), (i,-j+r), (i,j-r),
                (i-r,j), (-i+r,j), (-i,j-r), (-i,-j+r)]
            return [Vector(pos) + x*u + y*v + z*w for x,y in corners]
        layers = [ring(-h, 0), ring(h, 0)] if d == 0 else [
            ring(-h, d), ring(-h+d, 0), ring(h-d, 0), ring(h, d)]
        self.loft(layers, ink)

    def shell(self, axis, profiles, ink=GUN):
        # Eight-sided housings with changing width, offset and corner cut.
        u,v,w = (X,-Z,Y) if axis == 'Y' else (X,Y,Z)
        rings = []
        for along, off, up, width, height, bevel in profiles:
            a,b,d = width/2, height/2, bevel
            corners = [(-a+d,-b), (a-d,-b), (a,-b+d), (a,b-d),
                       (a-d,b), (-a+d,b), (-a,b-d), (-a,-b+d)]
            hub = w * along + u * off + (Z if axis == 'Y' else Y) * up
            rings.append([hub + x*u + y*v for x,y in corners])
        self.loft(rings, ink)

    def rod(self, start, end, r, ink=GUN, n=10, tip=None, bevel=0):
        a,b = Vector(start), Vector(end)
        w = (b-a).normalized()
        u,v = plane(w)
        tip = r if tip is None else tip
        d = min(r*.65, tip*.65, bevel, (a-b).length*.42)
        ends = [(a,r), (b,tip)] if not d else [(a,r-d), (a+d*w,r), (b-d*w,tip), (b,tip-d)]
        self.loft([[p+rad*orbit(u,v,tau*i/n) for i in range(n)] for p,rad in ends], ink)

    def band(self, pos, axis, r, width, depth, ink, n=24):
        u,v = plane(axis)
        p,w = Vector(pos), Vector(axis).normalized() * (depth/2)
        sections = [(p-w,r), (p+w,r), (p+w,r-width), (p-w,r-width)]
        self.loft([[center+rad*orbit(u,v,tau*i/n) for i in range(n)] for center,rad in sections],
                  ink, cap=False, closed=True)

    def cable(self, points, radius, ink=GUM, n=7):
        points = list(map(Vector, points))
        for a,b in zip(points, points[1:]):
            w = (b-a).normalized() * radius * .42
            self.rod(a-w,b+w,radius,ink,n)

    def build(self, collection):
        data = bpy.data.meshes.new(self.label + " · shell")
        data.from_pydata(self.verts, [], self.faces)
        assert not data.validate(verbose=True), self.label
        data.update()
        attr = data.color_attributes.new(name="Finish", type="BYTE_COLOR", domain="CORNER")
        for face, ink in zip(data.polygons, self.tint, strict=True):
            dose = colour(ink)
            for idx in face.loop_indices:
                attr.data[idx].color_srgb = dose
        data.color_attributes.active_color_index = 0
        data.color_attributes.render_color_index = 0
        self.obj = bpy.data.objects.new(self.label, data)
        collection.objects.link(self.obj)
        if self.parent is not None:
            self.obj.parent = self.parent.obj
        self.obj.location = self.center - (self.parent.center if self.parent else Vector((0,0,0)))


def issue(name, station):
    dest = OUT / (name + ".glb")
    assert not dest.exists(), dest
    collection = bpy.data.collections.new(name)
    SCENE.collection.children.link(collection)
    for part in STOCK:
        part.build(collection)
    bpy.context.view_layer.update()
    for obj in SCENE.objects:
        obj.select_set(obj in [p.obj for p in STOCK])
    bpy.context.view_layer.objects.active = STOCK[0].obj
    result = bpy.ops.export_scene.gltf(
        filepath=str(dest), export_format='GLB', use_selection=True, use_active_scene=True,
        export_animations=False, export_materials='NONE', export_vertex_color='ACTIVE',
        export_all_vertex_colors=True, export_normals=True, export_yup=True,
        export_cameras=False, export_lights=False, export_texcoords=False)
    assert 'FINISHED' in result
    payload = dest.read_bytes()
    assert payload[:4] == b"glTF" and len(payload) == struct.unpack_from("<I", payload, 8)[0]
    doc = json.loads(payload[20:20+struct.unpack_from("<I",payload,12)[0]])
    assert not any("uri" in d for d in doc["buffers"])
    assert len(doc["meshes"]) == len(STOCK)
    triangles = 0
    for m in doc["meshes"]:
        assert len(m["primitives"]) == 1
        primitive = m["primitives"][0]
        assert "COLOR_0" in primitive["attributes"] and "NORMAL" in primitive["attributes"]
        triangles += doc["accessors"][primitive["indices"]]["count"] // 3
    for part in STOCK:
        if part.parent is None:
            part.obj.location += Vector(station)
    print("PRIEHRADA model", name, len(STOCK), "pivots", triangles, "triangles", len(payload), "bytes")
    STOCK.clear()

def inductor():
    frame = Piece("Induktor")
    # Rectifier: offset layered receiver and rubber end stop.
    frame.shell('Y', [
        (.305,0,-.015,.15,.13,.022), (.36,0,-.016,.215,.185,.032),
        (.57,0,-.016,.218,.19,.033), (.65,0,-.016,.197,.16,.03),
        (.83,0,-.02,.16,.132,.022)], INK)
    frame.shell('Y', [
        (.325,0,-.015,.158,.136,.021), (.37,0,-.012,.227,.195,.037),
        (.51,0,-.01,.227,.195,.032), (.566,0,-.01,.202,.176,.027)], PAPER)
    frame.shell('Y', [
        (.377,0,-.012,.23,.198,.035), (.407,0,-.012,.23,.198,.035)], OCHRE)
    for i in range(3):
        frame.box((0,.456+.022*i,.087),(.083,.012,.005), GUN, .001)
    frame.box((-.075,.445,.069),(.068,.095,.013), BRASS,.005,tilt(y=-34))
    frame.box((-.082,.445,.075),(.05,.07,.004), GUM,.001,tilt(y=-34))
    for k in range(3):
        frame.box((-.084,.419+k*.022,.078),(.032,.01,.004),FOAM if k!=1 else LAGOON,0,tilt(y=-34))
    frame.rod((0,.302,-.012),(0,.35,-.012),.086,GUN,24,bevel=.004)
    frame.band((0,.297,-.012),Y,.078,.01,.014, BRASS,32)
    frame.band((0,.295,-.012),Y,.069,.004,.012, TIN,32)
    frame.rod((0,.29,-.012),(0,.294,-.012),.065,INK,32)
    # Live analog pressure gauge, readable from the service position.
    for i in range(17):
        angle = radians(130 - i*16.25)
        p = Vector((0,.287,-.012)) + spin(angle,Y) @ (Z*.052)
        frame.box(p,(.003 if i%4 else .005,.002,.009 if i%4 else .014),FOAM if i<12 else GOLD if i<15 else EYE,0,spin(angle,Y))
    dial = Piece("Dial",(0,.284,-.012),frame)
    dial.box((0,.284,.004),(.006,.003,.055),EYE,.001)
    dial.rod((0,.279,-.012),(0,.29,-.012),.008,PAPER,10)
    frame.box((0,.516,.105),(.115,.19,.029),INK,.01)
    frame.box((0,.516,.119),(.068,.16,.009),GUN,.003)
    frame.box((0,.516,.124),(.025,.146,.003),LAGOON)
    frame.box((0,.446,.126),(.031,.01,.003),FOAM)
    for i in range(2):
        s = 2*i-1
        frame.box((s*.049,.574,.132),(.023,.078,.054),GUM,.004,tilt(x=-12))
        frame.box((s*.049,.542,.141),(.014,.007,.018),FLARE,.002)
        frame.box((s*.086,.674,-.009),(.079,.24,.14),GUN,.015)
        frame.box((s*.099,.674,-.009),(.073,.193,.147),OCHRE,.014)
        for k in range(4):
            frame.box((s*.135,.627+.029*k,-.004),(.008,.015,.089),INK,.002,tilt(x=-16))
        for y in (.402,.505,.61,.739):
            frame.rod((s*.091,y,-.021),(s*(.14 if y>.56 else .118),y,-.021),.009,TIN,6)
        frame.cable([(s*.093,.48,.012),(s*.133,.5,.005),(s*.151,.567,-.009),(s*.16,.708,-.029),(s*.119,.82,-.008),(s*.085,.87,.002)],.013,INK)
        frame.cable([(s*.091,.501,.03),(s*.131,.52,.021),(s*.144,.56,.018),(s*.16,.67,.011),(s*.139,.739,.018),(s*.109,.78,.02)],.007,BRASS)
    frame.rod((0,.568,.021),(0,1.013,.021),.08,GUN,16)
    frame.rod((0,.594,.021),(0,.834,.021),.088,LAGOON,18)
    rotor = Piece("Armature",(0,.704,.021),frame)
    for idx in range(7):
        y = .604+idx*.035
        rotor.band((0,y,.021),Y,.099,.011,.016,COPPER if idx%2 else BRASS,20)
    for idx in range(4):
        r = spin(idx*pi/2,Y)
        rotor.box(Vector((0,.716,.021))+r@(Z*.102), (.021,.216,.013),GUM,.002,r)
    collar = Piece("Collar",(0,.914,.021),frame)
    for y,r,t,ink in [(.833,.101,.031,INK),(.86,.111,.023,PAPER),(.885,.113,.031,OCHRE),
                      (.925,.11,.053,PAPER),(.963,.094,.022,INK),(.99,.09,.028,TIN),
                      (1.012,.093,.017,INK),(1.028,.084,.013,FOAM)]:
        collar.rod((0,y-t/2,.021),(0,y+t/2,.021),r,ink,18,bevel=.005)
    for i in range(2):
        s=2*i-1
        wing = Piece("Fin"+str(i),(s*.099,.77,.038),frame)
        wing.box((s*.119,.9,.049),(.058,.258,.081),GUN,.012)
        wing.box((s*.119,.923,.077),(.061,.222,.047),PAPER,.009)
        wing.box((s*.119,1.021,.067),(.062,.04,.09),OCHRE,.007)
        wing.box((s*.119,.925,.101),(.027,.164,.005),LAGOON,.002)
        wing.box((s*.119,.881,.105),(.012,.065,.004),FOAM)
    frame.box((0,.43,-.173),(.094,.089,.215),GUM,.012,tilt(x=-16))
    frame.box((0,.727,-.12),(.123,.14,.12),GUN,.015)
    # Waterproof glove and the cuff of a two-tone dry suit.
    left = Piece("Grip",(-.06,.723,-.111),frame)
    a = Vector((-.69,.222,-.301))
    b = Vector((-.136,.686,-.155))
    d = (b-a).normalized()
    for lo,hi,r,k,ink in [(0,.76,.14,.096,OCHRE),(.37,.44,.126,.118,PAPER),(.45,.477,.121,.121,INK),
                           (.65,.733,.115,.104,CARMINE),(.725,.824,.106,.094,OCHRE),
                           (.812,.96,.092,.073,INK),(.87,.916,.094,.09,TIN),(.93,1,.079,.062,GUM)]:
        left.rod(a.lerp(b,lo),a.lerp(b,hi),r,ink,12,k,.009)
    left.box((-.112,.669,-.159),(.137,.142,.112),GUM,.027,tilt(y=-18,z=19))
    left.box((-.082,.745,-.151),(.133,.151,.093),GUM,.022)
    for k in range(4):
        x = -.102+k*.033
        left.box((x,.797,-.126),(.03,.052,.095),INK,.009,tilt(x=-18))
        left.box((x,.803,-.105),(.027,.04,.038),STEEL,.007)
    left.box((-.154,.705,-.109),(.061,.129,.072),INK,.018,tilt(x=14,z=-21))
    left.box((-.164,.699,-.085),(.034,.076,.032),STEEL,.01,tilt(x=17,z=-21))
    frame.rod((.22,.19,-.25),(.05,.392,-.185),.12,GUM,10,.082,.01)
    for k in range(3):
        frame.box((-.026,.399,-.144-k*.032),(.104,.082,.033),GUN,.01,tilt(y=10))
    issue("induktor",(0,-2,1.7))

def optic(body, name, center, r):
    p = Vector(center)
    body.rod(p+Y*r*.1,p+Y*r*.51,r*1.15,INK,18,r*1.28,r*.084)
    body.band(p,Y,r*1.05,r*.17,r*.24,STEEL,18)
    body.rod(p-Y*.09*r,p+Y*.1*r,r*.91,CARMINE,18)
    lens = Piece(name+"Eye",p,body)
    lens.rod(p-Y*.18*r,p+Y*.05*r,r*.72,RED,16,r*.85)
    lens.rod(p-Y*.24*r,p-Y*.18*r,r*.52,FLARE,16,r*.63)
    lens.rod(p-Y*.256*r,p-Y*.22*r,r*.27,WHITE,12)
    return lens


def propeller(body, name, center, radius, blades=6, axis=Z):
    hub = Vector(center)
    u,v = plane(axis)
    body.band(hub,axis,radius,.14*radius,.42*radius,INK,18)
    body.band(hub+axis*.1*radius,axis,1.02*radius,.15*radius,.14*radius,OCHRE,18)
    body.band(hub-axis*.19*radius,axis,.99*radius,.14*radius,.09*radius,TIN,18)
    body.rod(hub-axis*.19*radius,hub+axis*.23*radius,.24*radius,STEEL,10,.16*radius,.04*radius)
    rotor = Piece(name,hub,body)
    basis = Matrix((u,v,axis)).transposed()
    for i in range(blades):
        mat=spin(tau*i/blades,axis) @ basis
        rotor.box(hub + mat @ (X * radius*.46),Vector((.76,.18,.044))*radius,TIN,0,mat @ tilt(x=18,z=-10))


def skimmer():
    body = Piece("Vazka")
    body.shell('Y', [
        (-.437,0,-.015,.52,.33,.079),(-.289,0,0,.81,.56,.11),
        (.16,0,0,.782,.57,.125),(.54,0,.1,.414,.324,.08)],GUN)
    body.shell('Y', [
        (-.44,0,.13,.551,.189,.051),(-.299,0,.198,.84,.231,.065),
        (.149,0,.198,.848,.241,.077),(.456,0,.199,.506,.214,.06)],OCHRE)
    optic(body,"Scout",(0,-.504,-.052),.204)
    body.box((0,-.088,.317),(.144,.604,.03),PAPER,.009)
    for k in range(4):
        body.box((0,.091+k*.07,.331),(.233,.04,.019),GUM)
    for i in range(2):
        s=2*i-1
        body.box((s*.371,-.005,-.047),(.149,.506,.31),PAPER,.04)
        body.rod((s*.29,.21,.03),(s*.768,.008,.079),.078,INK,10)
        body.rod((s*.27,-.23,-.025),(s*.769,-.061,.069),.065,STEEL,10)
        body.cable([(s*.21,-.202,-.16),(s*.411,-.41,-.253),(s*.358,.161,-.282),(s*.22,.349,-.091)],.03,INK)
        body.box((s*.352,-.29,-.019),(.092,.077,.096),FLARE,.015)
        propeller(body,"VazkaFan"+str(i),(s*.846,0,.103),.374)
        body.rod((s*.231,.318,.142),(s*.32,.689,.47),.019,INK,6,.01)
        body.rod((s*.316,.672,.45),(s*.336,.714,.493),.026,RED,8)
    issue("vazka",(-4,0,1.5))


def diver():
    body=Piece("Raja")
    body.shell('Y', [
        (-.822,0,-.151,.18,.242,.062),(-.347,0,-.045,.682,.477,.094),
        (.089,0,.043,.868,.602,.16),(.544,0,.084,.524,.456,.125)],INK)
    body.shell('Y', [
        (-.81,0,.011,.141,.196,.043),(-.218,0,.11,.73,.318,.094),
        (.232,0,.164,.761,.371,.12),(.464,0,.165,.403,.226,.069)],RED)
    optic(body,"Raja",(0,-.493,-.067),.185)
    for i in range(2):
        s=2*i-1
        fin=Piece("RajaWing"+str(i),(s*.3,0,.06),body)
        fin.shell('Y',[
            (-.496,s*.34,-.03,.22,.11,.034),(.117,s*.554,.047,.782,.215,.062),
            (.573,s*.892,.102,1.028,.138,.045),(.91,s*1.207,.182,.391,.094,.03)],CARMINE)
        fin.shell('Y',[
            (-.47,s*.387,.021,.167,.095,.03),(.138,s*.678,.126,.683,.161,.044),
            (.654,s*1.08,.181,.686,.108,.043),(.795,s*1.244,.228,.32,.074,.022)],OCHRE)
        for k in range(3):
            fin.box((s*(.65+k*.156),.153+k*.128,.213+k*.016),(.077,.362,.024),PAPER if k else GUM,0,tilt(x=7,z=-s*24))
        fin.rod((s*.42,-.752,-.123),(s*.694,.343,-.075),.029,INK,10,.154)
        fin.rod((s*.42,-.752,-.123),(s*.433,-.612,-.117),.021,FLARE,8,.047)
        fin.box((s*1.19,.686,.25),(.054,.51,.22),GUN,.018,tilt(x=25,y=s*27))
        propeller(body,"RajaFan"+str(i),(s*.259,.544,.019),.249,5,Y)
    body.rod((0,-.2,.27),(0,.393,.617),.08,GUN,8,.025)
    issue("raja",(0,0,1.7))


def crab():
    body=Piece("Rak")
    body.shell('Y',[
        (-.47,0,.017,1.012,.979,.176),(-.175,0,.042,1.428,1.248,.242),
        (.298,0,.03,1.424,1.17,.199),(.671,0,.022,.91,.878,.15)],GUN)
    body.shell('Y',[
        (-.53,0,.409,1.134,.31,.06),(-.24,0,.544,1.566,.369,.09),
        (.317,0,.552,1.565,.322,.111),(.574,0,.416,1.108,.286,.063)],OCHRE)
    body.box((0,-.14,.704),(.321,.734,.081),PAPER,.022)
    body.rod((0,0,-.536),(0,0,-.871),.431,INK,16,.339,.05)
    body.band((0,0,-.764),Z,.469,.179,.093,EYE,18)
    optic(body,"Rak",(0,-.564,-.05),.299)
    for i in range(2):
        s=2*i-1
        body.rod((s*.48,.176,.041),(s*.981,.189,-.062),.224,INK,12)
        body.box((s*.984,.17,-.036),(.533,.833,.736),GUN,.099)
        body.box((s*.993,.257,.231),(.556,.702,.439),PAPER,.092)
        body.box((s*.991,.281,.38),(.575,.316,.171),CARMINE,.04)
        body.rod((s*.992,-.539,-.073),(s*.992,.053,-.073),.277,INK,14,.315,.046)
        body.band((s*.992,-.431,-.073),Y,.288,.062,.1,TIN,16)
        body.rod((s*.992,-.55,-.073),(s*.992,-.53,-.073),.209,RED,14)
        body.rod((s*.992,-.57,-.073),(s*.992,-.55,-.073),.111,FLARE,14)
        propeller(body,"RakFan"+str(i),(s*.979,.453,-.537),.381,6)
        body.cable([(s*.342,.41,.243),(s*.473,.804,.062),(s*.91,.866,-.14),(s*1.112,.452,-.211)],.049,BRASS)
        jaw=Piece("RakShield"+str(i),(s*.687,-.737,-.012),body)
        jaw.box((s*.487,-.728,-.012),(.67,.221,1.297),INK,.07,tilt(y=s*10,z=s*17))
        jaw.box((s*.478,-.814,.012),(.614,.168,1.177),OCHRE,.059,tilt(y=s*10,z=s*17))
        jaw.box((s*.48,-.914,.011),(.601,.036,.204),PAPER,.011,tilt(y=s*10,z=s*17))
        for k in range(3):
            jaw.box((s*(.371+.028*k),-.968,-.392+.142*k),(.277,.03,.067),GUM,.007,tilt(y=s*10,z=s*17))
    issue("rak",(4,0,1.7))


def carousel():
    body=Piece("Karusel")
    body.rod((0,-.65,0),(0,1.076,0),1.685,INK,24,1.391,.12)
    body.rod((0,-.947,0),(0,-.551,0),1.28,GUN,24,1.624,.058)
    body.band((0,-.814,0),Y,1.489,.232,.183,BRASS,24)
    body.band((0,-.964,0),Y,.989,.164,.157,STEEL,24)
    optic(body,"King",(0,-1.167,0),.737)
    crown = Piece("Crown",(0,0,0),body)
    crown.band((0,-.517,0),Y,1.858,.26,.634,RED,28)
    crown.band((0,-.86,0),Y,1.918,.153,.142,TIN,28)
    for i in range(12):
        mat=spin(tau*i/12,Y)
        p=mat @ Z
        crown.box(p*1.76-Y*.24,(.618,1.629,.45),PAPER if i%3==0 else OCHRE,.093,mat)
        crown.box(p*1.76-Y*1.053,(.468,.171,.196),INK,.041,mat)
        crown.box(p*1.76-Y*1.14,(.238,.057,.127),FLARE,.013,mat)
        crown.box(p*1.97-Y*.099,(.182,1.168,.112),CARMINE,.021,mat)
    for i in range(2):
        s = 2*i - 1
        body.rod((s*.67,.69,.19),(s*2.7,.58,.01),.611,GUN,12,.439,.053)
        body.cable([(s*.816,.977,.193),(s*1.028,1.371,-.494),(s*2.595,1.356,-.925),(s*2.672,.317,-.399)],.139,INK,9)
        arm=Piece("Claw"+str(i),(s*2.626,.44,-.017),body)
        arm.box((s*2.739,.266,.113),(1.369,1.94,1.526),CARMINE,.192)
        arm.box((s*2.787,.177,.29),(1.391,1.937,1.224),OCHRE,.217)
        arm.box((s*2.832,.171,.852),(.359,1.767,.168),PAPER,.043)
        arm.box((s*3.419,.28,.126),(.185,1.389,.693),GUN,.036)
        for j in range(3):
            arm.box((s*3.524,-.124+j*.321,.16),(.063,.204,.486),STEEL,.016,tilt(x=-19))
        axis=Vector((s*2.719,0,-.145))
        arm.rod(axis-Y*1.649,axis,.55,INK,14,.64,.102)
        for j in range(3):
            arm.band(axis-Y*(1.459-.26*j),Y,.619,.134,.116,STEEL if j==0 else OCHRE,14)
        arm.rod(axis-Y*1.664,axis-Y*1.642,.46,EYE,14)
        arm.rod(axis-Y*1.691,axis-Y*1.664,.266,FLARE,14)
        propeller(arm,"KingFan"+str(i),(s*2.822,.151,-.973),1.037,8)
        for j in range(2):
            arm.rod((s*(2.5+j*.537),.837,.889),(s*(2.614+j*.537),1.211,1.819-.48*j),.063,INK,8,.036)
            arm.rod((s*(2.614+j*.537),1.211,1.819-.48*j),(s*(2.614+j*.537),1.238,1.936-.48*j),.07,EYE,8)
    issue("karusel",(0,7,3.8))

def console():
    body = Piece("Rozvadzac")
    body.box((0,0,.098),(1.72,1.08,.196),GUN,.041)
    body.box((0,0,.988),(1.48,.834,1.671),OCEAN,.07)
    body.box((0,0,1.021),(1.541,.909,1.401),PAPER,.046)
    body.box((0,-.45,1.062),(1.42,.09,1.265),GUN,.023)
    body.box((0,-.506,1.107),(1.311,.038,1.072),INK)
    body.box((0,.027,1.88),(1.647,1.033,.286),OCEAN,.049)
    body.box((0,0,2.016),(1.709,1.111,.126),LAGOON,.033)
    for i in range(2):
        s=2*i-1
        body.cable([(s*.615,.019,.296),(s*.91,.027,.265),(s*.968,.028,.358),(s*.957,.027,1.667),(s*.857,.025,1.891),(s*.716,.023,1.902)],.042,BRASS,8)
        body.rod((s*.606,.04,2.056),(s*.606,.04,2.323),.102,INK,10)
        body.rod((s*.606,.04,2.251),(s*.606,.04,2.461),.114,FLARE,10,.097,.022)
        for j in range(3):
            body.box((s*.529,-.546,.769+j*.302),(.114,.042,.154),GOLD if j==0 else LAGOON,.011)
    wheel=Piece("Wheel",(0,-.609,1.107),body)
    body.rod((0,-.651,1.107),(0,-.49,1.107),.13,STEEL,12)
    wheel.band((0,-.694,1.107),Y,.407,.057,.091,OCHRE,24)
    wheel.rod((0,-.769,1.107),(0,-.604,1.107),.103,PAPER,8)
    for i in range(5):
        d = spin(tau*i/5,Y) @ Z
        p = Vector((0,-.694,1.107))
        wheel.rod(p,p+.373*d,.023,OCHRE,8)
    wheel.rod((0,-.833,1.486),(0,-.669,1.486),.04,INK,8)
    issue("rozvadzac",(-3,-3,0))


def buoy():
    body=Piece("Boja")
    body.rod((0,0,-.335),(0,0,-.129),.16,GUN,16,.373,.02)
    body.rod((0,0,-.144),(0,0,.092),.392,GOLD,16,.386,.033)
    body.band((0,0,-.036),Z,.403,.054,.084,PAPER,16)
    body.rod((0,0,.074),(0,0,.181),.314,OCHRE,12,.157)
    body.rod((0,0,.174),(0,0,.412),.122,INK,12,.103)
    body.rod((0,0,.355),(0,0,.479),.149,FLARE,12,.126,.024)
    for i in range(4):
        rot=spin(tau*i/4,Z)
        body.box(rot@Vector((.215,0,.251)),(.057,.061,.281),GUM,.009,rot@tilt(y=-19))
        body.box(rot@Vector((.378,0,-.038)),(.063,.072,.118),INK,.01,rot)
    issue("boja",(3,-3,1.3))


def ferry():
    hull = Piece("Prievoz")
    hull.shell('Y', [
        (-4.2,0,.316,.376,.835,.113),(-2.914,0,.169,2.942,1.076,.22),
        (-1.133,0,.113,3.239,1.22,.229),(3.048,0,.129,3.228,1.078,.217),
        (3.313,0,.109,2.942,1.046,.164)],OCEAN)
    hull.shell('Y', [
        (-4.2,0,.662,.424,.216,.047),(-2.914,0,.616,3.026,.226,.069),
        (-1.133,0,.654,3.314,.27,.078),(3.317,0,.614,3.271,.272,.071)],PAPER)
    hull.box((0,.391,.747),(2.984,5.538,.135),SAND,.043)
    hull.box((0,.189,1.207),(2.513,3.238,.828),OCHRE,.091)
    hull.box((0,.192,2.113),(2.29,3.063,1.127),OCEAN,.086)
    hull.box((0,.194,2.689),(2.761,3.512,.211),PAPER,.084)
    hull.box((0,.208,2.79),(2.673,3.311,.152),OCHRE,.052)
    for i in range(2):
        s = 2*i - 1
        hull.box((s*.623,-1.34,2.108),(1.061,.12,.941),LAGOON,.055)
        hull.box((s*.623,-1.415,2.174),(.922,.047,.584),OCEAN,.013)
        hull.box((s*.621,-1.438,2.401),(.86,.011,.061),TIN)
        hull.rod((s*1.107,-1.585,2.701),(s*1.107,1.8,2.701),.041,GUN,8)
        for k in range(4):
            hull.box((s*1.163,-.954+.736*k,2.096),(.071,.594,.861),LAGOON,.03)
            hull.box((s*1.201,-.931+.736*k,2.145),(.029,.483,.617),OCEAN)
            hull.box((s*1.222,-.931+.736*k,2.381),(.015,.418,.058),TIN)
            hull.band((s*1.629,-1.875+k*1.455,.437),X,.303,.108,.174,GUM,18)
        hull.band((s*1.279,.169,1.415),X,.354,.13,.134,PAPER,18)
        for k in range(8):
            hull.rod((s*1.453,-2.62+.807*k,.793),(s*1.453,-2.62+.807*k,1.427),.031,PAPER,7)
        hull.rod((s*1.453,-2.678,1.427),(s*1.453,3.048,1.427),.047,GUN,8)
        hull.rod((s*1.453,-2.64,1.427),(s*.023,-4.097,1.461),.047,GUN,8)
        hull.rod((s*1.064,1.361,2.789),(s*1.064,1.361,3.073),.091,OCHRE,8)
        hull.rod((s*1.064,1.361,3.059),(s*1.064,1.361,3.194),.081,FLARE,8)
    hull.rod((0,-4.097,.669),(0,-4.097,1.457),.054,INK,7)
    hull.rod((0,.261,2.752),(0,.261,3.916),.047,PAPER,8)
    hull.rod((-.669,.261,3.589),(.669,.261,3.589),.052,PAPER,8)
    hull.rod((0,1.263,2.72),(0,1.533,3.842),.212,INK,12,.18,.025)
    hull.rod((0,1.444,3.526),(0,1.48,3.667),.204,OCHRE,12,.201)
    hull.rod((.273,-.41,2.827),(.273,-.41,3.071),.072,GUN,8)
    hull.rod((.273,-.641,3.046),(.273,-.281,3.046),.131,BRASS,12,.071)
    issue("prievoz",(9,5,.3))


if __name__ == "__main__":
    inductor()
    skimmer()
    diver()
    crab()
    carousel()
    console()
    buoy()
    ferry()
    library = OUT / "Brezova.blend"
    assert not library.exists(), library
    bpy.data.libraries.write(str(library), {SCENE}, path_remap='NONE', fake_user=True, compress=False)
    raw = library.read_bytes()
    assert raw.startswith(b"BLENDER") and b":\\Users\\" not in raw and b":/Users/" not in raw
    print("PRIEHRADA library", len(SCENE.objects), "parts", len(raw), "bytes")
