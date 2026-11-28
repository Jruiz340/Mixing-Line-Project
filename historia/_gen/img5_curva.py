import sys; sys.path.insert(0,'/workspace/mixing-line-v5/historia/_gen')
from art import *
from datos_cap import CAPS,ACTOS
W,Hh=2400,1300
im=wood(W,Hh,13); d=ImageDraw.Draw(im)
text(d,(W//2,52),"UN DÍA ENTERO · LA CURVA DE LA HISTORIA",serif(52),PARCH,"mm")
text(d,(W//2,102),"Cielo, tempo (bpm) y miedo de cada acto. El Calderón (arco gris) se encoge acto a acto.",font("Italic",27),"#C8B58C","mm")
card(im,(85,150,W-85,760)); d=ImageDraw.Draw(im)
x0,x1=170,W-170; y0,y1=230,700
# cielos
for a in range(1,6):
    xa=x0+(a-1)*(x1-x0)/5; xb=x0+a*(x1-x0)/5
    d.rectangle([xa,y0,xb,y1],fill=SKY[a][0])
    for yy in range(int(y0),int(y1)):
        t=(yy-y0)/(y1-y0); c1=H(SKY[a][0]); c2=H(SKY[a][1]); d.line([(xa,yy),(xb,yy)],fill=tuple(int(c1[k]*(1-t)+c2[k]*t) for k in range(3)))
    text(d,((xa+xb)/2,y0+34),"ACTO %s · %s"%(['I','II','III','IV','V'][a-1],ACTOS[a]['nombre'].upper()),font("Bold",28),"#1E1610" if a<4 else "#F0E6CF","mm")
    # calderon
    r=[70,58,44,28,16][a-1]; cx=(xa+xb)/2; cy=y0+130
    d.arc([cx-r,cy-r,cx+r,cy+r],180,360,fill="#6A645E",width=9); d.ellipse([cx-7,cy+r*0.3-7,cx+7,cy+r*0.3+7],fill="#6A645E")
# bpm
allb=[(c['bpm'][0]+c['bpm'][1])/2 for c in CAPS]
lo,hi=70,146
def P(i,v): return (x0+(i+0.5)*(x1-x0)/25, y1-20-(v-lo)/(hi-lo)*(y1-y0-190))
pts=[P(i,v) for i,v in enumerate(allb)]
for g in (80,100,120,140):
    yy=P(0,g)[1]; d.line([(x0,yy),(x1,yy)],fill=(0,0,0,40) if False else "#00000030",width=1); text(d,(x0-8,yy),str(g),font("Medium",20),"#3A2A1A","rm")
d.line(pts,fill="#2A1D14",width=7,joint="curve")
for i,(p,c) in enumerate(zip(pts,CAPS)):
    d.ellipse([p[0]-14,p[1]-14,p[0]+14,p[1]+14],fill=GCOL[c['golem']],outline="#2A1D14",width=3); text(d,p,str(c['n']),font("Bold",16),"#1E1610","mm")
text(d,(x0+10,y1-22),"bpm (tempo medio del capítulo)",font("Italic",22),"#2A1D14","lm")
# miedos
card(im,(85,790,W-85,1230)); d=ImageDraw.Draw(im)
text(d,(W//2,830),"EL MIEDO QUE ENSEÑA CADA ACTO",font("Bold",32),INK,"mm")
cw_=(W-220-64)/5
for a in range(1,6):
    A=ACTOS[a]; xa=110+(a-1)*(cw_+16)
    rr(d,(xa,870,xa+cw_,1205),16,PARCH2,BRASS2,2)
    text(d,(xa+cw_/2,905),"ACTO %s · %s"%(['I','II','III','IV','V'][a-1],A['nombre'].upper()),font("Bold",25),INK,"mm")
    text(d,(xa+cw_/2,945),A['sub'],font("Italic",23),"#5A4630","mm")
    text(d,(xa+cw_/2,1000),"«"+A['miedo']+"»",font("Bold",28),WAXR,"mm")
    text(d,(xa+cw_/2,1055),"Mentor/a: "+A['mentor'],font("Medium",23),INK,"mm")
    text(d,(xa+cw_/2,1095),"bpm %d–%d"%A['bpm'],font("Medium",23),INK,"mm")
    text(d,(xa+cw_/2,1135),A['concertino'],font("Italic",22),"#5A4630","mm")
im.save("/workspace/mixing-line-v5/historia/previews/05_curva_del_dia.jpg",quality=90)
