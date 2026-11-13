# before/after sheets: v1 thumb vs v2 studio render, same asset names + tris
import json, os
from PIL import Image, ImageDraw, ImageFont
V1="/workspace/dl-assets"; V2="/workspace/dl-assets-v2"
old=json.load(open(f"{V1}/scripts/model_stats.json")); new=json.load(open(f"{V2}/modelos/stats_v2.json"))
F=lambda s,b=True: ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if b else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",s)
order=["Templo_Pagoda","Voxel_Tower","Bosque_Windmill","Bosque_Wood_Bridge","Bosque_Round_Tree","Invierno_Pine_Snow","Comun_Rock","Espacio_Crystals",
"Animal_Whale","Animal_Deer","Animal_Fox","Animal_Bird","DL_Tile_Straight_8","DL_Tile_Corner","DL_Crown","DL_Gem","DL_Gate_Start",
"Music_Speaker_Cube","Music_EQ_Bars_Row","Music_Piston","Music_Beat_Pillar"]
C=330; PAD=16; CARD=(198,207,222)
def pair(n):
    w=2*C+3*PAD; h=C+70; im=Image.new("RGB",(w,h),(245,247,250)); d=ImageDraw.Draw(im)
    d.text((PAD,8),n,font=F(20),fill=(30,34,48))
    o=Image.open(f"{V1}/previews/thumbs/{n}.png").convert("RGBA")
    bg=Image.new("RGBA",o.size,CARD+(255,)); bg.alpha_composite(o); o=bg.convert("RGB").resize((C,C))
    nn=Image.open(f"{V2}/renders/{n}.png").convert("RGB").resize((C,C),Image.LANCZOS)
    im.paste(o,(PAD,40)); im.paste(nn,(2*PAD+C,40))
    for x,lab,col in [(PAD,"ANTES (v1)",(120,120,130)),(2*PAD+C,"DESPUES (v2)",(20,140,90))]:
        d.rectangle([x,40,x+150,66],fill=col); d.text((x+8,44),lab,font=F(15),fill="white")
    to=old.get(n,{}).get("triangulos","?"); tn=new[n]["tris"]
    d.text((PAD,h-26),f"{to} tris",font=F(15,False),fill=(90,90,100)); d.text((2*PAD+C,h-26),f"{tn} tris  |  {new[n]['colores']} colores",font=F(15,False),fill=(20,110,70))
    return im
os.makedirs(f"{V2}/comparacion",exist_ok=True)
pairs=[pair(n) for n in order]
pw,ph=pairs[0].size; cols=3
def sheet(items,fn,title):
    rows=(len(items)+cols-1)//cols
    S=Image.new("RGB",(cols*pw+(cols+1)*12,rows*ph+(rows+1)*12+70),(226,231,239)); d=ImageDraw.Draw(S)
    d.text((16,18),title,font=F(30),fill=(30,34,48))
    for i,p in enumerate(items): S.paste(p,(12+(i%cols)*(pw+12),82+(i//cols)*(ph+12)))
    S.save(fn,optimize=True); print(fn,S.size)
sheet(pairs[:12],f"{V2}/comparacion/antes_despues_01_estructuras_naturaleza_animales.png","Antes vs Despues  -  Estructuras, Naturaleza, Animales")
sheet(pairs[12:],f"{V2}/comparacion/antes_despues_02_jugabilidad_musica.png","Antes vs Despues  -  Jugabilidad y Musica")
# textures + skies before/after
def tex_pair(oldp,newp,name):
    w=2*420+3*PAD; im=Image.new("RGB",(w,420+70),(245,247,250)); d=ImageDraw.Draw(im); d.text((PAD,8),name,font=F(20),fill=(30,34,48))
    im.paste(Image.open(oldp).convert("RGB").resize((420,420)),(PAD,40)); im.paste(Image.open(newp).convert("RGB").resize((420,420),Image.LANCZOS),(2*PAD+420,40))
    for x,lab,col in [(PAD,"ANTES (v1)",(120,120,130)),(2*PAD+420,"DESPUES (v2)",(20,140,90))]:
        d.rectangle([x,40,x+150,66],fill=col); d.text((x+8,44),lab,font=F(15),fill="white")
    return im
tp=[tex_pair(f"{V1}/texturas/bosque/Tex_Bosque_Camino_Piedras.png",f"{V2}/texturas/Tex_Bosque_Camino_Piedras.png","Tex_Bosque_Camino_Piedras (1024, seamless)"),
    tex_pair(f"{V1}/texturas/templo/Tex_Templo_Piedra_Losas.png",f"{V2}/texturas/Tex_Templo_Piedra_Losas.png","Tex_Templo_Piedra_Losas (1024, seamless)")]
sk=[]
for s in ["Sky_Bosque_Dia","Sky_Voxel_Noche"]:
    a=Image.open(f"{V1}/cielos/{s}/preview_horizonte.png").convert("RGB").resize((868,217)); b=Image.open(f"{V2}/cielos/{s}/preview_horizonte.png").convert("RGB").resize((868,217),Image.LANCZOS)
    im=Image.new("RGB",(868+2*PAD,217*2+110),(245,247,250)); d=ImageDraw.Draw(im); d.text((PAD,8),s+" (horizonte 360)",font=F(20),fill=(30,34,48))
    im.paste(a,(PAD,40)); im.paste(b,(PAD,40+217+30))
    d.text((PAD,40+217+4),"ANTES (v1) arriba  /  DESPUES (v2) abajo",font=F(15),fill=(20,110,70)); sk.append(im)
W=max(t.size[0] for t in tp+sk)
H=sum(t.size[1] for t in tp)+sum(t.size[1] for t in sk)+100
S=Image.new("RGB",(W*2+36,max(tp[0].size[1]+tp[1].size[1],sk[0].size[1]+sk[1].size[1])+100),(226,231,239)); d=ImageDraw.Draw(S)
d.text((16,18),"Antes vs Despues  -  Texturas y Cielos",font=F(30),fill=(30,34,48))
y=82
for t in tp: S.paste(t,(12,y)); y+=t.size[1]+12
y=82
for t in sk: S.paste(t,(24+W,y)); y+=t.size[1]+12
S.save(f"{V2}/comparacion/antes_despues_03_texturas_cielos.png",optimize=True); print("tex sheet",S.size)
