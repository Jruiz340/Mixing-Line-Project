import sys; sys.path.insert(0,'/workspace/mixing-line-v5/historia/_gen')
from art import *
from datos_cap import CAPS, ACTOS
from datos_resto import CONCERTINOS
W,Hh=2400,1500
SHORT={'compas':'Golem del Compás','primavera':'Golem de Primavera','girasoles':'Golem de los Girasoles','cerezo':'Golem del Cerezo','bambu':'Golem de Bambú','selva':'Golem de la Selva','sabana':'Golem de la Sabana','desierto':'Golem del Desierto','oasis':'Golem del Oasis','oeste':'Golem del Cañón','playa':'Golem de la Playa','arrecife':'Golem del Arrecife','manglar':'Golem del Manglar','otono':'Golem de Otoño','luciernagas':'Golem de las Luciérnagas','pantano':'Golem del Pantano','hongos':'Golem de los Hongos','cristal':'Golem de Cristal','ruinas':'Golem de las Ruinas','volcan':'Golem del Volcán','tormenta':'Golem de la Tormenta','invierno':'Golem de Invierno','glaciar':'Golem del Glaciar','aurora':'Golem de la Aurora','montana':'Golem de la Montaña'}
JEFE={1:'Mudos Raso',2:'Mudos Plomo',3:'Don Sordina',4:'Mudos Polilla',5:'los 3 Mudos'}
im=wood(W,Hh,3); d=ImageDraw.Draw(im)
text(d,(W//2,52),"MIXING LINE  ·  LA ÚLTIMA NOTA",serif(54),PARCH,"mm")
text(d,(W//2,100),"Mapa del mundo y de la historia: 5 actos, 25 capítulos, un día entero",font("Italic",30),"#C8B58C","mm")
# franja del día + calderón
bx0,bx1,by0,by1=85,W-85,135,300
n=5; sw=(bx1-bx0)/n
for i in range(n):
    a=SKY[i+1]; x0=int(bx0+i*sw); x1=int(bx0+(i+1)*sw)
    for y in range(by0,by1):
        t=(y-by0)/(by1-by0); c=tuple(int(H(a[0])[k]*(1-t)+H(a[1])[k]*t) for k in range(3))
        d.line([(x0,y),(x1,y)],fill=c)
    # calderón: arco gris que se encoge
    sc=[1.0,0.8,0.6,0.4,0.25][i]
    cx=(x0+x1)//2; r=int(70*sc+8)
    d.arc([cx-r,by1-30-r,cx+r,by1-30+r],180,360,fill="#6F6A66",width=max(5,int(14*sc)))
    d.ellipse([cx-5,by1-48-int(20*sc),cx+5,by1-38-int(20*sc)],fill="#6F6A66")
    text(d,(cx,by0+22),["EL ALBA","EL MEDIODÍA","EL ATARDECER","LA NOCHE","LA CIMA"][i],font("Bold",30),"#2A1D14" if i not in (3,4) else "#F0E6CF","mm")
rr(d,(bx0,by0,bx1,by1),6,None,BRASS,3)
text(d,(bx0+8,by1+16),"el Calderón (arco gris del cielo) se encoge acto a acto y desaparece al final",font("Italic",24),"#C8B58C","lm")
# paneles de actos
py0,py1=340,1190; pw=420; gap=(W-170-5*pw)/4
cols=[]
for a in range(1,6):
    x0=int(85+(a-1)*(pw+gap)); x1=x0+pw; cols.append((x0,x1))
    card(im,(x0,py0,x1,py1))
    d=ImageDraw.Draw(im)
    A=ACTOS[a]
    text(d,((x0+x1)//2,py0+38),f"ACTO {['I','II','III','IV','V'][a-1]}",font("Bold",34),INK,"mm")
    text(d,((x0+x1)//2,py0+74),"«"+A['sub']+"»",font("Italic",26),"#5A4630","mm")
    text(d,((x0+x1)//2,py0+104),"Mentor/a: "+A['mentor'],font("Medium",24),"#5A4630","mm")
    caps=[c for c in CAPS if c['act']==a]
    ys=[py0+170+i*118 for i in range(5)]
    # camino
    pts=[(x0+70+(18 if i%2 else -6),ys[i]) for i in range(5)]
    k=[x for x in CONCERTINOS if x['act']==a][0]
    ky=py1-78; pts.append((x0+70,ky))
    for i in range(len(pts)-1):
        d.line([pts[i],pts[i+1]],fill=BRASS2,width=5)
    for i,c in enumerate(caps):
        x,y=pts[i]
        col=GCOL[c['golem']]
        d.ellipse([x-30,y-30,x+30,y+30],fill=col,outline=INK,width=3)
        text(d,(x,y),str(c['n']),font("Bold",30),"#1E1610","mm")
        nm=c['nivel']; f=font("Bold",26)
        lines=wrap(d,nm,f,pw-150)
        for j,l in enumerate(lines[:2]): text(d,(x+46,y-24+j*27),l,f,INK,"lm" if False else "la")
        text(d,(x+46,y+ (30 if len(lines)>1 else 6)),SHORT[c['golem']]+("  ·  ya existe" if c['existente'] else ""),font("Italic",21),"#6A5238","la")
    x,y=pts[-1]
    # estrella del concertino
    pts5=[]
    for i in range(10):
        rr_=34 if i%2==0 else 15; ang=-math.pi/2+i*math.pi/5; pts5.append((x+rr_*math.cos(ang),y+rr_*math.sin(ang)))
    d.polygon(pts5,fill=BRASS,outline=INK)
    text(d,(x+46,y-18),k['nombre'],font("Bold",26),INK,"la")
    text(d,(x+46,y+12),"remix de los 5 · jefe: "+JEFE[a],font("Italic",21),"#6A5238","la")
# flechas entre paneles
for a in range(4):
    x=cols[a][1]; d.line([(x+4,py0+420),(cols[a+1][0]-4,py0+420)],fill=BRASS,width=6)
    d.polygon([(cols[a+1][0]-4,py0+420),(cols[a+1][0]-22,py0+408),(cols[a+1][0]-22,py0+432)],fill=BRASS)
# banda inferior: prólogo, final, bis y lobby
by=1215
card(im,(85,by,W-85,1470))
d=ImageDraw.Draw(im)
text(d,(120,by+30),"PRÓLOGO  Tutorial  →  ACTOS I–V  →  LA ÚLTIMA NOTA  →  BIS",font("Bold",32),INK,"lm")
text(d,(120,by+72),"33 niveles: 1 prólogo + 25 capítulos + 5 Concertinos + 1 final + 1 bis.  Ya existen 3: Tutorial, Teclas de Marfil y Ciudad de Neón.",font("Medium",24),"#5A4630","lm")
# gran teclado
kx0=120; kx1=W-120; ky0=by+105; ky1=by+195
kw=(kx1-kx0)/15  # 15 teclas blancas
import itertools
whites=[0,2,4,5,7,9,11]
white_i=0; chap_of_semi={}
# 25 teclas: semitonos 0..24
wx={}
for s in range(25):
    if (s%12) not in (1,3,6,8,10):
        wx[s]=kx0+white_i*kw; white_i+=1
for s in range(25):
    c=CAPS[s]; a=c['act']
    if s in wx:
        x=wx[s]; d.rectangle([x,ky0,x+kw-3,ky1],fill=tuple(int(v*0.55+ H("#FFFFFF")[0]*0.0) for v in H(GCOL[c['golem']]))) if False else d.rectangle([x,ky0,x+kw-3,ky1],fill=GCOL[c['golem']],outline=INK)
        text(d,(x+kw/2-1,ky1-18),str(c['n']),font("Bold",22),INK,"mm")
for s in range(25):
    if s not in wx:
        c=CAPS[s]; x=wx[s-1]+kw-17
        d.rectangle([x,ky0,x+30,ky0+55],fill="#241A12",outline=GCOL[c['golem']],width=3)
        text(d,(x+15,ky0+40),str(c['n']),font("Bold",20),"#E4D5B0","mm")
text(d,(120,by+222),"El Gran Teclado de la plaza: 25 teclas (15 blancas, 10 negras) = 25 Guardianes. Cada capítulo completado enciende su tecla.",font("Medium",24),"#5A4630","lm")
# zonas
im.save("/workspace/mixing-line-v5/historia/previews/01_mapa_del_mundo.jpg",quality=90)
print(im.size)
