# Piezas 2D v3 (procedurales, originales). Reusa el kit de OFERTAS v2 + piezas nuevas de escenario.
# uso: python3 piezas3.py /ruta/proyecto
import sys,os,json
sys.path.insert(0,"/workspace/ofertas-ui-v2/scripts")
import piezas2 as P2
from piezas2 import *
ROOT=sys.argv[1] if len(sys.argv)>1 else "/workspace/tienda-premium-v3"
P2.OUT=f"{ROOT}/ui_png"; P2.IDX={}; P2.OR=ROOT
save=P2.save
def glow_disco(sz=220):
    d=disco(sz); W=sz+80; cv=Image.new("RGBA",(W,W)); g=radial(W,"oro",0.95,0.3,"oro_claro"); g=unpremul(g)
    cv.alpha_composite(g); cv.alpha_composite(d,((W-d.width)//2,(W-d.height)//2)); return cv
def postal(w=300,h=200,ss=2,sel=False):
    W,H=(w+32)*ss,(h+32)*ss; P=16*ss; cv=Canvas(W,H)
    m=rrect_mask(W,H,(P,P,W-P,H-P),4*ss); r=7*ss
    for x in range(P,W-P+1,int(16*ss)):
        for y in (P,H-P): m=np.clip(m-ellipse_mask(W,H,(x-r/2,y-r/2,x+r/2,y+r/2)),0,1)
    for y in range(P,H-P+1,int(16*ss)):
        for x in (P,W-P): m=np.clip(m-ellipse_mask(W,H,(x-r/2,y-r/2,x+r/2,y+r/2)),0,1)
    if sel:
        g=ndimage.gaussian_filter(m,10*ss); cv.layer(np.clip(g*2.0,0,1),col("oro_claro",W,H),0.9)
    cv.shadow(m,6*ss,(0,7*ss),0.5)
    cv.layer(m,material("pergamino",W,H)*np.array([1.03,1.0,0.93])*bevel_shade(m,2*ss,0.25)[...,None])
    inner=rrect_mask(W,H,(P+12*ss,P+12*ss,W-P-12*ss,H-P-12*ss),3*ss); ring=np.clip(inner-rrect_mask(W,H,(P+14*ss,P+14*ss,W-P-14*ss,H-P-14*ss),3*ss),0,1)
    cv.layer(ring,col("#A87A22" if not sel else "#C8901E",W,H),0.85)
    return cv.image(ss)
def plano(w=360,h=240,ss=2):
    W,H=(w+32)*ss,(h+40)*ss; P=16*ss; cv=Canvas(W,H)
    m=rrect_mask(W,H,(P,P+8*ss,W-P,H-P),5*ss); cv.shadow(m,6*ss,(3*ss,8*ss),0.5)
    base=vgrad("#2F6496","#244E7A",W,H)*(0.92+0.16*noise(W,H,40,2)[...,None]); cv.layer(m,base)
    gr=np.zeros((H,W))
    for x in range(P+10*ss,W-P,int(24*ss)): gr[:,x:x+ss]=1
    for y in range(P+18*ss,H-P,int(24*ss)): gr[y:y+ss,:]=1
    cv.layer(gr*m,col("#CFE6FF",W,H),0.18)
    inner=rrect_mask(W,H,(P+10*ss,P+18*ss,W-P-10*ss,H-P-10*ss),3*ss); ring=np.clip(inner-rrect_mask(W,H,(P+12*ss,P+20*ss,W-P-12*ss,H-P-12*ss),3*ss),0,1)
    cv.layer(ring,col("#E8F3FF",W,H),0.7)
    for x in (P+22*ss,W-P-22*ss):  # chinchetas
        pm=ellipse_mask(W,H,(x-9*ss,P+4*ss,x+9*ss,P+22*ss)); cv.shadow(pm,2*ss,(2*ss,3*ss),0.5); cv.layer(pm,shaded("rojo_lacado",pm,5*ss,0,0.9))
    return cv.image(ss)
def pared(sz=512,ss=1):
    W=H=sz; t=material("madera_oscura",W,H)*np.array([0.62,0.5,0.44]); cv=Canvas(W,H); o=np.ones((H,W))
    for x in range(0,W,64): t[:,x:x+3]*=0.55
    cv.layer(o,t); return cv.image()
def tarima(w=900,h=230,ss=2):
    W,H=w*ss,h*ss; cv=Canvas(W,H)
    top=ellipse_mask(W,H,(0,0,W,H*0.62)); side=np.clip(ellipse_mask(W,H,(0,H*0.22,W,H))+0,0,1)
    cv.shadow(side,10*ss,(0,8*ss),0.5)
    cv.layer(side,material("madera_oscura",W,H)*np.array([0.7,0.58,0.5]))
    t=material("madera_media",W,H)
    for x in range(0,W,int(60*ss)): t[:,x:x+2*ss]*=0.6
    yy,xx=np.mgrid[:H,:W]; light=np.exp(-(((xx-W/2)/(W*0.35))**2+((yy-H*0.3)/(H*0.3))**2))
    cv.layer(top,t*(0.65+0.6*light)[...,None])
    rim=np.clip(top-ellipse_mask(W,H,(6*ss,5*ss,W-6*ss,H*0.62-5*ss)),0,1); cv.layer(rim,col("oro",W,H),0.9)
    return cv.image(ss)
def cortina(w=240,h=1080,ss=1):
    W,H=w,h; cv=Canvas(W,H); yy,xx=np.mgrid[:H,:W]
    folds=0.55+0.45*np.cos(xx/W*math.pi*5+ (yy/H)*0.6)**2
    base=np.broadcast_to(cx("#1F3A24"),(H,W,3))*folds[...,None]*(0.75+0.25*(1-yy/H))[...,None]
    m=np.ones((H,W)); edge=np.clip((W-xx)/12,0,1); m*=edge
    cv.layer(m,base)
    tie=np.zeros((H,W)); tie[int(H*0.62):int(H*0.62)+14,:]=1; cv.layer(tie*m,col("oro",W,H),0.9)
    return cv.image()
def cuerda(w=128,h=20):
    W,H=w*2,h*2; cv=Canvas(W,H); m=np.zeros((H,W)); m[H//2-4:H//2+4,:]=1
    tw=(np.sin(np.arange(W)/W*math.pi*8)[None,:]*0.5+0.5); cv.shadow(m,3,(0,4),0.4); cv.layer(m,col("#C9A46A",W,H)*(0.7+0.3*tw)[...,None]); return cv.image(2)
def pinza(w=26,h=64,ss=2):
    W,H=(w+12)*ss,(h+12)*ss; cv=Canvas(W,H); m=rrect_mask(W,H,(6*ss,6*ss,W-6*ss,H-6*ss),5*ss); cv.shadow(m,3*ss,(2*ss,3*ss),0.5)
    cv.layer(m,material("madera_clara",W,H)*bevel_shade(m,3*ss,0.5)[...,None]); sp=rrect_mask(W,H,(5*ss,H*0.45,W-5*ss,H*0.45+6*ss),2*ss); cv.layer(sp,shaded("oro",sp,2*ss,0,0.9)); return cv.image(ss)
def build3():
    P2.build()
    save("boton_disco_sel",glow_disco(220),"Fit",uso="Disco de madera SELECCIONADO (halo dorado)")
    im,sl=ribbon(220,52,"#7A4AB0","#4A2470",edge="oro_claro"); save("cinta_morada",im,"Slice",(sl,24,sl,24),uso="Cinta Premium (terciopelo morado)")
    save("postal",postal(),"Fit",uso="Postal coleccionable (selector de niveles)")
    save("postal_sel",postal(sel=True),"Fit",uso="Postal seleccionada (halo dorado)")
    save("plano",plano(),"Fit",uso="Tarjeta-plano de nivel guardado (Editor)")
    save("pared",pared(),"Tile",uso="Pared de tablones (Tile 512) para interiores")
    save("tarima",tarima(),"Fit",uso="Tarima redonda de escenario")
    save("cortina",cortina(),"Stretch",uso="Cortina de terciopelo verde (lateral)")
    save("cuerda",cuerda(),"Tile",uso="Cuerda horizontal (Tile) para colgar postales")
    save("pinza",pinza(),"Fit",uso="Pinza de madera")
    im,sl=plaque(560,360,r=24,frame="madera_oscura",inner="pergamino",border=18,trim="oro",trim_w=4,studs=True)
    save("pergamino",im,"Slice",(sl,sl,sl,sl),uso="Panel de diálogo (pergamino enmarcado)")
    im,sl=plaque(280,120,r=16,frame="madera_premium",inner="madera_media",border=12,trim="oro",trim_w=3,studs=False)
    save("placa_peq",im,"Slice",(sl,sl,sl,sl),uso="Placa pequeña de madera con filo de oro (cifras, rangos)")
    im,sl=plaque(560,140,r=26,frame="madera_oscura",inner="madera_media",border=12,trim="oro",trim_w=3,studs=False)
    save("tablon",im,"Slice",(sl,sl,sl,sl),uso="Tablón (barra de pestañas, tarjeta de jugador)")
    json.dump(P2.IDX,open(f"{P2.OUT}/ui_png_index.json","w"),ensure_ascii=False,indent=1); print("piezas",len(P2.IDX))
if __name__=="__main__": build3()
