# Zona 3D «La Cámara del Eco» (Lobby 2): la sala silenciosa al fondo del Foso. 10 atriles (Páginas, lista paginas), 6 murales + el 7.º (solo con Final B), campana muda.
# Marco LOCAL: origen = centro del umbral de entrada (y = 0), la sala se extiende hacia -Z (encaja en el extremo del pasillo del Foso: Foso 'Pasillo_Eco_Fin'). +Z = hacia la entrada.
# Se abre con StoryData.desbloqueados.zona_camara_eco (página «plano»). Flag finalb = StoryData.finalB (la_ultima_nota + 10 Páginas).
import math, random
from lib2 import *
Zi = Zona("zona_camara_eco", "Zona · La Cámara del Eco", "ZonaCamaraEcoData")
def P_(nm, size, pos, col, mat="Slate", **ex): return Zi.part(nm, size, pos, col, mat, **ex)
HX, HZ, H = 14.0, 52.0, 14.0
FEL = E6("FIELTRO_OO", "FIELTRO_OO", "FIELTRO_OO", "FIELTRO_OO", "#615B54", "#6B645B")
FEL2 = E6("FIELTRO_O", "FIELTRO_O", "FIELTRO_O", "FIELTRO_O", "#7A736B", "#857D73")
# ------------------------------------------------------------------ 1. casco
P_("Suelo", (2*HX + 2, 0.8, HZ + 2), (0, -0.4, -HZ/2), "FIELTRO_OO", "Fabric", grupo="Casco", est=FEL)
P_("Suelo_Pasillo", (5.0, 0.06, HZ - 6), (0, 0.04, -HZ/2 - 1), "FIELTRO_C", "Fabric", grupo="Casco", est=FEL2)
for sx in (-1, 1): P_("Pared_Lateral", (1.0, H, HZ + 2), (sx*(HX + 0.5), H/2, -HZ/2), "FIELTRO_OO", "Fabric", grupo="Casco", est=FEL)
P_("Pared_Fondo", (2*HX + 2, H, 1.0), (0, H/2, -HZ - 0.5), "FIELTRO_OO", "Fabric", grupo="Casco", est=FEL)
P_("Techo", (2*HX + 2, 1.0, HZ + 2), (0, H + 0.5, -HZ/2), "FIELTRO_OO", "Fabric", grupo="Casco", est=FEL)
P_("Pared_Entrada", (HX - 3.0 + 1.0, H, 1.0), (-(HX + 3.0)/2 - 0.5, H/2, 0.5), "FIELTRO_OO", "Fabric", grupo="Casco", est=FEL)
P_("Pared_Entrada", (HX - 3.0 + 1.0, H, 1.0), ((HX + 3.0)/2 + 0.5, H/2, 0.5), "FIELTRO_OO", "Fabric", grupo="Casco", est=FEL)
P_("Pared_Entrada_Dintel", (6.0, H - 8.6, 1.0), (0, 8.6 + (H - 8.6)/2, 0.5), "FIELTRO_OO", "Fabric", grupo="Casco", est=FEL)
P_("Zocalo", (0.4, 1.0, HZ), (-HX + 0.2, 0.5, -HZ/2), "EBANO2", "Wood", grupo="Casco")
P_("Zocalo", (0.4, 1.0, HZ), (HX - 0.2, 0.5, -HZ/2), "EBANO2", "Wood", grupo="Casco")
# ------------------------------------------------------------------ 2. cuñas acústicas (fieltro) en las paredes y el techo
def piramide(nm, c, ax, col, est=None, **ex):
    """pirámide de 2 capas apuntando a +/-: ax = 'x+','x-','y-' """
    for k, s in enumerate((3.2, 1.8)):
        d = 0.9
        if ax == "y-": sz, off = (s, d, s), (0, -(d*k + d/2), 0)
        elif ax == "x+": sz, off = (d, s, s), (d*k + d/2, 0, 0)
        else: sz, off = (d, s, s), (-(d*k + d/2), 0, 0)
        P_(nm, sz, (c[0] + off[0], c[1] + off[1], c[2] + off[2]), col, "Fabric", grupo="Cunas", est=est, **ex)
EST_C = E6("FIELTRO_O", "FIELTRO_O", "FIELTRO_O", "FIELTRO_O", "#847C73", "#948A7E")
for sx in (-1, 1):
    for r, y in enumerate((1.9, 4.0)):
        for i in range(12):
            z = -2.2 - i*4.2
            piramide("Cuna", (sx*(HX - 0.4), y + (0.0 if True else 0), z), "x+" if sx < 0 else "x-", "FIELTRO_O", est=EST_C)
for i in range(6):
    for j in range(12):
        piramide("Cuna_Techo", (-10 + i*4.0, H - 0.0, -2.2 - j*4.2), "y-", "FIELTRO_C", est=EST_C)
# ------------------------------------------------------------------ 3. murales de píxeles (6 en las paredes + el 7.º del Final B)
PAL_M = {".": None}
def lienzo(w, h, bg): return [[bg]*w for _ in range(h)]
def rect(g, x0, y0, x1, y1, c):
    for y in range(max(0, y0), min(len(g), y1 + 1)):
        for x in range(max(0, x0), min(len(g[0]), x1 + 1)): g[y][x] = c
def disco(g, cx, cy, r, c):
    for y in range(len(g)):
        for x in range(len(g[0])):
            if (x - cx)**2 + (y - cy)**2 <= r*r: g[y][x] = c
def linea(g, x0, y0, x1, y1, c):
    n = int(round(max(abs(x1 - x0), abs(y1 - y0), 1)))
    for k in range(n + 1): g[round(y0 + (y1 - y0)*k/n)][round(x0 + (x1 - x0)*k/n)] = c
NEONES = {"#FFD98A", "#F4D277", "#FFE9A6"}
def mural(nm, g, ps, pared, z0, yc, extra=None, **ex):
    """g[y][x] (fila 0 arriba). pared: -1 izq, +1 der. z0 = centro. u crece hacia la derecha del espectador."""
    h, w = len(g), len(g[0])
    xp = pared*(HX - 0.3)
    def pos(u0, u1, v0, v1):                     # rango de píxeles [u0,u1) x [v0,v1) -> (centro, tamaño)
        uc = (u0 + u1)/2 - w/2
        z = z0 - uc*ps if pared < 0 else z0 + uc*ps
        return (xp, yc + (h/2 - (v0 + v1)/2)*ps, z), ((u1 - u0)*ps, (v1 - v0)*ps)
    P_(nm + "_Fondo", (0.2, h*ps, w*ps), (pared*(HX - 0.1), yc, z0), "EBANO2", "Wood", grupo="Murales", **ex)
    for v in range(h):
        u = 0
        while u < w:
            c = g[v][u]; u2 = u
            while u2 + 1 < w and g[v][u2 + 1] == c: u2 += 1
            (cx, cy, cz), (sw, sh) = pos(u, u2 + 1, v, v + 1)
            P_(nm + "_Px", (0.2, sh, sw), (cx, cy, cz), c, "Neon" if c in NEONES else "Wood", grupo="Murales", **ex)
            u = u2 + 1
    fw = 0.5
    for sgn in (-1, 1):
        P_(nm + "_Marco", (0.5, fw, w*ps + 2*fw), (pared*(HX - 0.35), yc + sgn*(h*ps/2 + fw/2), z0), "LAT", "Metal", grupo="Murales", **ex)
        P_(nm + "_Marco", (0.5, h*ps + 2*fw, fw), (pared*(HX - 0.35), yc, z0 + sgn*(w*ps/2 + fw/2)), "LAT", "Metal", grupo="Murales", **ex)
    return w*ps, h*ps
def m1():
    g = lienzo(24, 14, "#E9DFC8"); rect(g, 0, 12, 23, 13, "#8A6342"); rect(g, 10, 10, 13, 11, "#4E3424")
    rect(g, 10, 5, 13, 9, "#3A2A44"); disco(g, 11.5, 3, 1.4, "#E7C9A5"); linea(g, 13, 6, 17, 2, "#F4D277"); linea(g, 10, 6, 8, 4, "#3A2A44")
    for i, x in enumerate((1, 4, 7, 16, 19, 21)): rect(g, x, 8, x + 1, 11, ["#C86F3C", "#6FA9B5", "#7E9B4A", "#B04A7A", "#E2B84A", "#4E7FA8"][i])
    return g
def m2():
    g = lienzo(24, 14, "#2B2536"); rect(g, 0, 0, 16, 9, "#8C2F2A")
    for x in range(1, 17, 3): rect(g, x, 0, x, 9, "#6E2620")
    for x in range(0, 17): g[9 + (x % 3 == 0)][x] = "#8C2F2A"
    rect(g, 0, 12, 23, 13, "#3A3532"); rect(g, 19, 8, 21, 12, "#6F6962"); disco(g, 20, 6, 1.4, "#B3ABA0"); g[7][19] = "#2B2536"; g[7][21] = "#2B2536"; g[8][20] = "#2B2536"
    return g
def m3():
    g = lienzo(24, 14, "#3A2619"); rect(g, 6, 1, 17, 12, "#E3D3B0"); disco(g, 11.5, 4, 2.2, "#E2B84A")
    for y, a in ((7, 9), (9, 8), (11, 10)): rect(g, 8, y, 8 + a - 1, y, "#4E3424")
    rect(g, 6, 1, 17, 1, "#D6C29A"); return g
def m4():
    g = lienzo(24, 14, "#57524C"); rect(g, 0, 12, 23, 13, "#3A3532"); rect(g, 10, 7, 13, 12, "#6F6962"); disco(g, 11.5, 5, 1.6, "#B3ABA0")
    linea(g, 10, 7, 9, 3, "#B3ABA0"); linea(g, 13, 7, 14, 3, "#B3ABA0"); rect(g, 9, 3, 10, 3, "#B3ABA0"); rect(g, 13, 3, 14, 3, "#B3ABA0"); return g
def m5():
    g = lienzo(24, 14, "#8E8882"); disco(g, 11.5, 6, 4.2, "#E2B84A"); rect(g, 0, 7, 23, 13, "#8E8882"); rect(g, 7, 6, 16, 8, "#E2B84A"); rect(g, 6, 8, 17, 8, "#B48F55")
    rect(g, 11, 0, 12, 2, "#3A3532"); rect(g, 0, 12, 23, 13, "#554D45")
    for x in (1, 4, 7, 15, 18, 21): rect(g, x, 10, x + 1, 12, "#6A6158")
    return g
def m6():
    g = lienzo(24, 14, "#1F1A18"); pts = ((0, 10), (4, 6), (8, 10), (12, 5), (16, 9), (20, 4), (23, 7))
    for a, b in zip(pts, pts[1:]): linea(g, a[0], a[1], b[0], b[1], "#FFD98A")
    disco(g, 22.5, 6.5, 1.0, "#FFE9A6"); return g
def m7():
    g = lienzo(40, 14, "#2D2622")
    for k in range(9): linea(g, 20, 13, 2 + k*4.5, 0, "#3A2F28")
    rect(g, 6, 5, 10, 12, "#3A2A44"); disco(g, 8, 3, 1.7, "#E7C9A5");
    linea(g, 10, 6, 26, 6, "#FFD98A"); linea(g, 10, 7, 26, 7, "#FFD98A")
    for i in range(7): rect(g, 13 + i*2, 3 - (i % 2), 13 + i*2, 3 - (i % 2), "#FFE9A6")
    rect(g, 27, 8, 29, 12, "#2E4E6B"); disco(g, 28, 6.5, 1.2, "#E7C9A5"); rect(g, 27, 8, 29, 8, "#C86F3C")
    rect(g, 0, 13, 39, 13, "#554D45"); rect(g, 33, 4, 36, 12, "#B48F55"); disco(g, 34.5, 4, 2.0, "#E2B84A")
    return g
GZ = (-12, -28, -44)
ANC_M = []
for i, f in enumerate((m1, m2, m3)):
    mural(f"Mural_{i+1}", f(), 0.4, -1, GZ[i], 8.4, n=i + 1); ANC_M.append((-1, GZ[i], i + 1))
for i, f in enumerate((m4, m5, m6)):
    mural(f"Mural_{i+4}", f(), 0.4, 1, GZ[i], 8.4, n=i + 4); ANC_M.append((1, GZ[i], i + 4))
# luces suaves de los murales con Final B
for sx, z, n in ANC_M:
    P_("Mural_Aura", (0.15, 0.2, 9.6), (sx*(HX - 0.8), 11.4, z), "ORO2", "Neon", grupo="Murales", flag="finalb")
    P_("Mural_Aura", (0.15, 0.2, 9.6), (sx*(HX - 0.8), 5.4, z), "ORO2", "Neon", grupo="Murales", flag="finalb",
       luz=dict(tipo="PointLight", color="#FFD98A", brillo=0.8, rango=12))
# mural 7 (pared del fondo): sólo con el Final B; antes, un lienzo cubierto de fieltro
M7W, M7H = 40*0.5, 14*0.5
def m7pos(u0, u1, v0, v1): return (((u0 + u1)/2 - 20)*0.5, 7.4 + (7 - (v0 + v1)/2)*0.5)
P_("Mural7_Fondo", (M7W, M7H, 0.2), (0, 7.4, -HZ + 0.1), "EBANO2", "Wood", grupo="Mural7", flag="finalb")
g7 = m7()
for v in range(14):
    u = 0
    while u < 40:
        c = g7[v][u]; u2 = u
        while u2 + 1 < 40 and g7[v][u2 + 1] == c: u2 += 1
        x, y = m7pos(u, u2 + 1, v, v + 1)
        P_("Mural7_Px", ((u2 + 1 - u)*0.5, 0.5, 0.2), (x, y, -HZ + 0.3), c, "Neon" if c in NEONES else "Wood", grupo="Mural7", flag="finalb"); u = u2 + 1
for sgn in (-1, 1):
    P_("Mural7_Marco", (M7W + 1.0, 0.5, 0.5), (0, 7.4 + sgn*(M7H/2 + 0.25), -HZ + 0.35), "LAT", "Metal", grupo="Mural7", flag="finalb")
    P_("Mural7_Marco", (0.5, M7H, 0.5), (sgn*(M7W/2 + 0.25), 7.4, -HZ + 0.35), "LAT", "Metal", grupo="Mural7", flag="finalb")
P_("Mural7_Lienzo", (M7W + 1.0, M7H + 1.0, 0.5), (0, 7.4, -HZ + 0.4), "FIELTRO_O", "Fabric", grupo="Mural7", sinflag="finalb")
for k in range(9): P_("Mural7_Pliegue", (0.5, M7H + 1.0, 0.25), (-M7W/2 + 1.0 + k*2.4, 7.4, -HZ + 0.8), "FIELTRO_OO", "Fabric", grupo="Mural7", sinflag="finalb")
# ------------------------------------------------------------------ 4. los 10 atriles (lista paginas n = 1..10)
AT = []
for col, x in ((0, -7.0), (1, 7.0)):
    for i in range(5):
        n = col*5 + i + 1; z = -8.5 - i*6.5
        Zi.cil_v("Atril_Base", 1.8, 0.3, (x, 0.15, z), "PIEDRA2", "Slate", grupo="Atriles")
        Zi.cil_v("Atril_Fuste", 0.6, 3.0, (x, 1.8, z), "NOG_OSC", "Wood", grupo="Atriles")
        P_("Atril_Tablero", (2.4, 0.2, 1.6), (x, 3.55, z), "NOG", "Wood", grupo="Atriles", rot=(0, 0, 0))
        P_("Atril_Inclinado", (2.4, 0.2, 1.6), (x, 3.7, z), "NOG_MED", "Wood", grupo="Atriles", rot=(-18, 0, 0))
        P_("Atril_Pagina", (2.0, 0.08, 1.4), (x, 3.84, z - 0.0), "EBANO2", "Fabric", grupo="Atriles", rot=(-18, 0, 0), lista="paginas", n=n,
           est=E2(("EBANO2", "Fabric"), ("PERG", "Neon")), luz=dict(tipo="PointLight", color="#FFD98A", brillo=0.7, rango=9, desde=1))
        for k in range(3): P_("Atril_Renglon", (1.6 - 0.3*(k % 2), 0.05, 0.06), (x, 3.9, z - 0.3 + 0.3*k), "EBANO", "Fabric", grupo="Atriles", rot=(-18, 0, 0), lista="paginas", n=n, desde=1)
        P_("Atril_Numero", (0.5, 0.35, 0.12), (x + (1.5 if col == 0 else -1.5), 0.3, z), "LAT", "Metal", grupo="Atriles", shape="Block")
        Zi.ancla(f"Atril_{n}", (x, 3.9, z), desc=f"atril {n}: Página {n} de la Partitura")
        AT.append(dict(n=n, x=x, z=z))
# ------------------------------------------------------------------ 5. estrado y campana muda (Final B: dorada y con badajo)
DX, DZ = 0.0, -43.0
Zi.cil_v("Estrado", 11.0, 0.7, (DX, 0.35, DZ), "PIEDRA2", "Slate", grupo="Estrado", est=E6("FIELTRO_O"))
Zi.cil_v("Estrado_Aro", 11.4, 0.2, (DX, 0.78, DZ), "LAT", "Metal", grupo="Estrado", desde=0)
P_("Campana_Cadena", (0.2, 4.8, 0.2), (DX, 11.6, DZ), "HIERRO", "Metal", grupo="Campana", rol="campana")
Zi.bola("Campana_Cupula", 4.0, (DX, 8.4, DZ), "FIELTRO_O", "Fabric", grupo="Campana", rol="campana", sinflag="finalb")
Zi.cil_v("Campana_Falda", 4.0, 2.4, (DX, 6.6, DZ), "FIELTRO_O", "Fabric", grupo="Campana", rol="campana", sinflag="finalb")
Zi.cil_v("Campana_Labio", 4.5, 0.4, (DX, 5.5, DZ), "FIELTRO_OO", "Fabric", grupo="Campana", rol="campana", sinflag="finalb")
Zi.bola("Campana_Cupula", 4.0, (DX, 8.4, DZ), "ORO", "Metal", grupo="Campana", rol="campana", flag="finalb")
Zi.cil_v("Campana_Falda", 4.0, 2.4, (DX, 6.6, DZ), "ORO", "Metal", grupo="Campana", rol="campana", flag="finalb")
Zi.cil_v("Campana_Labio", 4.5, 0.4, (DX, 5.5, DZ), "LAT2", "Metal", grupo="Campana", rol="campana", flag="finalb",
         luz=dict(tipo="PointLight", color="#FFD98A", brillo=1.2, rango=26))
Zi.bola("Campana_Badajo", 0.9, (DX, 5.0, DZ), "LAT", "Metal", grupo="Campana", rol="campana", flag="finalb")
for k, r in enumerate((3.6, 5.0)):                   # anillos del eco en el suelo (VFX; ocultos hasta mostrarlos)
    Zi.cil_v("Eco_Anillo", 2*r + 3.0, 0.06, (DX, 0.9 + 0.01*k, DZ), "ORO2", "Neon", grupo="Eco", rol="anillo", oculto=True, transparency=0.6)
# bancos y velas para ver las escenas / atril del director (Final B)
for sx in (-1, 1):
    P_("Banco", (5.0, 0.5, 1.4), (sx*10.0, 0.9, -20.0), "NOG_MED", "Wood", grupo="Mobiliario")
    P_("Banco_Pata", (0.4, 0.8, 1.2), (sx*10.0 - 2.1, 0.4, -20.0), "NOG_OSC", "Wood", grupo="Mobiliario")
    P_("Banco_Pata", (0.4, 0.8, 1.2), (sx*10.0 + 2.1, 0.4, -20.0), "NOG_OSC", "Wood", grupo="Mobiliario")
P_("Atril_Director", (0.3, 3.4, 0.3), (-3.8, 2.4, -38.5), "NOG_OSC", "Wood", grupo="Final", flag="finalb")
P_("Atril_Director_Tablero", (1.8, 0.15, 1.2), (-3.8, 4.2, -38.5), "NOG", "Wood", grupo="Final", flag="finalb", rot=(-15, 0, 0))
P_("Batuta", (1.4, 0.08, 0.08), (-3.8, 4.4, -38.6), "MARFIL", "SmoothPlastic", grupo="Final", flag="finalb", rot=(0, 25, 0))
for i in range(30):                                  # estrellas del techo con Final B
    P_("Estrella", (0.3, 0.3, 0.3), (random.Random(i).uniform(-12, 12), H - 1.0 - random.Random(i + 99).uniform(0, 0.4), -random.Random(i + 7).uniform(3, 50)), "ORO2", "Neon", grupo="Final", flag="finalb", shape="Ball")
# ------------------------------------------------------------------ anclas
Zi.ancla("Eco_Entrada", (0, 0, 0.0), (0, 2, -20), desc="umbral: encaja con Pasillo_Eco_Fin del Foso")
Zi.ancla("PuntoNPC_Concha_Eco", (4.2, 0.9, DZ + 3.0), (0, 1.5, -20), desc="Doña Concha junto al estrado")
Zi.ancla("PuntoNPC_Lucero_Eco", (-4.2, 0.9, DZ + 4.5), (DX, 3.0, DZ), desc="Lucero ante la campana")
Zi.ancla("Eco_Campana", (DX, 6.6, DZ), desc="campana muda del eco (Campana_* rol campana)")
Zi.ancla("Eco_Estrado", (DX, 0.8, DZ), desc="centro del estrado")
for sx, z, n in ANC_M: Zi.ancla(f"Eco_Mural_{n}", (sx*(HX - 1.0), 8.4, z), (sx*HX, 8.4, z), desc=f"mural {n} de 6")
Zi.ancla("Eco_Mural_7", (0, 7.4, -HZ + 6), (0, 7.4, -HZ), desc="7.º mural (Final B)")
Zi.ancla("Camara_PG_Eco", (0, 6.5, 10.0), (0, 5.0, -30), fov=64, desc="PG de la sala desde la entrada")
Zi.ancla("Camara_Picado_Eco", (0, 46, -HZ/2 - 0.1), (0, 0, -HZ/2), fov=62, desc="picado de toda la cámara")
for sx, z, n in ANC_M: Zi.ancla(f"Camara_Mural_{n}", (-sx*(HX - 6.0), 8.0, z), (sx*HX, 8.4, z), fov=42, desc=f"PP del mural {n} (secuencia de los 6 murales)")
Zi.ancla("Camara_Mural_7", (0, 7.0, -HZ + 24), (0, 7.4, -HZ), fov=44, desc="PG del mural 7 con la campana")
Zi.ancla("Camara_Contra_Campana", (0, 0.9, DZ + 12), (DX, 7.0, DZ), fov=55, desc="contrapicado de la campana")
Zi.ancla("Camara_Atriles", (0, 5.0, 0.0), (0, 3.0, -30), fov=50, desc="hilera de atriles")
Zi.ancla("VFX_Eco_Anillos", (DX, 0.9, DZ), desc="ondas del eco")
Zi.ancla("VFX_Polvo_Eco", (0, 9.0, -HZ/2), desc="motas flotando en silencio")
Zi.ancla("VFX_Silencio_Final", (DX, 6.0, DZ), desc="escena del silencio (Final B)")
Zi.extra["atriles"] = AT
Zi.extra["abre"] = "zona_camara_eco"
Zi.extra["campana"] = dict(rol="campana", pivote=[DX, 11.9, DZ], balanceo=4.0)
Zi.extra["murales"] = [dict(n=n, pared="izq" if sx < 0 else "der", z=z) for sx, z, n in ANC_M] + [dict(n=7, pared="fondo", z=-HZ, flag="finalb")]
Zi.guardar(["-- Marco LOCAL: origen = umbral de entrada (y = 0), la sala se extiende hacia -Z; encaja en 'Pasillo_Eco_Fin' del Foso. Se abre con desbloqueados.zona_camara_eco (Página «plano»).",
            "-- lista paginas n=1..10 (Atril n); flag finalb = StoryData.finalB: mural 7, campana dorada con badajo, auras de los murales, estrellas. rol campana = animable (balanceo)."])
