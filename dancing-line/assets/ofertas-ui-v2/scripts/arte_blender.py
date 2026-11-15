# Arte ilustrado 3D para OFERTAS v2 (Blender 4.2, Cycles CPU, fondo transparente). Modelos originales, procedurales.
# uso: blender -b -P arte_blender.py -- [--samples N] [--res R] [nombres...]
import sys, os, math, random
sys.path.insert(0, "/workspace/dl-assets-v2/scripts")
import bpy, bmesh
from mathutils import Vector, Matrix
import kit
from kit import box, cyl, cone, sphere, ico, torus, profile_lathe, extrude_poly, bevel, hexrgb, rad, place
OUT = "/workspace/ofertas-ui-v2/render_raw"
argv = sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
SAMPLES = int(argv[argv.index("--samples")+1]) if "--samples" in argv else 64
RES = int(argv[argv.index("--res")+1]) if "--res" in argv else 768
names = [a for a in argv if not a.startswith("--") and not a.isdigit()]

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True); kit.ASSET.clear(); MATS.clear()
MATS = {}
def mat(name, col="#FFFFFF", metal=0.0, rough=0.5, emit=0.0, ecol=None, trans=0.0, coat=0.0, sheen=0.0, alpha=1.0, ior=1.45):
    key = (name, col, metal, rough, emit, trans, coat, sheen)
    if key in MATS: return MATS[key]
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*srgb2lin(hexrgb(col)), 1)
    b.inputs["Metallic"].default_value = metal; b.inputs["Roughness"].default_value = rough
    if emit > 0:
        b.inputs["Emission Color"].default_value = (*srgb2lin(hexrgb(ecol or col)), 1); b.inputs["Emission Strength"].default_value = emit
    if trans > 0: b.inputs["Transmission Weight"].default_value = trans; b.inputs["IOR"].default_value = ior
    if coat > 0: b.inputs["Coat Weight"].default_value = coat; b.inputs["Coat Roughness"].default_value = 0.05
    if sheen > 0: b.inputs["Sheen Weight"].default_value = sheen; b.inputs["Sheen Tint"].default_value = (1, 0.85, 0.9, 1)
    MATS[key] = m; return m
def srgb2lin(c): return tuple(((x+0.055)/1.055)**2.4 if x > 0.04045 else x/12.92 for x in c)
def M(o, m, smooth=True, ang=40):
    o.data.materials.clear(); o.data.materials.append(m)
    if smooth:
        for p in o.data.polygons: p.use_smooth = True
        try:
            bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o
            bpy.ops.object.shade_smooth_by_angle(angle=rad(ang))
        except Exception: pass
    return o
def bv(o, w=0.05, seg=3, ang=35): return bevel(o, w, seg, ang)
def sub_s(o, lv=2):
    m = o.modifiers.new("ss", 'SUBSURF'); m.levels = lv; m.render_levels = lv; kit.bake_mods(o); return o
# materiales base
def ORO(): return mat("oro", "#F2C04E", 1.0, 0.22)
def ORO_OSC(): return mat("oro_osc", "#C68A2A", 1.0, 0.3)
def MADERA(): return mat("madera", "#8A5530", 0.0, 0.62)
def MADERA_OSC(): return mat("madera_osc", "#5A3420", 0.0, 0.7)
def HIERRO(): return mat("hierro", "#3A3330", 0.6, 0.45)

def nota_pts(s=1.0, cx=0, cy=0):
    """silueta de corchea (x,y) para extruir"""
    pts = []
    for i in range(20):  # cabeza elíptica inclinada
        a = 2*math.pi*i/20; x = 0.36*math.cos(a); y = 0.25*math.sin(a)
        r = math.radians(-22); pts.append((x*math.cos(r)-y*math.sin(r), x*math.sin(r)+y*math.cos(r)))
    head = [(x-0.12, y) for x, y in pts]
    return head
def nota_obj(s=1.0, loc=(0,0,0), rot=(0,0,0), depth=0.22, m=None):
    head = extrude_poly([(x*s, y*s) for x, y in nota_pts()], depth*s)
    stem = box((0.11*s, depth*s, 1.25*s), (0.17*s, 0, 0.62*s))
    place(head, (-0.12*s*0, 0, 0), (90, 0, 0))
    # bandera curva
    fl = [(0.11, 1.25), (0.20, 1.25), (0.42, 1.02), (0.56, 0.78), (0.50, 0.55), (0.44, 0.70), (0.30, 0.92), (0.11, 1.02)]
    flag = extrude_poly([(x*s, y*s) for x, y in fl], depth*s); place(flag, (0.06*s, 0, 0), (90, 0, 0))
    parts = [head, stem, flag]
    for p in parts:
        bv(p, 0.035*s, 3, 30); place(p, loc, rot)
        if m: M(p, m)
    return parts

# ------------------------------------------------------------------ modelos
def cofre(abierto=0.0, brillo=True):
    W, D, H = 2.0, 1.3, 1.05
    base = box((W, D, H), (0, 0, H/2)); bv(base, 0.06, 3); M(base, MADERA())
    for z in (0.33, 0.68):  # ranuras de tablones
        g = box((W+0.01, D+0.01, 0.025), (0, 0, z)); M(g, MADERA_OSC(), False)
    for x in (-0.62, 0.62):
        b = box((0.2, D+0.06, H+0.04), (x, 0, H/2)); bv(b, 0.03, 2); M(b, ORO())
    for x in (-1, 1):
        for y in (-1, 1):
            c = box((0.16, 0.16, H+0.06), (x*(W/2-0.05), y*(D/2-0.05), H/2)); bv(c, 0.04, 2); M(c, ORO_OSC())
    lock = box((0.34, 0.08, 0.42), (0, -D/2-0.04, H-0.18)); bv(lock, 0.04, 3); M(lock, ORO())
    kh = cyl(0.05, 0.1, (0, -D/2-0.08, H-0.14), (90, 0, 0)); M(kh, HIERRO())
    # tapa: medio cilindro con bisagra atrás
    lid_parts = []
    lid = cyl(D/2, W, (0, 0, 0), (0, 90, 0), seg=32)
    bm = bmesh.new(); bm.from_mesh(lid.data)
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:]+bm.edges[:]+bm.faces[:], plane_co=(0, 0, 0), plane_no=(0, 0, -1), clear_outer=True)
    bmesh.ops.contextual_create(bm, geom=[e for e in bm.edges if e.is_boundary])
    bm.to_mesh(lid.data); bm.free(); bv(lid, 0.05, 3); M(lid, MADERA()); lid_parts.append(lid)
    for x in (-0.62, 0.62):
        b = cyl(D/2+0.03, 0.2, (x, 0, 0), (0, 90, 0), seg=32)
        bm = bmesh.new(); bm.from_mesh(b.data)
        bmesh.ops.bisect_plane(bm, geom=bm.verts[:]+bm.edges[:]+bm.faces[:], plane_co=(0, 0, 0), plane_no=(0, 0, -1), clear_outer=True)
        bmesh.ops.contextual_create(bm, geom=[e for e in bm.edges if e.is_boundary]); bm.to_mesh(b.data); bm.free(); M(b, ORO()); lid_parts.append(b)
    hinge = Vector((0, D/2, H))
    for p in lid_parts:
        p.location = (0, 0, H); kit._apply_tf(p)
        T = Matrix.Translation(hinge) @ Matrix.Rotation(rad(-abierto), 4, 'X') @ Matrix.Translation(-hinge)
        p.data.transform(T); p.data.update()
    if abierto > 0 and brillo:
        glow = box((W-0.2, D-0.2, 0.05), (0, 0, H-0.08)); M(glow, mat("luz", "#FFE7A0", 0, 0.5, 18, "#FFD25A"), False)
        rng = random.Random(3)
        for i in range(26):
            x = rng.uniform(-0.8, 0.8); y = rng.uniform(-0.45, 0.45); z = H - 0.05 + 0.18*(1-abs(x)/0.9)*(1-abs(y)/0.5) + rng.uniform(0, 0.06)
            c = cyl(0.13, 0.04, (x, y, z), (rng.uniform(-35, 35), rng.uniform(-35, 35), 0), seg=20); M(c, ORO())
        nota_obj(0.45, (0.05, 0.0, H+0.18), (0, 12, 0), m=ORO())
        L = bpy.data.lights.new("in", 'POINT'); L.energy = 260; L.color = (1, 0.8, 0.45); L.shadow_soft_size = 0.4
        ob = bpy.data.objects.new("in", L); bpy.context.scene.collection.objects.link(ob); ob.location = (0, -0.1, H+0.45)

def bolsa():
    prof = [(0.001, 0), (0.45, 0.02), (0.78, 0.22), (0.92, 0.55), (0.86, 0.9), (0.62, 1.15), (0.36, 1.3), (0.3, 1.38)]
    b = profile_lathe(prof, seg=40); sub_s(b, 1)
    for v in b.data.vertices:  # pliegues suaves
        a = math.atan2(v.co.y, v.co.x); k = max(0, (v.co.z-0.6))*0.06; v.co.x += math.cos(a)*math.sin(a*7)*k; v.co.y += math.sin(a)*math.sin(a*7)*k
    M(b, mat("terciopelo", "#7E1430", 0, 0.62, sheen=0.25))
    neck = []
    prof2 = [(0.3, 1.36), (0.34, 1.45), (0.52, 1.62), (0.6, 1.66)]
    n = profile_lathe(prof2, seg=40, cap_top=False, cap_bot=False); kit.solidify(n, 0.03)
    for v in n.data.vertices:
        a = math.atan2(v.co.y, v.co.x)
        if v.co.z > 1.5: v.co.z += 0.05*math.sin(a*9)
    M(n, mat("terciopelo", "#7E1430", 0, 0.62, sheen=0.25))
    t = torus(0.33, 0.06, (0, 0, 1.39), seg=40, seg2=12); M(t, ORO())
    # emblema nota en el frente
    nota_obj(0.42, (-0.05, -0.86, 0.36), (0, 0, 0), depth=0.12, m=ORO())
    rng = random.Random(5)
    for (x, y, rx, ry) in ((0.95, -0.55, 70, 20), (-0.95, -0.5, 75, -25), (0.55, -0.95, 85, 5)):
        moneda_obj(0.3, (x, y, 0.3), (rx, ry, rng.uniform(-30, 30)))
def moneda_obj(r=1.0, loc=(0,0,0), rot=(0,0,0)):
    c = cyl(r, 0.18*r, (0, 0, 0), seg=40); bv(c, 0.04*r, 3); M(c, ORO())
    rim = torus(r*0.82, 0.03*r, (0, 0, 0.09*r), seg=40, seg2=8); M(rim, ORO_OSC())
    ps = nota_obj(r*0.5, (-0.08*r, 0, 0.09*r - 0.0), (-90, 0, 0), depth=0.08)
    for p in ps: M(p, ORO_OSC())
    for o in [c, rim]+ps:
        o.data.transform(Matrix.Translation(Vector(loc)) @ Matrix.Rotation(rad(rot[2]), 4, 'Z') @ Matrix.Rotation(rad(rot[1]), 4, 'Y') @ Matrix.Rotation(rad(rot[0]), 4, 'X')); o.data.update()
def moneda(): moneda_obj(1.0, (0, 0, 1.0), (75, 0, 15))
def pocion():
    prof = [(0.001, 0.0), (0.45, 0.03), (0.78, 0.25), (0.86, 0.62), (0.7, 1.0), (0.3, 1.25), (0.24, 1.32), (0.24, 1.78), (0.3, 1.84), (0.3, 1.9), (0.001, 1.9)]
    g = profile_lathe(prof[:-1], seg=48, cap_top=False); kit.solidify(g, 0.035); M(g, mat("vidrio", "#F4FBFF", 0, 0.0, trans=1.0, ior=1.3))
    liq = [(0.001, 0.06), (0.42, 0.08), (0.72, 0.28), (0.79, 0.62), (0.7, 0.86), (0.001, 0.86)]
    l = profile_lathe(liq, seg=48); M(l, mat("liquido", "#F29A1E", 0, 0.15, 0.9, "#FFA21E", trans=0.0))
    ck = cyl(0.21, 0.32, (0, 0, 1.95), seg=24, r2=0.25); bv(ck, 0.03, 2); M(ck, mat("corcho", "#B07A48", 0, 0.8))
    rope = torus(0.27, 0.035, (0, 0, 1.4), seg=32, seg2=8); M(rope, ORO())
    rayo = extrude_poly([(0.05, 0.42), (-0.16, 0.0), (0.0, 0.0), (-0.08, -0.38), (0.18, 0.06), (0.02, 0.06), (0.12, 0.42)], 0.06)
    rayo.data.transform(Matrix.Scale(1.5, 4)); place(rayo, (0, -0.86, 0.55), (90, 0, 0)); bv(rayo, 0.015, 2); M(rayo, mat("luz2", "#FFF4C8", 0, 0.3, 4, "#FFE08A"))
    L = bpy.data.lights.new("in", 'POINT'); L.energy = 40; L.color = (1, 0.75, 0.3); ob = bpy.data.objects.new("in", L); bpy.context.scene.collection.objects.link(ob); ob.location = (0, 0, 0.5)
def farol(dorado=True):
    MAT = ORO() if dorado else MADERA()
    TRIM = ORO_OSC() if dorado else mat("madera_osc", "#4A2A18", 0, 0.7)
    b = cyl(0.62, 0.18, (0, 0, 0.09), seg=6); bv(b, 0.03, 2); M(b, MAT)
    b2 = cyl(0.52, 0.1, (0, 0, 0.23), seg=6); bv(b2, 0.02, 2); M(b2, TRIM)
    for i in range(6):
        a = math.pi*2*i/6; p = box((0.07, 0.07, 1.1), (0.5*math.cos(a), 0.5*math.sin(a), 0.82)); M(p, MAT)
    gl = cyl(0.48, 1.05, (0, 0, 0.8), seg=6); M(gl, mat("vidrio_c", "#FFF1D0", 0, 0.08, trans=0.9))
    top = cyl(0.6, 0.12, (0, 0, 1.4), seg=6); bv(top, 0.03, 2); M(top, MAT)
    roof = cone(0.66, 0.5, (0, 0, 1.71), seg=6); bv(roof, 0.03, 2); M(roof, TRIM if not dorado else MAT)
    knob = sphere(0.09, (0, 0, 2.0), seg=16, rings=10); M(knob, MAT)
    ring = torus(0.2, 0.04, (0, 0, 2.25), (90, 0, 0), seg=32, seg2=8); M(ring, MAT)
    fl = sphere(0.16, (0, 0, 0.72), scale=(1, 1, 1.9), seg=20, rings=12); M(fl, mat("llama", "#FFF2B0", 0, 0.5, 25, "#FFB040"))
    cnd = cyl(0.12, 0.35, (0, 0, 0.45), seg=16); M(cnd, mat("vela", "#F4E6CC", 0, 0.6))
    L = bpy.data.lights.new("in", 'POINT'); L.energy = 120; L.color = (1, 0.7, 0.35); L.shadow_soft_size = 0.2
    ob = bpy.data.objects.new("in", L); bpy.context.scene.collection.objects.link(ob); ob.location = (0, 0, 0.85)
def farol_dorado(): farol(True)
def farolillo(): farol(False)
def corchea():
    ps = nota_obj(1.3, (0, 0, 0.2), (0, 0, 0), depth=0.3, m=mat("lacado_az", "#5A5CF0", 0, 0.18, coat=1.0))
def nenufar():
    pad = cyl(1.2, 0.1, (0, 0, 0.05), seg=48)
    bm = bmesh.new(); bm.from_mesh(pad.data)
    for v in bm.verts:
        a = math.atan2(v.co.y, v.co.x)
        if -0.35 < a < 0.0 and (v.co.x**2+v.co.y**2) > 0.01: v.co.x *= 0.15; v.co.y *= 0.15
    bm.to_mesh(pad.data); bm.free(); bv(pad, 0.04, 2); M(pad, mat("hoja", "#3E8C3A", 0, 0.35, coat=0.6))
    rng = random.Random(2)
    for ring_, n, s, tilt, col in ((0, 9, 0.5, 38, "#F7B6CF"), (1, 7, 0.38, 18, "#F07AA8")):
        for i in range(n):
            a = 2*math.pi*(i+0.5*ring_)/n
            p = sphere(s, (0, 0, 0), scale=(0.38, 1.0, 0.16), seg=20, rings=12)
            p.data.transform(Matrix.Translation((0, s*0.95, 0))); p.data.transform(Matrix.Rotation(rad(tilt), 4, 'X'))
            p.data.transform(Matrix.Rotation(a, 4, 'Z')); p.data.transform(Matrix.Translation((0.1, -0.15, 0.16 + 0.06*ring_))); p.data.update()
            M(p, mat("petalo"+col, col, 0, 0.4, sheen=0.5))
    c = sphere(0.16, (0.1, -0.15, 0.3), seg=16, rings=10); M(c, mat("polen", "#FFD24A", 0, 0.5, 0.5, "#FFC23A"))
def neon_lima():
    pts = [(-1.2, 0, 0.2), (-0.4, 0, 0.2), (-0.4, 0, 0.9), (0.4, 0, 0.9), (0.4, 0, 1.6), (1.2, 0, 1.6)]
    cu = bpy.data.curves.new("n", 'CURVE'); cu.dimensions = '3D'; sp = cu.splines.new('POLY'); sp.points.add(len(pts)-1)
    for i, p in enumerate(pts): sp.points[i].co = (*p, 1)
    cu.bevel_depth = 0.16; cu.bevel_resolution = 6
    o = bpy.data.objects.new("neon", cu); bpy.context.scene.collection.objects.link(o)
    o.data.materials.append(mat("neon", "#9BE81E", 0, 0.3, 2.2, "#8CE01A"))
    for p in (pts[0], pts[-1]):
        c = sphere(0.2, p, seg=20, rings=12); M(c, mat("cap", "#2A2A2A", 0.6, 0.3))
def gafas():
    for x in (-0.62, 0.62):
        l = cyl(0.5, 0.1, (x, 0, 1.0), (90, 0, 0), seg=40); l.scale = (1, 1, 1); kit._apply_tf(l)
        l.data.transform(Matrix.Scale(0.78, 4, (0, 0, 1))); l.data.transform(Matrix.Translation((0, 0, 0.22))); l.data.update()
        M(l, mat("lente", "#1B2233", 0.3, 0.05, coat=1.0))
        f = torus(0.5, 0.06, (x, 0, 1.0), (90, 0, 0), seg=40, seg2=10); f.data.transform(Matrix.Translation((-x, 0, -1.0))); f.data.transform(Matrix.Scale(0.78, 4, (0, 0, 1)))
        f.data.transform(Matrix.Translation((x, 0, 1.0))); f.data.update(); M(f, ORO())
    br = torus(0.2, 0.05, (0, 0, 1.2), (90, 0, 0), seg=24, seg2=8); M(br, ORO())
    for x in (-1, 1):
        a = box((0.06, 0.5, 0.06), (x*1.1, 0.25, 1.15)); M(a, ORO())
def acero():
    c = box((1.6, 1.6, 1.6), (0, 0, 0.8)); bv(c, 0.12, 4); M(c, mat("acero", "#B8C2CC", 1.0, 0.28))
    for (x, y, z) in ((0, -0.81, 0.8), (0.81, 0, 0.8), (0, 0, 1.61)):
        p = box((1.0 if x == 0 else 0.04, 1.0 if y == 0 else 0.04, 1.0 if z < 1.6 else 0.04), (x, y, z)); bv(p, 0.015, 2); M(p, mat("acero_o", "#7D8894", 1.0, 0.4))
    for sx in (-1, 1):
        for sz in (-1, 1):
            r = sphere(0.07, (sx*0.62, -0.82, 0.8+sz*0.62), seg=12, rings=8); M(r, mat("rem", "#D8DEE4", 1, 0.2))
def caja_notas():
    W = 1.8
    c = box((W, W, W*0.85), (0, 0, W*0.425)); bv(c, 0.04, 2); M(c, MADERA())
    for s in (-1, 1):
        for axis in ("x", "y"):
            for z in (0.08, W*0.85-0.08):
                b = box((W+0.04, 0.16, 0.16) if axis == "x" else (0.16, W+0.04, 0.16), (0, s*(W/2), z) if axis == "x" else (s*(W/2), 0, z)); bv(b, 0.03, 2); M(b, MADERA_OSC())
    for x in (-1, 1):
        for y in (-1, 1):
            p = box((0.18, 0.18, W*0.85+0.02), (x*W/2, y*W/2, W*0.425)); bv(p, 0.03, 2); M(p, MADERA_OSC())
    plate = cyl(0.55, 0.08, (0, -W/2-0.05, W*0.43), (90, 0, 0), seg=40); bv(plate, 0.02, 2); M(plate, ORO())
    nota_obj(0.55, (-0.06, -W/2-0.12, W*0.43-0.32), (0, 0, 0), depth=0.08, m=mat("oscuro", "#3A2414", 0, 0.5))
def regalo():
    b = box((1.6, 1.6, 1.3), (0, 0, 0.65)); bv(b, 0.05, 3); M(b, mat("verde_caja", "#2F6B3A", 0, 0.45, coat=0.4))
    lid = box((1.72, 1.72, 0.3), (0, 0, 1.38)); bv(lid, 0.05, 3); M(lid, mat("verde_caja", "#2F6B3A", 0, 0.45, coat=0.4))
    for r in ((0.28, 1.76, 1.62), (1.76, 0.28, 1.62)):
        rb = box((r[0], r[1], r[2]+0.04), (0, 0, 0.78)); M(rb, ORO())
    for a in (-35, 35, 145, 215):
        lp = torus(0.3, 0.08, (0, 0, 0), (90, 0, 0), seg=32, seg2=10); lp.data.transform(Matrix.Scale(1.5, 4, (1, 0, 0)))
        lp.data.transform(Matrix.Translation((0.4, 0, 0.0))); lp.data.transform(Matrix.Rotation(rad(25), 4, 'Y'))
        lp.data.transform(Matrix.Rotation(rad(a), 4, 'Z')); lp.data.transform(Matrix.Translation((0, 0, 1.6))); lp.data.update(); M(lp, ORO())
    k = sphere(0.16, (0, 0, 1.62), seg=16, rings=10); M(k, ORO())
def pedestal():
    prof = [(0.001, 0), (1.9, 0), (1.9, 0.14), (1.78, 0.2), (1.62, 0.24), (1.55, 0.7), (1.7, 0.78), (1.7, 0.9), (0.001, 0.9)]
    p = profile_lathe(prof, seg=96); bv(p, 0.02, 2, 20); M(p, MADERA_OSC())
    for (r, z, t) in ((1.9, 0.14, 0.045), (1.7, 0.9, 0.05), (1.56, 0.26, 0.03)):
        tr = torus(r, t, (0, 0, z), seg=96, seg2=10); M(tr, ORO())
    top = cyl(1.62, 0.04, (0, 0, 0.91), seg=96); M(top, mat("fieltro", "#1F3A24", 0, 0.85, sheen=0.1))
    rg = torus(1.2, 0.025, (0, 0, 0.94), seg=96, seg2=8); M(rg, mat("runa", "#FFE08A", 0, 0.4, 6, "#FFC94A"))
    for i in range(12):  # tachuelas
        a = 2*math.pi*i/12; s = sphere(0.06, (1.6*math.cos(a), 1.6*math.sin(a), 0.5), seg=12, rings=8); M(s, ORO())
def cartel():
    b = box((3.2, 0.22, 1.3), (0, 0, 1.0)); bv(b, 0.06, 3); M(b, MADERA())
    for z in (0.62, 1.0, 1.38):
        g = box((3.21, 0.23, 0.02), (0, 0, z)); M(g, MADERA_OSC(), False)
    fr = box((3.36, 0.18, 1.46), (0, 0.04, 1.0)); bv(fr, 0.05, 3); M(fr, MADERA_OSC())
    for x in (-1, 1):
        for z in (-1, 1):
            c = box((0.32, 0.26, 0.32), (x*1.55, -0.02, 1.0+z*0.6)); bv(c, 0.05, 3); M(c, ORO())
        r = cyl(0.04, 1.2, (x*1.2, 0, 2.2), (0, x*12, 0), seg=10); M(r, mat("cuerda", "#C9A46A", 0, 0.9))
        h = torus(0.1, 0.03, (x*1.2, 0, 1.68), (90, 0, 0), seg=20, seg2=6); M(h, HIERRO())
def sello():
    d = cyl(1.0, 0.22, (0, 0, 0), (90, 0, 0), seg=64)
    for v in d.data.vertices:
        a = math.atan2(v.co.z, v.co.x); r = math.hypot(v.co.x, v.co.z)
        if r > 0.6: k = 1+0.07*math.sin(a*11)+0.04*math.sin(a*5+1); v.co.x *= k; v.co.z *= k
    bv(d, 0.06, 3); M(d, mat("cera", "#A3242C", 0, 0.32, coat=0.5))
    rg = torus(0.7, 0.05, (0, -0.12, 0), (90, 0, 0), seg=64, seg2=10); M(rg, mat("cera2", "#7E1820", 0, 0.4))
    d.location = (0, 0, 1.0); kit._apply_tf(d); rg.location = (0, 0, 1.0); kit._apply_tf(rg)
def estante():
    b = box((8.0, 1.0, 0.28), (0, 0, 1.0)); bv(b, 0.06, 3); M(b, MADERA())
    lip = box((8.0, 0.1, 0.12), (0, -0.52, 1.18)); bv(lip, 0.03, 2); M(lip, MADERA_OSC())
    for x in (-3.2, 3.2):
        br = extrude_poly([(0, 0), (0.9, 0), (0, -0.9)], 0.14); place(br, (x, -0.4, 0.86), (90, 0, 90)); bv(br, 0.03, 2); M(br, HIERRO())
    for x in (-3.9, 3.9):
        c = box((0.2, 1.04, 0.32), (x, 0, 1.0)); bv(c, 0.04, 2); M(c, ORO())
MODELOS = {
    "cartel": cartel, "sello_cera": sello, "estante": estante,
    "cofre_cerrado": lambda: cofre(0), "cofre_entreabierto": lambda: cofre(28), "cofre_abierto": lambda: cofre(72),
    "bolsa_notas": bolsa, "moneda_nota": moneda, "pocion_x2": pocion, "farol_dorado": farol_dorado, "farolillo": farolillo,
    "corchea": corchea, "nenufar": nenufar, "neon_lima": neon_lima, "gafas_sol": gafas, "acero": acero,
    "caja_notas": caja_notas, "regalo": regalo, "pedestal": pedestal,
}
VISTA = {"cartel": (0, -1, 0.12), "sello_cera": (0.05, -1, 0.08), "estante": (0, -1, 0.35), "pedestal": (0, -1, 0.26), "moneda_nota": (0.2, -1, 0.3), "corchea": (0.15, -1, 0.2), "neon_lima": (0.1, -1, 0.25), "gafas_sol": (0.25,-1,0.25)}

def render(name):
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = SAMPLES
    sc.cycles.use_denoising = True; sc.render.film_transparent = True; sc.cycles.max_bounces = 8; sc.cycles.transmission_bounces = 8
    sc.render.threads_mode = 'FIXED'; sc.render.threads = 8
    ASP = {"pedestal": 1.75, "estante": 6.0, "cartel": 2.2}
    wide = name in ASP; asp = ASP.get(name, 1.0)
    sc.render.resolution_x = int(RES*min(asp, 2.0)) if wide else RES; sc.render.resolution_y = int(sc.render.resolution_x/asp) if wide else RES
    try: sc.view_settings.view_transform = 'AgX'; sc.view_settings.look = 'AgX - Punchy'
    except Exception: sc.view_settings.view_transform = 'Filmic'
    objs = [o for o in sc.objects if o.type in ('MESH', 'CURVE', 'FONT')]
    dg = bpy.context.evaluated_depsgraph_get(); pts = []
    for o in objs:
        oe = o.evaluated_get(dg); me = oe.to_mesh(); pts += [o.matrix_world @ v.co for v in me.vertices]; oe.to_mesh_clear()
    mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts))); mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    ctr = (mn+mx)/2; R = (mx-mn).length/2
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; bg = w.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (*srgb2lin(hexrgb("#C9A27A")), 1); bg.inputs[1].default_value = 0.9
    def area(nm, off, energy, size, col):
        L = bpy.data.lights.new(nm, 'AREA'); L.energy = energy*R*R; L.size = size*R; L.color = col
        ob = bpy.data.objects.new(nm, L); sc.collection.objects.link(ob); ob.location = ctr+Vector(off)*R
        ob.rotation_euler = (ctr-ob.location).to_track_quat('-Z', 'Y').to_euler()
    area("key", (-1.6, -2.2, 2.6), 140, 1.4, (1.0, 0.9, 0.78))
    area("fill", (2.4, -1.6, 0.8), 40, 2.4, (0.8, 0.88, 1.0))
    area("rim", (1.2, 2.6, 2.0), 220, 1.0, (1.0, 0.86, 0.6))
    area("top", (0, 0, 3.2), 60, 2.0, (1, 0.95, 0.9))
    cam = bpy.data.cameras.new("c"); cam.lens = 60; co = bpy.data.objects.new("c", cam); sc.collection.objects.link(co); sc.camera = co
    d = Vector(VISTA.get(name, (0.42, -1, 0.42))).normalized()
    fov = 2*math.atan(18/cam.lens)
    DIST = {"gafas_sol": 1.12, "pedestal": 0.72, "estante": 1.03, "cartel": 0.97, "neon_lima": 0.95}
    dist = R/math.sin(fov/2)*DIST.get(name, 0.78)
    co.location = ctr+d*dist; co.rotation_euler = (ctr-co.location).to_track_quat('-Z', 'Y').to_euler(); cam.clip_end = dist*10
    sc.render.filepath = f"{OUT}/{name}.png"; bpy.ops.render.render(write_still=True)
if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for n in names or list(MODELOS):
        reset(); MODELOS[n](); render(n); print("RENDER", n, flush=True)
