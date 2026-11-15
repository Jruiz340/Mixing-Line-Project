from escena import *
MO=f"{OR}/mockups"; os.makedirs(MO,exist_ok=True)
def save(cv,n): cv.convert("RGB").save(f"{MO}/{n}.png"); print(n)
def build():
    cv=mundo(); boton(cv); save(cv,"02_hud_boton_reposo")
    cv=mundo(); boton(cv,estado="atencion",aviso=True); save(cv,"03_hud_boton_atencion")
    cv=pantalla(); save(cv,"04_pantalla_ofertas")
    cv=pantalla(heroe=OFERTA_INICIAL); save(cv,"05_pantalla_pack_inicial")
    cv=revelacion(); save(cv,"06_revelacion_compra")
if __name__=="__main__": build()
# ---------------------------------------------------------------- hoja de conceptos
def fondo_tile(w,h):
    bg=mundo().crop((1300,60,1300+w,60+h)) if w<=620 else mundo().resize((w,h))
    return bg
def conc_A(estado):  # Letrero colgante
    l=Image.new("RGBA",(400,380)); rot={"reposo":0,"atencion":7,"presionado":0}[estado]
    if estado=="atencion": piece(l,"boton_halo",(20,0,360,360),1,boost=1.3)
    sub=Image.new("RGBA",(400,380)); sc=0.94 if estado=="presionado" else 1
    gy=40 if estado!="atencion" else 6
    arte(sub,"regalo",(150,gy,100,100),rot=-10)
    arte(sub,"cartel",(int(200-150*sc),int(40+(1-sc)*60),int(300*sc),int(172*sc)))
    T(sub,(200,165),"OFERTAS",LIL(int(40*sc)),"#F6D58A","mm",stroke=3,sfill="#2A1608")
    piece(sub,"etiqueta_tiempo",(150,214,100,72)); T(sub,(200,268),"35:10",LIL(20),"#3A2414","mm")
    if estado=="presionado": sub=Image.blend(Image.new("RGBA",sub.size),sub,1.0); 
    sub=sub.rotate(rot,center=(200,40),resample=Image.BICUBIC); l.alpha_composite(sub)
    arte(l,"sello_cera",(318,92,52,52)); T(l,(344,119),"3",LIL(26),"texto_1","mm")
    return l
def conc_B(estado):
    cv=Image.new("RGBA",(400,380)); big=Image.new("RGBA",(1920,1080)); boton(big,estado=estado); return big.crop((1600,70,2000,450))
def conc_C(estado):
    l=Image.new("RGBA",(400,380)); sc={"reposo":1,"atencion":1.08,"presionado":0.92}[estado]
    piece(l,"boton_rayos",(20,0,360,360),1.0,rot=0 if estado!="atencion" else 15,boost=1.0 if estado=="reposo" else 1.8)
    s=int(220*sc); arte(l,"sello_cera",(200-s//2,180-s//2,s,s)); arte(l,"moneda_nota",(200-int(70*sc),180-int(70*sc),int(140*sc),int(140*sc)))
    piece(l,"cinta_roja",(80,272,240,52)); T(l,(200,298),"OFERTAS",LIL(30),"texto_1","mm",stroke=2,sfill="#4A0A10")
    piece(l,"chip_tiempo",(150,330,100,34)); T(l,(200,347),"35:10",FR(19,"SemiBold"),"texto_1","mm")
    piece(l,"chip_oro_lleno",(290,70,46,46)); T(l,(313,94),"3",LIL(26),"oscuro","mm"); return l
def conc_D(estado):
    l=Image.new("RGBA",(400,380)); sx,sy={"reposo":(1,1),"atencion":(1.1,0.88),"presionado":(0.94,0.94)}[estado]
    w,h=int(210*sx),int(190*sy); arte(l,"caja_notas",(200-w//2,270-h,w,h))
    if estado=="atencion":
        for (x,y,r,s) in ((120,30,-20,70),(230,10,15,60),(290,70,25,50)): arte(l,"corchea",(x,y,s,s),rot=r)
    piece(l,"cinta_verde",(80,272,240,52)); T(l,(200,298),"OFERTAS",LIL(30),"texto_1","mm",stroke=2,sfill="#14361A")
    piece(l,"chip_tiempo",(150,330,100,34)); T(l,(200,347),"35:10",FR(19,"SemiBold"),"texto_1","mm")
    arte(l,"sello_cera",(300,70,52,52)); T(l,(326,97),"3",LIL(26),"texto_1","mm"); return l
def conceptos():
    W,H=2400,1640; cv=Image.new("RGBA",(W,H),C("hud")); d=ImageDraw.Draw(cv)
    T(cv,(80,70),"OFERTAS v2 · 4 conceptos de botón",LIL(60),"texto_1","lm")
    T(cv,(80,124),"Cada uno: reposo · atención · presionado. Fondo: captura real del lobby. Elegido: B.",FR(28,"Medium"),"texto_2","lm")
    cols=[("A","Letrero colgante",conc_A,["Reposo: balanceo ±4° / 2,4 s Sine InOut","Atención: asoma el regalo (Back Out 0,4 s)","Tiempo: etiqueta colgada debajo","Contador: sello de cera","Presionado: escala 0,94 · 0,08 s"]),
          ("B","Cofre del ritmo",conc_B,["Reposo: rebote al pulso de la música (BPM)","Atención: tapa entreabierta + rayos + halo","Tiempo: cinta OFERTAS + chip (oro < 1 h)","Contador: sello de cera rojo","Presionado: disco oscuro, escala 0,92"]),
          ("C","Medallón de cera",conc_C,["Reposo: rayos giran 1 vuelta / 20 s","Atención: golpe de sello de 1,08 a 1 Back","Tiempo: chip bajo la cinta","Contador: ficha dorada","Presionado: escala 0,92"]),
          ("D","Caja musical",conc_D,["Reposo: aplastar/estirar al pulso","Atención: salen corcheas en arco","Tiempo: chip bajo la cinta","Contador: sello de cera","Presionado: escala 0,94"])]
    bgsrc=mundo()
    for i,(k,nm,fn,spec) in enumerate(cols):
        x0=60+i*585; sel=k=="B"
        piece(cv,"hud_panel",(x0,170,560,1430)) 
        if sel: d.rounded_rectangle((x0-4,166,x0+564,1604),26,outline=C("oro"),width=5)
        T(cv,(x0+30,222),f"{k} · {nm}",LIL(40),"oro" if sel else "texto_1","lm")
        if sel: piece(cv,"chip_oro_lleno",(x0+400,198,140,48)); T(cv,(x0+470,222),"ELEGIDO",FR(22,"Bold"),"oscuro","mm")
        for j,est in enumerate(("reposo","atencion","presionado")):
            if j==0: fx,fy,tw,th=x0+20,270,520,470
            else: fx,fy,tw,th=x0+20+(j-1)*270,790,250,235
            tile=bgsrc.crop((1400,90,1920,560)).resize((tw,th)).convert("RGBA")
            g=fn(est).resize((int(tw*0.98),int(tw*0.98*380/400)),Image.LANCZOS); tile.alpha_composite(g,((tw-g.width)//2,(th-g.height)//2))
            m=Image.new("L",tile.size,0); ImageDraw.Draw(m).rounded_rectangle((0,0,tw-1,th-1),18,fill=255)
            cv.paste(tile,(fx,fy),m); T(cv,(fx+tw//2,fy+th+20),["Reposo","Atención","Presionado"][j],FR(22,"SemiBold"),"texto_2","mm")
        yy=1090
        for s in spec: T(cv,(x0+30,yy),"• "+s,FR(22,"Medium"),"texto_1","lm",maxw=500); yy+=40
        if sel:
            just=["Por qué gana: el cofre = recompensa/botín,","se entiende sin leer y a tamaño pulgar.","Silueta redonda única: no choca con los","botones cuadrados de Roblox ni con JUGAR.","El rebote al pulso lo une al juego de ritmo.","Su luz dorada es el único brillo del HUD."]
            yy+=20
            for s in just: T(cv,(x0+30,yy),s,FR(22,"SemiBold"),"#F6D58A","lm",maxw=510); yy+=36
        else:
            nota={"A":"Bonito pero lee como menú/letrero; poco 'premio'.","C":"Elegante pero abstracto; el niño no sabe qué hay.","D":"Divertido pero la caja se confunde con la tienda."}[k]
            yy+=20; T(cv,(x0+30,yy),nota,FR(21,"Medium"),"texto_3","lm",maxw=510)
    cv.convert("RGB").save(f"{MO}/01_conceptos_boton.png"); print("01")
if __name__=="__main__" and "conceptos" in sys.argv: conceptos()
def telefono():
    W=2376; cv=mundo(W); boton(cv,W=W); cv.convert("RGB").save(f"{MO}/07a_telefono_hud_2376.png")
    cv=pantalla(W); cv.convert("RGB").save(f"{MO}/07b_telefono_pantalla_2376.png"); print("07")
def storyboard():
    full=pantalla(); base=mundo(); 
    def morph(t):  # t 0..1 de escala desde el botón
        cv=base.copy(); v=Image.new("RGBA",cv.size,(8,5,3,int(150*t))); cv.alpha_composite(v)
        s=0.12+0.88*t; w,h=int(1920*s),int(1080*s); cxp=1796+(960-1796)*t; cyp=270+(540-270)*t
        im=full.resize((w,h),Image.LANCZOS); cv.alpha_composite(fade(im,min(1,t*1.6)),(int(cxp-w/2),int(cyp-h/2))); return cv
    def step(**kw):
        return pantalla(**kw)
    frames=[("0,00 s · toque","Cofre se hunde 0,92 (0,08 s Quad Out)",(lambda: (lambda c:(boton(c,estado="presionado"),c)[1])(mundo()))),
            ("0,08 s · morph","Pantalla crece desde el cofre, 0,35 s Quint Out; blur 0 a 18",lambda: morph(0.35)),
            ("0,43 s · escenario","Velo + viga; foco entra 0,2 s",lambda: step(fase=0.5,item_pop=0.0001,stamp_slam=0,cards=0,titulo_y=-260)),
            ("0,55 s · letrero","OFERTAS cae y se balancea, 0,5 s Back Out",lambda: step(fase=1,item_pop=0.0001,stamp_slam=0,cards=0,titulo_y=-40)),
            ("0,70 s · héroe","Item 0,3 a 1,08 a 1, sube 60 px, 0,45 s Back Out",lambda: step(item_pop=0.75,stamp_slam=0,cards=0)),
            ("0,95 s · sello","Sello golpea 1,6 a 1 y gira, 0,22 s Back Out",lambda: step(stamp_slam=1.35,cards=0)),
            ("1,05 s · tarjetas","Arco, ticket y vitrina: +0,08 s c/u, 0,32 s Quint Out",lambda: step(cards=0.55)),
            ("1,40 s · repisa","Objetos saltan 0,05 s c/u; etiquetas Elastic 1,2 s",lambda: step(cards=1.0)),
            ("compra · 0,0 s","Toque R$ 59: prompt de Roblox (no lo tapamos)",lambda: step(cards=1.0)),
            ("compra · +0,3 s","Revelación: velo, haz, rayos giran, monedas salen",lambda: revelacion()),
            ("cerrar","Héroe queda con sello COMPRADO; X o fuera: 0,22 s",lambda: step(cards=1.0,comprado=True)),
            ("reducir movimiento","Todo aparece sin tween (ajuste del jugador)",lambda: step(cards=1.0))]
    cols=4; tw,th=560,315; W=cols*(tw+30)+60; H=140+3*(th+110)
    sh=Image.new("RGBA",(W,H),C("hud")); T(sh,(60,70),"OFERTAS v2 · Storyboard de movimiento (abrir · héroe · tarjetas · compra)",LIL(48),"texto_1","lm")
    for i,(t,desc,fn) in enumerate(frames):
        x=60+(i%cols)*(tw+30); y=140+(i//cols)*(th+110); im=fn().convert("RGBA").resize((tw,th),Image.LANCZOS)
        m=Image.new("L",im.size,0); ImageDraw.Draw(m).rounded_rectangle((0,0,tw-1,th-1),14,fill=255); sh.paste(im,(x,y),m)
        piece(sh,"chip_oro_lleno",(x+10,y+10,40,40)); T(sh,(x+30,y+30),str(i+1),LIL(24),"oscuro","mm")
        T(sh,(x,y+th+28),t,LIL(28),"oro","lm"); T(sh,(x,y+th+64),desc,FR(21,"Medium"),"texto_1","lm",maxw=tw)
    sh.convert("RGB").save(f"{MO}/08_storyboard_movimiento.png"); print("08")
def hoja_piezas():
    own=[k for k,v in IDX.items() if not v['uso'].startswith('Compartida')]
    artes=sorted(os.listdir(f"{OR}/arte")); n=len(own)+len(artes); cols=8; cw=260; rows=(n+cols-1)//cols
    sh=Image.new("RGBA",(cols*cw+40,rows*(cw+40)+120),(48,58,46,255)); T(sh,(30,56),"OFERTAS v2 · piezas ui_png/ y arte/ (PNG originales)",LIL(44),"texto_1","lm")
    for i,nm in enumerate(own+artes):
        p=f"{OR}/{IDX[nm]['archivo']}" if nm in IDX else f"{OR}/arte/{nm}"
        im=Image.open(p).convert("RGBA"); im.thumbnail((cw-30,cw-50)); x=20+(i%cols)*cw; y=110+(i//cols)*(cw+40)
        sh.alpha_composite(im,(x+(cw-im.width)//2,y+(cw-40-im.height)//2)); T(sh,(x+cw//2,y+cw-10),nm.replace(".png",""),FR(17,"SemiBold"),"texto_1","mm",maxw=cw-10)
    sh.convert("RGB").save(f"{MO}/09_hoja_piezas_y_arte.png"); print("09")
def antes_despues():
    v1=Image.open(f"{V1}/mockups/"+sorted([f for f in os.listdir(f"{V1}/mockups") if f.endswith('.png')])[0]).convert("RGBA").resize((960,540))
    a=mundo(); boton(a); b=pantalla()
    sh=Image.new("RGBA",(2000,1240),C("hud")); T(sh,(40,60),"Antes (v1: panel lateral)  →  Ahora (v2: botón cofre + pantalla propia)",LIL(46),"texto_1","lm")
    sh.alpha_composite(v1,(20,120)); sh.alpha_composite(a.resize((960,540)),(1020,120)); sh.alpha_composite(b.resize((1960,0) if False else (960,540)),(1020,680))
    T(sh,(500,700),"v1: bloque tipo formulario/lista",FR(30,"SemiBold"),"texto_3","mm"); T(sh,(500,750),"v2: un objeto-premio en el HUD →",FR(30,"SemiBold"),"oro","mm"); T(sh,(500,800),"escenario con foco, sello, tarjetas y repisa",FR(30,"SemiBold"),"oro","mm")
    sh.convert("RGB").save(f"{MO}/10_antes_despues.png"); print("10")
if __name__=="__main__" and "resto" in sys.argv: conceptos(); telefono(); storyboard(); hoja_piezas(); antes_despues()
