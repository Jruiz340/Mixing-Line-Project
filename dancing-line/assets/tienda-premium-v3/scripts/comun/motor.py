# Motor de composición v3 (compartido por Tienda Premium v3 y UI juego v3). Px de diseño 1920x1080.
import sys,os,json,random,math
sys.path.insert(0,"/workspace/ofertas-ui-v2/scripts")
from base2 import *
import ui as U
ROOT=os.environ.get("V3_ROOT","/workspace/tienda-premium-v3")
RAW="/workspace/ui-v3-arte/render_raw"
def idx(): return json.load(open(f"{ROOT}/ui_png/ui_png_index.json"))
IDX=idx()
_c={}
REC=None   # lista de elementos grabados (se exporta a Luau). None = no grabar
OFF=[0,0]  # desplazamiento de grabación (marco centrado en pantallas anchas)
def rec(d):
    if REC is not None:
        if "r" in d: d["r"]=[round(d["r"][0]-OFF[0],1),round(d["r"][1]-OFF[1],1),round(d["r"][2],1),round(d["r"][3],1)]
        def keep(k,v):
            if k in ("r","t"): return True
            if v is None or v is False or v=="": return False
            if k in ("rot","grosor") and v==0: return False
            if k=="a" and v==1.0: return False
            return True
        REC.append({k:v for k,v in d.items() if keep(k,v)})
def empezar(): 
    global REC; REC=[]
def terminar():
    global REC; r=REC; REC=None; return r
def load(p):
    if p not in _c: _c[p]=Image.open(p).convert("RGBA")
    return _c[p]
def fade(im,a):
    if a>=0.999: return im
    im=im.copy(); im.putalpha(im.split()[3].point(lambda v:int(v*a))); return im
def boostA(im,b):
    im=im.copy(); im.putalpha(im.split()[3].point(lambda v:min(255,int(v*b)))); return im
def piece(cv,name,r,alpha=1.0,rot=0,boost=1.0,id=None,anim=None):
    rec(dict(t='img',p=name,r=list(r),a=round(alpha,2),rot=rot,id=id,anim=anim))
    e=IDX[name]; im=load(f"{ROOT}/{e['archivo']}"); x,y,w,h=[int(v) for v in r]; p=e.get("pad_px",0) or 0; st=e["scale_type"]
    if st=="Slice": out=nine_slice(im,e["slice_center"],w+2*p,h+2*p,1.0); x-=p; y-=p
    elif st=="Stretch": out=im.resize((max(1,w),max(1,h)),Image.LANCZOS)
    elif st=="Tile":
        out=Image.new("RGBA",(w,h))
        for yy in range(0,h,im.height):
            for xx in range(0,w,im.width): out.alpha_composite(im,(xx,yy))
    else:
        k=min(w/im.width,h/im.height); out=im.resize((max(1,int(im.width*k)),max(1,int(im.height*k))),Image.LANCZOS); x+=(w-out.width)//2; y+=(h-out.height)//2
    if boost!=1.0: out=boostA(out,boost)
    if rot:
        c=(x+out.width/2,y+out.height/2); out=out.rotate(rot,expand=True,resample=Image.BICUBIC); x=int(c[0]-out.width/2); y=int(c[1]-out.height/2)
    cv.alpha_composite(fade(out,alpha),(int(x),int(y)))
def arte(cv,name,r,alpha=1.0,rot=0,scale=1.0,flip=False,dark=1.0,anchor="bottom",id=None,anim=None):
    im=load(f"{ROOT}/arte/arte_{name}.png"); x,y,w,h=r; k=min(w/im.width,h/im.height)*scale
    out=im.resize((max(1,int(im.width*k)),max(1,int(im.height*k))),Image.LANCZOS)
    if flip: out=out.transpose(Image.FLIP_LEFT_RIGHT)
    if dark!=1.0:
        a=out.split()[3]; out=Image.eval(out.convert("RGB"),lambda v:int(v*dark)).convert("RGBA"); out.putalpha(a)
    cxp=x+w/2; cyp=(y+h-out.height/2) if anchor=="bottom" else (y+h/2)
    rec(dict(t='arte',p='arte_'+name,r=[cxp-out.width/2,cyp-out.height/2,out.width,out.height],a=round(alpha,2),rot=rot,flip=flip,oscuro=round(dark,2) if dark!=1.0 else None,id=id,anim=anim))
    if rot: out=out.rotate(rot,expand=True,resample=Image.BICUBIC)
    cv.alpha_composite(fade(out,alpha),(int(cxp-out.width/2),int(cyp-out.height/2)))
def icon(cv,name,r,tint="texto_1",alpha=1.0,id=None):
    rec(dict(t="icono",p="ic_"+name,r=list(r),col=hexof(tint),a=round(alpha,2),id=id))
    x,y,w,h=[int(v) for v in r]; im=load(f"{ROOT}/iconos/ic_{name}.png").resize((w,h),Image.LANCZOS)
    c_=Image.new("RGBA",im.size,C(tint)); c_.putalpha(im.split()[3].point(lambda v:int(v*alpha))); cv.alpha_composite(c_,(x,y))
def hexof(n):
    c=C(n); return '#%02X%02X%02X'%c[:3]
def C(n,a=255): return U.colr(n,a) if not n.startswith("#") else (*[int(v) for v in hx(n)],a)
def T(cv,xy,s,f,fill="texto_1",anchor="mm",stroke=0,sfill="#2A1608",shadow=0,strike=False,maxw=None,id=None,anim=None,_dorado=False):
    s=s.replace("→",":"); d=ImageDraw.Draw(cv); fsz=f.size
    if maxw:
        while d.textlength(s,font=f)>maxw and fsz>10: fsz-=1; f=f.font_variant(size=fsz)
    bb=d.textbbox(xy,s,font=f,anchor=anchor); al={"l":"izq","m":"centro","r":"der"}[anchor[0]]
    fam="titulo" if "Lilita" in (f.getname()[0] or "") or "Alfa" in (f.getname()[0] or "") else "texto"
    rec(dict(t="txt",s=s,r=[bb[0]-4,bb[1]-4,bb[2]-bb[0]+8,bb[3]-bb[1]+8],tam=fsz,fuente=fam,col=hexof(fill),alin=al,borde=hexof(sfill) if stroke else None,grosor=stroke,tachado=strike,dorado=_dorado,id=id,anim=anim))
    if _dorado: return
    if shadow: d.text((xy[0],xy[1]+shadow),s,font=f,fill=(10,6,3,150),anchor=anchor,stroke_width=stroke,stroke_fill=(10,6,3,150))
    d.text(xy,s,font=f,fill=C(fill),anchor=anchor,stroke_width=stroke,stroke_fill=C(sfill))
    if strike:
        bb=d.textbbox(xy,s,font=f,anchor=anchor); ym=(bb[1]+bb[3])/2; d.line([(bb[0]-2,ym),(bb[2]+2,ym)],fill=C(fill),width=3)
    return d.textlength(s,font=f)
def NOTA(cv,x,y,s,col="texto_1"): icon(cv,"nota",(x,y,s,s),col)
def robux(cv,cxy,amount,size=52,col="oscuro",id=None):
    global REC
    rec(dict(t="precio",r=[cxy[0]-size*1.6,cxy[1]-size*0.6,size*3.2,size*1.2],n=amount,tam=size,col=hexof(col),id=id)); _R=REC; REC=None
    f=LIL(size); d=ImageDraw.Draw(cv); t=str(amount); tw=d.textlength(t,font=f); s=int(size*0.82); tot=s+10+tw; x0=cxy[0]-tot/2
    piece(cv,"slot_robux",(int(x0),int(cxy[1]-s/2),s,s)); d.text((x0+s/2,cxy[1]),"R$",font=FR(int(s*0.34),"Bold"),fill=(200,170,110),anchor="mm")
    T(cv,(x0+s+10,cxy[1]+2),t,f,col,"lm"); REC=_R
def gold(cv,cxy,s,size,stroke=5,id=None,anim=None):
    T(Image.new("RGBA",(4,4)) if False else cv,cxy,s,LIL(size),"oro_claro","mm",stroke=stroke,sfill="#2A1608",id=id,anim=anim,_dorado=True)
    im=gold_text(s,LIL(size),stroke); cv.alpha_composite(im,(int(cxy[0]-im.width/2),int(cxy[1]-im.height/2)))
def group(cv,r,rot,fn,m=80,id=None,anim=None):
    global REC,OFF
    x,y,w,h=r; lay=Image.new("RGBA",(w+2*m,h+2*m))
    padre=REC; o0=OFF[:]
    if padre is not None: REC=[]; OFF[0],OFF[1]=m,m
    fn(lay,m,m)
    if padre is not None:
        hijos=REC; REC=padre; OFF[0],OFF[1]=o0; rec(dict(t="grupo",r=[x,y,w,h],rot=rot,id=id,anim=anim,hijos=hijos))
    if rot: lay=lay.rotate(rot,resample=Image.BICUBIC)
    cv.alpha_composite(lay,(x-m,y-m))
def hilo(cv,p0,p1,w=3,col="#7A5A36"):
    rec(dict(t="linea",r=[min(p0[0],p1[0]),min(p0[1],p1[1]),abs(p1[0]-p0[0]),abs(p1[1]-p0[1])],grosor=w,col=col,inv=(p1[0]-p0[0])*(p1[1]-p0[1])<0))
    d=ImageDraw.Draw(cv); d.line([p0,p1],fill=C(col),width=w)
def mundo(W=1920,blur=0,hud=True,filtro=None):
    import pantallas as P
    els=[e for e in P.hud(False,False) if (filtro is None or filtro(e))] if hud else []
    cv=U.render(els,W,1080,world=True)
    if blur: cv=U.render([],W,1080,world=True).filter(ImageFilter.GaussianBlur(blur))
    return cv
def fondo(W=1920,blur=12,pared_a=0.0):
    cv=mundo(W,blur=blur,hud=False)
    if pared_a>0: piece(cv,"pared",(0,0,W,1080),pared_a)
    piece(cv,"velo",(0,0,W,1080)); return cv
def motas(cv,box,n=14,seed=4):
    rng=random.Random(seed); x0,y0,x1,y1=box
    for i in range(n):
        s=rng.choice((10,14,18,24)); piece(cv,"mota",(int(rng.uniform(x0,x1)),int(rng.uniform(y0,y1)),s,s),0.5+0.5*rng.random())
def escenario(cv,cx_,y_top,w,alpha=0.9,rays=True,rot=8):
    """foco + rayos centrados en cx_ (px diseño)."""
    piece(cv,"foco",(int(cx_-w/2),y_top,w,int(w*1.25)),alpha,boost=1.0)
    if rays:
        rw=int(w*1.25); rec(dict(t="img",p="rayos_heroe",r=[cx_-rw/2,y_top+w*0.2,rw,rw],a=round(alpha,2),rot=rot,anim="girar"))
        r=load(f"{ROOT}/ui_png/rayos_heroe.png").resize((int(w*1.25),int(w*1.25)),Image.LANCZOS).rotate(rot,resample=Image.BICUBIC)
        cv.alpha_composite(fade(r,alpha),(int(cx_-r.width/2),int(y_top+w*0.2)))
def destellos(cv,pts):
    for (x,y,s) in pts: piece(cv,"destello",(int(x),int(y),s,s),0.95)
def sello(cv,cxy,grande,peq="",d=180,rot=12,anim="golpe"):
    x,y=cxy; w=h=d
    def dr(l,mx,my):
        arte(l,"sello_cera",(mx,my,w,h),anchor="center")
        T(l,(mx+w/2,my+h/2-(14 if peq else 0)*d/190),grande,LIL(int((54 if len(grande)<5 else 44)*d/190)),"texto_1","mm",stroke=3,sfill="#5A0E14",shadow=2)
        if peq: T(l,(mx+w/2,my+h/2+30*d/190),peq,LIL(int(24*d/190)),"#F6D58A","mm",stroke=2,sfill="#5A0E14")
    group(cv,(int(x-w/2),int(y-h/2),w,h),rot,dr,anim=anim)
def tinta(cv,cxy,texto,col="verde",d=120,rot=-12):
    x,y=cxy; piece(cv,"sello_tinta_verde" if col=="verde" else "sello_tinta_rojo",(int(x-d/2),int(y-d/2),d,d),0.95,rot=rot)
    T(cv,(x,y),texto,LIL(int(d*0.23)),"verde" if col=="verde" else "#B8323A","mm")
def etiqueta(cv,cx_,y,linea1,linea2,tipo="precio",rot=4,w=148,h=132,urg=False,strike2=None,tuya=False,col1="#3A2414",id=None):
    def tg(l,mx,my):
        piece(l,"etiqueta_precio" if tipo=="precio" else ("etiqueta_tiempo_urgente" if urg else "etiqueta_tiempo"),(mx,my,w,h))
        T(l,(mx+w/2,my+h*0.58),linea1,LIL(int(h*0.24)),col1,"mm",maxw=w-26)
        if linea2: T(l,(mx+w/2,my+h*0.80),linea2,FR(int(h*0.13),"Bold"),"#7A5432","mm",strike=strike2 is not None,maxw=w-30)
        if tuya:
            piece(l,"sello_tinta_verde",(mx+w/2-54,my+h*0.38,108,108),0.95,rot=-12); T(l,(mx+w/2,my+h*0.38+54),"TUYO",LIL(26),"verde","mm")
    group(cv,(int(cx_-w/2),y,w,h),rot,tg,id=id,anim="balanceo")
def boton(cv,r,texto=None,tipo="primario",precio=None,size=None,icono=None,id=None,anim=None):
    x,y,w,h=r; piece(cv,"boton_primario" if tipo=="primario" else "boton_secundario",(x,y,w,h),id=id,anim=anim)
    col="oscuro" if tipo=="primario" else "oro"; sz=size or int(h*0.45)
    if precio is not None: robux(cv,(x+w/2,y+h/2-3),precio,sz,col)
    elif texto:
        if icono:
            f=LIL(sz); tw=ImageDraw.Draw(cv).textlength(texto,font=f); s=int(sz*0.9); x0=x+w/2-(tw+s+12)/2
            icon(cv,icono,(int(x0),int(y+h/2-s/2-3),s,s),col); T(cv,(x0+s+12,y+h/2-1),texto,f,col,"lm")
        else: T(cv,(x+w/2,y+h/2-2),texto,LIL(sz),col,"mm",maxw=w-30)
def cinta(cv,r,texto,pieza="cinta_verde",size=None,col="texto_1",stroke=3,id=None):
    x,y,w,h=r; piece(cv,pieza,(x,y,w,h),id=id); sf={"cinta_verde":"#14361A","cinta_roja":"#4A0A10","cinta_morada":"#2A0F44","cinta_oro":"#6A4A12"}.get(pieza,"#2A1608")
    T(cv,(x+w/2,y+h/2+1),texto,LIL(size or int(h*0.55)),"oscuro" if pieza=="cinta_oro" else col,"mm",stroke=0 if pieza=="cinta_oro" else stroke,sfill=sf,shadow=0 if pieza=="cinta_oro" else 2,maxw=w-60)
def cartel_titulo(cv,cx_,texto,w=560,y=0,size=72):
    h=int(w*0.572); arte(cv,"cartel",(int(cx_-w/2),y,w,h)); gold(cv,(cx_,y+h*0.665),texto,size,5)
def cerrar(cv,r=(1772,72,104,104)):
    x,y,w,h=r; piece(cv,"boton_disco",(x,y,w,h),id="Cerrar"); icon(cv,"cerrar",(x+w*0.29,y+h*0.29,w*0.42,h*0.42),"texto_1")
def saldo(cv,r=(1440,88,300,72),valor="13 267"):
    x,y,w,h=r; piece(cv,"hud_pildora",(x,y,w,h)); NOTA(cv,x+22,y+20,32,"oro"); T(cv,(x+66,y+h/2+1),valor,LIL(36),"texto_1","lm",id="Saldo"); piece(cv,"chip_oro_lleno",(x+w-60,y+12,48,48),id="MasNotas"); icon(cv,"mas",(x+w-50,y+22,28,28),"oscuro")
def viga(cv,W=1920): piece(cv,"viga",(0,0,W,56))
def guardar(cv,ruta): cv.convert("RGB").save(ruta,optimize=True); print(os.path.basename(ruta))
# ------------------------------------------------- arte: recorta renders crudos a ROOT/arte
def post_arte(nombres,maxs=None,root=None):
    root=root or ROOT; os.makedirs(f"{root}/arte",exist_ok=True); maxs=maxs or {}
    for n in nombres:
        im=Image.open(f"{RAW}/{n}.png").convert("RGBA"); bb=im.split()[3].point(lambda v:255 if v>6 else 0).getbbox(); im=im.crop(bb)
        m=maxs.get(n,560); k=min(1,m/max(im.size)); im=im.resize((int(im.width*k),int(im.height*k)),Image.LANCZOS)
        out=Image.new("RGBA",(im.width+16,im.height+16)); out.alpha_composite(im,(8,8)); out.save(f"{root}/arte/arte_{n}.png",optimize=True)
