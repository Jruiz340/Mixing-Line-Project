# Roblox .rbxmx (native Parts + SurfaceGuis + PointLight) from prims.json written by build_tienda.py
import json, math, itertools, xml.dom.minidom
from xml.sax.saxutils import escape
OUT="/workspace/tienda-cabana"
D=json.load(open(f'{OUT}/scripts/prims.json')); prims,mats=D['prims'],D['mats']
TOK={"SmoothPlastic":272,"Neon":288,"Wood":512,"WoodPlanks":528,"Metal":1088,"Grass":1280,"Fabric":1312,"Leather":1312,"Glass":1568}
SHAPE={"ball":0,"box":1,"cyl":2}
ref=itertools.count(1)
def R(): return f"RBX{next(ref):08X}"
def mm(a,b): return [[sum(a[i][k]*b[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
PM=[[1,0,0],[0,0,1],[0,-1,0]]
def h2c(h): h=h.lstrip('#'); return [int(h[i:i+2],16) for i in (0,2,4)]
def c3(h): r,g,b=[c/255 for c in h2c(h)]; return f"<R>{r:.4f}</R><G>{g:.4f}</G><B>{b:.4f}</B>"
def c3u8(h): r,g,b=h2c(h); return (0xFF<<24)|(r<<16)|(g<<8)|b
def cf(pos,rot):
    s=f'<CoordinateFrame name="CFrame"><X>{pos[0]:.4f}</X><Y>{pos[1]:.4f}</Y><Z>{pos[2]:.4f}</Z>'
    for i in range(3):
        for j in range(3): s+=f'<R{i}{j}>{rot[i][j]:.6f}</R{i}{j}>'
    return s+'</CoordinateFrame>'
FONT='<Font name="FontFace"><Family><url>rbxasset://fonts/families/FredokaOne.json</url></Family><Weight>400</Weight><Style>Normal</Style></Font>'
def ud(n,x,y): return f'<UDim2 name="{n}"><XS>{x}</XS><XO>0</XO><YS>{y}</YS><YO>0</YO></UDim2>'
def gui(cls,name,pos,size,text=None,color="#3E2A1F",xalign=2,bgT=1,bg="#000000",extra=""):
    t=""
    if text is not None:
        t=f'<string name="Text">{escape(text)}</string>{FONT}<bool name="TextScaled">true</bool><Color3 name="TextColor3">{c3(color)}</Color3><token name="TextXAlignment">{xalign}</token>'
    return f'''<Item class="{cls}" referent="{R()}"><Properties><string name="Name">{name}</string>{t}
<float name="BackgroundTransparency">{bgT}</float><Color3 name="BackgroundColor3">{c3(bg)}</Color3><int name="BorderSizePixel">0</int>{ud("Position",*pos)}{ud("Size",*size)}{extra}</Properties></Item>'''
def surfacegui(p,name):
    k=p['kind']; t=p.get('text','')
    if k in("tab","button","button_icon","plus"): kids=gui("TextButton","Boton",(0.06,0.12),(0.88,0.76),t)
    elif k=="button_main": kids=gui("TextButton","Boton",(0.06,0.08),(0.88,0.5),t,"#F6E8C8")+gui("TextLabel","Precio",(0.2,0.6),(0.6,0.32),"1,200","#F6E8C8")
    elif k=="card":
        kids=(gui("ImageLabel","Icono",(0.05,0.04),(0.9,0.6),extra='<Content name="Image"><null></null></Content><token name="ScaleType">3</token>')
              +gui("TextLabel","Nombre",(0.05,0.67),(0.9,0.13),t)+gui("TextLabel","Precio",(0.12,0.83),(0.6,0.13),f"{p.get('price',0):,}",xalign=0)
              +gui("TextButton","Seleccionar",(0,0),(1,1),"",bgT=1))
    elif k=="screen":
        kids=gui("ViewportFrame","Vista",(0,0),(1,1),bgT=0,bg="#1C2B22",extra='<Color3 name="Ambient">'+c3("#C8B496")+'</Color3><Color3 name="LightColor">'+c3("#FFE2B0")+'</Color3>')+gui("TextLabel","Etiqueta",(0.3,0.1),(0.4,0.05),"Vista previa","#F6E8C8")
    elif k=="nameplate": kids=gui("TextLabel","Nombre",(0.12,0.05),(0.76,0.58),t)+gui("TextLabel","Subtitulo",(0.12,0.62),(0.76,0.32),p.get('sub',''),"#5C402C")
    elif k=="coins": kids=gui("TextLabel","Monedas",(0.32,0.15),(0.42,0.7),t)
    elif k=="title": kids=gui("TextLabel","Titulo",(0.05,0.1),(0.9,0.8),t,"#F3E2B8")
    else: kids=gui("TextLabel","Texto",(0.05,0.1),(0.9,0.8),t,xalign=(0 if k in("header","info") else 2))
    return f'''<Item class="SurfaceGui" referent="{R()}"><Properties><string name="Name">SurfaceGui</string><token name="Face">5</token>
<token name="SizingMode">1</token><float name="PixelsPerStud">60</float><float name="LightInfluence">0.6</float><bool name="ResetOnSpawn">false</bool></Properties>{kids}</Item>'''
def light(l): return f'''<Item class="PointLight" referent="{R()}"><Properties><string name="Name">PointLight</string><float name="Brightness">{l['brightness']}</float>
<float name="Range">{l['range']}</float><bool name="Shadows">true</bool><Color3 name="Color"><R>1</R><G>0.70</G><B>0.40</B></Color3></Properties></Item>'''
def part(name,kind,c,size,rot,mat,transp=0,collide=True,kids=""):
    pos=[c[0],c[2],-c[1]]; rr=mm(mm(PM,rot),PM); sz=[size[0],size[2],size[1]]
    hexc=mats[mat][0]; rmat=mats[mat][4]
    if kind=="ball": sz=[min(sz)]*3
    return f'''<Item class="Part" referent="{R()}"><Properties><string name="Name">{name}</string><bool name="Anchored">true</bool><bool name="CanCollide">{str(collide).lower()}</bool>
{cf(pos,rr)}<Vector3 name="size"><X>{sz[0]:.4f}</X><Y>{sz[1]:.4f}</Y><Z>{sz[2]:.4f}</Z></Vector3><Color3uint8 name="Color3uint8">{c3u8(hexc)}</Color3uint8>
<token name="Material">{TOK[rmat]}</token><token name="shape">{SHAPE[kind]}</token><float name="Transparency">{transp}</float>
<token name="TopSurface">0</token><token name="BottomSurface">0</token></Properties>{kids}</Item>'''
def model(name,inner): return f'<Item class="Model" referent="{R()}"><Properties><string name="Name">{name}</string></Properties>{inner}</Item>'
import sys; sys.path.insert(0,f"{OUT}/scripts")
def colfor(g):
    for pre,c in [("Tab","UI_Pestanas"),("Card","UI_Tarjetas"),("Shelf_Header","UI_Tarjetas"),("Btn","UI_Botones"),("Info","UI_Botones"),("Bottom","UI_Botones"),
                  ("Coin","UI_Monedas"),("Top_","UI_Monedas"),("Preview","UI_Preview"),("Sign","Cartel"),("Lantern","Luces"),("Shelf","Estante"),("Arch","Arco"),
                  ("Awning","Toldo"),("Decor","Decor"),("Detail","Decor"),("Ropes","Decor"),("Counter","Estructura"),("Frame","Estructura"),("Wall","Estructura"),("Base","Estructura")]:
        if g.startswith(pre): return c
    return "Estructura"
groups={}
for p in prims: groups.setdefault(p['group'],[]).append(p)
cols={}; nparts=0; nsg=0
for g,ps in groups.items():
    xs=[]
    for i,p in enumerate(ps):
        nm=g if len(ps)==1 else f"{g}_{i+1:02d}"
        if p.get('panel'): nm=g   # interactive part keeps the exact name
        kids=""
        if p.get('panel'): kids+=surfacegui(p['panel'],g); nsg+=1
        if p.get('light'): kids+=light(p['light'])
        transp=0.7 if p.get('marker') else (0.6 if p['mat']=="Vidrio" else 0)
        if p.get('camera'):
            # camera anchor: looks toward the model (+Z world). Rotation = 180 deg about Y
            c=p['c']; pos=[c[0],c[2],-c[1]]
            xs.append(f'''<Item class="Part" referent="{R()}"><Properties><string name="Name">{nm}</string><bool name="Anchored">true</bool><bool name="CanCollide">false</bool><bool name="CanQuery">false</bool><bool name="CanTouch">false</bool>
{cf(pos,[[-1,0,0],[0,1,0],[0,0,-1]])}<Vector3 name="size"><X>1</X><Y>1</Y><Z>1</Z></Vector3><float name="Transparency">1</float></Properties></Item>'''); nparts+=1; continue
        xs.append(part(nm,p['kind'],p['c'],p['size'],p['rot'],p['mat'],transp,not p.get('marker'),kids)); nparts+=1
    body="".join(xs)
    cols.setdefault(colfor(g),[]).append(body if len(ps)==1 else model(g,body))
root=model("TiendaCabana","".join(model(c,"".join(v)) for c,v in cols.items()))
out=f'<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4"><External>null</External><External>nil</External>{root}</roblox>'
open(f'{OUT}/modelo/tienda_cabana_parts.rbxmx','w').write(out)
xml.dom.minidom.parseString(out); print("ok parts:",nparts,"surfaceguis:",nsg)
