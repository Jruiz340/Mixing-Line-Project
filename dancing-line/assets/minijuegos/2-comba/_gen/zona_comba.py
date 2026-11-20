# Zona 3D de «La Comba de los Golems» (~44x44 studs, sustituye a Baldosas Locas). Parts de Roblox + anclas (Attachments).
# Ejes Roblox, studs: X derecha, Y arriba. Marco LOCAL: +Z mira a la plaza (entrada). Los dos golems giran la cuerda desde los
# pedestales de los lados (±X); los saltadores (1–12) en dos filas en el centro; marcador de supervivientes al fondo (-Z).
# Salida: zona/zona_comba.json + zona/roblox/ZonaCombaData.lua — ConstruirZonaComba.lua construye el Model.
import json, math, os, sys
import numpy as np
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
from comun import R, euler
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/zona"

C = dict(NOG_OSC="#3A2619", NOG="#4E3424", NOG_MED="#674630", CLARA="#8A6342", T1="#5C3E2A", T2="#523726", T3="#4A3122",
         LAT="#B48F55", LAT2="#CDAE72", CERA="#7E2E25", CERA_OSC="#6E2620", PERG="#E3D3B0", PERG2="#D6C29A", TIZA="#E8E2D4",
         FIEL="#62261F", CUERDA="#B9A27A", CUERDA2="#9C8560", HIERRO="#3A3532", BOMB="#FFD49A", PIEDRA="#5E554C", PIEDRA2="#4E463F",
         PINTA="#C9B48A", PINTA_R="#8E3329")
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
    return part(n, (alto, diam, diam), pos, col, mat, rot=(0, 0, 90), shape="Cylinder", **ex)
def cil_m(n, diam, largo, pos, Rm, col, mat="Wood", **ex):
    return part(n, (largo, diam, diam), pos, col, mat, rot=euler(Rm), shape="Cylinder", **ex)
def caja_m(n, size, pos, Rm, col, mat="Wood", **ex):
    return part(n, size, pos, col, mat, rot=euler(Rm), **ex)
def ancla(n, pos, mira=None, **ex):
    A.append(dict(name=n, pos=[round(float(v), 3) for v in pos], mira=[round(float(v), 3) for v in mira] if mira is not None else None, **ex))
def Ry(a): return R(0, a, 0)

SUELO = 0.4
ESC_C = np.array([0.0, 0.0, -1.0]); ESC_R = 18.0; ESC_Y = 1.2      # tarima Ø36, cara superior y=1.2
cx, cz = ESC_C[0], ESC_C[2]
EY = ESC_Y
X_PED = 13.2                    # pedestales de los golems (±X)
Y_MANO = EY + 5.6               # altura del eje de giro de la cuerda (radio de giro = 5.6 -> toca la tarima)
# Tío Molinete (bajito) gira desde la izquierda sobre un pedestal ALTO; Doña Badajo (altísima) desde la derecha sobre uno BAJO,
# así las dos manos quedan a la misma altura. Mano en reposo de giro (local del golem): Molinete (1.85, 3.0, -2.4), Badajo (0.72, 5.0, -2.65)
PED_H = {"Izq": 2.6, "Der": 0.6}
GOLEM_Z = {"Izq": cz - 1.85, "Der": cz + 0.72}
X_MANO_I, X_MANO_D = -(X_PED - 2.4), X_PED - 2.65
X_MANO = 10.8
CUERDA_INFO = dict(eje_y=round(Y_MANO, 3), eje_z=cz, x_izq=round(X_MANO_I, 3), x_der=round(X_MANO_D, 3), radio=round(Y_MANO - EY, 3),
                   nota="la cuerda gira alrededor del eje X entre las dos manos; toca la tarima (y=1.2) en cada tiempo")

# ------------------------------------------------------------------ 1. suelo general Ø43.6 (tablones) + filo
cil_v("Suelo_Base", 43.0, 0.36, (0, 0.18, 0), "NOG_OSC", grupo="Suelo")
cil_v("Suelo_Filo", 43.6, 0.14, (0, 0.07, 0), "LAT", "Metal", grupo="Suelo")
for i in range(11):
    z = -20 + i*4.0
    cuerda = 2*math.sqrt(max(0, 21.4**2 - z**2)) - 0.6
    if cuerda < 2: continue
    cortes = [-cuerda/2, -cuerda/2 + cuerda*(0.4 if i % 2 else 0.62), cuerda/2]
    for j in range(2):
        a, b = cortes[j], cortes[j + 1]
        part("Tablon", (b - a - 0.1, 0.08, 3.9), ((a + b)/2, SUELO - 0.04, z), ("T1", "T2", "T3")[(i + j) % 3], grupo="Suelo")

# ------------------------------------------------------------------ 2. tarima redonda Ø36 de la comba
cil_v("Tarima_Cuerpo", 2*ESC_R - 0.4, EY - SUELO - 0.1, (cx, (EY + SUELO)/2 - 0.08, cz), "NOG_OSC", grupo="Tarima")
cil_v("Tarima_Piso", 2*ESC_R, 0.16, (cx, EY - 0.08, cz), "NOG_MED", grupo="Tarima", colision=True)
cil_v("Tarima_Filo", 2*ESC_R + 0.3, 0.14, (cx, EY - 0.2, cz), "LAT", "Metal", grupo="Tarima")
N = 24
for k in range(N):   # faldón de paneles granate/latón
    a = 2*math.pi*k/N; x, z = cx + (ESC_R - 0.05)*math.sin(a), cz + (ESC_R - 0.05)*math.cos(a)
    part("Faldon", (2*ESC_R*math.sin(math.pi/N)*0.9, 0.55, 0.12), (x, SUELO + 0.36, z), ("FIEL" if k % 2 else "CERA_OSC"), "Fabric", rot=(0, math.degrees(a), 0), grupo="Tarima")
# tablones de la tarima (dirección X, a lo largo de la cuerda)
for i in range(9):
    z = cz - 16 + i*4.0
    cuerda = 2*math.sqrt(max(0, (ESC_R - 0.4)**2 - (z - cz)**2))
    part("Tarima_Tabla", (cuerda, 0.04, 3.9), (cx, EY + 0.01, z), ("T1", "T3", "T2")[i % 3], grupo="Tarima")
# pintura: aro exterior, círculo de seguridad Ø16, anillo de compás (16 marcas, 4 acentos rojos), pasillo de la cuerda
cil_v("Pinta_Aro_Ext", 31.0, 0.05, (cx, EY + 0.04, cz), "PINTA", "SmoothPlastic", grupo="Tarima")
cil_v("Pinta_Aro_Ext_in", 30.2, 0.07, (cx, EY + 0.045, cz), "NOG_MED", grupo="Tarima")
cil_v("Pinta_Zona_Segura", 16.6, 0.09, (cx, EY + 0.05, cz), "LAT", "Metal", grupo="Tarima")
cil_v("Pinta_Zona_Segura_in", 16.0, 0.11, (cx, EY + 0.055, cz), "T2", grupo="Tarima")
for k in range(16):
    a = 360*k/16; rr = 9.6
    x, z = cx + rr*math.sin(math.radians(a)), cz + rr*math.cos(math.radians(a))
    acento = k % 4 == 0
    part("Pinta_Compas", (0.5 if acento else 0.32, 0.12, 1.6 if acento else 1.0), (x, EY + 0.06, z), "PINTA_R" if acento else "PINTA", "SmoothPlastic", rot=(0, a, 0), grupo="Tarima")
part("Pinta_Pasillo", (20.8, 0.13, 0.18), (cx, EY + 0.065, cz - 2.6), "PINTA", "SmoothPlastic", grupo="Tarima")
part("Pinta_Pasillo", (20.8, 0.13, 0.18), (cx, EY + 0.065, cz + 2.6), "PINTA", "SmoothPlastic", grupo="Tarima")
cil_v("Pinta_Centro", 2.2, 0.15, (cx, EY + 0.07, cz), "CERA", "SmoothPlastic", grupo="Tarima")
cil_v("Pinta_Centro_Aro", 2.6, 0.14, (cx, EY + 0.065, cz), "LAT2", "Metal", grupo="Tarima")
# 12 marcas de salto (dos filas de 6 a lo largo de la cuerda)
SALTOS = []
for fila, dz in enumerate((-1.3, 1.3)):
    for j in range(6):
        x = -6.25 + j*2.5; z = cz + dz
        cil_v("Marca_Salto_Aro", 1.5, 0.13, (x, EY + 0.06, z), "LAT", "Metal", grupo="Tarima")
        cil_v("Marca_Salto", 1.2, 0.15, (x, EY + 0.07, z), "CERA_OSC" if (j + fila) % 2 else "PERG2", "SmoothPlastic", grupo="Tarima")
        SALTOS.append((x, EY, z))
# escalones frontales (2) y laterales traseros
for s in range(2):
    h = SUELO + (s + 1)*(EY - SUELO)/2.2
    z = cz + ESC_R + 1.5 - s*0.8
    part("Escalon", (8.0 - s*0.4, h - SUELO, 0.9), (0, (h + SUELO)/2, z), ("NOG", "NOG_MED")[s % 2], grupo="Tarima")
    part("Escalon_Filo", (8.1 - s*0.4, 0.06, 0.12), (0, h + 0.02, z + 0.42), "LAT", "Metal", grupo="Tarima")

# ------------------------------------------------------------------ 3. pedestales de los golems + montantes de la cuerda
PED = {}
for lado, sx in (("Izq", -1), ("Der", 1)):
    x = sx*X_PED
    h = PED_H[lado]
    cil_v(f"Pedestal_{lado}", 4.6, h, (x, EY + h/2, cz), "NOG", grupo="Pedestales", colision=True)
    cil_v(f"Pedestal_{lado}_Tapa", 4.9, 0.18, (x, EY + h + 0.03, cz), "NOG_MED", grupo="Pedestales")
    for yb in sorted({EY + 0.2, EY + max(h - 0.2, 0.3)} | ({EY + h/2} if h > 1.5 else set())):
        cil_v(f"Pedestal_{lado}_Aro", 4.75, 0.16, (x, yb, cz), "LAT", "Metal", grupo="Pedestales")
    if h > 1.0:
        for k in range(8):   # duelas
            a = 2*math.pi*(k + 0.5)/8
            part(f"Pedestal_{lado}_Duela", (0.12, h - 0.2, 0.5), (x + 2.32*math.sin(a), EY + h/2, cz + 2.32*math.cos(a)), "NOG_OSC", rot=(0, math.degrees(a), 0), grupo="Pedestales")
        part(f"Pedestal_{lado}_Sello", (0.9, 0.9, 0.14), (x - sx*2.38, EY + h/2, cz), "CERA", "SmoothPlastic", rot=(0, 90, 45), grupo="Pedestales")
        for s3 in range(2):   # escalerita trasera
            part(f"Pedestal_{lado}_Peldano", (1.0, (s3 + 1)*h/3, 2.0), (x + sx*(2.75 + (1 - s3)*1.0), EY + (s3 + 1)*h/6, cz), "NOG_MED", grupo="Pedestales")
    PED[lado] = (x, EY + h + 0.12, GOLEM_Z[lado])
    # poste de amarre de latón detrás del golem con rollo de cuerda de repuesto
    zp = cz - 3.4
    xp = sx*(X_PED + 0.4)
    part(f"Montante_{lado}_Base", (1.1, 0.4, 1.1), (xp, EY + 0.2, zp), "PIEDRA2", "Slate", grupo="Pedestales")
    part(f"Montante_{lado}", (0.36, 5.2, 0.36), (xp, EY + 2.6, zp), "LAT", "Metal", grupo="Pedestales")
    part(f"Montante_{lado}_Remate", (0.55, 0.55, 0.55), (xp, EY + 5.4, zp), "LAT2", "Metal", shape="Ball", grupo="Pedestales")
    for j in range(3):
        cil_m(f"Montante_{lado}_Rollo", 1.0 - j*0.12, 0.16, (xp + sx*0.25, EY + 2.4, zp + 0.05*j), R(0, 0, 0), "CUERDA" if j % 2 == 0 else "CUERDA2", "Fabric", grupo="Pedestales")

# ------------------------------------------------------------------ 4. cuerda de muestra (estática, para el render; en juego la anima el cliente)
CUERDA_SEG = 14
def cuerda_muestra(fase_deg):
    pts = []
    for i in range(CUERDA_SEG + 1):
        t = i/CUERDA_SEG; x = X_MANO_I + (X_MANO_D - X_MANO_I)*t
        r = (Y_MANO - EY - 0.15)*math.sin(math.pi*t)
        a = math.radians(fase_deg)
        pts.append(np.array([x, Y_MANO - r*math.cos(a), cz + r*math.sin(a)]))
    return pts
CUERDA_PTS = cuerda_muestra(25)
for i in range(CUERDA_SEG):
    a, b = CUERDA_PTS[i], CUERDA_PTS[i + 1]
    d = b - a; L = np.linalg.norm(d); mid = (a + b)/2
    yaw = math.degrees(math.atan2(d[0], d[2])); pitch = -math.degrees(math.atan2(d[1], math.hypot(d[0], d[2])))
    part("CuerdaMuestra", (0.3, 0.3, L + 0.08), mid, "CUERDA", "Fabric", rot=euler(R(0, yaw, 0) @ R(pitch, 0, 0)), grupo="CuerdaMuestra", render_solo=True)
    if i % 3 == 1: part("CuerdaMuestra_Anillo", (0.42, 0.42, 0.14), mid, "LAT2", "Metal", rot=euler(R(0, yaw, 0) @ R(pitch, 0, 0)), grupo="CuerdaMuestra", render_solo=True)

# ------------------------------------------------------------------ 5. marcador de supervivientes al fondo (12 luces + placa de récord)
ZB = cz - 16.4
for sx in (-1, 1):
    part("Marcador_Poste", (0.9, 9.6, 0.9), (sx*7.2, EY + 4.8, ZB), "NOG_OSC", grupo="Marcador")
    part("Marcador_Poste_Base", (1.4, 0.6, 1.4), (sx*7.2, EY + 0.3, ZB), "PIEDRA2", "Slate", grupo="Marcador")
    part("Marcador_Poste_Remate", (0.8, 0.8, 0.8), (sx*7.2, EY + 9.9, ZB), "LAT2", "Metal", shape="Ball", grupo="Marcador")
part("Marcador_Tablero", (13.6, 6.0, 0.5), (0, EY + 6.3, ZB), "NOG", grupo="Marcador")
part("Marcador_Marco", (14.0, 6.4, 0.35), (0, EY + 6.3, ZB - 0.1), "LAT", "Metal", grupo="Marcador")
part("Marcador_Cornisa", (14.6, 0.6, 1.0), (0, EY + 9.6, ZB), "NOG_OSC", grupo="Marcador")
part("Marcador_Cornisa_Filo", (14.7, 0.1, 1.05), (0, EY + 9.28, ZB), "LAT", "Metal", grupo="Marcador")
part("Marcador_Superficie", (6.0, 1.8, 0.06), (0, EY + 8.1, ZB + 0.29), "PERG", "Fabric", grupo="Marcador", superficie=True)   # récord del servidor (SurfaceGui)
part("Marcador_Contador", (3.6, 1.6, 0.06), (0, EY + 4.3, ZB + 0.29), "NOG_OSC", "SmoothPlastic", grupo="Marcador", superficie=True)  # "7 / 12"
for j in range(12):
    x = -5.5 + j*1.0
    cil_m("Marcador_Luz_Aro", 0.82, 0.12, (x, EY + 6.2, ZB + 0.27), Ry(90), "LAT2", "Metal", grupo="Marcador")
    cil_m(f"Marcador_Luz_{j+1}", 0.62, 0.14, (x, EY + 6.2, ZB + 0.3), Ry(90), "BOMB", "Neon", grupo="Marcador", rol="superviviente")
for sx in (-1, 1):   # sellos de cera y cuerdas cruzadas pintadas (grafismo sin texto)
    part("Marcador_Sello", (1.0, 1.0, 0.12), (sx*5.4, EY + 4.3, ZB + 0.3), "CERA", "SmoothPlastic", rot=(0, 0, 45), grupo="Marcador")
    for j in range(2):
        cil_m("Marcador_Rollo", 1.3 - j*0.45, 0.1 + j*0.03, (sx*3.4, EY + 4.3, ZB + 0.3 + j*0.03), Ry(90), "CUERDA" if j == 0 else "NOG", "Fabric", grupo="Marcador")

# ------------------------------------------------------------------ 6. campana de latón (suena al caer alguien) en su horca
bx, bz = -10.4, cz - 13.0
for sx in (-1, 1):
    part("Campana_Pie", (0.3, 5.6, 0.3), (bx + sx*1.2, EY + 2.8, bz), "NOG_OSC", grupo="Decorado")
part("Campana_Travesano", (2.9, 0.3, 0.4), (bx, EY + 5.5, bz), "NOG", grupo="Decorado")
cil_v("Campana", 1.5, 1.2, (bx, EY + 4.55, bz), "LAT", "Metal", grupo="Decorado", gira=dict(eje="X", amp=10, bpm=0))
cil_v("Campana_Boca", 1.8, 0.24, (bx, EY + 3.95, bz), "LAT2", "Metal", grupo="Decorado")
cil_v("Campana_Corona", 0.7, 0.3, (bx, EY + 5.25, bz), "LAT2", "Metal", grupo="Decorado")
part("Campana_Badajo", (0.3, 0.3, 0.3), (bx, EY + 3.75, bz), "HIERRO", "Metal", shape="Ball", grupo="Decorado")
part("Campana_Cordon", (0.1, 2.4, 0.1), (bx + 0.5, EY + 2.6, bz + 0.2), "FIEL", "Fabric", grupo="Decorado")

# ------------------------------------------------------------------ 7. torres de luz (4) con focos + guirnaldas
TORRES = [(-14.6, cz - 10.5), (14.6, cz - 10.5), (-14.6, cz + 10.5), (14.6, cz + 10.5)]
YT = 16.0
for (x, z) in TORRES:
    part("Torre", (0.8, YT - EY, 0.8), (x, (YT + EY)/2, z), "NOG_OSC", grupo="Luces")
    part("Torre_Base", (1.5, 0.6, 1.5), (x, EY + 0.3, z), "PIEDRA2", "Slate", grupo="Luces")
    for j in range(4): part("Torre_Anillo", (0.95, 0.14, 0.95), (x, EY + 2 + j*3.2, z), "LAT", "Metal", grupo="Luces")
    part("Torre_Remate", (0.7, 0.7, 0.7), (x, YT + 0.35, z), "LAT2", "Metal", shape="Ball", grupo="Luces")
def foco(n, pos, objetivo, color, brillo, rango, angulo):
    pos = np.array(pos, float)
    d = np.array(objetivo, float) - pos; d /= np.linalg.norm(d)
    yaw = math.degrees(math.atan2(-d[0], -d[2])); pitch = math.degrees(math.asin(d[1]))
    Rf = R(0, yaw, 0) @ R(pitch, 0, 0)
    caja_m(f"{n}_Carcasa", (0.9, 0.9, 1.4), pos, Rf, "HIERRO", "Metal", grupo="Luces")
    caja_m(f"{n}_Visera", (1.15, 1.15, 0.18), pos + Rf @ np.array([0, 0, -0.75]), Rf, "LAT", "Metal", grupo="Luces")
    caja_m(f"{n}_Lente", (0.72, 0.72, 0.06), pos + Rf @ np.array([0, 0, -0.86]), Rf, "BOMB", "Neon", grupo="Luces",
           luz=dict(tipo="SpotLight", cara="Front", color=color, brillo=brillo, rango=rango, angulo=angulo, sombras=True))
    return dict(pos=pos.tolist(), obj=list(objetivo), color=color, angulo=angulo)
FOCOS = []
for i, (x, z) in enumerate(TORRES):
    sx = 1 if x > 0 else -1
    obj = (0, EY + 1.5, cz) if i >= 2 else (-sx*X_PED, EY + 4, cz)      # delanteros: saltadores; traseros: golem contrario
    FOCOS.append(foco("Foco", (x - sx*0.7, YT - 1.2, z), obj, "#FFE2BC" if i >= 2 else "#FFD2A0", 5 if i >= 2 else 4, 42, 34))
BOMBILLAS = []
def guirnalda(a, b, n, comba, conLuz=3):
    a, b = np.array(a, float), np.array(b, float); prev = None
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
T0, T1_, T2_, T3_ = [np.array([x, YT - 0.3, z]) for (x, z) in TORRES]
guirnalda(T0, T1_, 10, 1.6, 5)      # fondo
guirnalda(T2_, T3_, 10, 1.6, 5)     # frente (alta: no tapa la cámara)
guirnalda(T0, T2_, 9, 1.8, 9)       # laterales
guirnalda(T1_, T3_, 9, 1.8, 9)
guirnalda(T0, T3_, 12, 2.6, 13)     # diagonales: cruz de luces sobre la cuerda
guirnalda(T1_, T2_, 12, 2.6, 13)

# ------------------------------------------------------------------ 8. bancos de espectadores (4) en el borde de la tarima
for th in (38, -38, 142, -142):
    a = math.radians(th); rr = 16.0
    x, z = cx + rr*math.sin(a), cz + rr*math.cos(a)
    yaw = th + 180; Rb = Ry(yaw)
    f = lambda l: np.array([x, 0, z]) + Rb @ np.array(l, float)
    caja_m("Banco_Asiento", (4.6, 0.3, 1.3), f((0, EY + 1.3, 0)), Rb, "NOG_MED", grupo="Bancos", colision=True)
    caja_m("Banco_Asiento_Filo", (4.7, 0.1, 0.12), f((0, EY + 1.35, -0.66)), Rb, "LAT", "Metal", grupo="Bancos")
    caja_m("Banco_Respaldo", (4.6, 1.0, 0.2), f((0, EY + 2.35, 0.58)), Rb @ R(-10, 0, 0), "NOG", grupo="Bancos")
    caja_m("Banco_Respaldo_Cojin", (3.8, 0.55, 0.12), f((0, EY + 2.37, 0.45)), Rb @ R(-10, 0, 0), "FIEL", "Fabric", grupo="Bancos")
    for sx in (-1, 1):
        caja_m("Banco_Pata", (0.3, 1.2, 1.1), f((sx*1.9, EY + 0.6, 0)), Rb, "NOG_OSC", grupo="Bancos")

# ------------------------------------------------------------------ 9. entrada: alfombra de cola (12 marcas), poste-cartel, cordones
ZE = cz + ESC_R + 2.8
part("Cola_Alfombra_Borde", (11.6, 0.12, 3.4), (0, SUELO + 0.06, ZE), "LAT", "Fabric", grupo="Entrada")
part("PadEntrada", (11.2, 0.16, 3.0), (0, SUELO + 0.08, ZE), "CERA_OSC", "Fabric", grupo="Entrada", sensor=True)
COLA = []
for fila, dz in enumerate((-0.7, 0.7)):
    for j in range(6):
        x = -4.5 + j*1.8
        cil_v("Cola_Marca", 1.0, 0.2, (x, SUELO + 0.1, ZE + dz), "PERG2" if (j + fila) % 2 == 0 else "LAT2", "SmoothPlastic", grupo="Entrada")
        COLA.append((x, SUELO + 0.2, ZE + dz))
for sx in (-1, 1):
    for z in (ZE - 1.0, ZE + 1.4):
        cil_v("Cordon_Poste", 0.28, 2.2, (sx*6.4, SUELO + 1.1, z), "LAT", "Metal", grupo="Entrada")
        part("Cordon_Pomo", (0.4, 0.4, 0.4), (sx*6.4, SUELO + 2.3, z), "LAT2", "Metal", shape="Ball", grupo="Entrada")
    for t in (0.25, 0.5, 0.75):
        part("Cordon", (0.16, 0.16, 0.85), (sx*6.4, SUELO + 2.0 - 0.45*4*t*(1 - t), ZE - 1.0 + 2.4*t), "FIEL", "Fabric", grupo="Entrada")
# poste-cartel lateral (no cruza la vista de la cámara)
px, pz = -9.6, ZE - 0.6
part("Cartel_Poste", (0.6, 8.4, 0.6), (px, SUELO + 4.2, pz), "NOG_OSC", grupo="Entrada")
part("Cartel_Poste_Base", (1.2, 0.6, 1.2), (px, SUELO + 0.3, pz), "PIEDRA2", "Slate", grupo="Entrada")
part("Cartel_Brazo", (4.6, 0.36, 0.4), (px + 2.0, SUELO + 7.7, pz), "NOG", grupo="Entrada")
for s2 in (0.4, 3.6):
    part("Cartel_Cadena", (0.07, 0.7, 0.07), (px + s2, SUELO + 7.2, pz), "LAT", "Metal", grupo="Entrada")
part("Cartel_Tabla", (4.4, 2.0, 0.3), (px + 2.0, SUELO + 5.8, pz), "NOG", grupo="Entrada")
part("Cartel_Marco", (4.6, 2.2, 0.22), (px + 2.0, SUELO + 5.8, pz - 0.04), "LAT", "Metal", grupo="Entrada")
part("Cartel_Superficie", (3.9, 1.5, 0.06), (px + 2.0, SUELO + 5.8, pz + 0.17), "PERG", "Fabric", grupo="Entrada", superficie=True)
part("Cartel_Superficie_Atras", (3.9, 1.5, 0.06), (px + 2.0, SUELO + 5.8, pz - 0.17), "PERG", "Fabric", grupo="Entrada", superficie=True)
cil_v("Cartel_Campanita", 0.8, 0.7, (px, SUELO + 8.75, pz), "LAT", "Metal", grupo="Entrada")
part("Cartel_Campanita_Pomo", (0.3, 0.3, 0.3), (px, SUELO + 9.2, pz), "LAT2", "Metal", shape="Ball", grupo="Entrada")

# ------------------------------------------------------------------ 10. farolas (4) en las esquinas del suelo
for x, z in ((-15.4, 15.2), (15.4, 15.2), (-15.6, -15.0), (15.6, -15.0)):
    part("Farola_Base", (1.1, 0.7, 1.1), (x, SUELO + 0.35, z), "PIEDRA2", "Slate", grupo="Luces")
    part("Farola_Poste", (0.36, 7.0, 0.36), (x, SUELO + 4.2, z), "HIERRO", "Metal", grupo="Luces")
    part("Farola_Techo", (1.2, 0.28, 1.2), (x, SUELO + 8.6, z), "HIERRO", "Metal", grupo="Luces")
    part("Farola_Farol", (0.85, 0.95, 0.85), (x, SUELO + 8.0, z), "BOMB", "Neon", grupo="Luces", transparency=0.15,
         luz=dict(tipo="PointLight", color="#FFC07A", brillo=1.6, rango=18))
    part("Farola_Base_Farol", (1.0, 0.18, 1.0), (x, SUELO + 7.45, z), "HIERRO", "Metal", grupo="Luces")

# ------------------------------------------------------------------ 11. decorado: rollos de cuerda, cubo de tiza, cajas, metrónomo de latón
def rollo(x, y, z, d, capas=4):
    for j in range(capas):
        cil_v("Deco_Rollo", d - (j % 2)*0.12, 0.22, (x, y + 0.11 + j*0.2, z), "CUERDA" if j % 2 == 0 else "CUERDA2", "Fabric", grupo="Decorado")
    cil_v("Deco_Rollo_Hueco", d*0.45, 0.06, (x, y + capas*0.2 + 0.04, z), "NOG_OSC", grupo="Decorado")
rollo(-14.6, EY, cz - 5.6, 1.8); rollo(-13.4, EY, cz - 7.2, 1.4, 3); rollo(15.0, EY, cz - 5.2, 1.6)
rollo(11.6, EY, cz - 13.6, 1.5, 3)
def cubo_tiza(x, y, z):
    cil_v("Deco_Tiza_Cubo", 1.1, 1.0, (x, y + 0.5, z), "NOG_MED", grupo="Decorado")
    cil_v("Deco_Tiza_Aro", 1.18, 0.12, (x, y + 0.85, z), "LAT", "Metal", grupo="Decorado")
    cil_v("Deco_Tiza", 0.96, 0.1, (x, y + 0.98, z), "TIZA", "SmoothPlastic", grupo="Decorado")
    part("Deco_Tiza_Polvo", (1.6, 0.04, 1.2), (x + 0.5, y + 0.02, z + 0.3), "TIZA", "SmoothPlastic", transparency=0.35, grupo="Decorado")
cubo_tiza(-7.4, SUELO, ZE - 0.2); cubo_tiza(11.0, EY, cz - 12.6)
for (x, y, z, s, yaw) in ((12.8, EY, cz - 12.0, 1.7, 14), (13.0, EY + 1.7, cz - 12.1, 1.2, -10), (-15.0, EY, cz - 6.6, 1.5, 28)):
    caja_m("Caja", (s, s, s), (x, y + s/2, z), Ry(yaw), "CLARA", grupo="Decorado")
    caja_m("Caja_Fleje", (s + 0.04, 0.14, s + 0.04), (x, y + s*0.75, z), Ry(yaw), "HIERRO", "Metal", grupo="Decorado")
mx, my, mz = 13.0, EY + 2.9, cz - 12.1
part("Deco_Metronomo", (0.8, 1.2, 0.6), (mx, my + 0.6, mz), "LAT", "Metal", rot=(0, -20, 0), grupo="Decorado")
part("Deco_Metronomo_Punta", (0.45, 0.35, 0.4), (mx, my + 1.36, mz), "LAT2", "Metal", rot=(0, -20, 0), grupo="Decorado")
part("Deco_Metronomo_Varilla", (0.06, 1.0, 0.06), (mx + 0.08, my + 0.9, mz + 0.33), "NOG_OSC", "Metal", rot=(0, -20, -12), grupo="Decorado", gira=dict(eje="Z", amp=14, bpm=100))
cil_v("Deco_Taburete", 1.2, 1.4, (-12.4, EY + 0.7, cz - 10.2), "NOG", grupo="Decorado")
cil_v("Deco_Taburete_Asiento", 1.4, 0.16, (-12.4, EY + 1.45, cz - 10.2), "FIEL", "Fabric", grupo="Decorado")

# ------------------------------------------------------------------ 12. anclas
for i, (x, y, z) in enumerate(SALTOS):
    ancla(f"PuntoSalto_{i+1:02d}", (x, y, z), (x, y, z + (2 if z > cz else -2)), desc=f"sitio de salto {i+1} (fila {'delantera' if z > cz else 'trasera'})")
for i, p in enumerate(COLA):
    ancla(f"PuntoCola_{i+1:02d}", p, (p[0], p[1], cz), desc=f"marca de cola {i+1} en la alfombra de entrada")
ancla("PuntoGolem_Izq", PED["Izq"], (0, PED["Izq"][1], PED["Izq"][2]), desc="Tío Molinete (golem_cabrestante), pedestal alto; desplazado en Z para que su mano derecha caiga en el eje")
ancla("PuntoGolem_Der", PED["Der"], (0, PED["Der"][1], PED["Der"][2]), desc="Doña Badajo (golem_campanario), pedestal bajo; desplazada en Z para que su mano derecha caiga en el eje")
ancla("Cuerda_Mano_Izq", (X_MANO_I, Y_MANO, cz), (X_MANO_D, Y_MANO, cz), desc="extremo izquierdo de la cuerda (eje de giro); Attachment0 del Beam")
ancla("Cuerda_Mano_Der", (X_MANO_D, Y_MANO, cz), (X_MANO_I, Y_MANO, cz), desc="extremo derecho de la cuerda (eje de giro); Attachment1 del Beam")
ancla("Cuerda_Centro", (0, Y_MANO, cz), None, desc="centro del eje de la cuerda (radio de giro 5.6)")
ancla("PuntoNPC_Arbitro", (-8.2, EY, cz - 8.6), (0, EY, cz), desc="Doña Pita (árbitra) junto a la campana, fondo izquierdo: visible desde Camara_Juego sin tapar las esquinas inferiores")
ancla("PuntoNPC_Animador", (7.6, EY, cz - 7.4), (0, EY, cz), desc="Tito Cordel (animador) junto al marcador, fondo derecho")
ancla("PuntoNPC_Animador_Entrada", (6.8, SUELO, ZE - 0.2), (0, SUELO, ZE + 6), desc="animador recibiendo en la cola")
ancla("Camara_Intro_1", (0, 24, 40), (0, 4, -2), fov=50, desc="plano general alto desde la plaza")
ancla("Camara_Intro_2", (22, 8, 10), (-X_PED, 6, cz), fov=45, desc="travelling hacia el golem izquierdo")
ancla("Camara_Intro_3", (-22, 8, 10), (X_PED, 6, cz), fov=45, desc="contraplano hacia el golem derecho")
ancla("Camara_Juego", (0, 12.5, 21.0), (0, 3.4, cz - 1.0), fov=50, desc="frente alto: ve las dos filas y los dos golems (escritorio)")
ancla("Camara_Juego_Movil", (0, 13.5, 22.5), (0, 3.6, cz - 1.0), fov=58, desc="frente alto, más abierta (móvil)")
ancla("Camara_Lateral", (0, 7.0, 15.0), (0, 4.0, cz), fov=55, desc="plano medio a la altura del salto (repeticiones)")
ancla("Camara_Eliminado", (9.5, 9.5, 15), (0, 2.0, cz - 0.5), fov=55, desc="vista de espectador desde la grada (bajo las guirnaldas) tras caer")
ancla("Camara_Victoria_1", (3.0, 4.2, cz + 7.0), (0, 3.6, cz), fov=45, desc="contrapicado del último en pie")
ancla("Camara_Victoria_2", (0, 26, 34), (0, 3, -2), fov=50, desc="se aleja hasta el plano general")
ancla("UI_Ancla", (0, 13.0, cz), None, desc="BillboardGui de espectadores (bpm, supervivientes)")
ancla("VFX_Cuerda_Suelo", (0, EY + 0.05, cz), None, desc="donde la cuerda golpea la tarima (polvo de tiza en cada tiempo)")
ancla("VFX_Golem_Izq", (-X_PED, EY + 2.6 + 7.8, cz), None, desc="sobre el golem izquierdo (emotes)")
ancla("VFX_Golem_Der", (X_PED, EY + 0.6 + 13.4, cz), None, desc="sobre el golem derecho (emotes)")
ancla("VFX_Campana", (bx, EY + 4.4, bz), None, desc="campana de latón (destello al caer alguien)")
ancla("VFX_Marcador", (0, EY + 6.2, ZB + 0.6), None, desc="frente del marcador de supervivientes")
ancla("VFX_Confeti_L", tuple(T2_ + [0.6, -1.0, 0]), (0, EY, cz), desc="cañón de confeti izquierdo")
ancla("VFX_Confeti_R", tuple(T3_ + [-0.6, -1.0, 0]), (0, EY, cz), desc="cañón de confeti derecho")
ancla("VFX_Entrada", (0, SUELO + 0.25, ZE), None, desc="alfombra de cola (brillo de 'sube antes del 3-2-1')")

def guardar():
    os.makedirs(f"{OUT}/roblox", exist_ok=True)
    pts = []
    for p in P:
        s = np.array(p["size"])/2; c = np.array(p["center"]); Rr = R(*p["rot"])
        q = np.array([[a, b, cc] for a in (-1, 1) for b in (-1, 1) for cc in (-1, 1)])*s
        pts += list((Rr @ q.T).T + c)
    pts = np.array(pts); lo, hi = pts.min(0), pts.max(0)
    d = dict(nombre="zona_comba", nombre_es="Zona · La Comba de los Golems", partes=len(P), anclas=A, parts=P, focos=FOCOS,
             bombillas=BOMBILLAS, caja=[lo.round(2).tolist(), hi.round(2).tolist()],
             luces=sum(1 for p in P if p.get("luz")), escenario=dict(centro=ESC_C.tolist(), radio=ESC_R, alto=ESC_Y), cuerda=CUERDA_INFO)
    json.dump(d, open(f"{OUT}/zona_comba.json", "w"), indent=1, ensure_ascii=False)
    f = lambda v: "{" + ", ".join(("%g" % x) for x in v) + "}"
    def lv(v):
        if isinstance(v, bool): return "true" if v else "false"
        if isinstance(v, (int, float)): return "%g" % v
        if isinstance(v, str): return '"' + v + '"'
        if isinstance(v, dict): return "{" + ", ".join(f"{k} = {lv(x)}" for k, x in v.items()) + "}"
        if isinstance(v, (list, tuple)): return "{" + ", ".join(lv(x) for x in v) + "}"
        return "nil"
    L = ["--!strict", "-- ZonaCombaData (ModuleScript) · Mixing Line · minijuego 2 «La Comba de los Golems»",
         "-- Generado por minijuegos-ritmo/2-comba/_gen/zona_comba.py. No editar a mano.",
         "-- Marco LOCAL de la zona en studs: X derecha, Y arriba, +Z hacia la plaza (entrada). Suelo general en Y=0.4, tarima de la comba en Y=1.2.",
         "-- shape: Block | Cylinder (eje X del Part, como en Roblox) | Ball. rot en grados (CFrame.Angles(rx, ry, rz)).",
         "-- anclas: Attachments con CFrame.lookAt(pos, mira) dentro de la Part invisible 'Anclas'.",
         "local Z = {}", f"Z.PARTES = {len(P)}", f"Z.ESCENARIO = {{centro = {f(ESC_C)}, radio = {ESC_R:g}, alto = {ESC_Y:g}}}", "Z.anclas = {"]
    for a in A:
        L.append(f'\t{{name = "{a["name"]}", pos = {f(a["pos"])}' + (f', mira = {f(a["mira"])}' if a["mira"] else "")
                 + (f', fov = {a["fov"]}' if a.get("fov") else "") + f', desc = "{a["desc"]}"}},')
    L += ["}", "Z.parts = {"]
    for p in P:
        ex = ""
        for k in ("transparency", "luz", "rol", "sensor", "superficie", "gira", "colision", "render_solo"):
            if k in p: ex += f", {k} = {lv(p[k])}"
        L.append(f'\t{{name = "{p["name"]}", shape = "{p["shape"]}", size = {f(p["size"])}, center = {f(p["center"])}, rot = {f(p["rot"])}, '
                 f'color = "{p["color"]}", material = "{p["material"]}", grupo = "{p["grupo"]}"{ex}}},')
    L += ["}", "return Z", ""]
    open(f"{OUT}/roblox/ZonaCombaData.lua", "w").write("\n".join(L))
    from collections import Counter
    print(len(P), "partes;", d["luces"], "luces;", "caja", d["caja"]); print(Counter(p["grupo"] for p in P))

if __name__ == "__main__":
    guardar()
