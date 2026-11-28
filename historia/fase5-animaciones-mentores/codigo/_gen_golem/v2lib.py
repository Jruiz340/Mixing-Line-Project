# Golems v2: utilidades para cuerpos a medida (cada golem tiene su propia silueta, no hay arquetipo compartido).
import math, random
import numpy as np
from comun import Modelo, R, euler
import vestidos as V

G = {}
def golem(num, nombre, nombre_es, bioma, arq, silueta, personalidad, rasgo, P):
    """arq: bipedo | anciano | agachado | cuadrupedo | flotante | cuatro_brazos (decide cómo se adaptan los clips).
    P: parámetros de animación por personalidad (ver clips_golem.py)."""
    def deco(fn):
        G[nombre] = dict(num=num, nombre=nombre, nombre_es=nombre_es, bioma=bioma, arq=arq, silueta=silueta,
                         personalidad=personalidad, rasgo=rasgo, P=P, fn=fn); return fn
    return deco

def nuevo(nombre):
    random.seed(sum(map(ord, nombre))); return Modelo(nombre, G[nombre]["nombre_es"])

def pivotes(M, piv, par=None):
    base = {"body": "Raiz", "legL": "body", "legR": "body", "armL": "body", "armR": "body", "head": "body",
            "arm2L": "body", "arm2R": "body"}
    base.update(par or {})
    for k, v in piv.items():
        M.piv[k] = [round(float(x), 3) for x in v]; M.par[k] = base[k]

def sim(M, n, size, c, col, g, mat="Plastic", r=(0, 0, 0), **e):
    """pieza simétrica: n_L en -x (grupo gL) y n_R en +x (grupo gR) si g termina en '*'; r se espeja en y/z."""
    for L, k in (("L", -1), ("R", 1)):
        gg = g[:-1] + L if g.endswith("*") else g
        M.b(f"{n}_{L}", size, (c[0]*k, c[1], c[2]), col, gg, mat, r=(r[0], r[1]*k, r[2]*k), **e)

def ojos(M, g, y, zf, estilo, col, cuenca="#2A2420", piedra="#6E6A64", sep=0.36, esc=1.0, x0=0.0):
    """estilos: gema, dormilon, enojado, curioso, timido, uno, visera, sabio, saltones(alto=y es la cara superior), feliz."""
    e = esc
    if estilo == "visera":
        M.b("cuenca_visera", ((2*sep + 0.55)*e, 0.32*e, 0.08), (x0, y, zf - 0.005), cuenca, g)
        M.b("ojo_L", ((2*sep + 0.4)*e, 0.13*e, 0.06), (x0, y, zf - 0.035), col, g, "Neon"); return
    if estilo == "uno":
        M.b("cuenca_C", (0.62*e, 0.62*e, 0.08), (x0, y, zf - 0.005), cuenca, g)
        M.b("ojo_L", (0.4*e, 0.4*e, 0.06), (x0, y, zf - 0.035), col, g, "Neon")
        M.b("pupila", (0.14*e, 0.2*e, 0.03), (x0, y - 0.02*e, zf - 0.07), cuenca, g)
        M.b("parpado", (0.66*e, 0.14*e, 0.12), (x0, y + 0.27*e, zf - 0.04), piedra, g); return
    for L, s in (("L", -1), ("R", 1)):
        x = x0 + sep*s*e
        if estilo == "curioso":
            M.b(f"cuenca_{L}", (0.46*e, 0.46*e, 0.08), (x, y, zf - 0.005), cuenca, g)
            M.b(f"ojo_{L}", (0.32*e, 0.32*e, 0.06), (x, y, zf - 0.035), col, g, "Neon")
            M.b(f"pupila_{L}", (0.12*e, 0.14*e, 0.03), (x + 0.04*s*e, y + 0.03*e, zf - 0.07), cuenca, g)
        elif estilo == "saltones":       # ojos en torretas sobre la cabeza (rana)
            M.b(f"torreta_{L}", (0.5*e, 0.36*e, 0.5*e), (x, y + 0.16*e, zf + 0.25*e), piedra, g)
            M.b(f"cuenca_{L}", (0.36*e, 0.3*e, 0.08), (x, y + 0.2*e, zf - 0.005), cuenca, g)
            M.b(f"ojo_{L}", (0.24*e, 0.2*e, 0.06), (x, y + 0.2*e, zf - 0.035), col, g, "Neon")
        else:
            ow, oh = {"gema": (0.26, 0.17), "dormilon": (0.28, 0.1), "enojado": (0.26, 0.14), "timido": (0.18, 0.16),
                      "sabio": (0.3, 0.07), "feliz": (0.28, 0.12), "rendija": (0.3, 0.08), "chico": (0.18, 0.13)}[estilo]
            M.b(f"cuenca_{L}", ((ow + 0.16)*e, (oh + 0.13)*e, 0.08), (x, y, zf - 0.005), cuenca, g)
            M.b(f"ojo_{L}", (ow*e, oh*e, 0.06), (x, y, zf - 0.035), col, g, "Neon")
            if estilo == "dormilon":   # párpado pesado
                M.b(f"parpado_{L}", ((ow + 0.22)*e, 0.16*e, 0.12), (x, y + 0.1*e, zf - 0.05), piedra, g, r=(0, 0, -6*s))
            if estilo == "enojado":    # cejas en V
                M.b(f"ceja_{L}", (0.52*e, 0.16*e, 0.2), (x - 0.02*s*e, y + 0.2*e, zf - 0.07), piedra, g, r=(0, 0, 22*s))
            if estilo == "timido":     # cejas preocupadas hacia arriba
                M.b(f"ceja_{L}", (0.36*e, 0.09*e, 0.12), (x + 0.02*s*e, y + 0.2*e, zf - 0.05), piedra, g, r=(0, 0, -18*s))
            if estilo == "sabio":      # cejas largas caídas
                M.b(f"ceja_{L}", (0.56*e, 0.14*e, 0.22), (x + 0.08*s*e, y + 0.13*e, zf - 0.07), "#D9D4CA", g, r=(0, 0, -14*s))
            if estilo == "feliz":      # mejillas arriba
                M.b(f"mejilla_{L}", (0.36*e, 0.08*e, 0.1), (x, y - 0.12*e, zf - 0.04), piedra, g, r=(0, 0, 10*s))

def boca(M, g, y, zf, w=0.5, col="#2A2420", tipo="recta"):
    if tipo == "recta": M.b("boca", (w, 0.07, 0.05), (0, y, zf - 0.02), col, g)
    elif tipo == "sonrisa":
        M.b("boca", (w*0.6, 0.07, 0.05), (0, y, zf - 0.02), col, g)
        for L, s in (("L", -1), ("R", 1)): M.b(f"comisura_{L}", (w*0.25, 0.07, 0.05), (s*w*0.38, y + 0.05, zf - 0.02), col, g, r=(0, 0, 25*s))
    elif tipo == "puchero":
        M.b("boca", (w*0.6, 0.07, 0.05), (0, y, zf - 0.02), col, g)
        for L, s in (("L", -1), ("R", 1)): M.b(f"comisura_{L}", (w*0.25, 0.07, 0.05), (s*w*0.38, y - 0.05, zf - 0.02), col, g, r=(0, 0, -25*s))
    elif tipo == "o": M.b("boca", (w*0.4, w*0.4, 0.05), (0, y, zf - 0.02), col, g)

def tierra(M, n, size, c, col, g, mat="Grass", r=(0, 0, 0)):
    return M.b(n, size, c, col, g, mat, r)

def barra(M, n, p0, p1, grosor, col, g, mat="Plastic", prof=None):
    """caja orientada de p0 a p1 (para ramas, raíces, brazos en ángulo)."""
    p0, p1 = np.array(p0, float), np.array(p1, float); c = (p0 + p1)/2; d = p1 - p0; L = np.linalg.norm(d)
    y = d/L; xax = np.cross((0, 0, 1) if abs(y[2]) < 0.9 else (1, 0, 0), y); xax /= np.linalg.norm(xax); zax = np.cross(xax, y)
    return M.b(n, (grosor, L, prof or grosor), tuple(c), col, g, mat, r=euler(np.column_stack((xax, y, zax))))

def estratos(M, pre, g, x, y0, y1, z, w, d, cols, n=None, jit=0.12, semilla=0, mat="Plastic"):
    """columna de capas de roca de ancho variable (arenisca, meseta). devuelve lista de (y, w, d)."""
    rnd = random.Random(semilla); n = n or max(2, int(round((y1 - y0)/0.45))); h = (y1 - y0)/n; out = []
    for k in range(n):
        ww = w*(1 + rnd.uniform(-jit, jit)); dd = d*(1 + rnd.uniform(-jit*0.6, jit*0.6)); y = y0 + h*(k + 0.5)
        M.b(f"{pre}{k+1}", (ww, h + 0.01, dd), (x + rnd.uniform(-0.05, 0.05), y, z + rnd.uniform(-0.04, 0.04)), cols[k % len(cols)], g, mat)
        out.append((y, ww, dd))
    return out
