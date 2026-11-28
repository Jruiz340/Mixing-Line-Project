import random, math, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter
G="/usr/share/fonts/truetype/sand-box/google/"
def font(name, size):
    for p in (G+"Alegreya Sans/AlegreyaSans-%s.ttf"%name,):
        if os.path.exists(p): return ImageFont.truetype(p,size)
    return ImageFont.load_default()
def serif(size, bold=True):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf",):
        return ImageFont.truetype(p,size)
H=lambda s:tuple(int(s.lstrip('#')[i:i+2],16) for i in (0,2,4))
WOOD1,WOOD2="#2B1D14","#3A2819"
BRASS="#B08D4F"; BRASS2="#8E7447"; PARCH="#E4D5B0"; PARCH2="#CDBB92"; INK="#2A1D14"; WAXR="#8E3B34"; WAXG="#5C7A4E"; GRAY="#7A746E"
def wood(w,h,seed=1):
    rnd=random.Random(seed)
    im=Image.new("RGB",(w,h),H(WOOD1)); d=ImageDraw.Draw(im)
    for x in range(0,w,2):
        v=rnd.randint(-8,8); base=H(WOOD2)
        d.line([(x,0),(x,h)],fill=tuple(max(0,min(255,c+v)) for c in base))
    for _ in range(600):
        x=rnd.randint(0,w); y=rnd.randint(0,h); l=rnd.randint(40,200)
        d.line([(x,y),(x+rnd.randint(-3,3),y+l)],fill=tuple(c+rnd.randint(-12,6) for c in H(WOOD1)),width=1)
    # viñeta
    v=Image.new("L",(w,h),0); vd=ImageDraw.Draw(v); vd.ellipse([-w*0.2,-h*0.2,w*1.2,h*1.2],fill=255)
    v=v.filter(ImageFilter.GaussianBlur(min(w,h)//5))
    dark=Image.new("RGB",(w,h),(14,9,6)); im=Image.composite(im,dark,v)
    return im
def rr(d,box,r,fill,outline=None,width=2): d.rounded_rectangle(box,r,fill=fill,outline=outline,width=width)
def card(im,box,fill=PARCH,r=18,shadow=True):
    x0,y0,x1,y1=box
    if shadow:
        sh=Image.new("RGBA",im.size,(0,0,0,0)); sd=ImageDraw.Draw(sh); sd.rounded_rectangle((x0+6,y0+8,x1+6,y1+8),r,fill=(0,0,0,110))
        sh=sh.filter(ImageFilter.GaussianBlur(7)); im.paste(sh,(0,0),sh)
    d=ImageDraw.Draw(im); rr(d,box,r,fill,BRASS2,3); rr(d,(x0+7,y0+7,x1-7,y1-7),r-6,None,BRASS,1)
def text(d,xy,s,f,fill=INK,anchor="la"): d.text(xy,s,font=f,fill=fill,anchor=anchor)
def wrap(d,s,f,maxw):
    out=[];cur=""
    for wd in s.split():
        t=(cur+" "+wd).strip()
        if d.textlength(t,font=f)<=maxw: cur=t
        else: out.append(cur);cur=wd
    if cur: out.append(cur)
    return out
def seal(d,c,r,color=WAXR):
    x,y=c; d.ellipse([x-r,y-r,x+r,y+r],fill=color,outline="#5A2420" if color==WAXR else "#3E5434",width=2); d.ellipse([x-r*0.6,y-r*0.6,x+r*0.6,y+r*0.6],outline="#B96A5F" if color==WAXR else "#8FB07F",width=1)
GCOL={"compas":"#B8964E","primavera":"#7FA06A","girasoles":"#D8B24A","cerezo":"#C9889A","bambu":"#86A06E","selva":"#5E8F5A","sabana":"#C0A064","desierto":"#D2A870","oasis":"#5FA39B","oeste":"#B5694A","playa":"#D9C79A","arrecife":"#D08A7A","manglar":"#6F8F6A","otono":"#C98A3E","luciernagas":"#E0CB6A","pantano":"#6E7F4F","hongos":"#A58AA8","cristal":"#8FB4C4","ruinas":"#A39A8A","volcan":"#C0583A","tormenta":"#7F8AA6","invierno":"#A9C3D1","glaciar":"#8EC1D6","aurora":"#7DC4A8","montana":"#9AA4AE"}
SKY={1:("#E8B98F","#F2D9B8"),2:("#9DB8C6","#D9E4E6"),3:("#D18F4F","#E8B57A"),4:("#26324A","#46567A"),5:("#4C7F7A","#8E6FA0")}
