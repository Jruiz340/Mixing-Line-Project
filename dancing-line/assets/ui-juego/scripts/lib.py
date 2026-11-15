# Shared procedural drawing kit for TIENDA PREMIUM (original art, numpy + PIL). Cabin style shared with /workspace/tienda-cabana.
import numpy as np, math
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageEnhance
from scipy import ndimage
TEX="/workspace/tienda-cabana/texturas"
FONTS={"titulo":"/usr/share/fonts/truetype/sand-box/google/Alfa Slab One/AlfaSlabOne-Regular.ttf",
       "lilita":"/usr/share/fonts/truetype/sand-box/google/Lilita One/LilitaOne-Regular.ttf",
       "fredoka":"/usr/share/fonts/truetype/sand-box/google/Fredoka/Fredoka-VariableFont_wdth,wght.ttf"}
def font(kind,size,weight="Bold"):
    f=ImageFont.truetype(FONTS[kind],int(size))
    if kind=="fredoka": f.set_variation_by_name(weight)
    return f
PAL={"madera_oscura":"#3E2A1F","madera_premium":"#2A1810","madera_media":"#6B4F3A","madera_clara":"#8B5E3C","oro":"#D9A441","oro_claro":"#FFE29A",
     "oro_oscuro":"#8A5A1A","terciopelo":"#6B1F2E","crema":"#F3E2B8","pergamino":"#EAD9B5","verde":"#4F7F3A","rojo":"#B5322B","texto_oscuro":"#2A1810","morado":"#7B4FC9"}
def hx(h): h=h.lstrip('#'); return np.array([int(h[i:i+2],16) for i in (0,2,4)],float)
_tex={}
def tex(name):
    if name not in _tex: _tex[name]=np.asarray(Image.open(f"{TEX}/{name}.png").convert("RGB"),float)
    return _tex[name]
def tile(t,w,h,rot=False,scale=1.0,off=(0,0)):
    if rot: t=np.rot90(t)
    if scale!=1.0:
        im=Image.fromarray(t.astype(np.uint8)); im=im.resize((max(8,int(im.width*scale)),max(8,int(im.height*scale))),Image.LANCZOS); t=np.asarray(im,float)
    th,tw=t.shape[:2]; ry=int(np.ceil((h+off[1])/th))+1; rx=int(np.ceil((w+off[0])/tw))+1
    big=np.tile(t,(ry,rx,1)); return big[off[1]:off[1]+h,off[0]:off[0]+w]
rng=np.random.default_rng(5)
def noise(w,h,scale=8,seed=0):
    r=np.random.default_rng(seed); n=r.random((h//scale+3,w//scale+3))
    return ndimage.zoom(n,scale,order=3)[:h,:w]
def material(kind,w,h,seed=0):
    o=(int(rng.integers(0,300)),int(rng.integers(0,300)))
    if kind=="madera_premium":
        m=tile(tex("Tex_Madera_Oscura"),w,h,rot=True,scale=0.7,off=o)*np.array([0.82,0.66,0.58])
    elif kind=="madera_oscura": m=tile(tex("Tex_Madera_Oscura"),w,h,rot=True,scale=0.7,off=o)
    elif kind=="madera_media": m=tile(tex("Tex_Madera_Media"),w,h,rot=True,scale=0.7,off=o)
    elif kind=="madera_clara": m=tile(tex("Tex_Madera_Clara"),w,h,rot=True,scale=0.7,off=o)
    elif kind=="madera_corte": m=tile(tex("Tex_Madera_Corte"),w,h,rot=True,scale=0.7,off=o)
    elif kind=="pergamino": m=tile(tex("Tex_Pergamino"),w,h,scale=0.8,off=o)
    elif kind=="oro":
        y=np.linspace(0,1,h)[:,None]; base=np.interp(y,[0,0.35,0.55,1],[0,1,1,2])
        a,b,c=hx("#FFE9A8"),hx("#E3AE48"),hx("#8F5C1C")
        t=np.clip(base,0,2); m=np.where(t[...,None]<1,a+(b-a)*t[...,None],b+(c-b)*(t[...,None]-1))
        m=np.broadcast_to(m,(h,w,3)).copy(); m*=(0.95+0.08*noise(w,h,6,seed))[...,None]
    elif kind=="terciopelo":
        n=noise(w,h,3,seed)*0.5+noise(w,h,16,seed+1)*0.5
        y=np.linspace(0,1,h)[:,None]; sheen=0.75+0.45*np.exp(-((y-0.3)/0.22)**2)
        m=hx("#6B1F2E")[None,None,:]*(sheen*(0.85+0.3*n))[...,None]
    elif kind=="verde_lacado":
        y=np.linspace(0,1,h)[:,None]; m=np.broadcast_to((hx("#6FA34E")*(1-y)+hx("#3E6A2C")*y)[...,None,:].reshape(h,1,3),(h,w,3)).copy()
        m*=(0.96+0.06*noise(w,h,6,seed))[...,None]
    elif kind=="rojo_lacado":
        y=np.linspace(0,1,h)[:,None]; m=np.broadcast_to((hx("#D9483E")*(1-y)+hx("#8E1F1A")*y).reshape(h,1,3),(h,w,3)).copy()
    elif kind=="morado_lacado":
        y=np.linspace(0,1,h)[:,None]; m=np.broadcast_to((hx("#9C6BE0")*(1-y)+hx("#4E2A8C")*y).reshape(h,1,3),(h,w,3)).copy()
    elif kind=="hueco": m=np.broadcast_to(hx("#1C110B"),(h,w,3)).copy()*(0.9+0.15*noise(w,h,10,seed))[...,None]
    else: m=np.broadcast_to(hx(kind),(h,w,3)).copy()
    return m
def rrect_mask(w,h,box,r):
    im=Image.new("L",(w,h),0); ImageDraw.Draw(im).rounded_rectangle(box,radius=r,fill=255); return np.asarray(im,float)/255
def ellipse_mask(w,h,box):
    im=Image.new("L",(w,h),0); ImageDraw.Draw(im).ellipse(box,fill=255); return np.asarray(im,float)/255
def bevel_shade(mask,bevel,strength=0.55,light=(-0.6,-0.8)):
    """returns multiplicative shade from a rounded bevel along mask edges"""
    inside=mask>0.5
    d=ndimage.distance_transform_edt(inside)
    hgt=np.clip(d/bevel,0,1); hgt=np.sin(hgt*np.pi/2)
    hgt=ndimage.gaussian_filter(hgt,max(0.6,bevel*0.12))
    gy,gx=np.gradient(hgt)
    L=np.array(light); L=L/np.linalg.norm(L)
    sh=-(gx*L[0]+gy*L[1])*bevel*strength*1.6
    return 1+np.clip(sh,-0.6,0.8)
def inner_shadow(mask,size=10,strength=0.5,off=(4,6)):
    inv=1-mask; sh=ndimage.shift(inv,(off[1],off[0]),order=0,mode='constant',cval=1)
    sh=ndimage.gaussian_filter(sh,size)*mask
    return 1-strength*np.clip(sh*1.6,0,1)
class Canvas:
    def __init__(s,w,h): s.w,s.h=w,h; s.rgb=np.zeros((h,w,3)); s.a=np.zeros((h,w))
    def layer(s,mask,rgb,alpha=1.0):
        m=np.clip(mask*alpha,0,1)[...,None]; s.rgb=s.rgb*(1-m)+rgb*m; s.a=s.a+(1-s.a)*m[...,0]
    def shadow(s,mask,blur=10,off=(0,8),alpha=0.5):
        sm=ndimage.gaussian_filter(ndimage.shift(mask,(off[1],off[0]),order=1),blur)*alpha
        s.rgb=s.rgb*(1-sm[...,None]); s.a=s.a+(1-s.a)*sm
    def image(s,down=1):
        rgb=np.clip(s.rgb,0,255).astype(np.uint8); a=np.clip(s.a*255,0,255).astype(np.uint8)
        im=Image.fromarray(np.dstack([rgb,a]),"RGBA")
        if down>1: im=im.resize((s.w//down,s.h//down),Image.LANCZOS)
        return im
def shaded(kind,mask,bevel,seed=0,strength=0.55,extra=None):
    h,w=mask.shape; m=material(kind,w,h,seed)*bevel_shade(mask,bevel,strength)[...,None]
    if extra is not None: m=m*extra[...,None]
    return m
def plaque(w,h,r=22,frame="madera_premium",inner="madera_media",border=16,trim="oro",trim_w=5,shadow=True,studs=True,nails=False,ss=2,pad=14,seed=0,inner_r=None,glow=None):
    """Framed plaque. Returns (image, slice_px) where slice_px is a safe 9-slice inset in final px."""
    W,H=(w+2*pad)*ss,(h+2*pad)*ss; c=Canvas(W,H); P=pad*ss; R=r*ss; B=border*ss; T=trim_w*ss
    outer=rrect_mask(W,H,(P,P,W-P-1,H-P-1),R)
    if glow:
        g=ndimage.gaussian_filter(outer,14*ss); c.layer(np.clip(g*2.2,0,1),hx(glow),0.9)
    if shadow: c.shadow(outer,blur=7*ss,off=(0,6*ss),alpha=0.55)
    c.layer(outer,shaded(frame,outer,6*ss,seed))
    if trim:
        tr_o=rrect_mask(W,H,(P+B-T-2*ss,P+B-T-2*ss,W-P-B+T+2*ss,H-P-B+T+2*ss),max(2,R-B+T))
        c.layer(tr_o,shaded(trim,tr_o,2.5*ss,seed+1,0.8))
    ir=inner_r if inner_r is not None else max(4,R-B)
    inn=rrect_mask(W,H,(P+B,P+B,W-P-B,H-P-B),ir*ss if inner_r is not None else max(4*ss,R-B))
    if inner:
        c.layer(inn,shaded(inner,inn,3*ss,seed+2,0.35,inner_shadow(inn,6*ss,0.55,(3*ss,5*ss))))
    if studs:
        for cx in (P+B*0.5+R*0.15, W-P-B*0.5-R*0.15):
            for cy in (P+B*0.5+R*0.15, H-P-B*0.5-R*0.15):
                rr=max(4,B*0.36); m=ellipse_mask(W,H,(cx-rr,cy-rr,cx+rr,cy+rr)); c.layer(m,shaded("oro",m,rr*0.7,seed+3,0.9))
    if nails:
        for cx in (P+B*0.5, W-P-B*0.5):
            for cy in np.linspace(P+B*1.5,H-P-B*1.5,max(2,int(h/120))):
                rr=max(2,B*0.18); m=ellipse_mask(W,H,(cx-rr,cy-rr,cx+rr,cy+rr)); c.layer(m,np.broadcast_to(hx("#1E1712"),(H,W,3))*bevel_shade(m,rr,1.2)[...,None])
    im=c.image(ss)
    sl=pad+max(border,r)+4
    return im,sl
def nine_slice(img,sc,tw,th,scale=1.0):
    """simulate Roblox ScaleType.Slice: sc=(l,t,r,b) in image px; scale = SliceScale"""
    W,H=img.size; l,t,r,b=sc; L,T,R,B=[int(round(v*scale)) for v in (l,t,W-r,H-b)]
    L=min(L,tw//2);R=min(R,tw//2);T=min(T,th//2);B=min(B,th//2)
    out=Image.new("RGBA",(tw,th),(0,0,0,0))
    xs=[(0,l,0,L),(l,r,L,tw-R),(r,W,tw-R,tw)]; ys=[(0,t,0,T),(t,b,T,th-B),(b,H,th-B,th)]
    for sx0,sx1,dx0,dx1 in xs:
        for sy0,sy1,dy0,dy1 in ys:
            if dx1<=dx0 or dy1<=dy0 or sx1<=sx0 or sy1<=sy0: continue
            out.alpha_composite(img.crop((sx0,sy0,sx1,sy1)).resize((dx1-dx0,dy1-dy0),Image.LANCZOS),(dx0,dy0))
    return out
def pressed(im):
    W,H=im.size; d=ImageEnhance.Brightness(im).enhance(0.82)
    s=d.resize((int(W*0.97),int(H*0.97)),Image.LANCZOS); o=Image.new("RGBA",(W,H),(0,0,0,0)); o.alpha_composite(s,((W-s.width)//2,(H-s.height)//2+3)); return o
def disabled(im):
    r,g,b,a=im.split(); gray=Image.merge("RGB",(r,g,b)).convert("L"); gray=ImageEnhance.Brightness(gray).enhance(0.75)
    o=Image.merge("RGBA",(gray,gray,gray,a.point(lambda v:int(v*0.85)))); return o
def selected(im,col=(255,214,90),grow=10):
    W,H=im.size; a=im.split()[3]
    g=a.filter(ImageFilter.MaxFilter(2*(grow//2)+1)).filter(ImageFilter.GaussianBlur(grow*0.8))
    glow=Image.new("RGBA",(W,H),col+(0,)); glow.putalpha(g.point(lambda v:min(255,int(v*1.6))))
    o=Image.new("RGBA",(W,H),(0,0,0,0)); o.alpha_composite(glow); o.alpha_composite(ImageEnhance.Brightness(im).enhance(1.08)); return o
FALLBACK="/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
def _runs(s,f):
    out=[];cur="";fb=False
    for ch in s:
        need=ch in "★✓♪"
        if need!=fb and cur: out.append((cur,fb)); cur=""
        fb=need; cur+=ch
    if cur: out.append((cur,fb))
    return [(t,ImageFont.truetype(FALLBACK,int(f.size*0.9)) if b else f) for t,b in out]
def rich_len(d,s,f): return sum(d.textlength(t,font=ff) for t,ff in _runs(s,f))
def text(d,xy,s,f,fill,anchor="mm",stroke=0,sfill=(30,18,10),maxw=None,shadow=True,kind=None):
    runs=_runs(s,f); tw=sum(d.textlength(t,font=ff) for t,ff in runs)
    x=xy[0]-tw/2 if anchor=="mm" else xy[0]; y=xy[1]
    for t,ff in runs:
        if shadow: d.text((x+2,y+3),t,font=ff,fill=(0,0,0,140),anchor="lm",stroke_width=stroke,stroke_fill=(0,0,0,140))
        d.text((x,y),t,font=ff,fill=fill,anchor="lm",stroke_width=stroke,stroke_fill=sfill); x+=d.textlength(t,font=ff)
def wrap(d,s,f,maxw):
    words=s.split(); lines=[]; cur=""
    for wd in words:
        t=(cur+" "+wd).strip()
        if rich_len(d,t,f)<=maxw: cur=t
        else: lines.append(cur); cur=wd
    if cur: lines.append(cur)
    return lines
def gold_text(s,f,stroke=4,pad=20):
    """gold gradient lettering with dark outline + drop shadow, returns RGBA"""
    tmp=ImageDraw.Draw(Image.new("L",(10,10))); bb=tmp.textbbox((0,0),s,font=f,stroke_width=stroke)
    W,H=bb[2]-bb[0]+2*pad,bb[3]-bb[1]+2*pad; o=(pad-bb[0],pad-bb[1])
    m=Image.new("L",(W,H),0); ImageDraw.Draw(m).text(o,s,font=f,fill=255)
    ms=Image.new("L",(W,H),0); ImageDraw.Draw(ms).text(o,s,font=f,fill=255,stroke_width=stroke,stroke_fill=255)
    c=Canvas(W,H); M=np.asarray(m,float)/255; MS=np.asarray(ms,float)/255
    c.shadow(MS,blur=3,off=(0,4),alpha=0.6)
    c.layer(MS,np.broadcast_to(hx("#2A1608"),(H,W,3)))
    g=material("oro",W,H)*bevel_shade(M,3,0.9)[...,None]; c.layer(M,g)
    return c.image()
