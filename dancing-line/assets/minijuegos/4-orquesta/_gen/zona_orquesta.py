# Zona 3D de «La Orquesta del Granero» (~50x56 studs, sustituye a Lluvia de Notas). Parts de Roblox + anclas (Attachments).
# Marco LOCAL: X derecha, Y arriba, +Z hacia la plaza. Concha acústica de nogal y latón (36x24) dentro de un portalón de granero rojo,
# con 4 gradas de animales (Izquierda / Arriba / Derecha / Abajo), atril del director 6x6 delante y explanada de público con balas de paja.
# Salida: zona/zona_orquesta.json + zona/roblox/ZonaOrquestaData.lua — ConstruirZonaOrquesta.lua construye el Model.
import json, math, os, sys
import numpy as np
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
from comun import R, euler
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/4-orquesta/zona"
C = dict(NOG_OSC="#3A2619", NOG="#4E3424", NOG_MED="#674630", CLARA="#8A6342", T1="#5C3E2A", T2="#523726", T3="#4A3122",
         LAT="#B48F55", LAT2="#CDAE72", CERA="#7E2E25", CERA_OSC="#6E2620", PERG="#E3D3B0", PERG2="#D6C29A", HIERRO="#3A3532",
         BOMB="#FFD49A", PIEDRA="#5E554C", PIEDRA2="#4E463F", ROJO_G="#8A3426", ROJO_G2="#6F2A20", BLANCO_G="#D9CDB4",
         PAJA="#C9A24E", PAJA2="#B08A3C", PAJA3="#DDB85E", TELON="#6E2620", TELON2="#58201A")
SEC = {"Izq": dict(col="#7FA06A", claro="#A9CC8E", nombre="Izquierda"), "Arr": dict(col="#E0A63C", claro="#F4CB70", nombre="Arriba"),
       "Der": dict(col="#6F8FB0", claro="#9CBAD6", nombre="Derecha"), "Aba": dict(col="#C4675A", claro="#E39484", nombre="Abajo")}
P, A = [], []
_n = {}
def nom(n):
    if n in _n: _n[n] += 1; return f"{n}_{_n[n]}"
    _n[n] = 1; return n
def part(n, size, pos, col, mat="Wood", rot=(0, 0, 0), shape="Block", grupo="Decorado", **ex):
    d = dict(name=nom(n), shape=shape, size=[round(float(v), 3) for v in size], center=[round(float(v), 3) for v in pos],
             rot=[round(float(v), 2) for v in rot], color=C.get(col, col), material=mat, grupo=grupo)
    d.update(ex); P.append(d); return d
def cil_v(n, diam, alto, pos, col, mat="Wood", **ex): return part(n, (alto, diam, diam), pos, col, mat, rot=(0, 0, 90), shape="Cylinder", **ex)
def cil_m(n, diam, largo, pos, Rm, col, mat="Wood", **ex): return part(n, (largo, diam, diam), pos, col, mat, rot=euler(Rm), shape="Cylinder", **ex)
def caja_m(n, size, pos, Rm, col, mat="Wood", **ex): return part(n, size, pos, col, mat, rot=euler(Rm), **ex)
def ancla(n, pos, mira=None, **ex):
    A.append(dict(name=n, pos=[round(float(v), 3) for v in pos], mira=[round(float(v), 3) for v in mira] if mira is not None else None, **ex))
def Ry(a): return R(0, a, 0)
def yaw_de(dx, dz): return math.degrees(math.atan2(dx, dz))

SUELO = 0.4
CC = np.array([0.0, -8.0]); CR = 18.0; EY = 1.6          # concha: centro (x,z), radio; cara superior de la tarima
AZ = 3.4; AY = SUELO + 1.6                                 # atril 6x6: centro z, cara superior

# ------------------------------------------------------------------ 1. suelo general 50x56 (tablones) + filo
part("Suelo_Base", (50, 0.36, 56), (0, 0.18, -2), "NOG_OSC", grupo="Suelo")
part("Suelo_Filo", (50.6, 0.14, 56.6), (0, 0.07, -2), "LAT", "Metal", grupo="Suelo")
for i in range(14):
    z = -28 + 2 + i*4.0
    cortes = [-24.6, -24.6 + (18 if i % 2 else 29), 24.6]
    for j in range(2):
        a, b = cortes[j], cortes[j + 1]
        part("Tablon", (b - a - 0.1, 0.08, 3.9), ((a + b)/2, SUELO - 0.04, z), ("T1", "T2", "T3")[(i + j) % 3], grupo="Suelo")

# ------------------------------------------------------------------ 2. tarima de la orquesta (medio disco R18 + delantal) con candilejas
cx, cz = CC
N_T = 12
for k in range(N_T):                                       # medio disco con sectores (cuñas) de tablero
    a0, a1 = -90 + 180*k/N_T, -90 + 180*(k + 1)/N_T; am = math.radians((a0 + a1)/2)
    w = 2*CR*math.sin(math.radians(180/N_T/2)) + 0.1
    dy = 0.01*(k + 1)                                      # cada cuña a su altura: se solapan cerca del centro y caras coplanares parpadean (z-fighting)
    caja_m("Tarima_Sector", (w, EY - SUELO + dy, CR), (cx + math.sin(am)*CR/2, (EY + SUELO + dy)/2, cz - math.cos(am)*CR/2), Ry(yaw_de(math.sin(am), -math.cos(am))),
           ("NOG", "NOG_MED")[k % 2], grupo="Tarima")
part("Tarima_Delantal", (36, EY - SUELO, 4.2), (0, (EY + SUELO)/2, cz + 2.1), "NOG", grupo="Tarima")
part("Tarima_Delantal_Filo", (36.2, 0.16, 0.3), (0, EY - 0.02, cz + 4.15), "LAT", "Metal", grupo="Tarima")
part("Tarima_Zocalo", (36.2, EY - SUELO - 0.2, 0.12), (0, (EY + SUELO)/2 - 0.1, cz + 4.26), "ROJO_G", grupo="Tarima")
for i in range(9):                                         # candilejas: cajitas de latón con luz hacia la concha
    x = -16 + i*4
    part("Candileja_Caja", (1.6, 0.36, 0.6), (x, EY + 0.18, cz + 3.7), "LAT", "Metal", grupo="Luces")
    part("Candileja_Luz", (1.3, 0.16, 0.08), (x, EY + 0.22, cz + 3.38), "BOMB", "Neon", grupo="Luces",
         **({"luz": dict(tipo="SpotLight", cara="Back", color="#FFD9A6", brillo=1.2, rango=18, angulo=70, sombras=False)} if i % 2 == 0 else {}))
for x in (-1.6, 1.6):                                      # escalones del delantal hacia el atril
    pass
for j in range(2):
    part("Escalon_Tarima", (4.0, 0.4*(j + 1), 1.0), (0, SUELO + 0.2*(j + 1), cz + 4.8 + (1 - j)*1.0), "NOG_MED", grupo="Tarima")

# ------------------------------------------------------------------ 3. concha acústica: 13 franjas x 4 paneles que se curvan hacia dentro + costillas de latón
N_F = 13; HP = 3.3; TILT = (0, 13, 27, 42); RB = CR + 0.2
CORONA = []
def tira(a_grados, ancho_fn, grosor, col_fn, mat, grupo, nombre, extra_y=0.0):
    a = math.radians(a_grados); dentro = np.array([-math.sin(a), 0, math.cos(a)])
    p = np.array([cx + math.sin(a)*RB, EY + extra_y, cz - math.cos(a)*RB])
    yaw = yaw_de(dentro[0], dentro[2]); r = RB
    for k, t in enumerate(TILT):
        Rm = Ry(yaw) @ R(t, 0, 0); u = Rm @ np.array([0, 1, 0])
        c = p + u*HP/2
        caja_m(nombre, (ancho_fn(r), HP + 0.02, grosor), c, Rm, col_fn(k), mat, grupo=grupo)
        p = p + u*HP; r = math.hypot(p[0] - cx, p[2] - cz)
    return p
for i in range(N_F):
    am = -90 + 180*(i + 0.5)/N_F
    fin = tira(am, lambda r: 2*r*math.sin(math.radians(90/N_F)) + 0.12, 0.5, lambda k: ("NOG_MED", "CLARA", "NOG_MED", "NOG")[k] if i % 2 else ("NOG", "NOG_MED", "CLARA", "NOG_MED")[k], "Wood", "Concha", "Concha_Panel")
    CORONA.append(fin)
for i in range(N_F + 1):
    am = -90 + 180*i/N_F
    tira(am, lambda r: 0.32, 0.7, lambda k: "LAT", "Metal", "Concha", "Concha_Costilla")
# corona: aro de latón sobre el borde superior + lámparas interiores
for i in range(len(CORONA) - 1):
    a, b = CORONA[i], CORONA[i + 1]; m = (a + b)/2; d = b - a
    caja_m("Concha_Corona", (np.linalg.norm(d) + 0.3, 0.5, 0.8), m + [0, 0.1, 0], Ry(yaw_de(d[2], -d[0])) if False else R(0, math.degrees(math.atan2(-d[2], d[0])), 0), "LAT", "Metal", grupo="Concha")
for i in (2, 6, 10):
    q = CORONA[i]; d = np.array([cx - q[0], 0, cz - q[2]]); d /= np.linalg.norm(d)
    part("Concha_Lampara", (0.9, 0.9, 0.9), q + d*1.2 - [0, 1.4, 0], "BOMB", "Neon", shape="Ball", grupo="Luces",
         luz=dict(tipo="PointLight", color="#FFCF94", brillo=1.3, rango=20))
    part("Concha_Lampara_Tapa", (1.1, 0.3, 1.1), q + d*1.2 - [0, 0.85, 0], "LAT2", "Metal", grupo="Luces")
# telón recogido a los lados
for s in (-1, 1):
    x = s*(CR + 0.6)
    part("Telon", (0.9, 11.0, 2.6), (x, EY + 5.5, cz + 0.6), "TELON", "Fabric", grupo="Concha")
    part("Telon_Pliegue", (0.5, 11.0, 0.9), (x - s*0.5, EY + 5.5, cz + 1.4), "TELON2", "Fabric", grupo="Concha")
    part("Telon_Alzapano", (1.1, 0.3, 2.9), (x, EY + 4.0, cz + 0.6), "LAT", "Metal", grupo="Concha")
    part("Telon_Borla", (0.36, 0.8, 0.36), (x - s*0.4, EY + 3.4, cz + 2.0), "LAT2", "Fabric", grupo="Concha")

# ------------------------------------------------------------------ 4. portalón de granero (marco rojo con frontón) + ovaciómetro en el pajar
PX = CR + 1.6; PZ = cz + 0.8; PH = 15.5
for s in (-1, 1):
    part("Granero_Poste", (1.4, PH, 1.6), (s*PX, SUELO + PH/2, PZ), "ROJO_G", grupo="Granero", colision=True)
    part("Granero_Poste_Base", (1.8, 1.0, 2.0), (s*PX, SUELO + 0.5, PZ), "PIEDRA2", "Slate", grupo="Granero")
    for y in (4.5, 10.5):
        caja_m("Granero_Aspa", (0.4, 6.4, 0.3), (s*PX, SUELO + y, PZ + 0.86), R(0, 0, 32), "BLANCO_G", grupo="Granero")
        caja_m("Granero_Aspa", (0.4, 6.4, 0.3), (s*PX, SUELO + y, PZ + 0.86), R(0, 0, -32), "BLANCO_G", grupo="Granero")
    # faldones del frontón
    L = math.hypot(PX + 0.8, 7.0)
    caja_m("Granero_Faldon", (L, 1.2, 1.8), (s*(PX + 0.8)/2, SUELO + PH + 3.4, PZ), R(0, 0, -s*math.degrees(math.atan2(7.0, PX + 0.8))), "ROJO_G", grupo="Granero")
    caja_m("Granero_Faldon_Filo", (L, 0.3, 1.9), (s*(PX + 0.8)/2 - s*0.25, SUELO + PH + 4.05, PZ), R(0, 0, -s*math.degrees(math.atan2(7.0, PX + 0.8))), "BLANCO_G", grupo="Granero")
part("Granero_Dintel", (2*PX + 1.4, 1.3, 1.7), (0, SUELO + PH - 0.2, PZ), "ROJO_G2", grupo="Granero")
part("Granero_Fronton", (2*PX - 6, 4.6, 0.6), (0, SUELO + PH + 2.6, PZ - 0.4), "ROJO_G", grupo="Granero")
part("Granero_Fronton2", (2*PX - 18, 2.6, 0.6), (0, SUELO + PH + 5.6, PZ - 0.4), "ROJO_G", grupo="Granero")
# pajar: puertecilla con el OVACIÓMETRO (esfera de latón, aguja = barra de ovación)
OY = SUELO + PH + 3.6; OZ = PZ + 0.1
cil_m("Ovacion_Marco", 5.2, 0.5, (0, OY, OZ), R(0, 90, 0), "LAT", "Metal", grupo="Ovacion")
cil_m("Ovacion_Esfera", 4.6, 0.3, (0, OY, OZ + 0.15), R(0, 90, 0), "PERG", "SmoothPlastic", grupo="Ovacion")
for k in range(9):
    a = math.radians(-80 + 20*k)
    caja_m("Ovacion_Marca", (0.16, 0.6 if k % 2 == 0 else 0.4, 0.06), (math.sin(a)*1.85, OY + math.cos(a)*1.85, OZ + 0.33), R(0, 0, -math.degrees(a)),
           "CERA" if k >= 7 else "HIERRO", "SmoothPlastic", grupo="Ovacion")
for k in range(5):                                         # luces de la ovación (se encienden por quintos)
    a = math.radians(-60 + 30*k)
    part("Ovacion_Luz", (0.4, 0.4, 0.2), (math.sin(a)*2.9, OY + math.cos(a)*2.9 - 0.2, OZ + 0.2), "BOMB", "Neon", shape="Ball", grupo="Ovacion", rol=f"luz_ovacion_{k+1}")
caja_m("Ovacion_Aguja", (0.18, 1.8, 0.08), (0.35, OY + 0.75, OZ + 0.4), R(0, 0, -25), "CERA_OSC", "SmoothPlastic", grupo="Ovacion", rol="aguja_ovacion")
cil_m("Ovacion_Eje", 0.5, 0.2, (0, OY, OZ + 0.45), R(0, 90, 0), "LAT2", "Metal", grupo="Ovacion")
# veleta-nota en la cumbre (corchea de latón)
part("Cumbre_Mastil", (0.2, 2.4, 0.2), (0, SUELO + PH + 8.4, PZ), "HIERRO", "Metal", grupo="Granero")
part("Cumbre_Corchea", (0.9, 0.7, 0.2), (-0.1, SUELO + PH + 9.2, PZ), "LAT2", "Metal", shape="Ball", grupo="Granero")
caja_m("Cumbre_Corchea_Plica", (0.16, 1.6, 0.16), (0.32, SUELO + PH + 10.0, PZ), R(0, 0, 0), "LAT2", "Metal", grupo="Granero")
caja_m("Cumbre_Corchea_Bandera", (0.7, 0.2, 0.16), (0.62, SUELO + PH + 10.6, PZ), R(0, 0, -30), "LAT2", "Metal", grupo="Granero")

# ------------------------------------------------------------------ 5. las 4 gradas de animales (Izquierda / Arriba / Derecha / Abajo)
GRADAS = {}
def grada(sec, centro, yaw, largo, alto, fondo, n=4, paja=False):
    c = np.array(centro, float); Rm = Ry(yaw); s = SEC[sec]
    col = "PAJA" if paja else "NOG_MED"
    caja_m(f"Grada_{sec}", (largo, alto, fondo), (c[0], EY + alto/2, c[1]), Rm, col, "Grass" if paja else "Wood", grupo="Gradas")
    caja_m(f"Grada_{sec}_Filo", (largo + 0.1, 0.14, 0.24), np.array([c[0], EY + alto - 0.05, c[1]]) + Rm @ [0, 0, fondo/2], Rm, "LAT", "Metal", grupo="Gradas")
    caja_m(f"Grada_{sec}_Faja", (largo + 0.06, alto*0.5, 0.1), np.array([c[0], EY + alto*0.45, c[1]]) + Rm @ [0, 0, fondo/2 + 0.02], Rm, s["col"], "Fabric", grupo="Gradas")
    asientos = []
    for k in range(n):
        x = -largo/2 + largo*(k + 0.5)/n
        p = np.array([c[0], EY + alto, c[1]]) + Rm @ [x, 0, -0.2]
        asientos.append(p)
        # atrilito de músico delante de cada asiento
        q = np.array([c[0], EY + alto, c[1]]) + Rm @ [x + 0.5, 0, fondo/2 - 0.35]
        part("Atrilito_Pie", (0.1, 1.1, 0.1), q + [0, 0.55, 0], "HIERRO", "Metal", grupo="Gradas")
        caja_m("Atrilito_Tabla", (0.8, 0.55, 0.06), q + [0, 1.2, 0], Rm @ R(-25, 0, 0), "NOG_OSC", grupo="Gradas")
        caja_m("Atrilito_Partitura", (0.66, 0.44, 0.03), q + [0, 1.21, 0] + Rm @ [0, 0.01, 0.05], Rm @ R(-25, 0, 0), "PERG", "SmoothPlastic", grupo="Gradas")
    # estandarte de sección (forma de flecha distinta = no depende del color) + farol de entrada (se enciende 1 tiempo antes)
    b = np.array([c[0], EY + alto, c[1]]) + Rm @ [largo/2 + 0.6, 0, -fondo/2 + 0.4]
    part("Estandarte_Mastil", (0.18, 4.6, 0.18), b + [0, 2.3, 0], "LAT", "Metal", grupo="Gradas")
    caja_m(f"Estandarte_{sec}", (1.5, 1.9, 0.08), b + [0, 3.5, 0] + Rm @ [0, 0, 0.12], Rm, s["col"], "Fabric", grupo="Gradas")
    ang = {"Izq": 180, "Arr": 90, "Der": 0, "Aba": -90}[sec]          # chevrón que apunta a la dirección del gesto
    for sg in (-1, 1):
        a2 = math.radians(ang + sg*135); off = np.array([math.cos(math.radians(ang))*0.12 + math.cos(a2)*0.28, math.sin(math.radians(ang))*0.12 + math.sin(a2)*0.28, 0.18])
        caja_m(f"Estandarte_{sec}_Flecha", (0.62, 0.17, 0.1), b + [0, 3.5, 0] + Rm @ off, Rm @ R(0, 0, ang + sg*135), "PERG", "SmoothPlastic", grupo="Gradas")
    f = np.array([c[0], EY + alto, c[1]]) + Rm @ [0, 0, fondo/2 + 0.5]
    part(f"Farol_{sec}", (1.0, 1.0, 1.0), (f[0], EY + 0.9 if alto < 1 else EY + alto + 0.1, f[2]), s["claro"], "Neon", shape="Ball", grupo="Gradas", rol=f"farol_{sec}",
         transparency=0.1, luz=dict(tipo="PointLight", color=s["claro"], brillo=0, rango=14))
    GRADAS[sec] = dict(centro=c, yaw=yaw, alto=alto, asientos=asientos, farol=f)
grada("Arr", (0, -21.0), 0, 13.0, 2.6, 3.6)
grada("Izq", (-11.6, -13.2), 58, 11.0, 1.4, 3.4)
grada("Der", (11.6, -13.2), -58, 11.0, 1.4, 3.4)
grada("Aba", (0, -7.6), 0, 12.0, 0.6, 2.8, paja=True)
# balas de paja de decoración en la tarima (granero)
for (x, z, yaw) in ((-15.6, -4.8, 20), (15.2, -5.2, -14), (-6.5, -16.5, 8), (6.8, -16.2, -10)):
    caja_m("Bala_Tarima", (2.2, 1.1, 1.3), (x, EY + 0.55, z), Ry(yaw), "PAJA2", "Grass", grupo="Decorado")
    caja_m("Bala_Tarima_Cuerda", (2.24, 1.14, 0.1), (x, EY + 0.55, z), Ry(yaw), "PAJA3", "Fabric", grupo="Decorado")

# ------------------------------------------------------------------ 6. atril del director 6x6 (+ rosa de 4 flechas en el suelo) y escalerilla
part("Atril_Base", (6, AY - SUELO, 6), (0, (AY + SUELO)/2, AZ), "NOG", grupo="Atril", superficie="atril")
part("Atril_Tapa", (6.2, 0.16, 6.2), (0, AY - 0.06, AZ), "NOG_MED", grupo="Atril")
part("Atril_Filo", (6.3, 0.12, 6.3), (0, AY - 0.18, AZ), "LAT", "Metal", grupo="Atril")
for s in (-1, 1):
    part("Atril_Paño", (0.08, AY - SUELO - 0.4, 4.6), (s*3.12, (AY + SUELO)/2 - 0.1, AZ), "CERA", "Fabric", grupo="Atril")
part("Atril_Paño_Frente", (4.6, AY - SUELO - 0.4, 0.08), (0, (AY + SUELO)/2 - 0.1, AZ - 3.12), "CERA", "Fabric", grupo="Atril")
for j in range(3):
    part("Atril_Escalon", (2.6, 0.4*(j + 1) + 0.05, 0.8), (0, SUELO + (0.4*(j + 1))/2, AZ + 3.0 + (2 - j)*0.8 + 0.4), "NOG_MED", grupo="Atril")
# barandilla: postes + pasamanos (frente y lados, se abre detrás)
for (x0, z0, x1, z1) in ((-2.8, AZ - 2.8, 2.8, AZ - 2.8), (-2.8, AZ - 2.8, -2.8, AZ + 2.2), (2.8, AZ - 2.8, 2.8, AZ + 2.2)):
    n = int(max(abs(x1 - x0), abs(z1 - z0))/1.4) + 1
    for k in range(n + 1):
        t = k/n; part("Atril_Balaustre", (0.16, 1.1, 0.16), (x0 + (x1 - x0)*t, AY + 0.55, z0 + (z1 - z0)*t), "LAT", "Metal", grupo="Atril")
    part("Atril_Pasamanos", (abs(x1 - x0) + 0.3, 0.18, abs(z1 - z0) + 0.3), ((x0 + x1)/2, AY + 1.15, (z0 + z1)/2), "LAT2", "Metal", grupo="Atril")
# facistol con la partitura y la batuta de repuesto
part("Facistol_Pie", (0.24, 1.6, 0.24), (0, AY + 0.8, AZ - 1.9), "NOG_OSC", grupo="Atril")
part("Facistol_Base", (0.9, 0.12, 0.9), (0, AY + 0.06, AZ - 1.9), "LAT", "Metal", grupo="Atril")
caja_m("Facistol_Tabla", (1.7, 1.1, 0.1), (0, AY + 1.85, AZ - 1.95), R(30, 0, 0), "NOG_MED", grupo="Atril")
caja_m("Facistol_Partitura", (1.5, 0.95, 0.04), (0, AY + 1.87, AZ - 1.88), R(30, 0, 0), "PERG", "SmoothPlastic", grupo="Atril")
caja_m("Facistol_Batuta", (0.06, 0.06, 1.0), (0.6, AY + 1.5, AZ - 1.62), R(30, 70, 0), "PERG2", "Wood", grupo="Atril")
# rosa de 4 flechas en el suelo del atril (cada brazo con el color y la forma de su sección)
for sec, (dx, dz) in {"Izq": (-1, 0), "Arr": (0, -1), "Der": (1, 0), "Aba": (0, 1)}.items():
    p = np.array([dx*1.5, AY + 0.01, AZ + 0.4 + dz*1.5]); yaw = yaw_de(dx, dz)
    caja_m(f"Rosa_{sec}", (0.9, 0.04, 1.3), p, Ry(yaw), SEC[sec]["col"], "SmoothPlastic", grupo="Atril", rol=f"rosa_{sec}")
    caja_m(f"Rosa_{sec}_Punta", (0.95, 0.04, 0.95), p + np.array([dx, 0, dz])*0.75, Ry(yaw + 45), SEC[sec]["col"], "SmoothPlastic", grupo="Atril")
cil_v("Rosa_Centro", 1.3, 0.05, (0, AY + 0.02, AZ + 0.4), "LAT2", "Metal", grupo="Atril")

# ------------------------------------------------------------------ 7. explanada de público: filas de balas de paja + pasillo, arco de entrada, taquilla
FILAS = (10.6, 14.2, 17.8, 21.4)
PUBLICO = []
for r_, z in enumerate(FILAS):
    for s in (-1, 1):
        n = 4 if r_ < 2 else 5
        for k in range(n):
            x = s*(2.6 + 1.3 + k*2.8)
            if abs(x) > 23.2: continue
            if r_ == 3 and abs(x + 12.6) < 1.6: continue        # hueco frente a la taquilla (Remigio y la cola)
            caja_m("Bala_Publico", (2.6, 1.0, 1.3), (x, SUELO + 0.5, z), Ry(0), ("PAJA", "PAJA2")[(k + r_) % 2], "Grass", grupo="Publico")
            caja_m("Bala_Publico_Cuerda", (0.1, 1.04, 1.34), (x - 0.7, SUELO + 0.5, z), Ry(0), "PAJA3", "Fabric", grupo="Publico")
            caja_m("Bala_Publico_Cuerda", (0.1, 1.04, 1.34), (x + 0.7, SUELO + 0.5, z), Ry(0), "PAJA3", "Fabric", grupo="Publico")
            if k % 2 == 0: PUBLICO.append((x, SUELO + 1.0, z))
part("Publico_Zona", (46, 6, 16), (0, SUELO + 3, 16), "#FFFFFF", "SmoothPlastic", grupo="Publico", transparency=1, sensor=True, colision=False, rol="zona_publico")
# arco de entrada (+Z) con faroles
EZ = 25.0
for s in (-1, 1):
    part("Arco_Poste", (0.9, 7.0, 0.9), (s*4.2, SUELO + 3.5, EZ), "ROJO_G", grupo="Entrada")
    part("Arco_Farol", (0.7, 0.9, 0.7), (s*4.2, SUELO + 7.4, EZ), "BOMB", "Neon", grupo="Luces", transparency=0.15, luz=dict(tipo="PointLight", color="#FFC07A", brillo=1.4, rango=16))
    part("Arco_Farol_Tapa", (0.9, 0.2, 0.9), (s*4.2, SUELO + 7.95, EZ), "HIERRO", "Metal", grupo="Luces")
part("Arco_Dintel", (10.2, 1.2, 1.0), (0, SUELO + 6.4, EZ), "ROJO_G2", grupo="Entrada")
part("Arco_Rotulo", (7.0, 0.9, 0.12), (0, SUELO + 6.4, EZ + 0.56), "PERG", "SmoothPlastic", grupo="Entrada", rol="rotulo")
caja_m("Arco_Nota_L", (0.7, 0.7, 0.14), (-4.2, SUELO + 6.4, EZ + 0.56), R(0, 0, 45), "LAT2", "Metal", grupo="Entrada")
caja_m("Arco_Nota_R", (0.7, 0.7, 0.14), (4.2, SUELO + 6.4, EZ + 0.56), R(0, 0, 45), "LAT2", "Metal", grupo="Entrada")
# taquilla de Remigio (izquierda de la entrada)
TQ = np.array([-13.0, 23.0])
part("Taquilla", (3.4, 3.2, 2.6), (TQ[0], SUELO + 1.6, TQ[1]), "ROJO_G", grupo="Taquilla")
part("Taquilla_Mostrador", (3.6, 0.2, 0.8), (TQ[0], SUELO + 1.5, TQ[1] - 1.6), "NOG_MED", grupo="Taquilla")
part("Taquilla_Ventana", (2.4, 1.2, 0.08), (TQ[0], SUELO + 2.3, TQ[1] - 1.31), "BOMB", "Neon", grupo="Taquilla", transparency=0.2)
caja_m("Taquilla_Tejado_L", (2.1, 0.2, 3.2), (TQ[0] - 0.9, SUELO + 3.6, TQ[1]), R(0, 0, 28), "ROJO_G2", grupo="Taquilla")
caja_m("Taquilla_Tejado_R", (2.1, 0.2, 3.2), (TQ[0] + 0.9, SUELO + 3.6, TQ[1]), R(0, 0, -28), "ROJO_G2", grupo="Taquilla")
part("Taquilla_Rollo", (0.5, 0.5, 0.5), (TQ[0] + 1.0, SUELO + 1.85, TQ[1] - 1.7), "CERA", "SmoothPlastic", grupo="Taquilla", shape="Ball")
# mesa de afinación de Lula (izquierda del atril): banco, estuches, diapasón
LM = np.array([-12.6, 4.6])
part("Banco_Lula", (4.0, 0.3, 1.8), (LM[0], SUELO + 1.3, LM[1]), "NOG_MED", grupo="Taller")
for sx in (-1.7, 1.7): part("Banco_Lula_Pata", (0.3, 1.1, 1.5), (LM[0] + sx, SUELO + 0.6, LM[1]), "NOG_OSC", grupo="Taller")
caja_m("Estuche_Violin", (0.9, 0.36, 2.1), (LM[0] - 0.9, SUELO + 1.63, LM[1]), Ry(80), "NOG_OSC", "Leather", grupo="Taller")
caja_m("Estuche_Cierre", (0.3, 0.1, 0.12), (LM[0] - 0.9, SUELO + 1.84, LM[1] - 0.35), Ry(80), "LAT2", "Metal", grupo="Taller")
part("Caja_Lengüetas", (0.8, 0.5, 0.6), (LM[0] + 0.7, SUELO + 1.7, LM[1] + 0.2), "CERA", "Wood", grupo="Taller")
part("Diapason_Gigante", (0.12, 1.6, 0.12), (LM[0] + 1.6, SUELO + 2.25, LM[1] - 0.3), "LAT2", "Metal", grupo="Taller")
for s in (-1, 1): part("Diapason_Punta", (0.1, 0.9, 0.1), (LM[0] + 1.6 + s*0.14, SUELO + 3.3, LM[1] - 0.3), "LAT2", "Metal", grupo="Taller")
caja_m("Estuche_Tuba", (1.6, 1.3, 1.3), (LM[0] + 2.8, SUELO + 0.65, LM[1] + 1.4), Ry(-15), "NOG", "Leather", grupo="Taller")
# tarimilla del golem (derecha del atril)
GX, GZ = 13.4, 4.4
cil_v("Golem_Tarima", 5.2, 0.8, (GX, SUELO + 0.4, GZ), "NOG", grupo="Golem")
cil_v("Golem_Tarima_Filo", 5.4, 0.14, (GX, SUELO + 0.8, GZ), "LAT", "Metal", grupo="Golem")
for k in range(8):
    a = math.radians(45*k); part("Golem_Tarima_Clavo", (0.25, 0.12, 0.25), (GX + math.sin(a)*2.4, SUELO + 0.84, GZ + math.cos(a)*2.4), "LAT2", "Metal", grupo="Golem")

# ------------------------------------------------------------------ 8. luces: 2 torres de focos delante + guirnaldas sobre el público
YT = 16.0
FOCOS = []
def foco(n, pos, objetivo, color, brillo, rango, angulo, sombras):
    pos = np.array(pos, float); d = np.array(objetivo, float) - pos; d /= np.linalg.norm(d)
    yaw = math.degrees(math.atan2(-d[0], -d[2])); pitch = math.degrees(math.asin(d[1])); Rf = Ry(yaw) @ R(pitch, 0, 0)
    caja_m(f"{n}_Carcasa", (1.1, 1.1, 1.5), pos, Rf, "LAT", "Metal", grupo="Luces")
    caja_m(f"{n}_Visera", (1.4, 1.4, 0.18), pos + Rf @ np.array([0, 0, -0.8]), Rf, "LAT2", "Metal", grupo="Luces")
    caja_m(f"{n}_Lente", (0.86, 0.86, 0.06), pos + Rf @ np.array([0, 0, -0.92]), Rf, "BOMB", "Neon", grupo="Luces",
           luz=dict(tipo="SpotLight", cara="Front", color=color, brillo=brillo, rango=rango, angulo=angulo, sombras=sombras))
    return dict(pos=pos.tolist(), obj=list(objetivo), color=color, angulo=angulo)
TORRES = [(-23.0, 7.0), (23.0, 7.0), (-23.0, 24.5), (23.0, 24.5)]
for i, (x, z) in enumerate(TORRES):
    alto = YT if i < 2 else 9.0
    part("Torre_Base", (1.8, 0.8, 1.8), (x, SUELO + 0.4, z), "PIEDRA2", "Slate", grupo="Luces")
    part("Torre", (0.7, alto - SUELO, 0.7), (x, (alto + SUELO)/2, z), "HIERRO", "Metal", grupo="Luces", colision=True)
    part("Torre_Remate", (0.7, 0.7, 0.7), (x, alto + 0.35, z), "LAT2", "Metal", shape="Ball", grupo="Luces")
    if i < 2:
        for j in range(2): part("Torre_Anillo", (0.9, 0.16, 0.9), (x, SUELO + 4 + j*5, z), "LAT", "Metal", grupo="Luces")
        s = 1 if x > 0 else -1
        FOCOS.append(foco("Foco", (x - s*0.9, YT - 1.0, z), (-s*5, EY + 2, -14), "#FFE2BC", 3.2, 60, 34, True))
        FOCOS.append(foco("Foco", (x - s*0.9, YT - 2.6, z + 0.4), (0, AY, AZ), "#FFE6C4", 2.4, 40, 22, False))
BOMBILLAS = []
def guirnalda(a, b, n, comba, conLuz=None):
    a, b = np.array(a, float), np.array(b, float); prev = None
    for i in range(n + 1):
        t = i/n; p = a + (b - a)*t; p[1] -= comba*4*t*(1 - t)
        if prev is not None:
            mid = (p + prev)/2; d = p - prev; L = np.linalg.norm(d)
            yaw = math.degrees(math.atan2(d[0], d[2])); pitch = -math.degrees(math.atan2(d[1], math.hypot(d[0], d[2])))
            part("Cable", (0.07, 0.07, L), mid, "HIERRO", "Metal", rot=euler(Ry(yaw) @ R(pitch, 0, 0)), grupo="Luces")
        if 0 < i < n:
            ex = dict(luz=dict(tipo="PointLight", color="#FFC98A", brillo=0.9, rango=14)) if conLuz and i == conLuz else {}
            part("Bombilla", (0.42, 0.42, 0.42), p - [0, 0.3, 0], "BOMB", "Neon", shape="Ball", grupo="Luces", **ex)
            BOMBILLAS.append((p - [0, 0.3, 0]).tolist())
        prev = p
T0, T1_, T2_, T3_ = [np.array([x, (YT if i < 2 else 9.0) - 0.3, z]) for i, (x, z) in enumerate(TORRES)]
# sin diagonales: cruzaban por delante de Camara_Juego_Movil. Guirnalda trasera (detrás de las cámaras) + dos laterales.
guirnalda(T2_, T3_, 12, 1.4, 6); guirnalda(T0, T2_, 10, 2.2, 5); guirnalda(T1_, T3_, 10, 2.2, 5)
# cerca de granero alrededor de la explanada
for s in (-1, 1):
    for k in range(6):
        z = 8.6 + k*3.2
        part("Cerca_Poste", (0.4, 1.8, 0.4), (s*24.4, SUELO + 0.9, z), "NOG_OSC", grupo="Decorado")
        if k < 5:
            for y in (0.7, 1.4): part("Cerca_Tabla", (0.16, 0.3, 3.2), (s*24.4, SUELO + y, z + 1.6), "BLANCO_G", grupo="Decorado")
for (x, z) in ((-21.5, -24.0), (21.5, -24.5)):
    cil_v("Barril", 1.4, 1.8, (x, SUELO + 0.9, z), "NOG_MED", grupo="Decorado")
    for y in (0.35, 1.45): cil_v("Barril_Aro", 1.48, 0.14, (x, SUELO + y, z), "HIERRO", "Metal", grupo="Decorado")
for (x, z, yaw) in ((21.2, -18.0, 10), (-21.6, -17.4, -12), (22.0, 1.0, 6)):
    caja_m("Bala_Suelta", (2.4, 1.1, 1.3), (x, SUELO + 0.55, z), Ry(yaw + 90), "PAJA2", "Grass", grupo="Decorado")

# ------------------------------------------------------------------ 9. anclas
ancla("PuntoAtril", (0, AY, AZ + 0.4), (0, AY, -12), desc="el director (jugador) en el centro del atril, mirando la concha")
ancla("PuntoAtril_Salida", (0, SUELO, AZ + 6.4), (0, SUELO, 20), desc="pie de la escalerilla del atril (al terminar)")
for sec, g in GRADAS.items():
    c = g["centro"]
    ancla(f"PuntoSeccion_{sec}", (c[0], EY + g["alto"], c[1]), (0, AY, AZ), desc=f"centro de la sección {SEC[sec]['nombre']} (gesto de deslizar hacia aquí)")
    for k, p in enumerate(g["asientos"]):
        ancla(f"PuntoMusico_{sec}_{k+1}", p, (0, p[1], AZ), desc=f"asiento {k+1} de la sección {SEC[sec]['nombre']} (animal músico, mira al atril)")
    f = g["farol"]
    ancla(f"VFX_Seccion_{sec}", (f[0], EY + g["alto"] + 2.4, f[2]), None, desc=f"sobre la sección {SEC[sec]['nombre']} (aviso, entrada, notas musicales)")
for k, p in enumerate(PUBLICO):
    ancla(f"PuntoPublico_{k+1}", p, (p[0]*0.3, p[1], AZ), desc=f"sitio de público {k+1} (bala de paja)")
ancla("PuntoGolem", (GX, SUELO + 0.8, GZ), (0, SUELO + 0.8, -2), desc="Maese Fuelle (golem_fuelle) en su tarimilla, a la derecha del atril")
ancla("PuntoNPC_Acomodador", (TQ[0] + 0.4, SUELO, TQ[1] - 2.4), (0, SUELO, 14), desc="Remigio Pajares en la taquilla (entrada al público)")
ancla("PuntoNPC_Acomodador_Pasillo", (0, SUELO, 19.6), (0, SUELO, 0), desc="Remigio dirige el aplauso desde el pasillo")
ancla("PuntoNPC_Afinadora", (LM[0] + 0.6, SUELO, LM[1] - 1.8), (0, SUELO, -4), desc="Lula Clavijas junto a su banco de afinar (izquierda del atril)")
ancla("PuntoNPC_Afinadora_Tarima", (-4.0, EY, -4.6), (0, EY, -14), desc="Lula afina a la sección entre piezas")
ancla("Camara_Juego", (0, 10.5, 17.0), (0, 4.6, -12), fov=50, desc="detrás del director, por encima del hombro: ve las 4 secciones (escritorio)")
ancla("Camara_Juego_Movil", (0, 11.5, 19.0), (0, 4.4, -12), fov=50, desc="algo más alta y lejana (móvil, pantalla ancha)")
ancla("Camara_Intro_1", (0, 30, 58), (0, 6, -10), fov=48, desc="plano general desde la plaza")
ancla("Camara_Intro_2", (-18, 6, -2), (6, 5, -18), fov=45, desc="travelling por las gradas de la orquesta")
ancla("Camara_Intro_3", (6.5, 7.6, 12.5), (GX, 6.0, GZ), fov=40, desc="Maese Fuelle da la nota (primer plano)")
ancla("Camara_Publico", (-10, 6, -4), (2, 2, 16), fov=55, desc="contraplano: el público aplaudiendo, desde la tarima")
ancla("Camara_Final_1", (0, 7.0, -1.5), (0, AY + 2.3, AZ), fov=45, desc="el director saluda, con el público detrás (desde la orquesta)")
ancla("Camara_Final_2", (0, 24, 26), (0, 6, -10), fov=50, desc="se eleva sobre la explanada y la concha")
ancla("UI_Ancla", (0, OY, OZ + 0.6), None, desc="ovaciómetro del pajar (BillboardGui de público)")
ancla("VFX_Batuta", (0, AY + 2.6, AZ - 0.6), None, desc="punta de la batuta del director (estela del gesto)")
ancla("VFX_Ovacion", (0, OY, OZ + 0.7), None, desc="esfera del ovaciómetro (destello al llenarse)")
ancla("VFX_Escenario", (0, EY + 0.1, -12), None, desc="centro de la tarima (onda de armonía, final de pieza)")
ancla("VFX_Golem", (GX, SUELO + 10.5, GZ), None, desc="sobre Maese Fuelle (resoplido, notas)")
ancla("VFX_Confeti_L", (-PX, SUELO + PH - 0.6, PZ + 1.2), (0, EY, 6), desc="cañón de confeti en el poste izquierdo del portalón")
ancla("VFX_Confeti_R", (PX, SUELO + PH - 0.6, PZ + 1.2), (0, EY, 6), desc="cañón de confeti en el poste derecho del portalón")
ancla("VFX_Publico", (0, SUELO + 4, 16), None, desc="sobre la explanada (manos de aplauso, ovación)")

def guardar():
    os.makedirs(f"{OUT}/roblox", exist_ok=True)
    pts = []
    for p in P:
        s = np.array(p["size"])/2; c = np.array(p["center"]); Rr = R(*p["rot"])
        q = np.array([[a, b, cc] for a in (-1, 1) for b in (-1, 1) for cc in (-1, 1)])*s
        pts += list((Rr @ q.T).T + c)
    pts = np.array(pts); lo, hi = pts.min(0), pts.max(0)
    reales = [p for p in P if not p.get("render_solo")]
    d = dict(nombre="zona_orquesta", nombre_es="Zona · La Orquesta del Granero", partes=len(P), partes_construidas=len(reales), anclas=A, parts=P,
             focos=FOCOS, bombillas=BOMBILLAS, caja=[lo.round(2).tolist(), hi.round(2).tolist()], luces=sum(1 for p in reales if p.get("luz")),
             secciones={k: dict(nombre=v["nombre"], color=v["col"], claro=v["claro"]) for k, v in SEC.items()})
    json.dump(d, open(f"{OUT}/zona_orquesta.json", "w"), indent=1, ensure_ascii=False)
    f = lambda v: "{" + ", ".join(("%g" % x) for x in v) + "}"
    def lv(v):
        if isinstance(v, bool): return "true" if v else "false"
        if isinstance(v, (int, float)): return "%g" % v
        if isinstance(v, str): return '"' + v + '"'
        if isinstance(v, dict): return "{" + ", ".join(f"{k} = {lv(x)}" for k, x in v.items()) + "}"
        if isinstance(v, (list, tuple)): return "{" + ", ".join(lv(x) for x in v) + "}"
        return "nil"
    L = ["--!strict", "-- ZonaOrquestaData (ModuleScript) · Mixing Line · minijuego «La Orquesta del Granero» (sustituye a Lluvia de Notas)",
         "-- Generado por minijuegos-ritmo/4-orquesta/_gen/zona_orquesta.py. No editar a mano.",
         "-- Marco LOCAL en studs: X derecha, Y arriba, +Z hacia la plaza (explanada de público). Suelo Y=0.4, tarima Y=1.6, atril Y=2.0.",
         "-- shape: Block | Cylinder (eje X del Part) | Ball. rot en grados (CFrame.Angles(rx, ry, rz)). luz: SpotLight/PointLight dentro del Part.",
         "local Z = {}", f"Z.PARTES = {len(reales)}",
         "Z.SECCIONES = {" + ", ".join(f'{k} = {{nombre = "{v["nombre"]}", color = "{v["col"]}", claro = "{v["claro"]}"}}' for k, v in SEC.items()) + "}",
         "Z.anclas = {"]
    for a in A:
        ex = "".join(f", {k} = {lv(a[k])}" for k in ("fov",) if a.get(k) is not None)
        L.append(f'\t{{name = "{a["name"]}", pos = {f(a["pos"])}' + (f', mira = {f(a["mira"])}' if a["mira"] else "") + ex + f', desc = "{a["desc"]}"}},')
    L += ["}", "Z.parts = {"]
    for p in reales:
        ex = "".join(f", {k} = {lv(p[k])}" for k in ("transparency", "luz", "rol", "sensor", "superficie", "colision") if k in p)
        L.append(f'\t{{name = "{p["name"]}", shape = "{p["shape"]}", size = {f(p["size"])}, center = {f(p["center"])}, rot = {f(p["rot"])}, '
                 f'color = "{p["color"]}", material = "{p["material"]}", grupo = "{p["grupo"]}"{ex}}},')
    L += ["}", "return Z", ""]
    open(f"{OUT}/roblox/ZonaOrquestaData.lua", "w").write("\n".join(L))
    from collections import Counter
    print(len(P), "partes;", len(reales), "construidas;", d["luces"], "luces;", len(A), "anclas; caja", d["caja"]); print(Counter(p["grupo"] for p in P))

if __name__ == "__main__":
    guardar()
