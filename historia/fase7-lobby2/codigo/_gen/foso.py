# Zona 3D «El Foso» (Lobby 2): la Galería de juegos subterránea bajo el Escenario. 15 faroles (Página 4 «plano»), puerta secreta hacia la Cámara del Eco.
# Marco LOCAL: origen = centro del suelo de la Galería (y = 0); +Z = hacia la escalera (bajo la Trampilla_Foso del Escenario); la puerta secreta está al fondo (-Z).
# Estado global = actos completos 0..5; zona abierta con StoryData.desbloqueados.zona_foso (concertino_atardecer => estado >= 3). El techo de fieltro se derrite al terminar el Concierto del Foso (estado >= 4, escena C16).
import math, random
from lib2 import *
Zi = Zona("zona_foso", "Zona · El Foso", "ZonaFosoData")
def P_(nm, size, pos, col, mat="Slate", **ex): return Zi.part(nm, size, pos, col, mat, **ex)
HX, Z0, Z1, H = 11.0, -32.0, 22.0, 11.0
PAR = E6("FIELTRO_OO", "FIELTRO_OO", "FIELTRO_OO", "#5F5750", "PIEDRA", "#7A6E60")
SUE = E6("FIELTRO_OO", "FIELTRO_OO", "FIELTRO_OO", "PIEDRA2", "#6C6258", "#7D7064")
LZ = (Z0 + Z1)/2; LL = Z1 - Z0
# ------------------------------------------------------------------ 1. casco: suelo, paredes, techo
P_("Suelo_Losa", (2*HX + 2, 0.8, LL + 2), (0, -0.4, LZ), "PIEDRA2", "Slate", grupo="Casco", est=SUE)
for i in range(11):                                                       # losetas claras del pasillo central
    for j in range(9):
        if (i + j) % 2: continue
        P_("Suelo_Loseta", (2.0, 0.06, 2.0), (-9 + i*1.8, 0.03, Z0 + 3 + j*5.6), "PIEDRA", "Slate", grupo="Suelo", est=E6("FIELTRO_O", "FIELTRO_O", "FIELTRO_O", "PIEDRA", "#8A7E70", "#98897A"))
P_("Hilo_Piso", (0.5, 0.05, LL - 4), (0, 0.09, LZ - 1), "ORO2", "Neon", grupo="Suelo", desde=4, est=E6("ORO2", "ORO2", "ORO2", "ORO2", "#F6D58A", "#FFE9A6"))
for sx in (-1, 1):
    P_("Pared_Lateral", (1.0, H, LL), (sx*(HX + 0.5), H/2, LZ), "FIELTRO_OO", "Slate", grupo="Casco", est=PAR)
    P_("Zocalo", (0.5, 1.2, LL), (sx*(HX - 0.25), 0.6, LZ), "PIEDRA2", "Slate", grupo="Casco", est=E6("FIELTRO_OO", "FIELTRO_OO", "FIELTRO_OO", "PIEDRA2", "PIEDRA", "#675C50"))
    P_("Cornisa", (0.9, 0.7, LL), (sx*(HX - 0.45), H - 0.35, LZ), "NOG_OSC", "Wood", grupo="Casco", desde=4)
# muro del fondo con hueco para la puerta secreta (6 x 8.6)
ZF = Z0 - 0.5
P_("Pared_Fondo", (8.5, H, 1.0), (-7.25, H/2, ZF), "FIELTRO_OO", "Slate", grupo="Casco", est=PAR)
P_("Pared_Fondo", (8.5, H, 1.0), (7.25, H/2, ZF), "FIELTRO_OO", "Slate", grupo="Casco", est=PAR)
P_("Pared_Fondo_Dintel", (6.0, H - 8.6, 1.0), (0, 8.6 + (H - 8.6)/2, ZF), "FIELTRO_OO", "Slate", grupo="Casco", est=PAR)
P_("Pared_Fondo_Lat", (2.4, H, 1.0), (-11.7, H/2, ZF), "FIELTRO_OO", "Slate", grupo="Casco", est=PAR)
P_("Pared_Fondo_Lat", (2.4, H, 1.0), (11.7, H/2, ZF), "FIELTRO_OO", "Slate", grupo="Casco", est=PAR)
# muro de la escalera (lado +Z) con abertura de 8 de ancho
for sx in (-1, 1): P_("Pared_Escalera", (7.0, H, 1.0), (sx*7.5, H/2, Z1 + 0.5), "FIELTRO_OO", "Slate", grupo="Casco", est=PAR)
P_("Pared_Escalera_Dintel", (8.0, H - 8.0, 1.0), (0, 8.0 + (H - 8.0)/2, Z1 + 0.5), "FIELTRO_OO", "Slate", grupo="Casco", est=PAR)
P_("Techo_Losa", (2*HX + 3, 1.2, LL + 3), (0, H + 0.6, LZ), "PIEDRA2", "Slate", grupo="Casco", est=PAR)
# ------------------------------------------------------------------ 2. techo de fieltro (estados 3) -> bóveda de estrellas (desde el 4)
random.seed(7)
for k in range(5):
    zc = Z0 + 5.4 + k*10.8
    P_("Techo_Fieltro", (2*HX - 0.4, 0.5, 9.6), (0, H - 0.75, zc), "FIELTRO_O", "Fabric", grupo="TechoFieltro", hasta=3)
    for sx in (-1, 1):                                                    # pliegues que cuelgan (fieltro)
        for m in range(3):
            P_("Pliegue", (1.1 + random.random()*0.6, 1.2 + random.random()*2.0, 3.0 + random.random()*2.5), (sx*(2.5 + m*3.1 + random.random()), H - 1.7 - random.random()*0.6, zc + random.uniform(-3, 3)), random.choice(["FIELTRO_O", "FIELTRO_OO", "FIELTRO"]), "Fabric", grupo="TechoFieltro", hasta=3)
for k in range(7):                                                        # costillas de la bóveda (aparecen al derretirse el fieltro)
    zc = Z0 + 3.5 + k*8.5
    P_("Boveda_Costilla", (2*HX - 0.4, 0.9, 1.3), (0, H - 0.5, zc), "NOG_OSC", "Wood", grupo="Boveda", desde=4)
    P_("Boveda_Costilla_Oro", (2*HX - 0.4, 0.14, 0.4), (0, H - 1.0, zc), "LAT", "Metal", grupo="Boveda", desde=4, est=E6("LAT", "LAT", "LAT", "LAT", "LAT", "ORO"))
for i in range(46):
    P_("Estrella", (0.3, 0.3, 0.3), (random.uniform(-10, 10), H - 0.05, random.uniform(Z0 + 1, Z1 - 1)), "ORO2", "Neon", grupo="Boveda", desde=4, shape="Ball", est=E6("ORO2", "ORO2", "ORO2", "ORO2", "#F2D480", "#FFF1B8"))
# ------------------------------------------------------------------ 3. pilastras y nichos con los 15 juegos y sus faroles (lista faroles n = 1..15)
slots = [(-1, 15 - 6*i) for i in range(8)] + [(1, -24 + 6*i) for i in range(7)]
FAR = []
for i, (sx, z) in enumerate(slots):
    n = i + 1; t = i % 5
    for dz in (-2.2, 2.2): P_("Nicho_Pilastra", (1.1, 7.2, 1.1), (sx*(HX - 0.55), 3.6, z + dz), "PIEDRA2", "Slate", grupo="Nichos", est=E6("FIELTRO_OO", "FIELTRO_OO", "FIELTRO_OO", "PIEDRA2", "PIEDRA", "#6E6256"))
    P_("Nicho_Dintel", (1.1, 1.0, 5.6), (sx*(HX - 0.55), 7.7, z), "PIEDRA2", "Slate", grupo="Nichos", est=E6("FIELTRO_OO", "FIELTRO_OO", "FIELTRO_OO", "PIEDRA2", "PIEDRA", "#6E6256"))
    P_("Nicho_Fondo", (0.2, 6.4, 3.4), (sx*(HX - 0.4), 3.5, z), "EBANO2", "Slate", grupo="Nichos")
    P_("Nicho_Placa", (0.12, 0.8, 1.6), (sx*(HX - 0.52), 7.2, z), "LAT", "Metal", grupo="Nichos", desde=4)
    P_("Nicho_Numero", (0.1, 0.4, 0.14 + 0.05*(n % 4)), (sx*(HX - 0.6), 7.2, z), "EBANO", "Metal", grupo="Nichos", desde=4)
    bx = sx*(HX - 1.9)
    if t == 0:                                                           # tablero
        P_("Juego_Tablero_Mesa", (2.8, 0.25, 2.8), (bx, 1.55, z), "NOG_MED", "Wood", grupo="Juegos")
        for a in (-1, 1):
            for b in (-1, 1): P_("Juego_Tablero_Pata", (0.25, 1.5, 0.25), (bx + a*1.2, 0.75, z + b*1.2), "NOG_OSC", "Wood", grupo="Juegos")
        P_("Juego_Tablero_Fondo", (2.3, 0.08, 2.3), (bx, 1.7, z), "EBANO2", "Wood", grupo="Juegos")
        for a in range(4):
            for b in range(4):
                if (a + b) % 2: P_("Juego_Tablero_Casilla", (0.54, 0.05, 0.54), (bx - 0.86 + a*0.575, 1.76, z - 0.86 + b*0.575), "MARFIL", "Wood", grupo="Juegos")
        Zi.cil_v("Juego_Ficha", 0.5, 0.8, (bx - 0.3, 2.2, z + 0.3), "MARFIL2", "SmoothPlastic", grupo="Juegos")
        Zi.cil_v("Juego_Ficha", 0.5, 0.8, (bx + 0.3, 2.2, z - 0.3), "TERC", "SmoothPlastic", grupo="Juegos")
    elif t == 1:                                                         # ruleta
        Zi.cil_v("Juego_Ruleta_Pie", 1.0, 1.5, (bx, 0.75, z), "NOG_OSC", "Wood", grupo="Juegos")
        Zi.cil_v("Juego_Ruleta_Disco", 3.0, 0.3, (bx, 1.65, z), "CERA", "Wood", grupo="Juegos")
        Zi.cil_v("Juego_Ruleta_Aro", 3.3, 0.2, (bx, 1.5, z), "LAT", "Metal", grupo="Juegos")
        for a in range(6): P_("Juego_Ruleta_Radio", (0.12, 0.08, 2.8), (bx, 1.84, z), "ORO", "Metal", grupo="Juegos", rot=(0, a*30, 0))
        Zi.bola("Juego_Ruleta_Bola", 0.35, (bx + 0.9, 1.95, z + 0.5), "MARFIL", "SmoothPlastic", grupo="Juegos")
    elif t == 2:                                                         # diana
        for k, (d, c) in enumerate(((3.2, "TERC_OSC"), (2.5, "MARFIL"), (1.8, "TERC"), (1.1, "MARFIL"), (0.5, "ORO"))):
            P_("Juego_Diana", (0.14 + 0.05*k, d, d), (sx*(HX - 0.62 - 0.03*k), 3.2, z), c, "Wood", grupo="Juegos", shape="Cylinder")
        for a in (-1, 1): P_("Juego_Diana_Dardo", (0.9, 0.08, 0.08), (sx*(HX - 1.1), 3.6 + a*0.5, z + a*0.7), "LAT", "Metal", grupo="Juegos", rot=(0, 0, 8*a))
        P_("Juego_Diana_Linea", (0.3, 0.06, 2.0), (bx, 0.03, z), "ORO", "Wood", grupo="Juegos")
    elif t == 3:                                                         # dados
        Zi.cil_v("Juego_Dados_Pie", 1.8, 1.4, (bx, 0.7, z), "NOG_MED", "Wood", grupo="Juegos")
        P_("Juego_Dados_Tapete", (2.2, 0.1, 2.2), (bx, 1.45, z), "TERC_OSC", "Fabric", grupo="Juegos")
        P_("Juego_Dado", (0.7, 0.7, 0.7), (bx - 0.4, 1.9, z - 0.3), "MARFIL", "SmoothPlastic", grupo="Juegos", rot=(0, 25, 0))
        P_("Juego_Dado", (0.7, 0.7, 0.7), (bx + 0.45, 1.9, z + 0.4), "MARFIL", "SmoothPlastic", grupo="Juegos", rot=(0, 58, 0))
        for a in (-0.4, 0.45): P_("Juego_Dado_Punto", (0.12, 0.12, 0.12), (bx + a, 2.28, z + (-0.3 if a < 0 else 0.4)), "EBANO", "SmoothPlastic", grupo="Juegos", shape="Ball")
    else:                                                                # ábaco
        P_("Juego_Abaco_Base", (1.0, 0.3, 3.0), (bx, 0.15, z), "NOG", "Wood", grupo="Juegos")
        for a in (-1, 1): P_("Juego_Abaco_Poste", (0.3, 3.2, 0.3), (bx, 1.9, z + a*1.35), "NOG_OSC", "Wood", grupo="Juegos")
        for r in range(5):
            P_("Juego_Abaco_Varilla", (0.1, 0.1, 2.6), (bx, 0.9 + r*0.5, z), "LAT", "Metal", grupo="Juegos")
            for q in range(3): Zi.bola("Juego_Abaco_Cuenta", 0.42, (bx, 0.9 + r*0.5, z - 0.9 + q*0.5 + (0.8 if r % 2 else 0)), ["TERC", "ORO", "MARFIL", "CERA", "LAT2"][(r + q) % 5], "SmoothPlastic", grupo="Juegos")
    # farol colgante del nicho (lista faroles, n)
    fx, fy = sx*(HX - 2.3), 5.6
    P_("Farol_Cuerda", (0.08, 1.6, 0.08), (fx, 7.4, z), "HIERRO", "Metal", grupo="Faroles")
    P_("Farol_Tapa", (0.14, 1.2, 1.2), (fx, 6.62, z), "LAT", "Metal", grupo="Faroles", shape="Cylinder", rot=(0, 0, 90))
    P_("Farol_Cuerpo", (1.4, 1.1, 1.1), (fx, fy, z), "FIELTRO_O", "Fabric", grupo="Faroles", shape="Cylinder", rot=(0, 0, 90), lista="faroles", n=n,
       est=E2(("FIELTRO_O", "Fabric"), ("BOMB", "Neon")), luz=dict(tipo="PointLight", color="#FFC98A", brillo=1.0, rango=16, desde=1))
    P_("Farol_Base", (0.14, 1.2, 1.2), (fx, 4.82, z), "LAT", "Metal", grupo="Faroles", shape="Cylinder", rot=(0, 0, 90))
    Zi.ancla(f"Farol_{n}", (fx, fy, z), desc=f"farol {n} de 15 (un juego ganado una vez)")
    FAR.append(dict(n=n, lado="oeste" if sx < 0 else "este", z=z, juego=["tablero", "ruleta", "diana", "dados", "abaco"][t]))
# ------------------------------------------------------------------ 4. escalera de entrada (bajo la Trampilla_Foso) y pozo
NS, RISE, RUN = 26, 0.5, 0.85
for k in range(NS):
    P_("Escalon", (7.6, RISE*(k + 1), RUN + 0.02), (0, RISE*(k + 1)/2, Z1 + 1.2 + k*RUN + RUN/2), "PIEDRA" if k % 2 else "PIEDRA2", "Slate", grupo="Escalera", est=E6("FIELTRO_O", "FIELTRO_O", "FIELTRO_O", "PIEDRA", "#85796C", "#908272"))
ZT = Z1 + 1.2 + NS*RUN
for sx in (-1, 1):
    P_("Pozo_Pared", (1.0, 17.2, ZT - Z1 + 0.5), (sx*4.5, 8.6, (Z1 + ZT)/2 + 0.9), "FIELTRO_OO", "Slate", grupo="Escalera", est=PAR)
    for k in range(0, NS, 3):
        yy = RISE*(k + 1) + 0.9
        P_("Baranda_Poste", (0.2, 1.6, 0.2), (sx*3.6, yy, Z1 + 1.2 + k*RUN + 0.4), "LAT", "Metal", grupo="Escalera")
    P_("Baranda_Pasamanos", (0.22, 0.2, math.hypot(NS*RUN, NS*RISE)), (sx*3.6, RISE*NS/2 + 1.7, Z1 + 1.2 + NS*RUN/2), "NOG", "Wood", grupo="Escalera", rot=(-math.degrees(math.atan2(NS*RISE, NS*RUN)), 0, 0))
P_("Pozo_Cierre", (10.0, 6.4, 1.6), (0, 14.0, Z1 + 0.8), "FIELTRO_OO", "Slate", grupo="Escalera", est=PAR)
P_("Pozo_Techo", (9.4, 1.0, ZT - Z1 + 1.8), (0, RISE*NS + 4.2, (Z1 + ZT)/2 + 1.2), "FIELTRO_OO", "Slate", grupo="Escalera", est=PAR)
P_("Trampilla_Marco", (8.4, 0.5, 2.2), (0, RISE*NS + 3.55, ZT + 0.1), "NOG_OSC", "Wood", grupo="Escalera")
P_("Trampilla_Luz", (6.0, 0.1, 1.2), (0, RISE*NS + 3.8, ZT + 0.1), "ORO2", "Neon", grupo="Escalera", desde=3, est=E6("ORO2", "ORO2", "ORO2", "#B79A6A", "#E6C984", "#FFE7A0"))
# ------------------------------------------------------------------ 5. mesa de Tictac (club de mesa) y plano de Cantera (flag plano)
TX, TZ = -5.2, 10.0
P_("Tictac_Mesa", (3.6, 0.3, 2.4), (TX, 1.7, TZ), "NOG_MED", "Wood", grupo="Tictac")
for a in (-1, 1):
    for b in (-1, 1): P_("Tictac_Pata", (0.28, 1.6, 0.28), (TX + a*1.5, 0.8, TZ + b*0.9), "NOG_OSC", "Wood", grupo="Tictac")
for a in range(6):
    for b in range(4):
        if (a + b) % 2 == 0: P_("Tictac_Casilla", (0.34, 0.04, 0.34), (TX - 0.85 + a*0.34, 1.87, TZ - 0.5 + b*0.34), "MARFIL", "Wood", grupo="Tictac")
        else: P_("Tictac_Casilla", (0.34, 0.04, 0.34), (TX - 0.85 + a*0.34, 1.87, TZ - 0.5 + b*0.34), "EBANO2", "Wood", grupo="Tictac")
for dz in (-1.8, 1.8): P_("Tictac_Silla", (1.1, 0.2, 1.1), (TX, 1.1, TZ + dz), "NOG", "Wood", grupo="Tictac")
Zi.cil_v("Tictac_Ficha", 0.3, 0.3, (TX - 0.3, 2.05, TZ + 0.1), "LAT2", "Metal", grupo="Tictac")
P_("Plano_Atril", (0.3, 5.4, 0.3), (6.2, 2.7, 17.5), "NOG_OSC", "Wood", grupo="Plano", flag="plano")
P_("Plano_Tablero", (3.4, 2.6, 0.12), (6.2, 4.6, 17.5), "NOG", "Wood", grupo="Plano", flag="plano", rot=(-12, 0, 0))
P_("Plano_Papel", (3.0, 2.2, 0.08), (6.2, 4.6, 17.7), "PERG", "Fabric", grupo="Plano", flag="plano", rot=(-12, 0, 0))
for k in range(4): P_("Plano_Linea", (2.4 - 0.4*(k % 2), 0.07, 0.06), (6.2, 4.0 + 0.4*k, 17.78 + 0.03*k), "#3A5B8C", "Fabric", grupo="Plano", flag="plano", rot=(-12, 0, 0))
# ------------------------------------------------------------------ 6. la puerta secreta (flag plano) y el pasillo hacia la Cámara del Eco
P_("Muro_Falso", (6.12, 8.72, 0.9), (0, 4.3, ZF), "FIELTRO_OO", "Slate", grupo="PuertaSecreta", sinflag="plano", est=PAR)
P_("Puerta_Marco_Pilar", (1.2, 9.6, 1.6), (-3.6, 4.8, ZF + 0.2), "PIEDRA2", "Slate", grupo="PuertaSecreta", flag="plano")
P_("Puerta_Marco_Pilar", (1.2, 9.6, 1.6), (3.6, 4.8, ZF + 0.2), "PIEDRA2", "Slate", grupo="PuertaSecreta", flag="plano")
P_("Puerta_Marco_Dintel", (8.4, 1.2, 1.6), (0, 9.2, ZF + 0.2), "PIEDRA2", "Slate", grupo="PuertaSecreta", flag="plano")
P_("Puerta_Marco_Clave", (1.0, 0.9, 1.7), (0, 10.0, ZF + 0.25), "ORO", "Metal", grupo="PuertaSecreta", flag="plano")
P_("Puerta_Hoja", (6.0, 8.6, 0.7), (0, 4.3, ZF + 0.15), "PIEDRA", "Slate", grupo="PuertaSecreta", flag="plano", mueve="puerta")
for k in range(5):
    P_("Puerta_Pauta", (5.0, 0.16, 0.12), (0, 2.8 + 0.8*k, ZF + 0.55), "ORO2", "Neon", grupo="PuertaSecreta", flag="plano", mueve="puerta", rol="pauta")
for k, (x, y) in enumerate(((-1.6, 2.8), (-0.4, 3.6), (0.9, 4.4), (-0.3, 5.2), (1.5, 6.0))):
    Zi.bola("Puerta_Nota", 0.55, (x, y, ZF + 0.6), "ORO", "Neon", grupo="PuertaSecreta", flag="plano", mueve="puerta")
P_("Puerta_Luz", (4.0, 0.2, 0.2), (0, 5.0, ZF + 1.2), "ORO2", "Neon", grupo="PuertaSecreta", flag="plano", mueve="puerta", transparency=1,
   luz=dict(tipo="PointLight", color="#FFD98A", brillo=1.2, rango=20))
# pasillo detrás de la puerta (se abre con el plano)
PZ0, PZ1 = ZF - 0.5, ZF - 9.0
P_("Pasillo_Suelo", (6.0, 0.4, 9.0), (0, -0.2, (PZ0 + PZ1)/2), "PIEDRA2", "Slate", grupo="Pasillo", flag="plano")
P_("Pasillo_Techo", (8.0, 0.8, 9.0), (0, 9.0, (PZ0 + PZ1)/2), "PIEDRA2", "Slate", grupo="Pasillo", flag="plano")
for sx in (-1, 1): P_("Pasillo_Pared", (1.0, 8.6, 9.0), (sx*3.5, 4.3, (PZ0 + PZ1)/2), "PIEDRA2", "Slate", grupo="Pasillo", flag="plano")
for k in range(3): P_("Pasillo_Huella", (0.9, 0.04, 0.45), (0.0 + (-0.5 if k % 2 else 0.5), 0.02, PZ0 - 1.8 - k*2.4), "ORO2", "Neon", grupo="Pasillo", flag="plano")
P_("Pasillo_Tapon", (6.0, 8.6, 0.4), (0, 4.3, PZ1 - 0.2), "EBANO2", "Slate", grupo="Pasillo", flag="plano", rol="tapon")
P_("Pasillo_Tapon_Nota", (0.12, 1.6, 1.2), (0, 3.0, PZ1 + 0.05), "ORO", "Neon", grupo="Pasillo", flag="plano", rol="tapon")
# ------------------------------------------------------------------ anclas
Zi.ancla("Trampilla_Foso_Base", (0, RISE*NS + 3.9, ZT + 0.1), (0, 0, 0), desc="punto de encaje bajo la Trampilla_Foso del Escenario (Lobby 1)")
Zi.ancla("Escalera_Inicio", (0, RISE*NS + 1.0, ZT - 1.0), (0, 1.5, Z1), desc="parte alta de la escalera")
Zi.ancla("Escalera_Fin", (0, 1.0, Z1 - 1.0), (0, 1.5, Z0), desc="pie de la escalera, entrada a la Galería")
Zi.ancla("PuntoNPC_Cantera", (7.2, 0, 11.0), (0, 1.5, 6.0), desc="Maruja Cantera recibe a la línea")
Zi.ancla("PuntoNPC_Tictac", (TX, 0, TZ - 2.2), (TX, 1.8, TZ), desc="Tictac, el autómata, junto a su mesa")
Zi.ancla("Plano_Marco", (6.2, 4.6, 17.7), (6.2, 4.6, 24), desc="el plano que entrega Maruja (Página 4)")
Zi.ancla("Puerta_Eco", (0, 0, ZF + 1.2), (0, 3, ZF - 8), desc="la puerta secreta de la Cámara del Eco")
Zi.ancla("Pasillo_Eco_Fin", (0, 0, PZ1 + 0.2), (0, 2, PZ1 - 20), desc="fin del pasillo: aquí encaja la Cámara del Eco")
Zi.ancla("Camara_PG_Galeria", (0, 6.5, Z1 + 4.0), (0, 3.5, -20), fov=62, desc="PG de la Galería desde la escalera")
Zi.ancla("Camara_Escalera", (0, RISE*NS + 2.4, ZT - 1.5), (0, 3, Z1 - 4), fov=58, desc="descenso por la escalera (C14)")
Zi.ancla("Camara_PM_Cantera", (2.4, 2.8, 16.0), (7.2, 2.8, 11.0), fov=42, desc="PM de Maruja Cantera")
Zi.ancla("Camara_Puerta", (0, 3.4, ZF + 12), (0, 4.0, ZF), fov=50, desc="la puerta secreta de frente")
Zi.ancla("Camara_Picado_Galeria", (0, 38, LZ), (0, 0, LZ - 0.1), fov=60, desc="picado cenital de toda la Galería")
Zi.ancla("Camara_Techo", (0, 1.8, Z1 - 6), (0, H, Z0 + 12), fov=58, desc="plano al techo: el fieltro que se derrite (estado 4)")
Zi.ancla("VFX_Polvo_Foso", (0, 9.5, LZ), desc="motas de polvo que flotan")
Zi.ancla("VFX_Gotera", (0, H - 1.0, LZ + 6), desc="goteras del fieltro derretido (estado 4)")
Zi.ancla("VFX_Puerta_Polvo", (0, 0.2, ZF + 0.8), desc="polvo al abrirse la puerta")
Zi.extra["faroles"] = FAR
Zi.extra["abre"] = "zona_foso"
Zi.extra["puerta"] = dict(grupo="puerta", dy=8.8, dur=3.0)
Zi.extra["techo"] = dict(derrite_desde=4)
Zi.guardar(["-- Marco LOCAL: origen = centro del suelo de la Galería, +Z hacia la escalera (Trampilla_Foso), puerta secreta al fondo (-Z). Estado global = StoryData.actosCompletos; se abre con desbloqueados.zona_foso.",
            "-- lista faroles n=1..15 (juegos ganados); flag plano = Página 4: aparece la puerta secreta (mueve=puerta, sube Z.PUERTA.dy) y el pasillo hacia la Cámara del Eco; techo de fieltro (hasta 3) -> bóveda de estrellas (desde 4)."])
