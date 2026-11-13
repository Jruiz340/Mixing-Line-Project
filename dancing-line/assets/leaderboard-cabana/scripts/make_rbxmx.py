# Builds a Roblox .rbxmx (Parts + SurfaceGuis + PointLights) from prims.json exported by build_leaderboard.py
import json, math, itertools
from xml.sax.saxutils import escape
D=json.load(open('/workspace/leaderboard-cabana/scripts/prims.json'))
prims, mats = D['prims'], D['mats']
MAT_TOKEN={"Plastic":256,"SmoothPlastic":272,"Neon":288,"Wood":512,"WoodPlanks":528,"Slate":800,"Metal":1088,"Grass":1280,"Snow":1328}
SHAPE={"ball":0,"box":1,"cyl":2}
FACE={"Right":0,"Top":1,"Back":2,"Left":3,"Bottom":4,"Front":5}
ref=itertools.count(1)
def R(): return f"RBX{next(ref):08X}"
def mm(a,b): return [[sum(a[i][k]*b[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
P=[[1,0,0],[0,0,1],[0,-1,0]]   # blender -> roblox
Q=[[1,0,0],[0,0,1],[0,-1,0]]   # roblox local axes from blender local axes
def h2c(h): h=h.lstrip('#'); return [int(h[i:i+2],16) for i in (0,2,4)]
def c3u8(h): r,g,b=h2c(h); return (0xFF<<24)|(r<<16)|(g<<8)|b
def cframe(name,pos,rot):
    s=f'<CoordinateFrame name="{name}"><X>{pos[0]:.4f}</X><Y>{pos[1]:.4f}</Y><Z>{pos[2]:.4f}</Z>'
    for i in range(3):
        for j in range(3): s+=f'<R{i}{j}>{rot[i][j]:.6f}</R{i}{j}>'
    return s+'</CoordinateFrame>'
FONT='<Font name="FontFace"><Family><url>rbxasset://fonts/families/FredokaOne.json</url></Family><Weight>400</Weight><Style>Normal</Style></Font>'
def label(name,text,color,pos=(0,0),size=(1,1),xalign=2,stroke=False):
    r,g,b=[c/255 for c in h2c(color)]
    return f'''<Item class="TextLabel" referent="{R()}"><Properties><string name="Name">{name}</string>
<string name="Text">{escape(text)}</string>{FONT}<bool name="TextScaled">true</bool>
<Color3 name="TextColor3"><R>{r:.4f}</R><G>{g:.4f}</G><B>{b:.4f}</B></Color3>
<float name="BackgroundTransparency">1</float><token name="TextXAlignment">{xalign}</token>
<float name="TextStrokeTransparency">{0.6 if stroke else 1}</float>
<UDim2 name="Position"><XS>{pos[0]}</XS><XO>0</XO><YS>{pos[1]}</YS><YO>0</YO></UDim2>
<UDim2 name="Size"><XS>{size[0]}</XS><XO>0</XO><YS>{size[1]}</YS><YO>0</YO></UDim2></Properties></Item>'''
def surfacegui(panel):
    face=FACE[panel.get('face','Front')]
    k=panel['kind']; col=panel['color']
    if k=="row":
        kids=label("Nombre","Jugador",col,(0.03,0.08),(0.62,0.84),0)+label("Monto","R$ 0","#FFD15C",(0.66,0.08),(0.31,0.84),1)
    else:
        kids=label("Texto",panel['text'],col,(0.04,0.08),(0.92,0.84),2,stroke=(k=="podium"))
    return f'''<Item class="SurfaceGui" referent="{R()}"><Properties><string name="Name">SurfaceGui</string>
<token name="Face">{face}</token><token name="SizingMode">1</token><float name="PixelsPerStud">50</float>
<float name="LightInfluence">0</float><bool name="ResetOnSpawn">false</bool></Properties>{kids}</Item>'''
def light(l):
    return f'''<Item class="PointLight" referent="{R()}"><Properties><string name="Name">PointLight</string>
<float name="Brightness">{l['brightness']}</float><float name="Range">{l['range']}</float><bool name="Shadows">true</bool>
<Color3 name="Color"><R>1</R><G>0.70</G><B>0.40</B></Color3></Properties></Item>'''
def part(name,kind,c,size,rot,mat,transp=0,collide=True,children=""):
    pos=[c[0],c[2],-c[1]]
    rr=mm(mm(P,rot),Q)
    sz=[size[0],size[2],size[1]]
    hexc,_,_,_,rmat=mats[mat]
    return f'''<Item class="Part" referent="{R()}"><Properties><string name="Name">{name}</string>
<bool name="Anchored">true</bool><bool name="CanCollide">{str(collide).lower()}</bool>
{cframe("CFrame",pos,rr)}<Vector3 name="size"><X>{sz[0]:.4f}</X><Y>{sz[1]:.4f}</Y><Z>{sz[2]:.4f}</Z></Vector3>
<Color3uint8 name="Color3uint8">{c3u8(hexc)}</Color3uint8><token name="Material">{MAT_TOKEN[rmat]}</token>
<token name="shape">{SHAPE[kind]}</token><float name="Transparency">{transp}</float>
<token name="TopSurface">0</token><token name="BottomSurface">0</token></Properties>{children}</Item>'''
def model(name,inner): return f'<Item class="Model" referent="{R()}"><Properties><string name="Name">{name}</string></Properties>{inner}</Item>'

def colfor(g):
    for pre,c in [("Board","Leaderboard"),("Donate","Donacion"),("Row","Leaderboard"),("Podium","Podium"),("Spot","Podium"),("Lantern","Luces"),("Eave","Luces"),("Cabin_Window_Glow","Luces"),("Decor","Decor"),("Base","Cabana"),("Cabin","Cabana"),("Roof","Cabana")]:
        if g.startswith(pre): return c
    return "Cabana"
groups={}
for p in prims: groups.setdefault(p['group'],[]).append(p)
cols={}
for g,ps in groups.items():
    xml=[]
    for i,p in enumerate(ps):
        nm=g if len(ps)==1 else f"{g}_{i+1:02d}"
        kids=""
        if p.get('panel'): kids+=surfacegui(p['panel'])
        if p.get('light'): kids+=light(p['light'])
        if p['kind']=="cone":   # stylised pine tier = block rotated 45 deg
            s=p['size']; rot=[[math.cos(math.pi/4),-math.sin(math.pi/4),0],[math.sin(math.pi/4),math.cos(math.pi/4),0],[0,0,1]]
            xml.append(part(nm,"box",p['c'],[s[0],s[1],s[2]*0.55],rot,p['mat'])); continue
        transp = 0.7 if p.get('marker') else (1 if (p.get('panel') or {}).get('transparent_part') else 0)
        collide = not (p.get('marker') or p.get('rbx_only'))
        xml.append(part(nm,p['kind'],p['c'],p['size'],p['rot'],p['mat'],transp,collide,kids))
    body="".join(xml)
    cols.setdefault(colfor(g),[]).append(body if len(ps)==1 else model(g,body))
root=model("LeaderboardCabana","".join(model(c,"".join(v)) for c,v in cols.items()))
out=f'<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4"><External>null</External><External>nil</External>{root}</roblox>'
open('/workspace/leaderboard-cabana/modelo/leaderboard_cabana_parts.rbxmx','w').write(out)
import xml.dom.minidom; xml.dom.minidom.parseString(out); print("ok parts:",out.count('class="Part"'))
