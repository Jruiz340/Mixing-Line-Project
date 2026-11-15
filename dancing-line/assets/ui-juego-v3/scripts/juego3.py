# UI DEL JUEGO v3: HUD + menús como escenario ilustrado. Cada pantalla se dibuja Y se graba (elementos -> Luau).
import os,sys,json
os.environ["V3_ROOT"]="/workspace/ui-juego-v3"
sys.path.insert(0,"/workspace/ui-v3-arte")
import motor as Mo
from motor import *
import escena as ES          # botón "Cofre del ritmo" de OFERTAS v2 (se dibuja tal cual, no se toca)
R3="/workspace/ui-juego-v3"; MO=f"{R3}/mockups"
ARTE={"trofeo":420,"podio":1100,"medalla_oro":300,"medalla_plata":300,"medalla_bronce":300,"fogata":360,"herramientas":300,"puesto":360,"avatar":520,
 "diorama_primavera":900,"diorama_ambar":420,"diorama_escarcha":420,"diorama_fragua":420,"vitrina_tapada":560,"banco_trabajo":900,"candado":220,"emblema_jugar":300,
 "gema":300,"busto":300,"pedestal":900,"corona_diamante":300,"sello_cera":300,"cartel":900,"estante":1500,"moneda_nota":200,"tarima":10}
# ------------------------------------------------- datos de ejemplo (de ui-juego v2)
D=dict(
 jugador=dict(nombre="Atheus",titulo="Perfeccionista",notas="13 267",vidas=10),
 menu=[("Tienda","puesto"),("Premium","gema"),("Logros","trofeo"),("Récords","medalla_oro"),("Comunidad","fogata"),("Perfil","avatar")],
 creador=[("Editor","editor"),("Revisar","revisar"),("Mapear","mapear"),("Dueño","dueno")],
 niveles=[dict(id="PrimeraLuz",n="01",nombre="Primera Luz",zona="Nivel 1 · Montañas y primavera",desc="Del lago al amanecer, por las mesetas del valle",dif=1,dur="1:55",bpm="105 BPM",progreso=100,coronas="10 / 10",arte="diorama_primavera",estado="Completado",record="Atheus · 30 ms"),
          dict(id="RutaAmbar",n="02",nombre="Ruta de Ámbar",zona="Nivel 2 · Otoño",desc="",dif=2,dur="2:10",bpm="112 BPM",progreso=100,coronas="10 / 10",arte="diorama_ambar",estado="Completado"),
          dict(id="SendaEscarcha",n="03",nombre="Senda de Escarcha",zona="Nivel 3 · Invierno",desc="",dif=3,dur="2:20",bpm="118 BPM",progreso=100,coronas="10 / 10",arte="diorama_escarcha",estado="Completado"),
          dict(id="LaFragua",n="04",nombre="La Fragua",zona="Nivel 4 · Volcán",desc="",dif=4,dur="2:35",bpm="126 BPM",progreso=100,coronas="10 / 10",arte="diorama_fragua",estado="Completado")],
 records=[("Atheus","30 ms"),("masacradordetrolos","36 ms"),("Atheus","41 ms")],
 editor=[dict(id="n1",nombre="Nivel nuevo",fecha="13/11/2026 · 16:48"),dict(id="n2",nombre="si",fecha="13/11/2026 · 00:47"),dict(id="n3",nombre="Nivel nuevo",fecha="12/11/2026 · 19:05")],
 perfil=dict(partidas="239",completadas="81",caidas="158",coronas="18",notas="8 819",logros="16/17",racha="1",fama="306",niveles="6 de 7",diamantes="40",guia="Guía de giros",musica="70 %"),
)
TABS=[("Niveles","niveles"),("Comunidad","comunidad"),("Récords","records"),("Perfil","perfil"),("Editor","editor")]
DARK="#3A2414"
# ------------------------------------------------- HUD
def boton_objeto(cv,x,y,d,nombre,arte_n,sel=False,ico=None):
    if sel: piece(cv,"boton_disco_sel",(x-36,y-36,d+72,d+72),id=f"Boton_{nombre}")
    else: piece(cv,"boton_disco",(x,y,d,d),id=f"Boton_{nombre}")
    if arte_n: arte(cv,arte_n,(x+d*0.14,y+d*0.12,d*0.72,d*0.72),anchor="center")
    if ico: icon(cv,ico,(x+d*0.28,y+d*0.28,d*0.44,d*0.44),"texto_1")
    T(cv,(x+d/2,y+d+18),nombre,FR(21,"Bold"),"oro_claro" if sel else "texto_1","mm",stroke=3,sfill="#120C08")
def tarjeta_jugador(cv):
    def g(l,mx,my):
        piece(l,"tablon",(mx+70,my+22,380,112))
        T(l,(mx+170,my+64),D["jugador"]["nombre"],LIL(38),"texto_1","lm",stroke=3,sfill="#1A0F08",id="Jugador_Nombre")
        piece(l,"cinta_morada",(mx+150,my+96,260,44)); T(l,(mx+280,my+118),D["jugador"]["titulo"].upper(),LIL(20),"texto_1","mm",stroke=2,sfill="#2A0F44",id="Jugador_Titulo")
        piece(l,"boton_disco",(mx,my,150,150)); arte(l,"avatar",(mx+30,my+22,90,106),anchor="center",id="Jugador_Avatar")
    group(cv,(30,28,460,160),0,g,id="TarjetaJugador",anim="caer")
    piece(cv,"hud_pildora",(40,204,270,66)); NOTA(cv,62,221,32,"oro"); T(cv,(106,238),D["jugador"]["notas"],LIL(36),"texto_1","lm",id="Saldo")
    piece(cv,"chip_oro_lleno",(250,214,48,48),id="MasNotas"); icon(cv,"mas",(260,224,28,28),"oscuro")
    piece(cv,"hud_pildora",(322,204,150,66)); icon(cv,"corazon",(342,222,30,30),"#E2504F"); T(cv,(384,238),str(D["jugador"]["vidas"]),LIL(36),"texto_1","lm",id="Vidas")
def hud_izq(cv,creador=False):
    tarjeta_jugador(cv)
    for i,(n,a) in enumerate(D["menu"]):
        c=i%2; r=i//2; boton_objeto(cv,48+c*176,300+r*172,120,n,a)
    # Creador: tablón con herramientas
    piece(cv,"tablon",(40,820,320,92),id="Boton_Creador"); arte(cv,"herramientas",(56,812,100,100),anchor="center",rot=8)
    T(cv,(170,866),"Creador",LIL(34),"texto_1","lm",stroke=3,sfill="#1A0F08"); icon(cv,"chevron_der" if not creador else "chevron_izq",(312,850,32,32),"texto_2",id="Creador_Flecha")
def bandeja(cv):
    hilo(cv,(360,866),(400,780),4,"#C9A46A")
    piece(cv,"tablon",(388,676,560,152),id="Bandeja_Creador",anim="caer")
    for i,(n,ic) in enumerate(D["creador"]):
        x=420+i*128; boton_objeto(cv,x,692,92,n,None,ico=ic)
def hud_centro(cv,oc=0):
    piece(cv,"hud_pildora",(700+oc,28,520,64)); T(cv,(960+oc,61),"Explora el parque o toca JUGAR",FR(24,"SemiBold"),"texto_1","mm",id="Pista")
    # JUGAR: héroe del HUD
    piece(cv,"rayos_heroe",(760+oc,760,400,400),0.35,anim="girar"); piece(cv,"boton_halo",(700+oc,800,520,300),0.45)
    piece(cv,"boton_primario",(690+oc,904,560,132),id="Boton_Jugar",anim="pop")
    arte(cv,"emblema_jugar",(660+oc,872,190,190),anchor="center",id="Jugar_Emblema")
    T(cv,(1010+oc,968),"JUGAR",LIL(70),"oscuro","mm")
def hud(cv,creador=False,W=1920):
    hud_centro(cv,(W-1920)//2); hud_izq(cv,creador)
    if creador: bandeja(cv)
    ES.boton(cv,W,"reposo","35:10",3)   # Cofre del ritmo (OFERTAS v2): SIN CAMBIOS
# ------------------------------------------------- marco de menús (Niveles / Comunidad / Récords / Perfil / Editor)
def barra_tabs(cv,sel):
    piece(cv,"tablon",(470,958,980,124))
    for i,(n,ic) in enumerate(TABS):
        x=560+i*200; s=n==sel; d=84
        if s: piece(cv,"boton_disco_sel",(x-28,948-28,d+56,d+56),id=f"Tab_{n}")
        else: piece(cv,"boton_disco",(x+6,960,d-12,d-12),id=f"Tab_{n}")
        icon(cv,ic,(x+22,(966 if s else 976),40,40),"oro_claro" if s else "texto_2")
        T(cv,(x+d/2,1052),n,FR(19,"Bold"),"oro_claro" if s else "texto_2","mm",stroke=2,sfill="#120C08")
def marco_menu(cv,titulo,sel):
    viga(cv); cartel_titulo(cv,960,titulo,400,0,40)
    piece(cv,"boton_disco",(1768,72,104,104),id="Boton_Plaza"); icon(cv,"casa",(1798,100,44,44),"texto_1"); T(cv,(1820,198),"Plaza",FR(20,"Bold"),"texto_1","mm",stroke=2,sfill="#120C08")
    barra_tabs(cv,sel)
def estrellas(cv,x,y,n,tot=5,s=28):
    for i in range(tot): icon(cv,"estrella" if i<n else "estrella_vacia",(x+i*(s+6),y,s,s),"oro" if i<n else "texto_3")
def niveles(cv,sel=0):
    L=D["niveles"]; lv=L[sel]
    # escenario: cortinas + foco + tarima + diorama
    escenario(cv,600,40,720)
    piece(cv,"cortina",(110,56,170,700)); piece(cv,"cortina",(920,56,170,700))
    piece(cv,"tarima",(200,600,800,204)); piece(cv,"charco_luz",(330,610,540,120),0.8)
    arte(cv,lv["arte"],(260,210,680,470),id="Diorama",anim="pop")
    motas(cv,(300,200,900,600),12,7)
    # ficha del nivel (sin panel: texto sobre la pared, jerarquía por tamaño)
    T(cv,(1120,262),lv["zona"].upper(),FR(22,"Bold"),"oro","lm",id="Nivel_Zona")
    T(cv,(1120,320),lv["nombre"],LIL(76),"oro_claro","lm",stroke=4,sfill="#2A1608",shadow=3,id="Nivel_Nombre")
    T(cv,(1120,380),lv["desc"],FR(24,"Medium"),"texto_2","lm",id="Nivel_Desc")
    for i,(lab,val) in enumerate((("Dificultad",None),("Duración",lv["dur"]),("Ritmo",lv["bpm"]))):
        x=1112+i*228; piece(cv,"placa_peq",(x,420,214,104))
        T(cv,(x+107,450),lab.upper(),FR(16,"Bold"),"#E2C48A","mm")
        if val: T(cv,(x+107,486),val,LIL(34),"texto_1","mm",stroke=2,sfill="#1A0F08",id=f"Nivel_{lab}")
        else: estrellas(cv,x+24,472,lv["dif"],5,26)
    # coronas y progreso como trofeo, no como barra
    arte(cv,"corona_diamante",(1112,548,96,80),anchor="center"); T(cv,(1220,572),lv["coronas"],LIL(40),"texto_1","lm",id="Nivel_Coronas")
    T(cv,(1220,610),"coronas · perfecto: todo recogido",FR(20,"SemiBold"),"verde","lm")
    tinta(cv,(1700,590),f"{lv['progreso']} %","verde",120,-10)
    # JUGAR
    piece(cv,"boton_halo",(1120,620,640,300),0.35)
    piece(cv,"boton_primario",(1112,676,640,126),id="Boton_Jugar",anim="pop"); arte(cv,"emblema_jugar",(1080,650,170,170),anchor="center")
    T(cv,(1470,738),"JUGAR",LIL(64),"oscuro","mm")
    arte(cv,"medalla_oro",(1118,822,52,70),anchor="center"); T(cv,(1180,858),"Récord: "+lv.get("record","—"),FR(22,"SemiBold"),"texto_1","lm",id="Nivel_Record")
    piece(cv,"hud_pildora",(1470,828,136,56),id="Boton_Guias"); icon(cv,"guia",(1486,842,28,28),"texto_2"); T(cv,(1522,857),"Guías: no",FR(18,"SemiBold"),"texto_1","lm",id="Guias_Valor")
    piece(cv,"hud_pildora",(1616,828,136,56),id="Boton_Linea"); icon(cv,"linea",(1632,842,28,28),"texto_2"); T(cv,(1668,857),"Línea",FR(18,"SemiBold"),"texto_1","lm")
    # postales colgadas de una cuerda
    piece(cv,"cuerda",(120,782,900,20))
    for i,l in enumerate(L):
        x=150+i*218; rot=(-3,2,-2,3)[i]; s=i==sel
        def pc(lay,mx,my,l=l,s=s):
            piece(lay,"postal_sel" if s else "postal",(mx-8,my-8,216,156))
            arte(lay,l["arte"],(mx+24,my+18,152,74),anchor="center")
            T(lay,(mx+24,my+102),l["n"],LIL(22),"#A87A22","lm"); T(lay,(mx+56,my+102),l["nombre"],FR(16,"Bold"),DARK,"lm",maxw=124)
            icon(lay,"check",(mx+24,my+114,14,14),"#2E7D32"); T(lay,(mx+42,my+121),l["estado"],FR(13,"Bold"),"#2E7D32","lm")
        group(cv,(x,800,200,140),rot,pc,id=f"Postal_{l['id']}",anim="balanceo")
        piece(cv,"pinza",(x+90,770,20,44))
    marco_menu(cv,"NIVELES","Niveles")
def records(cv,vacio=False):
    L=D["niveles"]; lv=L[3] if vacio else L[0]
    # selector de nivel: postal entre dos discos
    piece(cv,"boton_disco",(80,200,76,76),id="Boton_NivelAnterior"); icon(cv,"chevron_izq",(100,220,36,36),"texto_1")
    def pc(lay,mx,my):
        piece(lay,"postal_sel",(mx-8,my-8,256,176)); arte(lay,lv["arte"],(mx+24,my+16,192,92),anchor="center")
        T(lay,(mx+120,my+130),lv["nombre"],LIL(26),DARK,"mm",maxw=200)
    group(cv,(170,160,240,160),-3,pc,id="Postal_Records",anim="balanceo")
    piece(cv,"boton_disco",(426,200,76,76),id="Boton_NivelSiguiente"); icon(cv,"chevron_der",(446,220,36,36),"texto_1")
    escenario(cv,960,60,760)
    arte(cv,"podio",(500,560,920,330),id="Podio",anim="caer")
    if vacio:
        arte(cv,"trofeo",(840,260,240,320),dark=0.85,anim="pop",id="Trofeo")
        gold(cv,(1560,350),"Sé el primero",60,5)
        T(cv,(1560,420),"Nadie ha completado",FR(26,"SemiBold"),"texto_2","mm"); T(cv,(1560,456),"La Fragua todavía",FR(26,"SemiBold"),"texto_2","mm")
        piece(cv,"boton_primario",(1380,520,360,110),id="Boton_Jugar",anim="pop"); arte(cv,"emblema_jugar",(1350,500,150,150),anchor="center"); T(cv,(1590,574),"JUGAR",LIL(54),"oscuro","mm")
    else:
        pos=[(960,240,"medalla_oro",0,"1"),(700,370,"medalla_plata",1,"2"),(1220,400,"medalla_bronce",2,"3")]
        for (x,y,m,k,n) in pos:
            nom,t=D["records"][k]
            arte(cv,m,(x-70,y,140,190),anchor="center",id=f"Medalla_{n}",anim="golpe" if k==0 else "caer")
            def pl(lay,mx,my,nom=nom,t=t,k=k):
                piece(lay,"placa_peq",(mx,my,250,104))
                T(lay,(mx+125,my+38),nom,FR(20,"Bold"),"#E2C48A","mm",maxw=210); T(lay,(mx+125,my+72),t,LIL(36 if k==0 else 32),"texto_1","mm",stroke=2,sfill="#1A0F08")
            group(cv,(x-125,(y+200) if k else (y+196),250,104),(0,2,-2)[k],pl,id=f"Placa_{n}",anim="balanceo")
        for (cx_,cy_,n) in ((960,740,"1"),(613,784,"2"),(1307,810,"3")): T(cv,(cx_,cy_),n,LIL(84 if n=="1" else 70),"texto_1","mm",stroke=4,sfill="#2A1608",shadow=3)
        sello(cv,(1640,380),"30 ms","TU MEJOR",190,-10)
        T(cv,(1640,520),"#1 en Primera Luz",FR(26,"Bold"),"oro_claro","mm",shadow=2)
        T(cv,(1640,556),"precisión media de tus giros",FR(20,"Medium"),"texto_3","mm")
    marco_menu(cv,"RÉCORDS","Récords")
def comunidad(cv):
    for i,x in enumerate((180,640)):
        arte(cv,"pedestal",(x-10,660,420,206),dark=0.6)
        arte(cv,"vitrina_tapada",(x+30,250,340,460),dark=0.7,id=f"Vitrina_{i+1}",anim="caer")
        etiqueta(cv,x+200,690,"PRONTO","Próximamente","precio",(-4,3)[i],190,150,col1="#7A5432")
    escenario(cv,1460,40,720)
    arte(cv,"pedestal",(1210,640,500,246)); piece(cv,"charco_luz",(1280,650,360,90),0.9)
    def pl(lay,mx,my):
        piece(lay,"plano",(mx,my,340,243)); T(lay,(mx+170,my+110),"Tu nivel aquí",LIL(40),"texto_1","mm",stroke=3,sfill="#14324E")
        T(lay,(mx+170,my+156),"Crea uno en el Editor",FR(20,"SemiBold"),"#CFE3F5","mm")
    group(cv,(1290,370,340,243),-4,pl,id="Plano_TuNivel",anim="pop")
    destellos(cv,[(1270,350,34),(1640,420,26),(1630,600,20)])
    cinta(cv,(1240,800,440,76),"TU ESCAPARATE","cinta_oro",34)
    piece(cv,"boton_primario",(1300,880,320,90),id="Boton_IrEditor",anim="pop"); T(cv,(1460,922),"Ir al Editor",LIL(40),"oscuro","mm")
    marco_menu(cv,"COMUNIDAD","Comunidad")
def tarjeta_plano(cv,x,y,it,i,rot):
    def g(lay,mx,my):
        piece(lay,"plano",(mx,my,320,229))
        T(lay,(mx+30,my+150),it["nombre"],LIL(34),"texto_1","lm",stroke=3,sfill="#14324E",maxw=260)
        T(lay,(mx+30,my+188),it["fecha"],FR(18,"SemiBold"),"#CFE3F5","lm")
    group(cv,(x,y,320,229),rot,g,id=f"Plano_{it['id']}",anim="balanceo")
    piece(cv,"pinza",(x+150,y-26,20,46))
    piece(cv,"boton_secundario",(x+6,y+250,150,70),id=f"Accion_Editar_{it['id']}"); T(cv,(x+81,y+284),"Editar",LIL(30),"oro","mm")
    piece(cv,"boton_secundario",(x+164,y+250,90,70),id=f"Accion_Jugar_{it['id']}"); icon(cv,"jugar",(x+193,y+269,32,32),"oro")
    piece(cv,"boton_disco",(x+262,y+250,70,70),id=f"Accion_Mas_{it['id']}"); icon(cv,"mas_opciones",(x+281,y+269,32,32),"texto_1")
def editor(cv,menu=False,confirmar=False):
    escenario(cv,460,60,700)
    arte(cv,"banco_trabajo",(100,380,720,440),id="Banco",anim="caer")
    arte(cv,"herramientas",(560,330,160,160),rot=-12)
    piece(cv,"boton_primario",(230,820,460,110),id="Boton_CrearNivel",anim="pop"); icon(cv,"mas",(282,850,50,50),"oscuro"); T(cv,(490,874),"Crear nivel",LIL(48),"oscuro","mm")
    piece(cv,"cuerda",(860,342,1020,20))
    T(cv,(1370,300),"TUS NIVELES GUARDADOS",FR(22,"Bold"),"oro","mm")
    for i,it in enumerate(D["editor"]):
        tarjeta_plano(cv,880+i*330,380,it,i,(-2,1.5,-1)[i])
    if menu:
        x,y=1210+262-170,380+330
        def m(lay,mx,my):
            piece(lay,"tablon",(mx,my,330,250))
            for k,(ic,tx,col) in enumerate((("estrella","Hacer oficial","texto_1"),("copiar","Copiar código","texto_1"),("papelera","Borrar","#E2504F"))):
                icon(lay,ic,(mx+36,my+40+k*62,32,32),col); T(lay,(mx+84,my+56+k*62),tx,FR(24,"Bold"),col,"lm",id=f"Menu_{['Oficial','Copiar','Borrar'][k]}")
        group(cv,(x,y,330,250),0,m,id="Menu_Opciones",anim="caer")
    marco_menu(cv,"EDITOR","Editor")
    if confirmar:
        piece(cv,"velo",(0,0,1920,1080)); Mo.rec(dict(t="img",p="velo",r=[0,0,1920,1080],id="Velo_Confirmar"))
        piece(cv,"pergamino",(610,250,700,480),id="Confirmar",anim="pop")
        sello(cv,(960,262),"!","",130,-8)
        T(cv,(960,390),"¿Borrar «si»?",LIL(54),DARK,"mm")
        T(cv,(960,448),"Se borra el nivel y su código.",FR(25,"SemiBold"),"#5A3A22","mm")
        T(cv,(960,482),"No se puede deshacer.",FR(25,"Bold"),"#A3242C","mm")
        piece(cv,"boton_secundario",(670,560,270,100),id="Accion_Cancelar"); T(cv,(805,608),"Cancelar",LIL(40),"oro","mm")
        piece(cv,"boton_peligro",(980,560,270,100),id="Accion_Borrar"); icon(cv,"papelera",(1012,590,38,38),"texto_1"); T(cv,(1135,608),"Borrar",LIL(40),"texto_1","mm",stroke=2,sfill="#5A0E14")
def perfil(cv):
    P_=D["perfil"]; J=D["jugador"]
    escenario(cv,470,40,700)
    arte(cv,"pedestal",(190,640,560,274)); piece(cv,"charco_luz",(280,650,380,100),0.9)
    arte(cv,"avatar",(330,250,280,430),id="Avatar",anim="pop")
    cinta(cv,(200,800,540,86),J["nombre"],"cinta_morada",48)
    T(cv,(470,912),J["titulo"],LIL(30),"oro_claro","mm",stroke=3,sfill="#2A1608",id="Perfil_Titulo")
    # vitrina de trofeos: estante con objetos y etiquetas colgantes
    arte(cv,"estante",(880,420,960,170))
    items=[("trofeo","Logros",P_["logros"]),("corona_diamante","Coronas",P_["coronas"]),("gema","Diamantes",P_["diamantes"]),("medalla_oro","Fama",P_["fama"])]
    for k,(a,lab,val) in enumerate(items):
        x=990+k*224; arte(cv,a,(x-80,300,160,180),id=f"Trofeo_{lab}",anim="caer")
        etiqueta(cv,x,520,val,lab,"precio",(-3,2,-2,3)[k],170,140,id=f"Dato_{lab}")
    for k,(lab,val) in enumerate((("Partidas",P_["partidas"]),("Completadas",P_["completadas"]),("Caídas",P_["caidas"]),("Notas ganadas",P_["notas"]))):
        x=890+k*236; piece(cv,"placa_peq",(x,712,220,110))
        T(cv,(x+110,744),lab.upper(),FR(16,"Bold"),"#E2C48A","mm"); T(cv,(x+110,782),val,LIL(40),"texto_1","mm",stroke=2,sfill="#1A0F08",id=f"Dato_{lab}")
    T(cv,(1360,870),f"Niveles completados: {P_['niveles']}   ·   Racha del cofre: {P_['racha']}",FR(22,"SemiBold"),"texto_2","mm",id="Perfil_Resumen")
    # ajustes: dos chapas pequeñas arriba a la izquierda
    piece(cv,"hud_pildora",(40,80,280,60),id="Ajuste_Guia"); icon(cv,"guia",(58,94,32,32),"texto_2"); T(cv,(100,111),"Guía de giros: sí",FR(20,"SemiBold"),"texto_1","lm")
    piece(cv,"hud_pildora",(40,150,280,60),id="Ajuste_Musica"); icon(cv,"musica",(58,164,32,32),"texto_2"); T(cv,(100,181),"Música 70 %",FR(20,"SemiBold"),"texto_1","lm")
    marco_menu(cv,"PERFIL","Perfil")
PANTALLAS=dict(Niveles=niveles,Records=records,Comunidad=comunidad,Editor=editor,Perfil=perfil)
def pant(nombre,W=1920,grabar=False,**kw):
    ox=(W-1920)//2
    if grabar: empezar()
    if nombre.startswith("HUD"):
        cv=mundo(W,0,hud=False); hud(cv,creador=nombre=="HUD_Creador",W=W)
    else:
        cv=fondo(W,12,0.72); sub=Image.new("RGBA",(1920,1080)); PANTALLAS[nombre](sub,**kw)
        if W>1920: viga(cv,W)
        cv.alpha_composite(sub,(ox,0))
    el=terminar() if grabar else None
    return (cv,el) if grabar else cv
if __name__=="__main__":
    if "arte" in sys.argv: post_arte(list(ARTE.keys())[:-1],ARTE); sys.exit()
    guardar(pant("HUD"),f"{MO}/01_hud.png"); guardar(pant("HUD_Creador"),f"{MO}/02_hud_creador.png")
    guardar(pant("Niveles"),f"{MO}/03_niveles.png")
    guardar(pant("Records"),f"{MO}/04_records.png"); guardar(pant("Records",vacio=True),f"{MO}/04b_records_vacio.png")
    guardar(pant("Comunidad"),f"{MO}/05_comunidad.png")
    guardar(pant("Editor"),f"{MO}/06_editor.png"); guardar(pant("Editor",menu=True),f"{MO}/06b_editor_opciones.png"); guardar(pant("Editor",confirmar=True),f"{MO}/06c_editor_confirmar_borrar.png")
    guardar(pant("Perfil"),f"{MO}/07_perfil.png")
