# Zona 3D de «Duelo de Líneas» (~84x84 studs, sustituye al Laberinto). Parts de Roblox + anclas (Attachments).
# Ejes Roblox, studs: X derecha, Y arriba. Marco LOCAL: +Z mira a la plaza (entrada / pabellón de cola).
# Pista 24x24 casillas de 2,5 studs (60x60) con borde elevado, 4 puertas de esquina (salidas de las líneas) con palcos,
# gradas en 3 lados, tarima del golem + metrónomo gigante y marcador al fondo (-Z), pabellón de cola y podio delante (+Z).
# Salida: zona/zona_duelo.json + zona/roblox/ZonaDueloData.lua — ConstruirZonaDuelo.lua construye el Model.
import json, math, os, sys
import numpy as np
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen"); sys.path.insert(0, os.path.dirname(__file__))
from comun import R, euler
import trazas as TR
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/3-duelo/zona"

C = dict(NOG_OSC="#3A2619", NOG="#4E3424", NOG_MED="#674630", CLARA="#8A6342", T1="#6A4A31", T2="#5A3E29", T3="#4E3524",
         LAT="#B48F55", LAT2="#CDAE72", CERA="#7E2E25", CERA_OSC="#6E2620", PERG="#E3D3B0", PERG2="#D6C29A", TIZA="#E8E2D4",
         FIEL="#62261F", HIERRO="#3A3532", BOMB="#FFD49A", PIEDRA="#5E554C", PIEDRA2="#4E463F", PIZ="#3F4247", PIZ2="#34373C",
         PINTA="#C9B48A", CARRIL="#8C8580")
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
def ancla(nombre_, pos, mira=None, **ex):
    A.append(dict(name=nombre_, pos=[round(float(v), 3) for v in pos], mira=[round(float(v), 3) for v in mira] if mira is not None else None, **ex))
def Ry(a): return R(0, a, 0)
def yaw_de(dx, dz): return math.degrees(math.atan2(dx, dz))     # rota el eje local Z hacia (dx, dz)

SUELO, EY, CEL, N, H = 0.4, TR.EY, TR.CEL, TR.N, TR.HALF        # suelo general 0.4, pista 1.0
PCOL = TR.COLORES
# ------------------------------------------------------------------ 1. suelo general 84x84 (tablones) + filo
part("Suelo_Base", (84, 0.36, 84), (0, 0.18, 0), "NOG_OSC", grupo="Suelo")
part("Suelo_Filo", (84.6, 0.14, 84.6), (0, 0.07, 0), "LAT", "Metal", grupo="Suelo")
for k in range(14):
    part("Tablon", (83.4, 0.08, 5.9), (0, SUELO - 0.04, -39 + 6*k), ("T1", "T2", "T3")[k % 3], grupo="Suelo")

# ------------------------------------------------------------------ 2. pista 60x60: zócalo, parquet en franjas, marquetería de latón
part("Pista_Zocalo", (64.4, EY - 0.06 - SUELO, 64.4), (0, (EY - 0.06 + SUELO)/2, 0), "NOG_OSC", grupo="Pista", colision=True)
for k in range(12):
    part("Pista_Franja", (5.0, 0.06, 60.0), (-27.5 + 5*k, EY - 0.03, 0), ("T1", "T2")[k % 2], grupo="Pista")
for k in range(1, N):
    fuerte = k % 6 == 0
    w = 0.2 if fuerte else 0.09
    part("Rejilla_X", (w, 0.02, 60.0), (-H + CEL*k, EY + 0.01, 0), "LAT" , "Metal", grupo="Pista")
    part("Rejilla_Z", (60.0, 0.021, w), (0, EY + 0.011, -H + CEL*k), "LAT" , "Metal", grupo="Pista")
for s in (-1, 1):   # marco de latón en el filo de la pista
    part("Pista_Marco", (60.6, 0.03, 0.3), (0, EY + 0.015, s*30.15), "LAT2", "Metal", grupo="Pista")
    part("Pista_Marco", (0.3, 0.031, 60.6), (s*30.15, EY + 0.015, 0), "LAT2", "Metal", grupo="Pista")
# rosa de los vientos de marquetería en el centro
cil_v("Rosa_Aro", 7.6, 0.03, (0, EY + 0.02, 0), "LAT", "Metal", grupo="Pista")
cil_v("Rosa_Fondo", 7.0, 0.035, (0, EY + 0.022, 0), "PINTA", "SmoothPlastic", grupo="Pista")
part("Rosa_Eje_NS", (0.7, 0.04, 9.4), (0, EY + 0.03, 0), "CERA", "SmoothPlastic", rot=(0, 45, 0), grupo="Pista")
part("Rosa_Eje_EO", (0.7, 0.041, 9.4), (0, EY + 0.031, 0), "CERA", "SmoothPlastic", rot=(0, -45, 0), grupo="Pista")
part("Rosa_Eje_X", (0.45, 0.042, 6.6), (0, EY + 0.032, 0), "LAT2", "Metal", grupo="Pista")
part("Rosa_Eje_Z", (6.6, 0.043, 0.45), (0, EY + 0.033, 0), "LAT2", "Metal", grupo="Pista")
cil_v("Rosa_Centro", 1.6, 0.05, (0, EY + 0.035, 0), "CERA_OSC", "SmoothPlastic", grupo="Pista")
# casillas de salida (color del jugador + chevrón de latón hacia donde arranca)
for k, ((i, j), d) in enumerate(TR.INICIOS):
    x, y, z = TR.centro(i, j); dx, dz = TR.DIRS[d]
    part(f"Salida_{k+1}", (2.3, 0.03, 2.3), (x, EY + 0.02, z), PCOL[k], "SmoothPlastic", grupo="Pista")
    tip = np.array([x + dx*1.95, z + dz*1.95])
    for s in (-1, 1):
        a = yaw_de(-dx, -dz) + s*35; v = np.array([math.sin(math.radians(a)), math.cos(math.radians(a))])
        c = tip + v*0.5
        part(f"Salida_{k+1}_Flecha", (0.26, 0.04, 1.1), (c[0], EY + 0.03, c[1]), "LAT2", "Metal", rot=(0, a, 0), grupo="Pista")

# ------------------------------------------------------------------ 3. borde elevado (4 tramos) con cojín granate y sellos
BY = EY - 0.06
for lado in ("N", "S", "E", "O"):
    hz = lado in ("N", "S"); s = -1 if lado in ("N", "O") else 1
    sz = (56, 1.46, 1.0) if hz else (1.0, 1.46, 56)
    pos = (0, BY + 0.73, s*30.6) if hz else (s*30.6, BY + 0.73, 0)
    part(f"Borde_{lado}", sz, pos, "NOG", grupo="Borde", colision=True)
    part(f"Borde_{lado}_Tapa", (56.2, 0.16, 1.24) if hz else (1.24, 0.16, 56.2), (pos[0], BY + 1.5, pos[2]), "LAT", "Metal", grupo="Borde")
    part(f"Borde_{lado}_Cojin", (55.6, 0.5, 0.16) if hz else (0.16, 0.5, 55.6), (0, EY + 0.4, s*30.06) if hz else (s*30.06, EY + 0.4, 0), "FIEL", "Fabric", grupo="Borde")
    for q in (-18, -6, 6, 18):
        part(f"Borde_{lado}_Sello", (0.9, 0.9, 0.14), (q, BY + 0.75, s*31.14) if hz else (s*31.14, BY + 0.75, q), "CERA", "SmoothPlastic",
             rot=(0, 0 if hz else 90, 45), grupo="Borde")

# ------------------------------------------------------------------ 4. puertas de esquina (salidas) + palcos de los jugadores
ESQ = [(-1, -1), (1, -1), (1, 1), (-1, 1)]      # en el orden de TR.INICIOS (NO, NE, SE, SO)
PALCO = []
for k, (sx, sz) in enumerate(ESQ):
    for (px, pz) in ((sx*28.5, sz*30.6), (sx*30.6, sz*28.5)):
        part("Puerta_Pilar", (1.4, 4.2, 1.4), (px, BY + 2.1, pz), "NOG_OSC", grupo="Puertas", colision=True)
        part("Puerta_Pilar_Aro", (1.55, 0.18, 1.55), (px, BY + 3.2, pz), "LAT", "Metal", grupo="Puertas")
        part("Puerta_Pilar_Remate", (0.8, 0.8, 0.8), (px, BY + 4.6, pz), "LAT2", "Metal", shape="Ball", grupo="Puertas")
    cx, cz = sx*29.55, sz*29.55
    caja_m("Puerta_Arco", (3.6, 0.5, 0.6), (cx, BY + 3.9, cz), Ry(45 if sx*sz > 0 else -45), "NOG", grupo="Puertas")
    caja_m("Puerta_Arco_Filo", (3.7, 0.1, 0.66), (cx, BY + 3.62, cz), Ry(45 if sx*sz > 0 else -45), "LAT", "Metal", grupo="Puertas")
    caja_m("Puerta_Sello", (0.95, 0.95, 0.16), (cx - sx*0.1, BY + 3.9, cz - sz*0.1), Ry(-135 if sx*sz > 0 else 135) @ R(0, 0, 45), "CERA", "SmoothPlastic", grupo="Puertas")
    caja_m(f"Puerta_Banderin_{k+1}", (1.6, 1.6, 0.08), (cx, BY + 2.7, cz), Ry(45 if sx*sz > 0 else -45), PCOL[k], "Fabric", grupo="Puertas")
    caja_m("Puerta_Umbral", (3.0, 0.05, 0.4), (cx, EY + 0.02, cz), Ry(45 if sx*sz > 0 else -45), "LAT2", "Metal", grupo="Puertas")
    # palco del jugador detrás de la puerta (el avatar mira la pista desde aquí)
    bx, bz = sx*34.4, sz*34.4
    cil_v("Palco", 3.6, 1.2, (bx, SUELO + 0.6, bz), "NOG_MED", grupo="Palcos", colision=True)
    cil_v("Palco_Aro", 3.75, 0.16, (bx, SUELO + 1.1, bz), "LAT", "Metal", grupo="Palcos")
    cil_v(f"Palco_Disco_{k+1}", 2.7, 0.06, (bx, SUELO + 1.22, bz), PCOL[k], "SmoothPlastic", grupo="Palcos", rol=f"palco_{k+1}")
    for a in (-55, 55):   # barandilla corta mirando a la pista
        ang = math.radians(yaw_de(-sx, -sz) + a); px, pz = bx + 1.55*math.sin(ang), bz + 1.55*math.cos(ang)
        part("Palco_Poste", (0.18, 1.1, 0.18), (px, SUELO + 1.75, pz), "LAT", "Metal", grupo="Palcos")
    caja_m("Palco_Baranda", (2.6, 0.14, 0.14), (bx - sx*0.89, SUELO + 2.3, bz - sz*0.89), Ry(45 if sx*sz < 0 else -45), "LAT2", "Metal", grupo="Palcos")
    PALCO.append((bx, SUELO + 1.25, bz))

# ------------------------------------------------------------------ 5. gradas: laterales (±X) y dos tramos al fondo (-Z)
def grada(eje, s, a0, a1, n="Grada"):
    L_ = a1 - a0; m = (a0 + a1)/2
    for i in range(3):
        top = SUELO + 1.0 + i*1.2; d0 = 32.7 + 2.4*i; c = s*(d0 + 1.2)
        if eje == "X":
            part(f"{n}_Escalon", (2.4, top - SUELO, L_), (c, (top + SUELO)/2, m), ("NOG", "NOG_MED", "NOG")[i], grupo="Gradas", colision=True)
            part(f"{n}_Asiento", (1.9, 0.16, L_ - 0.4), (c + s*0.2, top + 0.08, m), ("CLARA", "T1", "CLARA")[i], grupo="Gradas")
            part(f"{n}_Filo", (0.12, 0.1, L_), (s*d0 + s*0.06, top + 0.02, m), "LAT", "Metal", grupo="Gradas")
        else:
            part(f"{n}_Escalon", (L_, top - SUELO, 2.4), (m, (top + SUELO)/2, c), ("NOG", "NOG_MED", "NOG")[i], grupo="Gradas", colision=True)
            part(f"{n}_Asiento", (L_ - 0.4, 0.16, 1.9), (m, top + 0.08, c + s*0.2), ("CLARA", "T1", "CLARA")[i], grupo="Gradas")
            part(f"{n}_Filo", (L_, 0.1, 0.12), (m, top + 0.02, s*d0 + s*0.06), "LAT", "Metal", grupo="Gradas")
    top = SUELO + 3.4; dB = 32.7 + 7.2
    for e in (a0, a1):   # testeros
        if eje == "X": part(f"{n}_Testero", (7.2, top - SUELO + 0.6, 0.4), (s*(32.7 + 3.6), (top + 0.6 + SUELO)/2, e), "NOG_OSC", grupo="Gradas")
        else: part(f"{n}_Testero", (0.4, top - SUELO + 0.6, 7.2), (e, (top + 0.6 + SUELO)/2, s*(32.7 + 3.6)), "NOG_OSC", grupo="Gradas")
    if eje == "X": part(f"{n}_Respaldo", (0.4, 1.4, L_), (s*(dB - 0.2), top + 0.7, m), "NOG_OSC", grupo="Gradas")
    else: part(f"{n}_Respaldo", (L_, 1.4, 0.4), (m, top + 0.7, s*(dB - 0.2)), "NOG_OSC", grupo="Gradas")
    if eje == "X": part(f"{n}_Baranda", (0.5, 0.14, L_ + 0.2), (s*(dB - 0.2), top + 1.45, m), "LAT", "Metal", grupo="Gradas")
    else: part(f"{n}_Baranda", (L_ + 0.2, 0.14, 0.5), (m, top + 1.45, s*(dB - 0.2)), "LAT", "Metal", grupo="Gradas")
    return dB, top + 1.5
for s in (-1, 1): grada("X", s, -24, 24, "Grada_" + ("O" if s < 0 else "E"))
for a0, a1 in ((-27, -8), (8, 27)): grada("Z", -1, a0, a1, "Grada_N" + ("I" if a0 < 0 else "D"))
# banderolas sobre los respaldos (colores de los 4 jugadores)
FL = [(-39.7, -14), (-39.7, 0), (-39.7, 14), (39.7, -14), (39.7, 0), (39.7, 14), (-17.5, -39.7), (17.5, -39.7)]
for q, (x, z) in enumerate(FL):
    part("Bandera_Mastil", (0.18, 5.0, 0.18), (x, SUELO + 6.8, z), "HIERRO", "Metal", grupo="Banderas")
    part("Bandera_Remate", (0.42, 0.42, 0.42), (x, SUELO + 9.4, z), "LAT2", "Metal", shape="Ball", grupo="Banderas")
    lado_x = abs(x) > 30
    part("Bandera", (0.06, 1.5, 2.4) if lado_x else (2.4, 1.5, 0.06), (x, SUELO + 8.3, z + 1.25) if lado_x else (x + 1.25, SUELO + 8.3, z), PCOL[q % 4], "Fabric", grupo="Banderas")

# ------------------------------------------------------------------ 6. tarima del golem (fondo) + metrónomo gigante + marcador
GZ = -36.0; DH = 3.4
cil_v("Tarima_Golem", 6.4, DH, (0, SUELO + DH/2, GZ), "NOG", grupo="Tarima", colision=True)
cil_v("Tarima_Golem_Tapa", 6.8, 0.2, (0, SUELO + DH + 0.1, GZ), "NOG_MED", grupo="Tarima", colision=True)
for y in (SUELO + 0.3, SUELO + DH - 0.25): cil_v("Tarima_Golem_Aro", 6.6, 0.18, (0, y, GZ), "LAT", "Metal", grupo="Tarima")
part("Tarima_Golem_Sello", (1.2, 1.2, 0.16), (0, SUELO + DH/2, GZ + 3.22), "CERA", "SmoothPlastic", rot=(0, 0, 45), grupo="Tarima")
for k in range(3):   # escalerilla lateral
    part("Tarima_Golem_Peldano", (1.2, (k + 1)*DH/4, 2.0), (4.0 + (2 - k)*1.2, SUELO + (k + 1)*DH/8, GZ), "NOG_MED", grupo="Tarima", colision=True)
part("Tarima_Golem_Mastil", (0.2, 4.6, 0.2), (-2.9, SUELO + DH + 2.4, GZ + 1.6), "HIERRO", "Metal", grupo="Tarima")
for r_ in range(2):   # banderín a cuadros (4 cuadros)
    for c_ in range(2):
        part("Tarima_Golem_Cuadro", (0.05, 0.6, 0.6), (-2.9, SUELO + DH + 4.1 - r_*0.6, GZ + 1.95 + c_*0.6), "PERG" if (r_ + c_) % 2 == 0 else "NOG_OSC", "Fabric", grupo="Tarima")
# metrónomo gigante (~15 de alto) detrás de la tarima: cuerpo trapezoidal en 4 bloques, esfera de escala, varilla y pesa al compás
MZ = -40.4
for k, (w, h, d, y0) in enumerate(((7.0, 3.0, 4.0, SUELO), (6.0, 4.0, 3.6, SUELO + 3.0), (4.8, 4.0, 3.2, SUELO + 7.0), (3.4, 3.0, 2.8, SUELO + 11.0))):
    part("Metronomo_Cuerpo", (w, h, d), (0, y0 + h/2, MZ), ("NOG", "NOG_MED", "NOG", "NOG_MED")[k], grupo="Metronomo")
    part("Metronomo_Faja", (w + 0.12, 0.2, d + 0.12), (0, y0 + h - 0.1, MZ), "LAT", "Metal", grupo="Metronomo")
part("Metronomo_Tejado", (2.6, 0.9, 2.2), (0, SUELO + 14.45, MZ), "PIZ", "Slate", grupo="Metronomo")
part("Metronomo_Remate", (0.8, 0.8, 0.8), (0, SUELO + 15.3, MZ), "LAT2", "Metal", shape="Ball", grupo="Metronomo")
FZ = MZ + 1.62
part("Metronomo_Esfera", (2.6, 8.4, 0.1), (0, SUELO + 8.6, FZ), "PERG", "Fabric", grupo="Metronomo")
for k in range(7):
    part("Metronomo_Marca", (0.7 if k % 3 == 0 else 0.4, 0.12, 0.06), (0, SUELO + 6.0 + k*1.1, FZ + 0.08), "CERA", "SmoothPlastic", grupo="Metronomo")
PIV = [0.0, SUELO + 4.6, FZ + 0.35]
gira = dict(eje="Z", amp=24, bpm=100, pivote=PIV)
part("Metronomo_Varilla", (0.3, 9.6, 0.24), (0, PIV[1] + 4.8, PIV[2]), "LAT", "Metal", grupo="Metronomo", gira=gira)
part("Metronomo_Pesa", (1.2, 1.1, 0.5), (0, PIV[1] + 7.2, PIV[2]), "LAT2", "Metal", grupo="Metronomo", gira=gira)
part("Metronomo_Punta", (0.42, 0.42, 0.42), (0, PIV[1] + 9.7, PIV[2]), "CERA", "SmoothPlastic", shape="Ball", grupo="Metronomo", gira=gira)
cil_m("Metronomo_Eje", 0.8, 0.4, tuple(PIV), Ry(90), "LAT2", "Metal", grupo="Metronomo")
part("Metronomo_Lampara", (0.8, 0.6, 0.5), (0, SUELO + 13.2, FZ + 0.1), "BOMB", "Neon", grupo="Metronomo", rol="pulso",
     luz=dict(tipo="PointLight", color="#FFC98A", brillo=1.2, rango=14))
# marcador: dos alas a los lados del metrónomo, 2 jugadores por ala (placa de color + emblema + 3 lámparas de ronda + nombre)
for w_, sx in enumerate((-1, 1)):
    xc = sx*8.6; zc = -41.0; yc = SUELO + 11.0
    for px in (xc - sx*3.4, xc + sx*3.4):
        part("Marcador_Poste", (0.6, yc - 2.8 - SUELO, 0.6), (px, SUELO + (yc - 2.8 - SUELO)/2, zc - 0.2), "NOG_OSC", grupo="Marcador")
    part("Marcador_Tablero", (8.4, 5.4, 0.4), (xc, yc, zc), "NOG", grupo="Marcador")
    part("Marcador_Marco", (8.8, 5.8, 0.3), (xc, yc, zc - 0.1), "LAT", "Metal", grupo="Marcador")
    part("Marcador_Cornisa", (9.2, 0.5, 0.9), (xc, yc + 3.1, zc), "NOG_OSC", grupo="Marcador")
    for r_ in range(2):
        k = w_*2 + r_; yy = yc + 1.25 - r_*2.5
        part(f"Marcador_Placa_{k+1}", (1.8, 1.8, 0.1), (xc - 2.8, yy, zc + 0.22), PCOL[k], "SmoothPlastic", grupo="Marcador", rol=f"jugador_{k+1}")
        part(f"Marcador_Nombre_{k+1}", (3.0, 1.0, 0.06), (xc + 0.0, yy + 0.3, zc + 0.22), "PERG", "Fabric", grupo="Marcador", superficie=True)
        for q in range(3):
            cil_m(f"Marcador_Ronda_{k+1}_{q+1}", 0.6, 0.12, (xc + 2.3 + (q - 1)*0.0 + q*0.7 - 0.7, yy - 0.5, zc + 0.24), Ry(90), "CERA_OSC", "SmoothPlastic",
                  grupo="Marcador", rol=f"ronda_{k+1}_{q+1}")

# ------------------------------------------------------------------ 7. pabellón de cola y podio (delante, +Z)
PZ0, PZ1 = 33.2, 41.2; PZc = (PZ0 + PZ1)/2; DY = SUELO + 0.6
part("Pabellon_Tarima", (26, 0.6, PZ1 - PZ0), (0, SUELO + 0.3, PZc), "NOG_MED", grupo="Pabellon", colision=True)
part("Pabellon_Filo", (26.2, 0.1, PZ1 - PZ0 + 0.2), (0, DY - 0.02, PZc), "LAT", "Metal", grupo="Pabellon")
for s in range(2):
    part("Pabellon_Escalon", (9.0 - s*0.6, 0.3*(s + 1) - 0.0, 0.8), (0, SUELO + 0.15*(s + 1), PZ1 + 1.2 - s*0.7), "NOG", grupo="Pabellon", colision=True)
for x in (-12.4, 12.4):
    for z in (PZ0 + 0.5, PZ1 - 0.5):
        part("Pabellon_Poste", (0.6, 6.4, 0.6), (x, DY + 3.2, z), "NOG_OSC", grupo="Pabellon", colision=True)
        part("Pabellon_Poste_Aro", (0.75, 0.16, 0.75), (x, DY + 1.0, z), "LAT", "Metal", grupo="Pabellon")
part("Pabellon_Techo", (27.4, 0.4, 9.4), (0, DY + 6.6, PZc), "PIZ", "Slate", grupo="Pabellon")
part("Pabellon_Techo_2", (24.0, 0.4, 7.0), (0, DY + 7.0, PZc), "PIZ2", "Slate", grupo="Pabellon")
for z in (PZ0 - 0.2, PZ1 + 0.2):
    part("Pabellon_Faldon", (27.4, 0.7, 0.16), (0, DY + 6.15, z), "FIEL", "Fabric", grupo="Pabellon")
    part("Pabellon_Faldon_Filo", (27.5, 0.1, 0.2), (0, DY + 5.78, z), "LAT", "Metal", grupo="Pabellon")
part("Cartel_Tabla", (10, 1.7, 0.3), (0, DY + 5.0, PZ0 - 0.1), "NOG", grupo="Pabellon")
part("Cartel_Marco", (10.3, 2.0, 0.22), (0, DY + 5.0, PZ0 - 0.04), "LAT", "Metal", grupo="Pabellon")
part("Cartel_Superficie", (9.4, 1.3, 0.06), (0, DY + 5.0, PZ0 - 0.28), "PERG", "Fabric", grupo="Pabellon", superficie=True)
for s in (-1, 1): part("Cartel_Sello", (0.9, 0.9, 0.12), (s*5.4, DY + 5.0, PZ0 - 0.3), "CERA", "SmoothPlastic", rot=(0, 0, 45), grupo="Pabellon")
# podio de tres alturas en el centro
PODIO = {}
for pos, x, h, col in ((1, 0.0, 2.0, "LAT2"), (2, -3.1, 1.4, "PINTA"), (3, 3.1, 1.0, "CLARA")):
    part(f"Podio_{pos}", (3.0, h, 2.6), (x, DY + h/2, PZc - 0.4), "NOG" if pos != 1 else "NOG_MED", grupo="Podio", colision=True)
    part(f"Podio_{pos}_Filo", (3.1, 0.12, 2.7), (x, DY + h - 0.04, PZc - 0.4), "LAT", "Metal", grupo="Podio")
    cil_m(f"Podio_{pos}_Medalla", 0.9, 0.12, (x, DY + h*0.5, PZc - 1.72), R(90, 0, 0) @ R(0, 0, 90), col, "Metal", grupo="Podio")
    PODIO[pos] = (x, DY + h, PZc - 0.4)
# 4 marcas de cola (sensor) a los lados del podio
COLA = []
for k, x in enumerate((-10.2, -6.9, 6.9, 10.2)):
    cil_v("Cola_Aro", 2.5, 0.12, (x, DY + 0.06, PZc), "LAT", "Metal", grupo="Pabellon")
    part(f"PadEntrada_{k+1}", (2.0, 0.14, 2.0), (x, DY + 0.07, PZc), PCOL[k], "Fabric", grupo="Pabellon", sensor=True)
    COLA.append((x, DY + 0.14, PZc))
# palanca de bots (rellenar con bots: encendido / apagado)
LX, LZ = -5.0, PZ1 - 1.0
part("Palanca_Base", (1.2, 0.3, 1.0), (LX, DY + 0.15, LZ), "HIERRO", "Metal", grupo="Pabellon")
part("Palanca_Caja", (0.9, 1.3, 0.7), (LX, DY + 0.95, LZ), "NOG_OSC", grupo="Pabellon")
part("Palanca_Brazo", (0.16, 1.3, 0.16), (LX, DY + 2.1, LZ - 0.25), "LAT", "Metal", rot=(-25, 0, 0), grupo="Pabellon", rol="palanca_bots")
part("Palanca_Pomo", (0.42, 0.42, 0.42), (LX, DY + 2.7, LZ - 0.53), "CERA", "SmoothPlastic", shape="Ball", grupo="Pabellon", rol="palanca_bots")
part("Palanca_Luz_On", (0.3, 0.3, 0.1), (LX - 0.22, DY + 1.35, LZ - 0.38), "#9FD08A", "Neon", grupo="Pabellon", rol="bots_on")
part("Palanca_Luz_Off", (0.3, 0.3, 0.1), (LX + 0.22, DY + 1.35, LZ - 0.38), "CERA_OSC", "SmoothPlastic", grupo="Pabellon", rol="bots_off")
part("Palanca_Sensor", (1.8, 2.8, 1.6), (LX, DY + 1.4, LZ), "NOG_OSC", "SmoothPlastic", grupo="Pabellon", sensor=True, transparency=1)

# ------------------------------------------------------------------ 8. cabina del comentarista (delante-izq) y carro del guardavías (delante-dcha)
cxB, czB = -20.6, 37.0
part("Cabina_Mesa", (4.4, 1.1, 1.6), (cxB, SUELO + 0.55, czB), "NOG", grupo="Cabina", colision=True)
part("Cabina_Tablero", (4.6, 0.12, 1.8), (cxB, SUELO + 1.16, czB), "NOG_MED", grupo="Cabina")
part("Cabina_Frente", (4.0, 0.7, 0.08), (cxB, SUELO + 0.6, czB - 0.82), "FIEL", "Fabric", grupo="Cabina")
part("Cabina_Sello", (0.6, 0.6, 0.1), (cxB, SUELO + 0.6, czB - 0.88), "CERA", "SmoothPlastic", rot=(0, 0, 45), grupo="Cabina")
part("Cabina_Micro_Pie", (0.08, 0.7, 0.08), (cxB + 0.6, SUELO + 1.57, czB - 0.3), "HIERRO", "Metal", grupo="Cabina")
part("Cabina_Micro", (0.26, 0.4, 0.26), (cxB + 0.6, SUELO + 2.0, czB - 0.3), "LAT2", "Metal", grupo="Cabina")
cil_m("Cabina_Bocina", 0.7, 0.9, (cxB - 1.3, SUELO + 1.6, czB - 0.1), Ry(70) @ R(0, 0, 0), "LAT", "Metal", grupo="Cabina")
cil_m("Cabina_Bocina_Boca", 1.1, 0.12, (cxB - 1.72, SUELO + 1.6, czB - 0.25), Ry(70), "LAT2", "Metal", grupo="Cabina")
part("Cabina_Papeles", (0.9, 0.12, 0.7), (cxB - 0.3, SUELO + 1.28, czB + 0.2), "PERG", "Fabric", rot=(0, 12, 0), grupo="Cabina")
cil_v("Cabina_Taburete", 1.0, 1.0, (cxB, SUELO + 0.5, czB + 1.6), "NOG_OSC", grupo="Cabina")
cxM, czM = 20.6, 37.0
part("Carro_Caja", (2.2, 0.8, 1.3), (cxM, SUELO + 0.9, czM), "CLARA", grupo="Carro")
part("Carro_Fleje", (2.24, 0.12, 1.34), (cxM, SUELO + 1.1, czM), "HIERRO", "Metal", grupo="Carro")
for s in (-1, 1): cil_m("Carro_Rueda", 0.9, 0.18, (cxM + s*0.75, SUELO + 0.45, czM - 0.72), Ry(90), "HIERRO", "Metal", grupo="Carro")
cil_m("Carro_Rodillo", 0.7, 1.3, (cxM, SUELO + 0.35, czM + 0.95), R(0, 0, 0), "TIZA", "SmoothPlastic", grupo="Carro")
caja_m("Carro_Mango", (0.12, 0.12, 2.0), (cxM, SUELO + 1.6, czM + 1.4), R(-35, 0, 0), "NOG_OSC", grupo="Carro")
part("Carro_Caja_Herramientas", (1.2, 0.55, 0.6), (cxM + 2.0, SUELO + 0.28, czM - 0.6), "CERA_OSC", "Metal", grupo="Carro")
part("Carro_Asa", (0.8, 0.1, 0.1), (cxM + 2.0, SUELO + 0.65, czM - 0.6), "LAT", "Metal", grupo="Carro")
cil_v("Carro_Aceitera", 0.5, 0.6, (cxM - 1.6, SUELO + 0.3, czM - 0.8), "LAT", "Metal", grupo="Carro")
caja_m("Carro_Aceitera_Pico", (0.08, 0.08, 0.7), (cxM - 1.6, SUELO + 0.75, czM - 1.05), R(-40, 0, 0), "LAT2", "Metal", grupo="Carro")
for k in range(2): part("Carro_Carril", (3.0, 0.24, 0.3), (cxM + 0.5, SUELO + 0.12 + k*0.24, czM + 2.6 + k*0.1), "CARRIL", "Metal", rot=(0, 8*k, 0), grupo="Carro")
cil_v("Carro_Cubo_Tiza", 0.9, 0.8, (cxM + 2.4, SUELO + 0.4, czM + 1.2), "NOG_MED", grupo="Carro")
cil_v("Carro_Tiza", 0.78, 0.08, (cxM + 2.4, SUELO + 0.82, czM + 1.2), "TIZA", "SmoothPlastic", grupo="Carro")

# ------------------------------------------------------------------ 9. torres de focos de latón (4 esquinas) + guirnaldas
TORRES = [(-40.0, -40.0), (40.0, -40.0), (40.0, 40.0), (-40.0, 40.0)]
YT = 18.0
def foco(n, pos, objetivo, color, brillo, rango, angulo, sombras):
    pos = np.array(pos, float); d = np.array(objetivo, float) - pos; d /= np.linalg.norm(d)
    yaw = math.degrees(math.atan2(-d[0], -d[2])); pitch = math.degrees(math.asin(d[1]))
    Rf = R(0, yaw, 0) @ R(pitch, 0, 0)
    caja_m(f"{n}_Carcasa", (1.1, 1.1, 1.5), pos, Rf, "LAT", "Metal", grupo="Luces")
    caja_m(f"{n}_Visera", (1.4, 1.4, 0.18), pos + Rf @ np.array([0, 0, -0.8]), Rf, "LAT2", "Metal", grupo="Luces")
    caja_m(f"{n}_Lente", (0.86, 0.86, 0.06), pos + Rf @ np.array([0, 0, -0.92]), Rf, "BOMB", "Neon", grupo="Luces",
           luz=dict(tipo="SpotLight", cara="Front", color=color, brillo=brillo, rango=rango, angulo=angulo, sombras=sombras))
    return dict(pos=pos.tolist(), obj=list(objetivo), color=color, angulo=angulo)
FOCOS = []
for i, (x, z) in enumerate(TORRES):
    sx, sz = (1 if x > 0 else -1), (1 if z > 0 else -1)
    part("Torre_Base", (2.0, 0.8, 2.0), (x, SUELO + 0.4, z), "PIEDRA2", "Slate", grupo="Luces")
    part("Torre", (0.8, YT - SUELO, 0.8), (x, (YT + SUELO)/2, z), "HIERRO", "Metal", grupo="Luces", colision=True)
    for j in range(3): part("Torre_Anillo", (1.0, 0.16, 1.0), (x, SUELO + 3 + j*4.6, z), "LAT", "Metal", grupo="Luces")
    caja_m("Torre_Travesano", (4.0, 0.3, 0.3), (x, YT - 0.4, z), Ry(45 if sx*sz > 0 else -45), "LAT", "Metal", grupo="Luces")
    part("Torre_Remate", (0.7, 0.7, 0.7), (x, YT + 0.35, z), "LAT2", "Metal", shape="Ball", grupo="Luces")
    perp = np.array([1, -1]) if sx*sz > 0 else np.array([1, 1]); perp = perp/np.linalg.norm(perp)
    for q, s in enumerate((-1, 1)):
        p = np.array([x, YT - 1.2, z]) + np.array([perp[0]*s*1.4, 0, perp[1]*s*1.4]) - np.array([sx*0.6, 0, sz*0.6])
        obj = (-sx*6 + s*perp[0]*10, EY, -sz*6 + s*perp[1]*10)
        FOCOS.append(foco("Foco", p, obj, "#FFE2BC", 3.5, 70, 38, q == 0))
BOMBILLAS = []
def guirnalda(a, b, n, comba, conLuz=None):
    a, b = np.array(a, float), np.array(b, float); prev = None
    for i in range(n + 1):
        t = i/n; p = a + (b - a)*t; p[1] -= comba*4*t*(1 - t)
        if prev is not None:
            mid = (p + prev)/2; d = p - prev; L = np.linalg.norm(d)
            yaw = math.degrees(math.atan2(d[0], d[2])); pitch = -math.degrees(math.atan2(d[1], math.hypot(d[0], d[2])))
            part("Cable", (0.07, 0.07, L), mid, "HIERRO", "Metal", rot=euler(R(0, yaw, 0) @ R(pitch, 0, 0)), grupo="Luces")
        if 0 < i < n:
            ex = dict(luz=dict(tipo="PointLight", color="#FFC98A", brillo=0.9, rango=14)) if conLuz and i == conLuz else {}
            part("Bombilla", (0.42, 0.42, 0.42), p - [0, 0.3, 0], "BOMB", "Neon", shape="Ball", grupo="Luces", **ex)
            BOMBILLAS.append((p - [0, 0.3, 0]).tolist())
        prev = p
T0, T1_, T2_, T3_ = [np.array([x, YT - 0.4, z]) for (x, z) in TORRES]
guirnalda(T0, T1_, 8, 2.4, 4); guirnalda(T1_, T2_, 8, 2.4, 4); guirnalda(T3_, T2_, 8, 2.4, 4); guirnalda(T0, T3_, 8, 2.4, 4)

# ------------------------------------------------------------------ 10. farolas del pabellón y decorado
for x in (-14.6, 14.6):
    z = PZ1 + 0.8
    part("Farola_Base", (1.1, 0.7, 1.1), (x, SUELO + 0.35, z), "PIEDRA2", "Slate", grupo="Luces")
    part("Farola_Poste", (0.36, 6.4, 0.36), (x, SUELO + 3.9, z), "HIERRO", "Metal", grupo="Luces")
    part("Farola_Techo", (1.2, 0.28, 1.2), (x, SUELO + 7.9, z), "HIERRO", "Metal", grupo="Luces")
    part("Farola_Farol", (0.85, 0.95, 0.85), (x, SUELO + 7.3, z), "BOMB", "Neon", grupo="Luces", transparency=0.15,
         luz=dict(tipo="PointLight", color="#FFC07A", brillo=1.5, rango=18))
for (x, z, s, yaw) in ((26.8, 35.0, 1.6, 12), (27.2, 36.8, 1.2, -18), (-27.0, 35.4, 1.5, 25), (-41.0, 28.0, 1.4, 8), (41.0, -28.0, 1.5, -14)):
    caja_m("Caja", (s, s, s), (x, SUELO + s/2, z), Ry(yaw), "CLARA", grupo="Decorado")
    caja_m("Caja_Fleje", (s + 0.04, 0.14, s + 0.04), (x, SUELO + s*0.72, z), Ry(yaw), "HIERRO", "Metal", grupo="Decorado")
for (x, z) in ((-36.5, -30.5), (36.5, 30.5)):
    cil_v("Barril", 1.4, 1.8, (x, SUELO + 0.9, z), "NOG_MED", grupo="Decorado")
    for y in (0.35, 1.45): cil_v("Barril_Aro", 1.48, 0.14, (x, SUELO + y, z), "HIERRO", "Metal", grupo="Decorado")

# ------------------------------------------------------------------ 11. líneas de muestra (SÓLO render): 4 trazas a mitad de ronda + notas doradas
DORADO = "#F0AE2C"
def dibujar_lineas(trz, cabeza=True, pre="Linea", alto=0.55):
    """celdas: cubo 1x1; uniones: (CEL-1) entre centros (sin solapes). Tramo dorado = unión + celda de llegada en oro."""
    out = []
    for k, L in enumerate(trz):
        cs = L["celdas"]
        for t, (i, j) in enumerate(cs):
            dor = t in L["dorados"]; ult = t == len(cs) - 1 and cabeza
            x, y, z = TR.centro(i, j, EY + (0.84 if ult else alto)/2)
            if ult:
                out.append(part(f"{pre}{k+1}_Cabeza", (1.35, 0.84, 1.35), (x, y, z), TR.CLAROS[k], "Neon", grupo="LineasMuestra", render_solo=True, emision=2.2))
            else:
                out.append(part(f"{pre}{k+1}_Celda", (1.0, alto, 1.0), (x, y, z), DORADO if dor else PCOL[k], "Neon", grupo="LineasMuestra", render_solo=True, emision=0.8 if dor else 0.5))
            if t:
                pa = np.array(TR.centro(*cs[t - 1], EY + alto/2)); pb = np.array(TR.centro(i, j, EY + alto/2)); c = (pa + pb)/2
                horiz = abs(pb[0] - pa[0]) > 0.01; Lc = CEL - 1.0
                out.append(part(f"{pre}{k+1}_Union", (Lc, alto*0.9, 0.86) if horiz else (0.86, alto*0.9, Lc), c, DORADO if dor else PCOL[k], "Neon",
                                grupo="LineasMuestra", render_solo=True, emision=0.8 if dor else 0.42))
    return out
dibujar_lineas(TR.simular())
for (i, j) in TR.NOTAS:
    x, y, z = TR.centro(i, j, EY + 1.0)
    part("Nota_Dorada", (1.1, 1.1, 1.1), (x, y, z), "#E8B04A", "Metal", rot=(45, 0, 45), grupo="LineasMuestra", render_solo=True)
    part("Nota_Dorada_Nucleo", (0.4, 0.4, 0.4), (x, y + 0.85, z), "#F2B640", "Neon", shape="Ball", grupo="LineasMuestra", render_solo=True, emision=0.9)
    cil_v("Nota_Dorada_Aro", 1.9, 0.05, (x, EY + 0.04, z), "#E8B860", "Neon", grupo="LineasMuestra", render_solo=True, emision=1.0)

# ------------------------------------------------------------------ 12. anclas
ancla("Rejilla_Origen", (-H, EY, -H), (-H + 1, EY, -H), celda=CEL, n=N, desc="esquina de la casilla (0,0); +X = i, +Z = j; casilla 2,5 studs, 24x24")
ancla("Rejilla_Centro", (0, EY, 0), (0, EY, 1), desc="centro de la pista (rosa de los vientos)")
ancla("Pista_Min", (-H, EY, -H), None, desc="límite de la pista (mín X/Z); fuera = choque con el borde")
ancla("Pista_Max", (H, EY, H), None, desc="límite de la pista (máx X/Z)")
for k, ((i, j), d) in enumerate(TR.INICIOS):
    x, y, z = TR.centro(i, j); dx, dz = TR.DIRS[d]
    ancla(f"InicioLinea_{k+1}", (x, y, z), (x + dx, y, z + dz), celda=[i, j], dir=d,
          desc=f"salida de la línea {k+1} ({TR.NOMBRE_COLOR[k]}): casilla ({i},{j}), mira hacia {'+X -X'.split()[0] if d == 0 else ('+Z' if d == 1 else ('-X' if d == 2 else '-Z'))}")
for k, p in enumerate(PALCO):
    ancla(f"PuntoJugador_{k+1}", p, (0, p[1], 0), desc=f"palco del jugador {k+1} detrás de su puerta de esquina (avatar quieto mirando la pista)")
for k, p in enumerate(COLA):
    ancla(f"PuntoCola_{k+1}", p, (p[0], p[1], 0), desc=f"marca de cola {k+1} en el pabellón (pisarla = apuntarse)")
for pos, p in PODIO.items():
    ancla(f"PuntoPodio_{pos}", p, (p[0], p[1], 0), desc=f"cajón {pos} del podio (mira a la pista)")
ancla("PuntoGolem", (0, SUELO + DH + 0.2, GZ), (0, SUELO + DH + 0.2, 0), desc="Don Agujas (golem_guardagujas) sobre su tarima, mirando la pista")
ancla("PuntoNPC_Comentarista", (cxB, SUELO, czB + 0.9), (0, SUELO, 0), desc="Paco Bocina tras la mesa de la cabina (delante-izquierda)")
ancla("PuntoNPC_Comentarista_Entrada", (-8.6, DY, PZc + 2.4), (0, DY, PZc + 8), desc="Paco Bocina recibiendo en el pabellón de cola")
ancla("PuntoNPC_Mecanica", (cxM - 1.2, SUELO, czM + 1.0), (0, SUELO, 0), desc="Tomasa Remaches junto a su carro de tiza (delante-derecha)")
ancla("PuntoNPC_Mecanica_Pista", (0, EY, 22.5), (0, EY, 0), desc="Tomasa repasa la pista entre rondas (borra rastros con el rodillo)")
ancla("Camara_Intro_1", (0, 46, 82), (0, 4, -4), fov=50, desc="plano general alto desde la plaza")
ancla("Camara_Intro_2", (-34, 14, 20), (0, 8, GZ), fov=45, desc="travelling por la grada izquierda hacia el golem")
ancla("Camara_Intro_3", (6, 9.5, -22), (0, 8.5, GZ), fov=40, desc="primer plano de Don Agujas en su tarima")
ancla("Camara_Juego", (0, 64, 46), (0, 0, 2), fov=50, desc="isométrica alta desde la plaza: ve toda la pista 60x60 (escritorio)")
ancla("Camara_Juego_Movil", (0, 60, 41), (0, 0, 2.5), fov=50, desc="isométrica alta (móvil, más ancha)")
ancla("Camara_Cenital", (0, 92, 0.01), (0, 0, 0), fov=40, desc="cenital pura (opción de accesibilidad / espectador)")
ancla("Camara_Espectador", (-40, 26, 40), (2, 0, -2), fov=52, desc="vista de espectador desde la esquina de la grada tras chocar")
ancla("Camara_Podio_1", (0, 3.6, 29.5), (0, 3.9, PZc), fov=64, desc="podio visto desde el borde de la pista (ganadores y Paco y Tomasa a los lados)")
ancla("Camara_Podio_2", (0, 22, 4), (0, 3, PZc), fov=50, desc="se eleva sobre el podio y la pista")
ancla("UI_Ancla", (0, 16, 0), None, desc="BillboardGui de espectadores (ronda, vivos, tempo)")
ancla("VFX_Centro", (0, EY + 0.1, 0), None, desc="centro de la pista (onda de tempo, inicio de ronda)")
ancla("VFX_Golem", (0, SUELO + DH + 10.5, GZ), None, desc="sobre Don Agujas (emotes, destello de bandera)")
ancla("VFX_Metronomo", (0, SUELO + 13.2, FZ + 0.5), None, desc="lámpara del metrónomo (destello en cada tiempo fuerte)")
for k, (sx, sz) in enumerate(ESQ):
    ancla(f"VFX_Puerta_{k+1}", (sx*29.55, BY + 3.9, sz*29.55), (0, EY, 0), desc=f"arco de la puerta {k+1} (chispas al salir la línea)")
ancla("VFX_Confeti_L", (-12.4, DY + 6.2, PZ0 + 0.5), (0, EY, 10), desc="cañón de confeti izquierdo (pabellón)")
ancla("VFX_Confeti_R", (12.4, DY + 6.2, PZ0 + 0.5), (0, EY, 10), desc="cañón de confeti derecho (pabellón)")
ancla("VFX_Podio", (0, DY + 2.1, PZc - 0.4), None, desc="cajón del ganador")
ancla("VFX_Entrada", (0, DY + 0.2, PZc), None, desc="pabellón de cola (brillo al apuntarse)")

def guardar():
    os.makedirs(f"{OUT}/roblox", exist_ok=True)
    pts = []
    for p in P:
        s = np.array(p["size"])/2; c = np.array(p["center"]); Rr = R(*p["rot"])
        q = np.array([[a, b, cc] for a in (-1, 1) for b in (-1, 1) for cc in (-1, 1)])*s
        pts += list((Rr @ q.T).T + c)
    pts = np.array(pts); lo, hi = pts.min(0), pts.max(0)
    reales = [p for p in P if not p.get("render_solo")]
    d = dict(nombre="zona_duelo", nombre_es="Zona · Duelo de Líneas", partes=len(P), partes_construidas=len(reales), anclas=A, parts=P,
             focos=FOCOS, bombillas=BOMBILLAS, caja=[lo.round(2).tolist(), hi.round(2).tolist()],
             luces=sum(1 for p in reales if p.get("luz")), rejilla=dict(origen=[-H, EY, -H], celda=CEL, n=N, inicios=TR.INICIOS))
    json.dump(d, open(f"{OUT}/zona_duelo.json", "w"), indent=1, ensure_ascii=False)
    f = lambda v: "{" + ", ".join(("%g" % x) for x in v) + "}"
    def lv(v):
        if isinstance(v, bool): return "true" if v else "false"
        if isinstance(v, (int, float)): return "%g" % v
        if isinstance(v, str): return '"' + v + '"'
        if isinstance(v, dict): return "{" + ", ".join(f"{k} = {lv(x)}" for k, x in v.items()) + "}"
        if isinstance(v, (list, tuple)): return "{" + ", ".join(lv(x) for x in v) + "}"
        return "nil"
    L = ["--!strict", "-- ZonaDueloData (ModuleScript) · Mixing Line · minijuego «Duelo de Líneas» (sustituye al Laberinto)",
         "-- Generado por minijuegos-ritmo/3-duelo/_gen/zona_duelo.py. No editar a mano.",
         "-- Marco LOCAL de la zona en studs: X derecha, Y arriba, +Z hacia la plaza (pabellón de cola). Suelo en Y=0.4, pista en Y=1.0.",
         "-- shape: Block | Cylinder (eje X del Part, como en Roblox) | Ball. rot en grados (CFrame.Angles(rx, ry, rz)).",
         "-- anclas: Attachments con CFrame.lookAt(pos, mira) dentro de la Part invisible 'Anclas'.",
         "local Z = {}", f"Z.PARTES = {len(reales)}",
         f"Z.REJILLA = {{origen = {f([-H, EY, -H])}, celda = {CEL:g}, n = {N}}}",
         "Z.INICIOS = {" + ", ".join(f"{{celda = {{{i}, {j}}}, dir = {d}}}" for (i, j), d in TR.INICIOS) + "}",
         "Z.anclas = {"]
    for a in A:
        ex = ""
        for k in ("fov", "celda", "n", "dir"):
            if a.get(k) is not None: ex += f", {k} = {lv(a[k])}"
        L.append(f'\t{{name = "{a["name"]}", pos = {f(a["pos"])}' + (f', mira = {f(a["mira"])}' if a["mira"] else "") + ex + f', desc = "{a["desc"]}"}},')
    L += ["}", "Z.parts = {"]
    for p in reales:
        ex = ""
        for k in ("transparency", "luz", "rol", "sensor", "superficie", "gira", "colision"):
            if k in p: ex += f", {k} = {lv(p[k])}"
        L.append(f'\t{{name = "{p["name"]}", shape = "{p["shape"]}", size = {f(p["size"])}, center = {f(p["center"])}, rot = {f(p["rot"])}, '
                 f'color = "{p["color"]}", material = "{p["material"]}", grupo = "{p["grupo"]}"{ex}}},')
    L += ["}", "return Z", ""]
    open(f"{OUT}/roblox/ZonaDueloData.lua", "w").write("\n".join(L))
    from collections import Counter
    print(len(P), "partes;", len(reales), "construidas;", d["luces"], "luces;", "caja", d["caja"]); print(Counter(p["grupo"] for p in P))

if __name__ == "__main__":
    guardar()
