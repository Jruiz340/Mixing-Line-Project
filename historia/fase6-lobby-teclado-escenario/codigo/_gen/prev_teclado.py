import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fotos import *
from teclado import TECLAS, ANCLA_GOLEM, RF
Z = cargar("zona_teclado")
SAL = f"{RAIZ}/render/teclado"
def suelo(): return [dict(name="env_suelo", shape="Block", size=[400, 0.2, 400], center=[0, -0.12, 0], rot=[0, 0, 0], color="#6B6258", material="Slate")]
def luces(fz=1.0):
    return [dict(tipo="area", pos=[-60, 90, 120], obj=[0, 2, 0], energia=2.4e5*fz, color="#FFE6C4", tam=60),
            dict(tipo="area", pos=[90, 50, 80], obj=[0, 4, 10], energia=7e4*fz, color="#FFD8B0", tam=50),
            dict(tipo="area", pos=[0, 70, -90], obj=[0, 4, 0], energia=9e4*fz, color="#FFD2A0", tam=60)]
def escena(lit=9, oro=(), golems=True, vivos=0, extra=(), teclas=None, hundidas=(), solo_golems=None):
    if teclas is None: teclas = {n: (2 if n in oro else (1 if n <= lit else 0)) for n in range(1, 26)}
    actos = {a: all(teclas[t[0]] >= 1 for t in TECLAS if t[6] == a) for a in range(1, 6)}
    P = resolver(Z["parts"], teclas=teclas, actos=actos)
    for p in P:
        if p.get("hunde") and p.get("n") in hundidas: p["center"] = [p["center"][0], p["center"][1] - 0.45, p["center"][2]]
    if golems:
        for (n, nv, c, g, m, t, a) in TECLAS:
            if solo_golems is not None and n not in solo_golems: continue
            x, y, zz = ANCLA_GOLEM[c]
            if n in hundidas: y -= 0.45
            P += golem_parts(c, (x, y, zz), (0, y, RF), 4 if n <= vivos else 0)
    return P + suelo() + list(extra), teclas
CAMS = dict(
    heroe=dict(pos=[-26, 22, 86], obj=[0, 4, 8], lente=24, res=[1800, 1000], samples=96),
    frente=dict(pos=[0, 16, 74], obj=[0, 4, 4], lente=20, res=[1800, 900], samples=96),
    claves=dict(pos=[-20, 12.5, 36], obj=[-41, 2.4, 11], lente=32, res=[1600, 1000], samples=96),
    plano=dict(pos=[0, 200, 30], obj=[0, 0, 30], orto=140, res=[1600, 1000], samples=48))
if __name__ == "__main__":
    modo = sys.argv[1] if len(sys.argv) > 1 else "debug"
    cams = []
    if modo == "debug":
        P, _ = escena(lit=9, golems=False)
        cams = [dict(nombre="debug", pos=[-20, 18, 70], obj=[-8, 2, 5], lente=28, res=[1100, 700], samples=24),
                dict(nombre="debug_plano", pos=[0, 200, 30], obj=[0, 0, 30], orto=150, res=[1000, 700], samples=16)]
    if modo == "prueba":
        P, _ = escena(lit=9, vivos=9)
        cams = [dict(nombre="prueba", pos=[-34, 20, 92], obj=[-4, 5, 10], lente=26, res=[1300, 800], samples=32)]
    if modo in CAMS:
        cam = CAMS[modo]
        if modo == "heroe": P, _ = escena(lit=9, oro=(1, 2, 3), vivos=9, hundidas=(7,))
        if modo == "frente": P, _ = escena(lit=14, oro=tuple(range(1, 6)), vivos=14)
        if modo == "claves":
            tk = {n: 0 for n in range(1, 26)}; tk.update({3: 1, 4: 1, 5: 2, 6: 1, 7: 1})
            P, _ = escena(teclas=tk, vivos=7, hundidas=(6,), solo_golems=(3, 4, 5, 6, 7))
        if modo == "plano": P, _ = escena(lit=9, golems=False)
        cams = [dict(cam, nombre="teclado_" + modo)]
    E = dict(parts=P, luces=luces() + luces_zona(P), camaras=cams, cielo=CIELO_DIA, fondo="#8A8478", fondo_fuerza=1.0, neon=4.0, exposicion=0.0, samples=64)
    render("teclado_" + modo, E, SAL)
