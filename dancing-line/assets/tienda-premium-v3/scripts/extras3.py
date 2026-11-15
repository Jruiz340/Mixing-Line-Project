# Entregables extra de la Tienda Premium v3: teléfono 2376, antes/después, storyboard, hoja de piezas.
import sys; sys.argv=[sys.argv[0]]
exec(open("/workspace/tienda-premium-v3/scripts/tienda3.py").read().split("if __name__")[0])
from PIL import Image, ImageDraw, ImageFilter
def lab(cv,xy,s,size=34,col="texto_1",anchor="lm"): T(cv,xy,s,LIL(size),col,anchor,stroke=3,sfill="#120C08")
def nota_txt(cv,xy,s,size=24): T(cv,xy,s,FR(size,"SemiBold"),"texto_2","lm")
def tel():
    for f,n in (("07a_telefono_destacado_2376","Destacado"),("07b_telefono_notas_2376","Notas")):
        cv=pantalla(n,W=2376)[0]; d=ImageDraw.Draw(cv)
        # zonas seguras: notch y barra de gestos (guía, 30 % opacidad)
        d.rounded_rectangle((0,330,70,750),30,fill=(0,0,0,110)); d.rectangle((0,0,2375,1079),outline=(255,255,255,40),width=2)
        guardar(cv,f"{MO}/{f}.png")
def antes_despues():
    a=Image.open("/workspace/tienda-premium/mockups/01_destacado.png").convert("RGBA").resize((1920,1080))
    b=Image.open(f"{MO}/01_destacado.png").convert("RGBA")
    W=1920; cv=Image.new("RGBA",(W,1180),(18,12,8,255))
    cv.alpha_composite(a.resize((940,529)),(20,140)); cv.alpha_composite(b.resize((940,529)),(960,140))
    lab(cv,(40,70),"ANTES · v2",44,"texto_2"); lab(cv,(980,70),"AHORA · v3",44,"oro_claro")
    pts=[("Panel con lista y tarjetas planas","Pack y VIP sobre pedestales iluminados"),
         ("Pestañas como texto en una barra","Pestañas = discos de madera colgados de una cuerda"),
         ("Todo con el mismo peso visual","Un solo foco por página (luz + botón dorado)"),
         ("Precio dentro de una caja","Etiquetas colgantes y sellos de cera con valor real")]
    for i,(x,y) in enumerate(pts):
        yy=720+i*100; nota_txt(cv,(40,yy+30),"·  "+x,28); T(cv,(980,yy+30),"·  "+y,FR(28,"SemiBold"),"oro_claro","lm")
    guardar(cv,f"{MO}/10_antes_despues.png")
def storyboard():
    W,H=1920,1180; cv=Image.new("RGBA",(W,H),(18,12,8,255)); lab(cv,(40,60),"MOVIMIENTO · TIENDA PREMIUM v3",46,"oro_claro")
    base=Image.open(f"{MO}/01_destacado.png").convert("RGBA")
    pasos=[("1 · Apertura 0.00 s","Fondo se desenfoca (Blur 0→18) y la viga baja desde arriba",lambda im: im.filter(ImageFilter.GaussianBlur(10)).point(lambda v:int(v*0.6))),
           ("2 · Cartel 0.15 s","El cartel cae y se balancea 2 veces (Back Out, ±4°)",None),
           ("3 · Héroe 0.30 s","Pack Premium aparece con pop (escala 0.6→1, Back Out 0.35 s)",None),
           ("4 · Sello 0.55 s","El sello de cera golpea (escala 1.6→1, rotación 25°→12°)",None),
           ("5 · Precio 0.70 s","Botón dorado sube 20 px y late suave cada 4 s",None),
           ("6 · Cambio de pestaña","El disco gira 360° y la página nueva cae con stagger 0.05 s",None)]
    for i,(t,dsc,fx) in enumerate(pasos):
        c=i%3; r=i//3; x=40+c*620; y=120+r*520; im=base.copy()
        if fx: im=fx(im)
        th=im.resize((600,338)); cv.alpha_composite(th,(x,y))
        d=ImageDraw.Draw(cv)
        hl={1:(760,0,400,260),2:(500,280,620,420),3:(980,320,180,180),4:(640,900,320,130),5:(60,140,180,820)}.get(i)
        if hl: k=600/1920; d.rounded_rectangle((x+hl[0]*k,y+hl[1]*k,x+(hl[0]+hl[2])*k,y+(hl[1]+hl[3])*k),10,outline=(242,192,78,255),width=4)
        lab(cv,(x,y+370),t,30); 
        T(cv,(x,y+420),dsc,FR(21,"Medium"),"texto_2","lm",maxw=600)
    T(cv,(40,1140),"Movimiento reducido (GuiService.ReducedMotionEnabled): todo aparece directo, sin pop ni balanceo.",FR(22,"SemiBold"),"texto_3","lm")
    guardar(cv,f"{MO}/08_storyboard_movimiento.png")
def hoja():
    import glob
    W=1920; arts=sorted(glob.glob(f"{R3}/arte/*.png")); pz=json.load(open(f"{R3}/ui_png/ui_png_index.json"))
    cell=150; cols=12; rows_a=(len(arts)+cols-1)//cols; rows_p=(len(pz)+cols-1)//cols
    H=140+rows_a*(cell+40)+80+rows_p*(cell+40)+40; cv=Image.new("RGBA",(W,H),(30,22,16,255))
    lab(cv,(40,60),f"ARTE ({len(arts)})",40,"oro_claro"); y0=110
    def celda(im,x,y,n):
        k=min((cell-10)/im.width,(cell-10)/im.height); t=im.resize((max(1,int(im.width*k)),max(1,int(im.height*k))))
        cv.alpha_composite(t,(int(x+(cell-t.width)/2),int(y+(cell-t.height)/2))); T(cv,(x+cell/2,y+cell+14),n[:22],FR(14,"Medium"),"texto_3","mm")
    for i,p in enumerate(arts):
        celda(Image.open(p).convert("RGBA"),40+(i%cols)*155,y0+(i//cols)*(cell+40),os.path.basename(p)[5:-4])
    y1=y0+rows_a*(cell+40)+60; lab(cv,(40,y1),f"PIEZAS ui_png ({len(pz)})",40,"oro_claro")
    for i,(n,e) in enumerate(pz.items()):
        celda(Image.open(f"{R3}/{e['archivo']}").convert("RGBA"),40+(i%cols)*155,y1+50+(i//cols)*(cell+40),n)
    guardar(cv,f"{MO}/09_hoja_piezas_y_arte.png")
tel(); antes_despues(); storyboard(); hoja()
