# Clips de los personajes de la Comba (rig humanoide v2 como la novia: body, head, hair, armL/R, legL/R).
# Pack esencial + clips de sección. Escribe personajes/roblox/Clips/<nombre>.lua
import sys, json, math, os
sys.path.insert(0, "/workspace/mixing-line-v4/animaciones/pack/_gen")
import numpy as np
import anim_core
from anim_core import Clip, evaluar
BASE = "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/personajes"
GR = ["body", "head", "hair", "armL", "armR", "legL", "legR"]
anim_core.ORDEN[:] = list(dict.fromkeys(anim_core.ORDEN + GR))
NOMBRES = ("pita_cuentasaltos", "tito_cordel")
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
    garza = False
    pita = n == "pita_cuentasaltos"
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

    # ------------------------------------------------ clips de sección (La Comba)
    # aplaudir al compás: 1 palmada por tiempo
    c = clip("aplaudir", 2*BEAT, True, "accion", bpm=100, tiempos=2, evento="palmada")
    for g, k in (("armL", -1), ("armR", 1)):
        K(c, g, "rx", [(0, 68)])
        K(c, g, "rz", [(0, -20*k), (0.12, -6*k, "Quad.Out"), (0.5, -20*k, "Quad.In"), (0.62, -6*k, "Quad.Out"), (1, -20*k)])
    O(c, "head", "rx", 4, 2, 0.0); O(c, "body", "py", 0.02, 2, 0.0)
    # vitorear / celebrar_ganador: brazos arriba con sacudidas y salto
    c = clip("vitorear", 2.0, False, "accion")
    K(c, "body", "py", [(0, 0), (0.12, -0.1), (0.25, 0.34, "Quad.Out"), (0.42, 0, "Bounce.Out"), (1, 0)])
    for g, k in (("armL", -1), ("armR", 1)):
        K(c, g, "rz", [(0, 0), (0.25, 150*k, "Back.Out"), (0.4, 165*k), (0.55, 150*k), (0.7, 165*k), (0.85, 150*k), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.25, 16), (0.85, 16), (1, 0)])
    # animar: puño «¡vamos!» dos veces
    c = clip("animar", 1.6, False, "accion")
    K(c, "armR", "rx", [(0, 0), (0.15, 100), (0.3, 70, "Quad.In"), (0.45, 100), (0.6, 70, "Quad.In"), (1, 0)])
    K(c, "armR", "rz", [(0, 0), (0.15, -10), (0.6, -10), (1, 0)])
    K(c, "armL", "rz", [(0, 0), (0.2, -18), (0.8, -18), (1, 0)])
    K(c, "body", "rx", [(0, 0), (0.15, -4), (0.6, -4), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, -6), (0.6, 4), (1, 0)])
    # pitar: silbato a la boca (Pita lo lleva al cuello; Tito usa los dedos), mejillas, se estira; evento al 30 %
    c = clip("pitar", 1.4, False, "accion", evento="silbato", tiempos=[0.3])
    K(c, "armL", "rx", [(0, 0), (0.18, 150, "Back.Out"), (0.7, 150), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.18, 22), (0.7, 22), (1, 0)])
    K(c, "body", "py", [(0, 0), (0.25, 0.08, "Quad.Out"), (0.35, 0.12), (0.7, 0.08), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.25, 10), (0.7, 10), (1, 0)])
    K(c, "armR", "rz", [(0, 0), (0.3, 40, "Back.Out"), (0.7, 40), (1, 0)])
    # silencio_aviso: palma al frente «¡quietos!» + dedo a los labios
    c = clip("silencio_aviso", 1.8, False, "accion", evento="silencio")
    K(c, "armR", "rx", [(0, 0), (0.15, 92, "Back.Out"), (0.85, 92), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.15, -8), (0.85, -8), (1, 0)])
    K(c, "armL", "rx", [(0, 0), (0.2, 150, "Back.Out"), (0.85, 150), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.2, 26), (0.85, 26), (1, 0)])
    K(c, "body", "rx", [(0, 0), (0.15, -6), (0.85, -6), (1, 0)])
    K(c, "head", "ry", [(0.15, 0), (0.35, 16), (0.6, -16), (0.8, 0)])
    # contar_saltos (bucle, 2 tiempos): asiente y marca cada salto (Pita con el lápiz en la tablilla, Tito con el puño)
    c = clip("contar_saltos", 2*BEAT, True, "base", bpm=100, tiempos=2, evento="salto")
    O(c, "head", "rx", 7, 2, 0.0, base=-4)
    if pita:
        K(c, "armL", "rx", [(0, 48)]); K(c, "armL", "rz", [(0, -14)])
        K(c, "armR", "rx", [(0, 52), (0.1, 40, "Quad.In"), (0.5, 52), (0.6, 40, "Quad.In"), (1, 52)]); K(c, "armR", "rz", [(0, -26)])
    else:
        K(c, "armR", "rx", [(0, 70), (0.1, 110, "Quad.Out"), (0.3, 70), (0.5, 70), (0.6, 110, "Quad.Out"), (0.8, 70), (1, 70)]); K(c, "armR", "rz", [(0, -6)])
        O(c, "armL", "rz", 3, 1, 0.1, base=-6)
    K(c, "legR", "rx", [(0, 0), (0.06, 10, "Quad.Out"), (0.16, 0, "Quad.In"), (0.5, 0), (0.56, 10, "Quad.Out"), (0.66, 0, "Quad.In")])
    O(c, "body", "py", 0.02, 2, 0.0)
    # cuenta_atras: 3-2-1 con la mano en alto (meta.tiempos = 3 tiempos + «¡ya!»)
    c = clip("cuenta_atras", 4*BEAT, False, "accion", bpm=100, tiempos=[0.0, 0.25, 0.5, 0.75], evento="cuenta")
    pr = [(0, 0)]
    for q in range(3):
        t = q*0.25; pr += [(t + 0.02, 150, "Quad.Out"), (t + 0.12, 130, "Quad.In"), (t + 0.2, 146)]
    pr += [(0.77, 175, "Back.Out"), (0.92, 175), (1, 0)]
    K(c, "armR", "rx", pr); K(c, "armR", "rz", [(0, 0), (0.05, -6), (0.75, -6), (0.8, 20), (0.92, 20), (1, 0)])
    K(c, "head", "rx", [(0, 0)] + [(q*0.25 + 0.1, -6 if q % 2 == 0 else 2) for q in range(3)] + [(0.8, 12), (1, 0)])
    K(c, "body", "py", [(0, 0), (0.75, 0), (0.8, 0.18, "Quad.Out"), (0.9, 0, "Bounce.Out"), (1, 0)])
    # reaccion_eliminado: «¡uy!» manos a la cabeza, luego (Pita) señala fuera con firmeza / (Tito) se lamenta y anima
    c = clip("reaccion_eliminado", 2.2, False, "accion", evento="eliminado")
    for g, k in (("armL", -1), ("armR", 1)):
        K(c, g, "rx", [(0, 0), (0.12, 150, "Back.Out"), (0.4, 150), (0.55, 0 if (pita and g == "armR") else 150), (0.85, 0)])
        K(c, g, "rz", [(0, 0), (0.12, 30*k), (0.4, 30*k), (0.55, 0), (1, 0)])
    K(c, "body", "py", [(0, 0), (0.1, 0.14, "Quad.Out"), (0.2, 0, "Bounce.Out"), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.12, 12), (0.4, 12), (0.55, -6), (0.85, -6), (1, 0)])
    if pita:
        K(c, "armR", "ry", [(0.4, 0), (0.55, 0), (1, 0)])
        K(c, "armR", "rz", [(0.4, 30), (0.55, 95, "Back.Out"), (0.85, 95), (1, 0)])
        K(c, "head", "ry", [(0.45, 0), (0.55, 22), (0.85, 22), (1, 0)])
    else:
        K(c, "head", "ry", [(0.4, 0), (0.5, 14), (0.6, -14), (0.7, 10), (0.8, 0)])
    # mirar_cronometro: lleva el cronómetro (o el puño) al ojo y pulsa el botón
    c = clip("mirar_cronometro", 1.8, False, "accion", evento="clic", tiempos=[0.45])
    K(c, "armR", "rx", [(0, 0), (0.25, 115, "Back.Out"), (0.75, 115), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.25, -28), (0.75, -28), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.25, -10), (0.75, -10), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.25, 10), (0.75, 10), (1, 0)])
    K(c, "armR", "py", [(0.4, 0), (0.45, -0.04), (0.5, 0)])
    # tocar_matraca (bucle, 1 tiempo): gira la matraca en alto
    c = clip("tocar_matraca", BEAT, True, "accion", bpm=100, tiempos=[0.0], evento="matraca")
    K(c, "armR", "rx", [(0, 140)]); K(c, "armR", "rz", [(0, 10)])
    O(c, "armR", "ry", 30, 1, 0.0); O(c, "armR", "rz", 8, 1, 0.25, base=0)
    O(c, "body", "py", 0.04, 2, 0.0); O(c, "head", "rz", 5, 1, 0.0)
    K(c, "armL", "rz", [(0, -30)]); K(c, "armL", "rx", [(0, 40)])
    # marcar_pulso (bucle, base)
    c = clip("marcar_pulso", 2*BEAT, True, "base", bpm=100, tiempos=2)
    K(c, "legR", "rx", [(0, 0), (0.06, 10, "Quad.Out"), (0.16, 0, "Quad.In"), (0.5, 0), (0.56, 10, "Quad.Out"), (0.66, 0, "Quad.In")])
    O(c, "head", "rx", 4, 2, 0.0); O(c, "body", "py", 0.015, 2, 0.0); O(c, "armL", "rz", 1.5, 1, 0.1, base=-3)
    K(c, "armR", "rx", [(0, 14)]); O(c, "armR", "rx", 6, 2, 0.05)
    # saltar_comba (bucle, 1 tiempo): demostración de salto (Tito enseña «cómo se salta»)
    c = clip("saltar_comba", BEAT, True, "accion", bpm=100, tiempos=[0.0], evento="salto")
    K(c, "body", "py", [(0, 0), (0.1, -0.06, "Quad.Out"), (0.45, 0.42, "Quad.Out"), (0.85, 0, "Quad.In"), (1, 0)])
    for g in ("legL", "legR"): K(c, g, "rx", [(0, 0), (0.45, 22), (0.85, 0)])
    for g, k in (("armL", -1), ("armR", 1)):
        K(c, g, "rz", [(0, 18*k)]); O(c, g, "rx", 20, 1, 0.0, base=12)
    # presentar: barrido de brazo hacia la comba + reverencia corta
    c = clip("presentar", 2.6, False, "accion")
    K(c, "armL", "rz", [(0, 0), (0.25, -95, "Back.Out"), (0.6, -95), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.25, 55), (0.6, 55), (1, 0)])
    K(c, "body", "rx", [(0.55, 0), (0.7, -24), (0.85, -24), (1, 0)]); K(c, "head", "rx", [(0.55, 0), (0.7, -10), (0.85, -10), (1, 0)])
    K(c, "armR", "rx", [(0.55, 0), (0.7, 60), (0.85, 60), (1, 0)]); K(c, "armR", "rz", [(0.55, 0), (0.7, -40), (0.85, -40), (1, 0)])
    # reverencia
    c = clip("reverencia", 2.0, False, "accion")
    K(c, "body", "rx", [(0, 0), (0.3, -30, "Quad.Out"), (0.7, -30), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, -8), (0.7, -8), (1, 0)])
    K(c, "armR", "rx", [(0, 0), (0.3, 64), (0.7, 64), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.3, -36), (0.7, -36), (1, 0)])
    K(c, "armL", "rz", [(0, 0), (0.3, -40), (0.7, -40), (1, 0)])
    # idle propio
    if pita:   # orejas atentas: se ajusta la visera y consulta el cronómetro
        c = clip("ajustar_visera", 2.0, False, "accion")
        K(c, "armL", "rx", [(0, 0), (0.25, 160, "Back.Out"), (0.6, 160), (0.85, 0)]); K(c, "armL", "rz", [(0, 0), (0.25, 20), (0.6, 20), (0.85, 0)])
        K(c, "hair", "rz", [(0.6, 0), (0.7, 6), (0.8, -5), (0.9, 0)])
    else:      # se recoloca el rollo de cuerda y se sacude la tiza
        c = clip("sacudir_tiza", 2.0, False, "accion")
        for g, k in (("armL", -1), ("armR", 1)):
            K(c, g, "rx", [(0, 0), (0.2, 60), (0.8, 60), (1, 0)]); K(c, g, "rz", [(0, 0), (0.2, -26*k), (0.8, -26*k), (1, 0)])
        O(c, "armR", "rz", 10, 4, 0.0, desde=0.2, hasta=0.8)
        K(c, "head", "rx", [(0, 0), (0.2, -14), (0.8, -14), (1, 0)])
    return sp, C

IDLES = {"pita_cuentasaltos": ["idle_mirar", "ajustar_visera", "mirar_cronometro"], "tito_cordel": ["idle_mirar", "sacudir_tiza", "idle_estirar"]}
ALIAS = {"echarse": "sentarse", "levantarse": "levantarse_sentado", "gesto": "explicar", "animar_jugador": "animar", "celebrar_ganador": "vitorear", "silbato": "pitar", "contar_entrada": "cuenta_atras"}
PLANTAR = {"idle", "caminar", "correr", "girar_izq", "girar_der", "bailar", "aplaudir", "marcar_pulso", "hablar", "contar_saltos", "tocar_matraca"}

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
    todos = dict(C); todos.update({a: C[b] for a, b in ALIAS.items()})
    s = cons.escribir_lua(n, CX, todos, IDLES[n]).replace("(generado por pack/_gen/construir.py", "(generado por minijuegos-ritmo/2-comba/_gen/clips_personajes.py")
    os.makedirs(f"{BASE}/roblox/Clips", exist_ok=True); open(f"{BASE}/roblox/Clips/{n}.lua", "w").write(s)
    return C

if __name__ == "__main__":
    for n in NOMBRES:
        C = escribir(n); print(n, len(C), "clips +", len(ALIAS), "alias:", sorted(C))
