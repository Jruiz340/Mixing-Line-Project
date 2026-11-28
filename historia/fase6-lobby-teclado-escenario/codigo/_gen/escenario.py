# Zona 3D «El Escenario restaurado» (Lobby 1) en 6 niveles de restauración (ESCENARIO_ESTADO 0..5):
#   0 gris y polvo · 1 telón · 2 luces · 3 butacas · 4 orquesta de animales · 5 completo (golems en coro, oro y guirnaldas).
# Marco LOCAL: origen = centro del borde delantero del escenario, a nivel del suelo; +Z = platea (hacia la plaza); el escenario se extiende hacia -Z (fondo en z=-28.5).
# Cada Part: est = colores por estado (c/t/m, índice 1 = estado 0), desde/hasta = visible en el rango de estados, oculto = solo si se pide (trapos de los Mudos).
import math, os, sys, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from base import *

Ze = Zona("zona_escenario", "Zona · El Escenario restaurado", "ZonaEscenarioData")
SH = 2.6                      # cara superior del escenario
G = "Escenario"
def E6(*specs):
    """est por estado 0..5: cada spec = '#hex'/clave | (color, material) | None (=igual al anterior)."""
    out, last = [], None
    for i in range(6):
        sp = specs[i] if i < len(specs) else None
        if sp is None: sp = last
        last = sp
        out.append({} if sp is None else (dict(c=sp[0], m=sp[1]) if isinstance(sp, tuple) else dict(c=sp)))
    return out
def P_(nm, size, pos, col, mat="Wood", **ex): return Ze.part(nm, size, pos, col, mat, **ex)
def CV(nm, d, h, pos, col, mat="Wood", **ex): return Ze.cil_v(nm, d, h, pos, col, mat, **ex)
def BL(nm, d, pos, col, mat="Metal", **ex): return Ze.bola(nm, d, pos, col, mat, **ex)
GRIS = ("FIELTRO", "Fabric")

# ------------------------------------------------------------------ 1. suelo de la platea y base del escenario
P_("Suelo_Platea", (64, 0.2, 86), (0, 0.1, 14), "FIELTRO_O", "Slate", grupo="Suelo", est=E6(("FIELTRO_O", "Slate"), ("PIEDRA2", "Slate")))
for i in range(-6, 7):   # junquillos de latón del adoquinado (estados >= 1)
    P_("Suelo_Junta", (0.12, 0.05, 80), (i*4.8, 0.22, 14), "LAT", "Metal", grupo="Suelo", desde=1)
P_("Escenario_Cuerpo", (42, SH - 0.32, 28.4), (0, (SH - 0.32)/2 + 0.2, -14.2), "FIELTRO_O", "Fabric", grupo=G, est=E6(("FIELTRO_O", "Fabric"), ("NOG_OSC", "Wood")))
for i in range(21):    # tablas del piso
    P_("Piso_Tabla", (1.96, 0.2, 28.0), (-20 + i*2.0, SH - 0.1, -14.2), "FIELTRO" if i % 2 else "FIELTRO_C", "Fabric", grupo=G,
       est=E6(("FIELTRO" if i % 2 else "FIELTRO_C", "Fabric"), (("T1", "T2", "T3")[i % 3], "Wood")))
N = 16
for k in range(N):     # faldón delantero (paneles) con tachuelas
    x = -20.3 + (k + 0.5)*40.6/N
    P_("Faldon", (40.6/N - 0.14, 1.6, 0.2), (x, 1.4, 0.12), "FIELTRO_OO", "Fabric", grupo=G, est=E6(("FIELTRO_OO", "Fabric"), (("TERC", "TERC_OSC")[k % 2], "Fabric")))
    BL("Tachuela", 0.3, (x - 0.9, 1.4, 0.3), "LAT", "Metal", grupo=G, desde=1)
P_("Escenario_Filo", (42.4, 0.18, 0.5), (0, SH - 0.09, 0.05), "FIELTRO_OO", "Slate", grupo=G, est=E6(("FIELTRO_OO", "Slate"), ("LAT", "Metal")))
P_("Escenario_Zocalo", (42.6, 0.5, 0.4), (0, 0.45, 0.15), "FIELTRO_OO", "Slate", grupo=G, est=E6(("FIELTRO_OO", "Slate"), ("NOG", "Wood")))
for s in range(4):     # escalinata central y escalones laterales
    h = SH*(s + 1)/4.4
    P_("Escalon", (10.4 - s*0.6, h - 0.2, 1.1), (0, 0.2 + (h - 0.2)/2, 1.0 + (3 - s)*1.0 + 0.4), "FIELTRO_O", "Slate", grupo=G, est=E6(("FIELTRO_O", "Slate"), (("NOG", "NOG_MED")[s % 2], "Wood")))
    P_("Escalon_Filo", (10.5 - s*0.6, 0.08, 0.14), (0, h + 0.02, 0.4 + (3 - s)*1.0 + 0.4), "LAT", "Metal", grupo=G, desde=1)
for sx in (-1, 1):
    for s in range(3):
        h = SH*(s + 1)/3.3
        P_("Escalon_Lateral", (2.4, h - 0.2, 1.2), (sx*22.8, 0.2 + (h - 0.2)/2, -4.0 + (2 - s)*1.2), "FIELTRO_O", "Slate", grupo=G, est=E6(("FIELTRO_O", "Slate"), ("NOG", "Wood")))

# taracea del piso: rueda del compás (anillos + 16 rayos) y aro dorado (estado 5)
cx, cz = 0.0, -14.0
CV("Taracea_Anillo", 19.0, 0.05, (cx, SH + 0.01, cz), "CLARA", "Wood", grupo=G, desde=1, est=E6(None, ("CLARA", "Wood"), None, None, None, ("ORO", "Metal")))
CV("Taracea_Anillo_in", 18.2, 0.08, (cx, SH + 0.01, cz), "NOG_MED", "Wood", grupo=G, desde=1)
CV("Taracea_Centro", 7.6, 0.1, (cx, SH + 0.01, cz), "T2", "Wood", grupo=G, desde=1)
CV("Taracea_Medallon", 8.2, 0.07, (cx, SH + 0.0, cz), "LAT", "Metal", grupo=G, desde=1, est=E6(None, ("LAT", "Metal"), None, None, None, ("ORO", "Metal")))
for k in range(16):
    a = 360*k/16; L = 5.0 if k % 2 == 0 else 3.0; rr = 4.4 + L/2
    P_("Taracea_Rayo", (0.22 if k % 2 == 0 else 0.14, 0.09, L), (cx + rr*math.sin(math.radians(a)), SH + 0.02, cz + rr*math.cos(math.radians(a))), "CLARA" if k % 2 == 0 else "LAT2",
       "Wood" if k % 2 == 0 else "Metal", rot=(0, a, 0), grupo=G, desde=1, est=E6(None, None, None, None, None, ("ORO2", "Metal")))

# ------------------------------------------------------------------ 2. proscenio: columnas, entablamento, frontón y rosetón del compás
ZP = -3.2     # plano del proscenio
for sx in (-1, 1):
    x = sx*18.9
    P_("Columna_Base", (4.2, 1.2, 4.2), (x, SH + 0.6, ZP), "FIELTRO_O", "Slate", grupo="Proscenio", est=E6(("FIELTRO_O", "Slate"), ("PIEDRA", "Slate")))
    P_("Columna_Plinto", (3.6, 0.6, 3.6), (x, SH + 1.5, ZP), "FIELTRO", "Slate", grupo="Proscenio", est=E6(("FIELTRO", "Slate"), ("MARMOL", "Slate")))
    CV("Columna_Fuste", 2.8, 14.4, (x, SH + 1.8 + 7.2, ZP), "FIELTRO", "Slate", grupo="Proscenio", est=E6(("FIELTRO", "Slate"), ("MARMOL", "Slate")))
    for j in range(8):   # estrías (listones)
        a = 360*j/8
        P_("Columna_Estria", (0.16, 13.6, 0.16), (x + 1.42*math.sin(math.radians(a)), SH + 1.8 + 7.2, ZP + 1.42*math.cos(math.radians(a))), "FIELTRO_O", "Slate", rot=(0, a, 0),
           grupo="Proscenio", est=E6(("FIELTRO_O", "Slate"), ("MARMOL2", "Slate") if False else ("PERG2", "Slate")))
    for yy in (4.6, 8.6, 12.6):
        CV("Columna_Anillo", 3.1, 0.3, (x, SH + yy, ZP), "FIELTRO_OO", "Metal", grupo="Proscenio", est=E6(("FIELTRO_OO", "Slate"), ("LAT", "Metal"), None, None, None, ("ORO", "Metal")))
    CV("Capitel", 3.8, 0.7, (x, SH + 16.4, ZP), "FIELTRO", "Slate", grupo="Proscenio", est=E6(("FIELTRO", "Slate"), ("MARMOL", "Slate")))
    P_("Capitel_Abaco", (4.6, 0.6, 4.6), (x, SH + 17.0, ZP), "FIELTRO_O", "Slate", grupo="Proscenio", est=E6(("FIELTRO_O", "Slate"), ("PIEDRA", "Slate")))
    for sz in (-1, 1):
        BL("Capitel_Voluta", 1.5, (x + sz*1.9, SH + 16.6, ZP + 1.6), "FIELTRO", "Slate", grupo="Proscenio", est=E6(("FIELTRO", "Slate"), ("MARMOL", "Slate"), None, None, None, ("ORO", "Metal")))
        BL("Capitel_Voluta", 1.5, (x + sz*1.9, SH + 16.6, ZP - 1.6), "FIELTRO", "Slate", grupo="Proscenio", est=E6(("FIELTRO", "Slate"), ("MARMOL", "Slate"), None, None, None, ("ORO", "Metal")))
    P_("Pilastra", (3.0, 18.0, 1.4), (sx*21.4, SH + 9.0, ZP - 1.4), "FIELTRO_O", "Slate", grupo="Proscenio", est=E6(("FIELTRO_O", "Slate"), ("PIEDRA", "Slate")))
YE = SH + 17.3
P_("Arquitrabe", (46.0, 1.4, 3.0), (0, YE + 0.7, ZP), "FIELTRO_O", "Slate", grupo="Proscenio", est=E6(("FIELTRO_O", "Slate"), ("PIEDRA", "Slate")))
P_("Friso", (45.0, 1.8, 2.7), (0, YE + 2.3, ZP), "FIELTRO", "Slate", grupo="Proscenio", est=E6(("FIELTRO", "Slate"), ("MARMOL", "Slate")))
P_("Cornisa", (47.0, 0.8, 3.8), (0, YE + 3.6, ZP + 0.3), "FIELTRO_OO", "Slate", grupo="Proscenio", est=E6(("FIELTRO_OO", "Slate"), ("PIEDRA", "Slate")))
P_("Cornisa_Filete", (47.2, 0.14, 3.9), (0, YE + 4.05, ZP + 0.3), "LAT", "Metal", grupo="Proscenio", desde=1, est=E6(None, None, None, None, None, ("ORO", "Metal")))
for i in range(30):    # dentículos
    P_("Dentículo", (0.7, 0.7, 0.7), (-21.5 + i*1.48, YE + 3.05, ZP + 1.5), "FIELTRO_O", "Slate", grupo="Proscenio", est=E6(("FIELTRO_O", "Slate"), ("PERG2", "Slate")))
for i, (w, hh) in enumerate(((16.0, 0.8), (12.5, 0.8), (9.0, 0.8), (5.6, 0.8), (2.4, 0.8))):   # frontón escalonado
    P_("Fronton", (w, hh, 2.6), (0, YE + 4.4 + hh/2 + i*hh, ZP + 0.2), "FIELTRO_OO", "Slate", grupo="Proscenio", est=E6(("FIELTRO_OO", "Slate"), ("PIEDRA", "Slate")))
    P_("Fronton_Filete", (w + 0.1, 0.1, 2.7), (0, YE + 4.4 + (i + 1)*hh + 0.0, ZP + 0.2), "LAT", "Metal", grupo="Proscenio", desde=1)
# rosetón del compás: 12 rayos + núcleo (se enciende en estado 2, dorado en 5)
RY = YE + 6.9
CV("Roseton_Disco", 4.2, 0.4, (0, RY, ZP + 1.6), "FIELTRO_O", "Slate", rot=None, grupo="Proscenio") if False else None
Ze.part("Roseton_Disco", (0.4, 4.2, 4.2), (0, RY, ZP + 1.6), "FIELTRO_O", "Slate", rot=(0, 90, 90), shape="Cylinder", grupo="Proscenio", est=E6(("FIELTRO_O", "Slate"), ("LAT", "Metal"), None, None, None, ("ORO", "Metal")))
BL("Roseton_Nucleo", 2.0, (0, RY, ZP + 1.9), "FIELTRO_OO", "Slate", grupo="Proscenio", est=E6(("FIELTRO_OO", "Slate"), None, ("ORO2", "Neon"), None, None, ("ORO2", "Neon")), luz=dict(tipo="PointLight", color="#FFD9A0", brillo=1.2, rango=18, desde=2))
for k in range(12):
    a = 30*k
    P_("Roseton_Rayo", (0.28 if k % 2 == 0 else 0.18, 2.2 if k % 2 == 0 else 1.4, 0.2), (2.9*math.sin(math.radians(a))*0.0 + (2.2 + (1.1 if k % 2 == 0 else 0.7))*math.sin(math.radians(a)), RY + (2.2 + (1.1 if k % 2 == 0 else 0.7))*math.cos(math.radians(a)), ZP + 1.8),
       "FIELTRO_O", "Slate", rot=(0, 0, -a), grupo="Proscenio", est=E6(("FIELTRO_O", "Slate"), ("LAT", "Metal"), None, None, None, ("ORO2", "Metal")))

# ------------------------------------------------------------------ 3. fondo: muro, telón pintado, bastidores laterales
ZB = -28.2
P_("Fondo_Muro", (42.0, 24.0, 1.0), (0, SH + 12, ZB - 0.4), "FIELTRO_O", "Fabric", grupo="Fondo", est=E6(("FIELTRO_O", "Fabric"), ("NOG_OSC", "Wood")))
for i in range(21):
    P_("Fondo_Tabla", (1.9, 23.6, 0.1), (-20 + i*2.0, SH + 12, ZB + 0.12), "FIELTRO" if i % 2 else "FIELTRO_C", "Fabric", grupo="Fondo", est=E6(("FIELTRO" if i % 2 else "FIELTRO_C", "Fabric"), (("T1", "T2", "T3")[i % 3], "Wood")))
P_("Telon_Fondo", (36.0, 15.0, 0.25), (0, SH + 8.6, ZB + 0.4), "FIELTRO_C", "Fabric", grupo="Fondo", est=E6(("FIELTRO_C", "Fabric"), "#F6D9B4", "#F1C98F", "#F3D07F", "#7B8CC4", "#F7DFA0"))
for j, (xx, ww, hh, c0) in enumerate(((-12, 14, 5.0, ("#E9A47C", "#F0B77F", "#E88F6A", "#F0A06A", "#4F5FA4", "#F2B27A")), (4, 18, 4.0, ("#F3B58C", "#EFC98D", "#EE9F72", "#E58F6E", "#44539A", "#EDA878")), (13, 12, 6.2, ("#D58F6E", "#E7B66F", "#D9835C", "#D17A58", "#3C4A8C", "#E49A66")))):
    P_("Telon_Colina", (ww, hh, 0.3), (xx, SH + 1.6 + hh/2, ZB + 0.55 + 0.06*j), "FIELTRO", "Fabric", grupo="Fondo", est=E6(("FIELTRO", "Fabric"), c0[0], c0[1], c0[2], c0[3], c0[4]))
BL("Telon_Sol", 4.6, (-6.0, SH + 9.6, ZB + 0.7), "FIELTRO_C", "Fabric", grupo="Fondo", est=E6(("FIELTRO_C", "Fabric"), ("#FBE3B0", "Neon"), None, None, ("#FFF0C8", "Neon"), ("ORO2", "Neon")))
P_("Telon_Marco", (37.0, 0.6, 0.5), (0, SH + 16.4, ZB + 0.45), "FIELTRO_OO", "Wood", grupo="Fondo", est=E6(("FIELTRO_OO", "Wood"), ("LAT", "Metal")))
for sx in (-1, 1):
    P_("Telon_Marco_Lado", (0.6, 15.8, 0.5), (sx*18.2, SH + 8.6, ZB + 0.45), "FIELTRO_OO", "Wood", grupo="Fondo", est=E6(("FIELTRO_OO", "Wood"), ("LAT", "Metal")))
    for j, zz in enumerate((-8.5, -14.5, -20.5)):   # bastidores
        h = 13.5 - j*0.8
        P_("Bastidor", (0.6, h, 4.6), (sx*20.6, SH + h/2, zz), "FIELTRO", "Fabric", grupo="Fondo", est=E6(("FIELTRO", "Fabric"), (("#8FA774", "#C9A06A", "#9DB8A0")[j], "Fabric")))
        P_("Bastidor_Marco", (0.75, h + 0.2, 0.3), (sx*20.6, SH + h/2, zz + 2.4), "FIELTRO_OO", "Wood", grupo="Fondo", est=E6(("FIELTRO_OO", "Wood"), ("NOG", "Wood")))
        P_("Bastidor_Marco", (0.75, h + 0.2, 0.3), (sx*20.6, SH + h/2, zz - 2.4), "FIELTRO_OO", "Wood", grupo="Fondo", est=E6(("FIELTRO_OO", "Wood"), ("NOG", "Wood")))
        BL("Bastidor_Copa", 3.4 - j*0.5, (sx*20.4, SH + h - 1.4, zz), "FIELTRO_C", "Fabric", grupo="Fondo", est=E6(("FIELTRO_C", "Fabric"), (("#6E9455", "#D9AE63", "#7FA48A")[j], "Fabric")))

# ------------------------------------------------------------------ 4. telón de boca (estado >= 1): pliegues, cenefa con borlas, recogidos; barra desnuda y harapos (estado 0)
YC = SH + 15.2
CV("Barra_Telon", 0.5, 38.0, (0, YC + 1.0, ZP + 2.2), "FIELTRO_OO", "Metal", rot=None, grupo="Telon") if False else None
Ze.part("Barra_Telon", (38.0, 0.5, 0.5), (0, YC + 1.0, ZP + 2.2), "FIELTRO_OO", "Slate", rot=(0, 0, 0), shape="Cylinder", grupo="Telon", est=E6(("FIELTRO_OO", "Slate"), ("LAT", "Metal"), None, None, None, ("ORO", "Metal")))
for sx in (-1, 1):
    for i in range(6):    # pliegues del telón recogido
        x = sx*(14.6 + i*0.98); prof = 0.5 + (i % 2)*0.35
        P_("Telon_Pliegue", (1.04, 12.6 - abs(i - 3)*0.25, prof), (x, SH + 6.4, ZP + 2.2 - (i % 2)*0.18), "TERC", "Fabric", grupo="Telon", desde=1,
           est=E6(None, ("TERC" if i % 2 else "TERC_OSC", "Fabric")))
        P_("Telon_Pliegue_Pie", (1.1, 0.5, prof + 0.2), (x, SH + 0.4, ZP + 2.2 - (i % 2)*0.18), "TERC_OSC", "Fabric", grupo="Telon", desde=1)
    CV("Telon_Recogido", 0.35, 2.6, (sx*10.2, SH + 5.2, ZP + 2.6), "ORO", "Metal", rot=None, grupo="Telon", desde=1) if False else None
    Ze.part("Telon_Cuerda", (2.0, 0.28, 0.28), (sx*14.2, SH + 5.2, ZP + 2.9), "ORO", "Fabric", rot=(0, 0, 0), grupo="Telon", desde=1)
    BL("Telon_Borla", 0.7, (sx*14.0, SH + 4.6, ZP + 3.0), "ORO", "Metal", grupo="Telon", desde=1)
    for j in range(4):
        P_("Telon_Borla_Hilo", (0.1, 0.9, 0.1), (sx*(14.0 + (j - 1.5)*0.14), SH + 3.9, ZP + 3.0), "ORO2", "Fabric", grupo="Telon", desde=1)
    for j in range(5):   # harapos grises (solo estado 0)
        P_("Harapo", (0.9, 6.0 + (j % 3)*1.4, 0.1), (sx*(15.5 + j*1.2), YC - 2.6 - (j % 3)*0.5, ZP + 2.1), "FIELTRO_O", "Fabric", rot=(0, 0, (j - 2)*5*sx), grupo="Telon", hasta=0)
for i in range(13):   # cenefa festoneada
    x = -18.2 + i*3.03
    P_("Cenefa", (3.0, 2.1, 0.35), (x, YC - 0.2, ZP + 2.35), "TERC_OSC", "Fabric", grupo="Telon", desde=1, est=E6(None, (("TERC", "TERC_OSC")[i % 2], "Fabric")))
    P_("Cenefa_Pico", (2.1, 2.1, 0.35), (x, YC - 1.8, ZP + 2.35), "TERC_OSC", "Fabric", rot=(0, 0, 45), grupo="Telon", desde=1, est=E6(None, (("TERC", "TERC_OSC")[i % 2], "Fabric")))
    BL("Cenefa_Borla", 0.55, (x, YC - 3.0, ZP + 2.5), "ORO", "Metal", grupo="Telon", desde=1)
P_("Cenefa_Galon", (38.2, 0.4, 0.4), (0, YC + 0.9, ZP + 2.5), "ORO", "Fabric", grupo="Telon", desde=1)

# ------------------------------------------------------------------ 5. luces (estado >= 2): candilejas, bombillas del proscenio, cercha con focos
def foco_luz(i): return dict(tipo="SpotLight", cara="Front", color="#FFE2B0", brillo=2.2, rango=34, angulo=48, desde=2)
for i in range(13):
    x = -18 + i*3.0
    P_("Candileja_Caja", (1.4, 0.55, 0.9), (x, SH + 0.3, -0.9), "FIELTRO_OO", "Metal", grupo="Luces", est=E6(("FIELTRO_OO", "Slate"), ("HIERRO", "Metal"), ("HIERRO", "Metal")))
    BL("Candileja_Bombilla", 0.85, (x, SH + 0.72, -0.9), "FIELTRO_O", "Slate", grupo="Luces", est=E6(("FIELTRO_O", "Slate"), None, ("BOMB", "Neon"), None, None, ("ORO2", "Neon")),
       **(dict(luz=dict(tipo="PointLight", color="#FFC98A", brillo=0.9, rango=16, desde=2)) if i % 3 == 0 else {}))
for i in range(31):   # bombillas del frente del entablamento
    x = -22.0 + i*1.467
    BL("Marquesina_Bombilla", 0.5, (x, YE + 0.9, ZP + 1.7), "FIELTRO_O", "Slate", grupo="Luces", est=E6(("FIELTRO_O", "Slate"), None, ("BOMB", "Neon"), None, None, ("ORO2", "Neon")), id="M%d" % (i + 1))
CV("Cercha_Tubo", 0.45, 40.0, (0, SH + 20.4, -7.5), "HIERRO", "Metal", rot=None, grupo="Luces") if False else None
Ze.part("Cercha_Tubo", (40.0, 0.45, 0.45), (0, SH + 20.4, -7.5), "HIERRO", "Metal", shape="Cylinder", grupo="Luces")
for sx in (-1, 1):
    for j in range(2): P_("Cercha_Tirante", (0.12, 5.0, 0.12), (sx*(17.8 - j*0.0), SH + 22.9, -7.5 - j*0.0), "HIERRO", "Metal", rot=(0, 0, sx*6), grupo="Luces") if j == 0 else None
for i in range(6):
    x = -15 + i*6.0
    P_("Foco_Soporte", (0.2, 0.9, 0.2), (x, SH + 19.8, -7.5), "HIERRO", "Metal", grupo="Luces")
    objx, objz = x*0.25, -12.0 + (i % 2)*3
    dx, dy, dz = objx - x, (SH + 0.4) - (SH + 18.9), objz + 7.5
    ln = math.sqrt(dx*dx + dy*dy + dz*dz); ux, uy, uz = dx/ln, dy/ln, dz/ln
    Rm = R(0, math.degrees(math.atan2(ux, uz)), 0) @ R(-math.degrees(math.asin(uy)), 0, 0)
    Ze.cil_m("Foco_Cuerpo", 1.1, 1.8, (x, SH + 18.9, -7.5), Rm @ R(0, 0, 0) @ R(0, -90, 0), "HIERRO", "Metal", grupo="Luces")
    Ze.cil_m("Foco_Lente", 0.95, 0.2, (x + ux*1.0, SH + 18.9 + uy*1.0, -7.5 + uz*1.0), Rm @ R(0, -90, 0), "FIELTRO_O", "Slate", grupo="Luces",
             est=E6(("FIELTRO_O", "Slate"), None, ("BOMB", "Neon"), None, None, ("ORO2", "Neon")), id="F%d" % (i + 1),
             luz=dict(tipo="SpotLight", cara="Front", color="#FFE2B0", brillo=2.2, rango=34, angulo=48, desde=2) if i in (1, 4) else None) if False else \
    Ze.cil_m("Foco_Lente", 0.95, 0.2, (x + ux*1.0, SH + 18.9 + uy*1.0, -7.5 + uz*1.0), Rm @ R(0, -90, 0), "FIELTRO_O", "Slate", grupo="Luces",
             est=E6(("FIELTRO_O", "Slate"), None, ("BOMB", "Neon"), None, None, ("ORO2", "Neon")), id="F%d" % (i + 1))
    if i in (1, 4): Ze.P[-1]["luz"] = dict(tipo="PointLight", color="#FFE2B0", brillo=1.6, rango=40, desde=2)
for x in (-4.0, 4.0):   # focos muertos tirados en el suelo (estado 0)
    P_("Foco_Muerto", (1.1, 1.0, 1.8), (x*2.2, SH + 0.5, -17.0 + x*0.4), "FIELTRO_OO", "Metal", rot=(0, 30 + x*5, 12), grupo="Polvo", hasta=0)

# ------------------------------------------------------------------ 6. platea: butacas (estado >= 3), pasillos y palcos
FILAS, ASIENTOS = 7, 6
ALF = [("TERC", "Fabric")]
for sx in (-1, 1):
    P_("Pasillo_Borde", (0.2, 0.08, 36.0), (sx*2.1, 0.24, 24.5), "ORO", "Metal", grupo="Platea", desde=3)
P_("Pasillo_Alfombra", (4.0, 0.08, 36.0), (0, 0.24, 24.5), "TERC_OSC", "Fabric", grupo="Platea", desde=3)
for f in range(FILAS):
    z = 9.0 + f*4.0; y0 = 0.2 + f*0.34
    for sx in (-1, 1):
        P_("Grada", (15.4, 0.34*(f + 1) - 0.0, 3.0), (sx*(2.6 + 7.7), 0.2 + 0.34*(f + 1)/2, z + 0.6), "PIEDRA2", "Slate", grupo="Platea", desde=3)
        for a in range(ASIENTOS):
            x = sx*(3.7 + a*2.4)
            base = y0 + 0.34*0 + 0.34
            P_("Butaca_Asiento", (2.0, 0.5, 1.9), (x, base + 0.6, z), "TERC", "Fabric", grupo="Platea", desde=3)
            P_("Butaca_Respaldo", (2.0, 2.1, 0.4), (x, base + 1.9, z + 0.9), "TERC_OSC", "Fabric", rot=(-10, 0, 0), grupo="Platea", desde=3)
            P_("Butaca_Brazo", (0.22, 0.9, 1.6), (x - 1.05, base + 0.9, z), "NOG", "Wood", grupo="Platea", desde=3)
            if a == ASIENTOS - 1: P_("Butaca_Brazo", (0.22, 0.9, 1.6), (x + 1.05*sx*-1*-1, base + 0.9, z), "NOG", "Wood", grupo="Platea", desde=3)
for sx in (-1, 1):    # palcos laterales
    for k in range(2):
        z = 11.0 + k*11.0
        P_("Palco_Plataforma", (7.0, 0.5, 9.0), (sx*26.5, 4.6, z), "NOG", "Wood", grupo="Platea", desde=3)
        P_("Palco_Baranda", (7.0, 1.3, 0.35), (sx*26.5, 5.6, z + 4.4), "TERC_OSC", "Fabric", grupo="Platea", desde=3)
        P_("Palco_Baranda_Filo", (7.1, 0.16, 0.5), (sx*26.5, 6.3, z + 4.4), "ORO", "Metal", grupo="Platea", desde=3)
        P_("Palco_Baranda_Lado", (0.35, 1.3, 9.0), (sx*29.9, 5.6, z), "TERC_OSC", "Fabric", grupo="Platea", desde=3)
        for q in (-1, 1): CV("Palco_Pilar", 0.9, 4.4, (sx*(26.5 + q*3.2), 2.4, z + 4.2), "MARMOL", "Slate", grupo="Platea", desde=3)
        P_("Palco_Silla", (1.6, 1.0, 1.6), (sx*26.5, 5.35, z - 0.4), "TERC", "Fabric", grupo="Platea", desde=3)
        P_("Palco_Silla_Resp", (1.6, 1.8, 0.3), (sx*26.5 + 0.0, 6.2, z - 1.1 - 0.0), "TERC_OSC", "Fabric", grupo="Platea", desde=3)
for i in range(7):    # faroles de la platea
    x = -24 + i*8.0
    CV("Farola_Poste", 0.3, 4.4, (x, 2.4, 40.0), "HIERRO", "Metal", grupo="Platea", desde=3)
    BL("Farola_Farol", 1.0, (x, 4.9, 40.0), "BOMB", "Neon", grupo="Platea", desde=3, **(dict(luz=dict(tipo="PointLight", color="#FFC07A", brillo=1.0, rango=18, desde=3)) if i % 2 == 0 else {}))

# ------------------------------------------------------------------ 7. orquesta de animales (estado >= 4) y público animal (estado 5): animales vóxel con instrumentos
def animal(tag, x, y, z, yaw, esp, instr, desde, escala=1.0):
    """animal sentado de piezas Block/Ball en el marco local; mira a +Z girado por yaw."""
    COL = dict(oso=("#7A5236", "#9A6E48", "#3A261A"), conejo=("#D8D2C6", "#EDE8DE", "#E8A8A8"), buho=("#8C6B49", "#B58E5F", "#F0E0B0"), zorro=("#C8662E", "#E8884A", "#F0E6D2"),
               erizo=("#6C5648", "#8F7561", "#E3C9A4"), rana=("#5E9B57", "#86BF72", "#F0E4B0"), mapache=("#7F7A74", "#A39E96", "#2B2623"), ciervo=("#B98A5A", "#D4A877", "#F0E4CC"))
    c1, c2, c3 = COL[esp]; Rb = R(0, yaw, 0); s_ = escala
    def a(n, sz, c, col, mat="Fabric", r=(0, 0, 0), **ex):
        w = np.array([x, y, z]) + Rb @ (np.array(c)*s_)
        Ze.part(f"{tag}_{n}", tuple(v*s_ for v in sz), tuple(w), col, mat, rot=euler(Rb @ R(*r)), grupo="Animales", desde=desde, **ex)
    a("Cuerpo", (1.9, 1.7, 1.6), (0, 0.95, 0), c1); a("Barriga", (1.3, 1.1, 0.2), (0, 0.9, 0.85), c2)
    a("Pata_L", (0.6, 0.5, 1.3), (-0.55, 0.25, 0.35), c1); a("Pata_R", (0.6, 0.5, 1.3), (0.55, 0.25, 0.35), c1)
    a("Cabeza", (1.5, 1.4, 1.4), (0, 2.25, 0.15), c1); a("Hocico", (0.8, 0.6, 0.7), (0, 2.05, 0.95), c2)
    a("Nariz", (0.28, 0.24, 0.2), (0, 2.2, 1.32), c3 if esp != "conejo" else "#E8A8A8"); a("Ojo_L", (0.22, 0.28, 0.12), (-0.38, 2.5, 0.88), "#1B1512", "SmoothPlastic"); a("Ojo_R", (0.22, 0.28, 0.12), (0.38, 2.5, 0.88), "#1B1512", "SmoothPlastic")
    if esp in ("oso", "mapache", "ciervo", "zorro", "erizo", "buho"):
        a("Oreja_L", (0.5, 0.55, 0.3), (-0.62, 3.1, 0.0), c1); a("Oreja_R", (0.5, 0.55, 0.3), (0.62, 3.1, 0.0), c1)
    if esp == "conejo": a("Oreja_L", (0.42, 1.5, 0.22), (-0.4, 3.45, 0.0), c1, r=(0, 0, 8)); a("Oreja_R", (0.42, 1.5, 0.22), (0.4, 3.45, 0.0), c1, r=(0, 0, -8))
    if esp == "buho": a("Cejas", (1.3, 0.2, 0.2), (0, 2.8, 0.88), c3); a("Pico", (0.3, 0.3, 0.3), (0, 2.1, 1.3), "#D8A64A")
    if esp == "mapache": a("Antifaz", (1.4, 0.4, 0.15), (0, 2.5, 0.88), c3, "SmoothPlastic"); a("Cola", (0.7, 0.7, 1.7), (0, 0.7, -1.3), c1); a("Cola_Raya", (0.72, 0.72, 0.3), (0, 0.7, -1.3), c3)
    if esp == "zorro": a("Cola", (0.8, 0.8, 1.9), (0, 0.6, -1.4), c1, r=(10, 0, 0)); a("Cola_Punta", (0.82, 0.82, 0.5), (0, 0.55, -2.2), c3)
    if esp == "oso": a("Cola", (0.45, 0.45, 0.4), (0, 0.5, -0.95), c1)
    if esp == "conejo": a("Cola", (0.5, 0.5, 0.5), (0, 0.55, -1.0), "#FFFFFF")
    if esp == "erizo":
        for q in range(7): a(f"Pua", (0.35, 0.9, 0.35), (-0.9 + q*0.3, 1.9, -0.4), "#3F332B", r=(-20, 0, (q - 3)*8))
    if esp == "rana": a("Ojo_Bulto_L", (0.5, 0.5, 0.5), (-0.5, 2.9, 0.4), c2); a("Ojo_Bulto_R", (0.5, 0.5, 0.5), (0.5, 2.9, 0.4), c2)
    if esp == "ciervo":
        for sg in (-1, 1): a("Asta", (0.14, 1.1, 0.14), (sg*0.5, 3.6, 0.0), "#6F4F33", "Wood", r=(0, 0, -sg*18)); a("Asta_Rama", (0.14, 0.6, 0.14), (sg*0.8, 3.7, 0.0), "#6F4F33", "Wood", r=(0, 0, -sg*60))
    # brazos hacia el instrumento
    a("Brazo_L", (0.45, 0.45, 1.2), (-0.95, 1.4, 0.7), c1, r=(-18, 0, 0)); a("Brazo_R", (0.45, 0.45, 1.2), (0.95, 1.4, 0.7), c1, r=(-18, 0, 0))
    # instrumentos
    if instr == "bombo": a("Bombo", (2.0, 2.0, 1.2), (0, 1.3, 1.5), "#8C2F2A", "Wood", r=(0, 0, 90)) if False else (Ze.part(f"{tag}_Bombo", (1.2*s_, 2.0*s_, 2.0*s_), tuple(np.array([x, y, z]) + Rb @ (np.array((0, 1.3, 1.7))*s_)), "#8C2F2A", "Wood", rot=euler(Rb @ R(0, 90, 90)), shape="Cylinder", grupo="Animales", desde=desde), a("Bombo_Parche", (0.1, 1.8, 1.8), (0, 1.3, 2.3), "#EFE0BE", "Fabric"))
    if instr == "violin": a("Violin", (0.55, 0.14, 1.3), (-0.5, 2.0, 1.25), "#A8541E", "Wood", r=(-30, 20, 0)); a("Arco", (0.06, 0.06, 1.6), (0.6, 1.7, 1.3), "#D9C79C", "Wood", r=(0, -30, 0))
    if instr == "flauta": a("Flauta", (0.2, 0.2, 1.8), (0.0, 1.95, 1.35), "#D6B26A", "Metal", r=(0, 90, 0))
    if instr == "chelo": a("Chelo", (0.9, 1.9, 0.5), (0, 1.1, 1.3), "#8A3F1C", "Wood", r=(-10, 0, 0)); a("Chelo_Pico", (0.18, 0.9, 0.18), (0, 2.3, 1.3), "#4E2A14", "Wood"); a("Arco", (1.6, 0.06, 0.06), (0.3, 1.5, 1.6), "#D9C79C", "Wood", r=(0, 0, 10))
    if instr == "triangulo": a("Triangulo", (0.9, 0.9, 0.06), (0.8, 1.7, 1.2), "#D8D8D8", "Metal", r=(0, 0, 45))
    if instr == "trompeta": a("Trompeta", (0.3, 0.3, 1.6), (0, 1.9, 1.5), "#E0B84A", "Metal"); a("Trompeta_Pab", (0.8, 0.8, 0.3), (0, 1.9, 2.4), "#E0B84A", "Metal")
    if instr == "platillos": a("Platillo_L", (0.9, 0.9, 0.06), (-0.9, 1.5, 1.0), "#D9B24C", "Metal", r=(0, 70, 0)); a("Platillo_R", (0.9, 0.9, 0.06), (0.9, 1.5, 1.0), "#D9B24C", "Metal", r=(0, -70, 0))
    if instr == "corno": a("Corno", (0.5, 0.5, 1.6), (0, 1.7, 1.5), "#C9962E", "Metal"); a("Corno_Pab", (1.2, 1.2, 0.3), (0, 1.9, 2.4), "#C9962E", "Metal")
ORQ = [("oso", "bombo"), ("conejo", "violin"), ("buho", "flauta"), ("zorro", "chelo"), ("erizo", "triangulo"), ("rana", "trompeta"), ("mapache", "platillos"), ("ciervo", "corno")]
POS_ORQ = [(-15.2, -8.5, 20), (-13.2, -13.0, 12), (-15.8, -17.5, 24), (-12.4, -21.4, 8), (15.2, -8.5, -20), (13.2, -13.0, -12), (15.8, -17.5, -24), (12.4, -21.4, -8)]
for i, ((esp, ins), (x, z, yaw)) in enumerate(zip(ORQ, POS_ORQ)):
    CV(f"Orq_Tarima_{i+1}", 4.2, 0.35, (x, SH + 0.18, z), "NOG_MED", "Wood", grupo="Animales", desde=4)
    P_(f"Orq_Atril_Pie", (0.12, 2.0, 0.12), (x + (1.9 if x < 0 else -1.9), SH + 1.4, z + 1.9), "HIERRO", "Metal", grupo="Animales", desde=4)
    P_(f"Orq_Atril", (1.3, 0.9, 0.08), (x + (1.9 if x < 0 else -1.9), SH + 2.6, z + 1.9), "HIERRO", "Metal", rot=(-22, yaw, 0), grupo="Animales", desde=4)
    P_(f"Orq_Partitura", (1.1, 0.7, 0.03), (x + (1.9 if x < 0 else -1.9), SH + 2.65, z + 1.95), "PERG", "Fabric", rot=(-22, yaw, 0), grupo="Animales", desde=4)
    animal(f"Orq{i+1}_{esp}", x, SH + 0.35, z, 180 + yaw*0 + (-20 if x < 0 else 20) + 180 - 180, esp, ins, 4, 1.35)
    Ze.ancla(f"Orquesta_{i+1}", (x, SH + 0.35, z), (0, SH + 0.35, z + 10), desc=f"{esp} con {ins} (orquesta de animales, estado >= 4)")
# público animal sentado en la platea (estado 5)
PUB = [("conejo", 0, 1, -1), ("oso", 2, 0, 1), ("zorro", 3, 1, -1), ("buho", 1, 2, 1), ("erizo", 4, 2, -1), ("rana", 2, 3, 1), ("mapache", 5, 3, -1), ("ciervo", 0, 4, 1)]
for i, (esp, a_, f, sx) in enumerate(PUB):
    x = sx*(3.7 + a_*2.4); z = 9.0 + f*4.0; y0 = 0.2 + f*0.34 + 0.34
    animal(f"Pub{i+1}_{esp}", x, y0 + 0.55, z, 180, esp, None, 5, 0.85)
    Ze.ancla(f"Publico_Animal_{i+1}", (x, y0 + 0.85, z), (0, y0 + 0.85, -12), desc=f"{esp} de público sentado en la butaca (estado 5)")

# ------------------------------------------------------------------ 8. estado 5: coro (gradas) para los 25 golems, guirnaldas y rayos dorados
CORO = [(-23.0, 9, 1.4, 14, 3.6), (-17.0, 8, 0.7, 10, 3.8), (-11.0, 8, 0.0, 8, 4.2)]   # (z, n, y_peana, ...) se calcula abajo
FILAS_CORO = [(-23.2, 1.4, 9), (-17.6, 0.7, 8), (-12.2, 0.0, 8)]   # z, altura de la peana, cuántos
for (zz, hh, nn) in FILAS_CORO:
    if hh > 0:
        P_("Coro_Grada", (38.0, hh, 4.8), (0, SH + hh/2, zz), "NOG_MED", "Wood", grupo="Coro", desde=5)
        P_("Coro_Grada_Filo", (38.1, 0.12, 0.3), (0, SH + hh + 0.0, zz + 2.45), "ORO", "Metal", grupo="Coro", desde=5)
        P_("Coro_Grada_Frente", (38.0, hh, 0.2), (0, SH + hh/2, zz + 2.45), "TERC_OSC", "Fabric", grupo="Coro", desde=5)
# golems por altura: los altos atrás (fila 0), los bajos delante (fila 2)
GOLEMS = [("glaciar", 13.2), ("volcan", 11.2), ("bambu", 11.2), ("cristal", 10.2), ("playa", 10.2), ("aurora", 10.0), ("desierto", 10.1), ("primavera", 9.5), ("montana", 9.2),
          ("cerezo", 8.9), ("oeste", 9.1), ("compas", 8.8), ("sabana", 8.3), ("invierno", 8.3), ("selva", 7.8), ("tormenta", 7.7), ("manglar", 7.5), ("ruinas", 8.0),
          ("hongos", 6.3), ("girasoles", 6.1), ("otono", 5.8), ("oasis", 5.2), ("luciernagas", 4.8), ("arrecife", 4.9), ("pantano", 4.0)]
GOLEMS.sort(key=lambda t: -t[1]); idx = 0; FILA_ANCLAS = {}
for fila, (zz, hh, nn) in enumerate(FILAS_CORO):
    chunk = GOLEMS[idx: idx + nn]; idx += nn
    anchos = {"glaciar": 9, "tormenta": 8, "volcan": 8, "arrecife": 7, "primavera": 7, "montana": 7}
    xs_ = np.linspace(-12.5, 12.5, len(chunk))
    for (clave, hgt), x in zip(chunk, xs_):
        Ze.ancla(f"Golem_Fila_{clave}", (float(x), SH + hh, zz), (float(x)*0.2, SH + hh, 30), desc=f"{clave} en el coro del estado 5 (fila {fila + 1}, de pie)")
for i, (sx, z) in enumerate(((-1, 1.6), (-1, 3.4), (-1, 5.2), (1, 1.6), (1, 3.4), (1, 5.2))):
    Ze.ancla(f"Artesano_{i+1}", (sx*19.5 + sx*0.0, SH, -5.5 - i*0.0 + (i % 3)*-0.0 - (i % 3)*3.0), (0, SH, 20), desc=f"artesano {i+1}/6 en el Escenario (final)")
# guirnalda de banderines sobre el proscenio (estado 5)
BAN = ["#F4B183", "#F2D15A", "#E5754A", "#5B6CC0", "#6FD3B5"]
for i in range(21):
    t = i/20; x = -22 + 44*t; y = YE + 1.4 - 3.2*math.sin(math.pi*t)*0.0 - 2.4*math.sin(math.pi*t) + 0.0
    y = YE + 6.0 - 3.4*math.sin(math.pi*t)
    P_("Guirnalda_Bandera", (1.2, 1.5, 0.08), (x, y - 0.8, ZP + 2.2), BAN[i % 5], "Fabric", rot=(0, 0, 45 - 90*0 + (10 if i % 2 else -10)), grupo="Coro", desde=5)
    if i < 20:
        t2 = (i + 0.5)/20; x2 = -22 + 44*t2; y2 = YE + 6.0 - 3.4*math.sin(math.pi*t2)
        P_("Guirnalda_Cuerda", (2.25, 0.07, 0.07), (x2, y2, ZP + 2.2), "ORO", "Fabric", rot=(0, 0, math.degrees(math.atan2(-3.4*math.sin(math.pi*(i + 1)/20) + 3.4*math.sin(math.pi*i/20), 2.2))), grupo="Coro", desde=5)
for k in range(13):    # rayos dorados del fondo (estado 5)
    a = -78 + k*13
    P_("Rayo_Fondo", (0.5, 12.0, 0.1), (11*math.sin(math.radians(a))*0 + 8.0*math.sin(math.radians(a)) - 6.0*0, SH + 12.5 + 7.0*math.cos(math.radians(a)) - 3.0, ZB + 0.8), "ORO2", "Neon", rot=(0, 0, -a), grupo="Coro", desde=5)

# ------------------------------------------------------------------ 9. concha de Doña Concha (nicho), podio de Madama Batuta, trampilla, polvo del estado 0, trapos de los Mudos
ZC = -3.6
CV("Nicho_Concha", 9.6, 0.3, (0, SH + 0.15, ZC), "FIELTRO_O", "Slate", grupo="Concha", est=E6(("FIELTRO_O", "Slate"), ("NOG", "Wood")))
CV("Nicho_Concha_Anillo", 10.0, 0.18, (0, SH + 0.08, ZC), "FIELTRO_OO", "Metal", grupo="Concha", est=E6(("FIELTRO_OO", "Slate"), ("LAT", "Metal"), None, None, None, ("ORO", "Metal")))
for k in range(12):   # remaches del anillo
    a = 30*k; BL("Nicho_Remache", 0.26, (5.0*math.sin(math.radians(a)), SH + 0.2, ZC + 5.0*math.cos(math.radians(a))), "LAT", "Metal", grupo="Concha", desde=1)
for k, (dx, dz, w) in enumerate(((-4.2, 1.8, 2.4), (3.9, 2.3, 2.0), (0.6, 4.4, 1.6), (-2.2, -4.0, 1.8), (4.8, -2.0, 1.4))):   # montones de polvo y telarañas (estado 0)
    P_("Polvo_Monton", (w, 0.28, w*0.8), (dx, SH + 0.14, ZC + dz), "POLVO", "Fabric", rot=(0, 20*k, 0), grupo="Polvo", hasta=0)
    P_("Polvo_Monton", (w*0.6, 0.22, w*0.5), (dx + 0.3, SH + 0.36, ZC + dz - 0.2), "FIELTRO_C", "Fabric", rot=(0, 40*k, 0), grupo="Polvo", hasta=0)
for k in range(5):
    x0 = -17.4 + k*8.7
    P_("Telarana", (3.6, 0.05, 0.05), (x0, SH + 13.0 - k*0.8, ZP + 1.8), "POLVO", "Fabric", rot=(0, 0, -34 + k*14), grupo="Polvo", transparency=0.4, hasta=0)
    P_("Telarana", (3.0, 0.05, 0.05), (x0 + 0.4, SH + 12.4 - k*0.5, ZP + 1.8), "POLVO", "Fabric", rot=(0, 0, 40 - k*18), grupo="Polvo", transparency=0.4, hasta=0)
for k in range(6):
    P_("Tabla_Rota", (0.5, 0.12, 3.0 + (k % 3)), (-14 + k*5.6, SH + 0.07, -22 + (k % 3)*4.0), "FIELTRO_OO", "Wood", rot=(0, 30*k + 10, 0), grupo="Polvo", hasta=0)
P_("Saco_Polvo", (3.0, 1.6, 2.2), (-17.0, SH + 0.8, -24.0), "FIELTRO_C", "Fabric", rot=(0, 20, 0), grupo="Polvo", hasta=0)
P_("Saco_Polvo", (2.4, 1.2, 2.0), (16.6, SH + 0.6, -23.4), "FIELTRO_C", "Fabric", rot=(0, -25, 0), grupo="Polvo", hasta=0)
# podio de la Directora
CV("Podio", 5.2, 0.7, (0, SH + 0.35, -19.0), "FIELTRO_O", "Slate", grupo="Podio", est=E6(("FIELTRO_O", "Slate"), ("NOG_MED", "Wood")))
CV("Podio_Tapa", 4.4, 0.16, (0, SH + 0.78, -19.0), "FIELTRO_OO", "Metal", grupo="Podio", est=E6(("FIELTRO_OO", "Slate"), ("LAT", "Metal"), None, None, None, ("ORO", "Metal")))
for k in range(-4, 5):
    a = math.radians(k*20); BL("Podio_Baranda", 0.3, (2.5*math.sin(a + math.pi), SH + 1.5, -19.0 + 2.5*math.cos(a + math.pi)*-1 + 0.0), "LAT", "Metal", grupo="Podio", desde=1) if False else None
for k in range(-3, 4):
    a = math.radians(180 + k*22); px, pz = 2.25*math.sin(a), -19.0 - 2.25*math.cos(a)*-1
    CV("Podio_Poste", 0.14, 1.0, (px, SH + 1.3, -19.0 + 2.25*math.cos(a)), "LAT", "Metal", grupo="Podio", desde=1)
# trampilla del Foso (la usa Maruja Cantera en C14)
P_("Trampilla", (4.2, 0.12, 4.2), (-11.0, SH + 0.02, -9.5), "FIELTRO_OO", "Wood", grupo="Trampilla", rol="trampilla", est=E6(("FIELTRO_OO", "Wood"), ("NOG_OSC", "Wood")))
P_("Trampilla_Marco", (4.8, 0.1, 4.8), (-11.0, SH + 0.0, -9.5), "LAT", "Metal", grupo="Trampilla", desde=1)
Ze.part("Trampilla_Argolla", (0.12, 0.9, 0.9), (-11.0, SH + 0.14, -9.5), "HIERRO", "Metal", rot=(0, 0, 0), shape="Cylinder", grupo="Trampilla", est=E6(("HIERRO", "Metal")))
for sx in (-1, 1): P_("Trampilla_Bisagra", (0.9, 0.12, 0.3), (-11.0 + sx*1.5, SH + 0.14, -11.7), "LAT", "Metal", grupo="Trampilla")
# trapos grises de los Mudos (Concertino del Alba): ocultos hasta Escenario.trapos(zona, true)
for k in range(14):
    x = -17 + k*2.6; z = -8 - (k % 4)*4.5
    P_("Trapo_Mudo", (2.6, 0.12, 2.8), (x, SH + 0.1 + (k % 3)*0.1, z), "FIELTRO_C" if k % 2 else "FIELTRO_O", "Fabric", rot=(0, 15*k, (k % 3 - 1)*4), grupo="Trapos", rol="trapo", oculto=True)
    if k % 3 == 0: P_("Trapo_Mudo_Pliegue", (2.0, 1.4, 1.6), (x + 0.4, SH + 0.7, z + 0.2), "FIELTRO_O", "Fabric", rot=(0, 30*k, 0), grupo="Trapos", rol="trapo", oculto=True)
for k in range(5):   # cortinas de trapo colgando del proscenio
    P_("Trapo_Colgante", (3.4, 9.0 - k*0.8, 0.12), (-14 + k*7.0, YC - 4.5, ZP + 2.6), "FIELTRO_O", "Fabric", rot=(0, 0, (k - 2)*4), grupo="Trapos", rol="trapo", oculto=True)

# ------------------------------------------------------------------ 10. anclas: NPC, cámaras (guiones C02, C04, C09, C13, C14, final), VFX
Ze.ancla("PuntoNPC_Concha", (0, SH + 0.3, ZC), (0, SH + 0.3, 30), desc="Doña Concha en su concha (apuntadora): el modelo mentor_concha va aquí, mira a la platea")
Ze.ancla("PuntoNPC_Batuta", (0, SH + 0.86, -19.0), (0, SH + 0.86, 30), desc="Madama Batuta en su podio")
Ze.ancla("PuntoNPC_Lucero_Entrada", (-6.0, 0.2, 52.0), (0, 0.2, 20), desc="Lucero entra a la plaza por el lado de la platea")
Ze.ancla("PuntoNPC_Lucero_Escenario", (0, SH, 4.0 - 0.0), (0, SH, 30), desc="Lucero pisa el Escenario (C02: al terminar el Tutorial)")
Ze.ancla("PuntoNPC_Lucero_Centro", (0, SH, -10.0), (0, SH, 30), desc="Lucero en el centro del escenario (rueda del compás)")
Ze.ancla("PuntoNPC_Sordina_Butaca", (-3.7, 0.2 + 0.34 + 0.55, 9.0), (0, 1.0, -12), desc="Sordina en la primera butaca (final): se le puede hablar")
Ze.ancla("PuntoNPC_Sordina_Lejos", (0, 0.2, 78.0), (0, 0.2, 0), desc="silueta de Sordina en el horizonte (final del Concertino del Alba)")
Ze.ancla("PuntoNPC_Cantera_Trampilla", (-11.0, SH, -7.0), (-11.0, SH, -9.5), desc="Maruja Cantera golpea la trampilla (C14)")
Ze.ancla("Trampilla_Foso", (-11.0, SH + 0.14, -9.5), None, desc="centro de la trampilla (Foso)")
Ze.ancla("Camara_PG_Escenario", (0, 17, 56), (0, SH + 6, -10), fov=58, desc="PG del Escenario (siempre el primer plano de una escena del lobby)")
Ze.ancla("Camara_Picado_Concha", (0.0, SH + 14, ZC + 7.0), (0, SH + 1.5, ZC), fov=42, desc="PICADO a la concha polvorienta (C02)")
Ze.ancla("Camara_PM_Concha", (0.0, SH + 5.5, ZC + 13.0), (0, SH + 4.2, ZC), fov=40, desc="PM al abrirse la concha")
Ze.ancla("Camara_PP_Libreto", (0.8, SH + 5.0, ZC + 6.0), (0.2, SH + 3.4, ZC + 1.0), fov=32, desc="PP de la mano manchada de tinta con el libreto")
Ze.ancla("Camara_Picado_Trampilla", (-11.0, SH + 15, -4.0), (-11.0, SH, -9.5), fov=44, desc="PICADO a la trampilla (C14)")
Ze.ancla("Camara_PM_Cantera", (-5.0, SH + 4.0, -2.0), (-11.0, SH + 3.2, -8.0), fov=38, desc="PM de Cantera golpeando: tac, tac-tac, tac")
Ze.ancla("Camara_Contra_Sordina", (0, 0.8, 24.0), (0, 8, 60), fov=55, desc="CONTRA lento de Sordina que se desliza")
Ze.ancla("Camara_PM_Lucero", (3.0, SH + 4.0, 10.0), (0, SH + 3.4, 4.0), fov=36, desc="PM de Lucero en el escenario")
Ze.ancla("Camara_Lateral", (34, 12, 16), (0, SH + 4, -8), fov=50, desc="lateral para el estado 4/5 (orquesta y coro)")
Ze.ancla("Camara_Plaza_Niebla", (0, 15, 70), (0, 4, -6), fov=60, desc="PG de la plaza en niebla (final del Concertino del Alba)")
Ze.ancla("VFX_Polvo_Centro", (0, SH + 0.4, -10), None, desc="polvo flotando (estado 0); se apaga al restaurar")
Ze.ancla("VFX_Telon", (0, YC, ZP + 2.6), None, desc="caída del telón / pliegues de fieltro")
Ze.ancla("VFX_Luces_Centro", (0, SH + 18, -10), (0, SH, -10), desc="las luces del Escenario (se apaga una en el final del Concertino del Alba)")
Ze.ancla("VFX_Confeti_L", (-22, SH + 20, -4), (0, SH, -10), desc="cañón de confeti izquierdo (estado 5)")
Ze.ancla("VFX_Confeti_R", (22, SH + 20, -4), (0, SH, -10), desc="cañón de confeti derecho (estado 5)")
for i in range(6): Ze.ancla(f"Mudos_Trapo_{i+1}", (-15 + i*6.0, SH, -9 - (i % 3)*5), None, desc="donde un Mudo tapa el Escenario con un trapo gris (Concertino)")

Ze.extra["estados"] = [dict(estado=0, nombre="gris y polvo", acto=0), dict(estado=1, nombre="telón", acto=1), dict(estado=2, nombre="luces", acto=2), dict(estado=3, nombre="butacas", acto=3),
                       dict(estado=4, nombre="orquesta de animales", acto=4), dict(estado=5, nombre="completo con los golems en fila", acto=5)]
Ze.extra["escenario"] = dict(alto=SH, ancho=42, fondo=-28.2, centro_rueda=[cx, SH, cz])
if __name__ == "__main__":
    Ze.guardar(["-- Marco LOCAL: X derecha, Y arriba, +Z hacia la platea (plaza); origen = centro del borde delantero del escenario a nivel del suelo; el escenario va hacia -Z.",
                "-- Estados 0..5 (StoryData.ESCENARIO_ESTADO): Part.desde/hasta = visible solo si desde <= estado <= hasta · Part.est = {c, t, m} por estado (índice 1 = estado 0).",
                "-- Part.luz.desde = la luz solo se enciende desde ese estado · Part.id = lámpara individual (M1..M31 marquesina, F1..F6 focos) · Part.oculto = solo con Escenario.trapos(true)."])
