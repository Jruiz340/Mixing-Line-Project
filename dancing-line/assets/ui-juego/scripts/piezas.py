# Component library -> ui_png/*.png + ui_png_index.json
import sys,os,json; sys.path.insert(0,os.path.dirname(__file__))
from ds import *
OUT=f"{ROOT}/ui_png"; IDX={}
def save(name,im,inset=None,pad=0,group="",note="",st="Slice"):
    os.makedirs(OUT,exist_ok=True); im.save(f"{OUT}/{name}.png"); W,H=im.size
    e={"archivo":f"ui_png/{name}.png","tamano_px":[W,H],"pad_px":pad,"grupo":group}
    if inset is not None:
        sx=min(inset,W//2-1); sy=min(inset,H//2-1); e["slice_center"]=[sx,sy,W-sx,H-sy]; e["scale_type"]="Slice"
    else: e["scale_type"]=st if st!="Slice" else "Fit"
    if note: e["nota"]=note
    IDX[name]=e
def shift_pressed(fn,w,h,**kw):
    im,ins,pad=fn(w,h-4,**kw); W,H=im.size; out=Image.new("RGBA",(W,H+8),(0,0,0,0)); out.alpha_composite(im,(0,8)); return out.crop((0,0,W,H+8)).resize((W,H+8)),ins,pad
def button(name,fill,fill2,lip,w=400,h=112,r=20,border=None,text_note=""):
    n,ins,pad=surface(w,h,r,fill,fill2,lip=lip,lip_px=6,shadow=0.28,border=border,pad=16)
    save(name,n,ins,pad,"botones",text_note)
    p,_,_=surface(w,h-4,r,fill,fill2,lip=lip,lip_px=2,shadow=0.18,border=border,pad=16)
    out=Image.new("RGBA",n.size,(0,0,0,0)); out.alpha_composite(p,(0,4)); save(name+"_presionado",out,ins,pad,"botones")
    d,_,_=surface(w,h,r,"superficie_3",None,alpha=0.7,lip="superficie_1",lip_px=6,shadow=0.15,pad=16); save(name+"_desactivado",d,ins,pad,"botones")
def build():
    im,ins,pad=frame_panel(1440,720); save("panel_principal",im,ins,pad,"superficies","Único elemento con ornamento (filete dorado + 4 tachuelas). Solo para el panel de nivel superior.")
    im,ins,pad=surface(448,640,24,"hud",alpha=0.84,border=("linea",0.7),shadow=0.35,hl=0.04); save("hud_panel",im,ins,pad,"superficies","Panel translúcido para el HUD sobre el mundo")
    im,ins,pad=surface(320,72,36,"hud",alpha=0.80,border=("linea",0.6),shadow=0.25,hl=0.04); save("hud_pildora",im,ins,pad,"superficies")
    im,ins,pad=surface(400,240,16,"superficie_2",border=("linea",0.55)); save("tarjeta",im,ins,pad,"superficies")
    im,ins,pad=surface(400,240,16,"superficie_2",border=("oro",1.0),bw=3); save("tarjeta_seleccionada",im,ins,pad,"superficies")
    im,ins,pad=surface(400,240,16,"superficie_2",border=("oro",0.8),bw=3,dashed=True); save("tarjeta_punteada",im,ins,pad,"superficies")
    im,ins,pad=surface(400,240,16,"fondo",alpha=0.55,hl=0); save("pozo",im,ins,pad,"superficies","Zona hundida (fondo de listas, imagen)")
    im,ins,pad=surface(296,112,16,"superficie_2",border=("linea",0.45)); save("tarjeta_dato",im,ins,pad,"superficies")
    im,ins,pad=surface(1360,104,16,"superficie_2",border=("linea",0.45)); save("fila_lista",im,ins,pad,"listas")
    im,ins,pad=surface(1360,104,16,"superficie_3",border=("linea",0.6)); save("fila_lista_presionado",im,ins,pad,"listas")
    im,ins,pad=surface(360,280,16,"superficie_3",border=("linea",0.8),shadow=0.5); save("menu_flotante",im,ins,pad,"superficies")
    # buttons
    button("boton_primario","oro","#D39A32","oro_oscuro")
    button("boton_secundario","superficie_3","#3C2A20","superficie_1",border=("linea",0.7))
    button("boton_destructivo","rojo","#BC4A3E","rojo_oscuro")
    g,ins,pad=surface(400,112,20,"fondo",alpha=0.0,border=("texto_2",0.45),hl=0,pad=16); save("boton_fantasma",g,ins,pad,"botones")
    g,ins,pad=surface(400,112,20,"texto_1",alpha=0.07,border=("texto_2",0.6),hl=0,pad=16); save("boton_fantasma_presionado",g,ins,pad,"botones")
    g,ins,pad=surface(400,112,20,"fondo",alpha=0.0,border=("texto_3",0.3),hl=0,pad=16); save("boton_fantasma_desactivado",g,ins,pad,"botones")
    im,ins,pad=surface(128,128,24,"hud",alpha=0.82,border=("linea",0.7),shadow=0.3,hl=0.05); save("boton_icono",im,ins,pad,"botones","Botón cuadrado del HUD (ícono + etiqueta)")
    im,ins,pad=surface(128,128,24,"superficie_3",alpha=0.92,border=("linea",0.9),shadow=0.2,hl=0.03); save("boton_icono_presionado",im,ins,pad,"botones")
    im,ins,pad=surface(64,64,32,"hud",alpha=0.78,border=("linea",0.7),shadow=0.25,hl=0.04); save("boton_circular",im,ins,pad,"botones")
    im,ins,pad=surface(64,64,32,"superficie_3",alpha=0.95,border=("linea",0.9),shadow=0.15,hl=0.03); save("boton_circular_presionado",im,ins,pad,"botones")
    # tabs
    im,ins,pad=surface(960,128,32,"superficie_1",alpha=0.96,border=("linea",0.7),shadow=0.45,hl=0.04); save("barra_pestanas",im,ins,pad,"pestanas")
    im,ins,pad=surface(176,104,24,"superficie_3",border=("linea",0.6),hl=0.05); save("pestana_seleccionada",im,ins,pad,"pestanas")
    im,ins,pad=surface(176,104,24,"texto_1",alpha=0.06,hl=0); save("pestana_presionada",im,ins,pad,"pestanas")
    im,ins,pad=surface(48,6,3,"oro",hl=0,pad=0); save("indicador_pestana",im,ins,0,"pestanas")
    # toggles / slider / progress
    im,ins,pad=surface(96,56,28,"superficie_3",border=("linea",0.9),hl=0,pad=4); save("toggle_pista_off",im,ins,pad,"controles")
    im,ins,pad=surface(96,56,28,"verde",hl=0.05,pad=4); save("toggle_pista_on",im,ins,pad,"controles")
    ss=2; D=44; P=6; W=(D+2*P)*ss; cv=Canvas(W,W); m=ellipse_mask(W,W,(P*ss,P*ss,W-P*ss,W-P*ss)); cv.shadow(m,2*ss,(0,2*ss),0.4); cv.layer(m,np.broadcast_to(hx(COL["texto_1"][0]),(W,W,3))); save("toggle_perilla",cv.image(ss),None,P,"controles")
    im,ins,pad=surface(400,16,8,"fondo",alpha=0.85,hl=0,pad=0,border=("linea",0.6),bw=1); save("slider_pista",im,ins,0,"controles"); save("progreso_pista",im,ins,0,"controles")
    im,ins,pad=surface(400,16,8,"oro","#D39A32",hl=0.08,pad=0); save("slider_relleno",im,ins,0,"controles"); save("progreso_relleno",im,ins,0,"controles")
    im,ins,pad=surface(400,16,8,"verde",hl=0.08,pad=0); save("progreso_relleno_verde",im,ins,0,"controles")
    D=40; W=(D+2*P)*ss; cv=Canvas(W,W); m=ellipse_mask(W,W,(P*ss,P*ss,W-P*ss,W-P*ss)); cv.shadow(m,2*ss,(0,2*ss),0.45); cv.layer(m,np.broadcast_to(hx(COL["texto_1"][0]),(W,W,3)))
    i2=ellipse_mask(W,W,((P+13)*ss,(P+13)*ss,W-(P+13)*ss,W-(P+13)*ss)); cv.layer(i2,np.broadcast_to(hx(COL["oro"][0]),(W,W,3))); save("slider_perilla",cv.image(ss),None,P,"controles")
    im,ins,pad=surface(640,88,16,"fondo",alpha=0.7,border=("linea",0.9),hl=0); save("campo_texto",im,ins,pad,"controles")
    im,ins,pad=surface(640,88,16,"fondo",alpha=0.8,border=("oro",1.0),bw=3,hl=0); save("campo_texto_enfocado",im,ins,pad,"controles")
    # badges / chips
    for n,f in [("insignia_rango_1","oro"),("insignia_rango_n","superficie_3")]:
        im,ins,pad=surface(72,72,16,f,hl=0.06,border=None if f=="oro" else ("linea",0.8)); save(n,im,ins,pad,"insignias")
    COL["plata"]=("#A9A39A","rango 2"); COL["bronce"]=("#B07A52","rango 3")
    for n,f in [("insignia_rango_2","plata"),("insignia_rango_3","bronce")]:
        im,ins,pad=surface(72,72,16,f,hl=0.06); save(n,im,ins,pad,"insignias")
    im,ins,pad=surface(120,40,20,"superficie_3",border=("linea",0.8),hl=0,pad=2); save("chip_neutro",im,ins,pad,"insignias")
    im,ins,pad=surface(120,40,20,"verde",alpha=0.22,border=("verde",1.0),hl=0,pad=2); save("chip_exito",im,ins,pad,"insignias")
    im,ins,pad=surface(120,40,20,"oro",alpha=0.18,border=("oro",1.0),hl=0,pad=2); save("chip_oro",im,ins,pad,"insignias")
    im,ins,pad=surface(120,40,20,"oro",hl=0.05,pad=2); save("chip_oro_lleno",im,ins,pad,"insignias")
    im,ins,pad=surface(88,88,20,"fondo",alpha=0.6,border=("linea",0.6),hl=0,pad=2); save("marco_icono",im,ins,pad,"insignias","Cuadro para íconos de oferta / artículo")
    # avatar ring + placeholder
    D=104; W=D*ss; cv=Canvas(W,W); o=ellipse_mask(W,W,(0,0,W-1,W-1)); i=ellipse_mask(W,W,(4*ss,4*ss,W-4*ss,W-4*ss)); cv.layer(np.clip(o-i,0,1),np.broadcast_to(hx(COL["oro"][0]),(W,W,3))); save("avatar_aro",cv.image(ss),None,0,"insignias","Aro dorado; dentro va la foto (Players:GetUserThumbnailAsync)")
    D=256; W=D; cv=Canvas(W,W); o=ellipse_mask(W,W,(0,0,W-1,W-1)); cv.layer(o,np.broadcast_to(hx(COL["superficie_3"][0]),(W,W,3)))
    hd=ellipse_mask(W,W,(88,52,168,132))*o; bd=ellipse_mask(W,W,(48,148,208,300))*o; cv.layer(np.clip(hd+bd,0,1),np.broadcast_to(hx(COL["texto_3"][0]),(W,W,3)))
    save("avatar_vacio",cv.image(),None,0,"insignias","Silueta genérica mientras carga la foto")
    sep=Image.new("RGBA",(400,2),c("linea")); save("separador",sep,None,0,"superficies",st="Stretch")
    D=40; W=D*ss; cv=Canvas(W,W); o=ellipse_mask(W,W,(0,0,W-1,W-1)); cv.layer(o,np.broadcast_to(hx("#0E0907"),(W,W,3)),0.7); i=np.clip(o-ellipse_mask(W,W,(2*ss,2*ss,W-2*ss,W-2*ss)),0,1); cv.layer(i,np.broadcast_to(hx(COL["oro_oscuro"][0]),(W,W,3)))
    save("slot_robux",cv.image(ss),None,0,"insignias","Hueco vacío: encima va el ícono OFICIAL de Robux o el glifo \\u{E002}. No es un logo.")
    # menu background (calm)
    Wb,Hb=1920,1080; t=material("madera_oscura",Wb,Hb); lum=t.mean(axis=2,keepdims=True)
    base=hx(COL["fondo"][0])*1.25; g=np.broadcast_to(base,(Hb,Wb,3))*(1+0.30*(lum/lum.mean()-1))
    yy,xx=np.mgrid[:Hb,:Wb]; v=1-0.55*(((xx-Wb/2)/(Wb*0.62))**2+((yy-Hb*0.45)/(Hb*0.75))**2); g=g*np.clip(v,0.35,1.1)[...,None]
    glow=np.exp(-(((xx-Wb/2)/(Wb*0.35))**2+((yy-Hb*0.15)/(Hb*0.35))**2))*0.10; g=g+glow[...,None]*hx("#FFB347")
    Image.fromarray(np.clip(g,0,255).astype(np.uint8)).convert("RGBA").filter(ImageFilter.GaussianBlur(1.2)).save(f"{OUT}/fondo_menu.png")
    IDX["fondo_menu"]={"archivo":"ui_png/fondo_menu.png","tamano_px":[1920,1080],"pad_px":0,"grupo":"superficies","scale_type":"Crop","nota":"Fondo de menús, ScaleType=Crop"}
    json.dump(IDX,open(f"{OUT}/ui_png_index.json","w"),indent=1,ensure_ascii=False)
    return IDX
if __name__=="__main__":
    import time;t=time.time();build();print(len(IDX),time.time()-t)
