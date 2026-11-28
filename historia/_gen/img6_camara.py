import sys,math; sys.path.insert(0,'/workspace/mixing-line-v5/historia/_gen')
from art import *
W=2400; cw=720; chh=520
SH=[("PG","general","situar el lugar y el Calderón","dist 60–90 · alto 20–30 · Fov 55–65"),
("PM","medio","personajes hablando","dist 10–14 · alto 3.5–5 · Fov 45"),
("PP","primer plano","un gesto, un objeto, una mano","dist 4–6 · alto 3–4 · Fov 35–38"),
("CONTRA","contrapicado","Sordina, golems enormes, el Calderón","dist 12–16 · mira arriba · Roll ±3°"),
("PICADO","picado","estatuas dormidas, Teclado, trampillas","dist 12–16 · alto 12–16 · Fov 50"),
("DOLLY","revelar","acercar o alejar, ease in/out","d1→d2 en N≥8 golpes"),
("ÓRBITA","giro","el Dúo, la despedida","40–90° en 8–16 golpes · Fov 45"),
("PAN","barrido","seguir un cable o una fila","de ancla a ancla · dist 40"),
("RESPIRO","pausa","pausa emocional","PM con avance de 1 stud por golpe")]
Hh=210+3*(chh+25)+260
im=wood(W,Hh,17); d=ImageDraw.Draw(im)
text(d,(W//2,52),"LENGUAJE DE CÁMARA DE LAS ESCENAS",serif(52),PARCH,"mm")
text(d,(W//2,102),"Cortes en el golpe · mínimo 4 golpes por plano · letterbox 2.35:1 · Fov 35–65 · Shake solo en Concertinos y despertares",font("Italic",26),"#C8B58C","mm")
gap=(W-170-3*cw)/2
def person(d,x,y,s,c="#8A6B47"):
    d.rectangle([x-12*s,y-70*s,x+12*s,y-46*s],fill=c); d.rectangle([x-16*s,y-46*s,x+16*s,y],fill=c)
for i,(a,b,c_,dd_) in enumerate(SH):
    col=i%3; row=i//3; x0=int(85+col*(cw+gap)); y0=150+row*(chh+25)
    card(im,(x0,y0,x0+cw,y0+chh)); d=ImageDraw.Draw(im)
    # viñeta 2.35:1
    vw=cw-40; vh=int(vw/2.35); vx=x0+20; vy=y0+20
    d.rectangle([vx,vy,vx+vw,vy+vh],fill="#4A5A6A")
    d.rectangle([vx,vy+vh*0.62,vx+vw,vy+vh],fill="#3A2E24")
    cx=vx+vw/2; gy=vy+vh*0.8
    if a=="PG":
        d.arc([cx-90,vy+8,cx+90,vy+160],180,360,fill="#9A948E",width=8); person(d,cx,gy,0.6)
        for k in range(-3,4): d.rectangle([cx+k*60-8,gy-22,cx+k*60+8,gy],fill="#B8964E")
    elif a=="PM": person(d,cx-60,gy+30,2.0); person(d,cx+60,gy+30,1.8,"#58654A")
    elif a=="PP": d.ellipse([cx-70,vy+20,cx+70,vy+vh-10],fill="#C9A67E"); d.ellipse([cx-30,vy+vh*0.35,cx-12,vy+vh*0.5],fill="#2A1D14"); d.ellipse([cx+12,vy+vh*0.35,cx+30,vy+vh*0.5],fill="#2A1D14")
    elif a=="CONTRA":
        d.polygon([(cx-40,vy+vh),(cx+40,vy+vh),(cx+18,vy+10),(cx-18,vy+10)],fill="#4F2B35"); d.rectangle([cx-14,vy+8,cx+14,vy+30],fill="#7A746E")
    elif a=="PICADO":
        for k in range(7): d.rectangle([cx-150+k*44,vy+60,cx-150+k*44+38,vy+vh-20],fill="#E9DFC8" if k not in (1,3,5) else "#201710")
        person(d,cx,gy+10,0.9)
    elif a=="DOLLY":
        for k,(sc_,al) in enumerate([(0.5,120),(0.9,190),(1.4,255)]):
            r=40*sc_*1.5; d.rectangle([cx-r-100+k*100,gy-2*r,cx+r-100+k*100,gy],outline="#E9DFC8",width=3)
        d.line([(vx+30,vy+vh-20),(vx+vw-60,vy+vh-20)],fill="#B08D4F",width=5); d.polygon([(vx+vw-60,vy+vh-20),(vx+vw-80,vy+vh-32),(vx+vw-80,vy+vh-8)],fill="#B08D4F")
    elif a=="ÓRBITA":
        d.ellipse([cx-120,vy+30,cx+120,vy+vh-30],outline="#B08D4F",width=4); person(d,cx,gy-10,0.9)
        d.polygon([(cx+120,vy+vh/2),(cx+104,vy+vh/2-14),(cx+136,vy+vh/2-14)],fill="#B08D4F")
    elif a=="PAN":
        d.line([(vx,vy+60),(vx+vw,vy+90)],fill="#6F6A66",width=4)
        for k in range(5): d.rectangle([vx+60+k*120,vy+60+k*6,vx+90+k*120,vy+120+k*6],fill="#6B4A2E")
        d.rectangle([vx+vw*0.28,vy+10,vx+vw*0.72,vy+vh-10],outline="#E9DFC8",width=3)
    elif a=="RESPIRO":
        person(d,cx,gy+20,1.8); d.ellipse([cx-60,vy+20,cx+60,vy+60],outline="#E9DFC8",width=2)
    text(d,(x0+cw//2,y0+vh+70),a,font("Bold",42),INK,"mm"); text(d,(x0+cw//2,y0+vh+112),b+" · "+c_,font("Medium",25),"#5A4630","mm")
    text(d,(x0+cw//2,y0+vh+150),dd_,font("Italic",24),WAXR,"mm")
y=150+3*(chh+25)
card(im,(85,y,W-85,y+215)); d=ImageDraw.Draw(im)
text(d,(W//2,y+34),"Cómo se escribe una escena (StoryData.escenas)",font("Bold",30),INK,"mm")
text(d,(W//2,y+85),"{ t = 0, dur = 8, plano = \"PG\", sujeto = \"Plaza\", fov = 60 }, { t = 8, dur = 8, plano = \"PICADO\", sujeto = \"Teclado\", mov = { dolly = {16, 12} } }",font("Medium",23),INK,"mm")
text(d,(W//2,y+135),"Se traduce a atributos del Stage: CameraKey · SkyKey · Offset · Fov · Blend · Roll · Shake · Tint · Emit",font("Medium",25),"#5A4630","mm")
text(d,(W//2,y+178),"[CONFIRMAR CON CLAUDE] cómo el Stage actual lee estos atributos antes de implementar.",font("Italic",24),WAXR,"mm")
im.save("/workspace/mixing-line-v5/historia/previews/06_lenguaje_de_camara.jpg",quality=90); print(im.size)
