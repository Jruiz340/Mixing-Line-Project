import sys; sys.path.insert(0,'/workspace/mixing-line-v5/historia/_gen')
from art import *
import math
def shade(c,f):
    r,g,b=H(c) if isinstance(c,str) else c
    return tuple(max(0,min(255,int(v*f))) for v in (r,g,b))
class Cv:
    def __init__(s,w,h,ox,oy):
        s.im=Image.new("RGBA",(w,h),(0,0,0,0)); s.d=ImageDraw.Draw(s.im); s.ox=ox; s.oy=oy
    def box(s,x,y,w,h,c,hi=True):
        x+=s.ox;y+=s.oy; s.d.rectangle([x,y,x+w,y+h],fill=shade(c,0.78),outline=shade(c,0.45))
        if w<=8 or h<=8: s.d.rectangle([x,y,x+w,y+h],fill=shade(c,1.0)); return
        s.d.rectangle([x+3,y+3,x+w-3,y+h-3],fill=shade(c,1.0))
        if hi: s.d.rectangle([x+3,y+3,x+w-3,y+min(9,h//3)],fill=shade(c,1.18))
    def poly(s,pts,c):
        p=[(x+s.ox,y+s.oy) for x,y in pts]; s.d.polygon(p,fill=shade(c,1.0),outline=shade(c,0.45))
    def line(s,pts,c,w=6):
        s.d.line([(x+s.ox,y+s.oy) for x,y in pts],fill=shade(c,1.0),width=w)
    def circ(s,x,y,r,c,out=True):
        x+=s.ox;y+=s.oy; s.d.ellipse([x-r,y-r,x+r,y+r],fill=shade(c,1.0),outline=shade(c,0.45) if out else None)
    def eyes(s,x,y,gap,c="#F2E6CF",r=6):
        s.circ(x-gap,y,r,c,False); s.circ(x+gap,y,r,c,False)
BR="#8E7447"
def sordina(c):
    c.poly([(215,60),(255,60),(262,150),(208,150)],"#7A746E")   # cono (torcido)
    c.box(200,150,70,16,"#7A746E"); c.box(206,166,58,52,"#7A746E")
    c.eyes(235,196,13,"#F2E6CF",5)
    c.poly([(190,218),(280,218),(340,420),(130,420)],"#4F2B35")
    c.poly([(190,218),(280,218),(300,300),(170,300)],"#7A746E")
    c.line([(190,235),(120,330)],"#7A746E",18); c.circ(116,338,17,"#7A746E")
    c.line([(280,235),(350,300)],"#7A746E",18); c.circ(354,308,17,"#7A746E")
    c.line([(354,300),(370,90)],"#6B4A2E",7); c.poly([(350,90),(392,90),(380,60),(362,60)],BR)
    c.circ(215,300,16,"#8E7447"); c.line([(215,300),(215,265)],BR,3)
    for x in (160,200,240,290): c.line([(x,300),(x-14+ (x-215)//6,415)],"#3A1D25",3)
def concha(c):
    c.poly([(250,420),(70,300),(60,190),(90,120),(250,95),(410,120),(440,190),(430,300)],"#C9B79C")
    for a in range(-70,80,28):
        x=250+a*3.3; c.line([(250,410),(x,130)],"#8A6B47",4)
    c.box(210,160,80,60,"#E9DFC8"); c.box(195,220,110,95,"#58654A")
    c.eyes(250,185,16,"#2A1D14",5); c.box(240,198,20,5,"#8A4B3C",False)
    c.circ(250,128,34,"#E9E2D0"); c.circ(250,92,20,"#E9E2D0"); c.line([(268,90),(300,30)],"#F2E6CF",5)
    c.line([(150,260),(130,70),(200,40)],BR,8); c.poly([(180,40),(235,40),(220,68),(195,68)],BR); c.poly([(195,68),(220,68),(240,120),(175,120)],"#FFE2A8")
    c.box(220,300,110,76,"#E9DFC8"); c.circ(190,300,26,"#E9DFC8"); c.circ(330,300,26,"#E9DFC8")
def tarabita(c):
    c.box(180,170,150,200,"#9A7A4E"); 
    for y in (200,250,300): c.box(180,y,150,16,"#9C5A3C",False)
    c.box(190,370,50,50,"#6B4A2E"); c.box(270,370,50,50,"#6B4A2E")
    c.box(215,110,80,64,"#C9A67E"); c.eyes(255,140,16,"#2A1D14",5)
    c.poly([(120,110),(390,110),(330,80),(180,80)],"#6B4A2E"); c.box(200,60,110,28,"#6B4A2E")
    c.circ(255,38,26,"#6B4A2E"); c.circ(255,38,8,"#B08D4F"); c.line([(60,60),(450,30)],"#6F6A66",4)
    c.box(310,130,115,130,"#6B4A2E"); c.box(335,160,65,50,"#FFE2A8",False)
    c.line([(180,200),(110,260),(90,330)],"#9A7A4E",24); c.line([(90,330),(40,330)],"#6B4A2E",8); c.circ(40,330,22,"#6B4A2E")
def diapason(c):
    c.poly([(200,110),(310,110),(280,80),(230,80)],"#3F5560"); c.poly([(195,112),(315,112),(340,98),(170,98)],"#3F5560"); c.line([(300,92),(330,50)],"#E9DFC8",6)
    c.box(215,112,80,60,"#C9A67E"); c.eyes(255,140,16,"#2A1D14",5)
    c.poly([(205,172),(305,172),(400,420),(110,420)],"#3F5560")
    for y in (200,240,280): c.circ(255,y,7,BR)
    c.box(205,172,100,24,"#E9DFC8")
    c.line([(380,420),(400,300)],"#6B4A2E",1)
    c.line([(150,200),(110,280)],"#3F5560",22)
    c.line([(150,215),(110,40)],"#B7B0A6",8); c.line([(110,40),(70,0)],"#B7B0A6",8); c.line([(110,40),(150,0)],"#B7B0A6",8)
    for r in (22,36,50): c.d.arc([c.ox+110-r-40,c.oy-r+5,c.ox+110+r-40,c.oy+r+5],200,340,fill=(183,176,166),width=3)
def cantera(c):
    c.box(205,150,100,26,"#A67C3E"); c.poly([(210,150),(300,150),(280,110),(230,110)],"#A67C3E"); c.box(240,118,34,30,"#FFE2A8")
    c.poly([(257,133),(480,60),(480,230)],"#FFE2A8"); 
    c.box(215,176,80,62,"#C9A67E"); c.eyes(255,205,16,"#2A1D14",5)
    c.box(190,238,130,120,"#5E6A70"); c.box(205,262,100,96,"#6B4A2E")
    c.line([(200,240),(300,350)],"#B58A55",10); c.line([(300,240),(205,350)],"#B58A55",10)
    c.box(200,358,45,62,"#3A2A1A"); c.box(265,358,45,62,"#3A2A1A")
    c.line([(190,260),(120,40)],"#6B4A2E",10); c.box(70,10,100,50,"#6F6A66"); 
    c.line([(320,260),(350,330)],"#5E6A70",22)
def barlovento(c):
    c.poly([(210,80),(300,80),(270,50),(235,50)],"#5E6A70"); c.box(190,80,125,12,"#5E6A70"); 
    c.line([(255,50),(255,10)],"#B08D4F",4); c.poly([(255,2),(300,12),(255,22)],"#B08D4F")
    c.box(222,92,60,50,"#C9A67E"); c.eyes(252,115,13,"#2A1D14",5); c.box(225,132,54,14,"#8A7A66",False)
    c.poly([(205,145),(300,145),(330,250),(330,420),(180,420),(200,260)],"#5E6A70")
    pts=[(220,150)]
    for i in range(0,10):
        pts.append((220-i*20+0,160+math.sin(i*0.8)*18-i*2))
    for k,(col) in enumerate(["#9C5A3C","#E9DFC8","#9C5A3C","#E9DFC8","#9C5A3C"]):
        c.line([(215-k*0,155),(130,170+math.sin(0)*0)],col,0)
    c.poly([(210,150),(215,170),(0,200),(10,170)],"#9C5A3C")
    c.poly([(10,170),(0,200),(-30,185),(-25,160)],"#E9DFC8")
    c.line([(320,200),(370,300),(390,150)],"#5E6A70",18)
    c.line([(390,420),(390,150)],"#6B4A2E",7); c.box(372,150,36,48,"#FFE2A8"); c.poly([(368,150),(412,150),(390,132)],BR)
def batuta(c):
    c.box(235,60,40,40,"#E9E2D0"); c.eyes(255,82,10,"#2A1D14",4)
    c.poly([(240,40),(275,40),(300,50),(480,20),(300,80)],"#E9E2D0"); c.circ(300,56,9,BR)
    c.box(228,100,54,34,"#6B3A44"); c.box(232,134,46,150,"#6B3A44"); c.poly([(232,284),(278,284),(330,420),(180,420)],"#6B3A44"); c.box(232,134,46,22,"#E9DFC8")
    c.poly([(232,150),(150,170),(40,260),(150,230),(232,210)],"#6B3A44"); c.poly([(278,150),(360,120),(450,150),(350,200),(278,210)],"#6B3A44")
    c.poly([(40,260),(150,230),(150,200)],"#E9DFC8")
    c.line([(420,160),(468,20)],"#E3D7BE",7); c.circ(470,16,6,BR)
def mudos(c):
    def mudo(x,y,s,col,kind):
        w=int(60*s); 
        c.poly([(x,y),(x+w,y),(x+w-8,y-int(46*s)),(x+8,y-int(46*s))],col)
        c.poly([(x+4,y-int(46*s)),(x+w-4,y-int(46*s)),(x+w//2,y-int(86*s))],col)
        c.circ(x+w//2,y-int(40*s),int(11*s),"#B08D4F")
        c.eyes(x+w//2,y-int(58*s),int(9*s),"#F2E6CF",3)
        c.circ(x-5,y-int(18*s),int(9*s),col); c.circ(x+w+5,y-int(18*s),int(9*s),col)
        if kind=="plomo": c.box(x+8,y-int(30*s),w-16,int(22*s),"#6F6A66")
        if kind=="polilla":
            c.poly([(x,y-int(28*s)),(x-60,y-int(70*s)),(x-30,y-int(10*s))],"#A58AA8"); c.poly([(x+w,y-int(28*s)),(x+w+60,y-int(70*s)),(x+w+30,y-int(10*s))],"#A58AA8")
    mudo(40,420,2.0,"#8A857F","raso"); mudo(190,420,2.4,"#6F6A66","plomo"); mudo(340,330,1.6,"#8A857F","polilla")
CH=[("DON SORDINA","el telonero · antagonista","Hasta aquí.",sordina,["#7A746E","#4F2B35","#8E7447","#F2E6CF"],"Cono torcido, capa de telón sin pies, discos de fieltro, apagavelas."),
("DOÑA CONCHA","la apuntadora · Acto I","Despacito, mi vida.",concha,["#C9B79C","#8A6B47","#58654A","#FFE2A8"],"Mitad dentro de una concha de vieira; lámpara de latón, pluma y libreto."),
("DOÑA TARABITA","la tarabitera · Acto II","¡Agárrese, que se sale!",tarabita,["#9A7A4E","#9C5A3C","#6B4A2E","#58654A"],"Sombrero con polea que gira, cabina de teleférico a la espalda, manivela."),
("CAPITANA DIAPASÓN","la afinadora del mar · Acto III","Todo se afina.",diapason,["#3F5560","#8E7447","#E9DFC8","#B7B0A6"],"Tricornio, abrigo largo, diapasón gigante en Y que suelta anillos."),
("MARUJA CANTERA","la que escucha las piedras · Acto IV","Callaíto. Escuche.",cantera,["#A67C3E","#FFE2A8","#6B4A2E","#5E6A70"],"Casco con lámpara de cono, martillo de afinar, soga en bandolera."),
("ANÍBAL BARLOVENTO","el vigía de los vientos · Acto V","Por allá sopla.",barlovento,["#9C5A3C","#5E6A70","#E9DFC8","#8E7447"],"Muy alto y encorvado, bufanda-bandera de 10 studs, veleta, barómetro."),
("MADAMA BATUTA","la Gran Directora · jefa final","Uno… y… ",batuta,["#6B3A44","#E9DFC8","#E3D7BE","#B58E4A"],"Muy delgada, mangas de campana como alas, pelo de cometa, batuta."),
("LOS MUDOS","fieltro encapuchado · ambiente","(no hablan)",mudos,["#8A857F","#6F6A66","#A58AA8","#B08D4F"],"Raso, Plomo y Polilla: un botón de latón cosido donde iría la boca.")]
W=2400; cw=540; chh=900; top=230
Hh=top+2*chh+60+110
im=wood(W,Hh,11); d=ImageDraw.Draw(im)
text(d,(W//2,52),"PERSONAJES NUEVOS · HOJA DE SILUETAS",serif(52),PARCH,"mm")
text(d,(W//2,102),"Concepto 2D (siluetas y paleta). El modelo 3D de voxels se construye en las fases 2 y 3 del plan.",font("Italic",28),"#C8B58C","mm")
text(d,(W//2,150),"Todos nuevos: ninguno repite a los 25 golems, los animales ni los NPC que ya existen.",font("Italic",26),"#C8B58C","mm")
gap=(W-170-4*cw)/3
for i,(n,rol,fr,fn,pal,desc) in enumerate(CH):
    col=i%4; row=i//4; x0=int(85+col*(cw+gap)); y0=top+row*(chh+30)
    card(im,(x0,y0,x0+cw,y0+chh))
    # fondo
    bg=Image.new("RGB",(cw-40,520)); bd=ImageDraw.Draw(bg)
    c1,c2=H("#2B2230"),H("#5B4A52") if i not in (1,) else H("#3A2E22")
    cA=(H("#2C2430"),H("#6A5560")) 
    for yy in range(520):
        t=yy/520; bd.line([(0,yy),(cw,yy)],fill=tuple(int(cA[0][k]*(1-t)+cA[1][k]*t) for k in range(3)))
    bd.rectangle([0,440,cw,520],fill=(52,38,30))
    im.paste(bg,(x0+20,y0+20))
    OFF={5:(60,25),3:(15,30),4:(15,25),6:(-15,40)}; cv=Cv(cw-40,520,*OFF.get(i,(15,5))); fn(cv)
    cv.im=cv.im.resize((cv.im.width,cv.im.height))
    im.paste(cv.im,(x0+20,y0+20),cv.im)
    d=ImageDraw.Draw(im)
    text(d,(x0+cw//2,y0+575),n,font("Bold",36),INK,"mm"); text(d,(x0+cw//2,y0+612),rol,font("Italic",25),"#5A4630","mm")
    text(d,(x0+cw//2,y0+652),"«"+fr+"»",font("Medium",25),WAXR,"mm")
    yy=y0+690
    for l in wrap(d,desc,font("Medium",23),cw-70): text(d,(x0+cw//2,yy),l,font("Medium",23),INK,"mm"); yy+=30
    for k,p in enumerate(pal):
        px=x0+cw//2-len(pal)*34+k*68; rr(d,(px,y0+chh-80,px+58,y0+chh-30),10,p,INK,2)
im.save("/workspace/mixing-line-v5/historia/previews/04_personajes_nuevos_siluetas.jpg",quality=90)
print(im.size)
