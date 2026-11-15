import bpy, math, sys, json, os
from mathutils import Vector, Matrix
OUT="/workspace/tienda-cabana"; R=f"{OUT}/renders"
argv=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
MODE=argv[0] if argv else "dia"          # dia | noche | mock | mocknoche
SAMPLES=int(argv[1]) if len(argv)>1 else 64
ONLY=argv[2:] 
sc=bpy.context.scene
sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.samples=SAMPLES; sc.cycles.use_denoising=True
sc.render.resolution_x=1600; sc.render.resolution_y=1200
sc.view_settings.view_transform='AgX'; sc.view_settings.look='AgX - Medium High Contrast'
night="noche" in MODE
w=sc.world or bpy.data.worlds.new("W"); sc.world=w; w.use_nodes=True
nt=w.node_tree; bg=nt.nodes["Background"]
sky=nt.nodes.new("ShaderNodeTexSky"); sky.sky_type='NISHITA'; sky.sun_elevation=math.radians(28); sky.sun_rotation=math.radians(200); sky.sun_intensity=0.4
if night:
    bg.inputs[0].default_value=(0.015,0.02,0.045,1); bg.inputs[1].default_value=1.0
else:
    nt.links.new(sky.outputs[0],bg.inputs[0]); bg.inputs[1].default_value=0.35
sun=bpy.data.lights.new("Sun",'SUN'); sun.energy=0.08 if night else 3.2; sun.angle=0.15; sun.color=(0.6,0.7,1) if night else (1,0.88,0.7)
so=bpy.data.objects.new("Sun",sun); sc.collection.objects.link(so); so.rotation_euler=(math.radians(52),0,math.radians(205))
fill=bpy.data.lights.new("Fill",'AREA'); fill.energy=900 if not night else 60; fill.size=30; fill.color=(1,0.85,0.7)
fo=bpy.data.objects.new("Fill",fill); sc.collection.objects.link(fo); fo.location=(0,45,18); fo.rotation_euler=(math.radians(75),0,math.radians(180))
# warm point lights for the lantern
for o in list(bpy.data.objects):
    if o.name=="Lantern_Glow":
        L=bpy.data.lights.new("LanternL",'POINT'); L.energy=2500 if night else 400; L.color=(1,0.66,0.32); L.shadow_soft_size=0.4
        lo=bpy.data.objects.new("LanternL",L); sc.collection.objects.link(lo); lo.location=o.location
if night:
    for loc,e in [((-8.6,3,15),900),((-8.6,3,8),700),((13.6,2,11),500),((0,7,24),700),((0,8,3),600)]:
        L=bpy.data.lights.new("Warm",'POINT'); L.energy=e; L.color=(1,0.72,0.42); L.shadow_soft_size=2
        lo=bpy.data.objects.new("Warm",L); sc.collection.objects.link(lo); lo.location=loc
for o in bpy.data.objects:
    if o.name in("Preview_CharacterSpot",): o.hide_render=True
# example character on the preview pedestal (Animal_Fox from our original v2 pack; NOT part of the stall model)
before=set(bpy.data.objects); import glob; bpy.ops.import_scene.fbx(filepath=glob.glob("/workspace/dl-assets-v2/modelos/*/Animal_Fox.fbx")[0])
for o in set(bpy.data.objects)-before:
    if o.parent is None: o.location=(13.6,-0.9,8.05); o.scale=(0.95,0.95,0.95); o.rotation_euler[2]=math.radians(200)
# ---- mock UI overlays
if "mock" in MODE:
    P=json.load(open(f"{OUT}/scripts/panels.json"))
    for name,p in P.items():
        img=f"{OUT}/ui_mock/{name}.png"
        if not os.path.exists(img): continue
        bpy.ops.mesh.primitive_plane_add(size=1); pl=bpy.context.object; pl.name="UI_"+name
        rot=Matrix(p["rot"]).to_4x4()
        pl.matrix_world=Matrix.Translation(Vector(p["center_blender"])+Matrix(p["rot"])@Vector((0,0.004,0)))@rot@Matrix.Rotation(-math.pi/2,4,'X')@Matrix.Rotation(math.pi,4,'Z')@Matrix.Diagonal((p["w"],p["h"],1,1))
        # plane faces local +Z -> after Rx(-90) faces -Y? fix orientation below
        m=bpy.data.materials.new("UI_"+name); m.use_nodes=True; t=m.node_tree; pr=t.nodes["Principled BSDF"]
        im=t.nodes.new("ShaderNodeTexImage"); im.image=bpy.data.images.load(img); im.extension='CLIP'
        t.links.new(im.outputs["Color"],pr.inputs["Base Color"]); t.links.new(im.outputs["Alpha"],pr.inputs["Alpha"])
        pr.inputs["Roughness"].default_value=0.75
        if p.get("kind")=="screen":
            pr.inputs["Emission Strength"].default_value=0.9; t.links.new(im.outputs["Color"],pr.inputs["Emission Color"])
        m.blend_method='HASHED'; pl.data.materials.append(m)
cam=bpy.data.cameras.new("Cam"); co=bpy.data.objects.new("Cam",cam); sc.collection.objects.link(co); sc.camera=co
def look(pos,tgt,fov=30):
    cam.lens_unit='FOV'; cam.sensor_fit='VERTICAL'; cam.angle=math.radians(fov); cam.clip_end=500
    co.location=Vector(pos); d=Vector(tgt)-Vector(pos); co.rotation_euler=d.to_track_quat('-Z','Y').to_euler()
UI=((0,53.0,13.9),(0,0,13.9),30)
V={"dia":{"01_frontal_camara_ui":UI,"02_tres_cuartos_izq":((-30,42,20),(0,0,13),34),"03_tres_cuartos_der":((30,42,10),(0,0,13),34),
          "04_detalle_tarjetas":((-9,24,13),(-8.6,-1,12),38),"05_detalle_arco_linterna":((14,22,13),(14.5,0,12.5),44)},
   "noche":{"06_noche":UI},
   "mock":{"07_mock_ui_frontal":UI,"08_mock_ui_tres_cuartos":((-26,40,18),(0,0,13.5),34)},
   "mocknoche":{"09_mock_ui_noche":UI}}[MODE]
from bpy_extras.object_utils import world_to_camera_view
for n,(p,t,f) in V.items():
    if ONLY and n not in ONLY: continue
    sc.render.resolution_x=1920; sc.render.resolution_y=1080
    look(p,t,f); bpy.context.view_layer.update()
    if n=="01_frontal_camara_ui":
        proj={o.name:list(world_to_camera_view(sc,co,o.matrix_world.translation))[:2] for o in bpy.data.objects if o.type=='MESH'}
        json.dump(proj,open(f"{OUT}/scripts/proj_front.json","w"))
        PN=json.load(open(f"{OUT}/scripts/panels.json")); rects={}
        for name,pp in PN.items():
            c=Vector(pp["center_blender"]); Rm=Matrix(pp["rot"]); xs=[];ys=[]
            for sx in (-1,1):
                for sz in (-1,1):
                    w=c+Rm@Vector((sx*pp["w"]/2,0,sz*pp["h"]/2)); q=world_to_camera_view(sc,co,w); xs.append(q.x); ys.append(1-q.y)
            rects[name]=dict(x=round(min(xs),4),y=round(min(ys),4),w=round(max(xs)-min(xs),4),h=round(max(ys)-min(ys),4),kind=pp.get("kind"),ui=pp.get("ui"),text=pp.get("text",""))
        json.dump(rects,open(f"{OUT}/scripts/ui_rects.json","w"),indent=1,ensure_ascii=False)
    sc.render.filepath=f"{R}/{n}.png"; bpy.ops.render.render(write_still=True); print("SAVED",n,flush=True)
