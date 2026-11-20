# Zona 3D del Tambor del Compás (~48x48 studs). Parts de Roblox (Block/Cylinder/Ball) + anclas (Attachments).
# Ejes Roblox, studs: X derecha, Y arriba. Marco LOCAL de la zona: +Z mira a la plaza (entrada), el golem al fondo (-Z).
# Salida: zona/zona_tambor.json + zona/roblox/ZonaTamborData.lua (datos) — ConstruirZonaTambor.lua construye el Model.
import json, math, os, sys
import numpy as np
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
from comun import R, euler
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor/zona"

C = dict(NOG_OSC="#3A2619", NOG="#4E3424", NOG_MED="#674630", CLARA="#8A6342", T1="#5C3E2A", T2="#523726", T3="#4A3122",
         LAT="#B48F55", LAT2="#CDAE72", CERA="#7E2E25", CERA_OSC="#6E2620", PERG="#E3D3B0", PERG2="#D6C29A", PARCHE="#E0CFAA",
         PARCHE2="#D2BE94", FIEL="#62261F", CUERDA="#B9A27A", HIERRO="#3A3532", BOMB="#FFD49A", PIEDRA="#5E554C", PIEDRA2="#4E463F")
P, A = [], []
_n = {}
def nom(n):
    if n in _n: _n[n] += 1; return f"{n}_{_n[n]}"
    _n[n] = 1; return n
def part(n, size, pos, col, mat="Wood", rot=(0, 0, 0), shape="Block", grupo="Decorado", **ex):
    d = dict(name=nom(n), shape=shape, size=[round(float(v), 3) for v in size], center=[round(float(v), 3) for v in pos],
             rot=[round(float(v), 2) for v in rot], color=C.get(col, col), material=mat, grupo=grupo)
    d.update(ex); P.append(d); return d
def cil_v(n, diam, alto, pos, col, mat="Wood", **ex):
    """cilindro de eje vertical (Roblox: eje X del Part -> rz=90)."""
    return part(n, (alto, diam, diam), pos, col, mat, rot=(0, 0, 90), shape="Cylinder", **ex)
def cil_m(n, diam, largo, pos, Rm, col, mat="Wood", **ex):
    """cilindro con orientación arbitraria: Rm (3x3) lleva el eje X local al eje deseado."""
    return part(n, (largo, diam, diam), pos, col, mat, rot=euler(Rm), shape="Cylinder", **ex)
def caja_m(n, size, pos, Rm, col, mat="Wood", **ex):
    return part(n, size, pos, col, mat, rot=euler(Rm), **ex)
def ancla(n, pos, mira=None, **ex):
    A.append(dict(name=n, pos=[round(float(v), 3) for v in pos], mira=[round(float(v), 3) for v in mira] if mira is not None else None, **ex))
def Ry(a): return R(0, a, 0)

SUELO = 0.4        # cara superior de la tarima general
ESC_C = np.array([0.0, 0.0, -5.0]); ESC_R = 15.0; ESC_Y = 2.0   # escenario redondo Ø30, cara superior y=2

# ------------------------------------------------------------------ 1. tarima general Ø46 (tablones en filas) + zócalo
cil_v("Suelo_Base", 46.6, 0.36, (0, 0.18, 0), "NOG_OSC", grupo="Suelo")
cil_v("Suelo_Filo", 47.2, 0.14, (0, 0.07, 0), "LAT", "Metal", grupo="Suelo")
for i in range(23):
    z = -22 + i*2.0
    cuerda = 2*math.sqrt(max(0, 23.0**2 - z**2)) - 0.6
    if cuerda < 2: continue
    # dos o tres tablones por fila con juntas desplazadas
    cortes = [-cuerda/2, -cuerda/2 + cuerda*(0.38 if i % 2 else 0.6), cuerda/2]
    for j in range(len(cortes) - 1):
        a, b = cortes[j], cortes[j + 1]
        part("Tablon", (b - a - 0.08, 0.08, 1.92), ((a + b)/2, SUELO - 0.04, z), ("T1", "T2", "T3")[(i + j) % 3], grupo="Suelo")

# ------------------------------------------------------------------ 2. escenario redondo Ø30
cx, cz = ESC_C[0], ESC_C[2]
cil_v("Escenario_Cuerpo", 2*ESC_R - 0.4, ESC_Y - SUELO - 0.2, (cx, (ESC_Y + SUELO)/2 - 0.12, cz), "NOG_OSC", grupo="Escenario")
cil_v("Escenario_Piso", 2*ESC_R, 0.2, (cx, ESC_Y - 0.1, cz), "NOG_MED", grupo="Escenario")
cil_v("Escenario_Filo", 2*ESC_R + 0.3, 0.16, (cx, ESC_Y - 0.26, cz), "LAT", "Metal", grupo="Escenario")
cil_v("Escenario_Zocalo", 2*ESC_R + 0.4, 0.3, (cx, SUELO + 0.13, cz), "NOG", grupo="Escenario")
N = 28
for k in range(N):   # faldón de paneles con tachuelas de latón
    a = 2*math.pi*k/N; x, z = cx + (ESC_R - 0.05)*math.sin(a), cz + (ESC_R - 0.05)*math.cos(a)
    yaw = math.degrees(a)
    part("Faldon", (2*ESC_R*math.sin(math.pi/N)*0.86, 1.05, 0.14), (x, 1.12, z), ("FIEL" if k % 2 else "CERA_OSC"), "Fabric", rot=(0, yaw, 0), grupo="Escenario")
    xs, zs = cx + (ESC_R + 0.06)*math.sin(a + math.pi/N), cz + (ESC_R + 0.06)*math.cos(a + math.pi/N)
    part("Tachuela", (0.16, 1.2, 0.14), (xs, 1.12, zs), "LAT", "Metal", rot=(0, yaw + 180/N, 0), grupo="Escenario")
# taracea del piso: anillos y estrella de 8 puntas (rueda del compás)
cil_v("Taracea_Anillo1", 22.0, 0.04, (cx, ESC_Y + 0.0, cz), "CLARA", grupo="Escenario")
cil_v("Taracea_Anillo1_in", 21.2, 0.07, (cx, ESC_Y + 0.0, cz), "NOG_MED", grupo="Escenario")
cil_v("Taracea_Anillo2", 9.0, 0.12, (cx, ESC_Y + 0.0, cz), "LAT", "Metal", grupo="Escenario")
cil_v("Taracea_Centro", 8.2, 0.14, (cx, ESC_Y + 0.0, cz), "T2", grupo="Escenario")
for k in range(16):
    a = 360*k/16; L = 5.0 if k % 2 == 0 else 3.0
    rr = 4.6 + L/2
    x, z = cx + rr*math.sin(math.radians(a)), cz + rr*math.cos(math.radians(a))
    part("Taracea_Rayo", (0.22 if k % 2 == 0 else 0.14, 0.09, L), (x, ESC_Y + 0.0, z), "CLARA" if k % 2 == 0 else "LAT2", "Wood" if k % 2 == 0 else "Metal", rot=(0, a, 0), grupo="Escenario")
# escalones frontales
for s in range(3):
    h = SUELO + (s + 1)*(ESC_Y - SUELO)/3.3
    z = cz + ESC_R + 2.4 - s*0.95
    part("Escalon", (8.4 - s*0.4, h - SUELO, 1.1), (0, (h + SUELO)/2, z), ("NOG", "NOG_MED")[s % 2], grupo="Escenario")
    part("Escalon_Filo", (8.5 - s*0.4, 0.08, 0.14), (0, h + 0.02, z + 0.5), "LAT", "Metal", grupo="Escenario")
for sx in (-1, 1):
    part("Barandal_Poste", (0.35, 2.6, 0.35), (sx*4.6, SUELO + 1.3, cz + ESC_R + 2.6), "NOG_OSC", grupo="Escenario")
    part("Barandal_Pomo", (0.5, 0.5, 0.5), (sx*4.6, SUELO + 2.75, cz + ESC_R + 2.6), "LAT2", "Metal", shape="Ball", grupo="Escenario")

# ------------------------------------------------------------------ 3. tambores (PUM = parche centro, TAC = aro)
def tambor(pref, centro, diam, largo, inclina, mira_z, col_casco, zona_nombre):
    """tambor tipo taiko sobre caballete; el parche mira hacia arriba inclinado 'inclina' grados hacia mira_z (+1/-1)."""
    c = np.array(centro, float)
    Rt = R(inclina*mira_z, 0, 0) @ R(0, 0, 90)     # eje del cilindro: vertical inclinado hacia ±Z
    eje = Rt @ np.array([1.0, 0, 0])
    cil_m(f"{pref}_Casco", diam, largo, c, Rt, col_casco, "Wood", grupo=zona_nombre)
    for k, f in enumerate((-0.32, 0.0, 0.32)):
        cil_m(f"{pref}_Aro", diam + 0.12, 0.18, c + eje*largo*f, Rt, "LAT" if k != 1 else "NOG_OSC", "Metal" if k != 1 else "Wood", grupo=zona_nombre)
    top = c + eje*(largo/2)
    cil_m(f"{pref}_Parche", diam - 0.05, 0.12, top + eje*0.02, Rt, "PARCHE", "Fabric", grupo=zona_nombre)
    cil_m(f"Zona_PUM_{pref}", diam*0.5, 0.05, top + eje*0.09, Rt, "PARCHE2", "Fabric", grupo=zona_nombre, rol="pum")
    cil_m(f"Zona_PUM_{pref}_Sello", diam*0.16, 0.04, top + eje*0.12, Rt, "CERA", "SmoothPlastic", grupo=zona_nombre)
    cil_m(f"Zona_TAC_{pref}", diam + 0.22, 0.2, top - eje*0.02, Rt, "LAT2", "Metal", grupo=zona_nombre, rol="tac")
    # tachuelas del parche y cuerdas
    for k in range(16):
        a = 2*math.pi*k/16
        v = Rt @ np.array([0.0, math.cos(a), math.sin(a)])
        part(f"{pref}_Clavo", (0.16, 0.16, 0.16), top + v*(diam/2 + 0.02) - eje*0.18, "LAT2", "Metal", shape="Ball", grupo=zona_nombre)
        if k % 2 == 0:
            cil_m(f"{pref}_Cuerda", 0.09, largo*0.62, c + v*(diam/2 + 0.07), Rt, "CUERDA", "Fabric", grupo=zona_nombre)
    # caballete en X
    yb = c[1] - largo/2*abs(eje[1]) - diam/2*0.3
    for sx in (-1, 1):
        for sz in (-1, 1):
            Rl = R(sz*16, 0, sx*-18)
            part(f"{pref}_Pata", (0.32, c[1] + 0.2 - SUELO_LOCAL[pref], 0.32), (c[0] + sx*diam*0.36, (c[1] + SUELO_LOCAL[pref])/2 - 0.2, c[2] + sz*diam*0.2), "NOG_OSC", rot=euler(Rl), grupo=zona_nombre)
    part(f"{pref}_Travesano", (diam*0.9, 0.26, 0.26), (c[0], SUELO_LOCAL[pref] + 0.6, c[2]), "NOG", grupo=zona_nombre)
    part(f"{pref}_Cuna", (diam*0.85, 0.3, diam*0.55), (c[0], c[1] - largo*0.42, c[2]), "NOG_OSC", grupo=zona_nombre)
    return top, eje
SUELO_LOCAL = {"Maestro": ESC_Y, "Jugador": ESC_Y}
GOLEM = np.array([0, ESC_Y, -12.0])
top_m, eje_m = tambor("Maestro", (0, ESC_Y + 2.05, -9.5), 4.6, 2.4, 22, -1, "FIEL", "TamborMaestro")
top_j, eje_j = tambor("Jugador", (0, ESC_Y + 1.75, -3.6), 3.8, 2.0, 24, +1, "CERA_OSC", "TamborJugador")
# alfombra del jugador
part("Alfombra", (6.2, 0.18, 4.6), (0, ESC_Y + 0.0, -0.4), "FIEL", "Fabric", grupo="Escenario")
part("Alfombra_Borde", (6.5, 0.16, 4.9), (0, ESC_Y + 0.0, -0.4), "LAT", "Fabric", grupo="Escenario")
for k in range(9):
    for sz in (-1, 1):
        part("Alfombra_Fleco", (0.12, 0.1, 0.4), (-2.8 + k*0.7, ESC_Y + 0.0, -0.4 + sz*2.62), "PERG2", "Fabric", grupo="Escenario")
cil_v("PuntoJugador_Marca", 2.4, 0.22, (0, ESC_Y + 0.0, -0.6), "LAT", "Metal", grupo="Escenario")
cil_v("PuntoJugador_Marca_in", 2.0, 0.25, (0, ESC_Y + 0.0, -0.6), "CERA_OSC", "Fabric", grupo="Escenario")

# ------------------------------------------------------------------ 4. telón de fondo: muro de madera, arco escalonado, medallón-parche y pancarta
ZF = -21.0
part("Fondo_Muro", (26, 11.5, 1.0), (0, SUELO + 5.75, ZF), "NOG", grupo="Fondo")
for k in range(13):   # tablas verticales
    part("Fondo_Tabla", (1.86, 11.3, 0.1), (-12 + k*2, SUELO + 5.75, ZF + 0.55), ("T1", "T2", "T3")[k % 3], grupo="Fondo")
for sx in (-1, 1):
    part("Fondo_Poste", (1.6, 15.0, 1.6), (sx*13.2, SUELO + 7.5, ZF), "NOG_OSC", grupo="Fondo")
    part("Fondo_Poste_Base", (2.0, 1.0, 2.0), (sx*13.2, SUELO + 0.5, ZF), "PIEDRA2", "Slate", grupo="Fondo")
    part("Fondo_Poste_Capitel", (2.0, 0.5, 2.0), (sx*13.2, SUELO + 15.2, ZF), "LAT", "Metal", grupo="Fondo")
    part("Fondo_Poste_Remate", (1.0, 1.0, 1.0), (sx*13.2, SUELO + 16.0, ZF), "LAT2", "Metal", shape="Ball", grupo="Fondo")
    for j in range(3): part("Fondo_Poste_Anillo", (1.7, 0.2, 1.7), (sx*13.2, SUELO + 3 + j*4, ZF), "LAT", "Metal", grupo="Fondo")
for j, (w, y) in enumerate(((26.4, 11.9), (22, 12.7), (16, 13.4), (9, 14.0))):
    part("Fondo_Arco", (w, 0.8, 1.3), (0, SUELO + y, ZF), ("NOG_OSC", "NOG")[j % 2], grupo="Fondo")
    part("Fondo_Arco_Filo", (w + 0.1, 0.1, 1.35), (0, SUELO + y - 0.4, ZF), "LAT", "Metal", grupo="Fondo")
# medallón-parche (halo del golem) con rayos de latón
MED = np.array([0, SUELO + 7.6, ZF + 0.75])
Rm = R(0, 90, 0)    # eje X -> Z (mira al público)
cil_m("Medallon_Aro", 8.6, 0.3, MED, Rm, "LAT", "Metal", grupo="Fondo")
cil_m("Medallon_Parche", 7.9, 0.4, MED + [0, 0, 0.05], Rm, "PARCHE", "Fabric", grupo="Fondo")
cil_m("Medallon_Centro", 2.6, 0.46, MED + [0, 0, 0.08], Rm, "CERA", "SmoothPlastic", grupo="Fondo")
cil_m("Medallon_Centro_in", 1.6, 0.5, MED + [0, 0, 0.1], Rm, "CERA_OSC", "SmoothPlastic", grupo="Fondo")
for k in range(12):
    a = 360*k/12; L = 2.2 if k % 3 == 0 else 1.4
    r = 1.6 + L/2
    x, y = MED[0] + r*math.sin(math.radians(a)), MED[1] + r*math.cos(math.radians(a))
    part("Medallon_Rayo", (0.24, L, 0.1), (x, y, MED[2] + 0.28), "LAT2" if k % 3 == 0 else "CLARA", "Metal", rot=(0, 0, -a), grupo="Fondo")
for k in range(24):
    a = 2*math.pi*k/24
    part("Medallon_Clavo", (0.22, 0.22, 0.22), (MED[0] + 4.2*math.sin(a), MED[1] + 4.2*math.cos(a), MED[2] + 0.18), "LAT2", "Metal", shape="Ball", grupo="Fondo")
# pancartas laterales de pergamino (en blanco: el texto va en SurfaceGui si se quiere)
for sx in (-1, 1):
    x = sx*8.6
    part("Pancarta_Barra", (4.6, 0.25, 0.25), (x, SUELO + 10.4, ZF + 0.8), "LAT", "Metal", grupo="Fondo")
    part("Pancarta", (4.0, 6.0, 0.08), (x, SUELO + 7.3, ZF + 0.8), "PERG", "Fabric", grupo="Fondo")
    part("Pancarta_Franja", (4.02, 0.5, 0.1), (x, SUELO + 9.6, ZF + 0.8), "CERA", "Fabric", grupo="Fondo")
    part("Pancarta_Franja2", (4.02, 0.2, 0.1), (x, SUELO + 9.15, ZF + 0.8), "LAT", "Fabric", grupo="Fondo")
    part("Pancarta_Punta", (2.85, 2.85, 0.06), (x, SUELO + 4.3, ZF + 0.8), "PERG", "Fabric", rot=(0, 0, 45), grupo="Fondo")
    part("Pancarta_Sello", (1.1, 1.1, 0.16), (x, SUELO + 3.6, ZF + 0.86), "CERA", "SmoothPlastic", shape="Block", rot=(0, 0, 45), grupo="Fondo")
    part("Pancarta_Sello_in", (0.6, 0.6, 0.2), (x, SUELO + 3.6, ZF + 0.9), "CERA_OSC", "SmoothPlastic", rot=(0, 0, 45), grupo="Fondo")
    # silueta de tambor y baquetas pintadas en la pancarta (grafismo, sin texto)
    part("Pancarta_Tambor", (1.6, 1.1, 0.1), (x, SUELO + 6.9, ZF + 0.86), "CERA_OSC", "Fabric", grupo="Fondo")
    part("Pancarta_Tambor_Parche", (1.7, 0.22, 0.12), (x, SUELO + 7.5, ZF + 0.86), "PARCHE2", "Fabric", grupo="Fondo")
    for s2 in (-1, 1):
        part("Pancarta_Baqueta", (0.12, 2.2, 0.12), (x, SUELO + 6.3, ZF + 0.9), "NOG", rot=(0, 0, s2*38), grupo="Fondo")
        part("Pancarta_Baqueta_Punta", (0.26, 0.26, 0.2), (x + s2*0.68, SUELO + 5.43, ZF + 0.9), "PARCHE", "Fabric", shape="Ball", grupo="Fondo")

# ------------------------------------------------------------------ 5. pórtico de luces (dos torres + viga) con focos
ZP = 5.0
for sx in (-1, 1):
    x = sx*14.2
    part("Torre", (1.0, 15.5, 1.0), (x, SUELO + 7.75, ZP), "NOG_OSC", grupo="Luces")
    part("Torre_Base", (1.8, 0.8, 1.8), (x, SUELO + 0.4, ZP), "PIEDRA2", "Slate", grupo="Luces")
    for j in range(6): part("Torre_Riostra", (1.1, 0.14, 1.1), (x, SUELO + 2 + j*2.4, ZP), "LAT", "Metal", grupo="Luces")
part("Viga", (29.6, 0.9, 0.9), (0, SUELO + 15.2, ZP), "NOG_OSC", grupo="Luces")
part("Viga_Filo", (29.8, 0.12, 1.0), (0, SUELO + 14.72, ZP), "LAT", "Metal", grupo="Luces")
def foco(n, x, objetivo, color, brillo, rango, angulo):
    pos = np.array([x, SUELO + 14.1, ZP])
    d = np.array(objetivo, float) - pos; d /= np.linalg.norm(d)
    yaw = math.degrees(math.atan2(-d[0], -d[2])); pitch = math.degrees(math.asin(d[1]))
    Rf = R(0, yaw, 0) @ R(pitch, 0, 0)          # -Z local del foco apunta al objetivo
    caja_m(f"{n}_Carcasa", (1.0, 1.0, 1.6), pos, Rf, "HIERRO", "Metal", grupo="Luces")
    caja_m(f"{n}_Visera", (1.25, 1.25, 0.2), pos + Rf @ np.array([0, 0, -0.85]), Rf, "LAT", "Metal", grupo="Luces")
    caja_m(f"{n}_Lente", (0.8, 0.8, 0.06), pos + Rf @ np.array([0, 0, -0.97]), Rf, "BOMB", "Neon", grupo="Luces",
           luz=dict(tipo="SpotLight", cara="Front", color=color, brillo=brillo, rango=rango, angulo=angulo, sombras=True))
    part(f"{n}_Brida", (0.2, 0.7, 0.2), pos + [0, 0.6, 0], "HIERRO", "Metal", grupo="Luces")
    return dict(pos=pos.tolist(), obj=list(objetivo), color=color, angulo=angulo)
FOCOS = [foco("Foco_Golem", -4.5, (0, ESC_Y + 5, -12), "#FFD8A8", 6, 40, 34),
         foco("Foco_Jugador", 4.5, (0, ESC_Y + 2.5, -0.8), "#FFE6C4", 5, 36, 30),
         foco("Foco_Ambar", -11, (-6, ESC_Y, -4), "#FFB070", 2.5, 34, 50),
         foco("Foco_Ambar", 11, (6, ESC_Y, -4), "#FFB070", 2.5, 34, 50)]

# ------------------------------------------------------------------ 6. guirnaldas de bombillas (catenarias)
BOMBILLAS = []
def guirnalda(a, b, n, comba, conLuz=2):
    a, b = np.array(a, float), np.array(b, float)
    prev = None
    for i in range(n + 1):
        t = i/n; p = a + (b - a)*t; p[1] -= comba*4*t*(1 - t)
        if prev is not None:
            mid = (p + prev)/2; d = p - prev; L = np.linalg.norm(d)
            yaw = math.degrees(math.atan2(d[0], d[2])); pitch = -math.degrees(math.atan2(d[1], math.hypot(d[0], d[2])))
            part("Cable", (0.06, 0.06, L), mid, "HIERRO", "Metal", rot=euler(R(0, yaw, 0) @ R(pitch, 0, 0)), grupo="Luces")
        if 0 < i < n:
            ex = dict(luz=dict(tipo="PointLight", color="#FFC98A", brillo=0.8, rango=10)) if i % conLuz == 0 else {}
            part("Bombilla", (0.34, 0.34, 0.34), p - [0, 0.25, 0], "BOMB", "Neon", shape="Ball", grupo="Luces", **ex)
            BOMBILLAS.append((p - [0, 0.25, 0]).tolist())
        prev = p
guirnalda((-13.2, SUELO + 15.6, ZF + 0.9), (0, SUELO + 14.6, ZF + 0.9), 9, 1.4, 3)
guirnalda((0, SUELO + 14.6, ZF + 0.9), (13.2, SUELO + 15.6, ZF + 0.9), 9, 1.4, 3)
guirnalda((-14.2, SUELO + 15.6, ZP), (-13.2, SUELO + 15.6, ZF), 9, 2.4, 4)
guirnalda((14.2, SUELO + 15.6, ZP), (13.2, SUELO + 15.6, ZF), 9, 2.4, 4)
guirnalda((-14.2, SUELO + 13.2, ZP), (-4.5, SUELO + 9.5, 13.5), 6, 1.2, 9)
guirnalda((14.2, SUELO + 13.2, ZP), (4.5, SUELO + 9.5, 13.5), 6, 1.2, 9)

# ------------------------------------------------------------------ 7. bancos de espectadores (8, mirando al escenario)
for th in (40, 68, 98, 126):
    for s in (-1, 1):
        a = math.radians(th*s); rr = 19.6
        x, z = cx + rr*math.sin(a), cz + rr*math.cos(a)
        yaw = math.degrees(a) + 180       # -Z local del banco mira al centro
        Rb = Ry(yaw)
        f = lambda l: np.array([x, 0, z]) + Rb @ np.array(l, float)
        caja_m("Banco_Asiento", (5.0, 0.3, 1.4), f((0, SUELO + 1.45, 0)), Rb, "NOG_MED", grupo="Bancos")
        caja_m("Banco_Asiento_Filo", (5.1, 0.1, 0.12), f((0, SUELO + 1.5, -0.72)), Rb, "LAT", "Metal", grupo="Bancos")
        caja_m("Banco_Respaldo", (5.0, 1.1, 0.22), f((0, SUELO + 2.6, 0.62)), Rb @ R(-10, 0, 0), "NOG", grupo="Bancos")
        caja_m("Banco_Respaldo_Cojin", (4.2, 0.6, 0.12), f((0, SUELO + 2.62, 0.48)), Rb @ R(-10, 0, 0), "FIEL", "Fabric", grupo="Bancos")
        for sx in (-1, 1):
            caja_m("Banco_Pata", (0.3, 1.3, 1.2), f((sx*2.1, SUELO + 0.65, 0)), Rb, "NOG_OSC", grupo="Bancos")
            caja_m("Banco_Poste", (0.24, 1.6, 0.24), f((sx*2.3, SUELO + 2.3, 0.6)), Rb @ R(-10, 0, 0), "NOG_OSC", grupo="Bancos")

# ------------------------------------------------------------------ 8. entrada: arco-cartel, pad de cola y cordones
ZE = 13.6
for sx in (-1, 1):
    part("Cartel_Poste", (0.8, 9.6, 0.8), (sx*4.6, SUELO + 4.8, ZE), "NOG_OSC", grupo="Entrada")
    part("Cartel_Poste_Base", (1.3, 0.7, 1.3), (sx*4.6, SUELO + 0.35, ZE), "PIEDRA2", "Slate", grupo="Entrada")
    part("Cartel_Poste_Remate", (0.7, 0.7, 0.7), (sx*4.6, SUELO + 9.9, ZE), "LAT2", "Metal", shape="Ball", grupo="Entrada")
    part("Cartel_Cadena", (0.08, 0.9, 0.08), (sx*3.0, SUELO + 8.55, ZE), "LAT", "Metal", grupo="Entrada")
part("Cartel_Viga", (10.2, 0.6, 0.7), (0, SUELO + 9.3, ZE), "NOG", grupo="Entrada")
part("Cartel_Tabla", (7.6, 2.6, 0.4), (0, SUELO + 6.9, ZE), "NOG", grupo="Entrada")
part("Cartel_Marco", (7.9, 2.9, 0.3), (0, SUELO + 6.9, ZE + 0.06), "LAT", "Metal", grupo="Entrada")
part("Cartel_Superficie", (6.9, 1.9, 0.08), (0, SUELO + 6.9, ZE + 0.25), "PERG", "Fabric", grupo="Entrada", superficie=True)
part("Cartel_Superficie_Atras", (6.9, 1.9, 0.08), (0, SUELO + 6.9, ZE - 0.25), "PERG", "Fabric", grupo="Entrada", superficie=True)
for sx in (-1, 1):   # tamborcitos de adorno sobre la viga
    cil_v("Cartel_Tamborcito", 1.3, 1.0, (sx*3.6, SUELO + 10.1, ZE), "CERA", "Wood", grupo="Entrada")
    cil_v("Cartel_Tamborcito_Parche", 1.36, 0.12, (sx*3.6, SUELO + 10.62, ZE), "PARCHE", "Fabric", grupo="Entrada")
    cil_v("Cartel_Tamborcito_Aro", 1.4, 0.12, (sx*3.6, SUELO + 9.65, ZE), "LAT", "Metal", grupo="Entrada")
part("Cartel_Pendulo_Base", (1.2, 0.5, 0.6), (0, SUELO + 9.85, ZE), "NOG_OSC", grupo="Entrada")
part("Cartel_Pendulo", (0.14, 2.2, 0.14), (0, SUELO + 11.0, ZE), "LAT2", "Metal", rot=(0, 0, 14), grupo="Entrada", gira=dict(eje="Z", amp=14, bpm=100))
part("Cartel_Pendulo_Pesa", (0.5, 0.4, 0.3), (-0.42, SUELO + 11.6, ZE), "LAT", "Metal", rot=(0, 0, 14), grupo="Entrada")
ZPAD = 17.6
cil_v("PadEntrada_Aro", 7.4, 0.14, (0, SUELO + 0.07, ZPAD), "LAT", "Metal", grupo="Entrada")
cil_v("PadEntrada", 6.8, 0.18, (0, SUELO + 0.09, ZPAD), "CERA_OSC", "Fabric", grupo="Entrada", sensor=True)
cil_v("PadEntrada_Centro", 3.2, 0.22, (0, SUELO + 0.11, ZPAD), "PERG2", "Fabric", grupo="Entrada")
cil_v("PadEntrada_Sello", 1.4, 0.26, (0, SUELO + 0.13, ZPAD), "CERA", "SmoothPlastic", grupo="Entrada")
for k in range(8):
    a = 360*k/8
    part("PadEntrada_Marca", (0.25, 0.24, 1.0), (2.55*math.sin(math.radians(a)), SUELO + 0.12, ZPAD + 2.55*math.cos(math.radians(a))), "LAT2", "Metal", rot=(0, a, 0), grupo="Entrada")
for i, z in enumerate((21.6, 23.2)):
    cil_v("Cola_Marca", 1.5, 0.1, (0, SUELO + 0.05, z), "LAT", "Metal", grupo="Entrada")
    cil_v("Cola_Marca_in", 1.1, 0.12, (0, SUELO + 0.06, z), "NOG_OSC", "Fabric", grupo="Entrada")
for sx in (-1, 1):   # cordones con postes de latón
    zs = (15.2, 19.4, 22.6)
    for z in zs:
        cil_v("Cordon_Poste", 0.3, 2.4, (sx*3.0, SUELO + 1.2, z), "LAT", "Metal", grupo="Entrada")
        cil_v("Cordon_Base", 0.9, 0.18, (sx*3.0, SUELO + 0.09, z), "LAT", "Metal", grupo="Entrada")
        part("Cordon_Pomo", (0.42, 0.42, 0.42), (sx*3.0, SUELO + 2.5, z), "LAT2", "Metal", shape="Ball", grupo="Entrada")
    for z0, z1 in zip(zs[:-1], zs[1:]):
        for t in (0.25, 0.5, 0.75):
            part("Cordon", (0.18, 0.18, (z1 - z0)/3 + 0.05), (sx*3.0, SUELO + 2.2 - 0.5*4*t*(1 - t), z0 + (z1 - z0)*t), "FIEL", "Fabric", grupo="Entrada")

# ------------------------------------------------------------------ 9. farolas (4) en las esquinas
for x, z in ((-17.5, 14.5), (17.5, 14.5), (-17.8, -15.8), (17.8, -15.8)):
    part("Farola_Base", (1.2, 0.8, 1.2), (x, SUELO + 0.4, z), "PIEDRA2", "Slate", grupo="Luces")
    part("Farola_Poste", (0.4, 7.6, 0.4), (x, SUELO + 4.6, z), "HIERRO", "Metal", grupo="Luces")
    part("Farola_Anillo", (0.6, 0.2, 0.6), (x, SUELO + 2.4, z), "LAT", "Metal", grupo="Luces")
    part("Farola_Techo", (1.3, 0.3, 1.3), (x, SUELO + 9.3, z), "HIERRO", "Metal", grupo="Luces")
    part("Farola_Pico", (0.5, 0.5, 0.5), (x, SUELO + 9.7, z), "LAT", "Metal", shape="Ball", grupo="Luces")
    part("Farola_Farol", (0.9, 1.0, 0.9), (x, SUELO + 8.65, z), "BOMB", "Neon", grupo="Luces", transparency=0.15,
         luz=dict(tipo="PointLight", color="#FFC07A", brillo=1.6, rango=18))
    for sx, sz in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        part("Farola_Montante", (0.1, 1.05, 0.1), (x + sx*0.47, SUELO + 8.65, z + sz*0.47), "HIERRO", "Metal", grupo="Luces")
    part("Farola_Base_Farol", (1.1, 0.2, 1.1), (x, SUELO + 8.1, z), "HIERRO", "Metal", grupo="Luces")

# ------------------------------------------------------------------ 10. decorado: tambores apilados, platillo, cajas, atril, metrónomo
def tamborcito(x, y, z, d, h, col):
    cil_v("Deco_Tambor", d, h, (x, y + h/2, z), col, "Wood", grupo="Decorado")
    cil_v("Deco_Tambor_Parche", d + 0.06, 0.1, (x, y + h + 0.03, z), "PARCHE", "Fabric", grupo="Decorado")
    cil_v("Deco_Tambor_Aro", d + 0.1, 0.14, (x, y + 0.07, z), "LAT", "Metal", grupo="Decorado")
    cil_v("Deco_Tambor_Aro", d + 0.1, 0.14, (x, y + h - 0.05, z), "LAT", "Metal", grupo="Decorado")
# izquierda del fondo: pila de tambores sobre el escenario
tamborcito(-10.5, ESC_Y, -15.0, 2.6, 2.2, "FIEL")
tamborcito(-8.2, ESC_Y, -16.4, 1.9, 1.6, "NOG_MED")
tamborcito(-10.2, ESC_Y + 2.3, -15.2, 1.6, 1.3, "CERA_OSC")
tamborcito(-12.4, ESC_Y, -12.6, 1.5, 2.6, "NOG")
# derecha del fondo: soporte de platillo y cajas
part("Platillo_Pie", (0.16, 4.2, 0.16), (10.0, ESC_Y + 2.1, -14.6), "HIERRO", "Metal", grupo="Decorado")
for k in range(3):
    a = math.radians(120*k)
    part("Platillo_Pata", (0.12, 1.4, 0.12), (10.0 + 0.5*math.sin(a), ESC_Y + 0.55, -14.6 + 0.5*math.cos(a)), "HIERRO", "Metal",
         rot=euler(Ry(math.degrees(a)) @ R(-30, 0, 0)), grupo="Decorado")
cil_m("Platillo", 3.0, 0.08, (10.0, ESC_Y + 4.25, -14.6), R(0, 0, 90) @ R(0, 0, 0) @ R(12, 0, 0) if False else R(-12, 0, 0) @ R(0, 0, 90), "LAT2", "Metal", grupo="Decorado")
cil_v("Platillo_Copa", 0.7, 0.2, (10.0, ESC_Y + 4.38, -14.6), "LAT", "Metal", grupo="Decorado")
for (x, y, z, s, yaw) in ((12.0, ESC_Y, -11.6, 2.0, 12), (12.3, ESC_Y + 2.0, -11.5, 1.5, -8), (8.4, ESC_Y, -17.0, 1.8, 30)):
    caja_m("Caja", (s, s, s), (x, y + s/2, z), Ry(yaw), "CLARA", grupo="Decorado")
    caja_m("Caja_Fleje", (s + 0.04, 0.16, s + 0.04), (x, y + s*0.75, z), Ry(yaw), "HIERRO", "Metal", grupo="Decorado")
    caja_m("Caja_Fleje", (s + 0.04, 0.16, s + 0.04), (x, y + s*0.25, z), Ry(yaw), "HIERRO", "Metal", grupo="Decorado")
# metrónomo de adorno sobre la caja alta
mx, my, mz = 12.3, ESC_Y + 3.5, -11.5
part("Deco_Metronomo", (0.9, 1.3, 0.7), (mx, my + 0.65, mz), "NOG", rot=(0, -20, 0), grupo="Decorado")
part("Deco_Metronomo_Punta", (0.5, 0.4, 0.45), (mx, my + 1.45, mz), "NOG_OSC", rot=(0, -20, 0), grupo="Decorado")
part("Deco_Metronomo_Varilla", (0.06, 1.1, 0.06), (mx + 0.08, my + 1.0, mz + 0.38), "LAT2", "Metal", rot=(0, -20, -12), grupo="Decorado", gira=dict(eje="Z", amp=14, bpm=100))
# atril con partitura (en blanco)
ax, az = -12.8, -6.2      # a la izquierda de la Maestra, fuera de la línea Camara_Juego -> Maestra
part("Atril_Pie", (0.12, 3.2, 0.12), (ax, ESC_Y + 1.6, az), "HIERRO", "Metal", grupo="Decorado")
part("Atril_Base", (1.2, 0.1, 1.2), (ax, ESC_Y + 0.05, az), "HIERRO", "Metal", grupo="Decorado")
part("Atril_Bandeja", (2.0, 1.4, 0.08), (ax, ESC_Y + 3.6, az), "HIERRO", "Metal", rot=(-24, 70, 0), grupo="Decorado")
part("Atril_Partitura", (1.7, 1.15, 0.03), (ax + 0.06, ESC_Y + 3.66, az + 0.02), "PERG", "Fabric", rot=(-24, 70, 0), grupo="Decorado")
# pila de partituras y baúl en la entrada lateral
part("Baul", (3.0, 1.6, 1.8), (-17.2, SUELO + 0.8, 4.4), "FIEL", "Leather", rot=(0, 70, 0), grupo="Decorado")
part("Baul_Tapa", (3.1, 0.4, 1.9), (-17.2, SUELO + 1.8, 4.4), "NOG_OSC", "Wood", rot=(0, 70, 0), grupo="Decorado")
part("Baul_Cierre", (0.4, 0.5, 0.1), (-16.36, SUELO + 1.5, 4.1), "LAT", "Metal", rot=(0, 70, 0), grupo="Decorado")
tamborcito(17.0, SUELO, 4.6, 1.7, 2.6, "CERA_OSC")
tamborcito(18.4, SUELO, 6.4, 1.3, 2.0, "NOG_MED")

# ------------------------------------------------------------------ 11. anclas (Attachments con orientación lookAt)
EY = ESC_Y
ancla("PuntoJugador", (0, EY, -0.6), (0, EY, -12), desc="pie del jugador (solo); mira al golem")
ancla("PuntoJugador2", (0, EY, -12.0), (0, EY, -0.6), desc="segundo jugador (dúo): ocupa el sitio del golem")
ancla("PuntoNPC_Golem", tuple(GOLEM), (0, EY, -0.6), desc="Golem Metrónomo detrás de su tambor")
ancla("PuntoNPC_Golem_Lado", (-7.5, EY, -11.0), (0, EY, -5), desc="golem como árbitro en el modo dúo")
ancla("PuntoNPC_Maestra", (-11.0, EY, -7.0), (0, EY, -4.0), desc="Maestra Celestina junto al atril (visible desde Camara_Juego, sin tapar los botones)")
ancla("PuntoNPC_Presentador", (6.8, SUELO, 16.6), (0, SUELO, 22), desc="Don Garzón recibe en la entrada")
ancla("PuntoNPC_Presentador_Escenario", (8.8, EY, -3.6), (0, EY, -5), desc="Don Garzón anuncia desde el escenario")
ancla("Camara_Intro_1", (0, 22, 40), (0, 5, -8), fov=50, desc="plano general alto desde la plaza")
ancla("Camara_Intro_2", (24, 10, 6), (0, 5, -10), fov=45, desc="travelling lateral")
ancla("Camara_Intro_3", (3.2, 8.4, -4.2), (0, 7.6, -12), fov=40, desc="primer plano del golem")
ancla("Camara_Juego", (0, 9.2, 8.6), (0, 4.4, -8.5), fov=55, desc="detrás del jugador (escritorio)")
ancla("Camara_Juego_Movil", (0, 10.4, 11.0), (0, 4.6, -8.0), fov=62, desc="detrás del jugador (móvil, más abierta)")
ancla("Camara_Duo", (17, 9, -6), (0, 4, -6), fov=50, desc="lateral para el dúo")
ancla("Camara_Outro_1", (-5.0, 4.2, -1.5), (0, 6.5, -12), fov=45, desc="contrapicado del golem (resultado)")
ancla("Camara_Outro_2", (0, 26, 34), (0, 3, -6), fov=50, desc="se aleja hasta el plano general")
ancla("UI_Ancla", (0, 12.5, -6), None, desc="BillboardGui de espectadores (cuentas de frase, nombre)")
ancla("VFX_PUM_Jugador", top_j + eje_j*0.15, top_j + eje_j*2, desc="centro del parche del jugador")
ancla("VFX_TAC_Jugador", top_j + eje_j*0.15 + np.array([1.85, 0, 0]), None, desc="aro del tambor del jugador")
ancla("VFX_PUM_Maestro", top_m + eje_m*0.15, top_m + eje_m*2, desc="centro del parche del golem")
ancla("VFX_TAC_Maestro", top_m + eje_m*0.15 + np.array([2.2, 0, 0]), None, desc="aro del tambor del golem")
ancla("VFX_Escenario", (0, EY + 0.2, -5), None, desc="centro del escenario (ondas de frase completa)")
ancla("VFX_Fiebre", tuple(MED + [0, 0, 0.6]), tuple(MED + [0, 0, 5]), desc="medallón tras el golem (halo de fiebre)")
ancla("VFX_Confeti_L", (-13.0, SUELO + 14.2, ZP), (0, 2, -3), desc="cañón de confeti izquierdo")
ancla("VFX_Confeti_R", (13.0, SUELO + 14.2, ZP), (0, 2, -3), desc="cañón de confeti derecho")
ancla("VFX_Entrada", (0, SUELO + 0.3, ZPAD), None, desc="pad de entrada (brillo de 'pulsa para jugar')")

def guardar():
    os.makedirs(f"{OUT}/roblox", exist_ok=True)
    pts = []
    for p in P:
        s = np.array(p["size"])/2; c = np.array(p["center"]); Rr = R(*p["rot"])
        q = np.array([[a, b, cc] for a in (-1, 1) for b in (-1, 1) for cc in (-1, 1)])*s
        pts += list((Rr @ q.T).T + c)
    pts = np.array(pts); lo, hi = pts.min(0), pts.max(0)
    d = dict(nombre="zona_tambor", nombre_es="Zona · El Tambor del Compás", partes=len(P), anclas=A, parts=P, focos=FOCOS,
             bombillas=BOMBILLAS, caja=[lo.round(2).tolist(), hi.round(2).tolist()],
             luces=sum(1 for p in P if p.get("luz")), escenario=dict(centro=ESC_C.tolist(), radio=ESC_R, alto=ESC_Y))
    json.dump(d, open(f"{OUT}/zona_tambor.json", "w"), indent=1, ensure_ascii=False)
    f = lambda v: "{" + ", ".join(("%g" % x) for x in v) + "}"
    def lv(v):
        if isinstance(v, bool): return "true" if v else "false"
        if isinstance(v, (int, float)): return "%g" % v
        if isinstance(v, str): return '"' + v + '"'
        if isinstance(v, dict): return "{" + ", ".join(f"{k} = {lv(x)}" for k, x in v.items()) + "}"
        if isinstance(v, (list, tuple)): return "{" + ", ".join(lv(x) for x in v) + "}"
        return "nil"
    L = ["--!strict", "-- ZonaTamborData (ModuleScript) · Mixing Line · minijuego 1 «El Tambor del Compás»",
         "-- Generado por minijuegos-ritmo/1-tambor/_gen/zona.py. No editar a mano.",
         "-- Marco LOCAL de la zona en studs: X derecha, Y arriba, +Z hacia la plaza (entrada). Suelo de la tarima en Y=0.4, escenario en Y=2.",
         "-- shape: Block | Cylinder (eje X del Part, como en Roblox) | Ball. rot en grados (CFrame.Angles(rx, ry, rz)).",
         "-- anclas: Attachments con CFrame.lookAt(pos, mira) dentro de la Part invisible 'Anclas'.",
         "local Z = {}", f"Z.PARTES = {len(P)}", f"Z.ESCENARIO = {{centro = {f(ESC_C)}, radio = {ESC_R:g}, alto = {ESC_Y:g}}}", "Z.anclas = {"]
    for a in A:
        L.append(f'\t{{name = "{a["name"]}", pos = {f(a["pos"])}' + (f', mira = {f(a["mira"])}' if a["mira"] else "")
                 + (f', fov = {a["fov"]}' if a.get("fov") else "") + f', desc = "{a["desc"]}"}},')
    L += ["}", "Z.parts = {"]
    for p in P:
        ex = ""
        for k in ("transparency", "luz", "rol", "sensor", "superficie", "gira"):
            if k in p: ex += f", {k} = {lv(p[k])}"
        L.append(f'\t{{name = "{p["name"]}", shape = "{p["shape"]}", size = {f(p["size"])}, center = {f(p["center"])}, rot = {f(p["rot"])}, '
                 f'color = "{p["color"]}", material = "{p["material"]}", grupo = "{p["grupo"]}"{ex}}},')
    L += ["}", "return Z", ""]
    open(f"{OUT}/roblox/ZonaTamborData.lua", "w").write("\n".join(L))
    from collections import Counter
    print(len(P), "partes;", d["luces"], "luces;", "caja", d["caja"]); print(Counter(p["grupo"] for p in P))

if __name__ == "__main__":
    guardar()
