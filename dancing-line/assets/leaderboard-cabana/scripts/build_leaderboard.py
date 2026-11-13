# Blender 4.2 headless: builds the cabin donations leaderboard in Roblox studs (1 BU = 1 stud).
# Front of the model faces Blender +Y  -> after FBX export (-Z forward, Y up) faces Roblox -Z (= NormalId Front).
# Layout helper uses viewer coords: u = viewer's right (Blender -X), v = toward viewer (+Y), z = up.
import bpy, bmesh, math, json, os
from mathutils import Matrix, Vector

OUT = "/workspace/leaderboard-cabana"
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene
sc.unit_settings.system = 'NONE'
sc.unit_settings.system_rotation = 'DEGREES'

MATS = {
 # name: (hex, roughness, metallic, emission_strength, roblox_material)
 "Madera_Tronco":   ("#8B5A2B", 0.85, 0.0, 0, "Wood"),
 "Madera_Corte":    ("#C8925A", 0.8, 0.0, 0, "Wood"),
 "Madera_Oscura":   ("#5A3A1E", 0.8, 0.0, 0, "Wood"),
 "Panel_Tablero":   ("#3B2614", 0.9, 0.0, 0, "Wood"),
 "Madera_Deck":     ("#A0703F", 0.85, 0.0, 0, "WoodPlanks"),
 "Techo":           ("#6B3E26", 0.9, 0.0, 0, "WoodPlanks"),
 "Nieve":           ("#F2F6FA", 0.6, 0.0, 0, "Snow"),
 "Piedra":          ("#8A8D91", 0.95, 0.0, 0, "Slate"),
 "Oro":             ("#FFC83D", 0.3, 1.0, 0, "Metal"),
 "Plata":           ("#C9CED6", 0.3, 1.0, 0, "Metal"),
 "Bronce":          ("#CD7F32", 0.35, 1.0, 0, "Metal"),
 "Hierro":          ("#2E2E2E", 0.6, 0.8, 0, "Metal"),
 "Luz_Calida":      ("#FFB347", 0.4, 0.0, 6, "Neon"),
 "Ventana_Luz":     ("#FFD27F", 0.4, 0.0, 3, "Neon"),
 "Pino":            ("#2F6B3A", 0.9, 0.0, 0, "Grass"),
 "Suelo_Nieve":     ("#E8EEF4", 0.7, 0.0, 0, "Snow"),
 "Marcador":        ("#3DDC84", 0.5, 0.0, 0, "SmoothPlastic"),
}
def hex2rgb(h):
    h=h.lstrip('#'); c=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    return [((x+0.055)/1.055)**2.4 if x>0.04045 else x/12.92 for x in c]
bmats={}
for n,(hx,r,m,e,_) in MATS.items():
    mt=bpy.data.materials.new(n); mt.use_nodes=True
    p=mt.node_tree.nodes["Principled BSDF"]
    p.inputs["Base Color"].default_value=(*hex2rgb(hx),1); p.inputs["Roughness"].default_value=r; p.inputs["Metallic"].default_value=m
    if e: p.inputs["Emission Color"].default_value=(*hex2rgb(hx),1); p.inputs["Emission Strength"].default_value=e
    mt.diffuse_color=(*hex2rgb(hx),1)
    bmats[n]=mt

PRIMS=[]          # for rbxmx
GROUPS={}         # group -> list of objects
GROUP_INFO={}     # group -> dict(meta)
def P(u,v,z): return Vector((-u, v, z))   # viewer coords -> Blender

def _reg(obj, group, mat):
    obj.data.materials.append(bmats[mat]); GROUPS.setdefault(group,[]).append(obj)

def box(group, mat, c, size, rot=Matrix.Identity(3), **kw):
    """c in viewer coords (u,v,z); size = (width along u, depth along v, height z) in local frame"""
    if kw.get("rbx_only"):
        PRIMS.append(dict(kind="box",group=group,mat=mat,c=list(P(*c)),size=list(size),rot=[list(r) for r in rot],**kw)); return None
    bpy.ops.mesh.primitive_cube_add(size=1)
    o=bpy.context.object
    o.matrix_world = Matrix.Translation(P(*c)) @ rot.to_4x4() @ Matrix.Diagonal((size[0],size[1],size[2],1))
    _reg(o,group,mat)
    PRIMS.append(dict(kind="box",group=group,mat=mat,c=list(P(*c)),size=list(size),rot=[list(r) for r in rot],**kw))
    return o

def cyl(group, mat, c, length, d, axis='x', seg=10, rot=None, **kw):
    """cylinder along viewer axis 'x' (u), 'y' (v) or 'z'"""
    bpy.ops.mesh.primitive_cylinder_add(vertices=seg, radius=d/2, depth=length)
    o=bpy.context.object
    # local cylinder axis = Blender local X after Ry(90)
    base = {'x':Matrix.Identity(3), 'y':Matrix.Rotation(math.radians(90),3,'Z'), 'z':Matrix.Rotation(math.radians(-90),3,'Y')}[axis]
    if rot is not None: base = rot @ base
    o.matrix_world = Matrix.Translation(P(*c)) @ base.to_4x4() @ Matrix.Rotation(math.radians(90),4,'Y')
    _reg(o,group,mat)
    PRIMS.append(dict(kind="cyl",group=group,mat=mat,c=list(P(*c)),size=[length,d,d],rot=[list(r) for r in base],**kw))
    return o

def ball(group, mat, c, d, **kw):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=d/2)
    o=bpy.context.object; o.location=P(*c); _reg(o,group,mat)
    PRIMS.append(dict(kind="ball",group=group,mat=mat,c=list(P(*c)),size=[d,d,d],rot=[[1,0,0],[0,1,0],[0,0,1]],**kw))

def cone(group, mat, c, r1, h, seg=8):
    bpy.ops.mesh.primitive_cone_add(vertices=seg, radius1=r1, radius2=0, depth=h)
    o=bpy.context.object; o.location=P(*c); _reg(o,group,mat)
    # rbxmx approx: stacked block
    PRIMS.append(dict(kind="cone",group=group,mat=mat,c=list(P(*c)),size=[r1*1.4,r1*1.4,h],rot=[[1,0,0],[0,1,0],[0,0,1]]))

def text(group, mat, c, s, size=2.4, extrude=0.12):
    bpy.ops.object.text_add()
    o=bpy.context.object; o.data.body=s; o.data.size=size; o.data.extrude=extrude
    o.data.align_x='CENTER'; o.data.align_y='CENTER'
    bpy.ops.object.convert(target='MESH')
    o=bpy.context.object
    # face +Y, readable from viewer
    o.matrix_world = Matrix.Translation(P(*c)) @ Matrix.Rotation(math.pi,4,'Z') @ Matrix.Rotation(math.pi/2,4,'X')
    _reg(o,group,mat)

def info(group, **kw): GROUP_INFO.setdefault(group,{}).update(kw)

# ---------------------------------------------------------------- dimensions (studs)
D=1.6; R=D/2
FLOOR=1.0                 # top of foundation / deck
HALF_W=17.0               # side walls at u=+-17 (log centers)
FRONT_V=0.0; BACK_V=-16.0
N_FRONT=14                # logs per front/back wall
WALL_TOP=FLOOR+N_FRONT*D  # 23.4
PEAK=9.5                  # gable height above wall top
SLOPE=PEAK/HALF_W

# ---------------------------------------------------------------- ground & base
cyl("Decor_Ground","Suelo_Nieve",(0,-2,-0.5),1.0,84,axis='z',seg=20)
box("Cabin_Foundation","Piedra",(0,-8,FLOOR/2),(37.5,18.5,FLOOR))
for i in range(20):
    u=-19+i*2+1
    box("Base_Deck","Madera_Deck",(u,9.5,FLOOR/2),(1.9,18,FLOOR))
info("Base_Deck",uso="Piso de tablones frente a la cabaña donde va el podio")

# ---------------------------------------------------------------- log walls
for i in range(N_FRONT):
    z=FLOOR+R+i*D
    cyl("Cabin_Wall_Front","Madera_Tronco",(0,FRONT_V,z),2*HALF_W+2.4,D)
    cyl("Cabin_Wall_Back","Madera_Tronco",(0,BACK_V,z),2*HALF_W+2.4,D)
for i in range(N_FRONT-1):
    z=FLOOR+D+R+i*D
    for side,g in ((-1,"Cabin_Wall_Left"),(1,"Cabin_Wall_Right")):
        cyl(g,"Madera_Tronco",(side*HALF_W,(FRONT_V+BACK_V)/2,z),abs(BACK_V-FRONT_V)+2.4,D,axis='y')
# log end caps (light cut wood) on the 4 corners
for i in range(N_FRONT):
    z=FLOOR+R+i*D
    for su in (-1,1):
        for vv in (FRONT_V,BACK_V):
            cyl("Cabin_LogEnds","Madera_Corte",(su*(HALF_W+1.21),vv,z),0.02,D*0.92)
# gables (front & back): shortening logs
j=0
while True:
    h=R+j*D
    half=HALF_W-(h+R)/SLOPE+0.6
    if half<1.2: break
    for vv,g in ((FRONT_V,"Cabin_Gable_Front"),(BACK_V,"Cabin_Gable_Back")):
        cyl(g,"Madera_Tronco",(0,vv,WALL_TOP+h),2*half,D)
    j+=1
# ---------------------------------------------------------------- roof
ang=math.atan(SLOPE)
OVER_U=2.6; OVER_F=3.0; OVER_B=2.0
run=HALF_W+OVER_U
L=run/math.cos(ang)+0.4
TH=0.9
depth=(FRONT_V-BACK_V)+OVER_F+OVER_B
vmid=(FRONT_V+OVER_F+BACK_V-OVER_B)/2
ridge=WALL_TOP+PEAK+0.9
for su,g,gs in ((1,"Roof_Right","Roof_Snow_Right"),(-1,"Roof_Left","Roof_Snow_Left")):
    # viewer-u slope: rotate about v axis. In Blender, viewer +u is -X.
    a = -ang if su>0 else ang
    rot=Matrix.Rotation(a,3,'Y')   # Blender Y axis == viewer v
    cu=su*(run/2); cz=ridge-(run/2)*SLOPE
    box(g,"Techo",(cu,vmid,cz),(L,depth,TH),rot)
    n=Vector((-math.sin(a),0,math.cos(a)))  # local up in Blender coords
    off=0.5*(TH+0.5)
    box(gs,"Nieve",(cu, vmid, cz+off/math.cos(ang)),(L-0.6,depth-0.4,0.5),rot)
cyl("Roof_Ridge","Madera_Oscura",(0,vmid,ridge+0.35),depth+0.2,1.2,axis='y',seg=8)
# chimney
box("Cabin_Chimney","Piedra",(-10,-10,WALL_TOP+7),(3.2,3.2,14))
box("Cabin_Chimney","Piedra",(-10,-10,WALL_TOP+14.3),(3.8,3.8,0.8))
info("Cabin_Chimney",uso="Chimenea: aquí Claude puede poner un ParticleEmitter de humo (Smoke)")
# side door + right window
box("Cabin_Door","Madera_Oscura",(HALF_W+0.85,-7,FLOOR+4),(0.3,5,8))
box("Cabin_Door","Oro",(HALF_W+1.05,-5.2,FLOOR+4),(0.3,0.4,0.4))
box("Cabin_Window_Frame","Madera_Oscura",(-HALF_W-0.85,-8,FLOOR+9),(0.4,5.4,4.4))
box("Cabin_Window_Glow","Ventana_Luz",(-HALF_W-1.0,-8,FLOOR+9),(0.2,4.4,3.4),light=dict(type="PointLight",range=14,brightness=1.2))

# ---------------------------------------------------------------- leaderboard board on front wall
BF=FRONT_V+R              # wall front surface v=0.8
BW=20.0; BZ0=7.5; BZ1=27.5
bc=(BZ0+BZ1)/2
box("Board_Back","Panel_Tablero",(0,BF+0.3,bc),(BW,0.6,BZ1-BZ0))
for (c,s) in [((0,BF+0.7,BZ1-0.4),(BW+0.8,0.8,1.0)),((0,BF+0.7,BZ0+0.4),(BW+0.8,0.8,1.0)),
              ((-BW/2,BF+0.7,bc),(1.0,0.8,BZ1-BZ0)),((BW/2,BF+0.7,bc),(1.0,0.8,BZ1-BZ0)),
              ((0,BF+0.7,23.65),(BW,0.6,0.35))]:
    box("Board_Frame","Madera_Oscura",c,s)
# title
PANEL_V=BF+0.6+0.1        # panels: depth 0.2, front face at v = BF+0.8
box("Board_Title","Madera_Corte",(0,PANEL_V,25.6),(17.6,0.2,3.0),panel=dict(text="TOP DONADORES",color="#3B2614",kind="title"))
box("Board_TitleDecor","Oro",(-9.3,PANEL_V+0.1,25.6),(0.6,0.25,0.6),rot=Matrix.Rotation(math.radians(45),3,'Y'))
box("Board_TitleDecor","Oro",(9.3,PANEL_V+0.1,25.6),(0.6,0.25,0.6),rot=Matrix.Rotation(math.radians(45),3,'Y'))
ROW_TOP=23.0; PITCH=1.38; RH=1.18
rankmat={1:"Oro",2:"Plata",3:"Bronce"}
for i in range(1,11):
    z=ROW_TOP-RH/2-(i-1)*PITCH
    box(f"RowRank_{i:02d}",rankmat.get(i,"Madera_Corte"),(-8.35,PANEL_V,z),(1.3,0.2,RH),panel=dict(text=str(i),color="#3B2614" if i>3 else "#2B1A0B",kind="rank"))
    box(f"Row_{i:02d}","Madera_Oscura",(1.0,PANEL_V,z),(17.0,0.2,RH),panel=dict(text=f"Jugador {i}    R$ 0",color="#FFE9C4",kind="row"))
zf=ROW_TOP-10*PITCH-0.25
box("Board_Footer","Madera_Corte",(0,PANEL_V,(zf+BZ0+0.9)/2),(18.6,0.2,zf-(BZ0+0.9)),panel=dict(text="Total recaudado: R$ 0",color="#3B2614",kind="footer"))

# ---------------------------------------------------------------- lanterns on wall
def lantern(prefix,u,v,z,bracket=True):
    if bracket:
        box(prefix,"Hierro",(u,v-0.9,z+1.3),(0.25,2.2,0.25))
        box(prefix,"Hierro",(u,v+0.1,z+1.0),(0.12,0.12,0.6))
    box(prefix,"Hierro",(u,v+0.1,z+0.75),(1.3,1.3,0.25))
    box(prefix,"Hierro",(u,v+0.1,z-0.75),(1.3,1.3,0.25))
    for du in (-0.55,0.55):
        for dv in (-0.55,0.55):
            box(prefix,"Hierro",(u+du,v+0.1+dv,z),(0.12,0.12,1.3))
    box(prefix+"_Glow","Luz_Calida",(u,v+0.1,z),(0.95,0.95,1.25),light=dict(type="PointLight",range=16,brightness=2))
lantern("Lantern_Wall_L",-12.4,BF+1.4,19.0)
lantern("Lantern_Wall_R",12.4,BF+1.4,19.0)
# eave string lights (front)
for k in range(17):
    u=-18.5+k*(37/16)
    if abs(u)<11.2: continue
    ball("Eave_Lights","Luz_Calida",(u,FRONT_V+OVER_F-0.4,WALL_TOP-0.55-0.3*abs(math.sin(k*math.pi/3))),0.45)
# string along the board top edge instead
for k in range(9):
    u=-9+k*2.25
    ball("Eave_Lights","Luz_Calida",(u,BF+1.3,BZ1+0.5-0.25*abs(math.sin(k*math.pi/2))),0.4)

# ---------------------------------------------------------------- donation kiosk (where players donate)
KU,KV=16.2,11.0
box("Donate_Kiosk","Madera_Oscura",(KU,KV,FLOOR+1.75),(2.6,1.8,3.5))
box("Donate_Kiosk","Oro",(KU,KV,FLOOR+0.15),(2.9,2.1,0.3))
box("Donate_Kiosk","Madera_Tronco",(KU,KV,FLOOR+3.65),(3.0,2.2,0.3))
for du in (-1.2,1.2):
    box("Donate_Kiosk","Madera_Oscura",(KU+du,KV-0.6,FLOOR+4.9),(0.3,0.3,2.2))
box("Donate_Kiosk","Madera_Oscura",(KU,KV-0.6,FLOOR+5.0),(2.7,0.3,2.0))
box("Donate_Panel","Madera_Corte",(KU,KV-0.35,FLOOR+5.0),(2.3,0.2,1.6),panel=dict(text="DONAR",color="#3B2614",kind="donate"))
for i,(du,dv,dz) in enumerate([(0,0,0),(0.5,0.3,0),(-0.4,0.35,0),(0.1,0.15,0.18),(0.25,-0.3,0)]):
    cyl("Donate_Coins","Oro",(KU-1.6+du,KV+1.6+dv,FLOOR+0.1+dz),0.18,0.9,axis='z',seg=10)
info("Donate_Panel",uso="Letrero vertical para SurfaceGui con botón(es) de donación (Developer Products)")

# ---------------------------------------------------------------- podium (1 center, 2 viewer-left, 3 viewer-right)
PV=12.0; PS=6.0
pod={1:(0,3.6,"Oro"),2:(-6.2,2.6,"Plata"),3:(6.2,1.7,"Bronce")}
for n,(u,h,m) in pod.items():
    box(f"Podium_{n}","Madera_Tronco",(u,PV,FLOOR+(h-0.4)/2),(PS,PS,h-0.4))
    box(f"Podium_{n}_Top",m,(u,PV,FLOOR+h-0.2),(PS+0.3,PS+0.3,0.4))
    box(f"Podium_{n}_Trim",m,(u,PV,FLOOR+0.15),(PS+0.25,PS+0.25,0.3))
    text(f"Podium_{n}_Number",m,(u,PV+PS/2+0.06,FLOOR+(h-0.1)/2+0.1),str(n),size=min(2.6,h*0.95))
    box(f"Podium_{n}_NumberPanel",m,(u,PV+PS/2+0.01,FLOOR+(h-0.1)/2+0.1),(min(2.6,h*0.95)*0.9,0.02,min(2.6,h*0.95)*0.9),rbx_only=True,panel=dict(text=str(n),color=MATS[m][0],kind="podium",transparent_part=True))
    box(f"Spot_{n}","Marcador",(u,PV,FLOOR+h+0.1),(4,4,0.2),marker=True)
    info(f"Spot_{n}",top=FLOOR+h)
# podium lantern posts
for side,nm in ((-1,"LanternPost_L"),(1,"LanternPost_R")):
    u=side*12.5
    box(nm,"Madera_Oscura",(u,PV+1,FLOOR+3.5),(0.7,0.7,7))
    box(nm,"Madera_Oscura",(u,PV+1,FLOOR+0.4),(1.6,1.6,0.8))
    lantern(nm,u,PV+0.9,FLOOR+7.9,bracket=False)
# ---------------------------------------------------------------- decor trees
for k,(u,v,s) in enumerate([(-28,-6,1.2),(28,-10,1.4),(-30,12,1.0),(30,8,1.1)],start=1):
    g=f"Decor_Tree_{k:02d}"
    cyl(g,"Madera_Oscura",(u,v,s*2),s*4,s*1.4,axis='z',seg=6)
    for t,(r,z) in enumerate([(5.5,7),(4.4,10.5),(3.2,13.5)]):
        cone(g,"Pino",(u,v,s*z),s*r,s*4.5)
    cone(g,"Nieve",(u,v,s*15.6),s*1.6,s*1.6)

# ---------------------------------------------------------------- join groups, clean, origins
bpy.ops.object.select_all(action='DESELECT')
final={}
for g,objs in GROUPS.items():
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active=objs[0]
    if len(objs)>1: bpy.ops.object.join()
    o=bpy.context.view_layer.objects.active
    o.name=g; o.data.name=g+"_Mesh"
    bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
    bpy.ops.object.origin_set(type='ORIGIN_GEOMETRY',center='BOUNDS')
    # merge duplicate verts, recalc normals
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.mesh.remove_doubles(threshold=0.0005); bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode='OBJECT')
    for p in o.data.polygons: p.use_smooth=False
    final[g]=o

# collections for organisation
cols={}
def colfor(g):
    for pre,c in [("Board","Leaderboard"),("Donate","Donacion"),("Row","Leaderboard"),("Podium","Podium"),("Spot","Podium"),("Lantern","Luces"),("Eave","Luces"),("Cabin_Window_Glow","Luces"),("Decor","Decor"),("Base","Cabana"),("Cabin","Cabana"),("Roof","Cabana")]:
        if g.startswith(pre): return c
    return "Cabana"
for g,o in final.items():
    c=colfor(g)
    if c not in cols:
        cols[c]=bpy.data.collections.new(c); sc.collection.children.link(cols[c])
    for uc in o.users_collection: uc.objects.unlink(o)
    cols[c].objects.link(o)

# stats
stats={}
for g,o in final.items():
    tris=sum(len(p.vertices)-2 for p in o.data.polygons)
    dims=o.dimensions
    stats[g]=dict(tris=tris,size_studs=[round(dims.x,2),round(dims.z,2),round(dims.y,2)],  # roblox X,Y(up),Z
                  center_roblox=[round(o.location.x,2),round(o.location.z,2),round(-o.location.y,2)],
                  material=o.data.materials[0].name, collection=colfor(g), **GROUP_INFO.get(g,{}))
json.dump(stats,open(f"{OUT}/modelo/mesh_stats.json","w"),indent=1)
json.dump(dict(prims=PRIMS,mats={k:v for k,v in MATS.items()}),open(f"{OUT}/scripts/prims.json","w"))
bpy.ops.wm.save_as_mainfile(filepath=f"{OUT}/modelo/leaderboard_cabana.blend")

# ---------------------------------------------------------------- exports
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.fbx(filepath=f"{OUT}/modelo/leaderboard_cabana.fbx", use_selection=False,
    apply_scale_options='FBX_SCALE_UNITS', axis_forward='-Z', axis_up='Y', object_types={'MESH'},
    mesh_smooth_type='FACE', add_leaf_bones=False, bake_anim=False, path_mode='COPY', embed_textures=True)
bpy.ops.wm.obj_export(filepath=f"{OUT}/modelo/leaderboard_cabana.obj", export_materials=True,
    forward_axis='NEGATIVE_Z', up_axis='Y', export_triangulated_mesh=False)
bpy.ops.export_scene.gltf(filepath=f"{OUT}/modelo/leaderboard_cabana.glb", export_format='GLB', export_yup=True)
print("TOTAL_TRIS",sum(s['tris'] for s in stats.values()),"MAX",max(s['tris'] for s in stats.values()),"N",len(stats))
