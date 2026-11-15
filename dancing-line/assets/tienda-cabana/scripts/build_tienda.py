# Blender 4.2 headless: TIENDA cabin shop stall for Roblox. 1 BU = 1 stud.
# Model front faces Blender +Y -> FBX (-Z forward, Y up) -> Roblox -Z (= NormalId.Front).
# Layout in viewer coords: u = player's right (Blender -X), v = toward player (+Y), z = up.
import bpy, bmesh, math, json, os, random
from mathutils import Matrix, Vector
OUT="/workspace/tienda-cabana"; TEX=f"{OUT}/texturas"
random.seed(11)
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
for m in list(bpy.data.meshes): bpy.data.meshes.remove(m)
sc=bpy.context.scene; sc.unit_settings.system='NONE'

MATS={ # name: (hex, rough, metal, emission, roblox_material, texture)
 "Madera_Oscura":("#3E2A1F",0.85,0,0,"Wood","Tex_Madera_Oscura"),
 "Madera_Media": ("#6B4F3A",0.85,0,0,"Wood","Tex_Madera_Media"),
 "Madera_Clara": ("#8B5E3C",0.8,0,0,"Wood","Tex_Madera_Clara"),
 "Madera_Corte": ("#C4965F",0.8,0,0,"Wood","Tex_Madera_Corte"),
 "Pergamino":    ("#EAD9B5",0.9,0,0,"SmoothPlastic","Tex_Pergamino"),
 "Lona_Crema":   ("#E6D7B4",0.95,0,0,"Fabric","Tex_Lona_Crema"),
 "Lona_Verde":   ("#4E7A3E",0.95,0,0,"Fabric","Tex_Lona_Verde"),
 "Crema_Talla":  ("#F3E2B8",0.6,0,0,"SmoothPlastic",None),
 "Oro":          ("#D9A441",0.3,1,0,"Metal",None),
 "Hierro":       ("#2E2A26",0.55,0.8,0,"Metal",None),
 "Cuerda":       ("#B89A6A",0.95,0,0,"Fabric",None),
 "Cuero":        ("#7A4B2E",0.7,0,0,"Leather",None),
 "Hoja":         ("#3F6B35",0.8,0,0,"Grass",None),
 "Hoja_Clara":   ("#78A84A",0.8,0,0,"Grass",None),
 "Musgo":        ("#5E7F35",0.95,0,0,"Grass",None),
 "Boton_Verde":  ("#4F7F3A",0.6,0,0,"SmoothPlastic",None),
 "Pantalla":     ("#1C2B22",0.5,0,0,"SmoothPlastic",None),
 "Luz_Calida":   ("#FFB347",0.4,0,8,"Neon",None),
 "Rojo_Aguja":   ("#C0392B",0.5,0,0,"SmoothPlastic",None),
 "Vidrio":       ("#CFE3E8",0.1,0,0,"Glass",None),
 "Marcador":     ("#3DDC84",0.5,0,0,"SmoothPlastic",None),
}
def lin(h):
    h=h.lstrip('#'); c=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    return [((x+0.055)/1.055)**2.4 if x>0.04045 else x/12.92 for x in c]
bmats={}
for n,(hx,r,m,e,_,tx) in MATS.items():
    mt=bpy.data.materials.new(n); mt.use_nodes=True; nt=mt.node_tree
    p=nt.nodes["Principled BSDF"]
    p.inputs["Base Color"].default_value=(*lin(hx),1); p.inputs["Roughness"].default_value=r; p.inputs["Metallic"].default_value=m
    if tx:
        im=nt.nodes.new("ShaderNodeTexImage"); im.image=bpy.data.images.load(f"{TEX}/{tx}.png")
        nt.links.new(im.outputs["Color"],p.inputs["Base Color"])
    if e: p.inputs["Emission Color"].default_value=(*lin(hx),1); p.inputs["Emission Strength"].default_value=e
    if n=="Vidrio": p.inputs["Alpha"].default_value=0.35; mt.blend_method='BLEND'
    mt.diffuse_color=(*lin(hx),1); bmats[n]=mt

PRIMS=[]; GROUPS={}; INFO={}; PANELS={}
def P(u,v,z): return Vector((-u,v,z))
def V(b): return (-b.x,b.y,b.z)
UVT=4.0
def uv_auto(bm,ext):
    """box-projected UVs in local frame; wood grain (texture V) follows the object's longest axis"""
    L=max(range(3),key=lambda i:ext[i])
    uvl=bm.loops.layers.uv.verify(); ou,ov=random.random(),random.random()
    for f in bm.faces:
        n=f.normal; a=max(range(3),key=lambda i:abs(n[i]))
        rest=[i for i in range(3) if i!=a]
        if L in rest: vv=L; uu=[i for i in rest if i!=L][0]
        else: uu,vv=rest
        for lp in f.loops:
            co=lp.vert.co; lp[uvl].uv=(co[uu]/UVT+ou, co[vv]/UVT+ov)
def mkobj(bm,name,M,mat,group):
    me=bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o=bpy.data.objects.new(name,me); sc.collection.objects.link(o); o.matrix_world=M
    me.materials.append(bmats[mat]); GROUPS.setdefault(group,[]).append(o); return o
def rot_of(r): return r if r is not None else Matrix.Identity(3)
def box(group,mat,c,size,rot=None,bevel=None,mesh=True,**kw):
    rot=rot_of(rot)
    PRIMS.append(dict(kind="box",group=group,mat=mat,c=list(P(*c)),size=list(size),rot=[list(r) for r in rot],**kw))
    if not mesh: return None
    bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1)
    for v in bm.verts: v.co=Vector((v.co.x*size[0],v.co.y*size[1],v.co.z*size[2]))
    w=bevel if bevel is not None else min(0.09,0.22*min(size))
    if w>0.012: bmesh.ops.bevel(bm,geom=list(bm.edges),offset=w,segments=2,profile=0.6,affect='EDGES',clamp_overlap=True)
    uv_auto(bm,size)
    return mkobj(bm,group,Matrix.Translation(P(*c))@rot.to_4x4(),mat,group)
AX={'z':Matrix.Identity(3),'u':Matrix.Rotation(math.radians(90),3,'Y'),'v':Matrix.Rotation(math.radians(90),3,'X')}
def cyl(group,mat,c,length,d,axis='z',seg=12,rot=None,d2=None,rbx=True,**kw):
    base=AX[axis]; 
    if rot is not None: base=rot@base
    bm=bmesh.new(); bmesh.ops.create_cone(bm,cap_ends=True,cap_tris=False,segments=seg,radius1=d/2,radius2=(d2 if d2 is not None else d)/2,depth=length)
    if d>0.5 and length>0.25: bmesh.ops.bevel(bm,geom=[e for e in bm.edges if len(e.link_faces)==2 and e.calc_face_angle(0)>0.9],offset=min(0.06,length*0.15),segments=1,affect='EDGES',clamp_overlap=True)
    uv_auto(bm,(d,d,length))
    o=mkobj(bm,group,Matrix.Translation(P(*c))@base.to_4x4(),mat,group)
    # roblox cylinder axis = local X
    if rbx: PRIMS.append(dict(kind="cyl",group=group,mat=mat,c=list(P(*c)),size=[length,d,d],rot=[list(r) for r in (base@Matrix.Rotation(math.radians(-90),3,'Y'))],**kw))
    return o
def blob(group,mat,c,s,squash=(1,1,1),sub=1,rbx=True,jit=0.18):
    if mat=="Hoja_Clara": group=group+"_Claras"
    bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=sub,radius=s/2)
    for v in bm.verts:
        v.co=Vector((v.co.x*squash[0],v.co.y*squash[1],v.co.z*squash[2]))*(1+random.uniform(-jit,jit))
    uv_auto(bm,(s,s,s))
    o=mkobj(bm,group,Matrix.Translation(P(*c))@Matrix.Rotation(random.uniform(0,6.28),4,'Z'),mat,group)
    if rbx: PRIMS.append(dict(kind="ball",group=group,mat=mat,c=list(P(*c)),size=[s*squash[0]*0.9]*3,rot=[[1,0,0],[0,1,0],[0,0,1]]))
    return o
def poly(group,mat,pts_uz,v0,depth,rbx_boxes=None):
    """extrude a polygon given in (u,z) viewer coords, from v0 (back) toward viewer by depth"""
    bm=bmesh.new(); vs=[bm.verts.new(P(u,v0,z)) for u,z in pts_uz]
    f=bm.faces.new(vs); bmesh.ops.recalc_face_normals(bm,faces=[f])
    r=bmesh.ops.extrude_face_region(bm,geom=[f]); nv=[e for e in r['geom'] if isinstance(e,bmesh.types.BMVert)]
    bmesh.ops.translate(bm,vec=Vector((0,depth,0)),verts=nv); bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    uv_auto(bm,(10,1,10))
    o=mkobj(bm,group,Matrix.Identity(4),mat,group)
    for (c,s) in (rbx_boxes or []): box(group,mat,c,s,mesh=False)
    return o
def text(group,mat,c,s,size,extrude,font=None):
    cu=bpy.data.curves.new(group,'FONT'); cu.body=s; cu.size=size; cu.extrude=extrude; cu.bevel_depth=0.03; cu.bevel_resolution=1
    cu.align_x='CENTER'; cu.align_y='CENTER'
    if font: cu.font=bpy.data.fonts.load(font)
    o=bpy.data.objects.new(group,cu); sc.collection.objects.link(o)
    bpy.context.view_layer.objects.active=o; o.select_set(True)
    o.matrix_world=Matrix.Translation(P(*c))@Matrix.Rotation(math.pi,4,'Z')@Matrix.Rotation(math.pi/2,4,'X')
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.ops.object.convert(target='MESH')
    o=bpy.context.view_layer.objects.active; o.data.materials.clear(); o.data.materials.append(bmats[mat])
    bm=bmesh.new(); bm.from_mesh(o.data); uv_auto(bm,(10,10,1)); bm.to_mesh(o.data); bm.free()
    GROUPS.setdefault(group,[]).append(o); return o
def leaves(group,c,s,n=5,flat=(1,0.55,0.75)):
    for j in range(n):
        a=j*2.39; r=s*0.38*(0.4+0.6*(j%3)/2)
        blob(group,"Hoja" if j%2 else "Hoja_Clara",(c[0]+r*math.cos(a),c[1]+random.uniform(-0.1,0.15),c[2]+r*math.sin(a)*0.8),s*random.uniform(0.45,0.62),flat,rbx=False,jit=0.12)
def info(g,**kw): INFO.setdefault(g,{}).update(kw)
def panel(name,mat,c,size,frame_mat="Madera_Oscura",frame_group=None,rot=None,border=0.25,face_mat_th=0.12,frame_th=0.22,nails=True,**ui):
    """framed interactive plaque. c = center of the plaque (back of frame); returns face center"""
    rot=rot_of(rot); w,h=size
    Rv=lambda dv,dz: V(P(*c)+rot@Vector((0,dv,dz)))   # offset along local front/up
    fg=frame_group or name+"_Frame"
    box(fg,frame_mat,c,(w+2*border,frame_th,h+2*border),rot)
    fc=Rv(frame_th/2+face_mat_th/2,0)
    box(name,mat,fc,(w,face_mat_th,h),rot,bevel=0.03,panel=dict(face="Front",w=w,h=h,**ui))
    PANELS[name]=dict(center_blender=list(P(*fc)+rot@Vector((0,face_mat_th/2+0.002,0))),w=w,h=h,rot=[list(r) for r in rot],**ui)
    if nails:
        for su in (-1,1):
            for sz in (-1,1):
                box("Detail_Nails","Hierro",Rv(frame_th/2+0.04,sz*(h/2+border/2)) if False else V(P(*c)+rot@Vector((-su*(w/2+border/2),frame_th/2+0.04,sz*(h/2+border/2)))),(0.13,0.1,0.13),rot,bevel=0)
    return fc

# ======================================================= LAYOUT: front-facing 16:9 shop-UI diorama (≈49 × 28 studs, ≈5 deep)
# zones (like the reference): top bar (back / TIENDA / coins), tab row, preview arch (left), item shelf (right), bottom action bar
XW=24.0; ZTOP=26.4
# --- back wall + frame
for i in range(32):
    u=-23.2+i*1.45+0.725; g="Wall_Back_A" if i%2==0 else "Wall_Back_B"
    hgt=ZTOP-0.2+random.uniform(-0.15,0.15)
    box(g,"Madera_Media" if i%2==0 else "Madera_Clara",(u,-2.35+random.uniform(-0.03,0.03),hgt/2),(1.41,0.4,hgt))
info("Wall_Back_A",uso="Fondo de tablas (impares). Sin parte trasera: es un diorama frontal"); info("Wall_Back_B",uso="Fondo de tablas (pares, tono claro)")
for su in (-1,1):
    box("Frame_Posts","Madera_Oscura",(su*23.8,-0.6,ZTOP/2+0.1),(1.4,3.4,ZTOP+0.2))
    box("Frame_PostFeet","Madera_Clara",(su*23.8,-0.6,0.45),(1.9,3.8,0.9))
box("Frame_Sill","Madera_Oscura",(0,-0.5,0.35),(49.0,3.8,0.7))
box("Frame_TopBeam","Madera_Oscura",(0,-0.25,22.55),(49.0,2.5,0.9))
for su in (-1,1): box("Frame_Braces","Madera_Oscura",(su*22.3,-0.4,20.9),(0.6,1.0,2.6),Matrix.Rotation(su*math.radians(-45),3,'Y'))
box("Frame_TabRail","Madera_Media",(0,-1.3,20.7),(45.8,0.5,2.4))
# --- awning (shallow striped band on top)
a=math.atan2(1.0,4.6); La=math.hypot(4.6,1.0)
for i in range(32):
    u=-24.8+i*1.55+0.775; g,m=("Awning_Crema","Lona_Crema") if i%2==0 else ("Awning_Verde","Lona_Verde")
    box(g,m,(u,0.0,27.1-0.06*math.sin(i*math.pi/2)**2),(1.57,La,0.12),Matrix.Rotation(-a,3,'X'),bevel=0.02)
    poly(g.replace("Awning","Awning_Valance"),m,[(u-0.775,26.66),(u+0.775,26.66),(u+0.775,26.25),(u,25.85),(u-0.775,26.25)],2.28,0.1,rbx_boxes=[((u,2.33,26.25),(1.55,0.1,0.8))])
box("Frame_AwningBeam","Madera_Oscura",(0,1.6,26.45),(49.6,0.7,0.5))
info("Awning_Crema",uso="Toldo corto a rayas (crema)"); info("Awning_Verde",uso="Toldo corto a rayas (verde)")
# --- top bar: back button, title sign, coins
for k2 in range(3): box("Sign_Title","Madera_Media",(0,1.25,22.75+k2*1.12),(16.6,0.5,1.08),
                         **({"panel":dict(face="Front",w=16.6,h=3.3,kind="title",ui="TextLabel",text="TIENDA")} if k2==1 else {}))
PANELS["Sign_Title"]=dict(center_blender=list(P(0,1.51,23.87)),w=16.6,h=3.3,rot=[[1,0,0],[0,1,0],[0,0,1]],kind="title",ui="TextLabel",text="TIENDA")
for c,s in [((0,1.3,25.65),(17.5,0.75,0.5)),((0,1.3,22.1),(17.5,0.75,0.5)),((-8.5,1.3,23.87),(0.55,0.75,4.05)),((8.5,1.3,23.87),(0.55,0.75,4.05))]:
    box("Sign_Title_Frame","Madera_Oscura",c,s)
for su in (-1,1):
    for z in (22.1,25.65): cyl("Sign_Studs","Oro",(su*8.5,1.72,z),0.12,0.36,axis='v',seg=10)
text("Sign_Title_Text","Crema_Talla",(0,1.62,23.8),"TIENDA",2.75,0.12,font="/usr/share/fonts/truetype/sand-box/google/Alfa Slab One/AlfaSlabOne-Regular.ttf")
info("Sign_Title_Text",uso="Letras talladas en 3D. Si prefieres texto editable, bórralo y usa el SurfaceGui de Sign_Title")
for su in (-1,1): leaves("Sign_Leaves",(su*8.9,1.75,25.5),1.9,7); leaves("Sign_Leaves",(su*8.9,1.75,22.3),1.5,5)
panel("Btn_Back","Madera_Corte",(-19.8,1.1,24.35),(4.2,2.4),kind="button_icon",ui="TextButton",text="←")
panel("Coin_Display","Pergamino",(18.6,1.1,24.35),(6.6,2.4),kind="coins",ui="TextLabel",text="2,450")
for u in (-21.3,-18.3,16.0,21.2): box("Top_PlaqueLegs","Madera_Oscura",(u,1.1,23.1),(0.4,0.4,0.5))
cyl("Coin_Icon","Oro",(16.2,1.55,24.35),0.3,1.9,axis='v',seg=24); cyl("Coin_Icon","Oro",(16.2,1.73,24.35),0.08,1.35,axis='v',seg=24)
cyl("Coin_AddButton","Boton_Verde",(21.0,1.55,24.35),0.3,2.0,axis='v',seg=20,panel=dict(face="Front",w=2.0,h=2.0,kind="plus",ui="TextButton",text="+"))
PANELS["Coin_AddButton"]=dict(center_blender=list(P(21.0,1.71,24.35)),w=2.0,h=2.0,rot=[[1,0,0],[0,1,0],[0,0,1]],kind="plus",ui="TextButton",text="+")
box("Coin_AddButton_Plus","Crema_Talla",(21.0,1.75,24.35),(1.2,0.1,0.3)); box("Coin_AddButton_Plus","Crema_Talla",(21.0,1.76,24.35),(0.3,0.13,1.2))
info("Coin_Display",uso="Saldo: número a la derecha de la moneda 3D"); info("Coin_AddButton",uso="Botón + para comprar monedas")
for su in (-1,1): leaves("Decor_Leaves",(su*23.6,1.4,26.0),2.2,7)
# --- tabs
tabs=["Destacado","Personajes","Líneas","Adornos","Mascotas","Emotes"]
for i,t in enumerate(tabs):
    u=-18.0+7.2*i
    panel(f"Tab_{i+1:02d}","Pergamino" if i==1 else "Madera_Corte",(u,-0.85,20.7),(6.2,2.1),frame_group="Tab_Frames",kind="tab",ui="TextButton",text=t,selected=(i==1))
    info(f"Tab_{i+1:02d}",uso=f"Pestaña de categoría: {t}")
# --- preview arch (left)
UC=-13.6; HW=6.0; ZP0=5.6; ZC=12.2; RI=6.0; RO=7.0; VA=0.4
for su in (-1,1):
    u=UC+su*(HW+0.5)
    box("Arch_Frame","Madera_Oscura",(u,VA,ZP0+(ZC-ZP0)/2),(1.0,1.2,ZC-ZP0))
    box("Arch_Frame","Madera_Oscura",(u,VA,ZP0+0.4),(1.4,1.4,0.8)); box("Arch_Frame","Madera_Oscura",(u,VA,ZC-0.2),(1.3,1.35,0.4))
N=13; rm=(RI+RO)/2
for k in range(N):
    t=math.pi*(k+0.5)/N; L=2*rm*math.sin(math.pi/(2*N))*1.06
    g,m,s=("Arch_Keystone","Madera_Clara",(L*1.3,1.5,(RO-RI)*1.3)) if k==N//2 else ("Arch_Frame","Madera_Oscura",(L,1.2,RO-RI))
    box(g,m,(UC+rm*math.cos(t),VA,ZC+rm*math.sin(t)),s,Matrix.Rotation(t-math.pi/2,3,'Y'))
    box("Arch_Reveal","Madera_Clara",(UC+(RI+0.08)*math.cos(t),-1.05,ZC+(RI+0.08)*math.sin(t)),(2*RI*math.sin(math.pi/(2*N))*1.08,1.7,0.16),Matrix.Rotation(t-math.pi/2,3,'Y'))
for su in (-1,1): box("Arch_Reveal","Madera_Clara",(UC+su*(HW+0.08),-1.05,ZP0+(ZC-ZP0)/2),(0.16,1.7,ZC-ZP0))
for su in (-1,1):
    ue=UC+su*(HW+1.0); arc=[(UC+su*RO*math.cos(math.pi*j/16),ZC+RO*math.sin(math.pi*j/16)) for j in range(0,9)]
    pts=[(ue,ZC)]+arc+[(UC,ZC+RO),(ue,ZC+RO)]
    if su<0: pts=pts[::-1]
    poly("Arch_Spandrel","Madera_Media",pts,-0.2,1.2,rbx_boxes=[((UC+su*(HW+0.3),VA,ZC+RO*0.72),(1.4,1.2,RO*0.56)),((UC+su*(HW-1.2),VA,ZC+RO-0.4),(2.4,1.2,0.8))])
for t in (0.75,2.4): leaves("Arch_Leaves",(UC+RO*math.cos(t),VA+0.75,ZC+RO*math.sin(t)),1.8,6)
sw,sh=2*HW,(ZC+RI)-ZP0
box("Preview_Screen","Pantalla",(UC,-1.95,ZP0+sh/2),(sw,0.2,sh),bevel=0.02,panel=dict(face="Front",w=sw,h=sh,kind="screen",ui="ViewportFrame"))
PANELS["Preview_Screen"]=dict(center_blender=list(P(UC,-1.849,ZP0+sh/2)),w=sw,h=sh,rot=[[1,0,0],[0,1,0],[0,0,1]],kind="screen",ui="ViewportFrame")
info("Preview_Screen",uso="Pantalla del arco: aquí va el personaje corriendo en su línea (ViewportFrame/ImageLabel). El arco tapa las esquinas superiores")
sq=Matrix.Diagonal((1,0.32,1))
cyl("Preview_Stump","Madera_Media",(UC,-0.9,ZP0+0.75),1.5,3.4,seg=16,d2=3.0,rot=sq,rbx=False); box("Preview_Stump","Madera_Media",(UC,-0.9,ZP0+0.75),(3.2,1.1,1.5),mesh=False)
cyl("Preview_Pedestal","Madera_Clara",(UC,-0.9,7.7),0.45,5.8,seg=32,rot=sq,rbx=False); box("Preview_Pedestal","Madera_Clara",(UC,-0.9,7.7),(5.8,1.8,0.45),mesh=False)
cyl("Preview_PedestalTrim","Oro",(UC,-0.9,7.98),0.12,5.4,seg=32,rot=sq,rbx=False); box("Preview_PedestalTrim","Oro",(UC,-0.9,7.98),(5.4,1.7,0.12),mesh=False)
box("Preview_CharacterSpot","Marcador",(UC,-0.9,8.1),(2.4,0.9,0.1),marker=True)
info("Preview_CharacterSpot",uso="Dónde pararía un modelo 3D real del personaje (si no usas la pantalla). Y=8.05")
panel("Preview_NamePlate","Madera_Corte",(UC,1.2,6.9),(9.4,1.8),kind="nameplate",ui="TextLabel",text="Zorro Veloz",sub="¡Listo para la aventura!")
# lantern (left of the arch)
LU,LV=-22.2,1.0
box("Lantern_Arm","Hierro",(LU-0.6,LV-0.6,19.1),(1.4,1.4,0.22)); box("Lantern_Arm","Hierro",(LU,LV,18.9),(0.16,0.16,0.4))
for k in range(4): cyl("Lantern_Chain","Hierro",(LU,LV,18.55-k*0.4),0.38,0.12,seg=6)
cyl("Lantern_Frame","Hierro",(LU,LV,16.75),0.7,1.7,seg=4,d2=0.35,rot=Matrix.Rotation(math.radians(45),3,'Z'))
box("Lantern_Frame","Hierro",(LU,LV,16.25),(1.45,1.45,0.22)); box("Lantern_Frame","Hierro",(LU,LV,13.9),(1.45,1.45,0.3))
for du in (-0.6,0.6):
    for dv in (-0.6,0.6): box("Lantern_Frame","Hierro",(LU+du,LV+dv,15.08),(0.14,0.14,2.2))
cyl("Lantern_Frame","Hierro",(LU,LV,17.3),0.3,0.45,axis='u',seg=8,d2=0.45)
box("Lantern_Glow","Luz_Calida",(LU,LV,15.08),(1.0,1.0,2.0),light=dict(type="PointLight",range=20,brightness=2.2))
info("Lantern_Glow",uso="Vidrio de la linterna: Material Neon + PointLight cálido")
# --- item shelf (right)
SU0,SU1=-5.0,22.2
box("Shelf_Backboard","Pergamino",((SU0+SU1)/2,-1.95,5.6+13.5/2),(SU1-SU0,0.3,13.5))
for u in (SU0-0.3,SU1+0.3): box("Shelf_Sides","Madera_Media",(u,-0.7,5.6+13.7/2),(0.6,2.8,13.7))
box("Shelf_Sides","Madera_Media",((SU0+SU1)/2,-0.7,19.0),(SU1-SU0+1.2,2.8,0.5))
box("Shelf_Board_1","Madera_Clara",((SU0+SU1)/2,-0.7,5.8),(SU1-SU0,2.6,0.4))
box("Shelf_Board_2","Madera_Clara",((SU0+SU1)/2,-0.75,11.7),(SU1-SU0,2.5,0.4))
box("Shelf_Lip","Madera_Oscura",((SU0+SU1)/2,0.55,11.75),(SU1-SU0,0.25,0.6))
for u in (0.0,8.6,17.2): box("Shelf_Brackets","Madera_Oscura",(u,-1.55,10.95),(0.4,0.9,1.0),Matrix.Rotation(math.radians(-45),3,'X'))
panel("Shelf_Header","Madera_Corte",(4.0,-1.72,18.05),(8.4,1.2),kind="header",ui="TextLabel",text="Personajes")
info("Shelf_Header",uso="Título de la categoría activa")
cards=[("Animal_Fox","Zorro Veloz",1200),("Animal_Owl","Búho Sabio",950),("Animal_Deer","Ciervo del Bosque",1100),
       ("Animal_Rabbit","Conejo Saltarín",900),("Animal_Penguin","Pingüino Polar",800),("Animal_Turtle","Tortuga del Río",1300)]
CW,CH=7.0,4.9; ctilt=Matrix.Rotation(math.radians(5),3,'X')
k=0
for row,zb in ((0,11.95),(1,6.05)):
    for col,u in enumerate((-0.1,8.6,17.3)):
        thumb,nm,price=cards[k]; k+=1
        b=P(u,-0.6,zb); cen=b+ctilt@Vector((0,0,(CH+0.5)/2))
        panel(f"Card_{k:02d}","Pergamino",V(cen),(CW,CH),rot=ctilt,frame_group="Card_Frames",kind="card",ui="ImageButton",text=nm,price=price,icon=thumb)
        box("Shelf_CardStops","Madera_Oscura",(u,-0.1,zb+0.1),(5.0,0.3,0.2))
        info(f"Card_{k:02d}",uso=f"Tarjeta de ítem {k}: icono + nombre + precio. Ejemplo: {nm}")
leaves("Shelf_Leaves",(SU1+0.2,0.6,18.6),2.0,7); leaves("Shelf_Leaves",(SU0-0.4,0.6,18.7),1.6,5)
# --- bottom action bar (counter)
for kk in range(4): box("Counter_Front","Madera_Media",(random.uniform(-0.1,0.1),0.85,0.7+0.55+kk*1.1),(46.0,0.4,1.08))
box("Counter_Top","Madera_Clara",(0,0.55,5.35),(46.6,2.6,0.5))
box("Counter_Trim","Madera_Oscura",(0,1.75,4.95),(46.4,0.35,0.35))
info("Counter_Top",uso="Mostrador inferior (barra de acciones)")
bottom=[("Info_Panel","Pergamino",-15.4,(14.4,3.2),dict(kind="info",ui="TextLabel",text="¡Los objetos desbloqueados aparecerán en tu aldea!")),
        ("Btn_Detalles","Madera_Corte",-3.8,(6.6,3.2),dict(kind="button",ui="TextButton",text="DETALLES")),
        ("Btn_Equipar","Madera_Corte",4.0,(6.6,3.2),dict(kind="button",ui="TextButton",text="EQUIPAR")),
        ("Btn_Comprar","Boton_Verde",15.4,(13.6,3.4),dict(kind="button_main",ui="TextButton",text="COMPRAR"))]
for n,m,u,s,ui in bottom: panel(n,m,(u,1.16,2.9),s,frame_group="Bottom_Frames",**ui)
info("Info_Panel",uso="Ayuda / descripción del ítem seleccionado"); info("Btn_Comprar",uso="Botón principal: comprar el ítem seleccionado")
# --- small props
cyl("Decor_Compass","Oro",(-6.0,1.1,5.68),0.16,1.3,seg=24); cyl("Decor_Compass","Oro",(-6.0,1.1+0.68,5.68),0.16,0.28,axis='v',seg=10)
cyl("Decor_Compass_Face","Pergamino",(-6.0,1.1,5.77),0.03,1.1,seg=24)
box("Decor_Compass_Needle","Rojo_Aguja",(-6.0,1.3,5.81),(0.12,0.45,0.04),bevel=0.0); box("Decor_Compass_Needle_S","Hierro",(-6.0,0.9,5.81),(0.12,0.45,0.04),bevel=0.0)
blob("Decor_Sack","Cuerda",(-22.0,0.6,6.3),1.5,(1,0.8,0.95),sub=2,jit=0.06); cyl("Decor_Sack","Cuerda",(-22.0,0.6,7.1),0.4,0.55,seg=10,d2=0.8)
cyl("Decor_Sack_Tie","Cuero",(-22.0,0.6,6.95),0.15,0.62,seg=10)
for (u,v,n) in [(-20.9,1.2,4),(-20.2,0.9,2)]:
    for j in range(n): cyl("Decor_Coins","Oro",(u,v,5.68+j*0.15),0.14,0.8,seg=14)
for j in range(4): cyl("Decor_Coins","Oro",(-7.2+random.uniform(-0.3,0.3),1.2+random.uniform(-0.2,0.2),5.68+j*0.15),0.14,0.8,seg=14)
for su in (-1,1):
    for k3 in range(4): leaves("Decor_Leaves",(su*23.9,1.25,21.6-k3*4.6-random.uniform(0,1.0)),1.6-k3*0.15,5)
    for k3 in range(10): cyl("Decor_Vines","Hoja",(su*(23.9+0.25*math.sin(k3)),1.15,22.0-k3*1.6),1.7,0.12,seg=5,rot=Matrix.Rotation(0.3*math.sin(k3*1.7),3,"Y"),rbx=False)
    for z in (21.6,3.2): cyl("Ropes","Cuerda",(su*23.8,-0.6,z),0.5,1.7,seg=10,rot=Matrix.Diagonal((1,2.3,1)),rbx=False)
for (u,v) in [(-23.0,1.4),(-22.5,1.8),(23.1,1.5)]:
    cyl("Decor_Mushrooms","Crema_Talla",(u,v,0.95),0.5,0.2,seg=8); blob("Decor_Mushrooms_Caps","Rojo_Aguja",(u,v,1.22),0.55,(1,1,0.5),rbx=False,jit=0.05)
for i in range(6): blob("Decor_Moss","Musgo",(random.choice((-1,1))*random.uniform(21.5,24.3),random.uniform(0.2,1.6),0.75),random.uniform(0.6,1.1),(1,0.7,0.35),rbx=False)
for u in [-20.0+5.0*k for k in range(9)]: box("Detail_Nails","Hierro",(u,1.02,22.55),(0.15,0.08,0.15),bevel=0)
# --- camera anchor for the UI view (Parts kit only; also documented as constants)
CAM_D=53.0; CAM_Z=13.9
box("Camara_UI","Marcador",(0,CAM_D,CAM_Z),(1,1,1),mesh=False,marker=True,camera=True)
# ======================================================= join, clean
final={}
for g,objs in GROUPS.items():
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active=objs[0]
    if len(objs)>1: bpy.ops.object.join()
    o=bpy.context.view_layer.objects.active; o.name=g; o.data.name=g+"_Mesh"
    bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
    bpy.ops.object.origin_set(type='ORIGIN_GEOMETRY',center='BOUNDS')
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=0.0004)
    bm.to_mesh(o.data); bm.free()
    for p in o.data.polygons: p.use_smooth=False
    final[g]=o
def colfor(g):
    for pre,c in [("Tab","UI_Pestanas"),("Card","UI_Tarjetas"),("Shelf_Header","UI_Tarjetas"),("Btn","UI_Botones"),("Info","UI_Botones"),("Bottom","UI_Botones"),
                  ("Coin","UI_Monedas"),("Top_","UI_Monedas"),("Preview","UI_Preview"),("Sign","Cartel"),("Lantern","Luces"),("Shelf","Estante"),("Arch","Arco"),
                  ("Awning","Toldo"),("Decor","Decor"),("Detail","Decor"),("Ropes","Decor"),("Counter","Estructura"),("Frame","Estructura"),("Wall","Estructura"),("Base","Estructura")]:
        if g.startswith(pre): return c
    return "Estructura"
cols={}
for g,o in final.items():
    c=colfor(g)
    if c not in cols: cols[c]=bpy.data.collections.new(c); sc.collection.children.link(cols[c])
    for uc in o.users_collection: uc.objects.unlink(o)
    cols[c].objects.link(o)
stats={}
for g,o in final.items():
    tris=sum(len(p.vertices)-2 for p in o.data.polygons); d=o.dimensions
    mats=[m.name for m in o.data.materials]
    stats[g]=dict(tris=tris,size_studs=[round(d.x,2),round(d.z,2),round(d.y,2)],center_roblox=[round(o.location.x,2),round(o.location.z,2),round(-o.location.y,2)],
                  material=mats[0],materials=mats,material_roblox=MATS[mats[0]][4],textura=(MATS[mats[0]][5] or "")+(".png" if MATS[mats[0]][5] else ""),
                  color=MATS[mats[0]][0],coleccion=colfor(g),**INFO.get(g,{}))
    if g in PANELS: stats[g]["surfacegui"]={k:v for k,v in PANELS[g].items() if k not in("center_blender","rot")}
json.dump(stats,open(f"{OUT}/modelo/mesh_stats.json","w"),indent=1,ensure_ascii=False)
json.dump(dict(prims=PRIMS,mats={k:list(v) for k,v in MATS.items()}),open(f"{OUT}/scripts/prims.json","w"),ensure_ascii=False)
json.dump(PANELS,open(f"{OUT}/scripts/panels.json","w"),indent=1,ensure_ascii=False)
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=f"{OUT}/modelo/tienda_cabana.blend")
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.fbx(filepath=f"{OUT}/modelo/tienda_cabana.fbx",use_selection=False,apply_scale_options='FBX_SCALE_UNITS',axis_forward='-Z',axis_up='Y',
    object_types={'MESH'},mesh_smooth_type='FACE',add_leaf_bones=False,bake_anim=False,path_mode='COPY',embed_textures=True)
bpy.ops.wm.obj_export(filepath=f"{OUT}/modelo/tienda_cabana.obj",export_materials=True,forward_axis='NEGATIVE_Z',up_axis='Y',path_mode='RELATIVE')
bpy.ops.export_scene.gltf(filepath=f"{OUT}/modelo/tienda_cabana.glb",export_format='GLB',export_yup=True)
print("TOTAL_TRIS",sum(s['tris'] for s in stats.values()),"MAX",max((s['tris'],k) for k,s in stats.items()),"N",len(stats))
print("MULTIMAT",[k for k,s in stats.items() if len(s['materials'])>1])
