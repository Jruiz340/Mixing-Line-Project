# Mock SurfaceGui contents (original art) used for the mock-UI renders. 100 px per stud.
import json, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter
OUT="/workspace/tienda-cabana"; PX=100
P=json.load(open(f"{OUT}/scripts/panels.json"))
LIL="/usr/share/fonts/truetype/sand-box/google/Lilita One/LilitaOne-Regular.ttf"
F=lambda s: ImageFont.truetype(LIL,int(s))
DARK=(62,42,31,255); CREAM=(246,232,200,255); GOLD=(217,164,65,255); GREEN=(79,127,58,255)
def txt(d,xy,s,size,fill=DARK,anchor="mm",stroke=0,sfill=None,maxw=None):
    f=F(size)
    while maxw and d.textlength(s,font=f)>maxw and size>10: size*=0.94; f=F(size)
    d.text(xy,s,font=f,fill=fill,anchor=anchor,stroke_width=stroke,stroke_fill=sfill)
def coin(d,c,r):
    x,y=c; d.ellipse([x-r,y-r,x+r,y+r],fill=(176,122,36,255)); d.ellipse([x-r*0.86,y-r*0.86,x+r*0.86,y+r*0.86],fill=GOLD)
    d.ellipse([x-r*0.55,y-r*0.55,x+r*0.55,y+r*0.55],outline=(176,122,36,255),width=max(2,int(r*0.12)))
    d.polygon([(x,y-r*0.32),(x+r*0.1,y-r*0.08),(x+r*0.33,y-r*0.06),(x+r*0.15,y+r*0.1),(x+r*0.22,y+r*0.34),(x,y+r*0.2),(x-r*0.22,y+r*0.34),(x-r*0.15,y+r*0.1),(x-r*0.33,y-r*0.06),(x-r*0.1,y-r*0.08)],fill=(250,226,150,255))
def paw(d,c,r,fill=DARK):
    x,y=c; d.ellipse([x-r*0.55,y-r*0.1,x+r*0.55,y+r*0.75],fill=fill)
    for dx,dy in [(-0.62,-0.35),(-0.22,-0.72),(0.22,-0.72),(0.62,-0.35)]: d.ellipse([x+dx*r-r*0.22,y+dy*r-r*0.26,x+dx*r+r*0.22,y+dy*r+r*0.26],fill=fill)
def leaf(d,c,r,fill=GREEN,ang=-0.6):
    x,y=c; pts=[]
    for t in range(0,361,15):
        a=math.radians(t); px=math.cos(a)*r; py=math.sin(a)*r*0.45
        pts.append((x+px*math.cos(ang)-py*math.sin(ang),y+px*math.sin(ang)+py*math.cos(ang)))
    d.polygon(pts,fill=fill); d.line([(x-r*math.cos(ang),y-r*math.sin(ang)),(x+r*math.cos(ang),y+r*math.sin(ang))],fill=(48,82,36,255),width=max(2,int(r*0.1)))
ICON={"Destacado":"star","Personajes":"paw","Líneas":"line","Adornos":"gem","Mascotas":"heart","Emotes":"smile"}
def icon(d,kind,c,r,fill=DARK):
    x,y=c
    if kind=="paw": paw(d,c,r,fill)
    elif kind=="star":
        d.polygon([(x+r*math.cos(math.radians(-90+36*i))*(1 if i%2==0 else 0.45),y+r*math.sin(math.radians(-90+36*i))*(1 if i%2==0 else 0.45)) for i in range(10)],fill=fill)
    elif kind=="line":
        pts=[(x-r,y+r*0.5),(x-r*0.3,y+r*0.5),(x-r*0.3,y-r*0.2),(x+r*0.4,y-r*0.2),(x+r*0.4,y-r*0.7),(x+r,y-r*0.7)]
        d.line(pts,fill=(34,170,180,255),width=int(r*0.38),joint="curve")
    elif kind=="gem": d.polygon([(x-r*0.8,y-r*0.25),(x-r*0.4,y-r*0.75),(x+r*0.4,y-r*0.75),(x+r*0.8,y-r*0.25),(x,y+r*0.85)],fill=(70,150,200,255),outline=fill,width=3)
    elif kind=="heart":
        d.ellipse([x-r*0.9,y-r*0.7,x,y+r*0.1],fill=(190,70,60,255)); d.ellipse([x,y-r*0.7,x+r*0.9,y+r*0.1],fill=(190,70,60,255)); d.polygon([(x-r*0.86,y-r*0.15),(x+r*0.86,y-r*0.15),(x,y+r*0.85)],fill=(190,70,60,255))
    elif kind=="smile":
        d.ellipse([x-r,y-r,x+r,y+r],fill=(240,190,70,255),outline=fill,width=3); d.ellipse([x-r*0.45,y-r*0.4,x-r*0.2,y-r*0.05],fill=fill); d.ellipse([x+r*0.2,y-r*0.4,x+r*0.45,y-r*0.05],fill=fill)
        d.arc([x-r*0.55,y-r*0.3,x+r*0.55,y+r*0.6],20,160,fill=fill,width=4)
def canvas(p): return Image.new("RGBA",(int(p["w"]*PX),int(p["h"]*PX)),(0,0,0,0))
def rr(d,box,r,fill=None,outline=None,width=1): d.rounded_rectangle(box,r,fill=fill,outline=outline,width=width)
for name,p in P.items():
    k=p.get("kind"); im=canvas(p); d=ImageDraw.Draw(im); W,H=im.size
    if k=="tab":
        sel=p.get("selected")
        icon(d,ICON[p["text"]],(H*0.48,H/2),H*0.28)
        txt(d,(H*0.9+(W-H*0.9)/2,H/2+2),p["text"],H*0.42,maxw=W-H*1.05)
        if sel: rr(d,[4,4,W-4,H-4],12,outline=(217,164,65,255),width=6)
    elif k=="card":
        th=Image.open(f"/workspace/dl-assets-v2/previews/thumbs/{p['icon']}.png").convert("RGB")
        iw=W-36; ih=int(H*0.58); th=th.resize((iw,iw)).crop((0,(iw-ih)//2+int(iw*0.04),iw,(iw-ih)//2+ih+int(iw*0.04)))
        mask=Image.new("L",(iw,ih),0); ImageDraw.Draw(mask).rounded_rectangle([0,0,iw-1,ih-1],18,fill=255)
        rr(d,[14,14,W-14,18+ih+4],20,fill=(139,94,60,255)); im.paste(th,(18,18),mask)
        txt(d,(W/2,ih+18+H*0.11),p["text"],H*0.12,maxw=W-40)
        y=H-H*0.12; coin(d,(W*0.36,y),H*0.065); txt(d,(W*0.36+H*0.09,y+2),f"{p['price']:,}",H*0.11,anchor="lm")
        rr(d,[W-H*0.22,y-H*0.075,W-H*0.07,y+H*0.075],12,fill=(139,94,60,255)); paw(d,(W-H*0.145,y+2),H*0.045,CREAM)
    elif k=="screen":
        sc=Image.open("/workspace/dl-assets-v2/renders/escena_01_bosque.png").convert("RGB")
        sw,sh=sc.size; tw=int(sh*W/H); x0=int(sw*0.62-tw/2); x0=max(0,min(sw-tw,x0))
        sc=sc.crop((x0,0,x0+tw,sh)).resize((W,H)).convert("RGBA")
        vg=Image.new("L",(W,H),0); ImageDraw.Draw(vg).ellipse([-W*0.3,-H*0.15,W*1.3,H*1.15],fill=255); vg=vg.filter(ImageFilter.GaussianBlur(60))
        dark=Image.new("RGBA",(W,H),(20,14,8,255)); im=Image.composite(sc,dark,vg)
        d=ImageDraw.Draw(im); rr(d,[W*0.3,H*0.1,W*0.7,H*0.15],16,fill=(30,20,12,170)); txt(d,(W*0.5,H*0.125),"Vista previa",H*0.032,fill=CREAM)
    elif k=="nameplate":
        paw(d,(H*0.5,H*0.5),H*0.24); leaf(d,(W-H*0.5,H*0.5),H*0.3)
        txt(d,(W/2,H*0.38),p["text"],H*0.42,maxw=W-H*2); txt(d,(W/2,H*0.77),p.get("sub",""),H*0.2,fill=(92,64,44,255),maxw=W-H*2)
    elif k=="header":
        leaf(d,(H*0.55,H/2),H*0.32); txt(d,(H*1.05,H/2+2),p["text"],H*0.58,anchor="lm")
        tl=H*1.05+d.textlength(p["text"],font=F(H*0.58))+30; d.line([(tl,H/2),(W-H*0.6,H/2)],fill=DARK,width=5); d.ellipse([W-H*0.7,H/2-10,W-H*0.5,H/2+10],outline=DARK,width=5)
    elif k=="button_icon":
        d.polygon([(W*0.22,H/2),(W*0.45,H*0.2),(W*0.45,H*0.38),(W*0.78,H*0.38),(W*0.78,H*0.62),(W*0.45,H*0.62),(W*0.45,H*0.8)],fill=DARK)
    elif k=="coins": txt(d,(W*0.52,H/2+3),p["text"],H*0.5,maxw=W*0.4)
    elif k=="info":
        x=H*0.45; d.rectangle([x-18,H*0.3,x+18,H*0.72],fill=(255,190,90,255),outline=DARK,width=5); d.polygon([(x-26,H*0.3),(x+26,H*0.3),(x,H*0.14)],fill=DARK); d.rectangle([x-24,H*0.72,x+24,H*0.8],fill=DARK)
        txt(d,(H*0.9,H*0.36),"¡Los objetos desbloqueados",H*0.2,anchor="lm"); txt(d,(H*0.9,H*0.64),"aparecerán en tu aldea!",H*0.2,anchor="lm")
    elif k=="button":
        txt(d,(W/2,H/2+3),p["text"],H*0.36,maxw=W*0.86)
    elif k=="button_main":
        txt(d,(W/2,H*0.36),p["text"],H*0.33,fill=CREAM,stroke=3,sfill=(40,64,28,255)); coin(d,(W*0.36,H*0.72),H*0.13); txt(d,(W*0.36+H*0.2,H*0.73),"1,200",H*0.25,fill=CREAM,anchor="lm",stroke=2,sfill=(40,64,28,255))
    else: continue
    im.save(f"{OUT}/ui_mock/{name}.png"); print(name,im.size)
