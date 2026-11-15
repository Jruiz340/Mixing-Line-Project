# Arte 3D v3 (Tienda Premium v3 + UI juego v3). Reutiliza los modelos y materiales de OFERTAS v2. Originales, procedurales.
# uso: blender -b -P arte3.py -- [--samples N] [--res R] [nombres...]
import sys, os, math, random
sys.path.insert(0, "/workspace/dl-assets-v2/scripts"); sys.path.insert(0, "/workspace/ofertas-ui-v2/scripts")
_argv = sys.argv; sys.argv = [a for a in sys.argv[:sys.argv.index("--")]] if "--" in sys.argv else sys.argv
import bpy, bmesh
from mathutils import Vector, Matrix
import kit
from kit import box, cyl, cone, sphere, ico, torus, profile_lathe, extrude_poly, bevel, hexrgb, rad, place
import arte_blender as A
sys.argv = _argv
from arte_blender import mat, M, bv, sub_s, ORO, ORO_OSC, MADERA, MADERA_OSC, HIERRO, nota_obj, moneda_obj
OUT = "/workspace/ui-v3-arte/render_raw"
argv = sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
SAMPLES = int(argv[argv.index("--samples")+1]) if "--samples" in argv else 64
RES = int(argv[argv.index("--res")+1]) if "--res" in argv else 720
names = [a for a in argv if not a.startswith("--") and not a.isdigit()]
def luz(loc, e=100, col=(1, 0.8, 0.5), s=0.3):
    L = bpy.data.lights.new("in", 'POINT'); L.energy = e; L.color = col; L.shadow_soft_size = s
    ob = bpy.data.objects.new("in", L); bpy.context.scene.collection.objects.link(ob); ob.location = loc
def tf(o, loc=(0,0,0), rot=(0,0,0), s=1.0):
    o.data.transform(Matrix.Translation(Vector(loc)) @ Matrix.Rotation(rad(rot[2]), 4, 'Z') @ Matrix.Rotation(rad(rot[1]), 4, 'Y') @ Matrix.Rotation(rad(rot[0]), 4, 'X') @ Matrix.Scale(s, 4)); o.data.update(); return o
def star_pts(n=5, R=1.0, r=0.45, rot=90):
    return [((R if i % 2 == 0 else r)*math.cos(rad(rot)+i*math.pi/n), (R if i % 2 == 0 else r)*math.sin(rad(rot)+i*math.pi/n)) for i in range(2*n)]
VELVET = lambda c="#5B2A86": mat("velvet"+c, c, 0, 0.6, sheen=0.4)
GEMA = lambda c="#8A5CFF": mat("gema"+c, c, 0, 0.02, 0.6, c, trans=0.85, ior=1.7)
# ------------------------------------------------------------------ TIENDA PREMIUM
def gema_obj(s=1.0, loc=(0,0,0), col="#8A5CFF", rotz=0):
    prof = [(0.001, 0), (0.62, 0.62), (0.86, 0.86), (0.6, 1.08), (0.001, 1.1)]
    g = profile_lathe(prof, seg=8); tf(g, (0, 0, 0), (0, 0, rotz), 1); tf(g, loc, (0, 0, 0), s)
    for p in g.data.polygons: p.use_smooth = False
    g.data.materials.append(GEMA(col)); return g
def gema():
    gema_obj(1.3, (0, 0, 0.1), "#8A5CFF", 10)
    gema_obj(0.55, (-1.0, -0.3, 0.0), "#3FB8FF", 30)
    gema_obj(0.45, (0.95, -0.4, 0.0), "#FF5CA8", 0)
    for (x, y) in ((-0.5, -0.9), (0.55, -0.95), (0.0, -1.2)): moneda_obj(0.28, (x, y, 0.06), (8, 0, 30))
    luz((0, -0.4, 0.9), 90, (0.8, 0.6, 1.0))
def monton_monedas():
    rng = random.Random(7)
    for i in range(7): moneda_obj(0.5, (0.0+rng.uniform(-0.04, 0.04), 0, 0.05+i*0.095), (0, 0, rng.uniform(0, 90)))
    for i in range(4): moneda_obj(0.5, (0.95+rng.uniform(-0.04, 0.04), 0.1, 0.05+i*0.095), (0, 0, rng.uniform(0, 90)))
    for (x, y, rx) in ((-0.9, -0.3, 70), (0.5, -0.8, 12), (-0.4, -0.9, 8), (1.4, -0.6, 75)): moneda_obj(0.5, (x, y, 0.1 if rx < 30 else 0.45), (rx, 0, rng.uniform(-30, 30)))
def pocion2(col="#F29A1E", tipo="redonda", sello=None):
    if tipo == "redonda":
        prof = [(0.001, 0.0), (0.5, 0.03), (0.9, 0.3), (0.98, 0.7), (0.82, 1.08), (0.32, 1.3), (0.24, 1.36), (0.24, 1.78), (0.3, 1.84), (0.3, 1.9)]
        liq = [(0.001, 0.06), (0.48, 0.08), (0.86, 0.32), (0.92, 0.7), (0.78, 0.98), (0.001, 0.98)]
    elif tipo == "alta":
        prof = [(0.001, 0.0), (0.42, 0.02), (0.56, 0.12), (0.58, 1.3), (0.46, 1.5), (0.22, 1.66), (0.22, 2.1), (0.28, 2.16), (0.28, 2.22)]
        liq = [(0.001, 0.05), (0.52, 0.08), (0.53, 1.22), (0.001, 1.22)]
    else:  # pequeña
        prof = [(0.001, 0.0), (0.4, 0.02), (0.66, 0.2), (0.7, 0.5), (0.56, 0.8), (0.22, 0.98), (0.2, 1.3), (0.26, 1.36), (0.26, 1.4)]
        liq = [(0.001, 0.05), (0.38, 0.06), (0.62, 0.22), (0.64, 0.5), (0.52, 0.72), (0.001, 0.72)]
    g = profile_lathe(prof, seg=48, cap_top=False); kit.solidify(g, 0.035); M(g, mat("vidrio", "#F4FBFF", 0, 0.0, trans=1.0, ior=1.3))
    l = profile_lathe(liq, seg=48); M(l, mat("liq"+col, col, 0, 0.15, 0.9, col))
    top = prof[-1][1]
    ck = cyl(0.21, 0.3, (0, 0, top+0.08), seg=24, r2=0.25); bv(ck, 0.03, 2); M(ck, mat("corcho", "#B07A48", 0, 0.8))
    rope = torus(0.27, 0.035, (0, 0, top-0.45), seg=32, seg2=8); M(rope, ORO())
    luz((0, 0, 0.5), 45, (1, 0.8, 0.5))
def corona_obj(s=1.0, loc=(0,0,0), gem="#3FB8FF"):
    parts = []
    band = cyl(1.0, 0.45, (0, 0, 0.22), seg=64); kit.solidify(band, 0.08); M(band, ORO()); parts.append(band)
    rim = torus(1.0, 0.07, (0, 0, 0.02), seg=64, seg2=10); M(rim, ORO_OSC()); parts.append(rim)
    rim2 = torus(1.0, 0.05, (0, 0, 0.44), seg=64, seg2=10); M(rim2, ORO_OSC()); parts.append(rim2)
    for i in range(8):
        a = 2*math.pi*i/8; c = cone(0.22, 0.75 if i % 2 == 0 else 0.5, (math.cos(a), math.sin(a), 0.8 if i % 2 == 0 else 0.68), seg=12); M(c, ORO()); parts.append(c)
        b = sphere(0.09, (math.cos(a)*1.0, math.sin(a)*1.0, 1.2 if i % 2 == 0 else 0.95), seg=12, rings=8); M(b, ORO()); parts.append(b)
        gm = sphere(0.11, (math.cos(a)*1.04, math.sin(a)*1.04, 0.23), scale=(1, 1, 1.3), seg=16, rings=10); M(gm, GEMA(gem if i % 2 == 0 else "#FF4D7A")); parts.append(gm)
    cap = sphere(0.9, (0, 0, 0.25), scale=(1, 1, 0.5), seg=32, rings=16); M(cap, VELVET("#7E1430")); parts.append(cap)
    for p in parts: tf(p, loc, (0, 0, 0), s)
    return parts
def corona_diamante(): corona_obj(1.0, (0, 0, 0)); luz((0, -1.5, 1.2), 60)
def alas_oro():
    for sx in (-1, 1):
        for i in range(6):
            L = 1.6 - i*0.18; w = 0.34
            pts = [(0, 0), (L*0.3, w), (L, w*0.35), (L*1.02, 0), (L*0.5, -w*0.6)]
            f = extrude_poly(pts, 0.06); bv(f, 0.02, 2)
            ang = 70 - i*16
            tf(f, (0, 0, 0), (90, 0, 0)); tf(f, (0, 0, 0), (0, -ang, 0))
            if sx < 0: f.data.transform(Matrix.Scale(-1, 4, (1, 0, 0))); f.data.flip_normals() if hasattr(f.data, "flip_normals") else None
            tf(f, (sx*0.18, i*0.02, 0.6)); M(f, ORO() if i % 2 == 0 else ORO_OSC())
    c = sphere(0.18, (0, 0, 0.6), seg=16, rings=10); M(c, GEMA("#FF4D7A"))
def tubo(pts, r, col, emit=2.0):
    cu = bpy.data.curves.new("t", 'CURVE'); cu.dimensions = '3D'; sp = cu.splines.new('BEZIER'); sp.bezier_points.add(len(pts)-1)
    for i, p in enumerate(pts):
        bp = sp.bezier_points[i]; bp.co = p; bp.handle_left_type = bp.handle_right_type = 'AUTO'
    cu.bevel_depth = r; cu.bevel_resolution = 6
    o = bpy.data.objects.new("t", cu); bpy.context.scene.collection.objects.link(o); o.data.materials.append(mat("neon"+col, col, 0, 0.3, emit, col)); return o
def linea_nebulosa():
    tubo([(-1.4, 0, 0.3), (-0.6, 0, 1.2), (0.2, 0, 0.5), (0.9, 0, 1.4), (1.5, 0, 0.9)], 0.13, "#9A6BFF", 2.4)
    tubo([(-1.4, 0.05, 0.3), (-0.6, 0.05, 1.2), (0.2, 0.05, 0.5), (0.9, 0.05, 1.4), (1.5, 0.05, 0.9)], 0.06, "#7FE3FF", 4.0)
    rng = random.Random(1)
    for i in range(14):
        s = sphere(rng.uniform(0.03, 0.07), (rng.uniform(-1.5, 1.5), rng.uniform(-0.2, 0.2), rng.uniform(0.2, 1.6)), seg=8, rings=6); M(s, mat("chispa", "#FFFFFF", 0, 0.3, 8, "#C9B8FF"))
def aura_dorada():
    d = cyl(1.2, 0.08, (0, 0, 0.04), seg=64); M(d, mat("suelo_aura", "#3A2A1A", 0, 0.7))
    for (r, z, e) in ((1.0, 0.15, 6), (0.8, 0.7, 4), (0.62, 1.25, 3)):
        t = torus(r, 0.035, (0, 0, z), seg=64, seg2=8); M(t, mat("aura"+str(e), "#FFD45A", 0, 0.3, e, "#FFC23A"))
    rng = random.Random(4)
    for i in range(30):
        a = rng.uniform(0, 6.28); r = rng.uniform(0.3, 1.0); s = sphere(rng.uniform(0.03, 0.06), (r*math.cos(a), r*math.sin(a), rng.uniform(0.2, 1.6)), seg=8, rings=6); M(s, mat("chispa_o", "#FFF1B0", 0, 0.3, 10, "#FFD060"))
def halo():
    t = torus(1.0, 0.13, (0, 0, 1.0), (14, 0, 0), seg=64, seg2=16); M(t, mat("halo", "#F2C04E", 1.0, 0.25, 0.8, "#FFC040"))
    t2 = torus(1.0, 0.16, (0, 0, 1.0), (14, 0, 0), seg=64, seg2=8); tf(t2, (0, 0, 0), (0, 0, 0), 1.0); M(t2, mat("halo_glow", "#FFF0B0", 0, 0.5, 3.0, "#FFD060", trans=0.0))
    t2.data.transform(Matrix.Translation((0,0,-1.0)) ); t2.data.transform(Matrix.Scale(1.0,4)); t2.data.transform(Matrix.Translation((0,0,0.92))); t2.data.update()
def capa_real():
    prof = [(0.35, 2.0), (0.5, 1.6), (0.8, 0.8), (1.1, 0.05)]
    c = profile_lathe(prof, seg=48, cap_top=False, cap_bot=False)
    bm = bmesh.new(); bm.from_mesh(c.data)
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:]+bm.edges[:]+bm.faces[:], plane_co=(0, -0.15, 0), plane_no=(0, -1, 0), clear_outer=True)
    bm.to_mesh(c.data); bm.free()
    for v in c.data.vertices: a = math.atan2(v.co.y, v.co.x); v.co.x += 0.05*math.sin(a*6)*(2-v.co.z)*0.5; v.co.y += 0.05*math.cos(a*6)*(2-v.co.z)*0.5
    c.data.transform(Matrix.Scale(0.45, 4, (0, 1, 0))); c.data.update(); kit.solidify(c, 0.05); M(c, VELVET("#9A1E2E"))
    
    col = torus(0.38, 0.09, (0, 0, 2.0), seg=32, seg2=10); M(col, mat("armino", "#F4EEE4", 0, 0.9, sheen=0.6))
    cl = cyl(0.14, 0.06, (0, -0.4, 1.9), (90, 0, 0), seg=24); M(cl, ORO()); g = sphere(0.08, (0, -0.44, 1.9), seg=12, rings=8); M(g, GEMA("#3FB8FF"))
def gafas_estrella():
    for x in (-0.7, 0.7):
        s = extrude_poly(star_pts(5, 0.6, 0.3), 0.08); tf(s, (0, 0, 0), (90, 0, 0)); tf(s, (x, 0, 1.0)); bv(s, 0.02, 2); M(s, mat("lente_rosa", "#FF5CA8", 0.2, 0.08, coat=1.0))
        f = extrude_poly(star_pts(5, 0.7, 0.36), 0.05); tf(f, (0, 0, 0), (90, 0, 0)); tf(f, (x, 0.05, 1.0)); bv(f, 0.015, 2); M(f, ORO())
    br = torus(0.18, 0.05, (0, 0, 1.15), (90, 0, 0), seg=24, seg2=8); M(br, ORO())
def estela_notas():
    for i, (x, z, s, r) in enumerate(((-1.2, 0.3, 0.45, -20), (-0.2, 0.75, 0.6, -5), (0.95, 1.25, 0.75, 10))):
        nota_obj(s, (x, 0, z), (0, r, 0), depth=0.2, m=mat("lacado_or", "#F2C04E", 1.0, 0.25))
    tubo([(-1.8, 0.1, 0.2), (-0.8, 0.1, 0.6), (0.3, 0.1, 0.9), (1.4, 0.1, 1.5)], 0.03, "#FFE08A", 5)
def pack_premium():
    A.cofre(72)
    corona_obj(0.42, (0.0, 0.05, 1.42))
    gema_obj(0.45, (0.82, -0.25, 1.08), "#8A5CFF", 0)
def insignia_vip():
    d = cyl(1.0, 0.2, (0, 0, 0), (90, 0, 0), seg=64); bv(d, 0.05, 3); M(d, VELVET("#4A1F6E"))
    r = torus(1.0, 0.09, (0, -0.06, 0), (90, 0, 0), seg=64, seg2=12); M(r, ORO())
    s = extrude_poly(star_pts(5, 0.62, 0.27), 0.16); tf(s, (0, 0, 0), (90, 0, 0)); tf(s, (0, -0.14, 0.06)); bv(s, 0.04, 3); M(s, ORO())
    for sx in (-1, 1):
        t = extrude_poly([(0, 0), (0.42, 0), (0.42, -1.1), (0.21, -0.9), (0, -1.1)], 0.05); tf(t, (0, 0, 0), (90, 0, 0)); tf(t, (sx*0.28-0.21, 0.12, -0.55), (0, sx*12, 0)); M(t, VELVET("#7E1430"))
    for p in list(bpy.context.scene.objects): 
        if p.type == 'MESH': p.location.z += 1.6
    for p in list(bpy.context.scene.objects):
        if p.type == 'MESH': kit._apply_tf(p)
def peana():
    b = box((1.6, 1.6, 0.9), (0, 0, 0.45)); bv(b, 0.05, 3); M(b, MADERA_OSC())
    t = box((1.8, 1.8, 0.14), (0, 0, 0.97)); bv(t, 0.04, 3); M(t, MADERA())
    tr = box((1.84, 1.84, 0.04), (0, 0, 0.9)); M(tr, ORO())
    f = box((1.5, 1.5, 0.03), (0, 0, 1.055)); M(f, mat("fieltro_m", "#3A1F52", 0, 0.85, sheen=0.2))
    p = box((0.9, 0.04, 0.34), (0, -0.81, 0.48)); bv(p, 0.01, 2); M(p, ORO())
def busto_obj(corona=False):
    prof = [(0.001, 0.0), (0.7, 0.0), (0.72, 0.1), (0.25, 0.22), (0.18, 0.9), (0.001, 0.9)]
    st = profile_lathe(prof, seg=48); bv(st, 0.02, 2); M(st, MADERA_OSC())
    tor = [(0.001, 0.85), (0.5, 0.9), (0.85, 1.25), (0.95, 1.7), (0.9, 2.05), (0.55, 2.25), (0.22, 2.32), (0.18, 2.5), (0.001, 2.5)]
    t = profile_lathe(tor, seg=48); t.data.transform(Matrix.Scale(0.62, 4, (0, 1, 0))); t.data.update(); M(t, mat("lino", "#E8D9BC", 0, 0.85, sheen=0.3))
    h = sphere(0.42, (0, 0, 2.85), scale=(0.92, 0.95, 1.08), seg=32, rings=16); M(h, mat("lino", "#E8D9BC", 0, 0.85, sheen=0.3))
    rg = torus(0.2, 0.025, (0, 0, 2.3), seg=32, seg2=6); M(rg, ORO())
    if corona: corona_obj(0.4, (0, 0, 3.12))
def busto(): busto_obj(False)
def busto_corona(): busto_obj(True); luz((0, -1.4, 3.3), 60)
def placa_titulo():
    b = box((3.6, 0.2, 1.1), (0, 0, 1.0)); bv(b, 0.08, 4); M(b, MADERA())
    p = box((3.1, 0.06, 0.72), (0, -0.12, 1.0)); bv(p, 0.04, 3); M(p, mat("laton", "#D9A441", 1.0, 0.28))
    for x in (-1.42, 1.42):
        s = sphere(0.06, (x, -0.17, 1.0), seg=12, rings=8); M(s, mat("laton_o", "#9A6B24", 1.0, 0.3))
def estandarte(col="#5B2A86"):
    W, H = 1.6, 2.4
    pts = [(-W/2, 0), (W/2, 0), (W/2, -H), (0, -H+0.45), (-W/2, -H)]
    f = extrude_poly(pts, 0.04); tf(f, (0, 0, 0), (90, 0, 0)); kit.subdivide(f, 4) if hasattr(kit, "subdivide") else None
    for v in f.data.vertices: v.co.y += 0.06*math.sin(v.co.z*2.4+v.co.x*1.5)
    tf(f, (0, 0, 2.9)); M(f, VELVET(col))
    tr = [(-W/2+0.08, -0.1), (W/2-0.08, -0.1), (W/2-0.08, -H+0.12), (0, -H+0.55), (-W/2+0.08, -H+0.12)]
    for i in range(len(tr)):
        a, b = tr[i], tr[(i+1) % len(tr)]
        L = math.hypot(b[0]-a[0], b[1]-a[1]); e = box((L, 0.03, 0.05), (0, 0, 0)); tf(e, ((a[0]+b[0])/2, -0.05, 2.9+(a[1]+b[1])/2), (0, -math.degrees(math.atan2(b[1]-a[1], b[0]-a[0])), 0)); M(e, ORO())
    rod = cyl(0.06, W+0.5, (0, 0, 2.95), (0, 90, 0), seg=16); M(rod, MADERA_OSC())
    for x in (-1, 1):
        k = sphere(0.11, (x*(W/2+0.27), 0, 2.95), seg=16, rings=10); M(k, ORO())
        r = cyl(0.02, 0.9, (x*0.55, 0, 3.35), (0, -x*38, 0), seg=8); M(r, mat("cuerda", "#C9A46A", 0, 0.9))
# ------------------------------------------------------------------ UI JUEGO
def trofeo():
    prof = [(0.001, 0.0), (0.8, 0.0), (0.8, 0.35), (0.6, 0.4), (0.6, 0.7), (0.001, 0.7)]
    b = profile_lathe(prof, seg=6); bv(b, 0.03, 2); M(b, MADERA_OSC())
    cup = [(0.001, 0.72), (0.38, 0.75), (0.16, 0.95), (0.13, 1.3), (0.4, 1.42), (0.75, 1.75), (0.92, 2.4), (0.95, 2.6)]
    c = profile_lathe(cup, seg=48, cap_top=False); kit.solidify(c, 0.05); M(c, ORO())
    for x in (-1, 1):
        h = torus(0.32, 0.06, (x*0.95, 0, 2.05), (90, 0, 0), seg=32, seg2=8); M(h, ORO())
    s = extrude_poly(star_pts(5, 0.28, 0.12), 0.06); tf(s, (0, 0, 0), (90, 0, 0)); tf(s, (0, -0.86, 1.95)); M(s, GEMA("#FF4D7A"))
def podio():
    for (x, h, c) in ((0, 1.4, "#E2B04A"), (-1.9, 1.0, "#BFC6CF"), (1.9, 0.7, "#C68A4A")):
        b = box((1.8, 1.6, h), (x, 0, h/2)); bv(b, 0.05, 3); M(b, MADERA())
        t = box((1.84, 1.64, 0.08), (x, 0, h)); M(t, mat("pt"+c, c, 1.0, 0.25))
        p = cyl(0.42, 0.06, (x, -0.81, h*0.55), (90, 0, 0), seg=40); M(p, mat("pt"+c, c, 1.0, 0.25))
def medalla_obj(col, loc=(0,0,0)):
    d = cyl(0.8, 0.14, (0, 0, 0), (90, 0, 0), seg=48); bv(d, 0.04, 3); M(d, mat("m"+col, col, 1.0, 0.25))
    r = torus(0.66, 0.04, (0, -0.08, 0), (90, 0, 0), seg=48, seg2=8); M(r, mat("mo"+col, col, 1.0, 0.4))
    s = extrude_poly(star_pts(5, 0.4, 0.17), 0.06); tf(s, (0, 0, 0), (90, 0, 0)); tf(s, (0, -0.1, 0)); M(s, mat("mo"+col, col, 1.0, 0.4))
    for sx in (-1, 1):
        t = box((0.36, 0.04, 1.3), (sx*0.22, 0.06, 1.2), (0, sx*-20, 0)); M(t, mat("cinta"+("r" if sx < 0 else "b"), "#A3242C" if sx < 0 else "#2F5E9A", 0, 0.6))
    for o in list(bpy.context.scene.objects):
        if o.type == 'MESH' and not o.get("done"): tf(o, loc); o["done"] = 1
def medalla_oro(): medalla_obj("#E2B04A", (0, 0, 1))
def medalla_plata(): medalla_obj("#C9D0D8", (0, 0, 1))
def medalla_bronce(): medalla_obj("#C68A4A", (0, 0, 1))
def fogata():
    rng = random.Random(3)
    for i in range(10):
        a = 2*math.pi*i/10; s = ico(0.22, (1.0*math.cos(a), 1.0*math.sin(a), 0.12), scale=(1, 1, 0.7)); kit.jitter(s, 0.04, i); M(s, mat("piedra", "#7A7470", 0, 0.8))
    for a in (0, 60, 120):
        l = cyl(0.13, 1.5, (0, 0, 0.25), (80, 0, a), seg=12); M(l, MADERA_OSC())
    for (s, z, c, e) in ((0.45, 0.6, "#FF7A1A", 12), (0.3, 0.75, "#FFC23A", 18), (0.16, 0.85, "#FFF2B0", 25)):
        f = cone(s, 1.2*s/0.45*0.9, (0, 0, z), seg=16); sub_s(f, 1); M(f, mat("fuego"+c, c, 0, 0.5, e, c))
    luz((0, 0, 0.9), 220, (1, 0.6, 0.25))
def herramientas():
    h = cyl(0.08, 2.2, (0, 0, 1.2), (0, 35, 0), seg=16); M(h, MADERA())
    hd = box((0.9, 0.3, 0.3), (0, 0, 0)); bv(hd, 0.04, 2); tf(hd, (0.55, 0, 2.05), (0, 35, 0)); M(hd, HIERRO())
    w = box((0.18, 0.08, 2.0), (0, 0, 0)); bv(w, 0.03, 2); tf(w, (0, 0.1, 1.2), (0, -35, 0)); M(w, mat("acero_h", "#B8C2CC", 1.0, 0.3))
    for (z, s) in ((1.0, 1), (-1.0, -1)):
        ring = torus(0.26, 0.09, (0, 0, 0), (90, 0, 0), seg=24, seg2=8); tf(ring, (0, 0.1, 0)); tf(ring, (0, 0, z)); tf(ring, (0, 0, 1.2), (0, -35, 0)); M(ring, mat("acero_h", "#B8C2CC", 1.0, 0.3))
def puesto():
    b = box((2.4, 1.2, 1.0), (0, 0, 0.5)); bv(b, 0.04, 2); M(b, MADERA())
    t = box((2.6, 1.3, 0.12), (0, 0, 1.06)); bv(t, 0.03, 2); M(t, MADERA_OSC())
    for x in (-1.15, 1.15):
        p = cyl(0.07, 1.6, (x, -0.5, 1.9), seg=12); M(p, MADERA_OSC())
    for i in range(6):
        s = box((0.46, 1.5, 0.08), (-1.15+0.46*i, -0.55, 2.75), (-18, 0, 0)); M(s, mat("toldo"+str(i % 2), "#2F6B3A" if i % 2 == 0 else "#F4E6CC", 0, 0.7))
    for i in range(6):
        v = cone(0.24, 0.3, (-1.15+0.46*i, -1.27, 2.38), (180, 0, 0), seg=3); M(v, mat("toldo"+str(i % 2), "#2F6B3A" if i % 2 == 0 else "#F4E6CC", 0, 0.7))
    A.bolsa.__globals__  # noqa
    gema_obj(0.35, (-0.6, -0.1, 1.12), "#8A5CFF"); moneda_obj(0.3, (0.5, -0.2, 1.3), (70, 0, 10)); moneda_obj(0.3, (0.9, 0.1, 1.15), (5, 0, 10))
def avatar():
    def blk(size, loc, col): b = box(size, loc); bv(b, 0.06, 3); M(b, mat("av"+col, col, 0, 0.55)); return b
    blk((0.62, 0.62, 1.0), (-0.33, 0, 0.5), "#1E1A1C"); blk((0.62, 0.62, 1.0), (0.33, 0, 0.5), "#1E1A1C")
    blk((1.3, 0.66, 1.25), (0, 0, 1.63), "#8E1E24"); blk((0.6, 0.6, 1.2), (-0.98, 0, 1.65), "#8E1E24"); blk((0.6, 0.6, 1.2), (0.98, 0, 1.65), "#8E1E24")
    h = box((0.9, 0.9, 0.9), (0, 0, 2.75)); bv(h, 0.18, 4); M(h, mat("piel", "#E8B98A", 0, 0.6))
    for x in (-0.18, 0.18):
        e = sphere(0.07, (x, -0.45, 2.82), seg=10, rings=8); M(e, mat("ojo", "#1A1210", 0, 0.3))
    sm = torus(0.14, 0.025, (0, -0.45, 2.62), (90, 0, 0), seg=16, seg2=6); M(sm, mat("ojo", "#1A1210", 0, 0.3))
    hair = box((0.98, 0.98, 0.3), (0, 0.04, 3.2)); bv(hair, 0.12, 3); M(hair, mat("pelo", "#2A1A12", 0, 0.7))
def diorama(tema):
    T = {"primavera": ("#6FBF5A", "#8B6A4A", "#2E8B57", "#22E5F0", "#F7B6CF"), "ambar": ("#E8A640", "#7A4E2E", "#C4572A", "#FFE08A", "#FF9A3A"),
         "escarcha": ("#E8F3FA", "#8FA3B8", "#5E8FB0", "#7FE3FF", "#FFFFFF"), "fragua": ("#3A2E2E", "#2A1E1E", "#5A3A30", "#FF7A1A", "#FFB040")}[tema]
    prof = [(0.001, -1.6), (0.6, -1.4), (1.3, -0.7), (1.7, -0.15), (1.8, 0.0), (0.001, 0.0)]
    b = profile_lathe(prof, seg=12); kit.jitter(b, 0.08, 2); M(b, mat("tierra"+tema, T[1], 0, 0.85), False)
    g = cyl(1.84, 0.16, (0, 0, 0.06), seg=12); kit.jitter(g, 0.03, 3); M(g, mat("cesped"+tema, T[0], 0, 0.75), False)
    path = [(-1.4, -0.6), (-0.6, -0.6), (-0.6, 0.2), (0.4, 0.2), (0.4, -0.4), (1.3, -0.4)]
    for i in range(len(path)-1):
        a, c = path[i], path[i+1]; L = math.hypot(c[0]-a[0], c[1]-a[1])
        t = box((L+0.18 if a[1] == c[1] else 0.18, 0.18 if a[1] == c[1] else L+0.18, 0.1), ((a[0]+c[0])/2, (a[1]+c[1])/2, 0.19)); M(t, mat("linea"+tema, T[3], 0, 0.3, 6, T[3]), False)
    rng = random.Random(len(tema))
    for i in range(7):
        x, y = rng.uniform(-1.4, 1.4), rng.uniform(0.3, 1.4) if i % 2 else rng.uniform(-1.4, -0.9)
        if math.hypot(x, y) > 1.6: continue
        if tema == "fragua":
            r = ico(0.25, (x, y, 0.3), scale=(1, 1, 1.3)); kit.jitter(r, 0.05, i); M(r, mat("roca_f", "#2A2020", 0, 0.8), False)
        else:
            tr = cyl(0.06, 0.4, (x, y, 0.32), seg=8); M(tr, MADERA_OSC())
            for k, s in enumerate((0.38, 0.29, 0.2)):
                c = cone(s, 0.42, (x, y, 0.62+k*0.24), seg=8); M(c, mat("copa"+tema, T[2], 0, 0.7), False)
    if tema == "fragua":
        lv = cyl(0.5, 0.05, (0.9, 0.7, 0.15), seg=16); M(lv, mat("lava", "#FF6A1A", 0, 0.4, 8, "#FF5A0A"), False)
    gem = gema_obj(0.22, (1.3, -0.4, 0.3), T[4] if tema != "escarcha" else "#7FE3FF")
    for i in range(3):
        a = 2*math.pi*i/3; cr = cone(0.08, 0.2, (-1.4+0.0, -0.6, 0.4), seg=5)
    luz((0, -1.2, 1.6), 80, (1, 0.9, 0.8))
def vitrina_tapada():
    b = box((1.8, 1.8, 0.5), (0, 0, 0.25)); bv(b, 0.04, 3); M(b, MADERA_OSC())
    tr = box((1.86, 1.86, 0.05), (0, 0, 0.5)); M(tr, ORO())
    cl = box((1.9, 1.9, 1.9), (0, 0, 1.5)); kit.subdivide(cl, 6) if hasattr(kit, "subdivide") else None
    for v in cl.data.vertices:
        z = v.co.z; k = 0.09*(2.4-z)/1.9; v.co.x *= 1+k*math.sin(v.co.y*9+z*2); v.co.y *= 1+k*math.sin(v.co.x*8+z*2)
        f = 1+0.14*max(0, (1.3-z))/0.75; v.co.x *= f; v.co.y *= f
        if z > 2.2: v.co.z = 2.2+(v.co.z-2.2)*0.4
    bv(cl, 0.15, 3); M(cl, VELVET("#3A1F2E"))
    lk = box((0.5, 0.18, 0.45), (0, -1.05, 1.1)); bv(lk, 0.06, 3); M(lk, ORO())
    sh = torus(0.17, 0.05, (0, -1.05, 1.38), (90, 0, 0), seg=24, seg2=8); M(sh, ORO())
    kh = cyl(0.05, 0.05, (0, -1.15, 1.08), (90, 0, 0), seg=12); M(kh, HIERRO())
def banco_trabajo():
    top = box((3.6, 1.4, 0.2), (0, 0, 1.4)); bv(top, 0.04, 2); M(top, MADERA())
    for x in (-1.6, 1.6):
        for y in (-0.55, 0.55):
            l = box((0.18, 0.18, 1.4), (x, y, 0.7)); bv(l, 0.02, 2); M(l, MADERA_OSC())
    sh = box((3.3, 1.2, 0.1), (0, 0, 0.35)); M(sh, MADERA_OSC())
    bp = box((1.5, 1.0, 0.02), (-0.5, -0.05, 1.51), (0, 0, 8)); M(bp, mat("plano", "#2D5A8C", 0, 0.7))
    for i in range(4):
        ln = box((1.2 - i*0.2, 0.012, 0.005), (-0.5, -0.3+i*0.18, 1.525), (0, 0, 8)); M(ln, mat("tiza", "#CFE6FF", 0, 0.6, 0.6, "#CFE6FF"))
    v = box((0.5, 0.4, 0.4), (1.2, -0.5, 1.7)); bv(v, 0.03, 2); M(v, HIERRO())
    for x in (0.9, 1.0):
        pass
    hd = box((0.7, 0.22, 0.22), (0.6, 0.2, 1.62)); bv(hd, 0.03, 2); M(hd, HIERRO()); hh = cyl(0.06, 1.0, (0.6, 0.65, 1.58), (90, 0, 0), seg=12); M(hh, MADERA())
    nota_obj(0.3, (-1.4, 0.3, 1.5), (0, 0, 0), depth=0.1, m=ORO())
def candado():
    b = box((1.2, 0.5, 1.0), (0, 0, 0.5)); bv(b, 0.12, 4); M(b, ORO())
    s = torus(0.42, 0.11, (0, 0, 1.0), (90, 0, 0), seg=32, seg2=10)
    bm = bmesh.new(); bm.from_mesh(s.data); bmesh.ops.bisect_plane(bm, geom=bm.verts[:]+bm.edges[:]+bm.faces[:], plane_co=(0, 0, 1.0), plane_no=(0, 0, -1), clear_outer=True); bm.to_mesh(s.data); bm.free()
    M(s, mat("acero_h", "#B8C2CC", 1.0, 0.3))
    for x in (-0.42, 0.42): l = cyl(0.11, 0.2, (x, 0, 0.95), seg=16); M(l, mat("acero_h", "#B8C2CC", 1.0, 0.3))
    k = cyl(0.1, 0.06, (0, -0.27, 0.55), (90, 0, 0), seg=16); M(k, HIERRO()); kk = box((0.06, 0.06, 0.22), (0, -0.28, 0.4)); M(kk, HIERRO())
def boton_jugar_emblema():
    d = cyl(1.0, 0.25, (0, 0, 1.0), (90, 0, 0), seg=64); bv(d, 0.07, 3); M(d, ORO())
    t = extrude_poly([(-0.3, 0.45), (0.5, 0.0), (-0.3, -0.45)], 0.14); tf(t, (0, 0, 0), (90, 0, 0)); tf(t, (0.05, -0.2, 1.0)); bv(t, 0.05, 3); M(t, mat("oscuro_b", "#3A2414", 0, 0.4))
MODELOS = {
    "gema": gema, "monton_monedas": monton_monedas,
    "pocion_naranja": lambda: pocion2("#F29A1E", "pequena"), "pocion_turquesa": lambda: pocion2("#1EC8D2", "redonda"), "pocion_morada": lambda: pocion2("#9A4BFF", "alta"),
    "corona_diamante": corona_diamante, "alas_oro": alas_oro, "linea_nebulosa": linea_nebulosa, "aura_dorada": aura_dorada, "halo": halo,
    "capa_real": capa_real, "gafas_estrella": gafas_estrella, "estela_notas": estela_notas, "pack_premium": pack_premium, "insignia_vip": insignia_vip,
    "peana": peana, "busto": busto, "busto_corona": busto_corona, "placa_titulo": placa_titulo,
    "estandarte_morado": lambda: estandarte("#5B2A86"), "estandarte_rojo": lambda: estandarte("#8E1E2A"),
    "trofeo": trofeo, "podio": podio, "medalla_oro": medalla_oro, "medalla_plata": medalla_plata, "medalla_bronce": medalla_bronce,
    "fogata": fogata, "herramientas": herramientas, "puesto": puesto, "avatar": avatar,
    "diorama_primavera": lambda: diorama("primavera"), "diorama_ambar": lambda: diorama("ambar"), "diorama_escarcha": lambda: diorama("escarcha"), "diorama_fragua": lambda: diorama("fragua"),
    "vitrina_tapada": vitrina_tapada, "banco_trabajo": banco_trabajo, "candado": candado, "emblema_jugar": boton_jugar_emblema,
    # reutilizados de v2 (se renderizan de nuevo aquí para tener todo en un sitio)
    "pedestal": A.pedestal, "cartel": A.cartel, "estante": A.estante, "sello_cera": A.sello, "bolsa_notas": A.bolsa, "cofre_abierto": lambda: A.cofre(72),
    "cofre_cerrado": lambda: A.cofre(0), "moneda_nota": A.moneda, "farolillo": A.farolillo, "regalo": A.regalo,
}
VISTA = dict(A.VISTA)
VISTA.update({"placa_titulo": (0, -1, 0.05), "estandarte_morado": (0, -1, 0.05), "estandarte_rojo": (0, -1, 0.05), "insignia_vip": (0.05, -1, 0.1),
    "medalla_oro": (0.1, -1, 0.1), "medalla_plata": (0.1, -1, 0.1), "medalla_bronce": (0.1, -1, 0.1), "podio": (0, -1, 0.3), "halo": (0, -1, 0.6),
    "alas_oro": (0, -1, 0.15), "linea_nebulosa": (0, -1, 0.2), "estela_notas": (0, -1, 0.2), "gafas_estrella": (0.15, -1, 0.15), "emblema_jugar": (0, -1, 0.05),
    "busto": (0.2, -1, 0.15), "busto_corona": (0.2, -1, 0.15), "avatar": (0.3, -1, 0.15), "banco_trabajo": (0.3, -1, 0.5),
    "diorama_primavera": (0.5, -1, 0.75), "diorama_ambar": (0.5, -1, 0.75), "diorama_escarcha": (0.5, -1, 0.75), "diorama_fragua": (0.5, -1, 0.75), "capa_real": (0.15, -1, 0.1)})
ASP = {"pedestal": 1.75, "estante": 6.0, "cartel": 2.2, "placa_titulo": 3.0, "podio": 1.9, "banco_trabajo": 1.7, "estandarte_morado": 0.62, "estandarte_rojo": 0.62}
DIST = {"pedestal": 0.72, "estante": 1.03, "cartel": 0.97, "placa_titulo": 1.0, "podio": 0.8, "estandarte_morado": 1.05, "estandarte_rojo": 1.05, "gafas_estrella": 1.0}
def render(name):
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = SAMPLES
    sc.cycles.use_denoising = True; sc.render.film_transparent = True; sc.cycles.max_bounces = 8; sc.cycles.transmission_bounces = 8
    sc.render.threads_mode = 'FIXED'; sc.render.threads = 8
    asp = ASP.get(name, 1.0)
    if asp >= 1: sc.render.resolution_x = int(RES*min(asp, 2.0)); sc.render.resolution_y = int(sc.render.resolution_x/asp)
    else: sc.render.resolution_y = RES; sc.render.resolution_x = int(RES*asp)
    sc.view_settings.view_transform = 'AgX'; sc.view_settings.look = 'AgX - Punchy'
    objs = [o for o in sc.objects if o.type in ('MESH', 'CURVE', 'FONT')]
    dg = bpy.context.evaluated_depsgraph_get(); pts = []
    for o in objs:
        oe = o.evaluated_get(dg); me = oe.to_mesh(); pts += [o.matrix_world @ v.co for v in me.vertices]; oe.to_mesh_clear()
    mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts))); mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    ctr = (mn+mx)/2; R = (mx-mn).length/2
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; bg = w.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (*A.srgb2lin(hexrgb("#C9A27A")), 1); bg.inputs[1].default_value = 0.9
    def area(nm, off, energy, size, col):
        L = bpy.data.lights.new(nm, 'AREA'); L.energy = energy*R*R; L.size = size*R; L.color = col
        ob = bpy.data.objects.new(nm, L); sc.collection.objects.link(ob); ob.location = ctr+Vector(off)*R
        ob.rotation_euler = (ctr-ob.location).to_track_quat('-Z', 'Y').to_euler()
    area("key", (-1.6, -2.2, 2.6), 140, 1.4, (1.0, 0.9, 0.78)); area("fill", (2.4, -1.6, 0.8), 40, 2.4, (0.8, 0.88, 1.0))
    area("rim", (1.2, 2.6, 2.0), 220, 1.0, (1.0, 0.86, 0.6)); area("top", (0, 0, 3.2), 60, 2.0, (1, 0.95, 0.9))
    cam = bpy.data.cameras.new("c"); cam.lens = 60; co = bpy.data.objects.new("c", cam); sc.collection.objects.link(co); sc.camera = co
    if asp < 1: cam.sensor_fit = 'VERTICAL'
    d = Vector(VISTA.get(name, (0.42, -1, 0.42))).normalized(); fov = 2*math.atan(18/cam.lens)
    dist = R/math.sin(fov/2)*DIST.get(name, 0.78)
    co.location = ctr+d*dist; co.rotation_euler = (ctr-co.location).to_track_quat('-Z', 'Y').to_euler(); cam.clip_end = dist*10
    sc.render.filepath = f"{OUT}/{name}.png"; bpy.ops.render.render(write_still=True)
if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for n in names or list(MODELOS):
        try:
            A.reset(); MODELOS[n](); render(n); print("RENDER", n, flush=True)
        except Exception as e:
            import traceback; traceback.print_exc(); print("FAIL", n, e, flush=True)
