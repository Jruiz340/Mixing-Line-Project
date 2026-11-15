# Compositor de OFERTAS v2: botón HUD + pantalla propia. Los mismos números se exportan a OfertasConfig.Layout.
from base2 import *
import random, math
import ui as U, pantallas as P
IDX=json.load(open(f"{OR}/ui_png/ui_png_index.json"))
# ------------------------------------------------------------- LAYOUT (px de diseño)
BOTON=dict(  # anclado a la DERECHA (x sobre 1920)
 HIT=(1676,150,240,262), HALO=(1616,100,360,360), RAYOS=(1586,70,420,420), DISCO=(1704,178,184,184),
 COFRE=(1720,170,152,150), CINTA=(1662,318,268,56), TIEMPO=(1740,376,112,36), CONTADOR=(1848,160,60,60),
 AVISO=(1430,214,232,60),
)
PANT=dict(   # marco de diseño 1920x1080 centrado y escalado (k = min(W/1920, H/1080))
 VIGA=(0,0,1920,56), CARTEL=(690,0,540,309), TITULO=(690,150,540,110), CERRAR=(1772,72,104,104), SALDO=(1440,88,300,72),
 FOCO=(290,40,700,880), RAYOS=(190,90,900,900), PEDESTAL=(330,630,620,304), CHARCO=(420,640,440,110), ARTE=(410,236,460,460),
 SELLO=(800,250,190,190), CINTA=(330,762,620,82), DETALLE=(330,846,620,32), ETIQUETA=(214,856,220,156), COMPRAR=(490,892,300,104), ANCLA=(806,918,150,52),
 ARCO=(1110,190,300,520), ARCO_ARTE=(1160,222,200,240), ARCO_SELLO=(1306,200,104,104), ARCO_TITULO=(1110,480,300,48), ARCO_DETALLE=(1110,528,300,30), ARCO_BOTON=(1150,598,220,72),
 TICKET=(1450,190,408,218), TICKET_ROT=-5,
 VITRINA=(1450,420,412,312),
 ESTANTE=(1110,836,730,130), LETRERO=(1124,784,196,58),
 REPISA=[(1350,709,140,160,1420),(1505,756,170,115,1590),(1705,704,110,165,1760)], REPISA_TAG_Y=906,
)
_c={}
def load(p):
    if p not in _c: _c[p]=Image.open(p).convert("RGBA")
    return _c[p]
def fade(im,a):
    if a>=0.999: return im
    im=im.copy(); im.putalpha(im.split()[3].point(lambda v:int(v*a))); return im
def piece(cv,name,r,alpha=1.0,rot=0,tile=None,boost=1.0):
    e=IDX[name]; im=load(f"{OR}/{e['archivo']}"); x,y,w,h=[int(v) for v in r]; p=e.get("pad_px",0) or 0
    st=e["scale_type"]
    if st=="Slice": out=nine_slice(im,e["slice_center"],w+2*p,h+2*p,1.0); x-=p; y-=p
    elif st in ("Stretch",): out=im.resize((max(1,w),max(1,h)),Image.LANCZOS)
    elif st=="Tile":
        out=Image.new("RGBA",(w,h))
        for xx in range(0,w,im.width): out.alpha_composite(im,(xx,0))
        out=out.crop((0,0,w,h))
    else:
        k=min(w/im.width,h/im.height); out=im.resize((max(1,int(im.width*k)),max(1,int(im.height*k))),Image.LANCZOS)
        x+= (w-out.width)//2; y+=(h-out.height)//2
    if rot: 
        c=(x+out.width/2,y+out.height/2); out=out.rotate(rot,expand=True,resample=Image.BICUBIC); x=int(c[0]-out.width/2); y=int(c[1]-out.height/2)
    if boost!=1.0: out=out.copy(); out.putalpha(out.split()[3].point(lambda v:min(255,int(v*boost))))
    cv.alpha_composite(fade(out,alpha),(int(x),int(y)))
def arte(cv,name,r,alpha=1.0,rot=0,scale=1.0,flip=False):
    im=load(f"{OR}/arte/arte_{name}.png"); x,y,w,h=r; k=min(w/im.width,h/im.height)*scale; out=im.resize((max(1,int(im.width*k)),max(1,int(im.height*k))),Image.LANCZOS)
    if flip: out=out.transpose(Image.FLIP_LEFT_RIGHT)
    cx_,cy_=x+w/2,y+h-out.height/2*(1 if scale<=1 else 1)  # apoyado abajo
    cy_=y+h/2+(h-out.height)/2 if scale<=1 else y+h/2
    if rot: out=out.rotate(rot,expand=True,resample=Image.BICUBIC)
    cv.alpha_composite(fade(out,alpha),(int(cx_-out.width/2),int(cy_-out.height/2)))
def icon(cv,name,r,tint="texto_1",alpha=1.0):
    x,y,w,h=[int(v) for v in r]; im=load(f"{OR}/iconos/ic_{name}.png").resize((w,h),Image.LANCZOS)
    c_=Image.new("RGBA",im.size,U.colr(tint)); c_.putalpha(im.split()[3].point(lambda v:int(v*alpha))); cv.alpha_composite(c_,(x,y))
def C(n,a=255): return U.colr(n,a) if not n.startswith("#") else (*[int(v) for v in hx(n)],a)
def T(cv,xy,s,f,fill="texto_1",anchor="mm",stroke=0,sfill="#2A1608",shadow=0,strike=False,maxw=None):
    s=s.replace("→",":").replace("»",":"); d=ImageDraw.Draw(cv); fsz=f.size
    if maxw:
        while d.textlength(s,font=f)>maxw and fsz>10:
            fsz-=1; f=f.font_variant(size=fsz)
    if shadow: d.text((xy[0],xy[1]+shadow),s,font=f,fill=(10,6,3,150),anchor=anchor,stroke_width=stroke,stroke_fill=(10,6,3,150))
    d.text(xy,s,font=f,fill=C(fill),anchor=anchor,stroke_width=stroke,stroke_fill=C(sfill))
    if strike:
        bb=d.textbbox(xy,s,font=f,anchor=anchor); ym=(bb[1]+bb[3])/2; d.line([(bb[0]-2,ym),(bb[2]+2,ym)],fill=C(fill),width=3)
    return d.textlength(s,font=f)
def NOTA(cv,x,y,s,col="texto_1"): icon(cv,"nota",(x,y,s,s),col)
def precio_robux(cv,cxy,amount,size=52,col="oscuro"):
    f=LIL(size); d=ImageDraw.Draw(cv); t=str(amount); tw=d.textlength(t,font=f); s=int(size*0.82); tot=s+10+tw; x0=cxy[0]-tot/2
    piece(cv,"slot_robux",(int(x0),int(cxy[1]-s/2),s,s)); d.text((x0+s/2,cxy[1]),"R$",font=FR(int(s*0.34),"Bold"),fill=(200,170,110),anchor="mm")
    T(cv,(x0+s+10,cxy[1]+2),t,f,col,"lm")
def gold(cv,cxy,s,size,stroke=5):
    im=gold_text(s,LIL(size),stroke); cv.alpha_composite(im,(int(cxy[0]-im.width/2),int(cxy[1]-im.height/2)))
def group(cv,r,rot,fn,m=60):
    x,y,w,h=r; lay=Image.new("RGBA",(w+2*m,h+2*m)); fn(lay,m,m)
    if rot: lay=lay.rotate(rot,resample=Image.BICUBIC)
    cv.alpha_composite(lay,(x-m,y-m))
def mundo(W=1920,blur=0,saldo=None,hud=True):
    els=[e for e in P.hud(False,False) if not e["n"].startswith("Ofertas")] if hud else []
    if saldo:
        for e in els:
            if e["n"]=="NotasValor": e["text"]=saldo; e["color"]="oro"
    cv=U.render(els,W,1080,world=True)
    if blur: cv=U.render([],W,1080,world=True).filter(ImageFilter.GaussianBlur(blur))
    return cv
# ------------------------------------------------------------- BOTÓN
def boton(cv,W=1920,estado="reposo",timer="35:10",cuenta=3,urgente=False,beat=0.0,aviso=False):
    ox=W-1920; B={k:(v[0]+ox,)+v[1:] for k,v in BOTON.items()}
    if estado=="atencion":
        piece(cv,"boton_rayos",B["RAYOS"],1.0,boost=1.6); piece(cv,"boton_halo",B["HALO"],1.0,boost=1.4)
    else: piece(cv,"boton_halo",B["HALO"],1.0,boost=1.0 if not urgente else 1.3)
    pres=estado=="presionado"
    dx,dy,dw,dh=B["DISCO"]
    if pres: dx,dy,dw,dh=dx+6,dy+8,dw-12,dh-12
    piece(cv,"boton_disco_presionado" if pres else "boton_disco",(dx,dy,dw,dh))
    cx_,cy_,cw,ch=B["COFRE"]; sc=1+0.06*beat
    if pres: sc=0.92
    nm={"reposo":"cofre_cerrado","atencion":"cofre_entreabierto","presionado":"cofre_cerrado"}[estado]
    w2,h2=int(cw*sc),int(ch*sc); arte(cv,nm,(cx_+(cw-w2)//2,cy_+(ch-h2)+ (6 if pres else 0) -int(6*beat),w2,h2))
    if estado=="atencion":
        for (x,y,s) in ((-28,30,30),(160,6,26),(170,110,18),(10,-16,20)): piece(cv,"destello",(cx_+x,cy_+y,s,s))
    x,y,w,h=B["CINTA"]; piece(cv,"cinta_oro" if urgente else "cinta_verde",(x,y,w,h))
    T(cv,(x+w/2,y+h/2+1),"OFERTAS",LIL(34),"oscuro" if urgente else "texto_1","mm",stroke=0 if urgente else 3,sfill="#14361A",shadow=2 if not urgente else 0)
    x,y,w,h=B["TIEMPO"]; piece(cv,"chip_tiempo_urgente" if urgente else "chip_tiempo",(x,y,w,h)); icon(cv,"reloj",(x+12,y+8,20,20),"oro" if urgente else "texto_2")
    T(cv,(x+38,y+h/2+1),timer,FR(21,"SemiBold"),"oro" if urgente else "texto_1","lm")
    if cuenta:
        x,y,w,h=B["CONTADOR"]; arte(cv,"sello_cera",(x,y,w,h)); T(cv,(x+w/2,y+h/2+1),str(cuenta),LIL(30),"texto_1","mm",stroke=2,sfill="#5A0E14")
    if aviso:
        x,y,w,h=B["AVISO"]; piece(cv,"hud_pildora",(x,y,w,h)); T(cv,(x+w/2-6,y+h/2+1),"¡Oferta nueva!",FR(24,"SemiBold"),"texto_1","mm")
        d=ImageDraw.Draw(cv); d.polygon([(x+w+2,y+h/2-10),(x+w+16,y+h/2),(x+w+2,y+h/2+10)],fill=C("hud",230))
# ------------------------------------------------------------- PANTALLA
OFERTA_NOTAS=dict(arte="bolsa_notas",sello=("+30 %","NOTAS"),cinta="650 NOTAS",cinta_pieza="cinta_verde",detalle="500 + 150 de regalo  ·  mejor precio por nota",
                  tag=("CAMBIAN EN","35:10"),precio=59,ancla="R$ 79",ancla_lbl="antes")
OFERTA_INICIAL=dict(arte="cofre_abierto",sello=("x3","VALOR"),cinta="PACK DEL BOSQUE",cinta_pieza="cinta_roja",detalle=None,contenido=[("moneda_nota","1 200 notas"),("farolillo","Farolillo"),("pocion_x2","x2 · 30 min")],
                  tag=("SOLO 1 VEZ","2 d 4 h"),precio=79,ancla="R$ 237",ancla_lbl="por separado")
def frame_bg(W,blur=10):
    cv=mundo(W,blur=blur,hud=False); piece(cv,"velo",(0,0,W,1080)); return cv
def pantalla(W=1920,heroe=OFERTA_NOTAS,fase=1.0,filas_tuyas=(),regalo_reclamado=False,stamp_slam=1.0,item_pop=1.0,cards=1.0,titulo_y=0,cv=None,rays_rot=8,comprado=False,urgente=False):
    cv=cv or frame_bg(W); ox=(W-1920)//2; Q=lambda r:(r[0]+ox,)+tuple(r[1:])
    p=PANT
    piece(cv,"viga",(0,0,W,56))
    # ---- héroe (foco)
    piece(cv,"foco",Q(p["FOCO"]),0.9*fase)
    x,y,w,h=Q(p["RAYOS"]); r=load(f"{OR}/ui_png/rayos_heroe.png").resize((w,h),Image.LANCZOS).rotate(rays_rot,resample=Image.BICUBIC); cv.alpha_composite(fade(r,fase),(x,y))
    rng=random.Random(4)
    for i in range(16):
        mx=rng.uniform(380,900)+ox; my=rng.uniform(120,700); s=rng.choice((10,14,18,24)); piece(cv,"mota",(int(mx),int(my),s,s),0.5+0.5*rng.random())
    arte(cv,"pedestal",Q(p["PEDESTAL"])); piece(cv,"charco_luz",Q(p["CHARCO"]),0.9)
    ax,ay,aw,ah=Q(p["ARTE"]); s=item_pop; w2,h2=int(aw*s),int(ah*s); arte(cv,heroe["arte"],(ax+(aw-w2)//2,ay+(ah-h2)+int((1-s)*60),w2,h2))
    for (dx,dy,sz) in ((-30,80,40),(430,40,30),(450,300,24),(-10,330,22),(380,-20,20)): piece(cv,"destello",(ax+dx,ay+dy,sz,sz),0.95)
    if comprado:
        x,y,w,h=Q(p["SELLO"]); piece(cv,"sello_tinta_rojo",(x-20,y+20,230,230),0.95,rot=-14)
        T(cv,(x+95,y+136),"COMPRADO",LIL(36),"#B8323A","mm")
    elif stamp_slam>0:
        x,y,w,h=Q(p["SELLO"]); sc=stamp_slam
        def dr(l,mx,my):
            arte(l,"sello_cera",(mx,my,w,h)); T(l,(mx+w/2,my+h/2-14),heroe["sello"][0],LIL(54 if len(heroe["sello"][0])<5 else 46),"texto_1","mm",stroke=3,sfill="#5A0E14",shadow=2)
            T(l,(mx+w/2,my+h/2+30),heroe["sello"][1],LIL(24),"#F6D58A","mm",stroke=2,sfill="#5A0E14")
        lay=Image.new("RGBA",(w+120,h+120)); dr(lay,60,60); lay=lay.rotate(12,resample=Image.BICUBIC)
        if sc!=1: lay=lay.resize((int(lay.width*sc),int(lay.height*sc)),Image.LANCZOS)
        cv.alpha_composite(lay,(int(x+w/2-lay.width/2),int(y+h/2-lay.height/2)))
    x,y,w,h=Q(p["CINTA"]); piece(cv,heroe["cinta_pieza"],(x,y,w,h))
    T(cv,(x+w/2,y+h/2+2),heroe["cinta"],LIL(46),"texto_1","mm",stroke=4,sfill="#14361A" if heroe["cinta_pieza"]=="cinta_verde" else "#4A0A10",shadow=3,maxw=w-60)
    if heroe.get("contenido"):
        x,y,w,h=Q(p["DETALLE"]); n=len(heroe["contenido"]); cw=196
        for i,(a,lbl) in enumerate(heroe["contenido"]):
            xx=x+(w-n*cw)//2+i*cw; piece(cv,"chip_neutro",(xx+4,y-4,cw-8,42)); arte(cv,a,(xx+10,y-10,52,52)); T(cv,(xx+64,y+17),lbl,FR(21,"SemiBold"),"texto_1","lm")
    elif heroe.get("detalle"):
        x,y,w,h=Q(p["DETALLE"]); T(cv,(x+w/2,y+h/2),heroe["detalle"],FR(24,"Medium"),"#F0DDBC","mm",shadow=2)
    if not comprado:
        x,y,w,h=Q(p["ETIQUETA"]); urg=urgente
        def dt(l,mx,my):
            piece(l,"etiqueta_tiempo_urgente" if urg else "etiqueta_tiempo",(mx,my,w,h)); T(l,(mx+w/2,my+92),heroe["tag"][0],FR(17,"Bold"),"#6B4A2A" if not urg else "#4A2A0A","mm")
            T(l,(mx+w/2,my+122),heroe["tag"][1],LIL(36),"#3A2414","mm")
        group(cv,(x,y,w,h),7,dt)
        x,y,w,h=Q(p["COMPRAR"]); piece(cv,"boton_primario",(x,y,w,h)); precio_robux(cv,(x+w/2,y+h/2-4),heroe["precio"],52)
        if heroe.get("ancla"):
            x,y,w,h=Q(p["ANCLA"]); T(cv,(x+w/2,y+10),heroe["ancla_lbl"],FR(18,"Medium"),"#C4AE90","mm"); T(cv,(x+w/2,y+38),heroe["ancla"],LIL(30),"#C4AE90","mm",strike=True)
    else:
        x,y,w,h=Q(p["COMPRAR"]); piece(cv,"boton_secundario",(x,y,w,h)); T(cv,(x+w/2,y+h/2-4),"Ver tienda",LIL(38),"oro","mm")
    # ---- título y cierre
    x,y,w,h=Q(p["CARTEL"]); arte(cv,"cartel",(x,y+titulo_y,w,h)); gold(cv,(x+w/2,y+205+titulo_y),"OFERTAS",78,5)
    x,y,w,h=Q(p["CERRAR"]); piece(cv,"boton_disco",(x,y,w,h)); icon(cv,"cerrar",(x+30,y+30,44,44),"texto_1")
    x,y,w,h=Q(p["SALDO"]); piece(cv,"hud_pildora",(x,y,w,h)); NOTA(cv,x+22,y+20,32,"oro"); T(cv,(x+66,y+h/2+1),"13 267",LIL(36),"texto_1","lm"); piece(cv,"chip_oro_lleno",(x+w-60,y+12,48,48)); icon(cv,"mas",(x+w-50,y+22,28,28),"oscuro")
    # ---- tarjetas (aparecen escalonadas)
    def cardfade(i): return max(0.0,min(1.0,cards*3-i))
    a=cardfade(0)
    if a>0:
        lay=Image.new("RGBA",cv.size)
        x,y,w,h=Q(p["ARCO"]); piece(lay,"tarjeta_arco",(x,y,w,h)); piece(lay,"boton_halo",(x+10,y+30,280,280),0.7)
        arte(lay,"pocion_x2",Q(p["ARCO_ARTE"]))
        sx,sy,sw,sh=Q(p["ARCO_SELLO"]); arte(lay,"sello_cera",(sx,sy,sw,sh),rot=-10); T(lay,(sx+sw/2,sy+sh/2+1),"+50 %",LIL(30),"texto_1","mm",stroke=2,sfill="#5A0E14")
        tx,ty,tw_,th=Q(p["ARCO_TITULO"]); T(lay,(tx+tw_/2,ty+th/2),"Notas x2",LIL(42),"texto_1","mm",stroke=3,sfill="#1A120D",shadow=2)
        tx,ty,tw_,th=Q(p["ARCO_DETALLE"]); T(lay,(tx+tw_/2,ty+th/2),"45 min en vez de 30",FR(22,"Medium"),"texto_2","mm")
        bx,by,bw,bh=Q(p["ARCO_BOTON"]); piece(lay,"boton_secundario",(bx,by,bw,bh)); precio_robux(lay,(bx+bw/2,by+bh/2-3),49,36,"oro")
        cv.alpha_composite(fade(lay,a),(0,int((1-a)*50)))
    a=cardfade(1)
    if a>0:
        lay=Image.new("RGBA",cv.size); x,y,w,h=Q(p["TICKET"])
        def tk(l,mx,my):
            piece(l,"ticket",(mx,my,w,h)); arte(l,"regalo",(mx+26,my+38,140,140))
            T(l,(mx+272,my+62),"REGALO DIARIO",FR(19,"Bold"),"#7A5432","mm")
            if regalo_reclamado:
                T(l,(mx+272,my+104),"¡Reclamado!",LIL(34),"#2F6B3A","mm"); T(l,(mx+272,my+150),"Vuelve en 14 h",FR(20,"SemiBold"),"#6B4A2A","mm")
            else:
                T(l,(mx+272,my+102),"Gratis",LIL(46),"#2F6B3A","mm")
                piece(l,"boton_secundario",(mx+188,my+134,170,54)); T(l,(mx+273,my+159),"Reclamar",LIL(28),"oro","mm")
        group(lay,(x,y,w,h),-p["TICKET_ROT"]*-1 if False else 5,tk)
        cv.alpha_composite(fade(lay,a),(0,int((1-a)*50)))
    a=cardfade(2)
    if a>0:
        lay=Image.new("RGBA",cv.size); x,y,w,h=Q(p["VITRINA"]); piece(lay,"vitrina",(x,y,w,h))
        arte(lay,"farol_dorado",(x+30,y+30,150,250)); piece(lay,"boton_halo",(x-10,y+40,230,230),0.35)
        T(lay,(x+198,y+56),"EDICIÓN LIMITADA",FR(18,"Bold"),"oro","lm")
        T(lay,(x+198,y+92),"Farolillo",LIL(34),"texto_1","lm"); T(lay,(x+198,y+128),"dorado",LIL(34),"texto_1","lm")
        T(lay,(x+198,y+168),"Quedan 37 de 500",FR(20,"SemiBold"),"#F6D58A","lm")
        piece(lay,"progreso_pista",(x+198,y+186,180,12)); piece(lay,"progreso_relleno",(x+198,y+186,24,12))
        piece(lay,"boton_secundario",(x+198,y+214,180,64)); precio_robux(lay,(x+288,y+243),99,34,"oro")
        cv.alpha_composite(fade(lay,a),(0,int((1-a)*50)))
    # ---- repisa CON NOTAS
    a=max(0.0,min(1.0,cards*3-2.2)) if cards<1 else 1.0
    if a>0:
        lay=Image.new("RGBA",cv.size)
        arte(lay,"estante",Q(p["ESTANTE"]))
        x,y,w,h=Q(p["LETRERO"]); piece(lay,"letrero_peq",(x,y,w,h)); T(lay,(x+w/2,y+h/2+1),"CON NOTAS",LIL(26),"texto_1","mm",stroke=2,sfill="#2A1608")
        items=[("corchea","Corchea",250,125,"−50 %"),("nenufar","Nenúfar",500,300,"−40 %"),("farolillo","Farolillo",600,420,"−30 %")]
        for i,((ix,iy,iw,ih,cxp),(a_,nm,antes,ahora,dsc)) in enumerate(zip(p["REPISA"],items)):
            ixo=ix+ox; arte(lay,a_,(ixo,iy,iw,ih)); cxo=cxp+ox
            tuya=i in filas_tuyas; ty=p["REPISA_TAG_Y"]
            def tg(l,mx,my,tuya=tuya,antes=antes,ahora=ahora,dsc=dsc):
                piece(l,"etiqueta_precio",(mx,my,148,132)); 
                NOTA(l,mx+30,my+64,24,"#3A2414"); T(l,(mx+58,my+77),str(ahora),LIL(32),"#3A2414","lm")
                T(l,(mx+50,my+104),str(antes),FR(17,"SemiBold"),"#8A6A44","mm",strike=True); T(l,(mx+102,my+104),dsc,FR(17,"Bold"),"#B0601E","mm")
                if tuya:
                    piece(l,"sello_tinta_verde",(mx+14,my+40,120,120),0.95,rot=-12); T(l,(mx+74,my+100),"TUYA",LIL(28),"verde","mm")
            group(lay,(cxo-74,ty,148,132),(-4,3,-2)[i],tg)
        cv.alpha_composite(fade(lay,a),(0,int((1-a)*40)))
    return cv
def revelacion(W=1920,arte_n="bolsa_notas",titulo="¡ES TUYO!",detalle="+650 notas añadidas a tu saldo",t=1.0):
    cv=frame_bg(W,14); ox=(W-1920)//2
    v=Image.new("RGBA",cv.size,(8,5,3,120)); cv.alpha_composite(v)
    piece(cv,"haz",(750+ox,0,420,1080),0.9)
    r=load(f"{OR}/ui_png/rayos_heroe.png").resize((1100,1100),Image.LANCZOS).rotate(20,resample=Image.BICUBIC); r.putalpha(r.split()[3].point(lambda v:min(255,int(v*1.2)))); cv.alpha_composite(r,(410+ox,-90))
    piece(cv,"boton_halo",(610+ox,130,700,700),0.9)
    rng=random.Random(9)
    for i in range(14):
        a=rng.uniform(0,2*math.pi); d=rng.uniform(260,470); s=rng.randint(40,86)
        x=960+ox+math.cos(a)*d; y=460+math.sin(a)*d*0.75
        arte(cv,"moneda_nota",(int(x-s/2),int(y-s/2),s,s),rot=rng.uniform(-40,40))
    for i in range(18):
        a=rng.uniform(0,2*math.pi); d=rng.uniform(150,500); s=rng.choice((18,24,32,40))
        piece(cv,"destello",(int(960+ox+math.cos(a)*d-s/2),int(460+math.sin(a)*d*0.8-s/2),s,s))
    arte(cv,arte_n,(700+ox,200,520,520))
    piece(cv,"cinta_oro",(620+ox,722,680,96)); T(cv,(960+ox,772),titulo,LIL(58),"oscuro","mm")
    T(cv,(960+ox,856),detalle,FR(32,"SemiBold"),"#F6D58A","mm",shadow=2)
    T(cv,(960+ox,898),"Gracias por apoyar el juego",FR(22,"Medium"),"texto_2","mm")
    piece(cv,"boton_secundario",(840+ox,936,240,80)); T(cv,(960+ox,972),"Genial",LIL(40),"oro","mm")
    return cv
