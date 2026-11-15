# Screens as data: every element = dict(n=name, t=type, a=anchor 'L'|'C'|'R'|'FULL', r=(x,y,w,h) on 1920x1080, ...)
# Same lists are exported to roblox/UIConfig.lua, so mockups == Roblox build.
HIT_MIN=132   # design px -> 44 pt on a 360 pt tall phone (iPhone landscape)
TOPBAR=(0,0,640,150)  # Roblox menu buttons zone (left anchored). Nothing interactive here.
def E(n,t,a,r,**k): d=dict(n=n,t=t,a=a,r=tuple(int(v) for v in r)); d.update(k); return d
def txt(n,a,r,s,style="cuerpo",color="texto_1",align="l",**k): return E(n,"txt",a,r,text=s,style=style,color=color,align=align,**k)
def ico(n,a,r,icon,tint="texto_1"): return E(n,"ico",a,r,icon=icon,tint=tint)
def img(n,a,r,piece,**k): return E(n,"img",a,r,piece=piece,**k)
def btn(n,a,r,piece,text="",icon=None,style="h3",color=None,id=None,**k):
    col=color or {"boton_primario":"oscuro","boton_destructivo":"texto_1"}.get(piece,"texto_1")
    return E(n,"btn",a,r,piece=piece,text=text,icon=icon,style=style,color=col,id=id or n,**k)
# ------------------------------------------------------------------ HUD
def hud(ofertas_abiertas=True,creador_abierto=False):
    L=[]
    L.append(img("Pista","C",(700,32,520,64),"hud_pildora")); L.append(txt("PistaTexto","C",(700,32,520,64),"Explora el parque o toca JUGAR","cuerpo","texto_1","c"))
    # player card
    L+= [img("Jugador","L",(32,168,448,120),"hud_panel"), E("Avatar","avatar","L",(52,188,80,80)),
         txt("Nombre","L",(152,190,310,36),"Atheus","h2"), txt("TituloJugador","L",(152,230,310,28),"PERFECCIONISTA","etiqueta","oro")]
    L+= [img("Notas","L",(32,304,288,64),"hud_pildora"), ico("NotasIcono","L",(52,320,32,32),"nota","oro"),
         txt("NotasValor","L",(96,304,150,64),"13 267","h3","texto_1"), btn("NotasMas","L",(256,312,48,48),"chip_oro_lleno",icon="mas",color="oscuro",id="AbrirTiendaNotas"),
         img("Vidas","L",(336,304,144,64),"hud_pildora"), ico("VidasIcono","L",(356,322,28,28),"corazon","rojo"), txt("VidasValor","L",(396,304,70,64),"10","h3")]
    menu=[("Tienda","tienda"),("Premium","premium"),("Logros","logros"),("Récords","records"),("Comunidad","comunidad"),("Perfil","perfil")]
    for i,(lab,ic) in enumerate(menu):
        x=32+(i%2)*144; y=392+(i//2)*144
        L.append(btn(f"Menu_{lab}","L",(x,y,128,128),"boton_icono",text=lab,icon=ic,style="pie",layout="vertical",icon_tint="oro" if lab=="Premium" else "texto_1",id=f"Abrir{lab}"))
    L.append(btn("Creador","L",(32,840,272,72),"hud_pildora",text="Creador",icon="creador",style="cuerpo",trail="chevron_arriba" if creador_abierto else "chevron_der",id="AlternarCreador"))
    if creador_abierto:
        L.append(img("BandejaCreador","L",(320,680,608,160),"hud_panel"))
        for i,(lab,ic) in enumerate([("Editor","editor"),("Revisar","revisar"),("Mapear","mapear"),("Dueño","dueno")]):
            L.append(btn(f"Creador_{lab}","L",(336+i*144,696,128,128),"boton_icono",text=lab,icon=ic,style="pie",layout="vertical",id=f"Abrir{lab}"))
    L.append(btn("Jugar","C",(744,912,432,120),"boton_primario",text="JUGAR",icon="jugar",style="h2",id="Jugar"))
    if ofertas_abiertas:
        X=1440
        L+= [img("Ofertas","R",(X,168,448,632),"hud_panel"), txt("OfertasTitulo","R",(X+24,188,300,36),"Ofertas","h2"),
             ico("OfertasReloj","R",(X+24,230,20,20),"reloj","texto_2"), txt("OfertasTiempo","R",(X+52,226,300,28),"Cambian en 4 h 19 min","pie","texto_2"),
             btn("OfertasCerrar","R",(X+368,188,56,56),"boton_circular",icon="chevron_arriba",id="AlternarOfertas"),
             img("OfertasSep","R",(X+24,272,400,2),"separador")]
        feats=[("+30 % NOTAS","nota","500 notas","500 + 150 de regalo",59,"Oferta_Notas500"),("+50 % TIEMPO","rayo","Notas x2","45 min en vez de 30",49,"Oferta_NotasX2")]
        for i,(tag,ic,tit,sub,pr,idd) in enumerate(feats):
            y=292+i*132
            L+= [img(f"Destacada{i+1}","R",(X+24,y,400,120),"tarjeta"), img(f"Destacada{i+1}Marco","R",(X+40,y+24,72,72),"marco_icono"),
                 ico(f"Destacada{i+1}Icono","R",(X+56,y+40,40,40),ic,"oro"),
                 txt(f"Destacada{i+1}Etiqueta","R",(X+128,y+16,170,24),tag,"etiqueta","oro"),
                 txt(f"Destacada{i+1}Titulo","R",(X+128,y+40,180,36),tit,"h3"), txt(f"Destacada{i+1}Detalle","R",(X+128,y+76,200,28),sub,"pie","texto_2"),
                 btn(f"Destacada{i+1}Precio","R",(X+304,y+28,104,64),"boton_primario",style="h3",price=pr,id=idd)]
        L.append(txt("ConNotas","R",(X+24,564,400,24),"CON NOTAS","etiqueta","texto_3"))
        items=[("Neón Lima","neon",300,"-50 %",True),("Gafas de sol","gafas",300,"-40 %",True),("Acero","acero",400,"-30 %",True)]
        for i,(nom,ic,pr,dc,tuya) in enumerate(items):
            y=596+i*64
            if i>0: L.append(img(f"Fila{i+1}Sep","R",(X+24,y-4,400,2),"separador"))
            L+= [img(f"Fila{i+1}Marco","R",(X+24,y+4,48,48),"marco_icono"), ico(f"Fila{i+1}Icono","R",(X+36,y+16,24,24),ic,"texto_1"),
                 txt(f"Fila{i+1}Nombre","R",(X+88,y+2,200,30),nom,"h3"),
                 ico(f"Fila{i+1}NotaIco","R",(X+88,y+36,16,16),"nota","texto_3"), txt(f"Fila{i+1}PrecioViejo","R",(X+108,y+30,60,24),str(pr),"pie","texto_3",strike=True),
                 txt(f"Fila{i+1}Descuento","R",(X+168,y+30,80,24),dc,"pie","oro")]
            if tuya: L+= [E(f"Fila{i+1}Estado","chip","R",(X+312,y+10,112,40),piece="chip_exito",text="Tuya",icon="check",color="verde")]
    else:
        X=1568
        L.append(btn("OfertasPildora","R",(X,168,320,72),"hud_pildora",text="Ofertas",icon="regalo",icon_tint="oro",style="h3",sub="4 h 19 min",trail="chevron_abajo",id="AlternarOfertas"))
    return L
# ------------------------------------------------------------------ MENU
TABS=[("Niveles","niveles"),("Comunidad","comunidad"),("Récords","records"),("Perfil","perfil"),("Editor","editor")]
def menu_base(sel):
    L=[img("Fondo","FULL",(0,0,1920,1080),"fondo_menu"),
       img("ChipJugador","L",(664,32,456,104),"hud_pildora"), E("ChipAvatar","avatar","L",(684,48,72,72)),
       txt("ChipNombre","L",(776,46,320,36),"Atheus","h3"), txt("ChipEstado","L",(776,82,320,28),"Solo tú en el servidor","pie","texto_2"),
       btn("Plaza","R",(1648,32,240,104),"boton_secundario",text="Plaza",icon="casa",id="IrPlaza"),
       img("Panel","C",(240,160,1440,728),"panel_principal"),
       img("BarraPestanas","C",(488,920,944,128),"barra_pestanas")]
    for i,(lab,ic) in enumerate(TABS):
        x=504+i*184; s=i==sel
        if s: L+= [img(f"Pestana_{lab}_Fondo","C",(x,932,176,104),"pestana_seleccionada"), img(f"Pestana_{lab}_Indicador","C",(x+64,1024,48,6),"indicador_pestana")]
        L.append(btn(f"Pestana_{lab}","C",(x,932,176,104),None,text=lab,icon=ic,style="pie",layout="vertical",icon_tint="oro" if s else "texto_2",color="oro" if s else "texto_2",id=f"Pestana{i+1}"))
    return L
def niveles():
    L=menu_base(0)
    L+= [E("Vista","foto","C",(288,208,784,408),file="ref_vista_nivel.png"),
         btn("Anterior","C",(304,380,64,64),"boton_circular",icon="chevron_izq",id="NivelAnterior"), btn("Siguiente","C",(992,380,64,64),"boton_circular",icon="chevron_der",id="NivelSiguiente")]
    lv=[("01","Primera Luz"),("02","Ruta de Ámbar"),("03","Senda de Escarcha"),("04","La Fragua")]
    for i,(num,nom) in enumerate(lv):
        x=288+i*200; y=640
        L+= [btn(f"Selector{i+1}","C",(x,y,184,104),"tarjeta_seleccionada" if i==0 else "tarjeta",id=f"ElegirNivel{i+1}"),
             txt(f"Selector{i+1}Num","C",(x+16,y+10,60,30),num,"h3","oro" if i==0 else "texto_2"),
             txt(f"Selector{i+1}Nombre","C",(x+16,y+40,156,28),nom,"pie","texto_1"),
             ico(f"Selector{i+1}Check","C",(x+16,y+74,18,18),"check","verde"), txt(f"Selector{i+1}Estado","C",(x+40,y+70,130,26),"Completado","pie","verde",size=18)]
    L+= [E("RecordAvatar","avatar","C",(288,768,40,40)), txt("RecordTexto","C",(340,768,732,40),"Récord: Atheus · 30 ms de precisión","cuerpo","texto_2"),
         txt("Credito","C",(288,812,784,28),"Música: “Daily Morning Uplift” · RFM Music","pie","texto_3")]
    X=1120
    L+= [txt("NivelEtiqueta","C",(X,208,512,24),"NIVEL 1 · MONTAÑAS Y PRIMAVERA","etiqueta","oro"),
         txt("NivelNombre","C",(X,234,512,64),"Primera Luz","display"),
         txt("NivelSub","C",(X,302,512,32),"Del lago al amanecer, por las mesetas del valle","cuerpo","texto_2")]
    for i,(lab,val) in enumerate([("DIFICULTAD",None),("DURACIÓN","1:55"),("RITMO","105 BPM")]):
        x=X+i*176
        L+= [img(f"Dato{i+1}","C",(x,352,160,96),"tarjeta_dato"), txt(f"Dato{i+1}Etiqueta","C",(x+16,364,140,24),lab,"etiqueta","texto_3")]
        L.append(E("Dificultad","estrellas","C",(x+16,400,128,24),value=1,max=5) if val is None else txt(f"Dato{i+1}Valor","C",(x+16,390,140,44),val,"h2"))
    L+= [txt("ProgresoEtiqueta","C",(X,468,300,32),"Progreso","cuerpo","texto_2"), txt("ProgresoValor","C",(X+312,468,200,32),"100 %","h3","oro","r"),
         E("Progreso","barra","C",(X,508,512,12),value=1.0), txt("ProgresoNota","C",(X,528,512,28),"Perfecto: todo recogido","pie","verde"),
         ico("GemasIcono","C",(X,576,32,32),"diamante","oro"), txt("GemasValor","C",(X+44,568,140,48),"10 / 10","h3"),
         txt("CoronasEtiqueta","C",(X+232,568,120,48),"Coronas","cuerpo","texto_2")]
    for k in range(3): L.append(ico(f"Corona{k+1}","C",(X+368+k*48,576,32,32),"corona","oro"))
    L+= [btn("Guias","C",(X,632,248,64),"boton_fantasma",text="Guías: no",icon="guia",style="cuerpo",id="AlternarGuias"),
         btn("Linea","C",(X+264,632,248,64),"boton_fantasma",text="Línea",icon="linea",style="cuerpo",id="ElegirLinea"),
         btn("JugarNivel","C",(X,728,512,112),"boton_primario",text="JUGAR",icon="jugar",style="h2",id="JugarNivel")]
    return L
def records():
    L=menu_base(2)
    L+= [txt("Titulo","C",(288,208,1344,48),"Récords","h1"), txt("Sub","C",(288,260,1344,32),"La corrida más precisa de cada nivel","cuerpo","texto_2")]
    rows=[("01","Primera Luz","Atheus","30 ms"),("02","Ruta de Ámbar","masacradordetroilos","36 ms"),("03","Senda de Escarcha","Atheus","41 ms"),("04","La Fragua",None,None)]
    for i,(num,lvl,pl,ms) in enumerate(rows):
        y=320+i*120; x=288
        L+= [img(f"Fila{i+1}","C",(x,y,1344,104),"fila_lista"),
             img(f"Fila{i+1}Rango","C",(x+20,y+16,72,72),["insignia_rango_1","insignia_rango_2","insignia_rango_3","insignia_rango_n"][i]),
             txt(f"Fila{i+1}Num","C",(x+20,y+16,72,72),num,"h3","oscuro" if i<3 else "texto_2","c")]
        if pl: L.append(E(f"Fila{i+1}Avatar","avatar","C",(x+116,y+20,64,64)))
        else: L.append(img(f"Fila{i+1}AvatarVacio","C",(x+116,y+20,64,64),"avatar_vacio"))
        L+= [txt(f"Fila{i+1}Nivel","C",(x+204,y+18,560,36),lvl,"h3"), txt(f"Fila{i+1}NivelNum","C",(x+204,y+56,560,28),f"Nivel {num}","pie","texto_3")]
        if pl: L+= [txt(f"Fila{i+1}Jugador","C",(x+760,y+30,380,44),pl,"cuerpo","texto_2","r"), txt(f"Fila{i+1}Ms","C",(x+1160,y+26,160,52),ms,"h2","oro","r")]
        else: L+= [txt(f"Fila{i+1}Vacio","C",(x+760,y+30,380,44),"Sin récord todavía","cuerpo","texto_3","r"), E(f"Fila{i+1}Chip","chip","C",(x+1176,y+32,144,40),piece="chip_oro",text="Sé el primero",color="oro")]
    L.append(txt("Mas","C",(288,800,1344,32),"Desliza para ver más niveles","pie","texto_3","c"))
    return L
def comunidad():
    L=menu_base(1)
    L+= [txt("Titulo","C",(288,208,1344,48),"Comunidad","h1"), txt("Sub","C",(288,260,1344,32),"La sala de los niveles de los jugadores abre pronto.","cuerpo","texto_2")]
    for i in range(3):
        x=288+i*464; y=344; mid=i==1
        L+= [img(f"Tarjeta{i+1}","C",(x,y,416,440),"tarjeta_punteada" if mid else "tarjeta"),
             ico(f"Tarjeta{i+1}Icono","C",(x+160,y+72,96,96),"linea","oro" if mid else "texto_3"),
             txt(f"Tarjeta{i+1}Titulo","C",(x,y+200,416,40),"Tu nivel aquí" if mid else "Próximamente","h2","texto_1" if mid else "texto_3","c"),
             txt(f"Tarjeta{i+1}Sub","C",(x+32,y+248,352,32),"Crea uno en el Editor" if mid else "Niveles de la comunidad","cuerpo","texto_2" if mid else "texto_3","c")]
        if mid: L.append(btn("IrEditor","C",(x+80,y+320,256,80),"boton_secundario",text="Ir al Editor",icon="editor",style="h3",id="Pestana5"))
    return L
def _fila_nivel(L,i,y,nom,fecha,x=288):
    L+= [img(f"Nivel{i}","C",(x,y,1344,112),"fila_lista"), txt(f"Nivel{i}Nombre","C",(x+24,y+18,600,36),nom,"h3"),
         txt(f"Nivel{i}Fecha","C",(x+24,y+60,600,28),f"Guardado {fecha}","pie","texto_3")]
    R=x+1344-20
    L+= [btn(f"Nivel{i}Editar","C",(R-72-16-160-16-176,y+20,176,72),"boton_secundario",text="Editar",icon="editor",style="h3",color="oro",id=f"Editar{i}"),
         btn(f"Nivel{i}Jugar","C",(R-72-16-160,y+20,160,72),"boton_fantasma",text="Jugar",icon="jugar",style="h3",id=f"Jugar{i}"),
         btn(f"Nivel{i}Mas","C",(R-72,y+20,72,72),"boton_fantasma",icon="mas_opciones",id=f"Opciones{i}")]
NIVELES_ED=[("Nivel nuevo","13/11/2026 · 16:48"),("si","13/11/2026 · 00:47"),("Nivel nuevo","12/11/2026 · 19:05")]
CONTENIDO=(288,208,1344,632)  # scroll area inside the panel
def scroll(L,start): 
    for e in L[start:]: e["scroll"]=True
    return L
def editor_arriba():
    L=menu_base(4); n0=len(L)
    L+= [txt("Titulo","C",(288,208,1344,48),"Editor","h1"),
         txt("Sub","C",(288,260,1344,32),"Tus niveles se guardan en el servidor: desde Studio o desde el juego publicado.","cuerpo","texto_2"),
         btn("NuevoNivel","C",(288,320,1344,104),"boton_primario",text="Nivel nuevo (lienzo en blanco)",icon="mas",style="h3",id="NuevoNivel"),
         btn("CopiarElegido","C",(288,440,1344,88),"boton_secundario",text="Empezar copiando el nivel elegido",icon="copiar",style="h3",id="CopiarElegido"),
         img("Codigo","C",(288,552,1024,88),"campo_texto"), ico("CodigoIcono","C",(312,580,32,32),"codigo","texto_3"),
         E("CodigoCampo","input","C",(360,552,940,88),placeholder="Código de un amigo (ABC-123)",style="cuerpo",color="texto_1"),
         btn("AbrirCodigo","C",(1328,552,304,88),"boton_secundario",text="Abrir código",style="h3",id="AbrirCodigo"),
         txt("TusNiveles","C",(288,672,600,24),"TUS NIVELES · 3","etiqueta","texto_3")]
    _fila_nivel(L,1,712,*NIVELES_ED[0]); _fila_nivel(L,2,840,*NIVELES_ED[1])
    return scroll(L,n0)
def editor_lista(menu=False,confirmar=False):
    L=menu_base(4); n0=len(L)
    L+= [txt("TusNiveles","C",(288,208,600,24),"TUS NIVELES · 3","etiqueta","texto_3"), btn("VolverArriba","C",(1376,192,256,56),"boton_fantasma",text="Crear nivel",icon="mas",style="cuerpo",id="IrArriba")]
    for i,(n,f) in enumerate(NIVELES_ED): _fila_nivel(L,i+1,264+i*128,n,f)
    L.append(txt("Ayuda","C",(288,664,1344,32),"Toca los tres puntos para hacerlo oficial, copiar su código o borrarlo.","pie","texto_3","c"))
    scroll(L,n0)
    if menu:
        x=1632-20-360+72-0; y=264+128+20+80
        mx=1612-360; L+= [img("Menu","C",(mx,y,360,232),"menu_flotante")]
        for k,(lab,ic,colr) in enumerate([("Hacer oficial","bandera","texto_1"),("Copiar código","codigo","texto_1"),("Borrar","papelera","rojo")]):
            yy=y+16+k*64+(8 if k==2 else 0)
            if k==2: L.append(img("MenuSep","C",(mx+16,yy-6,328,2),"separador"))
            L.append(btn(f"Menu_{lab}","C",(mx+8,yy,344,64),None,text=lab,icon=ic,style="cuerpo",color=colr,icon_tint=colr,layout="left",id=f"Menu{k+1}"))
    if confirmar:
        L+= [E("Velo","velo","FULL",(0,0,1920,1080)), img("Dialogo","C",(600,312,720,424),"panel_principal"),
             ico("DialogoIcono","C",(656,368,48,48),"papelera","rojo"),
             txt("DialogoTitulo","C",(720,364,560,56),"¿Borrar «si»?","h1"),
             txt("DialogoTexto","C",(656,440,608,96),"Se borrarán el nivel y su código. Esta acción no se puede deshacer.","cuerpo","texto_2",wrap=True),
             btn("Cancelar","C",(656,600,296,96),"boton_secundario",text="Cancelar",style="h3",id="Cancelar"),
             btn("ConfirmarBorrar","C",(968,600,296,96),"boton_destructivo",text="Borrar",icon="papelera",style="h3",id="ConfirmarBorrar")]
    return L
def perfil():
    L=menu_base(3)
    L+= [E("PerfilAvatar","avatar","C",(384,216,208,208)), txt("PerfilNombre","C",(288,448,400,64),"Atheus","display",align="c"),
         txt("PerfilUsuario","C",(288,512,400,28),"@IlAtheusII","pie","texto_3","c"),
         txt("PerfilResumen","C",(288,560,400,32),"6 de 7 niveles completados","cuerpo","texto_2","c"),
         E("PerfilBarra","barra","C",(336,604,304,12),value=6/7),
         ico("PerfilGemaIco","C",(400,636,28,28),"diamante","oro"), txt("PerfilGemas","C",(436,630,200,40),"40 diamantes","cuerpo","texto_2"),
         img("Divisor","C",(719,208,2,632),"separador"),
         txt("CifrasEtiqueta","C",(752,208,600,24),"TUS CIFRAS","etiqueta","oro")]
    st=[("partidas","PARTIDAS","239"),("bandera","COMPLETADAS","81"),("caida","CAÍDAS","158"),("corona","CORONAS","18"),
        ("nota","NOTAS GANADAS","8 819"),("logros","LOGROS","16 / 17"),("fuego","RACHA DEL COFRE","1"),("fama","PUNTOS DE FAMA","306")]
    for i,(ic,lab,val) in enumerate(st):
        x=752+(i%4)*224; y=244+(i//4)*128
        L+= [img(f"Cifra{i+1}","C",(x,y,208,112),"tarjeta_dato"), ico(f"Cifra{i+1}Icono","C",(x+16,y+16,24,24),ic,"texto_2"),
             txt(f"Cifra{i+1}Etiqueta","C",(x+48,y+16,150,24),lab,"etiqueta","texto_3"), txt(f"Cifra{i+1}Valor","C",(x+16,y+52,180,48),val,"h2")]
    L+= [txt("AjustesEtiqueta","C",(752,524,600,24),"AJUSTES","etiqueta","oro"),
         img("AjusteGuia","C",(752,560,880,104),"fila_lista"), txt("AjusteGuiaTitulo","C",(776,578,600,36),"Guía de giros","h3"),
         txt("AjusteGuiaSub","C",(776,618,600,28),"Apagada · muestra una ayuda antes de cada giro","pie","texto_3"),
         E("AjusteGuiaToggle","toggle","C",(1512,584,96,56),value=False,id="AlternarGuiaGiros"),
         img("AjusteMusica","C",(752,680,880,104),"fila_lista"), ico("AjusteMusicaIco","C",(776,712,40,40),"volumen","texto_2"),
         txt("AjusteMusicaTitulo","C",(832,698,200,36),"Música","h3"), txt("AjusteMusicaValor","C",(832,738,200,28),"70 %","pie","texto_3"),
         E("AjusteMusicaSlider","slider","C",(1072,724,536,16),value=0.7,id="VolumenMusica")]
    return L
SCREENS=[("01_hud_ofertas_abiertas",lambda:hud(True,False)),("02_hud_ofertas_cerradas_creador",lambda:hud(False,True)),
         ("03_niveles",niveles),("04_records",records),("05_comunidad",comunidad),("06_editor_arriba",editor_arriba),
         ("07_editor_lista",lambda:editor_lista()),("07b_editor_menu_opciones",lambda:editor_lista(menu=True)),("07c_editor_confirmar_borrar",lambda:editor_lista(confirmar=True)),
         ("08_perfil",perfil)]
