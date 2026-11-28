# Clips de los golems: un arquetipo "golem pesado" escalado a la geometría de cada uno (mismo formato que AnimalAnimator).
# Uso: python3 clips_golem.py [nombre ...]  -> roblox/Clips/golem_<nombre>.lua
import sys, json, math, os, glob
sys.path.insert(0, "/workspace/mixing-line-v4/animaciones/pack/_gen")
import numpy as np
import anim_core
from anim_core import Clip, Especie, evaluar
RAIZ = "/workspace/mixing-line-v4/golems"; SALIDA = "/workspace/mixing-line-v5/animaciones-mentores"
GRUPOS = ["body", "head", "armL", "armR", "arm2L", "arm2R", "legL", "legR", "crit1", "crit2", "crit3", "crit4"]
anim_core.ORDEN[:] = list(dict.fromkeys(anim_core.ORDEN + ["hair", "bugHair", "bug1", "bug2", "bug3"] + GRUPOS + ["bugSide"]))
_init = anim_core.Especie.__init__
def _ini(self, n):
    if n.startswith("golem_"):
        d = json.load(open(f"{RAIZ}/modelo/{n}.json")); self.n, self.d = n, d
        self.piv = {g: np.array(v, float) for g, v in d["pivots"].items()}
        self.padre = d["parents"]; self.grupos = set(self.piv); self.parts = d["parts"]
        self.H, self.L, self.W = d["totalSize"][1], d["totalSize"][2], d["totalSize"][0]
        self.U = float(self.piv["body"][1]); self.legs = []
        self.caja = {}
        for g in self.grupos:
            pts = np.vstack([self._esq(p) for p in self.parts if p["group"] == g]); self.caja[g] = (pts.min(0), pts.max(0))
    else: _init(self, n)
anim_core.Especie.__init__ = _ini

CUERPO = ["body", "head", "armL", "armR", "arm2L", "arm2R", "legL", "legR"]
IDLES = ["idle_mirar", "idle_criaturas", "idle_estirar", "idle_sacudir"]

def geometria(sp):
    d = sp.d; P = sp.piv
    hip = P["legL"][1]
    mano = sp.caja["armR"][0][1]                       # punto más bajo del brazo
    la = P["armR"][1] - mano                           # largo del brazo
    arq = d.get("arquetipo", "corpulento")
    T = (max(sp.H, 5.5)/7.0)**0.5 * (1.18 if arq == "anciano" else 1.0)   # más grande -> más lento
    T *= (d.get("animacion") or {}).get("tempo", 1.0)                      # v2: ritmo propio de cada personalidad
    return dict(hip=hip, la=la, H=sp.H, T=T, arq=arq, cuatro="arm2L" in P, agach=(arq == "agachado"), anciano=(arq == "anciano"),
                bajo=(hip < 1.7))

def construir_clips(nombre):
    sp = Especie("golem_" + nombre); G = geometria(sp); T = G["T"]; C = {}
    def clip(n, dur, bucle=True, capa="base", **meta):
        c = Clip(n, dur*T, bucle, capa, **meta); C[n] = c; return c
    def K(c, g, ch, pares, e="Sine.InOut"):
        if g in sp.grupos: c.keys(g, ch, pares, e)
    def O(c, g, ch, *a, **k):
        if g in sp.grupos: c.osc(g, ch, *a, **k)
    s = G["H"]/7.0                                       # escala de desplazamientos
    brazos = [("armL", -1), ("armR", 1)] + ([("arm2L", -1), ("arm2R", 1)] if G["cuatro"] else [])
    baston = G["anciano"]

    # ---------------- idle: respiración lenta y pesada, asentamiento, brazos colgando con retraso
    c = clip("idle", 4.0)
    O(c, "body", "py", 0.035*s, 1, 0.0); O(c, "body", "py", 0.008*s, 2, 0.12)      # respira + pequeño asentamiento
    O(c, "body", "rx", 0.8, 1, 0.05); O(c, "body", "rz", 0.7, 1, 0.3)
    O(c, "head", "ry", 5, 1, 0.2); O(c, "head", "rx", 1.4, 2, 0.1); O(c, "head", "rz", 1.2, 1, 0.45)
    for g, k in brazos:
        O(c, g, "rz", 1.6, 1, 0.12 + (0.1 if g.startswith("arm2") else 0), base=2*k); O(c, g, "rx", 1.4, 1, 0.2 + 0.25*(k > 0))
    for g in ("legL", "legR"): O(c, g, "rx", 0.6, 1, 0.05)

    # ---------------- caminar pesado / correr (embestida)
    def marcha(n, dur, A, brazo, baja, lean, rodar):
        c = clip(n, dur, velocidad=round(4*G["hip"]*math.sin(math.radians(A))/(dur*T), 3))
        K(c, "legL", "rx", [(0, A), (0.5, -A)]); K(c, "legR", "rx", [(0, -A), (0.5, A)])
        for g, k in brazos:
            fase = 0.06 if not g.startswith("arm2") else 0.12              # retraso: overlap
            sgn = -1 if k < 0 else 1
            amp = brazo*(1.25 if G["agach"] else 1.0)
            ini = sgn*amp if not G["agach"] else -sgn*amp
            K(c, g, "rx", [(fase, ini + lean*0.5), (fase + 0.5, -ini + lean*0.5)])
            K(c, g, "rz", [(0, 4*k), (1, 4*k)])
        # contacto pesado: el cuerpo cae en cada pisada (2 por ciclo) y rueda sobre el pie apoyado
        K(c, "body", "py", [(0, -baja), (0.12, -baja*1.25, "Quad.Out"), (0.32, 0.0), (0.5, -baja), (0.62, -baja*1.25, "Quad.Out"), (0.82, 0.0)])
        O(c, "body", "rz", rodar, 1, 0.0); O(c, "body", "ry", A*0.18, 1, 0.25)
        if lean: K(c, "body", "rx", [(0, -lean), (1, -lean)])
        O(c, "head", "rz", -rodar*0.8, 1, 0.06); O(c, "head", "ry", -A*0.12, 1, 0.25); O(c, "head", "rx", 1.5, 2, 0.15)
        return c
    A = 20 if not G["bajo"] else 26
    marcha("caminar", 1.35, A, 13, 0.06*s + G["hip"]*(1 - math.cos(math.radians(A))), 2 if not G["agach"] else 5, 3.5)
    marcha("correr", 0.8, A + 12, 28, 0.12*s + G["hip"]*(1 - math.cos(math.radians(A + 12))), 12, 5)

    for n, sg in (("girar_izq", 1), ("girar_der", -1)):
        c = clip(n, 0.9, giro=90*sg)
        K(c, "legL", "rx", [(0, 0), (0.25, 14), (0.5, 0)]); K(c, "legR", "rx", [(0.5, 0), (0.75, 14), (1.0, 0)])
        K(c, "body", "py", [(0, 0), (0.15, -0.06*s), (0.3, 0), (0.65, -0.06*s), (0.8, 0)])
        O(c, "body", "rz", 2.5, 1, 0.0); K(c, "head", "ry", [(0, 0), (0.2, 16*sg), (0.7, 8*sg), (1, 0)])   # la cabeza se adelanta al giro

    # ---------------- saludar (anticipación + ola de 3 + asentamiento)
    c = clip("saludar", 2.6, False, "accion")
    K(c, "body", "py", [(0, 0), (0.08, -0.08*s), (0.2, 0.04*s, "Quad.Out"), (0.3, 0), (1, 0)])
    if baston:
        K(c, "armL", "rz", [(0, 0), (0.08, 8), (0.2, -132, "Back.Out"), (0.32, -110), (0.44, -132), (0.56, -110), (0.68, -130), (1.0, 0)])
        K(c, "armL", "rx", [(0, 0), (0.2, 14), (0.8, 14), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.2, 8), (0.8, 8), (1, 0)])
    else:
        K(c, "armR", "rz", [(0, 0), (0.08, -8), (0.2, 132, "Back.Out"), (0.32, 110), (0.44, 132), (0.56, 110), (0.68, 130), (1.0, 0)])
        K(c, "armR", "rx", [(0, 0), (0.2, 14), (0.8, 14), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.2, -8), (0.8, -8), (1, 0)])
        K(c, "arm2R", "rz", [(0, 0), (0.24, 60, "Back.Out"), (0.4, 45), (0.56, 60), (0.72, 45), (1.0, 0)])
    K(c, "head", "rx", [(0, 0), (0.2, 6), (0.85, 6), (1, 0)]); K(c, "body", "rz", [(0, 0), (0.2, 2.5*(1 if baston else -1)), (0.8, 2.5*(1 if baston else -1)), (1, 0)])

    # ---------------- hablar (bucle para la historia) + gesto de explicar
    c = clip("hablar", 2.8, True, "accion")
    O(c, "head", "rx", 2.5, 4, 0.0); O(c, "head", "ry", 5, 1, 0.1); O(c, "head", "rz", 2, 2, 0.3)
    O(c, "body", "ry", 3, 1, 0.15); O(c, "body", "py", 0.015*s, 2, 0.0)
    g1 = "armL" if baston else "armR"; k1 = -1 if baston else 1
    K(c, g1, "rx", [(0, 28), (0.25, 40), (0.5, 22), (0.75, 36)]); K(c, g1, "rz", [(0, 10*k1), (0.3, 20*k1), (0.6, 8*k1), (0.85, 16*k1)])
    if not baston: O(c, "armL", "rx", 6, 1, 0.4, base=8)
    O(c, "arm2L", "rx", 8, 2, 0.2, base=10); O(c, "arm2R", "rx", 8, 2, 0.45, base=14)
    c = clip("explicar", 2.4, False, "accion")
    for g, k in brazos[:2]:
        if baston and g == "armR": continue
        K(c, g, "rx", [(0, 0), (0.18, 45, "Back.Out"), (0.45, 40), (0.6, 50), (0.85, 40), (1, 0)])
        K(c, g, "rz", [(0, 0), (0.18, 6*k), (0.45, 30*k, "Sine.Out"), (0.85, 30*k), (1, 0)])        # abre las manos: "así de grande"
    K(c, "head", "rx", [(0, 0), (0.2, 5), (0.5, -4), (0.7, 3), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.2, -3), (0.85, -3), (1, 0)])

    # ---------------- emociones
    c = clip("feliz", 1.8, False, "accion")
    K(c, "body", "py", [(0, 0), (0.14, -0.2*s), (0.34, 0.28*s, "Quad.Out"), (0.52, 0, "Quad.In"), (0.6, -0.14*s, "Quad.Out"), (0.75, 0.02*s), (1, 0)])
    for g, k in brazos:
        if baston and g == "armR": continue
        hi = 140 if not g.startswith("arm2") else 70
        K(c, g, "rz", [(0, 0), (0.14, 10*k), (0.34, hi*k, "Back.Out"), (0.62, (hi - 25)*k), (0.72, (hi - 10)*k), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.14, -6), (0.34, 12), (0.6, -4), (1, 0)])
    K(c, "legL", "rx", [(0, 0), (0.3, 0), (0.42, 10), (0.55, 0)]); K(c, "legR", "rx", [(0, 0), (0.34, 0), (0.46, -8), (0.55, 0)])

    c = clip("enojado", 2.4, False, "accion")
    K(c, "body", "rx", [(0, 0), (0.15, 4), (0.32, -12, "Quad.In"), (0.8, -10), (1, 0)])
    K(c, "body", "py", [(0, 0), (0.15, 0.05*s), (0.32, -0.16*s, "Quad.In"), (0.38, -0.1*s), (0.44, -0.15*s), (0.8, -0.12*s), (1, 0)])
    for g, k in brazos:
        if baston and g == "armR": continue
        K(c, g, "rx", [(0, 0), (0.15, -25), (0.32, 35, "Quad.In"), (0.4, 28), (0.8, 30), (1, 0)])    # golpe de puños al frente
        K(c, g, "rz", [(0, 0), (0.15, 18*k), (0.32, -6*k), (0.8, -6*k), (1, 0)])
    K(c, "legR", "rx", [(0, 0), (0.12, 18), (0.3, -2, "Quad.In"), (0.36, 0)])                       # pisotón
    K(c, "head", "rx", [(0, 0), (0.32, -10), (0.5, -8), (0.8, -10), (1, 0)])
    K(c, "head", "ry", [(0.4, 0), (0.48, 8), (0.56, -8), (0.64, 6), (0.72, 0)])

    c = clip("triste", 3.4, False, "accion")
    K(c, "body", "rx", [(0, 0), (0.25, -9), (0.8, -9), (1, 0)]); K(c, "body", "py", [(0, 0), (0.25, -0.1*s), (0.45, -0.05*s), (0.6, -0.12*s), (0.8, -0.1*s), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.25, -22), (0.8, -22), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.3, 6), (0.8, 6), (1, 0)])
    for g, k in brazos:
        K(c, g, "rx", [(0, 0), (0.3, 10), (0.8, 10), (1, 0)]); K(c, g, "rz", [(0, 0), (0.3, -4*k), (0.8, -4*k), (1, 0)])

    c = clip("reir", 2.2, False, "accion")
    K(c, "head", "rx", [(0, 0), (0.12, 14, "Back.Out"), (0.8, 10), (1, 0)])
    O(c, "body", "py", 0.05*s, 7, 0.0, desde=0.1, hasta=0.85); O(c, "head", "rz", 3, 4, 0.1, desde=0.1, hasta=0.85)
    K(c, "body", "rx", [(0, 0), (0.12, 4), (0.85, 4), (1, 0)])
    if not baston:
        K(c, "armR", "rx", [(0, 0), (0.15, 34), (0.85, 34), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.15, -14), (0.85, -14), (1, 0)])   # mano a la barriga
    K(c, "armL", "rz", [(0, 0), (0.15, -12), (0.85, -12), (1, 0)]); O(c, "armL", "rx", 4, 7, 0.0, desde=0.1, hasta=0.85)

    # ---------------- gestos cortos
    c = clip("senalar", 2.4, False, "accion")
    gs, ks = ("armL", -1) if baston else ("armR", 1)
    K(c, gs, "rx", [(0, 0), (0.1, -12), (0.24, 88, "Back.Out"), (0.78, 86), (1, 0)]); K(c, gs, "rz", [(0, 0), (0.24, 6*ks), (0.78, 6*ks), (1, 0)])
    K(c, "head", "ry", [(0, 0), (0.18, -10*ks), (0.78, -10*ks), (1, 0)]); K(c, "body", "ry", [(0, 0), (0.2, -6*ks), (0.78, -6*ks), (1, 0)])
    K(c, "body", "rx", [(0, 0), (0.24, -4), (0.78, -4), (1, 0)])
    c = clip("asentir", 1.3, False, "accion")
    K(c, "head", "rx", [(0, 0), (0.18, -14), (0.38, 3), (0.58, -11), (0.78, 1), (1, 0)]); K(c, "body", "py", [(0, 0), (0.18, -0.02*s), (0.58, -0.02*s), (1, 0)])
    c = clip("negar", 1.5, False, "accion")
    K(c, "head", "ry", [(0, 0), (0.15, 18), (0.35, -18), (0.55, 15), (0.75, -10), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.15, -4), (0.85, -4), (1, 0)])
    K(c, "body", "ry", [(0, 0), (0.17, 3), (0.37, -3), (0.57, 2), (0.8, 0)])

    # ---------------- idles variados
    c = clip("idle_mirar", 4.5, False, "accion")
    K(c, "head", "ry", [(0, 0), (0.18, 32), (0.42, 32), (0.6, -28), (0.82, -28), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.18, 5), (0.6, 2), (1, 0)])
    K(c, "body", "ry", [(0, 0), (0.22, 8), (0.42, 8), (0.64, -7), (0.82, -7), (1, 0)])
    K(c, "body", "py", [(0.55, 0), (0.6, -0.03*s), (0.66, 0)])
    c = clip("idle_criaturas", 5.0, False, "accion")             # mira a sus criaturas y las invita a posarse en la mano
    gm, km = ("armL", -1)
    K(c, gm, "rx", [(0, 0), (0.2, 62, "Back.Out"), (0.8, 62), (1, 0)]); K(c, gm, "rz", [(0, 0), (0.2, -18), (0.8, -18), (1, 0)])
    K(c, "head", "ry", [(0, 0), (0.12, 25), (0.3, 12), (0.8, 12), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.12, 10), (0.3, -12), (0.8, -12), (1, 0)])
    K(c, "head", "rz", [(0.4, 0), (0.48, 6), (0.58, -3), (0.66, 4), (0.75, 0)])
    c = clip("idle_estirar", 4.0, False, "accion")             # cruje el cuello y rueda los hombros
    K(c, "head", "rz", [(0, 0), (0.15, 24, "Quad.Out"), (0.22, 26), (0.3, -24, "Quad.InOut"), (0.38, -26), (0.5, 0)])
    K(c, "head", "rx", [(0.5, 0), (0.6, 12), (0.7, 0)])
    K(c, "body", "py", [(0.18, 0), (0.21, -0.03*s), (0.24, 0), (0.34, 0), (0.37, -0.03*s), (0.4, 0)])   # "crac"
    for g, k in brazos[:2]:
        K(c, g, "rz", [(0.5, 0), (0.62, 14*k), (0.75, 4*k), (0.88, 14*k), (1, 0)]); K(c, g, "rx", [(0.5, 0), (0.62, -14), (0.75, 14), (0.88, -10), (1, 0)])
    K(c, "body", "rx", [(0.5, 0), (0.62, 4), (0.75, -3), (0.88, 3), (1, 0)])
    c = clip("idle_sacudir", 3.2, False, "accion")             # se sacude el bioma del hombro (tierra, nieve, arena…)
    gb = "armL" if baston else "armR"; kb = -1 if baston else 1
    K(c, gb, "rx", [(0, 0), (0.15, 70, "Back.Out"), (0.75, 70), (1, 0)]); K(c, gb, "rz", [(0, 0), (0.15, -40*kb), (0.75, -40*kb), (1, 0)])
    K(c, gb, "ry", [(0.15, 0), (0.25, 18*kb), (0.35, -12*kb), (0.45, 18*kb), (0.55, -12*kb), (0.65, 10*kb), (0.75, 0)])
    K(c, "head", "ry", [(0, 0), (0.15, -22*kb), (0.75, -22*kb), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.15, -10), (0.75, -10), (1, 0)])
    K(c, "body", "rz", [(0.75, 0), (0.8, 3), (0.86, -3), (0.92, 2), (1, 0)])    # sacudida final de todo el cuerpo

    # ---------------- sentarse / sentado / dormir / despertar / levantarse
    bj = -G["hip"]*0.82
    SENT = {"body": [0, 0, 0, 0, bj, 0], "legL": [84, 0, -4, 0, 0, 0], "legR": [84, 0, 4, 0, 0, 0],
            "armL": [24, 0, -10, 0, 0, 0], "armR": [24, 0, 10, 0, 0, 0], "head": [-4, 0, 0, 0, 0, 0]}
    if G["agach"]: SENT["armL"], SENT["armR"] = [-10, 0, -8, 0, 0, 0], [-10, 0, 8, 0, 0, 0]
    c = clip("sentarse", 1.6, False, "accion", siguiente="sentado")
    K(c, "body", "py", [(0, 0), (0.25, -0.12*s), (0.75, bj*1.04, "Quad.In"), (0.85, bj*0.97), (1, bj)])
    for g in ("legL", "legR"): K(c, g, "rx", [(0, 0), (0.3, 18), (0.75, 86, "Quad.Out"), (0.88, 88), (1, 84)])
    K(c, "body", "rx", [(0, 0), (0.4, -10), (0.8, 3), (1, 0)])
    for g, k in brazos[:2]:
        K(c, g, "rx", [(0, 0), (0.4, 36), (1, SENT[g][0])]); K(c, g, "rz", [(0, 0), (0.4, 16*k), (1, SENT[g][2])])
    K(c, "head", "rx", [(0, 0), (0.4, -6), (1, -4)])
    c = clip("sentado", 4.5, True, "accion")
    c.pose(0, SENT); O(c, "body", "py", 0.03*s, 1, 0.0); O(c, "head", "ry", 7, 1, 0.2); O(c, "head", "rx", 2, 2, 0.1)
    c = clip("levantarse_sentado", 1.5, False, "accion")
    K(c, "body", "py", [(0, bj), (0.2, bj*1.04), (0.7, 0.04*s, "Quad.Out"), (1, 0)])
    for g in ("legL", "legR"): K(c, g, "rx", [(0, 84), (0.2, 88), (0.7, 6, "Quad.Out"), (1, 0)])
    K(c, "body", "rx", [(0, 0), (0.3, -12), (0.75, 2), (1, 0)])
    for g, k in brazos[:2]: K(c, g, "rx", [(0, SENT[g][0]), (0.3, 46), (0.8, -6), (1, 0)]); K(c, g, "rz", [(0, SENT[g][2]), (1, 0)])
    DUER = {g: list(v) for g, v in SENT.items()}; DUER["head"] = [-26, 0, 8, 0, 0, 0]; DUER["body"] = [-8, 0, 0, 0, bj*1.02, 0]
    DUER["armL"] = [12, 0, -6, 0, 0, 0]; DUER["armR"] = [12, 0, 6, 0, 0, 0]
    c = clip("dormir", 6.0, True, "accion")                     # sentado y dormido; ver Golem.lua: las criaturas se posan
    c.pose(0, DUER); O(c, "body", "py", 0.05*s, 1, 0.0); O(c, "body", "rx", 1.5, 1, 0.05); O(c, "head", "rx", 2.5, 1, 0.1)
    c = clip("despertar", 3.0, False, "accion")                 # despierta sentado: levanta la cabeza y se estira (luego levantarse_sentado)
    for g in ("body", "head", "armL", "armR", "legL", "legR"):
        if g not in sp.grupos: continue
        for i, ch in enumerate(("rx", "ry", "rz", "px", "py", "pz")):
            a0, a1 = DUER[g][i], SENT[g][i]
            if abs(a0) < 1e-6 and abs(a1) < 1e-6: continue
            if g == "head" and ch == "rx": K(c, g, ch, [(0, a0), (0.15, a0 + 4), (0.3, 10, "Back.Out"), (0.45, 6), (0.75, -6), (1, a1)])
            elif g in ("armL", "armR") and ch == "rz": K(c, g, ch, [(0, a0), (0.25, a0), (0.4, 150*(1 if g == "armR" else -1), "Back.Out"), (0.52, 140*(1 if g == "armR" else -1)), (0.68, a1), (1, a1)])   # estirón
            elif g in ("armL", "armR") and ch == "rx": K(c, g, ch, [(0, a0), (0.25, a0), (0.4, -10), (0.68, a1), (1, a1)])
            else: K(c, g, ch, [(0, a0), (0.4, a0 + (a1 - a0)*0.3), (1, a1)])
    K(c, "head", "rz", [(0, 8), (0.25, 0), (1, 0)])

    # ---------------- bailar (pisotones con groove, 2 tiempos a 110 bpm; AnimalAnimator lo ajusta al BPM)
    c = clip("bailar", 60/110*2/T, True, "accion", bpm=110, tiempos=2)
    K(c, "body", "py", [(0, 0), (0.12, -0.12*s, "Quad.Out"), (0.4, 0.02*s), (0.5, 0), (0.62, -0.12*s, "Quad.Out"), (0.9, 0.02*s)])
    O(c, "body", "rz", 4, 1, 0.0); O(c, "body", "ry", 7, 1, 0.25)
    for g, k in brazos:
        if baston and g == "armR": O(c, g, "rx", 6, 2, 0.1); continue
        alto = 95 if not g.startswith("arm2") else 50
        K(c, g, "rz", [(0, (alto if k > 0 else 20)*k), (0.5, (20 if k > 0 else alto)*k)]); K(c, g, "rx", [(0, 15), (0.5, 30)])
    K(c, "legL", "rx", [(0, 0), (0.1, 14), (0.25, 0)]); K(c, "legR", "rx", [(0.5, 0), (0.6, 14), (0.75, 0)])
    O(c, "head", "rx", 5, 2, 0.05); O(c, "head", "rz", 6, 1, 0.1)

    # ---------------- emerger del suelo / estatua dormida / despertar de estatua
    H = G["H"]
    c = clip("emerger", 3.6, False, "accion")
    K(c, "body", "py", [(0, -H*1.02), (0.12, -H*1.0), (0.2, -H*0.98), (0.5, -H*0.42, "Quad.Out"), (0.62, -H*0.38), (0.82, 0.12*s, "Quad.Out"), (0.9, -0.05*s), (1, 0)])
    O(c, "body", "rz", 3, 6, 0.0, desde=0.0, hasta=0.6)                      # tiembla al abrirse paso
    for g, k in brazos[:2]:
        K(c, g, "rz", [(0, 160*k), (0.45, 150*k), (0.62, 60*k, "Quad.Out"), (0.75, 30*k), (0.88, 0, "Back.Out")])   # empuja con los brazos
        K(c, g, "rx", [(0, 10), (0.62, 30), (0.88, 0)])
    K(c, "head", "rx", [(0, -20), (0.55, -20), (0.7, 12, "Back.Out"), (0.85, 0)]); K(c, "head", "ry", [(0.82, 0), (0.9, 18), (0.96, -12), (1, 0)])
    EST = {"body": [-14, 0, 0, 0, -G["hip"]*0.3, 0], "legL": [26, 0, -6, 0, 0, 0], "legR": [26, 0, 6, 0, 0, 0],
           "armL": [18, 0, 4, 0, 0, 0], "armR": [18, 0, -4, 0, 0, 0], "head": [-30, 0, 0, 0, 0, 0]}
    if G["cuatro"]: EST["arm2L"], EST["arm2R"] = [30, 0, 10, 0, 0, 0], [30, 0, -10, 0, 0, 0]
    c = clip("estatua", 8.0, True, "accion"); c.pose(0, EST)                   # pose inactiva: sin respirar (ver Golem.estatua)
    c = clip("despertar_estatua", 3.2, False, "accion")
    for g, v in EST.items():
        if g not in sp.grupos: continue
        for i, ch in enumerate(("rx", "ry", "rz", "px", "py", "pz")):
            if abs(v[i]) < 1e-6: continue
            K(c, g, ch, [(0, v[i]), (0.3, v[i]), (0.75, -v[i]*0.12, "Quad.Out"), (1, 0)])
    O(c, "body", "rz", 1.5, 8, 0.0, desde=0.05, hasta=0.35)                   # se agrieta y tiembla antes de moverse
    K(c, "head", "ry", [(0.7, 0), (0.8, 14), (0.9, -10), (1, 0)])

    # ---------------- criaturas (ADITIVO, siempre encendido) y criaturas quietas (cuando duerme)
    cr = sp.d.get("criaturas", {})
    c = clip("criaturas", 8.0/T, True, "base", aditivo=True)
    q = clip("criaturas_quietas", 6.0/T, True, "base", aditivo=True)
    for i, (g, info) in enumerate(sorted(cr.items())):
        if g not in sp.grupos: continue
        f0 = 0.17*i
        if info["modo"] == "vuela":
            r = info.get("radio", 0.6); v = 1 + (i % 2)
            O(c, g, "px", r, v, f0); O(c, g, "pz", r, v, f0 + 0.25)              # órbita elíptica alrededor de su sitio
            O(c, g, "py", 0.12, 3 + i, f0)
            K(c, g, "ry", [(0, 0), (1, -360*v)], "Linear")                       # siempre mirando hacia donde vuela
            if info["tipo"] in ("abeja", "mariposa", "polilla", "colibri", "libelula", "murcielago", "copo", "luciernaga"):
                O(c, g, "rz", 9 if info["tipo"] != "copo" else 0, 24, 0.0)       # aleteo / bamboleo
            if info["tipo"] == "copo": K(c, g, "rz", [(0, 0), (1, 360)], "Linear")
            K(q, g, "py", [(0, -0.35)]); O(q, g, "py", 0.03, 1, f0)               # se asientan y apenas flotan
        else:
            tipo = info["tipo"]
            K(c, g, "ry", [(0, 0), (0.18 + 0.05*i, 0), (0.22 + 0.05*i, 30), (0.5, 30), (0.54, -20), (0.8, -20), (0.84, 0)])   # mira alrededor
            if tipo in ("pajaro", "rana", "ardilla", "suricata", "zorrito", "cangrejo", "pinguino", "raton", "grillo", "loro", "cuervo", "gaviota", "aguila"):
                K(c, g, "py", [(0.6, 0), (0.63, 0.18, "Quad.Out"), (0.68, 0, "Quad.In"), (0.71, 0.1, "Quad.Out"), (0.75, 0, "Bounce.Out")])  # saltitos
            if tipo == "rodador":
                O(c, g, "px", 0.6, 1, f0); K(c, g, "rz", [(0, 0), (1, -720)], "Linear")
            if tipo in ("caracol", "lagartija", "escorpion", "garza", "pez"):
                O(c, g, "rx", 4, 2, f0)
            O(q, g, "py", 0.01, 1, f0)
    import personalidad
    personalidad.personalizar(sp, G, C, clip, K, O, s, brazos, baston)
    import despertares
    despertares.agregar(nombre, sp, G, C, clip, K, O, s, brazos, EST)
    return sp, G, C

def suelo(sp, c, modo, n=48):
    c.ordenar(); ts = [i/n for i in range(n + (0 if c.bucle else 1))]; corr = []
    gs = [g for g in CUERPO if g in sp.grupos]
    for t in ts:
        E = sp.esquinas_pose(evaluar(c, t), grupos=gs)
        m = min(v[:, 1].min() for v in E.values()); corr.append(-m if modo == "plantar" else max(0.0, -m))
    if max(abs(v) for v in corr) > 1e-3: c.keys("body", "py", [(t, v, "Linear") for t, v in zip(ts, corr)])

PLANTAR = {"idle", "caminar", "correr", "girar_izq", "girar_der", "bailar", "hablar"}
SIN_SUELO = {"emerger", "criaturas", "criaturas_quietas"}

def escribir(nombre):
    import construir as cons
    sp, G, C = construir_clips(nombre)
    for c in C.values():
        if c.nombre not in SIN_SUELO: suelo(sp, c, "plantar" if (c.nombre in PLANTAR and G["arq"] != "flotante") else "no_hundir")
        c.ordenar()
        for g, chs in c.pistas.items():
            for ch in list(chs):
                chs[ch] = cons.simplificar(chs[ch], es_rot=ch.startswith("r"))
                if all(abs(v) < 1e-4 for _, v, _ in chs[ch]): del chs[ch]
    cons.ARQUETIPO["golem_" + nombre] = "golem_" + G["arq"]
    class CX: ts = 1.0
    ALIAS = {"echarse": "sentado", "dormirse": "dormir", "levantarse": "levantarse_sentado", "embestir": "correr", "gesto": "explicar"}
    todos = dict(C); todos.update({a: C[b] for a, b in ALIAS.items()})
    s = cons.escribir_lua("golem_" + nombre, CX, todos, IDLES)
    s = s.replace("(generado por pack/_gen/construir.py", "(generado por golems/_gen/clips_golem.py")
    os.makedirs(f"{SALIDA}/roblox/Clips", exist_ok=True)
    open(f"{SALIDA}/roblox/Clips/golem_{nombre}.lua", "w").write(s)
    return C, G, len(s)

if __name__ == "__main__":
    noms = sys.argv[1:] or sorted(os.path.basename(f)[6:-5] for f in glob.glob(f"{RAIZ}/modelo/golem_*.json"))
    res = {}
    for n in noms:
        C, G, sz = escribir(n); res[n] = dict(clips=sorted(C), kb=round(sz/1024, 1), T=round(G["T"], 3))
        print(n, len(C), "clips", round(sz/1024, 1), "KB")
    os.makedirs(f"{SALIDA}/modelo", exist_ok=True); json.dump(res, open(f"{SALIDA}/modelo/resumen_clips_golems.json", "w"), indent=1, ensure_ascii=False)
