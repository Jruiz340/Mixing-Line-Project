import bpy, math
from mathutils import Vector
OUT="/workspace/leaderboard-cabana/renders"
sc=bpy.context.scene
sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.samples=48; sc.cycles.use_denoising=True
sc.render.resolution_x=1280; sc.render.resolution_y=960
sc.view_settings.view_transform='AgX'
import sys
night = "--night" in sys.argv
w=sc.world or bpy.data.worlds.new("W"); sc.world=w; w.use_nodes=True
bg=w.node_tree.nodes["Background"]
bg.inputs[0].default_value=(0.02,0.03,0.08,1) if night else (0.55,0.68,0.85,1)
bg.inputs[1].default_value=0.35 if night else 1.0
sun=bpy.data.lights.new("Sun",'SUN'); sun.energy=0.15 if night else 3.5; sun.angle=0.2
sun.color=(0.6,0.7,1) if night else (1,0.95,0.85)
so=bpy.data.objects.new("Sun",sun); sc.collection.objects.link(so); so.rotation_euler=(math.radians(50),0,math.radians(150))
if night:
    for o in bpy.data.objects:
        if o.name.endswith("_Glow") or o.name=="Eave_Lights":
            L=bpy.data.lights.new(o.name+"_L",'POINT'); L.energy=600 if "Lantern" in o.name else 300; L.color=(1,0.7,0.35)
            lo=bpy.data.objects.new(o.name+"_L",L); sc.collection.objects.link(lo); lo.location=o.location
            if o.name=="Eave_Lights": L.energy=900
for o in bpy.data.objects:
    if o.name.startswith('Spot_'): o.hide_render=True
# hide spot markers in beauty renders? keep visible (they are design markers)
cam=bpy.data.cameras.new("Cam"); cam.lens=35
co=bpy.data.objects.new("Cam",cam); sc.collection.objects.link(co); sc.camera=co
def look(pos,tgt):
    co.location=Vector(pos); d=Vector(tgt)-Vector(pos); co.rotation_euler=d.to_track_quat('-Z','Y').to_euler()
views = {"01_frontal":((0,62,14),(0,0,13)),"02_tres_cuartos_izq":((38,52,20),(0,0,11)),
         "03_tres_cuartos_der":((-44,46,26),(0,-2,11)),"04_podio_cerca":((-12,40,10),(0,9,6)),
         "05_aerea":((-30,-45,55),(0,-3,8))}
if night: views={"06_noche_frontal":((14,58,12),(0,2,13))}
from bpy_extras.object_utils import world_to_camera_view
import json
proj={}
for n,(p,t) in views.items():
    look(p,t); bpy.context.view_layer.update()
    if n=="01_frontal":
        for o in bpy.data.objects:
            if o.type=='MESH':
                v=world_to_camera_view(sc,co,o.matrix_world.translation); proj[o.name]=[v.x,1-v.y]
        json.dump(proj,open(OUT+"/../scripts/proj_front.json","w"))
    sc.render.filepath=f"{OUT}/{n}.png"; bpy.ops.render.render(write_still=True)
