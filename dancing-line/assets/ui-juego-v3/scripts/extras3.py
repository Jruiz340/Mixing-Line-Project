# Entregables extra de UI juego v3: teléfono 2376, antes/después, storyboard, hoja de piezas.
import sys; sys.argv=[sys.argv[0]]
exec(open("/workspace/ui-juego-v3/scripts/juego3.py").read().split("if __name__")[0])
from PIL import Image, ImageDraw, ImageFilter
import glob
def lab(cv,xy,s,size=34,col="texto_1",anchor="lm"): T(cv,xy,s,LIL(size),col,anchor,stroke=3,sfill="#120C08")
def tel():
    for f,n in (("08a_telefono_hud_2376","HUD"),("08b_telefono_niveles_2376","Niveles")):
        if n=="HUD":
            W=2376; cv=mundo(W,0,hud=False); hud_centro(cv,(W-1920)//2); lay=Image.new("RGBA",(1920,1080)); hud_izq(lay); cv.alpha_composite(lay,(80,0)); ES.boton(cv,W,"reposo","35:10",3)
        else: cv=pant(n,W=2376)
        d=ImageDraw.Draw(cv); d.rounded_rectangle((0,330,70,750),30,fill=(0,0,0,110)); guardar(cv,f"{MO}/{f}.png")
def antes_despues():
    pares=[("/workspace/ofertas-ui-v2/mockups/02_hud_boton_reposo.png",f"{MO}/01_hud.png","HUD"),("/workspace/ui-juego/mockups/03_niveles.png",f"{MO}/03_niveles.png","NIVELES")]
    W=1920; cv=Image.new("RGBA",(W,1300),(18,12,8,255))
    for i,(a,b,t) in enumerate(pares):
        y=40+i*600; lab(cv,(40,y+20),f"{t} · ANTES",36,"texto_2"); lab(cv,(980,y+20),f"{t} · AHORA",36,"oro_claro")
        cv.alpha_composite(Image.open(a).convert("RGBA").resize((920,518)),(40,y+60)); cv.alpha_composite(Image.open(b).convert("RGBA").resize((920,518)),(980,y+60))
    T(cv,(40,1260),"Botones planos y paneles con listas  ->  objetos ilustrados, escenario con foco, postales, podio, vitrinas y plano de trabajo. Un foco por pantalla.",FR(24,"SemiBold"),"texto_2","lm",maxw=1840)
    guardar(cv,f"{MO}/09_antes_despues.png")
def storyboard():
    W,H=1920,1180; cv=Image.new("RGBA",(W,H),(18,12,8,255)); lab(cv,(40,60),"MOVIMIENTO · UI DEL JUEGO v3",46,"oro_claro")
    pasos=[("01_hud","1 · HUD en reposo","Rayos detrás de JUGAR giran 360° en 60 s; JUGAR late 1→1.04 cada 4 s",(660,760,600,320)),
           ("02_hud_creador","2 · Bandeja Creador","El tablón cae 60 px (Back Out 0.45 s); la flecha gira 180°",(380,660,580,200)),
           ("03_niveles","3 · Cambiar de nivel","La postal elegida sube y brilla; el diorama sale/entra con pop 0.35 s",(80,760,1000,200)),
           ("04_records","4 · Récords","El podio cae, las medallas caen en escalera y la de oro golpea",(500,200,900,700)),
           ("06c_editor_confirmar_borrar","5 · Borrar","Velo + pergamino con pop; el sello golpea. Borrar = único botón rojo",(600,240,720,500)),
           ("07_perfil","6 · Perfil","El avatar aparece con pop; los trofeos caen al estante y las etiquetas se balancean",(860,280,1000,420))]
    for i,(f,t,dsc,hl) in enumerate(pasos):
        c=i%3; r=i//3; x=40+c*620; y=120+r*520
        th=Image.open(f"{MO}/{f}.png").convert("RGBA").resize((600,338)); cv.alpha_composite(th,(x,y)); d=ImageDraw.Draw(cv); k=600/1920
        d.rounded_rectangle((x+hl[0]*k,y+hl[1]*k,x+(hl[0]+hl[2])*k,y+(hl[1]+hl[3])*k),10,outline=(242,192,78,255),width=4)
        lab(cv,(x,y+370),t,30); T(cv,(x,y+420),dsc,FR(21,"Medium"),"texto_2","lm",maxw=600)
    T(cv,(40,1140),"Movimiento reducido (GuiService.ReducedMotionEnabled): todo aparece directo. Cambio de pestaña: la pantalla nueva entra con escalera de 0.05 s.",FR(22,"SemiBold"),"texto_3","lm",maxw=1840)
    guardar(cv,f"{MO}/10_storyboard_movimiento.png")
def hoja():
    W=1920; arts=sorted(glob.glob(f"{R3}/arte/*.png")); pz=json.load(open(f"{R3}/ui_png/ui_png_index.json"))
    cell=150; cols=12; ra=(len(arts)+cols-1)//cols; rp=(len(pz)+cols-1)//cols
    H=140+ra*(cell+40)+80+rp*(cell+40)+40; cv=Image.new("RGBA",(W,H),(30,22,16,255)); lab(cv,(40,60),f"ARTE ({len(arts)})",40,"oro_claro")
    def celda(im,x,y,n):
        k=min((cell-10)/im.width,(cell-10)/im.height); t=im.resize((max(1,int(im.width*k)),max(1,int(im.height*k))))
        cv.alpha_composite(t,(int(x+(cell-t.width)/2),int(y+(cell-t.height)/2))); T(cv,(x+cell/2,y+cell+14),n[:22],FR(14,"Medium"),"texto_3","mm")
    for i,p in enumerate(arts): celda(Image.open(p).convert("RGBA"),40+(i%cols)*155,110+(i//cols)*(cell+40),os.path.basename(p)[5:-4])
    y1=110+ra*(cell+40)+60; lab(cv,(40,y1),f"PIEZAS ui_png ({len(pz)})",40,"oro_claro")
    for i,(n,e) in enumerate(pz.items()): celda(Image.open(f"{R3}/{e['archivo']}").convert("RGBA"),40+(i%cols)*155,y1+50+(i//cols)*(cell+40),n)
    guardar(cv,f"{MO}/11_hoja_piezas_y_arte.png")
tel(); antes_despues(); storyboard(); hoja()
