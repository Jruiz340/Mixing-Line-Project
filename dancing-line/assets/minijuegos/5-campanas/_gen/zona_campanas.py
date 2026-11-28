# Zona 3D de «La Campanería» (~36x34 studs, claro nuevo junto al lago). Parts de Roblox + anclas (Attachments).
# Marco LOCAL: X derecha, Y arriba, +Z hacia la plaza. Pabellón de nogal y latón (30x22) con un campanario de piedra al fondo
# (campana mayor + nido de cigüeña), 6 campanas en arco sobre pedestales con su círculo de 4 studs y su raíl de luz, horno de
# fundir del golem a la derecha y buzón de partituras a la izquierda. Salida: zona/zona_campanas.json + zona/roblox/ZonaCampanasData.lua.
import json, math, os, sys
import numpy as np
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
from comun import R, euler
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/5-campanas/zona"
C = dict(NOG_OSC="#3A2619", NOG="#4E3424", NOG_MED="#674630", CLARA="#8A6342", T1="#5C3E2A", T2="#523726", T3="#4A3122",
         LAT="#B48F55", LAT2="#CDAE72", BRONCE="#A8743A", BRONCE2="#C08A48", BRONCE_OSC="#7A5228", CERA="#7E2E25", PERG="#E3D3B0",
         PERG2="#D6C29A", HIERRO="#3A3532", BOMB="#FFD49A", PIEDRA="#8C8172", PIEDRA2="#766B5E", PIEDRA3="#A39684", PIZARRA="#4A4E57",
         PIZARRA2="#3C4048", LADR="#9A4B34", LADR2="#83402C", BRASA="#FF8A3A", PAJA="#C9A24E", PALO="#6E5236", CUERDA="#C8AE7E")
# 6 campanas: nota (Do Re Mi Sol La Do'), color + forma (nunca sólo color)
CAMP = [dict(nota="Do", col="#B5533F", forma="circulo", diam=2.4), dict(nota="Re", col="#D9893A", forma="triangulo", diam=2.2),
        dict(nota="Mi", col="#D8B040", forma="cuadrado", diam=2.0), dict(nota="Sol", col="#7FA06A", forma="rombo", diam=1.85),
        dict(nota="La", col="#5F8FB0", forma="hexagono", diam=1.7), dict(nota="Do'", col="#8C6BA8", forma="estrella", diam=1.55)]
P, A = [], []
_n = {}
def nom(n):
    if n in _n: _n[n] += 1; return f"{n}_{_n[n]}"
    _n[n] = 1; return n
def part(n, size, pos, col, mat="Wood", rot=(0, 0, 0), shape="Block", grupo="Decorado", unico=False, **ex):
    d = dict(name=n if unico else nom(n), shape=shape, size=[round(float(v), 3) for v in size], center=[round(float(v), 3) for v in pos],
             rot=[round(float(v), 2) for v in rot], color=C.get(col, col), material=mat, grupo=grupo)
    d.update(ex); P.append(d); return d
def cil_v(n, diam, alto, pos, col, mat="Wood", **ex): return part(n, (alto, diam, diam), pos, col, mat, rot=(0, 0, 90), shape="Cylinder", **ex)
def cil_m(n, diam, largo, pos, Rm, col, mat="Wood", **ex): return part(n, (largo, diam, diam), pos, col, mat, rot=euler(Rm), shape="Cylinder", **ex)
def caja_m(n, size, pos, Rm, col, mat="Wood", **ex): return part(n, size, pos, col, mat, rot=euler(Rm), **ex)
def ancla(n, pos, mira=None, **ex):
    A.append(dict(name=n, pos=[round(float(v), 3) for v in pos], mira=[round(float(v), 3) for v in mira] if mira is not None else None, **ex))
def Ry(a): return R(0, a, 0)

SUELO = 0.4; PY = 1.2                                    # suelo y cara superior del pabellón
TZ = -11.5                                               # campanario (centro z)
AC = np.array([0.0, -6.0]); AR = 11.0                     # arco de campanas: centro (x,z) y radio de los círculos de jugador
ANG = [-70 + 28*k for k in range(6)]                   # campana 1 (Do, la grande) a la izquierda

def campana(n, cx, cy_lab, cz, diam, col, grupo, Rm=np.eye(3), extra=None):
    """Campana de cilindros apilados (labio abajo en cy_lab). Devuelve la altura de la corona."""
    h = diam*0.95; capas = [(1.00, 0.12), (0.92, 0.14), (0.78, 0.18), (0.70, 0.22), (0.66, 0.2), (0.62, 0.14)]
    y = cy_lab
    for i, (k, f) in enumerate(capas):
        a = h*f; cil_v(n + ("_Labio" if i == 0 else "_Cuerpo"), diam*k, a, (cx, y + a/2, cz), col, "Metal", grupo=grupo, **(extra or {}))
        y += a
    cil_v(n + "_Hombro", diam*0.5, h*0.06, (cx, y + h*0.03, cz), col, "Metal", grupo=grupo); y += h*0.06
    part(n + "_Asa", (diam*0.12, h*0.16, diam*0.34), (cx, y + h*0.08, cz), "BRONCE_OSC", "Metal", grupo=grupo); y += h*0.16
    part(n + "_Badajo", (diam*0.22,)*3, (cx, cy_lab + h*0.06, cz), "HIERRO", "Metal", shape="Ball", grupo=grupo)
    cil_v(n + "_Faja", diam*0.81, h*0.04, (cx, cy_lab + h*0.3, cz), "LAT2", "Metal", grupo=grupo)
    return y

# ------------------------------------------------------------------ 1. suelo general 36x34 (losas de piedra clara) + filo de latón
part("Suelo_Base", (36, 0.36, 34), (0, 0.18, 0), "PIEDRA2", "Slate", grupo="Suelo")
part("Suelo_Filo", (36.6, 0.14, 34.6), (0, 0.07, 0), "LAT", "Metal", grupo="Suelo")
for i in range(8):
    for j in range(9):
        x = -16 + j*4 + (2 if i % 2 else 0)
        if abs(x) > 16.5: continue
        part("Losa", (3.9, 0.06, 4.15), (x, SUELO - 0.03, -15 + i*4.25 + 2), ("PIEDRA", "PIEDRA3", "PIEDRA2")[(i + j) % 3], "Slate", grupo="Suelo")

# ------------------------------------------------------------------ 2. pabellón de nogal (30x22) con filo de latón y escalinata
part("Pabellon_Tarima", (30, PY - SUELO, 22), (0, (PY + SUELO)/2, -4), "NOG", grupo="Pabellon")
for i in range(11):
    part("Pabellon_Tabla", (29.8, 0.04, 1.96), (0, PY + 0.02, -14.9 + i*2 + 1), ("T1", "T2", "T3")[i % 3], grupo="Pabellon")
part("Pabellon_Filo", (30.3, 0.14, 0.3), (0, PY - 0.03, 7.05), "LAT", "Metal", grupo="Pabellon")
for s in (-1, 1): part("Pabellon_Filo_Lado", (0.3, 0.14, 22.3), (s*15.05, PY - 0.03, -4), "LAT", "Metal", grupo="Pabellon")
part("Pabellon_Zocalo", (30.2, PY - SUELO - 0.12, 0.12), (0, (PY + SUELO)/2 - 0.04, 7.1), "CERA", grupo="Pabellon")
for j in range(2):
    part("Escalon", (8, (PY - SUELO)*(j + 1)/2 + 0.02, 0.9), (0, SUELO + (PY - SUELO)*(j + 1)/4, 7.0 + 0.45 + (1 - j)*0.9), "NOG_MED", grupo="Pabellon")

# ------------------------------------------------------------------ 3. campanario de piedra (6x6) con campana mayor, tejado de pizarra y nido
TB = 6.0; TH = 11.0
part("Torre_Zocalo", (TB + 0.6, 0.6, TB + 0.6), (0, PY + 0.3, TZ), "PIEDRA2", "Slate", grupo="Torre")
part("Torre_Cuerpo", (TB, TH, TB), (0, PY + TH/2, TZ), "PIEDRA", "Slate", grupo="Torre")
for i in range(6):                                       # hiladas de piedra (relieve) en la cara delantera
    part("Torre_Hilada", (TB + 0.06, 0.12, TB + 0.06), (0, PY + 1.6 + i*1.6, TZ), "PIEDRA3", "Slate", grupo="Torre")
for s in (-1, 1):
    for k in range(5):                                   # sillares de esquina
        part("Torre_Sillar", (0.7, 0.9, 0.7), (s*(TB/2 - 0.3), PY + 1.0 + k*2.1, TZ + TB/2 - 0.3), "PIEDRA3", "Slate", grupo="Torre")
part("Torre_Puerta", (2.0, 3.0, 0.2), (0, PY + 1.5, TZ + TB/2 + 0.02), "NOG_OSC", grupo="Torre")
part("Torre_Puerta_Arco", (2.4, 0.4, 0.26), (0, PY + 3.1, TZ + TB/2 + 0.03), "PIEDRA3", "Slate", grupo="Torre")
cil_m("Torre_Roseton", 1.6, 0.2, (0, PY + 7.4, TZ + TB/2 + 0.04), Ry(90), "LAT", "Metal", grupo="Torre")
cil_m("Torre_Roseton_Vidrio", 1.2, 0.22, (0, PY + 7.4, TZ + TB/2 + 0.05), Ry(90), "BOMB", "Neon", grupo="Torre", transparency=0.15)
BY = PY + TH                                             # suelo del cuerpo de campanas
part("Torre_Cornisa", (TB + 0.8, 0.4, TB + 0.8), (0, BY + 0.2, TZ), "PIEDRA3", "Slate", grupo="Torre")
for sx in (-1, 1):
    for sz in (-1, 1):
        part("Torre_Pilar", (1.1, 4.4, 1.1), (sx*(TB/2 - 0.55), BY + 0.4 + 2.2, TZ + sz*(TB/2 - 0.55)), "PIEDRA", "Slate", grupo="Torre")
for sz in (-1, 1):
    part("Torre_Dintel", (TB, 0.7, 1.1), (0, BY + 4.8 + 0.35, TZ + sz*(TB/2 - 0.55)), "PIEDRA3", "Slate", grupo="Torre")
for sx in (-1, 1):
    part("Torre_Dintel_Lado", (1.1, 0.7, TB), (sx*(TB/2 - 0.55), BY + 4.8 + 0.35, TZ), "PIEDRA3", "Slate", grupo="Torre")
part("Torre_Yugo", (TB - 1.4, 0.6, 0.7), (0, BY + 4.5, TZ), "NOG_OSC", grupo="Torre")
MAYOR_LAB = BY + 1.2
top = campana("CampanaMayor", 0, MAYOR_LAB, TZ, 3.4, "BRONCE", "Torre", extra=dict(rol="campana_mayor"))
part("CampanaMayor_Colgante", (0.3, BY + 4.2 - top, 0.3), (0, (BY + 4.2 + top)/2, TZ), "HIERRO", "Metal", grupo="Torre")
RY0 = BY + 5.5                                           # tejado a cuatro aguas: losas de pizarra escalonadas
for i in range(7):
    w = TB + 1.2 - i*1.0
    part("Tejado", (w, 0.75, w), (0, RY0 + i*0.72, TZ), ("PIZARRA", "PIZARRA2")[i % 2], "Slate", grupo="Torre")
NY = RY0 + 7*0.72                                        # nido de cigüeña en la punta
for k in range(10):
    a = k*36
    caja_m("Nido_Palo", (1.9, 0.3, 0.32), (math.sin(math.radians(a))*1.15, NY + 0.25 + (k % 2)*0.12, TZ + math.cos(math.radians(a))*1.15),
           Ry(a + 90) @ R(0, 0, (k % 3 - 1)*8), "PALO", grupo="Torre")
cil_v("Nido_Fondo", 2.2, 0.3, (0, NY + 0.15, TZ), "PAJA", "Grass", grupo="Torre")
part("Veleta_Mastil", (0.14, 2.6, 0.14), (1.6, NY + 1.2, TZ - 1.2), "HIERRO", "Metal", grupo="Torre")
part("Veleta_Flecha", (1.6, 0.12, 0.08), (1.6, NY + 2.3, TZ - 1.2), "LAT", "Metal", grupo="Torre")
part("Veleta_Campanita", (0.5, 0.5, 0.5), (1.6, NY + 2.7, TZ - 1.2), "LAT2", "Metal", shape="Ball", grupo="Torre")
CUERDA_X = 1.2                                            # cuerda de la campana mayor (la tañe Adelina)
part("CampanaMayor_Cuerda", (0.18, BY + 1.0 - PY - 1.2, 0.18), (CUERDA_X, (BY + 1.0 + PY + 1.2)/2, TZ + TB/2 + 0.35), "CUERDA", "Fabric", grupo="Torre")
part("CampanaMayor_Cuerda_Borla", (0.5, 0.7, 0.5), (CUERDA_X, PY + 1.25, TZ + TB/2 + 0.35), "CERA", "Fabric", grupo="Torre")
part("CampanaMayor_Polea", (0.5, 0.5, 0.5), (CUERDA_X, BY + 1.1, TZ + TB/2 + 0.35), "LAT", "Metal", shape="Ball", grupo="Torre")

# ------------------------------------------------------------------ 4. las 6 campanas en arco: pedestal + pórtico + campana + raíl de luz + círculo
CAMPANAS = []
for k, (a, c) in enumerate(zip(ANG, CAMP)):
    i = k + 1; ar = math.radians(a)
    rad = np.array([math.sin(ar), math.cos(ar)])            # hacia fuera (hacia la plaza)
    tan = np.array([math.cos(ar), -math.sin(ar)])
    pj = AC + rad*AR                                         # círculo del jugador
    pb = AC + rad*(AR - 3.0)                                 # campana detrás del jugador
    yaw = a
    part(f"Circulo_{i}", (0.06, 4.0, 4.0), (pj[0], PY + 0.04, pj[1]), c["col"], "SmoothPlastic", rot=(0, 0, 90), shape="Cylinder", grupo="Campanas",
         unico=True, rol=f"circulo_{i}")
    part(f"Circulo_Aro_{i}", (0.05, 4.3, 4.3), (pj[0], PY + 0.025, pj[1]), "LAT", "Metal", rot=(0, 0, 90), shape="Cylinder", grupo="Campanas", unico=True)
    part(f"Circulo_Sensor_{i}", (4.0, 6, 4.0), (pj[0], PY + 3, pj[1]), "#FFFFFF", "SmoothPlastic", shape="Cylinder", rot=(0, 0, 90),
         grupo="Campanas", unico=True, transparency=1, sensor=True, colision=False, rol=f"sensor_{i}")
    caja_m(f"Pedestal_{i}", (c["diam"] + 2.2, 0.7, 1.8), (pb[0], PY + 0.35, pb[1]), Ry(yaw), "PIEDRA3", "Slate", grupo="Campanas")
    caja_m(f"Pedestal_Filo_{i}", (c["diam"] + 2.3, 0.12, 1.9), (pb[0], PY + 0.72, pb[1]), Ry(yaw), "LAT", "Metal", grupo="Campanas")
    HP = 5.0; ancho = c["diam"]/2 + 0.4
    for s in (-1, 1):
        q = pb + tan*s*ancho
        caja_m(f"Portico_Poste_{i}", (0.42, HP, 0.42), (q[0], PY + 0.7 + HP/2, q[1]), Ry(yaw), "NOG_MED", grupo="Campanas")
        caja_m(f"Portico_Pomo_{i}", (0.55, 0.55, 0.55), (q[0], PY + 0.7 + HP + 0.25, q[1]), Ry(yaw), "LAT2", "Metal", shape="Ball", grupo="Campanas")
    caja_m(f"Portico_Travesano_{i}", (2*ancho + 0.6, 0.45, 0.5), (pb[0], PY + 0.7 + HP - 0.1, pb[1]), Ry(yaw), "NOG", grupo="Campanas")
    caja_m(f"Portico_Cepo_{i}", (c["diam"]*0.6, 0.45, 0.6), (pb[0], PY + 0.7 + HP - 0.55, pb[1]), Ry(yaw), "NOG_OSC", grupo="Campanas")
    lab = PY + 0.7 + HP - 0.8 - c["diam"]*1.12
    campana(f"Campana_{i}", pb[0], lab, pb[1], c["diam"], "BRONCE2" if i % 2 else "BRONCE", "Campanas", extra=dict(rol=f"campana_{i}"))
    caja_m(f"Placa_{i}", (1.0, 1.0, 0.1), (pb[0] + rad[0]*0.95, PY + 0.4, pb[1] + rad[1]*0.95), Ry(yaw), c["col"], "SmoothPlastic", grupo="Campanas",
           rol=f"placa_{i}")
    # raíl de luz: listón de latón vertical sobre el pórtico, con 7 lámparas (las luces bajan hacia la campana)
    RY_ = PY + 0.7 + HP + 0.5; RL = 4.6
    caja_m(f"Riel_{i}", (0.5, RL, 0.22), (pb[0], RY_ + RL/2, pb[1]), Ry(yaw), "LAT", "Metal", grupo="Rieles")
    caja_m(f"Riel_Fondo_{i}", (0.34, RL - 0.2, 0.24), (pb[0] + rad[0]*0.01, RY_ + RL/2, pb[1] + rad[1]*0.01), Ry(yaw), "NOG_OSC", grupo="Rieles")
    for j in range(7):
        y = RY_ + 0.45 + j*(RL - 0.9)/6
        lit = j in (1, 4)
        part(f"Riel_Luz_{i}_{j + 1}", (0.36, 0.36, 0.36), (pb[0] + rad[0]*0.14, y, pb[1] + rad[1]*0.14), c["col"] if lit else "#5A4A3A",
             "Neon" if lit else "Glass", shape="Ball", grupo="Rieles", unico=True, rol=f"riel_{i}_{j + 1}")
    caja_m(f"Riel_Remate_{i}", (0.8, 0.3, 0.4), (pb[0], RY_ + RL + 0.15, pb[1]), Ry(yaw), c["col"], "SmoothPlastic", grupo="Rieles")
    CAMPANAS.append(dict(i=i, pj=pj, pb=pb, rad=rad, lab=lab, diam=c["diam"], riel=(RY_, RL)))

# uniones entre pedestales: tambor de piedra en cada junta (tapa las cuñas oscuras entre bloques girados)
for k in range(5):
    am = math.radians(ANG[k] + 14); q = AC + np.array([math.sin(am), math.cos(am)])*(AR - 3.0)
    cil_v(f"Pedestal_Union_{k+1}", 2.1, 0.7, (q[0], PY + 0.35, q[1]), "PIEDRA3", "Slate", grupo="Campanas")
    cil_v(f"Pedestal_Union_Filo_{k+1}", 2.2, 0.12, (q[0], PY + 0.735, q[1]), "LAT", "SmoothPlastic", grupo="Campanas")

# ------------------------------------------------------------------ 5. banderines de pergamino (de la torre a los mástiles delanteros)
MX = 14.2; MZ = 5.8; MH = 9.5
for s in (-1, 1):
    part("Mastil", (0.45, MH, 0.45), (s*MX, PY + MH/2, MZ), "NOG_OSC", grupo="Banderines")
    part("Mastil_Pomo", (0.7, 0.7, 0.7), (s*MX, PY + MH + 0.3, MZ), "LAT2", "Metal", shape="Ball", grupo="Banderines")
    part("Farol", (0.9, 1.1, 0.9), (s*MX, PY + MH - 1.2, MZ + 0.55), "BOMB", "Neon", grupo="Banderines",
         luz=dict(tipo="PointLight", color="#FFC98A", brillo=1.2, rango=18))
    part("Farol_Tapa", (1.1, 0.25, 1.1), (s*MX, PY + MH - 0.55, MZ + 0.55), "LAT", "Metal", grupo="Banderines")
def guirnalda(a, b, n, comba):
    a, b = np.array(a, float), np.array(b, float); prev = None
    for i in range(n + 1):
        t = i/n; p = a + (b - a)*t; p[1] -= comba*4*t*(1 - t)
        if prev is not None:
            mid = (p + prev)/2; d = p - prev; L = np.linalg.norm(d)
            yaw = math.degrees(math.atan2(d[0], d[2])); pitch = -math.degrees(math.atan2(d[1], math.hypot(d[0], d[2])))
            part("Cuerda_Banderin", (0.06, 0.06, L), mid, "CUERDA", "Fabric", rot=euler(Ry(yaw) @ R(pitch, 0, 0)), grupo="Banderines")
            yaw2 = math.degrees(math.atan2(d[2], -d[0]))
            caja_m("Banderin", (0.9, 1.0, 0.05), (mid[0], mid[1] - 0.55, mid[2]), Ry(yaw2 + 90) @ R(0, 0, 0), ("PERG", "PERG2", "CERA")[i % 3],
                   "Fabric", grupo="Banderines")
        prev = p
for s in (-1, 1):
    guirnalda((s*(TB/2 + 0.3), BY + 0.3, TZ + TB/2), (s*MX, PY + MH - 0.2, MZ), 9, 1.6)

# ------------------------------------------------------------------ 6. horno de fundir del golem (derecha) y buzón de partituras (izquierda)
HX, HZ = 12.8, -10.0
part("Horno_Base", (4.2, 3.2, 3.6), (HX, PY + 1.6, HZ), "LADR", "Brick", grupo="Horno")
part("Horno_Boveda", (3.6, 1.2, 3.0), (HX, PY + 3.8, HZ), "LADR2", "Brick", grupo="Horno")
part("Horno_Boca", (1.6, 1.2, 0.1), (HX - 0.2, PY + 1.6, HZ + 1.82), "BRASA", "Neon", grupo="Horno", rol="horno_boca",
     luz=dict(tipo="PointLight", color="#FF9A4A", brillo=1.6, rango=14))
part("Horno_Boca_Marco", (2.0, 0.25, 0.2), (HX - 0.2, PY + 2.35, HZ + 1.84), "HIERRO", "Metal", grupo="Horno")
cil_v("Horno_Chimenea", 1.2, 4.2, (HX + 1.0, PY + 6.3, HZ - 0.6), "LADR2", "Brick", grupo="Horno")
cil_v("Horno_Chimenea_Aro", 1.4, 0.3, (HX + 1.0, PY + 8.3, HZ - 0.6), "HIERRO", "Metal", grupo="Horno")
for k, (dx, dz, d) in enumerate(((-1.2, 3.2, 1.0), (0.2, 3.5, 0.8), (1.4, 3.1, 1.2))):   # campanas recién fundidas (pruebas)
    campana("Prueba", HX + dx, PY, HZ + dz, d, ("BRONCE", "BRONCE2", "BRONCE_OSC")[k], "Horno")
part("Molde_Arena", (1.6, 0.6, 1.6), (HX + 2.4, PY + 0.3, HZ + 1.0), "PAJA", "Sand", grupo="Horno")
part("Yunque", (1.2, 0.8, 0.6), (HX - 2.6, PY + 0.4, HZ + 2.6), "HIERRO", "Metal", grupo="Horno")
GX, GZ = 12.4, 4.2                                      # Tío Crisol, delante del horno
cil_v("Golem_Tarimilla", 4.6, 0.3, (GX, PY + 0.15, GZ), "LADR2", "Brick", grupo="Golem")
cil_v("Golem_Tarimilla_Filo", 4.75, 0.1, (GX, PY + 0.32, GZ), "LAT", "Metal", grupo="Golem")
BX_, BZ_ = -12.2, 4.8                                   # buzón y pupitre de Gaspar
part("Buzon_Pie", (0.4, 2.6, 0.4), (BX_ - 1.4, PY + 1.3, BZ_ - 1.2), "HIERRO", "Metal", grupo="Buzon")
part("Buzon", (1.2, 1.4, 1.0), (BX_ - 1.4, PY + 3.1, BZ_ - 1.2), "CERA", "Metal", grupo="Buzon")
part("Buzon_Tapa", (1.3, 0.3, 1.1), (BX_ - 1.4, PY + 3.9, BZ_ - 1.2), "LAT", "Metal", grupo="Buzon")
part("Pupitre", (2.4, 0.2, 1.4), (BX_ + 0.6, PY + 2.2, BZ_ - 1.5), "NOG_MED", grupo="Buzon")
part("Pupitre_Pie", (2.2, 2.1, 1.2), (BX_ + 0.6, PY + 1.05, BZ_ - 1.5), "NOG", grupo="Buzon")
for k in range(3):
    part("Partitura", (0.7, 0.04, 0.9), (BX_ + 0.1 + k*0.5, PY + 2.33 + k*0.03, BZ_ - 1.5 + (k - 1)*0.12), "PERG", "SmoothPlastic", rot=(0, (k - 1)*12, 0), grupo="Buzon")
part("Saca_Cartas", (1.2, 1.2, 0.9), (BX_ + 2.3, PY + 0.6, BZ_ - 1.0), "PALO", "Fabric", grupo="Buzon")

# ------------------------------------------------------------------ 7. entrada desde la plaza: arco de nogal con campanita y bancos
for s in (-1, 1):
    part("Arco_Poste", (0.7, 6.4, 0.7), (s*4.4, SUELO + 3.2, 14.2), "NOG_OSC", grupo="Entrada")
    part("Arco_Farolillo", (0.6, 0.8, 0.6), (s*4.4, SUELO + 5.0, 14.65), "BOMB", "Neon", grupo="Entrada")
part("Arco_Cartel", (9.6, 1.4, 0.4), (0, SUELO + 6.6, 14.2), "NOG", grupo="Entrada", rol="rotulo")
part("Arco_Cartel_Filo", (9.8, 0.14, 0.46), (0, SUELO + 7.35, 14.2), "LAT", "Metal", grupo="Entrada")
part("Arco_Campanita_Yugo", (1.2, 0.2, 0.3), (0, SUELO + 7.6, 14.2), "NOG_OSC", grupo="Entrada")
campana("Arco_Campanita", 0, SUELO + 6.0 + 1.4, 14.2 + 0.0, 0.7, "LAT2", "Entrada")
for s in (-1, 1):
    for k in range(2):
        z = 10.2 + k*2.6; x = s*10.5
        part("Banco", (5.0, 0.3, 1.2), (x, SUELO + 1.0, z), "NOG_MED", grupo="Entrada")
        for t in (-1, 1): part("Banco_Pata", (0.3, 0.9, 1.0), (x + t*2.1, SUELO + 0.45, z), "NOG", grupo="Entrada")
for (x, z) in ((-16.2, 15.6), (16.2, 15.6), (-16.2, -15.6), (16.2, -15.6)):
    cil_v("Mojon", 0.9, 1.2, (x, SUELO + 0.6, z), "PIEDRA3", "Slate", grupo="Decorado")
for (x, z) in ((-15.8, -14.0), (15.6, -13.6)):
    cil_v("Barril", 1.3, 1.7, (x, SUELO + 0.85, z), "NOG_MED", grupo="Decorado")

FOCOS = [dict(pos=[-9, 22, 18], obj=[0, 6, -6], color="#FFE2BC", angulo=40), dict(pos=[9, 22, 18], obj=[0, 6, -6], color="#FFE2BC", angulo=40),
         dict(pos=[0, 26, 4], obj=[0, BY + 2, TZ], color="#FFE6C4", angulo=20)]
BOMBILLAS = []

# ------------------------------------------------------------------ 8. anclas
for c in CAMPANAS:
    i = c["i"]; pj = c["pj"]; pb = c["pb"]; rad = c["rad"]
    ancla(f"PuntoCampana_{i}", (pj[0], PY, pj[1]), (pj[0] + rad[0]*10, PY, pj[1] + rad[1]*10), desc=f"círculo de la campana {i} ({CAMP[i-1]['nota']}): el jugador (o el autómata) mira a la plaza")
    ancla(f"VFX_Campana_{i}", (pb[0], c["lab"] + c["diam"]*0.5, pb[1]), None, desc=f"centro de la campana {i} (destello al tañer, ondas de sonido)")
    ry, rl = c["riel"]
    ancla(f"VFX_Riel_{i}_Arriba", (pb[0] + rad[0]*0.2, ry + rl - 0.3, pb[1] + rad[1]*0.2), None, desc=f"arriba del raíl de luz {i} (nacen las luces)")
    ancla(f"VFX_Riel_{i}_Abajo", (pb[0] + rad[0]*0.2, ry + 0.3, pb[1] + rad[1]*0.2), None, desc=f"abajo del raíl de luz {i} (la luz llega = tañer)")
ancla("PuntoGolem", (GX, PY + 0.3, GZ), (0, PY, 4), desc="Tío Crisol (golem_fundidor) en su tarimilla de ladrillo, delante del horno")
ancla("PuntoNPC_Campanera", (CUERDA_X + 0.9, PY, TZ + TB/2 + 1.1), (0, PY, 8), desc="Adelina Repiques junto a la cuerda de la campana mayor")
ancla("PuntoNPC_Campanera_Banco", (-10.5, SUELO + 1.15, 10.2), (0, SUELO, 4), desc="Adelina mira desde el banco entre canciones")
ancla("PuntoNPC_Cartero", (BX_ + 0.6, PY, BZ_ + 0.2), (0, PY, 6), desc="Gaspar Cigüeño en su pupitre de partituras, junto al buzón")
ancla("PuntoNPC_Cartero_Nido", (0, NY + 0.3, TZ), (0, NY, 10), desc="Gaspar en el nido de la torre (intro y final)")
ancla("Camara_Juego", (0, 16.0, 22.0), (0, 4.6, -5.0), fov=50, desc="de frente y en alto: ve las 6 campanas, sus raíles y la torre (escritorio)")
ancla("Camara_Juego_Movil", (0, 16.5, 23.5), (0, 4.4, -5.0), fov=48, desc="algo más lejos (móvil, pantalla ancha)")
ancla("Camara_Intro_1", (26, 22, 40), (0, 6, -6), fov=46, desc="plano general desde la plaza")
ancla("Camara_Intro_2", (-6, 14, 2), (0, NY, TZ), fov=42, desc="sube por el campanario hasta el nido (Gaspar)")
ancla("Camara_Intro_3", (6.5, 6.5, 9.5), (GX, 5.5, GZ), fov=40, desc="Tío Crisol golpea la campana de prueba (primer plano)")
ancla("Camara_Final_1", (0, 9.0, 13.5), (0, 3.2, -1.0), fov=50, desc="los campaneros saludan delante de sus campanas")
ancla("Camara_Final_2", (0, 20, 30), (0, BY + 2, TZ), fov=46, desc="se eleva hacia la campana mayor")
ancla("UI_Ancla", (0, BY + 6.2, TZ + TB/2 + 0.2), None, desc="sobre el campanario (BillboardGui: canción y armonía del grupo)")
ancla("VFX_CampanaMayor", (0, MAYOR_LAB + 1.6, TZ), None, desc="campana mayor (destello de frase armónica)")
ancla("VFX_Golem", (GX, PY + 9.0, GZ), None, desc="sobre Tío Crisol (chispas, vapor)")
ancla("VFX_Horno", (HX - 0.2, PY + 1.8, HZ + 2.2), None, desc="boca del horno (chispas al acabar)")
ancla("VFX_Confeti_L", (-MX, PY + MH, MZ), (0, PY, 4), desc="cañón de confeti en el mástil izquierdo")
ancla("VFX_Confeti_R", (MX, PY + MH, MZ), (0, PY, 4), desc="cañón de confeti en el mástil derecho")
ancla("VFX_Centro", (AC[0], PY + 0.1, AC[1] + 2), None, desc="centro del arco de campanas (onda de armonía)")
ancla("PuntoEntrada", (0, SUELO, 12.0), (0, SUELO, 0), desc="pie de la escalinata (al acabar, los jugadores salen aquí)")

def guardar():
    os.makedirs(f"{OUT}/roblox", exist_ok=True)
    pts = []
    for p in P:
        s = np.array(p["size"])/2; c = np.array(p["center"]); Rr = R(*p["rot"])
        q = np.array([[a, b, cc] for a in (-1, 1) for b in (-1, 1) for cc in (-1, 1)])*s
        pts += list((Rr @ q.T).T + c)
    pts = np.array(pts); lo, hi = pts.min(0), pts.max(0)
    reales = [p for p in P if not p.get("render_solo")]
    d = dict(nombre="zona_campanas", nombre_es="Zona · La Campanería", partes=len(P), partes_construidas=len(reales), anclas=A, parts=P,
             focos=FOCOS, bombillas=BOMBILLAS, caja=[lo.round(2).tolist(), hi.round(2).tolist()], luces=sum(1 for p in reales if p.get("luz")),
             campanas=[dict(i=k + 1, nota=c["nota"], color=c["col"], forma=c["forma"]) for k, c in enumerate(CAMP)])
    json.dump(d, open(f"{OUT}/zona_campanas.json", "w"), indent=1, ensure_ascii=False)
    f = lambda v: "{" + ", ".join(("%g" % x) for x in v) + "}"
    def lv(v):
        if isinstance(v, bool): return "true" if v else "false"
        if isinstance(v, (int, float)): return "%g" % v
        if isinstance(v, str): return '"' + v + '"'
        if isinstance(v, dict): return "{" + ", ".join(f"{k} = {lv(x)}" for k, x in v.items()) + "}"
        if isinstance(v, (list, tuple)): return "{" + ", ".join(lv(x) for x in v) + "}"
        return "nil"
    L = ["--!strict", "-- ZonaCampanasData (ModuleScript) · Mixing Line · minijuego «La Campanería» (claro nuevo junto al lago)",
         "-- Generado por minijuegos-ritmo/5-campanas/_gen/zona_campanas.py. No editar a mano.",
         "-- Marco LOCAL en studs: X derecha, Y arriba, +Z hacia la plaza. Suelo Y=0.4, pabellón Y=1.2.",
         "-- shape: Block | Cylinder (eje X del Part) | Ball. rot en grados (CFrame.Angles(rx, ry, rz)). luz: PointLight dentro del Part.",
         "local Z = {}", f"Z.PARTES = {len(reales)}",
         "Z.CAMPANAS = {" + ", ".join(f'{{nota = "{c["nota"]}", color = "{c["col"]}", forma = "{c["forma"]}"}}' for c in CAMP) + "}",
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
    open(f"{OUT}/roblox/ZonaCampanasData.lua", "w").write("\n".join(L))
    from collections import Counter
    print(len(P), "partes;", len(reales), "construidas;", d["luces"], "luces;", len(A), "anclas; caja", d["caja"]); print(Counter(p["grupo"] for p in P))

if __name__ == "__main__":
    guardar()
