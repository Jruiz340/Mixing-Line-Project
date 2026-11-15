# 2D UI pieces (transparent PNG) rendered from the real model with an orthographic front camera.
import bpy, math, json, os, sys
from mathutils import Vector, Matrix
OUT="/workspace/tienda-cabana"; D=f"{OUT}/ui_png/_raw"; os.makedirs(D,exist_ok=True)
argv=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
SAMPLES=int(argv[0]) if argv else 48; PX=80; PAD=0.15
sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.samples=SAMPLES; sc.cycles.use_denoising=True
sc.render.film_transparent=True; sc.view_settings.view_transform='AgX'; sc.view_settings.look='AgX - Medium High Contrast'
sc.render.image_settings.color_mode='RGBA'
w=sc.world or bpy.data.worlds.new("W"); sc.world=w; w.use_nodes=True
w.node_tree.nodes["Background"].inputs[0].default_value=(0.85,0.8,0.72,1); w.node_tree.nodes["Background"].inputs[1].default_value=0.45
sun=bpy.data.lights.new("Sun",'SUN'); sun.energy=3.0; sun.angle=0.15; sun.color=(1,0.9,0.75)
so=bpy.data.objects.new("Sun",sun); sc.collection.objects.link(so); so.rotation_euler=(math.radians(35),0,math.radians(200))
fill=bpy.data.lights.new("Fill",'AREA'); fill.energy=1100; fill.size=40; fill.color=(1,0.88,0.75)
fo=bpy.data.objects.new("Fill",fill); sc.collection.objects.link(fo); fo.location=(0,45,18); fo.rotation_euler=(math.radians(75),0,math.radians(180))
for o in bpy.data.objects:
    if o.name=="Lantern_Glow":
        L=bpy.data.lights.new("LL",'POINT'); L.energy=300; L.color=(1,0.66,0.32); lo=bpy.data.objects.new("LL",L); sc.collection.objects.link(lo); lo.location=o.location
cam=bpy.data.cameras.new("C"); cam.type='ORTHO'; co=bpy.data.objects.new("C",cam); sc.collection.objects.link(co); sc.camera=co
P=json.load(open(f"{OUT}/scripts/panels.json"))
MESH=[o for o in bpy.data.objects if o.type=='MESH']
def bbox(names):
    pts=[o.matrix_world@Vector(c) for o in MESH if o.name in names for c in o.bound_box]
    us=[-p.x for p in pts]; zs=[p.z for p in pts]; return min(us),max(us),min(zs),max(zs)
def panel_rect(n,border=0.25):
    p=P[n]; c=Vector(p["center_blender"]); u=-c.x; return (u-p["w"]/2-border,u+p["w"]/2+border,c.z-p["h"]/2-border,c.z+p["h"]/2+border)
def shoot(fname,show,rect=None):
    for o in MESH: o.hide_render = o.name not in show
    u0,u1,z0,z1=rect or bbox(show); u0-=PAD;u1+=PAD;z0-=PAD;z1+=PAD
    W=u1-u0; H=z1-z0
    sc.render.resolution_x=int(round(W*PX)); sc.render.resolution_y=int(round(H*PX))
    cam.ortho_scale=max(W,H); cam.sensor_fit='AUTO'
    co.location=Vector((-(u0+u1)/2,60,(z0+z1)/2)); co.rotation_euler=(math.radians(90),0,math.radians(180))
    sc.render.filepath=f"{D}/{fname}.png"; bpy.ops.render.render(write_still=True)
    print("PIECE",fname,sc.render.resolution_x,sc.render.resolution_y,flush=True)
    return dict(px_por_stud=PX,pad_px=int(PAD*PX),size=[sc.render.resolution_x,sc.render.resolution_y])
L=lambda *g:[n for n in g]
meta={}
lv=["Sign_Leaves","Sign_Leaves_Claras"]
meta["titulo_cartel"]=shoot("titulo_cartel",L("Sign_Title","Sign_Title_Frame","Sign_Studs","Sign_Title_Text",*lv))
meta["titulo_cartel_sin_texto"]=shoot("titulo_cartel_sin_texto",L("Sign_Title","Sign_Title_Frame","Sign_Studs",*lv),bbox(L("Sign_Title","Sign_Title_Frame","Sign_Studs",*lv)))
meta["pestana"]=shoot("pestana",L("Tab_Frames","Tab_01","Detail_Nails"),panel_rect("Tab_01"))
meta["pestana_seleccionada"]=shoot("pestana_seleccionada",L("Tab_Frames","Tab_02","Detail_Nails"),panel_rect("Tab_02"))
meta["tarjeta_item"]=shoot("tarjeta_item",L("Card_Frames","Card_04","Detail_Nails"),panel_rect("Card_04"))
meta["boton"]=shoot("boton",L("Bottom_Frames","Btn_Detalles","Detail_Nails"),panel_rect("Btn_Detalles"))
meta["boton_principal"]=shoot("boton_principal",L("Bottom_Frames","Btn_Comprar","Detail_Nails"),panel_rect("Btn_Comprar"))
meta["boton_volver"]=shoot("boton_volver",L("Btn_Back_Frame","Btn_Back","Detail_Nails"),panel_rect("Btn_Back"))
meta["panel_monedas"]=shoot("panel_monedas",L("Coin_Display_Frame","Coin_Display","Coin_Icon","Coin_AddButton","Coin_AddButton_Plus","Detail_Nails"),panel_rect("Coin_Display"))
meta["panel_info"]=shoot("panel_info",L("Bottom_Frames","Info_Panel","Detail_Nails"),panel_rect("Info_Panel"))
meta["placa_nombre"]=shoot("placa_nombre",L("Preview_NamePlate_Frame","Preview_NamePlate","Detail_Nails"),panel_rect("Preview_NamePlate"))
meta["cabecera_estante"]=shoot("cabecera_estante",L("Shelf_Header_Frame","Shelf_Header","Detail_Nails"),panel_rect("Shelf_Header"))
arch=L("Arch_Frame","Arch_Keystone","Arch_Spandrel","Arch_Leaves","Arch_Leaves_Claras","Arch_Reveal")
meta["arco_preview"]=shoot("arco_preview",arch,bbox(L("Arch_Frame","Arch_Keystone","Arch_Spandrel")))
meta["barra_inferior"]=shoot("barra_inferior",L("Counter_Front","Counter_Top","Counter_Trim"))
shelf=L("Shelf_Backboard","Shelf_Sides","Shelf_Board_1","Shelf_Board_2","Shelf_Lip","Shelf_Brackets","Shelf_CardStops")
meta["estante_fondo"]=shoot("estante_fondo",shelf)
meta["linterna"]=shoot("linterna",L("Lantern_Arm","Lantern_Chain","Lantern_Frame","Lantern_Glow"))
meta["moneda_icono"]=shoot("moneda_icono",L("Coin_Icon"))
meta["boton_mas"]=shoot("boton_mas",L("Coin_AddButton","Coin_AddButton_Plus"))
json.dump(meta,open(f"{D}/meta.json","w"),indent=1)
# full background (no plaques), with the UI camera so ui_rects.json applies to it directly
UIX=set(["Sign_Title_Text","Preview_NamePlate","Preview_NamePlate_Frame","Shelf_Header","Shelf_Header_Frame","Card_Frames","Tab_Frames","Bottom_Frames","Btn_Back","Btn_Back_Frame",
         "Coin_Display","Coin_Display_Frame","Coin_Icon","Coin_AddButton","Coin_AddButton_Plus","Info_Panel","Btn_Detalles","Btn_Equipar","Btn_Comprar","Preview_CharacterSpot","Detail_Nails"]
        +[f"Tab_{i:02d}" for i in range(1,7)]+[f"Card_{i:02d}" for i in range(1,7)])
for o in MESH: o.hide_render = o.name in UIX
cam.type='PERSP'; cam.lens_unit='FOV'; cam.sensor_fit='VERTICAL'; cam.angle=math.radians(30)
co.location=(0,53,13.9); co.rotation_euler=(math.radians(90),0,math.radians(180))
sc.render.resolution_x=1920; sc.render.resolution_y=1080; sc.render.film_transparent=True
sc.render.filepath=f"{OUT}/ui_png/fondo_tienda_1920x1080.png"; bpy.ops.render.render(write_still=True); print("PIECE fondo",flush=True)
