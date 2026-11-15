# Design system tokens + component renderer (calm cabin wood; restraint)
import sys,os,json; sys.path.insert(0,os.path.dirname(__file__))
from lib import *
ROOT="/workspace/ui-juego"
COL={ # name: (hex, use)
 "fondo":("#140E0A","Fondo de menús (más profundo)"),
 "superficie_1":("#2A1D15","Panel principal"),
 "superficie_2":("#36261C","Tarjetas, filas"),
 "superficie_3":("#46322A","Elevado / presionado / campos"),
 "hud":("#1A120D","HUD sobre el mundo (82 % opaco)"),
 "linea":("#5A4434","Bordes y divisores sutiles"),
 "texto_1":("#F4E6CC","Texto principal"),
 "texto_2":("#C4AE90","Texto secundario"),
 "texto_3":("#8C7864","Texto terciario / desactivado"),
 "oro":("#E2B04A","ACENTO 1: acción principal, moneda, selección"),
 "oro_oscuro":("#A87A22","Labio inferior del botón dorado"),
 "oro_claro":("#F6D58A","Brillo del oro"),
 "verde":("#5E9A4B","ACENTO 2: éxito, tuyo, activado"),
 "verde_oscuro":("#3C6A30","Labio del verde"),
 "rojo":("#D0574A","Solo acciones destructivas (Borrar)"),
 "rojo_oscuro":("#8E2F24","Labio del rojo"),
}
def cx(n): return hx(n) if n.startswith("#") else hx(COL[n][0])
def c(name,a=255): v=cx(name); return (int(v[0]),int(v[1]),int(v[2]),a)
TYPE=[ # name, size, weight, line, use
 ("display",56,"Bold",64,"Título de pantalla / nombre de nivel"),
 ("h1",40,"Bold",48,"Título de panel"),
 ("h2",32,"SemiBold",40,"Título de tarjeta / valores grandes"),
 ("h3",26,"SemiBold",32,"Nombre en fila, botón"),
 ("cuerpo",24,"Medium",32,"Texto normal"),
 ("pie",20,"Medium",24,"Ayudas, fechas, créditos"),
 ("etiqueta",18,"Bold",24,"ETIQUETA DE SECCIÓN (mayúsculas)"),
]
TY={t[0]:t for t in TYPE}
SPACE=[4,8,16,24,32,48,64]
RADIUS={"chico":12,"medio":16,"grande":24,"pildora":999}
def F(style,size=None): t=TY[style]; return font("fredoka",size or t[1],t[2])
def surface(w,h,r=16,fill="superficie_2",fill2=None,alpha=1.0,border=None,bw=2,lip=None,lip_px=0,shadow=0.0,tex=None,tex_amt=0.0,hl=0.06,pad=None,dashed=False):
    """flat component with optional bottom lip, hairline border, subtle texture. returns img, slice_inset, pad"""
    ss=2; pad=pad if pad is not None else (16 if shadow>0 else 4); P=pad*ss; W=(w+2*pad)*ss; H=(h+2*pad)*ss; R=min(r,h//2,w//2)*ss; L=lip_px*ss
    cv=Canvas(W,H)
    body=rrect_mask(W,H,(P,P,W-P-1,H-P-1-L),R); full=rrect_mask(W,H,(P,P,W-P-1,H-P-1),R)
    if shadow>0: cv.shadow(full,6*ss,(0,6*ss),shadow)
    if lip: cv.layer(full,np.broadcast_to(cx(lip),(H,W,3)),alpha)
    top=cx(fill); bot=cx(fill2) if fill2 else top*0.92
    y=np.linspace(0,1,H)[:,None,None]; g=np.broadcast_to(top*(1-y)+bot*y,(H,W,3)).copy()
    if tex:
        t=material(tex,W,H); lum=t.mean(axis=2,keepdims=True); g=g*(1+tex_amt*(lum/lum.mean()-1))
    cv.layer(body,g,alpha)
    if hl>0:
        inner=rrect_mask(W,H,(P+2*ss,P+2*ss,W-P-1-2*ss,H-P-1-L-2*ss),max(1,R-2*ss)); band=np.clip(body-ndimage.shift(inner,(2*ss,0),order=0),0,1)
        band*= (np.linspace(1,0,H)[:,None]>0.5)
        cv.layer(band,np.broadcast_to(np.array([255,255,255.]),(H,W,3)),hl*3)
    if border:
        bcol,ba=(border if isinstance(border,tuple) else (border,1.0))
        inner=rrect_mask(W,H,(P+bw*ss,P+bw*ss,W-P-1-bw*ss,H-P-1-L-bw*ss),max(1,R-bw*ss)); ring=np.clip(body-inner,0,1)
        if dashed:
            yy,xx=np.mgrid[:H,:W]; ring*=(((xx+yy)//(14*ss))%2==0)
        cv.layer(ring,np.broadcast_to(cx(bcol),(H,W,3)),ba)
    im=cv.image(ss); inset=pad+min(r,h//2,w//2)+lip_px+2
    return im,inset,pad
def frame_panel(w,h,r=24,pad=24):
    """top-level panel: dark wood with low-contrast grain, thin gold hairline, 4 small studs. The ONLY ornamented surface."""
    ss=2; P=pad*ss; W=(w+2*pad)*ss; H=(h+2*pad)*ss; R=r*ss; cv=Canvas(W,H)
    full=rrect_mask(W,H,(P,P,W-P-1,H-P-1),R); cv.shadow(full,12*ss,(0,10*ss),0.55)
    t=material("madera_oscura",W,H); lum=t.mean(axis=2,keepdims=True)
    base=hx(COL["superficie_1"][0]); g=np.broadcast_to(base,(H,W,3))*(1+0.22*(lum/lum.mean()-1))
    y=np.linspace(0,1,H)[:,None,None]; g=g*(1.06-0.12*y)
    cv.layer(full,g)
    o=8*ss; inner=rrect_mask(W,H,(P+o,P+o,W-P-1-o,H-P-1-o),R-o); inner2=rrect_mask(W,H,(P+o+2*ss,P+o+2*ss,W-P-1-o-2*ss,H-P-1-o-2*ss),R-o-2*ss)
    cv.layer(np.clip(inner-inner2,0,1),np.broadcast_to(hx(COL["oro"][0]),(H,W,3)),0.55)
    edge=np.clip(full-rrect_mask(W,H,(P+2*ss,P+2*ss,W-P-1-2*ss,H-P-1-2*ss),R-2*ss),0,1); cv.layer(edge,np.broadcast_to(hx("#0C0806"),(H,W,3)),0.8)
    for cx in (P+o+14*ss,W-P-o-14*ss):
        for cy in (P+o+14*ss,H-P-o-14*ss):
            rr=4*ss; m=ellipse_mask(W,H,(cx-rr,cy-rr,cx+rr,cy+rr)); cv.layer(m,shaded("oro",m,rr*0.8,0,0.9))
    return cv.image(ss),pad+r+12,pad
