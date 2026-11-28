import sys; sys.path.insert(0,'/workspace/mixing-line-v5/historia/_gen')
from art import *
W,Hh=2400,1700
im=wood(W,Hh,5); d=ImageDraw.Draw(im)
text(d,(W//2,50),"MAPA DE DESBLOQUEOS",serif(52),PARCH,"mm")
text(d,(W//2,98),"Se abre completando (llegar a la meta). Lo bonito (sellos, estelas) premia la maestría, nunca cierra la historia.",font("Italic",28),"#C8B58C","mm")
# bloques: (titulo, tipo, [chips])
CH={"cielo":"#7FA0B8","zona":"#7FA06A","modo":"#B08D4F","extra":"#A58AA8","hilo":"#C98A3E","escena":"#C08A7A"}
B1=[("PRÓLOGO","Tutorial","n",[("zona","Gran Teclado (gris)"),("escena","C00 · C01 · C02")]),
("ACTO I · EL ALBA","5 capítulos, en orden","a",[("extra","1 Marfil: tecla 1 + Concha"),("zona","2 La Granja (blanda)"),("modo","4 Dúo de pareja"),("zona","5 Jardín de Bambú")]),
("CONCERTINO DEL ALBA","remix · Mudos Raso","c",[("cielo","cielo amanecer"),("modo","modo Espejo"),("extra","Primer Pulso (Torre)"),("hilo","Hilo del Alba"),("escena","C07 · silueta de Sordina")]),
("ACTO II · MEDIODÍA","4 libres, el 5.º pide 3 de 4","a",[("zona","6 La Selva"),("zona","7 La Sabana + fauna"),("zona","8 El Desierto"),("cielo","9 cielo/música de descanso"),("zona","10 El Lejano Oeste")]),
("CONCERTINO DEL MEDIODÍA","remix · Mudos Plomo","c",[("cielo","cielo día"),("zona","Mirador de la Torre"),("extra","se abre el Acto III"),("hilo","Hilo del Mediodía"),("escena","C09 · cabina llena")]),
("ACTO III · ATARDECER","4 libres, el 5.º pide 3 de 4","a",[("zona","14 El Bosque de Otoño"),("zona","11 Muelle de la Capitana"),("extra","12 recuerdo del arrecife"),("extra","13 «Era un buen hombre»"),("zona","15 Ciudad de Neón (ya existe)")]),
("CONCERTINO ATARDECER","remix · Don Sordina","c",[("cielo","cielos atardecer y noche"),("zona","El FOSO (subterránea)"),("extra","Lucero queda muda"),("hilo","Hilo del Atardecer"),("escena","C13 · el dedo de fieltro")])]
B2=[("ACTO IV · LA NOCHE","lineal: el acto del silencio","a",[("extra","16 Maruja Cantera (toques)"),("extra","17 mapa del sueño"),("extra","18 la nota que falta"),("escena","19 los 6 murales"),("extra","20 fraguas del Foso")]),
("CONCIERTO DEL FOSO","remix · Mudos Polilla","c",[("extra","vuelve la voz de Lucero"),("cielo","cielo tormenta (cap. 21)"),("hilo","Hilo de la Noche"),("escena","C16 · «Sigue.»")]),
("ACTO V · LA CIMA","4 libres, el 5.º pide 3 de 4","a",[("cielo","21 tormenta"),("zona","22 El Invierno"),("extra","23 el puente de hielo"),("cielo","24 cielo aurora"),("extra","25 octava cerrada (Do agudo)")]),
("GRAN CONCERTINO","remix de los 25","c",[("hilo","Hilo de la Cima"),("escena","C17 · los veinticinco"),("extra","se abre La Última Nota")]),
("LA ÚLTIMA NOTA","3 movimientos · Final A","f",[("cielo","cielo cosmos"),("extra","el Calderón desaparece"),("hilo","Hilo de la Última Nota"),("extra","se abre el BIS")]),
("BIS","celebración · 60 s","n",[("extra","editor = Partitura en blanco"),("extra","temporadas")])]
def block(x,y,w,t,sub,kind,chips):
    h=118+len(chips)*54
    fill={"n":PARCH,"a":PARCH,"c":"#D9C187","f":"#E3C77E"}[kind]
    card(im,(x,y,x+w,y+h),fill)
    dd=ImageDraw.Draw(im)
    fs=29
    while dd.textlength(t,font=font("Bold",fs))>w-34 and fs>18: fs-=1
    text(dd,(x+w//2,y+38),t,font("Bold",fs),INK,"mm"); text(dd,(x+w//2,y+74),sub,font("Italic",23),"#5A4630","mm")
    if False:
        # estrella
        pts5=[]
        for i in range(10):
            rr_=17 if i%2==0 else 8; ang=-math.pi/2+i*math.pi/5; pts5.append((x+30+rr_*math.cos(ang),y+38+rr_*math.sin(ang)))
        dd.polygon(pts5,fill=BRASS,outline=INK)
    yy=y+102
    for k,tx in chips:
        rr(dd,(x+22,yy,x+w-22,yy+44),14,CH[k]); text(dd,(x+w//2,yy+22),tx,font("Medium",23),"#1E1610","mm"); yy+=54
    return h
wb=318; gap=(W-170-7*wb)/6
for i,b in enumerate(B1):
    x=int(85+i*(wb+gap)); block(x,150,wb,*b)
    if i<6:
        ax=x+wb; d.line([(ax+3,320),(ax+gap-3,320)],fill=BRASS,width=7); d.polygon([(ax+gap-3,320),(ax+gap-20,308),(ax+gap-20,332)],fill=BRASS)
# fila 2
wb2=330; gap2=(W-170-6*wb2)/5
for i,b in enumerate(B2):
    x=int(85+i*(wb2+gap2)); block(x,720,wb2,*b)
    if i<5:
        ax=x+wb2; d.line([(ax+3,880),(ax+gap2-3,880)],fill=BRASS,width=7); d.polygon([(ax+gap2-3,880),(ax+gap2-20,868),(ax+gap2-20,892)],fill=BRASS)
# conexión fila1->fila2
d.line([(W-85-wb//2,150+118+5*54+8),(W-85-wb//2,690),(120,690),(120,720)],fill=BRASS,width=6)
# Páginas
card(im,(85,1230,1480,1650))
d=ImageDraw.Draw(im)
text(d,(120,1262),"LAS 10 PÁGINAS DE LA PARTITURA  (lo opcional que guarda el lore)",font("Bold",30),INK,"lm")
P=["1 Torre del Ritmo: subir tras el Alba","2 Pesca: sacar la «bota vieja»","3 Club de mesa: ganarle a Tictac","4 Foso: encender los 15 faroles","5 Tambor: terminar con 90 %","6 Comba: 40 saltos seguidos","7 Duelo: ganar 3 rondas","8 Orquesta: «Bravo» en las 3 piezas","9 Campanería: melodía completa","10 Animales: los 9 eventos"]
for i,p in enumerate(P):
    col=i//5; row=i%5
    x=120+col*665; y=1312+row*56
    seal(d,(x+14,y+20),14,WAXR if i<9 else WAXG); text(d,(x+42,y+20),p,font("Medium",25),INK,"lm")
text(d,(120,1618),"Las 10 juntas + La Última Nota = FINAL B: «Un compás de silencio» (Cámara del Eco, modo Descanso, título Guardián del Silencio).",font("Italic",24),"#5A4630","lm")
# leyenda
card(im,(1510,1230,W-85,1650))
d=ImageDraw.Draw(im)
text(d,(1545,1262),"LEYENDA",font("Bold",30),INK,"lm")
for i,(k,n) in enumerate([("cielo","cielo del domo que se gana"),("zona","zona del lobby (blanda = vuelve a la vida; dura = nueva)"),("modo","modo de juego presentado"),("hilo","diseño de línea (Hilo)"),("escena","escena con cámara"),("extra","personaje / suceso de historia")]):
    y=1312+i*50; rr(d,(1545,y,1600,y+34),10,CH[k]); text(d,(1618,y+17),n,font("Medium",24),INK,"lm")
text(d,(1545,1625),"Nunca se quita nada que ya se tenía.",font("Italic",24),"#5A4630","lm")
im.save("/workspace/mixing-line-v5/historia/previews/02_mapa_de_desbloqueos.jpg",quality=90)
