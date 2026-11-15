# Piezas 2D del botón y la pantalla de OFERTAS v2 (procedurales, originales)
from base2 import *
OUT=f"{OR}/ui_png"; IDX={}
GLOW={"boton_halo","boton_rayos","foco","haz","rayos_heroe","charco_luz","mota","velo_no"}
def unpremul(im):
    a=np.asarray(im.convert("RGBA"),float); al=a[...,3:4]/255
    rgb=np.where(al>0.004,a[...,:3]/np.maximum(al,0.004),0); rgb=np.clip(rgb,0,255)
    return Image.fromarray(np.dstack([rgb,a[...,3]]).astype(np.uint8),"RGBA")
def save(name,im,st="Fit",slice_px=None,pad=0,uso=""):
    if name in GLOW: im=unpremul(im)
    os.makedirs(OUT,exist_ok=True); im.save(f"{OUT}/{name}.png"); W,H=im.size
    sc=None
    if st=="Slice": l,t,r,b=slice_px; sc=[l,t,W-r,H-b]
    IDX[name]=dict(archivo=f"ui_png/{name}.png",scale_type=st,slice_center=sc,pad_px=pad,w=W,h=H,uso=uso)
def mask_poly(W,H,pts,ss=1):
    m=Image.new("L",(W,H),0); ImageDraw.Draw(m).polygon(pts,fill=255); return np.asarray(m,float)/255
def col(h,W,H): return np.broadcast_to(cx(h),(H,W,3))
def vgrad(top,bot,W,H):
    y=np.linspace(0,1,H)[:,None,None]; return np.broadcast_to(cx(top)*(1-y)+cx(bot)*y,(H,W,3)).copy()
def radial(sz,c,a,sigma=0.3,core=None,w=None,h=None):
    W=w or sz; H=h or sz; y,x=np.mgrid[:H,:W]; x=x/W-0.5; y=y/H-0.5; d=np.sqrt(x*x+y*y)
    g=np.exp(-(d/sigma)**2)*np.clip((0.5-d)/0.12,0,1); cv=Canvas(W,H); cv.layer(g,col(c,W,H),a)
    if core: cv.layer(np.exp(-(d/(sigma*0.35))**2),col(core,W,H),a*0.7)
    return cv.image()
def rays(sz,n,c,a,width=0.14,fade=0.5):
    y,x=np.mgrid[:sz,:sz]/sz-0.5; d=np.sqrt(x*x+y*y); an=np.arctan2(y,x)
    s=(np.cos(an*n)+1)/2; s=np.clip((s-(1-width*4))/(width*4),0,1)
    g=s*np.clip(1-d/fade,0,1)**1.3*np.clip(d/0.05,0,1); g=ndimage.gaussian_filter(g,sz/300); g/=max(g.max(),1e-6)
    cv=Canvas(sz,sz); cv.layer(g,col(c,sz,sz),a); return cv.image()
def star(sz,c="oro_claro"):
    S=sz*2; cv=Canvas(S,S); c0=S/2
    pts=[(c0+(S*0.46 if i%2==0 else S*0.09)*math.cos(i*math.pi/4-math.pi/2),c0+(S*0.46 if i%2==0 else S*0.09)*math.sin(i*math.pi/4-math.pi/2)) for i in range(8)]
    m=mask_poly(S,S,pts); cv.layer(np.clip(ndimage.gaussian_filter(m,6)*1.5,0,1),col(c,S,S),0.6); cv.layer(m,col(c,S,S))
    cv.layer(ellipse_mask(S,S,(c0-S*.08,c0-S*.08,c0+S*.08,c0+S*.08)),col("#FFFFFF",S,S)); return cv.image(2)
def disco(sz=220,dark=1.0):
    ss=2; S=sz*ss; P=14*ss; cv=Canvas(S,S); full=ellipse_mask(S,S,(P,P,S-P,S-P))
    cv.shadow(full,8*ss,(0,8*ss),0.55)
    rim=full; cv.layer(rim,shaded("oro",rim,7*ss,0,0.9))
    inner=ellipse_mask(S,S,(P+10*ss,P+10*ss,S-P-10*ss,S-P-10*ss))
    t=material("madera_oscura",S,S); y,x=np.mgrid[:S,:S]/S-0.5; rad_=np.sqrt(x*x+(y+0.15)**2)
    g=t*(1.15-0.9*rad_)[...,None]*dark*np.array([0.95,0.85,0.8])
    cv.layer(inner,g*inner_shadow(inner,8*ss,0.6)[...,None])
    ring=np.clip(ellipse_mask(S,S,(P+18*ss,P+18*ss,S-P-18*ss,S-P-18*ss))-ellipse_mask(S,S,(P+21*ss,P+21*ss,S-P-21*ss,S-P-21*ss)),0,1)
    cv.layer(ring,col("oro",S,S),0.45)
    return cv.image(ss)
def ribbon(w,h,fill_top,fill_bot,edge="oro",tail=34,tailcol=None,ss=2):
    """banda con colas en V plegadas detrás"""
    W,H=(w+2*tail)*ss,(h+16)*ss; cv=Canvas(W,H); t=tail*ss; y0=4*ss; hh=h*ss
    tc=tailcol or fill_bot
    for side in (0,1):
        if side==0: pts=[(0,y0+10*ss),(t+12*ss,y0+10*ss),(t+12*ss,y0+hh+8*ss),(0,y0+hh+8*ss),(t*0.45,y0+hh/2+9*ss)]
        else: pts=[(W,y0+10*ss),(W-t-12*ss,y0+10*ss),(W-t-12*ss,y0+hh+8*ss),(W,y0+hh+8*ss),(W-t*0.45,y0+hh/2+9*ss)]
        m=mask_poly(W,H,pts); cv.shadow(m,3*ss,(0,3*ss),0.4); cv.layer(m,vgrad(tc,shade(tc,0.6),W,H)*bevel_shade(m,4*ss,0.5)[...,None])
        fold=mask_poly(W,H,[(t,y0+hh),(t+12*ss,y0+hh+8*ss),(t+12*ss,y0+hh)] if side==0 else [(W-t,y0+hh),(W-t-12*ss,y0+hh+8*ss),(W-t-12*ss,y0+hh)])
        cv.layer(fold,col("#140C07",W,H),0.8)
    body=rrect_mask(W,H,(t,y0,W-t,y0+hh),6*ss); cv.shadow(body,4*ss,(0,4*ss),0.45)
    cv.layer(body,vgrad(fill_top,fill_bot,W,H)*bevel_shade(body,5*ss,0.45)[...,None])
    for yy in (y0+5*ss,y0+hh-8*ss):
        ln=np.zeros((H,W)); ln[yy:yy+3*ss,t+6*ss:W-t-6*ss]=1; cv.layer(ln,col(edge,W,H),0.85)
    hl=body*np.clip(1-np.linspace(0,3,H)[:,None],0,1); cv.layer(hl,col("#FFFFFF",W,H),0.12)
    return cv.image(ss),tail+18
def tag(w,h,paper="pergamino",edge=None,string_len=60,ss=2,hole=True,string_side="top"):
    W,H=(w+24)*ss,(h+string_len+24)*ss; cv=Canvas(W,H); x0,y0=12*ss,(string_len+8)*ss; c=18*ss
    pts=[(x0+c,y0),(x0+w*ss-c,y0),(x0+w*ss,y0+c),(x0+w*ss,y0+h*ss),(x0,y0+h*ss),(x0,y0+c)]
    m=mask_poly(W,H,pts); m=ndimage.gaussian_filter(m,0.8)
    if hole:
        hx_,hy=W/2,y0+14*ss; hm=ellipse_mask(W,H,(hx_-6*ss,hy-6*ss,hx_+6*ss,hy+6*ss)); m=np.clip(m-hm,0,1)
    st=Image.new("L",(W,H),0); d=ImageDraw.Draw(st); d.line([(W/2,0),(W/2,y0+14*ss)],fill=255,width=3*ss); st=np.asarray(st,float)/255
    cv.shadow(m,4*ss,(3*ss,6*ss),0.45)
    tex=material(paper,W,H); cv.layer(m,tex*bevel_shade(m,3*ss,0.35)[...,None]*1.0)
    if edge:
        inner=ndimage.binary_erosion(m>0.5,iterations=5*ss).astype(float); ring=np.clip(m-inner,0,1)*(m>0.5); cv.layer(ring,col(edge,W,H),0.9)
    cv.layer(st,col("#7A5A36",W,H))
    return cv.image(ss)
def ticket(w=380,h=190,ss=2):
    W,H=(w+28)*ss,(h+28)*ss; P=14*ss; cv=Canvas(W,H)
    m=rrect_mask(W,H,(P,P,W-P,H-P),14*ss)
    for yy in (H/2,):
        for xx in (P,W-P): m=np.clip(m-ellipse_mask(W,H,(xx-16*ss,yy-16*ss,xx+16*ss,yy+16*ss)),0,1)
    cv.shadow(m,6*ss,(0,7*ss),0.5)
    tex=material("pergamino",W,H)*np.array([1.02,0.98,0.9]); cv.layer(m,tex*bevel_shade(m,3*ss,0.3)[...,None])
    inner=rrect_mask(W,H,(P+10*ss,P+10*ss,W-P-10*ss,H-P-10*ss),8*ss); ring=np.clip(inner-rrect_mask(W,H,(P+12*ss,P+12*ss,W-P-12*ss,H-P-12*ss),7*ss),0,1)
    cv.layer(ring*m,col("#A87A22",W,H),0.8)
    perf=np.zeros((H,W)); xp=int(P+150*ss)
    for yy in range(P+16*ss,H-P-16*ss,12*ss): perf[yy:yy+6*ss,xp-ss:xp+ss]=1
    cv.layer(perf,col("#8A6A44",W,H),0.8)
    return cv.image(ss)
def tarjeta_arco(w=300,h=520,ss=2):
    W,H=(w+32)*ss,(h+32)*ss; P=16*ss; cv=Canvas(W,H); R=w*ss/2
    def arch(inset,r_extra=0):
        a=P+inset; m=Image.new("L",(W,H),0); d=ImageDraw.Draw(m)
        d.ellipse((a,a,W-a,a+2*(R-inset)),fill=255); d.rounded_rectangle((a,a+R-inset,W-a,H-a),radius=max(2,14*ss-inset),fill=255)
        return np.asarray(m,float)/255
    o=arch(0); cv.shadow(o,10*ss,(0,10*ss),0.55)
    t=material("madera_oscura",W,H); cv.layer(o,t*bevel_shade(o,6*ss,0.6)[...,None]*np.array([0.9,0.78,0.7]))
    g=arch(8*ss); cv.layer(g,shaded("oro",g,3*ss,0,0.8))
    i=arch(12*ss); y=np.linspace(0,1,H)[:,None,None]
    fill=np.broadcast_to(cx("#2E4A2C")*(1-y)*0.9+cx("#1A120D")*y,(H,W,3)).copy()
    yy,xx=np.mgrid[:H,:W]; glow=np.exp(-(((xx-W/2)/(W*0.35))**2+((yy-H*0.3)/(H*0.25))**2))
    fill=fill+glow[...,None]*np.array([60,48,20.])
    cv.layer(i,fill*inner_shadow(i,10*ss,0.55)[...,None])
    return cv.image(ss)
def vitrina(w=380,h=280,ss=2):
    W,H=(w+32)*ss,(h+32)*ss; P=16*ss; cv=Canvas(W,H)
    o=rrect_mask(W,H,(P,P,W-P,H-P),18*ss); cv.shadow(o,10*ss,(0,10*ss),0.55)
    cv.layer(o,material("madera_oscura",W,H)*bevel_shade(o,6*ss,0.6)[...,None]*np.array([0.9,0.78,0.7]))
    g=rrect_mask(W,H,(P+8*ss,P+8*ss,W-P-8*ss,H-P-8*ss),12*ss); cv.layer(g,shaded("oro",g,3*ss,0,0.8))
    i=rrect_mask(W,H,(P+12*ss,P+12*ss,W-P-12*ss,H-P-12*ss),10*ss)
    yy,xx=np.mgrid[:H,:W]; base=vgrad("#24170F","#120B07",W,H)+np.exp(-(((xx-W*0.28)/(W*0.25))**2+((yy-H*0.45)/(H*0.4))**2))[...,None]*np.array([70,52,22.])
    cv.layer(i,base*inner_shadow(i,10*ss,0.6)[...,None])
    for off,wd,a in ((0.15,0.06,0.10),(0.25,0.025,0.08),(0.62,0.04,0.06)):
        band=((xx/W+yy/H*0.5)%1.5>off)&((xx/W+yy/H*0.5)%1.5<off+wd); cv.layer(band*i,col("#FFFFFF",W,H),a)
    return cv.image(ss)
def plank(w,h,ss=2,nails=True):
    W,H=(w+24)*ss,(h+24)*ss; P=12*ss; cv=Canvas(W,H); o=rrect_mask(W,H,(P,P,W-P,H-P),8*ss); cv.shadow(o,6*ss,(0,6*ss),0.5)
    cv.layer(o,material("madera_media",W,H)*bevel_shade(o,5*ss,0.6)[...,None]*0.82)
    if nails:
        for x in (P+16*ss,W-P-16*ss):
            m=ellipse_mask(W,H,(x-6*ss,H/2-6*ss,x+6*ss,H/2+6*ss)); cv.layer(m,shaded("oro",m,4*ss,0,0.9))
    return cv.image(ss)
def viga(w=256,h=56,ss=2):
    W,H=w*ss,h*ss; cv=Canvas(W,H); o=np.ones((H,W)); o[-6*ss:,:]=0
    y=np.linspace(0,1,H)[:,None]; shadow=np.zeros((H,W)); shadow[-8*ss:,:]=np.linspace(0.5,0,8*ss)[:,None]
    cv.layer(o,material("madera_oscura",W,H)*(1.05-0.4*y)[...,None]*np.array([0.85,0.72,0.64]))
    for x in (W*0.5,):
        m=ellipse_mask(W,H,(x-7*ss,H*0.45-7*ss,x+7*ss,H*0.45+7*ss)); cv.layer(m,shaded("oro",m,5*ss,0,0.9))
    edge=np.zeros((H,W)); edge[-8*ss:-6*ss,:]=1; cv.layer(edge,col("oro",W,H),0.5)
    return cv.image(ss)
def foco(w=700,h=900):
    yy,xx=np.mgrid[:h,:w]; t=yy/h; half=(0.09+0.41*t)*w; d=np.abs(xx-w/2)/half
    g=np.clip(1-d,0,1)**1.6*(1-t)**0.8*np.clip(t*8,0,1); g=ndimage.gaussian_filter(g,6)
    cv=Canvas(w,h); cv.layer(g,col("#FFE6A8",w,h),0.55); return cv.image()
def haz(w=420,h=1080):
    yy,xx=np.mgrid[:h,:w]; d=np.abs(xx-w/2)/(w*0.5); g=np.clip(1-d,0,1)**2.2*(0.35+0.65*(1-yy/h)); cv=Canvas(w,h); cv.layer(g,col("#FFE6A8",w,h),0.6); return cv.image()
def velo(w=480,h=270):
    yy,xx=np.mgrid[:h,:w]; x=xx/w-0.36; y=yy/h-0.55; d=np.sqrt(x*x*1.2+y*y)
    a=np.clip(0.62+0.5*d,0,0.93); cv=Canvas(w,h); cv.layer(a,col("#0C0805",w,h)); return cv.image()
def mota(sz=48):
    return radial(sz,"#FFF2C8",1.0,0.22)
def ink_ring(sz=200,c="verde"):
    S=sz*2; cv=Canvas(S,S); c0=S/2
    m=np.clip(ellipse_mask(S,S,(8,8,S-8,S-8))-ellipse_mask(S,S,(22,22,S-22,S-22)),0,1)+np.clip(ellipse_mask(S,S,(32,32,S-32,S-32))-ellipse_mask(S,S,(38,38,S-38,S-38)),0,1)
    n=noise(S,S,6,3); m=m*(n>0.25)
    cv.layer(np.clip(m,0,1),col(c,S,S),0.9); return cv.image(2)
def build():
    os.makedirs(OUT,exist_ok=True)
    # ---------------- BOTÓN (concepto ganador: Cofre del ritmo)
    save("boton_disco",disco(220),"Fit",uso="Base redonda del botón (madera + aro de oro)")
    save("boton_disco_presionado",disco(220,0.78),"Fit",uso="Base presionada")
    save("boton_halo",radial(360,"oro",0.75,0.26,"oro_claro"),"Fit",uso="Halo cálido detrás del cofre")
    save("boton_rayos",rays(420,12,"oro_claro",0.7),"Fit",uso="Rayos del estado de atención")
    im,sl=ribbon(220,52,"#3F8A47","#23552B"); save("cinta_verde",im,"Slice",(sl,24,sl,24),uso="Cinta OFERTAS / nombre del héroe (verde bosque, filo oro)")
    im,sl=ribbon(220,52,"#F6D58A","#C58C2A",edge="#8A5A1A",tailcol="#B07A22"); save("cinta_oro",im,"Slice",(sl,24,sl,24),uso="Cinta en estado < 1 h / banner ¡ES TUYO!")
    im,sl=ribbon(220,52,"#B8323A","#7E1820",edge="oro_claro"); save("cinta_roja",im,"Slice",(sl,24,sl,24),uso="Cinta PACK INICIAL (cera)")
    sh=Image.open(f"{V1}/ui_png/chip_tiempo.png"); sh.save(f"{OUT}/chip_tiempo.png"); IDX["chip_tiempo"]=dict(archivo="ui_png/chip_tiempo.png",scale_type="Slice",slice_center=json.load(open(f"{V1}/ui_png/ui_png_index.json"))["chip_tiempo"]["slice_center"],pad_px=4,w=sh.width,h=sh.height,uso="Chip de tiempo bajo la cinta")
    sh=Image.open(f"{V1}/ui_png/chip_tiempo_urgente.png"); sh.save(f"{OUT}/chip_tiempo_urgente.png"); IDX["chip_tiempo_urgente"]=dict(IDX["chip_tiempo"],archivo="ui_png/chip_tiempo_urgente.png",uso="Chip < 1 h")
    # ---------------- PANTALLA
    save("velo",velo(),"Stretch",uso="Viñeta oscura a pantalla completa (sobre el mundo con BlurEffect)")
    save("viga",viga(),"Tile",uso="Viga superior (Tile, TileSize 256x56) de la que cuelgan cartel y etiquetas")
    save("foco",foco(),"Stretch",uso="Cono de luz del escenario")
    save("haz",haz(),"Stretch",uso="Haz vertical de la revelación post-compra")
    save("rayos_heroe",rays(1024,16,"oro_claro",0.42,0.12,0.5),"Fit",uso="Rayos detrás del héroe (giran 60 s)")
    save("charco_luz",radial(600,"#FFE6A8",0.7,0.3,None,600,170),"Stretch",uso="Charco de luz sobre el pedestal")
    save("mota",mota(),"Fit",uso="Partícula de polvo dorado")
    save("destello",star(64),"Fit",uso="Destello")
    save("etiqueta_tiempo",tag(196,92,edge="#A87A22",string_len=40),"Fit",uso="Etiqueta colgante del temporizador")
    save("etiqueta_tiempo_urgente",tag(196,92,paper="oro",edge="#8A5A1A",string_len=40),"Fit",uso="Etiqueta < 1 h (oro)")
    save("etiqueta_precio",tag(124,74,edge="#A87A22",string_len=34),"Fit",uso="Etiqueta de precio en la repisa")
    save("ticket",ticket(),"Fit",uso="Ticket de regalo diario (se rota −5°)")
    save("tarjeta_arco",tarjeta_arco(),"Fit",uso="Tarjeta alta con arco (bundle / boost)")
    save("vitrina",vitrina(),"Fit",uso="Vitrina de edición limitada")
    save("letrero_peq",plank(236,56),"Slice",(40,30,40,30),uso="Letrero pequeño CON NOTAS")
    save("sello_tinta_verde",ink_ring(200,"verde"),"Fit",uso="Sello de tinta TUYA (texto por código)")
    save("sello_tinta_rojo",ink_ring(260,"#B8323A"),"Fit",uso="Sello COMPRADO / RECLAMADO")
    # compartidas ui-juego
    uj=json.load(open(f"{UJ}/ui_png/ui_png_index.json"))
    for n in ["boton_primario","boton_primario_presionado","boton_primario_desactivado","boton_secundario","boton_secundario_presionado","hud_pildora","hud_panel","chip_oro_lleno","boton_icono","avatar_aro","avatar_vacio","slot_robux","progreso_pista","progreso_relleno","chip_neutro","boton_circular"]:
        shutil.copy(f"{UJ}/ui_png/{n}.png",f"{OUT}/{n}.png"); e=dict(uj[n]); W_,H_=Image.open(f"{OUT}/{n}.png").size
        e.update(archivo=f"ui_png/{n}.png",w=W_,h=H_,uso="Compartida (sistema ui-juego)"); e.setdefault("slice_center",None); IDX[n]=e
    json.dump(IDX,open(f"{OUT}/ui_png_index.json","w"),ensure_ascii=False,indent=1)
    os.makedirs(f"{OR}/iconos",exist_ok=True)
    for n in os.listdir(f"{UJ}/iconos"): shutil.copy(f"{UJ}/iconos/{n}",f"{OR}/iconos/{n}")
    print(len(IDX))
if __name__=="__main__": build()
