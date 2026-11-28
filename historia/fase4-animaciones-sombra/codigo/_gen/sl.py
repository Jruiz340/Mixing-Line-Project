# Utilidades de los personajes de la sombra (sobre comun.py/v2lib.py). Ejes Roblox: X der, Y arriba, mira a -Z.
import math, random
import numpy as np
from comun import Modelo, R, euler
from v2lib import G, golem, nuevo, pivotes, sim, ojos, boca, barra, estratos
FELT_N, FELT_C, FELT_O = "#7A746E", "#8E8882", "#5E5953"      # fieltro gris ceniza (base, claro, oscuro)
LATON, LATON_O, LATON_C = "#8E7447", "#6E5836", "#A88A57"
VINO, VINO_O, VINO_C = "#4F2B35", "#3A1F27", "#6A3A46"
CREMA = "#E9DFC8"; LUZ = "#F2E6CF"; HILO = "#3A2F2A"

def aro(M, pre, g, y, r_x, r_z, n, size, col, mat="Fabric", tilt=0.0, escala_w=1.0, yaw0=0.0, cols=None, jit=0.0, semilla=0, dx=0, dz=0, tw=None, skip=()):
    """anillo de n paneles verticales (cono/campana). size=(ancho tangencial, alto, grosor). tilt: inclinación hacia afuera (grados).
    r_x, r_z: radios elípticos. Devuelve lista de centros."""
    rnd = random.Random(semilla); out = []
    for i in range(n):
        if i in skip: continue
        th = yaw0 + 360.0*i/n
        a = math.radians(th)
        # el frente es -Z: th=0 -> -Z
        x = r_x*math.sin(a) + dx; z = -r_z*math.cos(a) + dz
        w, h, d = size
        w2 = w*(1 + rnd.uniform(-jit, jit)); h2 = h*(1 + rnd.uniform(-jit, jit)*0.6)
        Rm = R(0, -th, 0) @ R(tilt, 0, 0)       # R(0,-th,0): el panel mira hacia afuera; tilt inclina la parte alta hacia adentro (cono)
        c = cols[i % len(cols)] if cols else col
        M.b(f"{pre}{i+1}", (w2, h2, d), (x, y + rnd.uniform(-jit, jit)*0.1, z), c, g, mat, r=euler(Rm)); out.append((x, y, z))
    return out

def costura(M, pre, g, p0, p1, col=HILO, n=6, tam=(0.05, 0.16, 0.04), mat="Plastic", r=(0, 0, 0)):
    p0, p1 = np.array(p0, float), np.array(p1, float)
    for i in range(n):
        t = (i + 0.5)/n; c = p0 + (p1 - p0)*t
        M.b(f"{pre}{i+1}", tam, tuple(c), col, g, mat, r=r)

def boton(M, pre, g, c, r=0.3, col=LATON, hueco="#2A2018", z_dir=-1, mat="Metal", agujeros=4):
    """botón de latón cosido (disco ~octógono con 4 agujeros) mirando a -Z (z_dir=-1)."""
    x, y, z = c
    M.b(f"{pre}_a", (r*2, r*0.9, 0.12), (x, y, z), col, g, mat); M.b(f"{pre}_b", (r*0.9, r*2, 0.12), (x, y, z), col, g, mat)
    M.b(f"{pre}_c", (r*1.55, r*1.55, 0.14), (x, y, z + 0.01*z_dir*-1), col, g, mat, r=(0, 0, 45))
    M.b(f"{pre}_r", (r*1.2, r*1.2, 0.05), (x, y, z + 0.07*z_dir), LATON_C, g, mat, r=(0, 0, 45))
    if agujeros == 4:
        for i, (dx, dy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
            M.b(f"{pre}_h{i+1}", (r*0.22, r*0.22, 0.04), (x + dx*r*0.3, y + dy*r*0.3, z + 0.1*z_dir), hueco, g)
    elif agujeros == 2:
        for i, dx in enumerate((-1, 1)): M.b(f"{pre}_h{i+1}", (r*0.22, r*0.22, 0.04), (x + dx*r*0.3, y, z + 0.1*z_dir), hueco, g)
    if agujeros:
        costura(M, f"{pre}_hilo", g, (x - r*0.35, y - r*0.35, z + 0.115*z_dir), (x + r*0.35, y + r*0.35, z + 0.115*z_dir), HILO, n=3, tam=(r*0.2, r*0.06, 0.03), r=(0, 0, 45))

def disco(M, pre, g, c, d=1.2, grosor=0.22, col=FELT_C, col2=FELT_O, eje="y", mat="Fabric"):
    """disco de fieltro (octógono por 3 cajas giradas 45°); eje 'y' = plano horizontal, 'z' = plano vertical que mira a -Z, 'x' = lateral."""
    x, y, z = c
    if eje == "y": dims = [(d, grosor, d*0.42, 0), (d*0.42, grosor, d, 0), (d*0.8, grosor, d*0.8, 45)]
    elif eje == "z": dims = [(d, d*0.42, grosor, 0), (d*0.42, d, grosor, 0), (d*0.8, d*0.8, grosor, 45)]
    else: dims = [(grosor, d, d*0.42, 0), (grosor, d*0.42, d, 0), (grosor, d*0.8, d*0.8, 45)]
    for i, (a, b, cc, rr) in enumerate(dims):
        rot = {"y": (0, rr, 0), "z": (0, 0, rr), "x": (rr, 0, 0)}[eje]
        k = 1.0 - 0.1*i                       # grosores distintos: evita caras coplanares (z-fighting)
        if eje == "y": b *= k
        elif eje == "z": cc *= k
        else: a *= k
        M.b(f"{pre}_{i+1}", (a, b, cc), (x, y, z), (col, col, col2)[i], g, mat, r=rot)

def ojitos(M, g, y, z, sep=0.5, col=LUZ, r=0.17, cuenca="#2A2420", hueco=0.5, cansado=True, dx=0.0):
    """dos puntos de luz pequeños y cansados (ojo_L/ojo_R, Neon) con cuenca oscura y párpado caído."""
    M.b("cuenca_visor", (sep*2 + hueco + 0.1, hueco, 0.1), (dx, y, z + 0.0), cuenca, g)
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"ojo_{L}", (r*2, r*1.5, 0.07), (dx + sep*s, y - 0.02, z - 0.07), col, g, "Neon")
        if cansado:
            M.b(f"parpado_{L}", (r*2.7, r*0.9, 0.09), (dx + sep*s, y + r*0.55, z - 0.08), FELT_O, g, "Fabric", r=(0, 0, -8*s))

def remiendo(M, pre, g, c, w=0.6, h=0.5, col="#6A6560", borde=HILO, r=(0, 0, 0), z_dir=-1):
    x, y, z = c
    M.b(f"{pre}", (w, h, 0.06), (x, y, z), col, g, "Fabric", r=r)
    costura(M, f"{pre}_pt1", g, (x - w/2, y + h/2, z + 0.03*z_dir), (x + w/2, y + h/2, z + 0.03*z_dir), borde, n=4, tam=(0.07, 0.04, 0.03))
    costura(M, f"{pre}_pt2", g, (x - w/2, y - h/2, z + 0.03*z_dir), (x + w/2, y - h/2, z + 0.03*z_dir), borde, n=4, tam=(0.07, 0.04, 0.03))
