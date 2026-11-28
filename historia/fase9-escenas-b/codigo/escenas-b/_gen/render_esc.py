# Blender 4.2 headless: renderiza una escena JSON (Parts de Roblox ya en coordenadas de mundo).
# Uso: blender -b -P render_escena.py -- escena.json
# Conversión de ejes Roblox -> Blender: B = (x, -z, y).
import bpy, sys, json, math, os
from mathutils import Matrix, Vector
E = json.load(open(sys.argv[sys.argv.index("--") + 1]))
P = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))
def lin(h):
    h = h.lstrip("#"); c = [int(h[i:i+2], 16)/255 for i in (0, 2, 4)]
    return [x/12.92 if x <= 0.04045 else ((x+0.055)/1.055)**2.4 for x in c]
def rr(rx, ry, rz):
    return Matrix.Rotation(math.radians(rx), 3, 'X') @ Matrix.Rotation(math.radians(ry), 3, 'Y') @ Matrix.Rotation(math.radians(rz), 3, 'Z')
def B(v): return P @ Vector(v)
NEON = E.get("neon", 2.2)
MATS = {}
def material(col, kind, tr=0.0):
    k = (col, kind, round(tr, 2))
    if k in MATS: return MATS[k]
    m = bpy.data.materials.new(f"{kind}_{col}"); m.use_nodes = True; nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    base = (*lin(col), 1)
    rough = {"Plastic": 0.55, "Fabric": 0.92, "Leather": 0.55, "Metal": 0.32, "Wood": 0.72, "SmoothPlastic": 0.25, "Glass": 0.08, "Slate": 0.85}.get(kind, 0.6)
    b.inputs["Roughness"].default_value = rough
    if kind in ("Wood", "Fabric", "Slate", "Leather"):
        # variación sutil de tono (veta/tejido) para que no quede plano
        tc = nt.nodes.new("ShaderNodeTexCoord"); nz = nt.nodes.new("ShaderNodeTexNoise")
        nz.inputs["Scale"].default_value = {"Wood": 2.2, "Fabric": 9.0, "Slate": 3.0, "Leather": 6.0}[kind]
        nz.inputs["Detail"].default_value = 6
        if kind == "Wood":
            mp = nt.nodes.new("ShaderNodeMapping"); mp.inputs["Scale"].default_value = (1.0, 1.0, 9.0)
            nt.links.new(tc.outputs["Object"], mp.inputs["Vector"]); nt.links.new(mp.outputs["Vector"], nz.inputs["Vector"])
        else: nt.links.new(tc.outputs["Object"], nz.inputs["Vector"])
        mx = nt.nodes.new("ShaderNodeMix"); mx.data_type = 'RGBA'; mx.blend_type = 'MULTIPLY'
        ramp = nt.nodes.new("ShaderNodeValToRGB"); ramp.color_ramp.elements[0].color = (0.8, 0.8, 0.8, 1); ramp.color_ramp.elements[1].color = (1.12, 1.1, 1.08, 1)
        nt.links.new(nz.outputs["Fac"], ramp.inputs["Fac"])
        mx.inputs["Factor"].default_value = 1.0; mx.inputs[6].default_value = base
        nt.links.new(ramp.outputs["Color"], mx.inputs[7]); nt.links.new(mx.outputs[2], b.inputs["Base Color"])
        bump = nt.nodes.new("ShaderNodeBump"); bump.inputs["Strength"].default_value = 0.08 if kind != "Fabric" else 0.15
        nt.links.new(nz.outputs["Fac"], bump.inputs["Height"]); nt.links.new(bump.outputs["Normal"], b.inputs["Normal"])
    else:
        b.inputs["Base Color"].default_value = base
    if kind == "Metal": b.inputs["Metallic"].default_value = 0.85
    if kind == "Fabric": b.inputs["Sheen Weight"].default_value = 0.12
    if kind == "SmoothPlastic": b.inputs["Coat Weight"].default_value = 0.4
    if kind == "Neon":
        b.inputs["Base Color"].default_value = base
        b.inputs["Emission Color"].default_value = base; b.inputs["Emission Strength"].default_value = NEON
    if kind == "Glass" or tr > 0.05:
        b.inputs["Alpha"].default_value = max(0.15, 1 - tr)
        try: m.surface_render_method = 'BLENDED'
        except Exception: pass
    MATS[k] = m; return m
MESH = {}
def malla(shape):
    if shape in MESH: return MESH[shape]
    if shape == "Cylinder":
        bpy.ops.mesh.primitive_cylinder_add(vertices=40, radius=0.5, depth=1.0, end_fill_type="TRIFAN"); o = bpy.context.object
        o.data.transform(Matrix.Rotation(math.radians(90), 4, 'Y'))       # eje Z -> X (como el Cylinder de Roblox)
    elif shape == "Ball":
        bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=12, radius=0.5); o = bpy.context.object
        bpy.ops.object.shade_smooth()
    else:
        bpy.ops.mesh.primitive_cube_add(size=1); o = bpy.context.object
    me = o.data; bpy.data.objects.remove(o, do_unlink=True); MESH[shape] = me; return me
def construir(parts):
    col = bpy.context.scene.collection
    for p in parts:
        sh = p.get("shape", "Block")
        me = malla(sh).copy()
        o = bpy.data.objects.new(p["name"], me); col.objects.link(o)
        S = Matrix.Diagonal((*p["size"], 1.0)).to_3x3()
        M3 = P @ rr(*p["rot"]) @ S @ P.transposed()
        o.matrix_world = Matrix.Translation(B(p["center"])) @ M3.to_4x4()
        if sh == "Block":
            bv = o.modifiers.new("b", 'BEVEL'); bv.width = min(0.06 if min(p["size"]) > 0.6 else 0.03, min(p["size"])*0.18); bv.segments = 2
        elif sh == "Cylinder":
            if p["size"][0] > 0.35*p["size"][1]:
                for poly in me.polygons: poly.use_smooth = abs(poly.normal.x) < 0.5
        me.materials.append(material(p["color"], p["material"], p.get("transparency", 0.0)))
def escena():
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = E.get("samples", 64); sc.cycles.use_denoising = True
    sc.render.film_transparent = E.get("transparente", False); sc.render.threads_mode = 'FIXED'; sc.render.threads = 8
    sc.cycles.max_bounces = 6
    sc.view_settings.view_transform = E.get("vista", 'AgX'); sc.view_settings.look = E.get("look", 'AgX - Medium High Contrast') if E.get("vista", 'AgX') == 'AgX' else 'None'
    sc.view_settings.exposure = E.get("exposicion", 0.0)
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
    bg = w.node_tree.nodes["Background"]; bg.inputs[0].default_value = (*lin(E.get("fondo", "#2A1C14")), 1); bg.inputs[1].default_value = E.get("fondo_fuerza", 0.3)
    if E.get("cielo"):   # degradado de cielo: lista [(pos 0..1, "#hex")]; 0.5 = horizonte, 1 = cenit
        nt = w.node_tree; tc = nt.nodes.new("ShaderNodeTexCoord"); sp_ = nt.nodes.new("ShaderNodeSeparateXYZ"); ramp = nt.nodes.new("ShaderNodeValToRGB")
        nt.links.new(tc.outputs["Generated"], sp_.inputs["Vector"]); nt.links.new(sp_.outputs["Z"], ramp.inputs["Fac"])
        cs = E["cielo"]; ramp.color_ramp.elements[0].position = cs[0][0]; ramp.color_ramp.elements[0].color = (*lin(cs[0][1]), 1)
        ramp.color_ramp.elements[1].position = cs[-1][0]; ramp.color_ramp.elements[1].color = (*lin(cs[-1][1]), 1)
        for pos_, col_ in cs[1:-1]:
            el = ramp.color_ramp.elements.new(pos_); el.color = (*lin(col_), 1)
        nt.links.new(ramp.outputs["Color"], bg.inputs[0])
def niebla(d):
    nt = bpy.context.scene.world.node_tree
    sc_ = nt.nodes.new("ShaderNodeVolumeScatter"); sc_.inputs["Density"].default_value = d; sc_.inputs["Color"].default_value = (0.82, 0.80, 0.77, 1)
    sc_.inputs["Anisotropy"].default_value = 0.2
    nt.links.new(sc_.outputs["Volume"], nt.nodes["World Output"].inputs["Volume"])
    bpy.context.scene.cycles.volume_bounces = 2
def luces(L):
    sc = bpy.context.scene
    for i, l in enumerate(L):
        t = l["tipo"]
        d = bpy.data.lights.new(f"l{i}", {"punto": 'POINT', "foco": 'SPOT', "area": 'AREA', "sol": 'SUN'}[t])
        d.energy = l["energia"]; d.color = lin(l.get("color", "#FFFFFF"))
        if t == "punto": d.shadow_soft_size = l.get("radio", 0.3)
        if t == "foco": d.spot_size = math.radians(l.get("angulo", 40)); d.spot_blend = l.get("blend", 0.6); d.shadow_soft_size = l.get("radio", 0.5)
        if t == "area": d.size = l.get("tam", 4)
        if t == "sol": d.angle = math.radians(l.get("angulo", 5))
        o = bpy.data.objects.new(f"l{i}", d); sc.collection.objects.link(o); o.location = B(l["pos"])
        if "obj" in l: o.rotation_euler = (B(l["obj"]) - o.location).to_track_quat('-Z', 'Y').to_euler()
def camaras(CS):
    sc = bpy.context.scene; out = E["salida"]; os.makedirs(out, exist_ok=True)
    for c in CS:
        cam = bpy.data.cameras.new("c"); cam.clip_end = 1000
        if c.get("orto"): cam.type = 'ORTHO'; cam.ortho_scale = c["orto"]
        elif c.get("fov"):
            cam.sensor_fit = 'VERTICAL'; cam.sensor_height = 24.0; cam.lens = 12.0/math.tan(math.radians(c["fov"])/2)
        else: cam.lens = c.get("lente", 50)
        co = bpy.data.objects.new("c", cam); sc.collection.objects.link(co); sc.camera = co
        co.location = B(c["pos"]); co.rotation_euler = (B(c["obj"]) - co.location).to_track_quat('-Z', 'Y').to_euler()
        if c.get("rodar"): co.rotation_euler.rotate_axis('Z', math.radians(c["rodar"]))
        sc.render.resolution_x, sc.render.resolution_y = c.get("res", (1600, 1000))
        sc.cycles.samples = c.get("samples", E.get("samples", 64))
        sc.render.film_transparent = c.get("transparente", E.get("transparente", False))
        sc.render.filepath = f"{out}/{c['nombre']}.png"; bpy.ops.render.render(write_still=True)
        bpy.data.objects.remove(co, do_unlink=True)
        print("RENDER", c["nombre"], flush=True)
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
escena(); construir(E["parts"]); luces(E.get("luces", []))
if E.get("niebla"): niebla(E["niebla"])
camaras(E["camaras"])
