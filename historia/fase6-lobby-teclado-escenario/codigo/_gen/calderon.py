# Zona 3D «El Calderón en el cielo» (Lobby 1): la fermata gigante de fieltro gris (arco con un punto) que encoge acto a acto: 100 % -> 80 -> 60 -> 40 -> 25 -> desaparece.
# Marco LOCAL: origen = centro de la base del arco (en el cielo); X derecha, Y arriba, el arco mira a +Z (a la plaza). Escala 1.0 = 140 studs de ancho.
# Se escala en ejecución con ConstruirLobby1.Calderon.escala(zona, k) (StoryData.CALDERON_ESCALA[actosCompletos]).
import math, os, sys, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from base import *
Zc = Zona("zona_calderon", "Zona · El Calderón en el cielo", "CalderonData")
rnd = random.Random(7)
A_, B_, DEP, TMAX, TMIN = 70.0, 48.0, 9.0, 15.0, 3.6
N = 44
FIELT = ["#8D857C", "#9A928A", "#7F776F", "#A39B92"]
def tg(th): return math.degrees(math.atan2(B_*math.cos(th), -A_*math.sin(th)))
for i in range(N):
    th0, th1 = math.pi*i/N, math.pi*(i + 1)/N; th = (th0 + th1)/2
    x, y = A_*math.cos(th), B_*math.sin(th); x0, y0, x1, y1 = A_*math.cos(th0), B_*math.sin(th0), A_*math.cos(th1), B_*math.sin(th1)
    L = math.hypot(x1 - x0, y1 - y0)*1.16
    t = TMIN + (TMAX - TMIN)*(math.sin(th)**1.8)
    ang = tg(th); nx, ny = -math.sin(math.radians(ang)), math.cos(math.radians(ang))      # normal hacia fuera (arriba)
    if ny < 0: nx, ny = -nx, -ny
    Zc.part("Arco", (L, t, DEP), (x, y, 0), FIELT[i % 4], "Fabric", rot=(0, 0, ang), grupo="Arco")
    Zc.part("Arco_Lomo", (L*0.92, t*0.34, DEP*0.8), (x + nx*t*0.52, y + ny*t*0.52, 0), FIELT[(i + 2) % 4], "Fabric", rot=(0, 0, ang), grupo="Arco")
    Zc.part("Arco_Pliegue", (L*0.98, t*0.12, DEP*1.04), (x - nx*t*0.18, y - ny*t*0.18, 0), "#6F675F", "Fabric", rot=(0, 0, ang), grupo="Arco")
    if i % 2 == 0:   # pelusa de fieltro (cubitos) en el lomo
        for q in range(2):
            Zc.part("Arco_Pelusa", (1.1, 1.1, 1.1), (x + nx*(t*0.78 + rnd.uniform(0, 0.7)) + rnd.uniform(-1.4, 1.4), y + ny*(t*0.78 + rnd.uniform(0, 0.7)), rnd.uniform(-DEP*0.42, DEP*0.42)),
                    FIELT[(i + q) % 4], "Fabric", rot=(rnd.uniform(0, 40), rnd.uniform(0, 40), rnd.uniform(0, 40)), grupo="Arco")
# puntas del arco caídas (borlas de fieltro)
for sx in (-1, 1):
    for j in range(5):
        Zc.part("Arco_Flecos", (1.6, 5.0 - j*0.6, 1.6), (sx*(A_ - 0.2 + (j - 2)*0.0), -2.2 - j*0.0 - 2.0*0, (j - 2)*1.6), "#8D857C", "Fabric", grupo="Arco")
# el punto (bola de fieltro) y su aro
DOT_Y = 28.0
Zc.bola("Punto", 12.0, (0, DOT_Y, 0), "#938B82", "Fabric", grupo="Punto")
Zc.bola("Punto_Pelusa", 6.0, (2.4, DOT_Y + 3.4, 3.4), "#A39B92", "Fabric", grupo="Punto")
Zc.part("Punto_Aro", (0.8, 15.2, 15.2), (0, DOT_Y, 0), "#6F675F", "Fabric", rot=(0, 0, 0), shape="Cylinder", grupo="Punto") if False else None
# silueta dorada de Madama Batuta dentro del arco (final del Gran Concertino); oculta por defecto
SIL = dict(grupo="Silueta", rol="silueta", oculto=True, transparency=0.25)
def sil(nm, sz, c, **kw): Zc.part(nm, sz, c, "#F2C14E", "Neon", **{**SIL, **kw})
sil("Sil_Falda", (7.0, 9.0, 4.0), (0, 8.0, 0)); sil("Sil_Torso", (4.6, 6.0, 3.2), (0, 15.5, 0)); sil("Sil_Hombros", (7.4, 1.4, 3.2), (0, 18.6, 0))
Zc.bola("Sil_Cabeza", 4.4, (0, 21.6, 0), "#F2C14E", "Neon", **SIL); sil("Sil_Moño", (3.0, 1.6, 2.4), (0, 24.0, 0))
sil("Sil_BrazoL", (1.4, 7.0, 1.4), (-4.8, 16.6, 0), rot=(0, 0, 18)); sil("Sil_BrazoR", (1.4, 8.0, 1.4), (5.6, 20.0, 0), rot=(0, 0, -40)); sil("Sil_Batuta", (0.5, 10.0, 0.5), (9.6, 26.2, 0), rot=(0, 0, -40))
# gotas de fieltro derritiéndose (Concierto del Foso): ocultas
for k in range(14):
    xx = -50 + k*7.7 + rnd.uniform(-2, 2); th = math.acos(max(-1, min(1, xx/A_))); yy = B_*math.sin(th) - TMAX*0.4*math.sin(th)
    Zc.part("Gota", (1.6, 3.2 + rnd.uniform(0, 3), 1.6), (xx, yy*0.9 - 4, rnd.uniform(-3, 3)), "#8D857C", "Fabric", grupo="Gotas", rol="gota", oculto=True)
# anclas
Zc.ancla("Calderon_Centro", (0, 0, 0), None, desc="centro de la base del arco (las escalas se aplican alrededor de este punto)")
Zc.ancla("Calderon_Punto", (0, DOT_Y, 0), None, desc="el punto de la fermata")
Zc.ancla("Batuta_Silueta", (0, 14, 0), (0, 14, 60), desc="silueta dorada de Madama Batuta dentro del arco (estado 5 / Gran Concertino)")
Zc.ancla("Camara_Contra_Calderon", (0, -100, 150), (0, 34, 0), fov=50, desc="CONTRA mirando arriba al Calderón (escala 1.0; acércala o aléjala con la escala)")
Zc.ancla("Camara_PG_Cielo", (0, -40, 260), (0, 26, 0), fov=60, desc="PG del cielo con el arco entero")
Zc.ancla("Gotas_Origen", (0, B_ - 6, 0), None, desc="de aquí gotea el fieltro derretido (Gotas)")
Zc.extra["escalas"] = {0: 1.0, 1: 0.8, 2: 0.6, 3: 0.4, 4: 0.25, 5: 0.0}
Zc.extra["dimensiones"] = dict(ancho=2*A_, alto=B_ + TMAX/2, profundidad=DEP)
if __name__ == "__main__":
    Zc.guardar(["-- Marco LOCAL del Calderón (escala 1.0 = 140 studs de ancho). Escala a k con Calderon.escala(zona, k): sizes y centers * k alrededor de Calderon_Centro; k = 0 lo oculta.",
                "-- Z.ESCALAS[actosCompletos] = StoryData.CALDERON_ESCALA. Part.oculto = solo con Calderon.silueta(true) (Madama Batuta dorada) / Calderon.gotas(true)."])
