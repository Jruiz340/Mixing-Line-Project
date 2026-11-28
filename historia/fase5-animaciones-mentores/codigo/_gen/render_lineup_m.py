# Foto grupal de los mentores, Pinta y Lucero (2 filas) sobre piso de tablas de la cabaña.
# Uso: blender -b -P render_lineup.py -- JDIR OUT SAMPLES
import bpy, sys, json, math, os
from mathutils import Matrix, Vector
a = sys.argv[sys.argv.index("--")+1:]
JDIR, OUTF, SAMP = a[0], a[1], a[2]
sys.argv = ["x", "--", "none", JDIR, os.path.dirname(OUTF), SAMP]   # reutiliza helpers sin renderizar nada
exec(open("/workspace/mixing-line-v5/animaciones-mentores/_gen/render_mentor.py").read())
COLOC = [("concha", 16.0, -4.0, 0.0), ("tarabita", 7.5, -4.5, 0.0), ("pinta", 1.5, -8.0, 0.0), ("diapason", -5.5, -4.0, 0.0), ("barlovento", -13.5, -4.5, 0.0),
         ("cantera", 12.6, 8.5, 0.0), ("lucero", 2.0, 8.0, 0.0), ("lucero_muda", -9.5, 8.0, 0.0)]
reset(); escena()
def colocar(d, off):
    for p in d["parts"]:
        bpy.ops.mesh.primitive_cube_add(size=1); o = bpy.context.object
        S = Matrix.Diagonal((*p["size"], 1.0)).to_3x3()
        M3 = P @ rot_roblox(*p["rot"]) @ S @ P.transposed()
        c = P @ (Vector(p["center"]) + Vector(off))
        o.matrix_world = Matrix.Translation(c) @ M3.to_4x4()
        bv = o.modifiers.new("b", 'BEVEL'); bv.width = min(0.06 if min(p["size"]) > 0.6 else 0.03, min(p["size"])*0.18); bv.segments = 2
        o.data.materials.append(material(p["color"], p["material"]))
for n, x, z, y in COLOC:
    d = json.load(open(f"{JDIR}/mentor_{n}.json")); colocar(d, (x, y, z))
sc = bpy.context.scene; sc.render.film_transparent = False
bg = sc.world.node_tree.nodes["Background"]; bg.inputs[0].default_value = (*lin("#6B4631"), 1); bg.inputs[1].default_value = 0.35
bpy.ops.mesh.primitive_plane_add(size=300); fl = bpy.context.object
m = bpy.data.materials.new("suelo"); m.use_nodes = True; n = m.node_tree; b = n.nodes["Principled BSDF"]
br = n.nodes.new("ShaderNodeTexBrick"); br.offset = 0.5; br.squash = 1.0; br.inputs["Scale"].default_value = 0.25
br.inputs["Color1"].default_value = (*lin("#6E4A30"), 1); br.inputs["Color2"].default_value = (*lin("#5F3F28"), 1)
br.inputs["Mortar"].default_value = (*lin("#3A2616"), 1); br.inputs["Mortar Size"].default_value = 0.012
br.inputs["Brick Width"].default_value = 4.0; br.inputs["Row Height"].default_value = 0.5
tc = n.nodes.new("ShaderNodeTexCoord"); n.links.new(tc.outputs["Object"], br.inputs["Vector"])
n.links.new(br.outputs["Color"], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = 0.7
fl.data.materials.append(m)
bpy.ops.mesh.primitive_plane_add(size=300, location=(0, -27, 40), rotation=(math.radians(90), 0, 0)); wl = bpy.context.object
mw = bpy.data.materials.new("pared"); mw.use_nodes = True; nw = mw.node_tree; bw = nw.nodes["Principled BSDF"]
br2 = nw.nodes.new("ShaderNodeTexBrick"); br2.offset = 0.37; br2.inputs["Scale"].default_value = 1.0
br2.inputs["Color1"].default_value = (*lin("#4A2E1C"), 1); br2.inputs["Color2"].default_value = (*lin("#3E2717"), 1)
br2.inputs["Mortar"].default_value = (*lin("#2A1A10"), 1); br2.inputs["Mortar Size"].default_value = 0.02
br2.inputs["Brick Width"].default_value = 9.0; br2.inputs["Row Height"].default_value = 0.9
tc3 = nw.nodes.new("ShaderNodeTexCoord"); nw.links.new(tc3.outputs["Object"], br2.inputs["Vector"])
nw.links.new(br2.outputs["Color"], bw.inputs["Base Color"]); bw.inputs["Roughness"].default_value = 0.75
wl.data.materials.append(mw)
def luz(nm, tipo, loc, tgt, e, col, size=1.0, ang=40, blend=0.7):
    L = bpy.data.lights.new(nm, tipo); L.energy = e; L.color = col
    if tipo == 'AREA': L.size = size
    if tipo == 'SPOT': L.spot_size = math.radians(ang); L.spot_blend = blend; L.shadow_soft_size = size
    o = bpy.data.objects.new(nm, L); sc.collection.objects.link(o); o.location = loc
    o.rotation_euler = (Vector(tgt) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
luz("sol", 'SUN', (-30, 40, 50), (0, 0, 0), 0, (1, 0.9, 0.78))
bpy.data.lights["sol"].energy = 2.0; bpy.data.lights["sol"].angle = math.radians(8)
luz("llave", 'AREA', (-35, 45, 25), (0, 0, 5), 52000, (1, 0.9, 0.78), size=25)
luz("relleno", 'AREA', (40, 40, 15), (0, 0, 5), 20000, (0.8, 0.88, 1), size=30)
luz("pared", 'SPOT', (0, 25, 45), (0, -27, 12), 90000, (1, 0.8, 0.58), size=6, ang=60, blend=0.9)
luz("contra", 'AREA', (10, -30, 35), (0, 0, 5), 30000, (1, 0.88, 0.7), size=20)
cam = bpy.data.cameras.new("c"); cam.type = 'PERSP'; cam.lens = 50; cam.clip_end = 1000
co = bpy.data.objects.new("c", cam); sc.collection.objects.link(co); sc.camera = co
tgt = Vector((1.5, 0.5, 3.0)); dvec = Vector((0, 1, 0.55)).normalized(); co.location = tgt + dvec*62
co.rotation_euler = (-dvec).to_track_quat('-Z', 'Y').to_euler()
sc.render.resolution_x, sc.render.resolution_y = 2400, 1400
sc.render.resolution_percentage = int(os.environ.get("PCT", "100"))
sc.render.filepath = OUTF; bpy.ops.render.render(write_still=True)
print("LINEUP OK", flush=True)
