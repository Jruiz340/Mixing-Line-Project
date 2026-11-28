import sys; sys.path.insert(0,'/workspace/mixing-line-v5/historia/_gen')
from art import *
from datos_cap import CAPS, ACTOS
from gen_md import nota_full, tecla
R="/workspace/mixing-line-v4/golems/render/%s_heroe.png"
W=2400; cw=440; ch=520; top=210
Hh=top+5*ch+330
im=wood(W,Hh,9); d=ImageDraw.Draw(im)
text(d,(W//2,52),"LOS 25 GUARDIANES · LAS 25 TECLAS",serif(52),PARCH,"mm")
text(d,(W//2,102),"Cada golem es una tecla del Gran Teclado (Do3 a Do5) y el guardián de un capítulo",font("Italic",28),"#C8B58C","mm")
gap=(W-170-5*cw)/4
for a in range(1,6):
    x0=int(85+(a-1)*(cw+gap))
    A=ACTOS[a]
    rr(d,(x0,140,x0+cw,190),14,SKY[a][0],BRASS2,3)
    text(d,(x0+cw//2,165),"ACTO %s · %s"%(['I','II','III','IV','V'][a-1],A['nombre'].upper()),font("Bold",28),"#1E1610" if a not in (4,5) else "#F0E6CF","mm")
    for i,c in enumerate([x for x in CAPS if x['act']==a]):
        y0=top+i*ch
        card(im,(x0,y0,x0+cw,y0+ch-14),"#D8C8A2",14)
        g=Image.open(R%c['golem']).convert("RGB"); g=g.resize((cw-30,int((cw-30)*g.height/g.width)),Image.LANCZOS)
        g=g.crop((0,30,g.width,30+ch-120))
        m=Image.new("L",g.size,0); ImageDraw.Draw(m).rounded_rectangle((0,0,g.width-1,g.height-1),12,fill=255)
        im.paste(g,(x0+15,y0+15),m)
        d=ImageDraw.Draw(im)
        i_=c['n']-1
        seal(d,(x0+38,y0+38),20,WAXR); text(d,(x0+38,y0+38),str(c['n']),font("Bold",24),"#F0E6CF","mm")
        text(d,(x0+cw//2,y0+ch-92),c['gnombre'],font("Bold",27),INK,"mm")
        text(d,(x0+cw//2,y0+ch-62),c['nivel'],font("Italic",23),"#5A4630","mm")
        text(d,(x0+cw-18,y0+30),nota_full(i_).replace("♯","#"),font("Bold",26),"#F0E6CF","rm")
# teclado
ky0=top+5*ch+40
text(d,(W//2,ky0-10),"EL GRAN TECLADO",font("Bold",34),PARCH,"mm")
kx0=120; kx1=W-120; kw=(kx1-kx0)/15; ky=ky0+30
wx={};wi=0
for s in range(25):
    if (s%12) not in (1,3,6,8,10): wx[s]=kx0+wi*kw; wi+=1
for s in range(25):
    if s in wx:
        c=CAPS[s]; x=wx[s]; d.rectangle([x,ky,x+kw-4,ky+210],fill=GCOL[c['golem']],outline=INK,width=3)
        text(d,(x+kw/2-2,ky+190),str(c['n']),font("Bold",28),INK,"mm")
for s in range(25):
    if s not in wx:
        c=CAPS[s]; x=wx[s-1]+kw-22
        d.rectangle([x,ky,x+40,ky+130],fill="#201710",outline=GCOL[c['golem']],width=4); text(d,(x+20,ky+108),str(c['n']),font("Bold",24),"#E4D5B0","mm")
text(d,(W//2,ky+245),"15 teclas blancas + 10 negras. Al completar un capítulo su tecla se enciende y suena su nota.",font("Italic",26),"#C8B58C","mm")
im.save("/workspace/mixing-line-v5/historia/previews/03_los_25_guardianes.jpg",quality=88)
print(im.size)
