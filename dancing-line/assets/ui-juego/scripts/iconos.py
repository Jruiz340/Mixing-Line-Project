# Original monochrome line icons (white, tint with ImageColor3). Grid 128px, stroke 10px, rounded caps.
import os, math
from PIL import Image, ImageDraw
S=512; K=S/128; SW=int(10*K)   # stroke
OUT="/workspace/ui-juego/iconos"
W=(255,255,255,255)
class I:
    def __init__(s): s.im=Image.new("RGBA",(S,S),(0,0,0,0)); s.d=ImageDraw.Draw(s.im)
    def p(s,pts): return [(x*K,y*K) for x,y in pts]
    def line(s,pts,w=None):
        w=w or SW; P=s.p(pts); s.d.line(P,fill=W,width=w,joint="curve")
        for x,y in (P[0],P[-1]): s.d.ellipse((x-w/2,y-w/2,x+w/2,y+w/2),fill=W)
    def poly(s,pts,fill=True,w=None):
        P=s.p(pts)
        if fill: s.d.polygon(P,fill=W)
        else:
            s.d.line(P+[P[0]],fill=W,width=w or SW,joint="curve")
            for x,y in P: r=(w or SW)/2; s.d.ellipse((x-r,y-r,x+r,y+r),fill=W)
    def circ(s,cx,cy,r,fill=False,w=None):
        b=(  (cx-r)*K,(cy-r)*K,(cx+r)*K,(cy+r)*K)
        if fill: s.d.ellipse(b,fill=W)
        else: s.d.ellipse(b,outline=W,width=w or SW)
    def rect(s,x0,y0,x1,y1,r=12,fill=False,w=None):
        b=(x0*K,y0*K,x1*K,y1*K)
        if fill: s.d.rounded_rectangle(b,radius=r*K,fill=W)
        else: s.d.rounded_rectangle(b,radius=r*K,outline=W,width=w or SW)
    def arc(s,cx,cy,r,a0,a1,w=None):
        s.d.arc(((cx-r)*K,(cy-r)*K,(cx+r)*K,(cy+r)*K),a0,a1,fill=W,width=w or SW)
    def cut(s,shape_fn):
        m=Image.new("L",(S,S),0); shape_fn(ImageDraw.Draw(m)); a=s.im.split()[3]
        from PIL import ImageChops; s.im.putalpha(ImageChops.subtract(a,m))
    def save(s,name):
        s.im.resize((128,128),Image.LANCZOS).save(f"{OUT}/ic_{name}.png")
def star(cx,cy,R,r,n=5,rot=-90):
    return [(cx+(R if i%2==0 else r)*math.cos(math.radians(rot+i*180/n)),cy+(R if i%2==0 else r)*math.sin(math.radians(rot+i*180/n))) for i in range(2*n)]
ICONS={}
def ic(f): ICONS[f.__name__]=f; return f
@ic
def tienda(i):  # storefront with awning
    i.line([(20,44),(28,22),(100,22),(108,44)]); i.line([(20,44),(108,44)])
    for x in (38,56,74,92): i.arc(x-9,44,9,0,180)
    i.arc(29-9,44,9,0,180) if False else None
    i.line([(26,56),(26,106),(102,106),(102,56)]); i.rect(52,74,76,106,r=4)
@ic
def premium(i):  # gem
    i.poly([(34,26),(94,26),(112,50),(64,108),(16,50)],fill=False); i.line([(16,50),(112,50)]); i.line([(46,50),(64,108),(82,50)]); i.line([(46,50),(56,26)]); i.line([(82,50),(72,26)])
@ic
def logros(i):  # trophy
    i.line([(38,22),(90,22),(88,56)]); i.arc(64,46,26,0,180); i.line([(38,22),(40,56)])
    i.arc(30,40,12,90,270); i.arc(98,40,12,270,90); i.line([(64,72),(64,92)]); i.line([(44,106),(84,106)]); i.line([(50,92),(78,92)])
@ic
def records(i):  # bar chart
    i.rect(18,64,42,106,r=6); i.rect(52,24,76,106,r=6); i.rect(86,46,110,106,r=6)
@ic
def comunidad(i):  # two people
    i.circ(46,44,16); i.arc(46,108,34,200,340); i.circ(88,48,13); i.arc(90,104,26,220,320)
@ic
def perfil(i):
    i.circ(64,42,20); i.arc(64,118,44,205,335)
@ic
def editor(i):  # pencil
    i.poly([(28,100),(32,80),(86,26),(102,42),(48,96)],fill=False); i.line([(76,36),(92,52)])
@ic
def revisar(i):  # clipboard check
    i.rect(26,24,102,110,r=12); i.rect(46,14,82,32,r=6,fill=True); i.line([(44,70),(58,84),(86,56)])
@ic
def mapear(i):  # note + path
    i.line([(14,100),(40,100),(40,74),(66,74)],w=int(8*K)); i.circ(84,90,11,fill=True); i.line([(94,90),(94,30),(114,38)])
@ic
def dueno(i):  # key
    i.circ(40,64,20); i.line([(60,64),(112,64)]); i.line([(96,64),(96,82)]); i.line([(110,64),(110,78)])
@ic
def creador(i):  # wrench
    i.circ(80,40,22); i.cut(lambda d:d.polygon([(80*K,40*K),(116*K,4*K),(124*K,40*K)],fill=255)); i.line([(64,56),(22,98)],w=int(16*K))
@ic
def nota(i):
    i.circ(42,92,16,fill=True); i.line([(56,92),(56,22),(96,36),(96,52)])
@ic
def corazon(i):
    import math as m
    pts=[(64+40*16*m.sin(t)**3/16, 66-(13*m.cos(t)-5*m.cos(2*t)-2*m.cos(3*t)-m.cos(4*t))*2.8) for t in [k*2*m.pi/80 for k in range(80)]]
    i.poly(pts,fill=True)
@ic
def mas(i): i.line([(64,26),(64,102)]); i.line([(26,64),(102,64)])
@ic
def jugar(i): i.poly([(40,24),(104,64),(40,104)],fill=True)
@ic
def casa(i): i.line([(16,62),(64,20),(112,62)]); i.line([(30,52),(30,106),(98,106),(98,52)]); i.rect(54,74,74,106,r=4)
@ic
def niveles(i):  # map pin path
    i.line([(18,104),(44,104),(44,64),(84,64),(84,30),(110,30)])
    i.circ(18,104,9,fill=True); i.circ(110,30,9,fill=True)
@ic
def chevron_izq(i): i.line([(78,24),(38,64),(78,104)])
@ic
def chevron_der(i): i.line([(50,24),(90,64),(50,104)])
@ic
def chevron_abajo(i): i.line([(24,48),(64,88),(104,48)])
@ic
def chevron_arriba(i): i.line([(24,80),(64,40),(104,80)])
@ic
def cerrar(i): i.line([(32,32),(96,96)]); i.line([(96,32),(32,96)])
@ic
def reloj(i): i.circ(64,64,44); i.line([(64,38),(64,64),(84,76)])
@ic
def estrella(i): i.poly(star(64,66,48,20),fill=True)
@ic
def estrella_vacia(i): i.poly(star(64,66,46,20),fill=False,w=int(8*K))
@ic
def corona(i): i.poly([(18,40),(42,62),(64,28),(86,62),(110,40),(100,96),(28,96)],fill=True)
@ic
def diamante(i): i.poly([(34,28),(94,28),(112,52),(64,108),(16,52)],fill=True); i.cut(lambda d:(d.line([(16*K,52*K),(112*K,52*K)],fill=255,width=int(6*K)),d.line([(46*K,52*K),(64*K,108*K),(82*K,52*K)],fill=255,width=int(6*K))))
@ic
def check(i): i.line([(24,66),(52,94),(104,36)])
@ic
def candado(i): i.rect(24,58,104,110,r=14,fill=True); i.arc(64,52,24,180,360); i.line([(40,52),(40,60)]); i.line([(88,52),(88,60)])
@ic
def codigo(i): i.line([(42,32),(14,64),(42,96)]); i.line([(86,32),(114,64),(86,96)]); i.line([(74,24),(54,104)])
@ic
def copiar(i): i.rect(42,42,108,108,r=12); i.line([(28,86),(20,86),(20,20),(86,20),(86,28)])
@ic
def papelera(i): i.line([(18,32),(110,32)]); i.line([(48,32),(52,18),(76,18),(80,32)]); i.line([(28,32),(34,108),(94,108),(100,32)]); i.line([(54,52),(54,88)]); i.line([(74,52),(74,88)])
@ic
def mas_opciones(i):
    for x in (28,64,100): i.circ(x,64,10,fill=True)
@ic
def guia(i):  # turn arrow
    i.line([(30,108),(30,60),(84,60)]); i.line([(70,42),(90,60),(70,78)])
@ic
def linea(i): i.line([(12,96),(44,96),(44,64),(80,64),(80,32),(116,32)],w=int(14*K))
@ic
def musica(i): i.circ(34,94,14,fill=True); i.circ(94,82,14,fill=True); i.line([(46,94),(46,30),(106,18),(106,82)]); i.line([(46,46),(106,34)])
@ic
def volumen(i): i.poly([(18,48),(40,48),(66,24),(66,104),(40,80),(18,80)],fill=True); i.arc(70,64,22,-50,50); i.arc(70,64,40,-50,50)
@ic
def caida(i): i.line([(24,30),(54,60),(74,44),(104,80)]); i.line([(104,56),(104,80),(80,80)])
@ic
def bandera(i): i.line([(28,112),(28,18)]); i.poly([(28,20),(104,20),(88,42),(104,64),(28,64)],fill=False)
@ic
def partidas(i):  # gamepad
    i.rect(10,40,118,98,r=28); i.line([(36,60),(36,80)]); i.line([(26,70),(46,70)]); i.circ(86,62,6,fill=True); i.circ(98,76,6,fill=True)
@ic
def fuego(i):
    i.poly([(64,14),(90,46),(98,76),(88,100),(64,112),(40,100),(30,76),(40,54),(52,64),(56,40)],fill=False)
@ic
def fama(i): i.circ(64,52,34); i.poly(star(64,52,18,8),fill=True); i.line([(44,80),(36,114),(64,100),(92,114),(84,80)])
@ic
def cofre(i): i.rect(16,50,112,106,r=10); i.line([(16,50),(20,30),(108,30),(112,50)]); i.rect(54,60,74,80,r=4,fill=True)
@ic
def rayo(i): i.poly([(72,10),(28,72),(60,72),(52,118),(100,52),(68,52)],fill=True)
@ic
def regalo(i): i.rect(20,52,108,108,r=10); i.rect(14,36,114,56,r=8); i.line([(64,36),(64,108)]); i.arc(48,30,14,180,20); i.arc(80,30,14,160,360)
@ic
def etiqueta(i): i.poly([(60,14),(112,14),(112,66),(58,118),(10,70)],fill=False); i.circ(88,38,8,fill=True)
@ic
def gafas(i): i.circ(36,66,22); i.circ(92,66,22); i.line([(58,62),(70,62)]); i.line([(14,58),(8,44)]); i.line([(114,58),(120,44)])
@ic
def acero(i):  # shield
    i.poly([(64,14),(106,30),(102,72),(64,112),(26,72),(22,30)],fill=False)
@ic
def neon(i): i.line([(14,100),(46,100),(46,64),(82,64),(82,28),(114,28)],w=int(12*K))
@ic
def info(i): i.circ(64,64,46); i.circ(64,40,7,fill=True); i.line([(64,60),(64,92)])
@ic
def persona_sola(i): i.circ(64,40,18); i.arc(64,112,40,205,335)
@ic
def buscar(i): i.circ(54,54,32); i.line([(78,78),(108,108)])
@ic
def proximamente(i): i.circ(64,64,46); i.line([(64,36),(64,64),(84,78)])
def build():
    os.makedirs(OUT,exist_ok=True)
    for n,f in ICONS.items():
        x=I(); f(x); x.save(n)
    return list(ICONS)
if __name__=="__main__": print(len(build()))
