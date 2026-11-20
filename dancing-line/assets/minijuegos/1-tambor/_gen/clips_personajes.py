# Clips de los personajes del Tambor (rig humanoide v2 como la novia: body, head, hair, armL/R, legL/R).
# Pack esencial + clips de sección. Escribe personajes/roblox/Clips/<nombre>.lua
import sys, json, math, os
sys.path.insert(0, "/workspace/mixing-line-v4/animaciones/pack/_gen")
import numpy as np
import anim_core
from anim_core import Clip, evaluar
BASE = "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor/personajes"
GR = ["body", "head", "hair", "armL", "armR", "legL", "legR"]
anim_core.ORDEN[:] = list(dict.fromkeys(anim_core.ORDEN + GR))
NOMBRES = ("maestra_celestina", "don_garzon")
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
    garza = n == "don_garzon"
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

    # ------------------------------------------------ clips de sección
    # aplaudir al compás: 1 palmada por tiempo (meta.tiempos = 2 por ciclo de 2 tiempos)
    c = clip("aplaudir", 2*BEAT, True, "accion", bpm=100, tiempos=2, evento="palmada")
    for g, k in (("armL", -1), ("armR", 1)):
        K(c, g, "rx", [(0, 68)])
        K(c, g, "rz", [(0, -20*k), (0.12, -6*k, "Quad.Out"), (0.5, -20*k, "Quad.In"), (0.62, -6*k, "Quad.Out"), (1, -20*k)])
    O(c, "head", "rx", 4, 2, 0.0); O(c, "body", "py", 0.02, 2, 0.0)
    # vitorear: brazos arriba con sacudidas, salto
    c = clip("vitorear", 2.0, False, "accion")
    K(c, "body", "py", [(0, 0), (0.12, -0.1), (0.25, 0.3 if not garza else 0.4, "Quad.Out"), (0.42, 0, "Bounce.Out"), (1, 0)])
    for g, k in (("armL", -1), ("armR", 1)):
        K(c, g, "rz", [(0, 0), (0.25, 150*k, "Back.Out"), (0.4, 165*k), (0.55, 150*k), (0.7, 165*k), (0.85, 150*k), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.25, 16), (0.85, 16), (1, 0)])
    # animar: puño cerrado delante "¡vamos!", dos veces
    c = clip("animar", 1.6, False, "accion")
    K(c, "armR", "rx", [(0, 0), (0.15, 100), (0.3, 70, "Quad.In"), (0.45, 100), (0.6, 70, "Quad.In"), (1, 0)])
    K(c, "armR", "rz", [(0, 0), (0.15, -10), (0.6, -10), (1, 0)])
    K(c, "armL", "rz", [(0, 0), (0.2, -18), (0.8, -18), (1, 0)])
    K(c, "body", "rx", [(0, 0), (0.15, -4), (0.6, -4), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, -6), (0.6, 4), (1, 0)])
    # regañar: índice (o el ala) que se mueve de lado a lado, mano en la cadera
    c = clip("reganar", 2.2, False, "accion")
    K(c, "armR", "rx", [(0, 0), (0.15, 110, "Back.Out"), (0.85, 110), (1, 0)])
    K(c, "armR", "rz", [(0, 0), (0.15, -4), (0.25, 10), (0.35, -6), (0.45, 10), (0.55, -6), (0.65, 10), (0.75, -4), (1, 0)])
    K(c, "armL", "rz", [(0, 0), (0.15, -42), (0.85, -42), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.15, -26), (0.85, -26), (1, 0)])
    K(c, "head", "rz", [(0, 0), (0.15, 7), (0.85, 7), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.15, -6), (0.85, -6), (1, 0)])
    K(c, "body", "rz", [(0, 0), (0.15, 3), (0.85, 3), (1, 0)])
    # anunciar: levanta el brazo derecho (megáfono / baqueta) hacia la boca, el otro brazo abierto al público
    c = clip("anunciar", 3.0, False, "accion")
    K(c, "armR", "rx", [(0, 0), (0.15, 100 if garza else 140, "Back.Out"), (0.85, 100 if garza else 140), (1, 0)])
    K(c, "armR", "rz", [(0, 0), (0.15, -32 if garza else -10), (0.85, -32 if garza else -10), (1, 0)])
    K(c, "armL", "rz", [(0, 0), (0.2, -110, "Back.Out"), (0.85, -110), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.2, 20), (0.85, 20), (1, 0)])
    K(c, "body", "rx", [(0, 0), (0.15, 6), (0.85, 6), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.15, 10), (0.85, 10), (1, 0)])
    O(c, "head", "ry", 5, 3, 0.0, desde=0.15, hasta=0.85)
    K(c, "body", "py", [(0, 0), (0.15, 0.06), (0.85, 0.06), (1, 0)])
    # presentar: barrido de brazo hacia el escenario + reverencia corta
    c = clip("presentar", 2.6, False, "accion")
    K(c, "armL", "rz", [(0, 0), (0.25, -95, "Back.Out"), (0.6, -95), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.25, 55), (0.6, 55), (1, 0)])
    K(c, "armL", "ry", [(0, 0), (0.25, -30), (0.6, -30), (1, 0)])
    K(c, "body", "rx", [(0.55, 0), (0.7, -24), (0.85, -24), (1, 0)]); K(c, "head", "rx", [(0.55, 0), (0.7, -10), (0.85, -10), (1, 0)])
    K(c, "armR", "rx", [(0.55, 0), (0.7, 60), (0.85, 60), (1, 0)]); K(c, "armR", "rz", [(0.55, 0), (0.7, -40), (0.85, -40), (1, 0)])
    # contar_entrada: marca 4 tiempos con la mano derecha (baqueta), meta.tiempos = 4
    c = clip("contar_entrada", 4*BEAT, False, "accion", bpm=100, tiempos=[0.0, 0.25, 0.5, 0.75])
    pr = [(0, 0)]
    for i in range(4):
        t = i*0.25; pr += [(t + 0.02, 120, "Quad.Out"), (t + 0.12, 96, "Quad.In"), (t + 0.2, 114)]
    pr += [(0.95, 20), (1, 0)]
    K(c, "armR", "rx", pr); K(c, "armR", "rz", [(0, 0), (0.05, -8), (0.9, -8), (1, 0)])
    K(c, "head", "rx", [(0, 0)] + [(i*0.25 + 0.1, -6 if i % 2 == 0 else 2) for i in range(4)] + [(1, 0)])
    K(c, "body", "py", [(0, 0)] + sum([[(i*0.25 + 0.03, -0.03), (i*0.25 + 0.12, 0)] for i in range(4)], []))
    # marcar_pulso (bucle, base): pie y cabeza al compás mientras el jugador toca
    c = clip("marcar_pulso", 2*BEAT, True, "base", bpm=100, tiempos=2)
    K(c, "legR", "rx", [(0, 0), (0.06, 10, "Quad.Out"), (0.16, 0, "Quad.In"), (0.5, 0), (0.56, 10, "Quad.Out"), (0.66, 0, "Quad.In")])
    O(c, "head", "rx", 4, 2, 0.0); O(c, "body", "py", 0.015, 2, 0.0); O(c, "armL", "rz", 1.5, 1, 0.1, base=-3)
    K(c, "armR", "rx", [(0, 14)]); O(c, "armR", "rx", 6, 2, 0.05)
    # reverencia
    c = clip("reverencia", 2.0, False, "accion")
    K(c, "body", "rx", [(0, 0), (0.3, -30, "Quad.Out"), (0.7, -30), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, -8), (0.7, -8), (1, 0)])
    K(c, "armR", "rx", [(0, 0), (0.3, 64), (0.7, 64), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.3, -36), (0.7, -36), (1, 0)])
    K(c, "armL", "rz", [(0, 0), (0.3, -40), (0.7, -40), (1, 0)])
    if garza:   # nervioso en silencios: se arregla la pajarita y mira a los lados
        c = clip("nervioso", 2.6, False, "accion")
        K(c, "armL", "rx", [(0, 0), (0.15, 70), (0.25, 66), (0.35, 70), (0.45, 66), (0.55, 0)]); K(c, "armL", "rz", [(0, 0), (0.15, 34), (0.45, 34), (0.55, 0)])
        K(c, "head", "ry", [(0.5, 0), (0.6, 30), (0.72, 30), (0.8, -30), (0.92, -30), (1, 0)])
        K(c, "head", "pz", [(0.5, 0), (0.55, -0.06), (0.8, -0.06), (0.85, 0)])
    else:      # ajustar gafas
        c = clip("ajustar_gafas", 2.0, False, "accion")
        K(c, "armL", "rx", [(0, 0), (0.25, 150, "Back.Out"), (0.6, 150), (0.85, 0)]); K(c, "armL", "rz", [(0, 0), (0.25, 26), (0.6, 26), (0.85, 0)])
        K(c, "head", "rx", [(0, 0), (0.3, -6), (0.5, 6), (0.85, 0)])
    return sp, C

IDLES = {"maestra_celestina": ["idle_mirar", "ajustar_gafas", "idle_estirar"], "don_garzon": ["idle_mirar", "nervioso", "idle_estirar"]}
ALIAS = {"echarse": "sentarse", "levantarse": "levantarse_sentado", "gesto": "explicar", "animar_jugador": "animar", "corregir": "reganar"}
PLANTAR = {"idle", "caminar", "correr", "girar_izq", "girar_der", "bailar", "aplaudir", "marcar_pulso", "hablar"}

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
    s = cons.escribir_lua(n, CX, todos, IDLES[n]).replace("(generado por pack/_gen/construir.py", "(generado por minijuegos-ritmo/1-tambor/_gen/clips_personajes.py")
    os.makedirs(f"{BASE}/roblox/Clips", exist_ok=True); open(f"{BASE}/roblox/Clips/{n}.lua", "w").write(s)
    return C

if __name__ == "__main__":
    for n in NOMBRES:
        C = escribir(n); print(n, len(C), "clips +", len(ALIAS), "alias:", sorted(C))
