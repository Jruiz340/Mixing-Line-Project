# Clips de los personajes de La Campanería (rig humanoide v2 como la novia: body, head, hair, armL/R, legL/R).
# Pack esencial + clips de sección. Escribe personajes/roblox/Clips/<nombre>.lua
import sys, json, math, os
sys.path.insert(0, "/workspace/mixing-line-v4/animaciones/pack/_gen")
import numpy as np
import anim_core
from anim_core import Clip, evaluar
BASE = "/workspace/mixing-line-v5/minijuegos-ritmo/5-campanas/personajes"
GR = ["body", "head", "hair", "armL", "armR", "legL", "legR"]
anim_core.ORDEN[:] = list(dict.fromkeys(anim_core.ORDEN + GR))
NOMBRES = ("adelina_repiques", "gaspar_cigueno")
_init = anim_core.Especie.__init__
def _ini(self, n):
    if n in NOMBRES:
        d = json.load(open(f"{BASE}/modelo/{n}.json")); self.n, self.d = n, d
        self.piv = {g: np.array(v, float) for g, v in d["pivots"].items()}
        self.padre = d["parents"]; self.grupos = set(self.piv); self.parts = d["parts"]
        self.H, self.L, self.W = d["totalSize"][1], d["totalSize"][2], d["totalSize"][0]
        self.U = float(self.piv["legL"][1]); self.legs = []; self.caja = {}
        for g in self.grupos:
            pts = np.vstack([self._esq(p) for p in self.parts if p["group"] == g]); self.caja[g] = (pts.min(0), pts.max(0))
    else: _init(self, n)
anim_core.Especie.__init__ = _ini
BEAT = 0.6

def construir(n):
    sp = anim_core.Especie(n); C = {}
    garza = n == "gaspar_cigueno"     # cabeceo de ave para el cigüeño
    paco = False
    U = sp.U
    def clip(nm, dur, bucle=True, capa="base", **meta):
        c = Clip(nm, dur, bucle, capa, **meta); C[nm] = c; return c
    def K(c, g, ch, pares, e="Sine.InOut"): c.keys(g, ch, pares, e)
    O = lambda c, *a, **k: c.osc(*a, **k)

    # ------------------------------------------------ idle
    c = clip("idle", 3.6 if not garza else 3.0)
    O(c, "body", "py", 0.015, 2, 0.0); O(c, "body", "rz", 1.0, 1, 0.0)
    O(c, "armL", "rz", 1.8, 1, 0.1, base=-3); O(c, "armR", "rz", 1.8, 1, 0.1, base=3)
    O(c, "armL", "rx", 1.4, 2, 0.2); O(c, "armR", "rx", 1.4, 2, 0.7, base=(8 if garza else 4))
    O(c, "head", "ry", 5 if not garza else 9, 1, 0.2); O(c, "head", "rx", 1.2, 2, 0.1)
    if garza:   # cabeceo de ave: pequeños tirones de cabeza
        K(c, "head", "pz", [(0, 0), (0.3, 0), (0.33, -0.06, "Quad.Out"), (0.6, -0.06), (0.63, 0, "Quad.Out")])
    O(c, "hair", "rz", 1.2, 1, 0.3)

    # ------------------------------------------------ marchas
    def marcha(nm, dur, A, brazo, lean, vuelo=0.0):
        hip = U
        c = clip(nm, dur, velocidad=round(4*hip*math.sin(math.radians(A))/dur, 3))
        K(c, "legL", "rx", [(0, A), (0.5, -A)]); K(c, "legR", "rx", [(0, -A), (0.5, A)])
        K(c, "armL", "rx", [(0, -brazo + lean*0.6), (0.5, brazo + lean*0.6)]); K(c, "armR", "rx", [(0, brazo + lean*0.6 + (6 if garza else 0)), (0.5, -brazo + lean*0.6 + (6 if garza else 0))])
        c.k("armL", "rz", 0, -5); c.k("armR", "rz", 0, 5)
        baja = hip*(1 - math.cos(math.radians(A)))
        O(c, "body", "py", (baja + vuelo)/2, 2, -0.25, base=-(baja - vuelo)/2)
        if lean: c.k("body", "rx", 0, -lean)
        O(c, "body", "ry", A*0.16, 1, 0.25); O(c, "body", "rz", 1.5, 1, 0.0)
        O(c, "head", "ry", -A*0.12, 1, 0.25); c.k("head", "rx", 0, lean*0.6)
        if garza: O(c, "head", "pz", 0.07, 2, 0.1)
        O(c, "hair", "rx", 2.5, 2, -0.12)
    marcha("caminar", 1.0 if not garza else 1.1, 22 if not garza else 18, 18, 0)
    marcha("correr", 0.6, 36, 34, 8, vuelo=0.08)
    for nm, s in (("girar_izq", 1), ("girar_der", -1)):
        c = clip(nm, 0.7, giro=90*s)
        K(c, "legL", "rx", [(0, 0), (0.25, 12), (0.5, 0)]); K(c, "legR", "rx", [(0.5, 0), (0.75, 12), (1.0, 0)])
        O(c, "body", "py", 0.03, 2, 0.0); c.k("head", "ry", 0, 10*s)

    # ------------------------------------------------ gestos esenciales
    c = clip("saludar", 2.0, False, "accion")
    K(c, "armR", "rz", [(0, 0), (0.16, 145, "Back.Out"), (0.28, 122), (0.4, 145), (0.52, 122), (0.64, 145), (0.8, 140), (1, 0)])
    K(c, "armR", "rx", [(0, 0), (0.16, 10), (0.8, 10), (1, 0)])
    K(c, "head", "rz", [(0, 0), (0.2, -8), (0.8, -8), (1, 0)]); K(c, "body", "rz", [(0, 0), (0.2, -3), (0.8, -3), (1, 0)])
    c = clip("hablar", 2.4, True, "accion")
    O(c, "head", "rx", 3.5, 4, 0.0); O(c, "head", "ry", 5, 1, 0.2)
    K(c, "armR", "rx", [(0, 30), (0.25, 44), (0.5, 26), (0.75, 40), (1, 30)]); K(c, "armR", "rz", [(0, 8), (0.5, 16), (1, 8)])
    O(c, "armL", "rx", 6, 1, 0.4, base=10); O(c, "body", "rz", 1.5, 1, 0.0)
    c = clip("explicar", 2.6, False, "accion")
    K(c, "armR", "rx", [(0, 0), (0.15, 50), (0.35, 58), (0.55, 46), (0.75, 54), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.15, 18), (0.55, 30), (1, 0)])
    K(c, "armL", "rx", [(0, 0), (0.25, 46), (0.75, 46), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.25, -26), (0.75, -26), (1, 0)])
    K(c, "head", "rz", [(0, 0), (0.3, 6), (0.7, -5), (1, 0)])
    c = clip("asentir", 1.0, False, "accion"); K(c, "head", "rx", [(0, 0), (0.2, -14), (0.4, 3), (0.6, -12), (0.8, 2), (1, 0)])
    c = clip("negar", 1.2, False, "accion"); K(c, "head", "ry", [(0, 0), (0.15, 18), (0.35, -18), (0.55, 16), (0.75, -12), (1, 0)])
    c = clip("senalar", 1.8, False, "accion")
    K(c, "armR", "rx", [(0, 0), (0.18, 88, "Back.Out"), (0.8, 88), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.18, -6), (0.8, -6), (1, 0)])
    K(c, "head", "rz", [(0, 0), (0.2, -5), (0.8, -5), (1, 0)]); K(c, "body", "ry", [(0, 0), (0.2, 8), (0.8, 8), (1, 0)])
    c = clip("feliz", 1.4, False, "accion")
    K(c, "body", "py", [(0, 0), (0.15, -0.08), (0.3, 0.22, "Quad.Out"), (0.5, 0, "Bounce.Out"), (1, 0)])
    for g, k in (("armL", -1), ("armR", 1)):
        K(c, g, "rz", [(0, 0), (0.3, 140*k, "Back.Out"), (0.75, 135*k), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.3, 10), (0.75, 10), (1, 0)])
    c = clip("reir", 1.6, False, "accion")
    O(c, "body", "py", 0.03, 6, 0.0); K(c, "body", "rx", [(0, 0), (0.2, 6), (0.8, 6), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.2, 14), (0.8, 14), (1, 0)]); O(c, "head", "rx", 3, 6, 0.0)
    K(c, "armL", "rx", [(0, 0), (0.2, 40), (0.8, 40), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.2, 30), (0.8, 30), (1, 0)])
    c = clip("triste", 2.2, False, "accion")
    K(c, "head", "rx", [(0, 0), (0.3, -20), (0.8, -20), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.3, -6), (0.8, -6), (1, 0)])
    K(c, "body", "py", [(0, 0), (0.3, -0.06), (0.8, -0.06), (1, 0)])
    for g, k in (("armL", -1), ("armR", 1)): K(c, g, "rz", [(0, 0), (0.3, 2*k), (1, 0)])
    c = clip("enojado", 1.8, False, "accion")
    for g, k in (("armL", -1), ("armR", 1)):
        K(c, g, "rz", [(0, 0), (0.15, 40*k), (0.85, 40*k), (1, 0)]); K(c, g, "rx", [(0, 0), (0.15, -30), (0.85, -30), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.15, -8), (0.85, -8), (1, 0)]); O(c, "head", "ry", 4, 3, 0.0)
    c = clip("idle_mirar", 4.0, False, "accion")
    K(c, "head", "ry", [(0, 0), (0.15, 32), (0.45, 32), (0.6, -28), (0.85, -28), (1, 0)])
    K(c, "body", "ry", [(0, 0), (0.15, 6), (0.45, 6), (0.6, -6), (0.85, -6), (1, 0)])
    c = clip("idle_estirar", 3.0, False, "accion")
    for g, k in (("armL", -1), ("armR", 1)):
        K(c, g, "rz", [(0, 0), (0.3, 168*k), (0.65, 172*k), (1, 0)])
    K(c, "body", "py", [(0, 0), (0.3, 0.06), (0.65, 0.06), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, 14), (0.65, 14), (1, 0)])
    c = clip("sentarse", 1.1, False, "accion")
    K(c, "body", "py", [(0, 0), (0.25, -0.1), (0.75, -U*0.62, "Quad.In"), (1.0, -U*0.6)])
    for g in ("legL", "legR"): K(c, g, "rx", [(0, 0), (0.3, 20), (0.75, 88, "Quad.Out"), (1.0, 88)])
    for g, s in (("armL", -1), ("armR", 1)): K(c, g, "rx", [(0, 0), (0.4, 36), (1.0, 30)])
    c = clip("sentado", 3.0, True, "accion")
    K(c, "body", "py", [(0, -U*0.6)]); K(c, "legL", "rx", [(0, 88)]); K(c, "legR", "rx", [(0, 88)])
    K(c, "armL", "rx", [(0, 30)]); K(c, "armR", "rx", [(0, 30)]); O(c, "head", "ry", 6, 1, 0.0)
    c = clip("levantarse_sentado", 1.0, False, "accion")
    K(c, "body", "py", [(0, -U*0.6), (0.7, 0.04, "Quad.Out"), (1.0, 0)])
    for g in ("legL", "legR"): K(c, g, "rx", [(0, 88), (0.7, 6, "Quad.Out"), (1.0, 0)])
    for g in ("armL", "armR"): K(c, g, "rx", [(0, 30), (0.3, 46), (1.0, 0)])
    c = clip("bailar", 2*BEAT, True, "accion", bpm=100, tiempos=2)
    O(c, "body", "py", 0.06, 2, 0.25, base=-0.04); O(c, "body", "rz", 5, 1, 0.0); O(c, "body", "ry", 7, 1, 0.25)
    K(c, "armR", "rz", [(0, 120), (0.5, 25)]); K(c, "armL", "rz", [(0, -25), (0.5, -120)])
    O(c, "head", "rz", 7, 1, 0.1); O(c, "head", "rx", 3, 2, 0.0); O(c, "legL", "rz", 3, 1, 0.5); O(c, "legR", "rz", 3, 1, 0.5)

    # ------------------------------------------------ clips de sección (Duelo de Líneas)
    c = clip("aplaudir", 2*BEAT, True, "accion", bpm=100, tiempos=2, evento="palmada")
    for g, k in (("armL", -1), ("armR", 1)):
        K(c, g, "rx", [(0, 68)])
        K(c, g, "rz", [(0, -20*k), (0.12, -6*k, "Quad.Out"), (0.5, -20*k, "Quad.In"), (0.62, -6*k, "Quad.Out"), (1, -20*k)])
    O(c, "head", "rx", 4, 2, 0.0); O(c, "body", "py", 0.02, 2, 0.0)
    c = clip("vitorear", 2.0, False, "accion", evento="vitor")
    K(c, "body", "py", [(0, 0), (0.12, -0.1), (0.25, 0.34, "Quad.Out"), (0.42, 0, "Bounce.Out"), (1, 0)])
    for g, k in (("armL", -1), ("armR", 1)):
        K(c, g, "rz", [(0, 0), (0.25, 150*k, "Back.Out"), (0.4, 165*k), (0.55, 150*k), (0.7, 165*k), (0.85, 150*k), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.25, 16), (0.85, 16), (1, 0)])
    c = clip("marcar_pulso", 2*BEAT, True, "base", bpm=100, tiempos=2)
    K(c, "legR", "rx", [(0, 0), (0.06, 10, "Quad.Out"), (0.16, 0, "Quad.In"), (0.5, 0), (0.56, 10, "Quad.Out"), (0.66, 0, "Quad.In")])
    O(c, "head", "rx", 4, 2, 0.0); O(c, "body", "py", 0.015, 2, 0.0); O(c, "armL", "rz", 1.5, 1, 0.1, base=-3)
    K(c, "armR", "rx", [(0, 14)]); O(c, "armR", "rx", 6, 2, 0.05)
    c = clip("cuenta_atras", 4*BEAT, False, "accion", bpm=100, tiempos=[0.0, 0.25, 0.5, 0.75], evento="cuenta")
    g1 = "armL" if paco else "armR"; s1 = -1 if paco else 1     # Paco cuenta con la mano libre (la del megáfono queda a la boca)
    pr = [(0, 0)]
    for q in range(3):
        t = q*0.25; pr += [(t + 0.02, 150, "Quad.Out"), (t + 0.12, 130, "Quad.In"), (t + 0.2, 146)]
    pr += [(0.77, 175, "Back.Out"), (0.92, 175), (1, 0)]
    K(c, g1, "rx", pr); K(c, g1, "rz", [(0, 0), (0.05, -6*s1), (0.75, -6*s1), (0.8, 20*s1), (0.92, 20*s1), (1, 0)])
    if paco: K(c, "armR", "rx", [(0, 0), (0.08, 112, "Back.Out"), (0.92, 112), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.08, -32), (0.92, -32), (1, 0)])
    K(c, "head", "rx", [(0, 0)] + [(q*0.25 + 0.1, -6 if q % 2 == 0 else 2) for q in range(3)] + [(0.8, 12), (1, 0)])
    K(c, "body", "py", [(0, 0), (0.75, 0), (0.8, 0.18, "Quad.Out"), (0.9, 0, "Bounce.Out"), (1, 0)])
    # reaccion_choque: respingo y manos a la cabeza; Paco lo grita por el megáfono, Tomasa niega y se tapa la cara
    c = clip("reaccion_choque", 2.2, False, "accion", evento="choque", tiempos=[0.05])
    K(c, "body", "py", [(0, 0), (0.08, 0.16, "Quad.Out"), (0.2, 0, "Bounce.Out"), (1, 0)])
    K(c, "body", "pz", [(0, 0), (0.08, 0.12), (0.6, 0.12), (1, 0)])
    for g, k in (("armL", -1), ("armR", 1)):
        K(c, g, "rx", [(0, 0), (0.1, 155, "Back.Out"), (0.45, 155), (0.6, 112 if (paco and g == "armR") else (150 if not paco else 0)), (0.9, 112 if (paco and g == "armR") else (150 if not paco else 0)), (1, 0)])
        K(c, g, "rz", [(0, 0), (0.1, 28*k), (0.45, 28*k), (0.6, -32 if (paco and g == "armR") else (12*k if not paco else 0)), (0.9, -32 if (paco and g == "armR") else (12*k if not paco else 0)), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.1, 14), (0.45, 14), (0.6, -10 if paco else 18), (0.9, -10 if paco else 18), (1, 0)])
    if paco: K(c, "body", "rx", [(0.45, 0), (0.55, 10), (0.65, -8, "Back.Out"), (0.9, -8), (1, 0)])
    else: K(c, "head", "ry", [(0.5, 0), (0.6, 14), (0.7, -14), (0.8, 12), (0.9, 0)])
    # presentar: barrido de brazo hacia la pista + reverencia corta
    c = clip("presentar", 2.6, False, "accion")
    K(c, "armL", "rz", [(0, 0), (0.25, -95, "Back.Out"), (0.6, -95), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.25, 55), (0.6, 55), (1, 0)])
    K(c, "body", "rx", [(0.55, 0), (0.7, -24), (0.85, -24), (1, 0)]); K(c, "head", "rx", [(0.55, 0), (0.7, -10), (0.85, -10), (1, 0)])
    K(c, "armR", "rx", [(0.55, 0), (0.7, 60), (0.85, 60), (1, 0)]); K(c, "armR", "rz", [(0.55, 0), (0.7, -40), (0.85, -40), (1, 0)])
    c = clip("reverencia", 2.0, False, "accion")
    K(c, "body", "rx", [(0, 0), (0.3, -30, "Quad.Out"), (0.7, -30), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, -8), (0.7, -8), (1, 0)])
    K(c, "armR", "rx", [(0, 0), (0.3, 64), (0.7, 64), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.3, -36), (0.7, -36), (1, 0)])
    K(c, "armL", "rz", [(0, 0), (0.3, -40), (0.7, -40), (1, 0)])
    if n == "adelina_repiques":   # Adelina Repiques
        # tirar_soga (bucle de 2 tiempos): tira de la soga de la campana mayor con todo el cuerpo — se agacha, sube de puntillas
        c = clip("tirar_soga", 2*BEAT, True, "accion", bpm=100, tiempos=[0.0], evento="campana_mayor")
        for g in ("armL", "armR"):
            K(c, g, "rx", [(0, 165, "Quad.In"), (0.35, 70, "Quad.Out"), (1, 165)])
        K(c, "armL", "rz", [(0, 10)]); K(c, "armR", "rz", [(0, -10)])
        K(c, "body", "py", [(0, 0.06), (0.35, -0.14, "Quad.Out"), (0.8, 0.1), (1, 0.06)])
        K(c, "body", "rx", [(0, -4), (0.35, 10), (1, -4)]); K(c, "head", "rx", [(0, -14), (0.35, 6), (1, -14)])
        # contar_dindon (bucle de 2 tiempos): campanilla de mano arriba y abajo, cabeza al compás «din… don»
        c = clip("contar_dindon", 2*BEAT, True, "accion", bpm=100, tiempos=[0.0, 0.5], evento="dindon")
        K(c, "armR", "rx", [(0, 120, "Quad.Out"), (0.25, 70), (0.5, 120, "Quad.Out"), (0.75, 70), (1, 120)])
        K(c, "armR", "rz", [(0, 30), (0.5, -10), (1, 30)])
        K(c, "head", "rz", [(0, 8), (0.5, -8), (1, 8)]); O(c, "body", "py", 0.03, 2, 0.0)
        # gritar (oye fatal): mano a la trompetilla, se inclina hacia delante y grita
        c = clip("gritar", 2.2, False, "accion", evento="grito", tiempos=[0.3])
        K(c, "armL", "rx", [(0, 0), (0.15, 150, "Back.Out"), (0.85, 150), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.15, -40), (0.85, -40), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.25, 14, "Back.Out"), (0.8, 14), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.25, -10), (0.8, -10), (1, 0)]); O(c, "head", "ry", 3, 6, 0.0, desde=0.25, hasta=0.8)
        # escuchar (idle propio): ladea la cabeza y la trompetilla hacia un lado, mano en la oreja
        c = clip("escuchar", 3.0, False, "accion")
        K(c, "head", "rz", [(0, 0), (0.2, -22), (0.8, -22), (1, 0)]); K(c, "body", "rz", [(0, 0), (0.2, -6), (0.8, -6), (1, 0)])
        K(c, "armR", "rx", [(0, 0), (0.2, 40), (0.8, 40), (1, 0)])
        # recordar_boda (idle propio): manos juntas al pecho, se balancea soñadora
        c = clip("recordar_boda", 3.6, False, "accion", evento="suspiro")
        for g, k in (("armL", -1), ("armR", 1)):
            K(c, g, "rx", [(0, 0), (0.15, 75), (0.85, 75), (1, 0)]); K(c, g, "rz", [(0, 0), (0.15, -24*k), (0.85, -24*k), (1, 0)])
        O(c, "body", "rz", 5, 2, 0.0, desde=0.15, hasta=0.85); K(c, "head", "rx", [(0, 0), (0.2, -12), (0.8, -12), (1, 0)])
        # regañar_carino: dedo arriba, sacude la cabeza y acaba sonriendo (pequeño saltito)
        c = clip("reganar", 2.2, False, "accion", evento="regaño")
        K(c, "armR", "rx", [(0, 0), (0.15, 120, "Back.Out"), (0.7, 120), (1, 0)]); O(c, "armR", "rz", 10, 4, 0.0, desde=0.15, hasta=0.7)
        O(c, "head", "ry", 12, 3, 0.0, desde=0.15, hasta=0.7)
        K(c, "body", "py", [(0.75, 0), (0.83, 0.1, "Quad.Out"), (0.93, 0)])
    else:   # Gaspar Cigüeño
        # crotorear (bucle de 1 tiempo): castañetea el pico al compás (cabeza atrás, pico arriba y abajo)
        c = clip("crotorear", BEAT, True, "accion", bpm=100, tiempos=[0.0, 0.5], evento="crotoreo")
        K(c, "head", "rx", [(0, -40, "Quad.Out"), (0.25, -28), (0.5, -40, "Quad.Out"), (0.75, -28), (1, -40)])
        K(c, "body", "rx", [(0, -6)]); O(c, "body", "py", 0.02, 2, 0.0)
        for g, k in (("armL", -1), ("armR", 1)): K(c, g, "rz", [(0, 18*k)])
        # repartir_partitura: saca una partitura de la cartera y la entrega con una reverencia de cuello
        c = clip("repartir", 2.6, False, "accion", evento="partitura", tiempos=[0.55])
        K(c, "armL", "rx", [(0, 0), (0.18, 30), (0.3, 30), (0.5, 95, "Back.Out"), (0.8, 95), (1, 0)])
        K(c, "armL", "rz", [(0, 0), (0.18, 40), (0.3, 40), (0.5, 0), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.5, 0), (0.6, 30), (0.8, 30), (1, 0)]); K(c, "body", "rx", [(0.5, 0), (0.6, 12), (0.8, 12), (1, 0)])
        # suspirar (idle propio, melancólico): mira al cielo, alas caídas, suspiro largo
        c = clip("suspirar", 3.4, False, "accion", evento="suspiro")
        K(c, "head", "rx", [(0, 0), (0.25, -28), (0.75, -28), (1, 0)])
        K(c, "body", "py", [(0, 0), (0.25, 0.06), (0.6, -0.08), (1, 0)])
        for g, k in (("armL", -1), ("armR", 1)): K(c, g, "rz", [(0, 0), (0.25, 10*k), (0.6, -4*k), (1, 0)])
        # mirar_reloj (idle propio): puntual — saca el ala, la mira, asiente; tamborilea con el pie
        c = clip("mirar_reloj", 2.6, False, "accion")
        K(c, "armR", "rx", [(0, 0), (0.15, 80, "Back.Out"), (0.75, 80), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.15, -30), (0.75, -30), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.18, 22), (0.6, 22), (0.65, 10), (0.7, 22), (1, 0)])
        for t in (0.2, 0.35, 0.5): K(c, "legR", "rx", [(t, 0), (t + 0.05, -14), (t + 0.1, 0)])
        # aletear (celebración): abre las alas y da dos aleteos con saltito
        c = clip("aletear", 2.0, False, "accion", evento="aleteo")
        for g, k in (("armL", -1), ("armR", 1)):
            K(c, g, "rz", [(0, 0), (0.12, 100*k, "Back.Out"), (0.25, 40*k), (0.38, 100*k), (0.5, 40*k), (0.62, 100*k), (0.85, 90*k), (1, 0)])
        K(c, "body", "py", [(0, 0), (0.25, 0.25, "Quad.Out"), (0.4, 0, "Quad.In"), (0.5, 0.2, "Quad.Out"), (0.65, 0, "Quad.In")])
        K(c, "head", "rx", [(0, 0), (0.15, -20), (0.85, -20), (1, 0)])
    return sp, C

IDLES = {"adelina_repiques": ["idle_mirar", "escuchar", "recordar_boda"], "gaspar_cigueno": ["idle_mirar", "suspirar", "mirar_reloj"]}
ALIAS = {"echarse": "sentarse", "levantarse": "levantarse_sentado", "gesto": "explicar", "celebrar_ganador": "vitorear", "contar_entrada": "cuenta_atras",
         "choque": "reaccion_choque", "fallo": "reaccion_choque", "pulso": "marcar_pulso"}
ALIAS_PJ = {"adelina_repiques": {"soga": "tirar_soga", "campana_mayor": "tirar_soga", "dindon": "contar_dindon", "grito": "gritar", "boda": "recordar_boda"},
            "gaspar_cigueno": {"crotoreo": "crotorear", "partitura": "repartir", "entregar": "repartir", "celebrar": "aletear", "reloj": "mirar_reloj"}}
PLANTAR = {"idle", "caminar", "correr", "girar_izq", "girar_der", "bailar", "aplaudir", "marcar_pulso", "hablar", "tirar_soga", "contar_dindon", "crotorear"}

def suelo(sp, c, modo, n=48):
    c.ordenar(); ts = [i/n for i in range(n + (0 if c.bucle else 1))]; corr = []
    for t in ts:
        E = sp.esquinas_pose(evaluar(c, t), grupos=["body", "legL", "legR"])
        m = min(v[:, 1].min() for v in E.values()); corr.append(-m if modo == "plantar" else max(0.0, -m))
    if max(abs(v) for v in corr) > 1e-3: c.keys("body", "py", [(t, v, "Linear") for t, v in zip(ts, corr)])

def escribir(n):
    import construir as cons
    sp, C = construir(n)
    for c in C.values():
        if c.nombre not in ("sentado", "sentarse", "levantarse_sentado"): suelo(sp, c, "plantar" if c.nombre in PLANTAR else "no_hundir")
        c.ordenar()
        for g, chs in c.pistas.items():
            for ch in list(chs):
                chs[ch] = cons.simplificar(chs[ch], es_rot=ch.startswith("r"))
                if all(abs(v) < 1e-4 for _, v, _ in chs[ch]): del chs[ch]
    cons.ARQUETIPO[n] = "humanoide"
    class CX: ts = 1.0
    al = dict(ALIAS); al.update(ALIAS_PJ[n])
    todos = dict(C); todos.update({a: C[b] for a, b in al.items()})
    s = cons.escribir_lua(n, CX, todos, IDLES[n]).replace("(generado por pack/_gen/construir.py", "(generado por minijuegos-ritmo/5-campanas/_gen/clips_personajes.py")
    os.makedirs(f"{BASE}/roblox/Clips", exist_ok=True); open(f"{BASE}/roblox/Clips/{n}.lua", "w").write(s)
    return C, al

if __name__ == "__main__":
    for n in NOMBRES:
        C, al = escribir(n); print(n, len(C), "clips +", len(al), "alias:", sorted(C))
