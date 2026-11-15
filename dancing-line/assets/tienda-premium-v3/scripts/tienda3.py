# TIENDA PREMIUM v3: escaparate ilustrado. Cada página se dibuja Y se graba (elementos -> Luau).
import os,sys,json
os.environ["V3_ROOT"]="/workspace/tienda-premium-v3"
sys.path.insert(0,"/workspace/ui-v3-arte")
import motor as Mo
from motor import *
R3="/workspace/tienda-premium-v3"; MO=f"{R3}/mockups"
ARTE={"pack_premium":560,"insignia_vip":420,"pocion_naranja":420,"pocion_turquesa":440,"pocion_morada":480,"corona_diamante":400,"alas_oro":420,
 "linea_nebulosa":420,"aura_dorada":400,"halo":400,"capa_real":420,"gafas_estrella":400,"estela_notas":420,"busto_corona":600,"placa_titulo":720,
 "estandarte_morado":760,"pedestal":900,"estante":1500,"cartel":900,"sello_cera":300,"bolsa_notas":420,"cofre_abierto":480,"gema":480,"monton_monedas":420,
 "candado":220,"moneda_nota":200,"peana":300,"avatar":400,"tarima":10}
# ------------------------------------------------- datos (de la Tienda Premium v2)
D=dict(
 ofertas=[dict(id="PackPremium",nombre="PACK PREMIUM",desc="Línea Nebulosa, Alas de oro, Corona de diamante y el título Superestrella",precio=499,gamepassId=0,tuyo=False,
               contenido=[("linea_nebulosa","Línea"),("alas_oro","Alas"),("corona_diamante","Corona"),("estandarte_morado","Título")]),
          dict(id="VIP",nombre="VIP",desc="+50 % de notas para siempre",desc2="Título VIP y nombre dorado en la plaza",precio=299,gamepassId=0,tuyo=False)],
 potenciadores=[dict(id="Notas2x15",mult="x2",nombre="Notas x2",desc="Doble de notas",dur="15 min",precio=25,estado="comprar",arte="pocion_naranja"),
                dict(id="Notas2x60",mult="x2",nombre="Notas x2",desc="Doble de notas",dur="1 hora",precio=75,estado="activo",restante="42:10",arte="pocion_turquesa"),
                dict(id="Notas3x30",mult="x3",nombre="Notas x3",desc="Triple de notas",dur="30 min",precio=99,estado="comprar",arte="pocion_morada")],
 accesorios=[dict(id="CoronaDiamante",nombre="Corona de diamante",arte="corona_diamante",estado="equipado"),
             dict(id="AlasOro",nombre="Alas de oro",arte="alas_oro",estado="tuyo"),dict(id="LineaNebulosa",nombre="Línea Nebulosa",arte="linea_nebulosa",estado="tuyo"),
             dict(id="AuraDorada",nombre="Aura dorada",arte="aura_dorada",estado="precio",precio=149),dict(id="Halo",nombre="Halo de luz",arte="halo",estado="precio",precio=99),
             dict(id="CapaReal",nombre="Capa real",arte="capa_real",estado="precio",precio=199),dict(id="GafasEstrella",nombre="Gafas estrella",arte="gafas_estrella",estado="precio",precio=79),
             dict(id="EstelaNotas",nombre="Estela de notas",arte="estela_notas",estado="bloqueado",req="Nivel 20")],
 titulos=[dict(id="Superestrella",nombre="Superestrella",estado="equipado"),dict(id="VIP",nombre="VIP",estado="tuyo"),dict(id="MaestroRitmo",nombre="Maestro del Ritmo",estado="tuyo"),
          dict(id="ReyBosque",nombre="Rey del Bosque",estado="precio",precio=49),dict(id="NotaPerfecta",nombre="Nota Perfecta",estado="precio",precio=49),
          dict(id="Imparable",nombre="Imparable",estado="precio",precio=79),dict(id="Leyenda",nombre="Leyenda",estado="precio",precio=149),dict(id="Explorador",nombre="Explorador",estado="bloqueado",req="10 niveles")],
 notas=[dict(id="Notas500",cantidad="500",bonus=None,arte="monton_monedas",precio=49,cinta=None),dict(id="Notas1200",cantidad="1 200",bonus="+10 %",arte="bolsa_notas",precio=99,cinta="MÁS POPULAR"),
        dict(id="Notas3000",cantidad="3 000",bonus="+20 %",arte="cofre_abierto",precio=199,cinta=None),dict(id="Notas7500",cantidad="7 500",bonus="+35 %",arte="gema",precio=399,cinta="MEJOR VALOR")],
 saldo="13 267", multiplicador="x1.5")
PESTANAS=[("Destacado","insignia_vip"),("Potenciadores","pocion_naranja"),("Accesorios","corona_diamante"),("Títulos","estandarte_morado"),("Notas","bolsa_notas")]
L=dict(CARTEL=(960,0,440), CERRAR=(1772,72,104,104), SALDO=(1440,88,300,72), CUERDA_X=146, TAB_Y0=176, TAB_DY=152, TAB_D=112)
# ------------------------------------------------- marco común
def marco(cv,sel,W=1920):
    ox=(W-1920)//2
    viga(cv,W)
    # cuerda vertical con discos (pestañas)
    x=L["CUERDA_X"]+ox; hilo(cv,(x,56),(x,L["TAB_Y0"]+4*L["TAB_DY"]+40),4,"#C9A46A")
    for i,(nm,a) in enumerate(PESTANAS):
        d=L["TAB_D"]; y=L["TAB_Y0"]+i*L["TAB_DY"]; s=nm==sel
        if s: piece(cv,"boton_disco_sel",(x-d/2-40,y-40,d+80,d+80),id=f"Pestana_{nm}",anim="pop")
        else: piece(cv,"boton_disco",(x-d/2,y,d,d),id=f"Pestana_{nm}")
        arte(cv,a,(x-d*0.36,y+d*0.14,d*0.72,d*0.72),anchor="center",dark=1.0 if s else 0.72)
        T(cv,(x,y+d+16),nm,FR(21,"Bold"),"oro_claro" if s else "texto_2","mm",shadow=2)
    cartel_titulo(cv,960+ox,"TIENDA PREMIUM",L["CARTEL"][2],0,44)
    cerrar(cv,(L["CERRAR"][0]+ox,)+L["CERRAR"][1:]); saldo(cv,(L["SALDO"][0]+ox,)+L["SALDO"][1:],D["saldo"])
# ------------------------------------------------- páginas
def destacado(cv,ox=0,tuyo=False):
    P,V=D["ofertas"]
    escenario(cv,800+ox,60,700); motas(cv,(560+ox,200,1060+ox,700))
    arte(cv,"pedestal",(490+ox,630,620,304)); piece(cv,"charco_luz",(580+ox,640,440,110),0.9)
    arte(cv,"pack_premium",(530+ox,290,540,400),id="Heroe_PackPremium",anim="pop")
    destellos(cv,[(530+ox,360,40),(1040+ox,330,30),(1060+ox,560,24),(560+ox,580,22)])
    if tuyo: tinta(cv,(1050+ox,420),"TUYO","verde",190,-14)
    else: sello(cv,(1060+ox,410),"4 EN 1","PACK",170,12)
    cinta(cv,(490+ox,762,620,82),P["nombre"],"cinta_morada",46)
    for i,(a,lbl) in enumerate(P["contenido"]):
        xx=496+ox+i*152; piece(cv,"chip_neutro",(xx,852,146,46)); arte(cv,a,(xx+2,846,54,54),anchor="center"); T(cv,(xx+60,875),lbl,FR(17,"SemiBold"),"texto_1","lm",maxw=82)
    if tuyo: boton(cv,(650+ox,914,300,100),"Equipado",tipo="secundario",id="Comprar_PackPremium",icono="check")
    else: boton(cv,(650+ox,914,300,100),precio=P["precio"],id="Comprar_PackPremium",anim="pop")
    # VIP: segundo pedestal, luz más suave (secundario)
    piece(cv,"boton_halo",(1300+ox,200,420,420),0.55)
    arte(cv,"pedestal",(1310+ox,600,400,196))
    arte(cv,"insignia_vip",(1370+ox,250,280,370),id="Heroe_VIP",anim="pop")
    if tuyo: tinta(cv,(1640+ox,300),"TUYO","verde",150,-12)
    else: sello(cv,(1655+ox,300),"+50 %","NOTAS",140,-10)
    cinta(cv,(1300+ox,770,420,70),"PASE VIP","cinta_oro",36)
    T(cv,(1510+ox,862),V["desc"],FR(24,"SemiBold"),"#F6D58A","mm",shadow=2)
    T(cv,(1510+ox,894),V["desc2"],FR(19,"Medium"),"texto_2","mm")
    if tuyo: boton(cv,(1390+ox,926,240,84),"Activo",tipo="secundario",id="Comprar_VIP",icono="check")
    else: boton(cv,(1390+ox,926,240,84),precio=V["precio"],tipo="secundario",id="Comprar_VIP",size=36)
def potenciadores(cv,ox=0):
    # medidor de multiplicador (tablón colgado de la viga)
    hilo(cv,(330+ox,56),(330+ox,196),3,"#C9A46A"); hilo(cv,(600+ox,56),(600+ox,196),3,"#C9A46A")
    piece(cv,"tablon",(280+ox,190,370,120))
    T(cv,(465+ox,226),"Tus notas ahora",FR(22,"SemiBold"),"texto_2","mm"); T(cv,(465+ox,272),D["multiplicador"],LIL(52),"oro_claro","mm",stroke=3,sfill="#2A1608",id="Multiplicador")
    items=D["potenciadores"]; xs=[560,1060,1560]; hs=[290,330,420]
    escenario(cv,1560+ox,60,640)
    arte(cv,"estante",(300+ox,610,1520,270))
    surf=690
    for i,(it,x,h) in enumerate(zip(items,xs,hs)):
        x+=ox
        if it["estado"]=="activo": piece(cv,"boton_halo",(x-210,surf-h-80,420,420),0.85)
        arte(cv,it["arte"],(x-h*0.42,surf-h,h*0.84,h),id=f"Arte_{it['id']}",anim="caer")
        sello(cv,(x+h*0.34,surf-h*0.82),it["mult"],"",110 if i<2 else 130,10)
    for i,(it,x) in enumerate(zip(items,xs)):
        x+=ox; etiqueta(cv,x,770,it["dur"],it["desc"],"precio",(-4,3,-2)[i],180,150,id=f"Etiqueta_{it['id']}")
        if it["estado"]=="activo":
            cinta(cv,(x-150,950,300,64),f"ACTIVO · {it['restante']}","cinta_verde",30,id=f"Comprar_{it['id']}")
        else:
            boton(cv,(x-140,940,280,96),precio=it["precio"],tipo="primario" if i==2 else "secundario",size=44 if i==2 else 40,id=f"Comprar_{it['id']}")
def accesorios(cv,ox=0):
    eq=D["accesorios"][0]
    escenario(cv,640+ox,40,620); motas(cv,(420+ox,160,860+ox,680))
    piece(cv,"tarima",(380+ox,700,520,134))
    arte(cv,"busto_corona",(450+ox,250,380,510),id="Arte_Equipado",anim="pop")
    arte(cv,"placa_titulo",(400+ox,820,480,160))
    T(cv,(640+ox,898),eq["nombre"],LIL(34),"#3A2414","mm",maxw=380,id="Nombre_Equipado")
    cinta(cv,(530+ox,966,220,56),"EQUIPADA","cinta_verde",26)
    rows=[(D["accesorios"][1:5],540,[1060,1260,1460,1660]),(D["accesorios"][5:8],880,[1110,1360,1610])]
    for ri,(its,surf,xs) in enumerate(rows):
        arte(cv,"estante",(950+ox,surf-80,900,160))
        for k,(it,x) in enumerate(zip(its,xs)):
            x+=ox; h=160; bloq=it["estado"]=="bloqueado"
            arte(cv,it["arte"],(x-90,surf-h-6,180,h),dark=0.35 if bloq else 1.0,id=f"Arte_{it['id']}",anim="caer")
            if bloq: arte(cv,"candado",(x-34,surf-120,68,74),anchor="center")
            l1={"tuyo":"TUYO","precio":None,"bloqueado":it.get("req")}.get(it["estado"])
            ty=surf+26
            if it["estado"]=="precio":
                def tg(l,mx,my,it=it):
                    piece(l,"etiqueta_precio",(mx,my,160,140)); robux(l,(mx+80,my+82),it["precio"],26,"#3A2414"); T(l,(mx+80,my+112),it["nombre"],FR(15,"Bold"),"#7A5432","mm",maxw=128)
                group(cv,(x-80,ty,160,140),(-3,2,-2,3)[k],tg,id=f"Comprar_{it['id']}",anim="balanceo")
            else:
                etiqueta(cv,x,ty,l1,it["nombre"],"precio",(-3,2,-2,3)[k],160,140,col1="verde" if it["estado"]=="tuyo" else "#3A2414",id=f"Comprar_{it['id']}")
def titulos(cv,ox=0):
    eq=D["titulos"][0]
    escenario(cv,540+ox,40,640)
    arte(cv,"estandarte_morado",(310+ox,40,460,760),id="Estandarte",anim="caer")
    T(cv,(540+ox,330),"TÍTULO EQUIPADO",FR(20,"Bold"),"#E7C6FF","mm")
    gold(cv,(540+ox,400),"Superestrella",50,4,id="Nombre_TituloEquipado"); destellos(cv,[(355+ox,382,34),(695+ox,382,34),(520+ox,450,22)])
    T(cv,(540+ox,480),"aparece sobre tu nombre",FR(20,"Medium"),"#D9C6EA","mm")
    arte(cv,"avatar",(470+ox,560,140,200),id="Vista_Avatar")
    T(cv,(540+ox,522),"Superestrella",LIL(20),"oro_claro","mm",stroke=2,sfill="#1A120D",id="Vista_Titulo"); T(cv,(540+ox,550),"Atheus",LIL(26),"texto_1","mm",stroke=3,sfill="#1A120D")
    cinta(cv,(430+ox,830,220,56),"EQUIPADO","cinta_verde",26)
    cols=[1060,1480]; ys=[330,500,670,840]
    for i,it in enumerate(D["titulos"][1:]):
        c=i%2; r=i//2; x=cols[c]+ox; y=ys[r]+(70 if c else 0); bloq=it["estado"]=="bloqueado"
        hilo(cv,(x-70,y-24),(x,y-58),2,"#2A1A10"); hilo(cv,(x+70,y-24),(x,y-58),2,"#2A1A10"); piece(cv,"mota",(x-6,y-64,12,12))
        arte(cv,"placa_titulo",(x-180,y-30,360,120),dark=0.6 if bloq else 1.0,rot=(-2,1.5,-1,2,-1.5,1,-2)[i],id=f"Placa_{it['id']}",anim="balanceo")
        T(cv,(x,y+30),it["nombre"],LIL(30),"#3A2414" if not bloq else "#5A4434","mm",maxw=280)
        if bloq: arte(cv,"candado",(x+140,y-10,56,62),anchor="center"); T(cv,(x,y+104),"Se desbloquea: "+it["req"],FR(19,"SemiBold"),"texto_3","mm",id=f"Comprar_{it['id']}")
        elif it["estado"]=="tuyo": boton(cv,(x-90,y+82,180,58),texto="Equipar",tipo="secundario",size=26,id=f"Comprar_{it['id']}")
        else: boton(cv,(x-90,y+82,180,58),precio=it["precio"],tipo="secundario",size=28,id=f"Comprar_{it['id']}")
def notas(cv,ox=0):
    its=D["notas"]; xs=[470,830,1220,1640]; pw=[300,340,380,440]; ptop=[720,690,650,600]; ah=[170,230,270,300]
    escenario(cv,1640+ox,40,620); motas(cv,(1400+ox,140,1880+ox,640))
    for i,(it,x,w,pt,h) in enumerate(zip(its,xs,pw,ptop,ah)):
        x+=ox; arte(cv,"pedestal",(x-w/2,pt-w*0.08,w,w*0.49))
        arte(cv,it["arte"],(x-h*0.62,pt-h+w*0.06,h*1.24,h),id=f"Arte_{it['id']}",anim="pop")
        if it["bonus"]: sello(cv,(x+w*0.36,pt-h*0.9),it["bonus"],"EXTRA",100+i*12,10)
        if it["cinta"]: cinta(cv,(x-w*0.55,pt-h-64,w*1.1,56),it["cinta"],"cinta_oro" if i==3 else "cinta_verde",26)
        yy=pt+w*0.49-w*0.08+18
        NOTA(cv,x-70,yy+6,36,"oro"); T(cv,(x-26,yy+24),it["cantidad"],LIL(46),"texto_1","lm",stroke=3,sfill="#1A120D",shadow=2)
        boton(cv,(x-130,1080-150,260,96),precio=it["precio"],tipo="primario" if i==3 else "secundario",size=44 if i==3 else 40,id=f"Comprar_{it['id']}")
PAGINAS={"Destacado":destacado,"Potenciadores":potenciadores,"Accesorios":accesorios,"Títulos":titulos,"Notas":notas}
def pantalla(nombre,W=1920,grabar=False,**kw):
    cv=fondo(W,12,0.82 if nombre in ("Títulos","Accesorios") else 0.55); ox=(W-1920)//2
    if grabar: Mo.OFF[0]=ox; empezar()
    PAGINAS[nombre](cv,ox,**kw); el=terminar() if grabar else None
    if grabar: empezar()
    marco(cv,nombre,W); mel=terminar() if grabar else None
    Mo.OFF[0]=0
    return cv,el,mel
def revelacion(W=1920):
    cv=fondo(W,14); ox=(W-1920)//2; cv.alpha_composite(Image.new("RGBA",cv.size,(8,5,3,120)))
    piece(cv,"haz",(750+ox,0,420,1080),0.9); escenario(cv,960+ox,-120,900)
    piece(cv,"boton_halo",(610+ox,130,700,700),1.0,boost=1.3)
    rng=random.Random(9)
    for i in range(16):
        a=rng.uniform(0,2*math.pi); d=rng.uniform(280,480); s=rng.randint(40,80)
        arte(cv,"gema" if i%4==0 else "moneda_nota",(int(960+ox+math.cos(a)*d-s/2),int(470+math.sin(a)*d*0.75-s/2),s,s),rot=rng.uniform(-40,40),anchor="center")
    destellos(cv,[(960+ox+math.cos(i)*380,460+math.sin(i*1.7)*300,rng.choice((20,28,36))) for i in range(16)])
    arte(cv,"pack_premium",(680+ox,190,560,520))
    cinta(cv,(620+ox,722,680,96),"¡ES TUYO!","cinta_oro",58)
    T(cv,(960+ox,856),"Pack Premium: 4 objetos añadidos a tu colección",FR(30,"SemiBold"),"#F6D58A","mm",shadow=2)
    T(cv,(960+ox,898),"Gracias por apoyar el juego",FR(22,"Medium"),"texto_2","mm")
    boton(cv,(800+ox,936,320,84),"Equipar ahora",tipo="primario",size=36,id="EquiparAhora")
    return cv
if __name__=="__main__":
    if "arte" in sys.argv: post_arte(list(ARTE.keys())[:-1],ARTE); sys.exit()
    N=[("01_destacado","Destacado",{}),("02_potenciadores","Potenciadores",{}),("03_accesorios","Accesorios",{}),("04_titulos","Títulos",{}),("05_notas","Notas",{}),("01b_destacado_tuyo","Destacado",{"tuyo":True})]
    for f,n,kw in N: guardar(pantalla(n,**kw)[0],f"{MO}/{f}.png")
    guardar(revelacion(),f"{MO}/06_revelacion_compra.png")
