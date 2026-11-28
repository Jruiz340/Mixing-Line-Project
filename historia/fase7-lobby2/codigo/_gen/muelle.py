# Zona 3D «Muelle de la Capitana» (Lobby 2): embarcadero junto al lago con La Corchea, el Diapasón monumental y 5 farolillos (capítulos del Acto III).
# Marco LOCAL: origen = centro de la orilla en el arranque del muelle; el muelle se adentra hacia -Z (lago); +Z = tierra/plaza.
# Estado global = actos completos 0..5 (E6 índice = estado); la zona se abre con StoryData.DESBLOQUEOS «zona_muelle» (concertino_mediodia).
# Listas: boyas[n=1..5] = capítulos del Acto III (playa, arrecife, manglar, otoño, luciérnagas): 0 apagado / 1 encendido.
import math
from lib2 import *
Zm = Zona("zona_muelle", "Zona · Muelle de la Capitana", "ZonaMuelleData")
G = "Muelle"
def P_(nm, size, pos, col, mat="Wood", **ex): return Zm.part(nm, size, pos, col, mat, **ex)
DY = 1.4          # cara superior del muelle
WY = 0.3          # agua
AGUA = E6(None, None, ("#6FA9B5", "Glass"), ("#D49A78", "Glass"), ("#27355E", "Glass"), ("#6FBFAE", "Glass"))
PET, PET2, CREMA, LATB = "#3F5560", "#2F424C", "#E9DFC8", "#8E7447"

# ------------------------------------------------------------------ 1. orilla, lago
P_("Muelle_Orilla", (46, 1.2, 18), (0, 0.6, 9), "PIEDRA", "Slate", grupo="Orilla")
for i in range(12):                                  # sillares del borde
    P_("Orilla_Sillar", (3.6, 0.5, 1.2), (-20 + i*3.8, 1.35, 0.5), "PIEDRA2" if i % 2 else "PIEDRA", "Slate", grupo="Orilla")
P_("Lago", (160, 0.3, 110), (0, WY - 0.15, -60), "#6FA9B5", "Glass", grupo="Lago", transparency=0.28, est=[dict(c=e["c"], m="Glass") if "c" in e else {} for e in AGUA])
P_("Lago_Fondo", (160, 0.4, 110), (0, -1.6, -60), "PIEDRA2", "Slate", grupo="Lago", est=E6(None, None, "#3E6A72", "#6B4A4E", "#141C34", "#2F6B66"))
for i, (x, z, s) in enumerate(((-30, -50, 5), (26, -34, 3.4), (-22, -24, 2.6), (34, -62, 6), (-44, -70, 4))):
    P_("Roca_Lago", (s, s*0.7, s*0.9), (x, WY + s*0.15, z), "PIEDRA2", "Slate", grupo="Lago", rot=(0, i*33, 0))
isla = [(-60, -92, 22, 7), (-60, -92, 15, 11), (-60, -92, 8, 14)]
for k, (x, z, w, h) in enumerate(isla):              # islote lejano
    P_("Islote", (w, h, w*0.8), (x, WY + h/2 - 1, z), "FIELTRO_O", "Fabric", grupo="Lago", est=E6(None, None, "#6C8A5A", "#5C4A48", "#1E2A3E", "#4E7E6A"))

# ------------------------------------------------------------------ 2. muelle: tablas, vigas, pilotes, bitas, barandilla
NP = 26
for i in range(NP):
    P_("Tabla", (9.0, 0.25, 1.32), (0, DY - 0.13, -0.7 - i*1.38), "CLARA" if i % 2 else "MIEL", "Wood", grupo=G)
for sx in (-3.2, 3.2):
    P_("Viga", (0.6, 0.5, 36.4), (sx, DY - 0.5, -18.2), "NOG_MED", "Wood", grupo=G)
for i in range(10):
    for sx in (-4.2, 4.2):
        z = -1.6 - i*3.9
        P_("Pilote", (6.4, 0.8, 0.8), (sx, 0.0, z), "NOG_OSC", "Wood", grupo=G, rot=(0, 0, 90), shape="Cylinder")
        P_("Pilote_Aro", (0.2, 1.0, 1.0), (sx, DY - 0.1, z), "LAT", "Metal", grupo=G, rot=(0, 0, 90), shape="Cylinder")
for i in range(9):                                   # postes y cuerda de la baranda derecha
    z = -2.0 - i*4.0
    P_("Baranda_Poste", (1.4, 0.28, 0.28), (4.35, DY + 0.7, z), "NOG", "Wood", grupo=G, shape="Cylinder", rot=(0, 0, 90))
    if i < 8: P_("Baranda_Cuerda", (4.0, 0.1, 0.1), (4.35, DY + 1.25, z - 2.0), "PERG2", "Fabric", grupo=G, shape="Cylinder", rot=(0, 90, 0))
for i in range(7):                                   # bitas del lado de la barca
    z = -4 - i*5.2
    P_("Bita", (0.9, 0.7, 0.7), (-4.0, DY + 0.45, z), "HIERRO", "Metal", grupo=G, shape="Cylinder", rot=(0, 0, 90))
    Zm.bola("Bita_Tapa", 0.8, (-4.0, DY + 0.95, z), "HIERRO", "Metal", grupo=G)
# cabeza del muelle
for i in range(8):
    P_("Cabeza_Tabla", (14.0, 0.25, 1.3), (0, DY - 0.13, -36.9 - i*1.35), "CLARA" if i % 2 else "MIEL", "Wood", grupo=G)
for sx in (-6.4, 6.4):
    for j in range(3):
        P_("Cabeza_Pilote", (6.4, 0.8, 0.8), (sx, 0.0, -37.5 - j*4.2), "NOG_OSC", "Wood", grupo=G, rot=(0, 0, 90), shape="Cylinder")
# diapasón monumental
P_("Diapason_Base", (0.9, 3.4, 3.4), (0, DY + 0.45, -42.0), "PIEDRA2", "Slate", grupo="Diapason", shape="Cylinder", rot=(0, 0, 90))
P_("Diapason_Base_Aro", (0.25, 3.6, 3.6), (0, DY + 0.95, -42.0), "LAT", "Metal", grupo="Diapason", shape="Cylinder", rot=(0, 0, 90))
P_("Diapason_Mango", (3.4, 0.9, 0.9), (0, DY + 2.7, -42.0), "#B7B0A6", "Metal", grupo="Diapason", shape="Cylinder", rot=(0, 0, 90))
Zm.bola("Diapason_Nudo", 1.5, (0, DY + 4.5, -42.0), "LAT", "Metal", grupo="Diapason")
for sx in (-1, 1):
    P_("Diapason_Rama", (7.4, 0.8, 0.8), (sx*1.45, DY + 8.1, -42.0), "#B7B0A6", "Metal", grupo="Diapason", shape="Cylinder", rot=(0, 0, 90 + sx*10))
    Zm.bola("Diapason_Punta", 1.0, (sx*2.7, DY + 11.7, -42.0), "LAT2", "Metal", grupo="Diapason")
for i in range(4):                                   # anillos de vibración (solo con Muelle.afinar(true))
    P_("Anillo_Vibracion", (0.12, 5 + i*2.6, 5 + i*2.6), (0, DY + 8.5 + i*1.5, -42.0), "ORO2", "Neon", grupo="Diapason", shape="Cylinder", rot=(0, 0, 90), transparency=0.55, rol="anillo", oculto=True)

# ------------------------------------------------------------------ 3. farolillos del Acto III (lista boyas n=1..5)
for i in range(5):
    z = -5.5 - i*7.0; n = i + 1
    P_("Farolillo_Mastil", (3.4, 0.25, 0.25), (4.75, DY + 1.7, z), "NOG_OSC", "Wood", grupo="Farolillos", shape="Cylinder", rot=(0, 0, 90))
    P_("Farolillo_Brazo", (0.2, 0.2, 1.1), (4.2, DY + 3.3, z), "LAT", "Metal", grupo="Farolillos")
    P_("Farolillo_Cuerpo", (1.0, 0.8, 0.8), (3.7, DY + 3.0, z), "FIELTRO_O", "Fabric", grupo="Farolillos", shape="Cylinder", rot=(0, 0, 90), lista="boyas", n=n,
       est=E2(("FIELTRO_O", "Fabric"), ("BOMB", "Neon")), luz=dict(tipo="PointLight", color="#FFC98A", brillo=1.0, rango=18, desde=1))
    P_("Farolillo_Tapa", (0.2, 1.0, 1.0), (3.7, DY + 3.6, z), "LAT", "Metal", grupo="Farolillos", shape="Cylinder", rot=(0, 0, 90))
    P_("Farolillo_Base", (0.2, 1.0, 1.0), (3.7, DY + 2.4, z), "LAT", "Metal", grupo="Farolillos", shape="Cylinder", rot=(0, 0, 90))

# ------------------------------------------------------------------ 4. La Corchea (barca amarrada a la izquierda; mueve = "barca")
BX, BZ0, L = -11.5, -9.0, 22
B = "Barca"
def semi(zz):                                         # semiancho del casco en el tramo zz (0 = popa, L = proa)
    t = zz/L
    return 3.0 if t < 0.62 else 3.0*max(0.04, 1 - ((t - 0.62)/0.38)**1.5)
for k in range(L):
    zc = BZ0 - k - 0.5; w = semi(k + 0.5)
    P_("Casco_Quilla", (2*w*0.55, 1.0, 1.02), (BX, -0.7, zc), "NOG_OSC", "Wood", grupo=B, mueve="barca")
    P_("Casco_Medio", (2*w*0.86, 1.0, 1.02), (BX, 0.3, zc), PET2, "Wood", grupo=B, mueve="barca")
    P_("Casco_Alto", (2*w, 1.2, 1.02), (BX, 1.4, zc), PET, "Wood", grupo=B, mueve="barca")
    P_("Borda", (0.35, 0.3, 1.02), (BX - w + 0.1, 2.15, zc), LATB, "Metal", grupo=B, mueve="barca")
    P_("Borda", (0.35, 0.3, 1.02), (BX + w - 0.1, 2.15, zc), LATB, "Metal", grupo=B, mueve="barca")
    P_("Cubierta", (2*w - 0.6, 0.12, 1.02), (BX, 2.0, zc), "CLARA" if k % 2 else "MIEL", "Wood", grupo=B, mueve="barca")
P_("Friso_Crema", (6.1, 0.18, 0.2), (BX, 1.9, BZ0 + 0.1), CREMA, "Wood", grupo=B, mueve="barca")
P_("Espejo_Popa", (6.0, 2.6, 0.3), (BX, 1.0, BZ0 + 0.35), PET, "Wood", grupo=B, mueve="barca")
# corchea (♪) en el espejo de popa
Zm.bola("Corchea_Cabeza", 1.0, (BX - 0.7, 0.6, BZ0 + 0.55), CREMA, "SmoothPlastic", grupo=B, mueve="barca")
P_("Corchea_Asta", (0.14, 1.9, 0.14), (BX - 0.28, 1.4, BZ0 + 0.55), CREMA, "SmoothPlastic", grupo=B, mueve="barca")
P_("Corchea_Bandera", (0.8, 0.22, 0.14), (BX + 0.1, 2.2, BZ0 + 0.55), CREMA, "SmoothPlastic", grupo=B, mueve="barca", rot=(0, 0, -25))
# camarote y timón
P_("Camarote", (4.6, 2.4, 4.4), (BX, 3.3, BZ0 - 3.0), CREMA, "Wood", grupo=B, mueve="barca")
P_("Camarote_Techo", (5.2, 0.3, 5.0), (BX, 4.65, BZ0 - 3.0), PET2, "Wood", grupo=B, mueve="barca")
P_("Camarote_Ventana", (1.0, 0.9, 0.12), (BX - 1.0, 3.5, BZ0 - 5.25), "FIELTRO_O", "Glass", grupo=B, mueve="barca",
   est=E6(None, None, ("#8AA8B0", "Glass"), ("#FFD9A0", "Neon"), ("#FFD9A0", "Neon"), ("#FFE2A8", "Neon")))
P_("Camarote_Ventana", (1.0, 0.9, 0.12), (BX + 1.0, 3.5, BZ0 - 5.25), "FIELTRO_O", "Glass", grupo=B, mueve="barca",
   est=E6(None, None, ("#8AA8B0", "Glass"), ("#FFD9A0", "Neon"), ("#FFD9A0", "Neon"), ("#FFE2A8", "Neon")))
P_("Timon_Aro", (0.2, 2.0, 2.0), (BX, 3.2, BZ0 - 6.2), "NOG", "Wood", grupo=B, mueve="barca", shape="Cylinder", rot=(0, 90, 0), rol="timon")
for a in range(8):
    P_("Timon_Radio", (0.14, 0.14, 2.6), (BX, 3.2, BZ0 - 6.2), "LAT", "Metal", grupo=B, mueve="barca", rot=(a*22.5, 0, 0), rol="timon")
P_("Timon_Pie", (1.2, 0.3, 0.3), (BX, 2.6, BZ0 - 6.2), "NOG_OSC", "Wood", grupo=B, mueve="barca", shape="Cylinder", rot=(0, 0, 90))
# mástil, botavara, velas (recogida hasta el estado 2 / desplegada desde el 3)
MZ = BZ0 - 11.0
P_("Mastil", (15.0, 0.55, 0.55), (BX, 2.0 + 7.5, MZ), "NOG", "Wood", grupo=B, mueve="barca", shape="Cylinder", rot=(0, 0, 90))
P_("Botavara", (8.4, 0.34, 0.34), (BX, 5.0, MZ + 4.4), "NOG", "Wood", grupo=B, mueve="barca", shape="Cylinder", rot=(90, 0, 0))
P_("Vela_Recogida", (7.8, 0.8, 0.8), (BX, 5.55, MZ + 4.4), "PERG", "Fabric", grupo=B, mueve="barca", shape="Cylinder", rot=(90, 0, 0), hasta=2)
for k in range(10):                                   # vela mayor escalonada (triángulo)
    h = 5.3 + k*0.95; w = 8.0*(1 - k/10.8)
    P_("Vela", (0.1, 0.96, w), (BX, h, MZ + 0.4 + w/2), "PERG" if k % 2 else CREMA, "Fabric", grupo=B, mueve="barca", desde=3)
Zm.bola("Vela_Corchea_Cabeza", 1.5, (BX + 0.12, 7.2, MZ + 3.2), PET, "SmoothPlastic", grupo=B, mueve="barca", desde=3)
P_("Vela_Corchea_Asta", (2.6, 0.2, 0.2), (BX + 0.12, 8.7, MZ + 3.9), PET, "SmoothPlastic", grupo=B, mueve="barca", desde=3, rot=(0, 0, 90))
Zm.bola("Mastil_Remate", 0.8, (BX, 17.3, MZ), "LAT2", "Metal", grupo=B, mueve="barca")
P_("Gallardete", (0.1, 0.7, 2.4), (BX, 16.4, MZ - 1.4), "#C6563A", "Fabric", grupo=B, mueve="barca")
# bauprés y mascarón
P_("Bauprés", (5.0, 0.4, 0.4), (BX, 2.8, BZ0 - L - 1.5), "NOG", "Wood", grupo=B, mueve="barca", shape="Cylinder", rot=(90, 0, 0))
Zm.bola("Mascaron_Cabeza", 0.8, (BX - 0.3, 2.4, BZ0 - L - 3.6), CREMA, "SmoothPlastic", grupo=B, mueve="barca")
P_("Mascaron_Asta", (0.12, 1.4, 0.12), (BX - 0.05, 2.9, BZ0 - L - 3.6), CREMA, "SmoothPlastic", grupo=B, mueve="barca")
# fanal de popa y guirnalda de banderines (desde el 3)
P_("Fanal_Popa", (0.9, 0.7, 0.7), (BX + 2.4, 4.2, BZ0 - 0.6), "FIELTRO_O", "Fabric", grupo=B, mueve="barca", shape="Cylinder", rot=(0, 0, 90),
   est=E6(None, None, ("FIELTRO_O", "Fabric"), ("BOMB", "Neon"), ("BOMB", "Neon"), ("ORO2", "Neon")), luz=dict(tipo="PointLight", color="#FFC98A", brillo=1.0, rango=16, desde=3))
ACT = ["#F4B183", "#F2D15A", "#E5754A", "#5B6CC0", "#6FD3B5"]
for line, (z0, z1) in enumerate(((BZ0 - 1.0, MZ), (MZ, BZ0 - L + 2.0))):
    ya, yb = (4.6, 17.0) if line == 0 else (17.0, 3.3)
    for k in range(12):
        t = (k + 0.5)/12; z = z0 + (z1 - z0)*t; y = ya + (yb - ya)*t - 1.2*math.sin(math.pi*t)
        P_("Banderin", (0.1, 0.55, 0.45), (BX, y, z), ACT[(k + line*2) % 5], "Fabric", grupo=B, mueve="barca", desde=3, rot=(0, 0, 0))
# cajas, barriles y cabo en cubierta
for i, (dx, dz) in enumerate(((-1.6, -14.5), (1.6, -15.5), (-1.2, -19.5))):
    P_("Caja_Cubierta", (1.3, 1.1, 1.3), (BX + dx, 2.65, BZ0 + dz), "CLARA", "Wood", grupo=B, mueve="barca", rot=(0, i*20, 0))
P_("Barril_Cubierta", (1.5, 1.2, 1.2), (BX + 1.5, 2.65, BZ0 - 18.5), "NOG_MED", "Wood", grupo=B, mueve="barca", shape="Cylinder", rot=(0, 0, 90))

# ------------------------------------------------------------------ 5. orilla: cabaña de la Capitana, cajas, barriles, red, salvavidas
HX, HZ = -13.0, 8.0
P_("Cabana_Cuerpo", (9.0, 4.2, 7.0), (HX, 1.2 + 2.1, HZ), PET, "Wood", grupo="Cabana")
P_("Cabana_Zocalo", (9.4, 0.6, 7.4), (HX, 1.5, HZ), "NOG_OSC", "Wood", grupo="Cabana")
for sx in (-1, 1):
    P_("Cabana_Techo", (10.4, 0.35, 4.6), (HX, 6.0, HZ + sx*1.85), "NOG_OSC", "Wood", grupo="Cabana", rot=(sx*-30, 0, 0))
P_("Cabana_Cumbrera", (10.6, 0.3, 0.4), (HX, 6.9, HZ), "LAT", "Metal", grupo="Cabana")
P_("Cabana_Puerta", (1.8, 3.0, 0.2), (HX + 2.0, 2.9, HZ + 3.55), "NOG", "Wood", grupo="Cabana")
Zm.bola("Cabana_Pomo", 0.22, (HX + 2.6, 2.9, HZ + 3.7), "LAT2", "Metal", grupo="Cabana")
P_("Cabana_Ventana", (1.8, 1.4, 0.2), (HX - 2.2, 3.5, HZ + 3.55), "FIELTRO_O", "Glass", grupo="Cabana",
   est=E6(None, None, ("#8AA8B0", "Glass"), ("#FFD9A0", "Neon"), ("#FFD9A0", "Neon"), ("#FFE2A8", "Neon")), luz=dict(tipo="PointLight", color="#FFC98A", brillo=0.9, rango=14, desde=3))
P_("Cabana_Marco_V", (2.2, 0.2, 0.25), (HX - 2.2, 3.5, HZ + 3.65), CREMA, "Wood", grupo="Cabana")
# cartel con diapasón
P_("Cartel_Poste", (3.8, 0.3, 0.3), (HX + 5.4, 3.1, HZ + 3.2), "NOG_OSC", "Wood", grupo="Cabana", shape="Cylinder", rot=(0, 0, 90))
P_("Cartel_Tabla", (2.6, 2.0, 0.2), (HX + 5.4, 4.6, HZ + 3.2), PET2, "Wood", grupo="Cabana")
P_("Cartel_Mango", (0.18, 1.0, 0.1), (HX + 5.4, 4.2, HZ + 3.35), "#B7B0A6", "Metal", grupo="Cabana")
for sx in (-1, 1): P_("Cartel_Rama", (0.18, 1.0, 0.1), (HX + 5.4 + sx*0.32, 4.95, HZ + 3.35), "#B7B0A6", "Metal", grupo="Cabana", rot=(0, 0, sx*-12))
for i, (x, z, r) in enumerate(((6, 6, 10), (7.6, 5.4, -8), (6.4, 8.0, 24), (-4.0, 11, 4))):
    P_("Caja", (1.5, 1.4, 1.5), (x, 1.2 + 0.7, z), "CLARA" if i % 2 else "MIEL", "Wood", grupo="Orilla", rot=(0, r, 0))
    P_("Caja_Fleje", (1.56, 0.14, 1.56), (x, 1.2 + 0.7, z), "HIERRO", "Metal", grupo="Orilla", rot=(0, r, 0))
P_("Caja_Alta", (1.3, 1.2, 1.3), (6.6, 1.2 + 1.4 + 0.6, 5.6), "MIEL", "Wood", grupo="Orilla", rot=(0, 40, 0))
for i, (x, z) in enumerate(((9.5, 2.5), (10.9, 3.4), (9.8, 4.6), (-4.2, 6.2), (-5.4, 7.0))):
    P_("Barril", (1.5, 1.2, 1.2), (x, 1.2 + 0.75, z), "NOG_MED", "Wood", grupo="Orilla", shape="Cylinder", rot=(0, 0, 90))
    for dy in (-0.45, 0.45): P_("Barril_Aro", (0.1, 1.25, 1.25), (x, 1.2 + 0.75 + dy, z), "HIERRO", "Metal", grupo="Orilla", shape="Cylinder", rot=(0, 0, 90))
for i in range(7):                                    # red de pesca tendida
    P_("Red_Hilo", (5.6, 0.06, 0.08), (8.2, 1.25 + i*0.0, 9.6 + i*0.6), "FIELTRO_O", "Fabric", grupo="Orilla", rot=(0, 18, 0))
for i in range(8):
    P_("Red_Hilo", (0.08, 0.06, 4.4), (5.6 + i*0.7, 1.25, 11.2), "FIELTRO_O", "Fabric", grupo="Orilla", rot=(0, 18, 0))
for a in range(8):                                    # salvavidas (anillo de 8 tramos) colgado cerca de la cabaña
    ang = a*45; px, py = 0.7*math.cos(math.radians(ang)), 0.7*math.sin(math.radians(ang))
    P_("Salvavidas", (0.5, 0.44, 0.2), (HX - 4.8 + px, 3.6 + py, HZ + 3.6), "#C6563A" if a % 2 else CREMA, "SmoothPlastic", grupo="Cabana", rot=(0, 0, ang))
# farolas de la orilla
for sx in (-1, 1):
    P_("Farola_Poste", (4.4, 0.3, 0.3), (sx*5.6, 1.2 + 2.2, 3.0), "HIERRO", "Metal", grupo="Orilla", shape="Cylinder", rot=(0, 0, 90))
    Zm.bola("Farola_Bombilla", 0.9, (sx*5.6, 1.2 + 4.7, 3.0), "BOMB", "Neon", grupo="Orilla", est=E6(None, None, ("FIELTRO_C", "SmoothPlastic"), ("BOMB", "Neon")), luz=dict(tipo="PointLight", color="#FFC98A", brillo=0.9, rango=16, desde=3))

# ------------------------------------------------------------------ 6. anclas
Zm.ancla("PuntoNPC_Diapason", (3.6, DY + 0.25, -40.4), (0, DY + 0.25, -2), desc="Capitana Diapasón junto al diapasón monumental (mira hacia la orilla)")
Zm.ancla("PuntoNPC_Diapason_Proa", (BX, 2.1, BZ0 - L + 2.2), (BX, 3.0, BZ0 - L - 14), desc="Diapasón con el pie en la proa (pie_en_la_proa / afinar_el_mar)")
Zm.ancla("PuntoNPC_Lucero_Llegada", (0, DY + 0.25, -3.5), (0, DY + 0.25, -40), desc="Lucero entra al muelle")
Zm.ancla("Punto_Barca_Pasajeros", (BX, 2.1, BZ0 - 6.0), (BX, 2.1, BZ0 - 30), desc="cubierta: donde se paran Lucero, Pinta y los golems al zarpar")
Zm.ancla("Barca_Amarre", (BX + 3.2, 1.0, BZ0 - 11.0), desc="centro de la barca amarrada (Muelle.zarpar mueve el grupo Barca desde aquí)")
Zm.ancla("Barca_Zarpa_Fin", (BX, 0.3, -96), desc="destino al zarpar (-z 70 studs desde el amarre)")
Zm.ancla("Diapason_Monumental", (0, DY + 8.5, -42), desc="centro de los anillos de vibración")
Zm.ancla("Golem_manglar_Orilla", (15.5, 1.2, 4.0), (0, 1.2, -30), desc="el Golem del Manglar de pie en la orilla del lago")
for i in range(5): Zm.ancla(f"Boya_{i+1}", (3.7, DY + 3.0, -5.5 - i*7.0), desc=f"farolillo {i+1}: capítulo {11 + i} del Acto III")
Zm.ancla("Camara_PG_Muelle", (24, 13, 24), (-3, 3, -24), fov=58, desc="PG del muelle: la barca amarrada y el diapasón al fondo")
Zm.ancla("Camara_Picado_Muelle", (0, 46, -8), (0, 0, -26), fov=50, desc="picado del muelle")
Zm.ancla("Camara_PM_Diapason", (9.5, DY + 2.4, -35.5), (3.4, DY + 2.2, -41), fov=40, desc="PM de la Capitana con el diapasón")
Zm.ancla("Camara_Proa", (BX + 5.5, 4.6, BZ0 - L + 7), (BX, 2.8, BZ0 - L - 3), fov=48, desc="PM de la proa")
Zm.ancla("Camara_Zarpa_Ini", (-3.5, 3.6, -8), (BX, 3.2, BZ0 - 12), fov=55, desc="dolly de la zarpa: inicio")
Zm.ancla("Camara_Zarpa_Fin", (-30, 4.0, -52), (BX, 3.2, -40), fov=50, desc="dolly de la zarpa: fin (la barca se aleja)")
Zm.ancla("Camara_Contra_Muelle", (3.5, 1.9, -4), (-7, 9, -28), fov=62, desc="CONTRA desde la cubierta del muelle hacia la vela")
Zm.ancla("VFX_Anillos_Diapason", (0, DY + 10.0, -42), desc="anillos de vibración (Muelle.afinar)")
Zm.ancla("VFX_Espuma_Proa", (BX, 0.4, BZ0 - L - 1.0), desc="espuma de la proa al zarpar")
Zm.ancla("VFX_Estela_Barca", (BX, 0.4, BZ0 - 1.0), desc="estela de la barca")
Zm.ancla("VFX_Niebla_Lago", (0, 1.0, -60), desc="niebla de fieltro sobre el lago (zona cerrada)")
Zm.ancla("VFX_Confeti_L", (-6, 7, -38), desc="confeti izquierdo")
Zm.ancla("VFX_Confeti_R", (6, 7, -38), desc="confeti derecho")
Zm.extra["boyas"] = [dict(n=i + 1, nivel=n, golem=g) for i, (n, g) in enumerate((("bahia_de_la_playa", "playa"), ("arrecife_de_campanillas", "arrecife"), ("manglar_de_zancos", "manglar"), ("otono_dorado", "otono"), ("ciudad_de_neon", "luciernagas")))]
Zm.extra["abre"] = "zona_muelle"
Zm.extra["zarpa"] = dict(dz=-70, grupo="barca")
Zm.guardar(["-- Marco LOCAL: origen = orilla, el muelle se adentra hacia -Z. Estado global = StoryData.actosCompletos (0..5); la zona se abre con StoryData.desbloqueados.zona_muelle.",
            "-- Part.est por estado (índice 1 = estado 0) o por item (lista/n: 0 apagado, 1 encendido). Part.mueve = \"barca\": grupo que Muelle.zarpar(k) desplaza (dz = Z.ZARPA.dz). rol anillo/timon; oculto = solo si se pide."])
