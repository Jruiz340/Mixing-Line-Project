# Blender 4.2 headless: lee animales/*.json (los MISMOS datos del .txt) y renderiza vistas con fondo transparente.
# Uso: blender -b -P render_blender.py -- <carpeta_json> <carpeta_salida> <samples> nombre1 nombre2 ...
# Conversión de ejes Roblox -> Blender: B = (x, -z, y)  (Roblox Y arriba / mira a -Z  ->  Blender Z arriba / mira a +Y)
import bpy, sys, json, math, os
from mathutils import Matrix, Vector
argv = sys.argv[sys.argv.index("--")+1:]
MODO, JDIR, OUT, SAMPLES, NOMBRES = argv[0], argv[1], argv[2], int(argv[3]), argv[4:]
os.makedirs(OUT, exist_ok=True)
P = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))
def lin(h):
    h = h.lstrip("#"); c = [int(h[i:i+2], 16)/255 for i in (0, 2, 4)]
    return [x/12.92 if x <= 0.04045 else ((x+0.055)/1.055)**2.4 for x in c]
def rot_roblox(rx, ry, rz):
    return Matrix.Rotation(math.radians(rx), 3, 'X') @ Matrix.Rotation(math.radians(ry), 3, 'Y') @ Matrix.Rotation(math.radians(rz), 3, 'Z')
MATS = {}
def material(col, kind):
    k = (col, kind)
    if k in MATS: return MATS[k]
    m = bpy.data.materials.new(f"{kind}_{col}"); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*lin(col), 1)
    rough = {"Plastic": 0.55, "Fabric": 0.95, "Leather": 0.6, "Metal": 0.35, "Wood": 0.75, "SmoothPlastic": 0.22, "Glass": 0.1}.get(kind, 0.6)
    b.inputs["Roughness"].default_value = rough
    if kind == "Metal": b.inputs["Metallic"].default_value = 0.85
    if kind == "Fabric": b.inputs["Sheen Weight"].default_value = 0.4
    if kind == "Plastic": b.inputs["Specular IOR Level"].default_value = 0.35
    if kind == "SmoothPlastic": b.inputs["Specular IOR Level"].default_value = 0.6; b.inputs["Coat Weight"].default_value = 0.35
    if kind in ("Snow", "Sand", "Mud"): b.inputs["Roughness"].default_value = 0.92; b.inputs["Sheen Weight"].default_value = 0.25 if kind == "Snow" else 0.0
    if kind == "Grass": b.inputs["Roughness"].default_value = 0.9; b.inputs["Sheen Weight"].default_value = 0.3
    if kind == "Neon":
        b.inputs["Emission Color"].default_value = (*lin(col), 1); b.inputs["Emission Strength"].default_value = 1.6
    if kind == "Ice": b.inputs["Roughness"].default_value = 0.15; b.inputs["Transmission Weight"].default_value = 0.35
    if kind == "Glass":
        b.inputs["Alpha"].default_value = 0.45
        try: m.surface_render_method = 'BLENDED'
        except Exception: pass
        try: m.blend_method = 'BLEND'
        except Exception: pass
    MATS[k] = m; return m
def reset():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
    for me in list(bpy.data.meshes): bpy.data.meshes.remove(me)
    for l in list(bpy.data.lights): bpy.data.lights.remove(l)
    for c in list(bpy.data.cameras): bpy.data.cameras.remove(c)
def construir(d):
    for p in d["parts"]:
        bpy.ops.mesh.primitive_cube_add(size=1); o = bpy.context.object; o.name = p["name"]
        S = Matrix.Diagonal((*p["size"], 1.0)).to_3x3()
        M3 = P @ rot_roblox(*p["rot"]) @ S @ P.transposed()
        c = P @ Vector(p["center"])
        o.matrix_world = Matrix.Translation(c) @ M3.to_4x4()
        bv = o.modifiers.new("b", 'BEVEL'); bv.width = min(0.06 if min(p["size"]) > 0.6 else 0.03, min(p["size"])*0.18); bv.segments = 2
        o.data.materials.append(material(p["color"], p["material"]))
def escena():
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = SAMPLES; sc.cycles.use_denoising = True
    sc.render.film_transparent = True; sc.render.threads_mode = 'FIXED'; sc.render.threads = 8
    sc.view_settings.view_transform = 'Standard'; sc.view_settings.look = 'None'
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.62, 0.6, 0.58, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.8
def luces(ctr, R):
    def area(nm, off, e, size, col):
        L = bpy.data.lights.new(nm, 'AREA'); L.energy = e*R*R; L.size = size*R; L.color = col
        ob = bpy.data.objects.new(nm, L); bpy.context.scene.collection.objects.link(ob); ob.location = ctr + Vector(off)*R
        ob.rotation_euler = (ctr - ob.location).to_track_quat('-Z', 'Y').to_euler()
    area("key", (-1.6, 2.2, 2.4), 95, 2.2, (1, 0.96, 0.9)); area("fill", (2.2, 1.2, 0.8), 22, 3.0, (0.9, 0.95, 1))
    area("rim", (0.8, -2.6, 1.8), 45, 1.6, (1, 0.95, 0.88)); area("top", (0, 0, 3.0), 25, 3.0, (1, 1, 1))
def camara(ctr, direc, escala, res, nombre, persp=None):
    sc = bpy.context.scene
    cam = bpy.data.cameras.new("c"); cam.clip_end = 500
    if persp: cam.type = 'PERSP'; cam.lens = persp[0]; dist = persp[1]
    else: cam.type = 'ORTHO'; cam.ortho_scale = escala; dist = 60
    co = bpy.data.objects.new("c", cam); sc.collection.objects.link(co); sc.camera = co
    d = Vector(direc).normalized(); co.location = ctr + d*dist
    co.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    sc.render.resolution_x, sc.render.resolution_y = res
    sc.render.filepath = f"{OUT}/{nombre}.png"; bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(co, do_unlink=True)
def cabana(alto):
    sc = bpy.context.scene; sc.render.film_transparent = False
    w = sc.world.node_tree; bg = w.nodes["Background"]; bg.inputs[0].default_value = (*lin("#5E3B2A"), 1); bg.inputs[1].default_value = 0.25
    bpy.ops.mesh.primitive_plane_add(size=80); fl = bpy.context.object
    m = bpy.data.materials.new("suelo"); m.use_nodes = True; n = m.node_tree; b = n.nodes["Principled BSDF"]
    br = n.nodes.new("ShaderNodeTexBrick"); br.offset = 0.5; br.squash = 1.0; br.inputs["Scale"].default_value = 0.25
    br.inputs["Color1"].default_value = (*lin("#9C6E48"), 1); br.inputs["Color2"].default_value = (*lin("#8A5F3D"), 1)
    br.inputs["Mortar"].default_value = (*lin("#5A3B25"), 1); br.inputs["Mortar Size"].default_value = 0.012
    br.inputs["Brick Width"].default_value = 4.0; br.inputs["Row Height"].default_value = 0.5
    tc = n.nodes.new("ShaderNodeTexCoord"); n.links.new(tc.outputs["Object"], br.inputs["Vector"])
    n.links.new(br.outputs["Color"], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = 0.7
    fl.data.materials.append(m)
    bpy.ops.mesh.primitive_plane_add(size=60, location=(0, -5.5, 15), rotation=(math.radians(90), 0, 0)); wl = bpy.context.object
    mw = bpy.data.materials.new("pared"); mw.use_nodes = True; nw = mw.node_tree; bw = nw.nodes["Principled BSDF"]
    br2 = nw.nodes.new("ShaderNodeTexBrick"); br2.offset = 0.37; br2.inputs["Scale"].default_value = 1.0
    br2.inputs["Color1"].default_value = (*lin("#4A2E1C"), 1); br2.inputs["Color2"].default_value = (*lin("#3E2717"), 1)
    br2.inputs["Mortar"].default_value = (*lin("#2A1A10"), 1); br2.inputs["Mortar Size"].default_value = 0.02
    br2.inputs["Brick Width"].default_value = 9.0; br2.inputs["Row Height"].default_value = 0.9
    tc3 = nw.nodes.new("ShaderNodeTexCoord"); nw.links.new(tc3.outputs["Object"], br2.inputs["Vector"])
    nw.links.new(br2.outputs["Color"], bw.inputs["Base Color"]); bw.inputs["Roughness"].default_value = 0.75
    wl.data.materials.append(mw)
    # foco cálido principal + relleno frío suave + contraluz
    def foco(nm, loc, tgt, e, col, ang, blend=0.6, soft=0.8):
        L = bpy.data.lights.new(nm, 'SPOT'); L.energy = e; L.color = col; L.spot_size = math.radians(ang); L.spot_blend = blend; L.shadow_soft_size = soft
        o = bpy.data.objects.new(nm, L); sc.collection.objects.link(o); o.location = loc
        o.rotation_euler = (Vector(tgt) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    k = alto/5.3
    foco("foco", (-4*k, 8*k, 14*k), (0, -0.5*k, alto*0.55), 10000*k*k, (1, 0.88, 0.74), 30, blend=0.7)
    foco("pared", (0, 6*k, 12*k), (0, -5.5, alto*0.7), 2600*k*k, (1, 0.8, 0.58), 26, blend=0.9, soft=2)
    L2 = bpy.data.lights.new("llave", 'AREA'); L2.energy = 220*k*k; L2.size = 3*k; L2.color = (1, 0.9, 0.78)
    o2 = bpy.data.objects.new("llave", L2); sc.collection.objects.link(o2); o2.location = (-6*k, 7*k, 6*k)
    o2.rotation_euler = (Vector((0, 0, alto*0.55)) - o2.location).to_track_quat('-Z', 'Y').to_euler()
    foco("contra", (4*k, -4*k, 10*k), (0, 0, alto*0.6), 2500*k*k, (1, 0.88, 0.7), 40, soft=1.5)
    L = bpy.data.lights.new("relleno", 'AREA'); L.energy = 260*k*k; L.size = 6*k; L.color = (0.8, 0.88, 1)
    o = bpy.data.objects.new("relleno", L); sc.collection.objects.link(o); o.location = (7*k, 6*k, 4*k)
    o.rotation_euler = (Vector((0, 0, alto*0.5)) - o.location).to_track_quat('-Z', 'Y').to_euler()
for n in NOMBRES:
    reset(); escena(); d = json.load(open(f"{JDIR}/mentor_{n}.json")); construir(d)
    tx, ty, tz = d["totalSize"]; ctr = P @ Vector((0, ty/2, 0)); R_ = max(tx, ty, tz)
    if MODO == "rapido":
        luces(ctr, R_); camara(ctr, (-0.8, 0.95, 0.4), R_*1.16, (700, 700), f"{n}_34")
    elif MODO == "vistas":
        luces(ctr, R_); esc = R_*1.12
        camara(ctr, (0, 1, 0), esc, (1000, 1000), f"{n}_frente")
        camara(ctr, (-1, 0, 0), esc, (1000, 1000), f"{n}_lado")
        camara(ctr, (-0.8, 0.95, 0.4), esc*1.04, (1000, 1000), f"{n}_34")
        camara(ctr, (0.15, -1, 0.1), esc, (1000, 1000), f"{n}_atras")
    else:
        ef = max(ty, tx*1.3, tz*0.9)                   # v2: los golems anchos y bajos (cangrejo, rana, tortuga, nube) no se cortan
        ef = float(os.environ.get('HERO_EF', ef))
        cabana(ef)
        tgt = Vector((0.25, 0, ty*0.5 if ef == ty else ty*0.62))
        camara(tgt, tuple(float(v) for v in os.environ.get('HERO_DIR', '-0.62,1,0.13').split(',')), 0, (1400, 1600), f"{n}_heroe", persp=(50, ef*2.15))
    print("RENDER", n, MODO, flush=True)
