# Pack de sonidos de los 62 animales del lobby (todo sintetizado aquí: numpy/scipy, sin muestras externas).
import sys, os, json, zlib, numpy as np
sys.path.insert(0, os.path.dirname(__file__))
from dsp import *
from voz import silaba
from comun import guardar, REG
B = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = f"{B}/animales"

class S(np.ndarray):
    """array 1-D cuya suma rellena con ceros al largo mayor (capas de distinta duración)"""
    def __add__(self, o):
        o = np.asarray(o)
        if o.ndim == 1 and self.ndim == 1 and len(o) != len(self):
            n = max(len(self), len(o)); return (np.pad(np.asarray(self), (0, n - len(self))) + np.pad(o, (0, n - len(o)))).view(S)
        return np.ndarray.__add__(self, o)
    __radd__ = __add__
def s_(f):
    def g(*a, **k): return np.asarray(f(*a, **k)).view(S)
    return g
for _n in ["modos", "crujido", "burbuja", "ruido", "filtro", "concat", "soplo_", "saturar", "formantes", "glotal", "decaer"]:
    if _n in globals(): globals()[_n] = s_(globals()[_n])

def aj(y, n):
    y = y[:n]; return np.pad(y, (0, n - len(y)))
def tt(n): return np.arange(n) / SR
def nrm(x): return x / (np.abs(x).max() + 1e-9)

# ---------- primitivas ----------
def voc(r, f0, contorno=((0, 1), (1, 1)), v=("a",), d=0.25, c=None, escala=1.0, aspero=0.0, aliento=0.08,
        vibrato=0.0, vib_hz=6.0, brillo=1.0, jitter=0.01, ataque=0.012):
    p = dict(f0=f0, escala=escala, aliento=aliento, aspero=aspero, vibrato=vibrato, vib_hz=vib_hz, brillo=brillo, jitter=jitter, ataque=ataque)
    return silaba(p, r, c, v, d, contorno, 1.0)

def trem(x, hz, prof):
    return x * (1 - prof + prof * (0.5 + 0.5 * np.sin(2 * np.pi * hz * tt(len(x)))))

def pio(r, f=3200, d=0.09, sube=1.25, forma="arco"):
    n = int(SR * d); t = tt(n)
    if forma == "arco": fm = f * (1 + (sube - 1) * np.sin(np.pi * t / d))
    elif forma == "sube": fm = f * (1 + (sube - 1) * t / d)
    else: fm = f * (1 + (sube - 1) * (1 - t / d))
    return np.sin(fase(fm)) * np.sin(np.pi * t / d) ** 1.5

def golpe_ruido(r, d, banda, tau):
    n = int(SR * d); return filtro(ruido(n, r), "bp", banda) * decaer(n, tau) * (1 - np.exp(-tt(n) / 0.001))

def soplo(r, d, banda, forma=0.6):
    n = int(SR * d); return filtro(ruido(n, r), "bp", banda) * np.sin(np.linspace(0, np.pi, n)) ** forma

def secuencia(partes, hueco):
    if hueco >= 0: return concat(partes, hueco)
    paso = [max(1, len(p) + int(SR * hueco)) for p in partes]; pos = np.cumsum([0] + paso[:-1])
    out = np.zeros(int(max(p0 + len(p) for p0, p in zip(pos, partes))))
    for p0, p in zip(pos, partes): out[p0:p0 + len(p)] += p
    return out

def nasal(x, fc=1100):
    return x + filtro(x, "bp", (fc * 0.8, fc * 1.25)) * 1.5

def bucle(x, cruce=0.4): return bucle_sin_costura(x, cruce)

# ---------- familias de vocalizaciones (k = tamaño: >1 más agudo/pequeño) ----------
def ladrido(r, k=1.0, agudo=False):
    f = 330 * k * (1.3 if agudo else 1)
    return voc(r, f, ((0, 1.0), (0.3, 1.25), (1, 0.75)), ("u", "a", "ə"), 0.13 / k ** 0.3, "h", escala=1.1 * k ** 0.5, aspero=0.25, brillo=1.2)

def aullido(r, k=1.0, d=1.3):
    return voc(r, 380 * k, ((0, 0.75), (0.25, 1.05), (0.7, 1.12), (1, 0.8)), ("u", "o", "u"), d, None, escala=1.0 * k ** 0.4, aliento=0.12, vibrato=0.012, vib_hz=5)

def gemido(r, k=1.0):
    return voc(r, 600 * k, ((0, 1.1), (0.5, 1.25), (1, 0.9)), ("i", "u"), 0.35, None, escala=1.2 * k ** 0.4, aliento=0.25)

def jadeo(r, k=1.0, d=6.0):
    n = int(SR * d); x = np.zeros(n); hz = 4.2 / k ** 0.2; p = 0; tog = 0
    while p < n:
        e = soplo(r, 0.11, (900 * k ** 0.4, 3500 * k ** 0.4), 0.8) * (1.0 if tog else 0.7); x[p:p + len(e)] += aj(e, len(x[p:p + len(e)])); tog ^= 1
        p += int(SR / hz / 2 * r.uniform(0.92, 1.08))
    return x

def maullido(r, k=1.0, tipo=0):
    if tipo == 0:
        x = voc(r, 520 * k, ((0, 0.9), (0.35, 1.25), (1, 0.8)), ("e", "a", "u"), 0.5, "m", escala=1.35, brillo=1.1)
        return x * curva(((0, 0.45), (0.4, 1.0), (1, 0.7)), len(x))
    if tipo == 1: return voc(r, 620 * k, ((0, 1.0), (1, 1.35)), ("e", "a"), 0.22, "m", escala=1.4)
    x = voc(r, 480 * k, ((0, 0.95), (0.5, 1.15), (1, 1.05)), ("ə", "u"), 0.3, "m", escala=1.3)  # trino "mrrp"
    return trem(x, 26, 0.7)

def ronroneo(r, k=1.0, d=6.0):
    n = int(SR * d); t = tt(n)
    pulsos = (0.5 + 0.5 * np.sin(2 * np.pi * 25 * k ** 0.3 * t)) ** 4
    resp = 0.55 + 0.45 * np.sin(2 * np.pi * t / 2.0) ** 2
    x = filtro(ruido(n, r, "marron"), "low", 600) * pulsos + glotal(np.full(n, 25.0 * k ** 0.3), r, 0.4) * 0.15
    return filtro(x, "low", 900) * resp

def rugido(r, k=1.0, d=0.9):
    x = voc(r, 120 * k, ((0, 0.9), (0.25, 1.15), (1, 0.7)), ("a", "o", "u"), d, "h", escala=0.75 * k ** 0.4, aspero=0.75, aliento=0.3, brillo=0.9)
    return saturar(x * 1.3, 1.6) + soplo(r, d, (200, 1500)) * 0.25

def bufido(r, k=1.0):
    return soplo(r, 0.22, (250 * k, 1800 * k), 0.4) + voc(r, 140 * k, ((0, 1), (1, 0.8)), ("o",), 0.18, None, escala=0.8, aspero=0.5, aliento=0.5) * 0.4

def mugido(r, k=1.0, d=1.1):
    return voc(r, 118 * k, ((0, 0.85), (0.3, 1.05), (0.8, 1.0), (1, 0.8)), ("u", "o", "ə"), d, "m", escala=0.8 * k ** 0.4, aspero=0.2, aliento=0.1, vibrato=0.006, brillo=1.15)

def gruno_nu(r, k=1.0):
    return voc(r, 105 * k, ((0, 1.0), (1, 0.75)), ("ə", "u"), 0.32, "g", escala=0.8, aspero=0.5)

def balido(r, k=1.0, d=0.6):
    x = voc(r, 330 * k, ((0, 0.95), (0.25, 1.1), (1, 0.85)), ("e", "æ", "e"), d, "m", escala=1.15, aliento=0.12, vibrato=0.04, vib_hz=7.5, brillo=1.2)
    return trem(x, 7.5, 0.55)

def relincho(r, k=1.0):
    d = 1.0; x = voc(r, 720 * k, ((0, 0.85), (0.12, 1.15), (0.45, 1.0), (1, 0.55)), ("i", "e", "a", "ə"), d, None, escala=1.3, aliento=0.2, vibrato=0.06, vib_hz=10, brillo=1.1)
    return trem(x, 11, 0.45)

def relinchito(r, k=1.0):  # "nicker" bajo y cariñoso
    return secuencia([voc(r, 160 * k, ((0, 1.1), (1, 0.9)), ("ə", "o"), 0.09, "h", escala=0.9, aspero=0.3, aliento=0.3) for _ in range(4)], 0.035)

def resoplido(r, k=1.0):
    a = soplo(r, 0.32, (300, 2600), 0.35) * trem(np.ones(int(SR * 0.32)), 28, 0.6)
    return a + golpe_ruido(r, 0.06, (200, 900), 0.02) * 0.5

def cebra_ladra(r, k=1.0):  # "kua-ja" entrecortado
    return secuencia([voc(r, 420 * k, ((0, 1.1), (1, 0.85)), ("a", "ə"), 0.1, "k", escala=1.1, aspero=0.35, aliento=0.35) for _ in range(3)] +
                     [voc(r, 300 * k, ((0, 1), (1, 0.8)), ("a",), 0.16, "h", escala=1.0, aliento=0.5)], 0.06)

def oink(r, k=1.0):
    return nasal(voc(r, 210 * k, ((0, 0.9), (0.3, 1.25), (1, 0.85)), ("o", "i"), 0.16, "n", escala=1.0, aspero=0.55, aliento=0.15), 900)

def grunido(r, k=1.0, d=0.35):
    return voc(r, 95 * k, ((0, 1.0), (1, 0.8)), ("ə", "o"), d, "h", escala=0.85 * k ** 0.4, aspero=0.6, aliento=0.3)

def olfateo(r, k=1.0, veces=4):
    return secuencia([soplo(r, 0.06, (1500 * k ** 0.4, 6000), 1.2) for _ in range(veces)], 0.05)

def trompeta(r, k=1.0):
    d = 1.0; n = int(SR * d); f = curva(((0, 0.8), (0.12, 1.25), (0.8, 1.2), (1, 0.9)), n) * 420 * k
    f = f * (1 + 0.02 * np.sin(2 * np.pi * 6.5 * tt(n)))
    x = glotal(f, r, brillo=1.9, jitter=0.02); x = formantes(x, ("æ", "a", "æ"), 1.5)
    x = saturar(nrm(x) * 1.6, 2.2) * env(n, 0.03, rel=0.25)
    return x + soplo(r, d, (1500, 6000), 0.5) * 0.12

def retumbo(r, k=1.0, d=0.9):
    return voc(r, 60 * k, ((0, 1), (0.5, 1.15), (1, 0.85)), ("o", "u"), d, None, escala=0.65, aspero=0.4, aliento=0.2)

def gruñido_oso(r, k=1.0, d=0.55):
    return voc(r, 135 * k, ((0, 0.9), (0.4, 1.15), (1, 0.8)), ("o", "ə"), d, "h", escala=0.85 * k ** 0.5, aspero=0.55 / k ** 0.3, aliento=0.25)

def balido_oso(r, k=1.0):  # cachorro / panda: "mwaa" balido suave
    return trem(voc(r, 360 * k, ((0, 1.0), (0.3, 1.15), (1, 0.8)), ("u", "a"), 0.4, "m", escala=1.25, aliento=0.2, vibrato=0.03, vib_hz=6.5), 6.5, 0.35)

def zumbido_feliz(r, k=1.0):  # "mmm" contento
    return voc(r, 170 * k, ((0, 0.95), (0.5, 1.1), (1, 1.0)), ("u",), 0.5, "m", escala=0.9, aliento=0.15) * 0.9

def cloqueo(r, k=1.0, veces=3):
    p = [voc(r, 400 * k, ((0, 1.1), (1, 0.9)), ("o",), 0.07, "b", escala=1.2, aspero=0.4, aliento=0.2) for _ in range(veces)]
    p.append(voc(r, 520 * k, ((0, 1.0), (0.3, 1.25), (1, 0.85)), ("a", "e"), 0.28, "b", escala=1.3, aspero=0.3))
    return secuencia(p, 0.08)

def pio_pollito(r, k=1.0, veces=3):
    return secuencia([pio(r, 3800 * k * r.uniform(0.95, 1.05), 0.09, 1.18, "baja") for _ in range(veces)], 0.07)

def cuac(r, k=1.0, veces=1):
    p = []
    for _ in range(veces):
        x = voc(r, 300 * k, ((0, 1.1), (1, 0.85)), ("æ", "a"), 0.18, "k", escala=1.4, aspero=0.45, brillo=1.8, aliento=0.1)
        p.append(saturar(nasal(nrm(x), 1400) * 0.8, 1.8))
    return secuencia(p, 0.07)

def rebuzno_pinguino(r, k=1.0):
    return secuencia([voc(r, 340 * k, ((0, 0.9), (0.5, 1.2), (1, 1.0)), ("a", "ə"), 0.16, "h", escala=1.15, aspero=0.4) for _ in range(3)], 0.05)

def graznido(r, k=1.0, d=0.32):  # loro
    x = voc(r, 650 * k, ((0, 1.0), (0.4, 1.2), (1, 0.9)), ("æ", "a"), d, "k", escala=1.6, aspero=0.6, aliento=0.3, brillo=1.6)
    return saturar(nrm(x) * 1.2, 1.6)

def silbido(r, k=1.0):
    return secuencia([pio(r, 1800 * k, 0.16, 1.3, "sube"), pio(r, 2300 * k, 0.22, 0.75, "baja")], 0.04)

def croar_tucan(r, k=1.0):
    return secuencia([voc(r, 260 * k, ((0, 1), (1, 0.9)), ("ə",), 0.06, "k", escala=1.3, aspero=0.6, aliento=0.3) for _ in range(5)], 0.03)

def siseo(r, d=0.6, banda=(2500, 9000)):
    return soplo(r, d, banda, 0.4)

def cascabel(r, d=1.6):
    n = int(SR * d); t = tt(n); x = crujido(n, r, 900, 0.0012, (3000, 11000))
    return x * (0.6 + 0.4 * np.sin(2 * np.pi * 9 * t)) * np.sin(np.pi * t / d) ** 0.3

def boom_avestruz(r, k=1.0):
    return voc(r, 70 * k, ((0, 1), (1, 0.9)), ("u",), 0.6, "m", escala=0.6, aliento=0.2)

def clarin_grulla(r, k=1.0):
    return secuencia([voc(r, 560 * k, ((0, 0.9), (0.3, 1.1), (1, 1.0)), ("o", "u"), 0.22, "k", escala=1.2, aspero=0.25, brillo=1.4) for _ in range(2)], 0.05)

def coo_correcaminos(r, k=1.0):
    return secuencia([voc(r, 420 * f, ((0, 1), (1, 0.95)), ("u",), 0.16, None, escala=1.1, aliento=0.2) for f in (1.0, 0.92, 0.84, 0.76)], 0.08)

def bip_bip(r, k=1.0):
    return secuencia([pio(r, 2200, 0.11, 1.15, "arco") * 0.9 + pio(r, 4400, 0.11, 1.15, "arco") * 0.2 for _ in range(2)], 0.09)

def chillido_roedor(r, k=1.0, veces=3):
    return secuencia([pio(r, 3000 * k * r.uniform(0.9, 1.1), 0.05, 1.3, "arco") for _ in range(veces)], 0.04)

def parloteo(r, k=1.0, d=0.6):  # ardilla / tanuki: castañeteo rápido
    n = int(SR * d); x = np.zeros(n); p = 0
    while p < n - 2000:
        e = pio(r, 2600 * k * r.uniform(0.85, 1.15), 0.025, 1.2) * 0.8 + golpe_ruido(r, 0.01, (3000, 8000), 0.002) * 0.5
        e = aj(e, min(len(e), n - p)); x[p:p + len(e)] += e; p += int(SR * r.uniform(0.04, 0.07))
    return x

def resoplo_pequeno(r, k=1.0):
    return secuencia([golpe_ruido(r, 0.05, (800 * k, 4000 * k), 0.015) for _ in range(3)], 0.06)

def chasquido(r, veces=4, f=(3000, 9000)):
    return secuencia([golpe_ruido(r, 0.015, f, 0.002) for _ in range(veces)], 0.05)

def mono_uh(r, k=1.0):
    p = [voc(r, 380 * k * (1 + 0.15 * i), ((0, 0.9), (1, 1.1)), ("u",), 0.15, "h", escala=1.2, aliento=0.25) for i in range(2)]
    p += [voc(r, 560 * k * (1 + 0.1 * i), ((0, 1.0), (0.5, 1.2), (1, 0.9)), ("a",), 0.14, "h", escala=1.3, aspero=0.3) for i in range(2)]
    return secuencia(p, 0.06)

def croar_rana(r, k=1.0):
    n = int(SR * 0.32); t = tt(n); f = 180 * k
    pulso = (np.sin(2 * np.pi * 38 * t) > 0.2).astype(float); pulso = filtro(pulso, "low", 300)
    x = formantes(glotal(np.full(n, f), r, 1.3), ("ə", "i"), 1.0) * pulso
    return x * np.sin(np.pi * t / 0.32) ** 0.5

def ladrido_foca(r, k=1.0, veces=3):
    return secuencia([voc(r, 300 * k, ((0, 1.1), (1, 0.85)), ("a", "ə"), 0.14, "h", escala=1.0, aspero=0.5, aliento=0.2) for _ in range(veces)], 0.1)

def blub(r, k=1.0, veces=3):
    return secuencia([burbuja(r.uniform(350, 650) * k, 0.07, r, 1.8) for _ in range(veces)], 0.06)

def aleteo_mariposa(r, d=0.5):
    n = int(SR * d); x = np.zeros(n); p = 0
    while p < n - 900:
        e = soplo(r, 0.025, (1500, 6000), 1.0); e = aj(e, min(len(e), n - p)); x[p:p + len(e)] += e; p += int(SR / 18)
    return x

def brillo_magico(r, k=1.0):
    notas = [1568, 1976, 2349, 3136]
    return secuencia([modos([f * k, f * k * 2.76], [0.4, 0.1], [0.25, 0.1], 0.3, r) for f in notas], -0.2)

def susurro_planta(r, d=0.8):
    return soplo(r, d, (900, 5000), 0.6) * trem(np.ones(int(SR * d)), 7, 0.5) + crujido(int(SR * d), r, 40, 0.003, (1500, 6000)) * 0.5

def crujido_madera(r):
    n = int(SR * 0.35); x = crujido(n, r, 120, 0.002, (600, 3000)) * np.sin(np.linspace(0, np.pi, n))
    return x + modos([310, 690], [0.2, 0.1], [0.05, 0.03], 0.35, r)

def mastica(r, k=1.0, veces=4, d=None):
    return secuencia([golpe_ruido(r, 0.07, (900 * k, 5000 * k), 0.02) * 0.8 + crujido(int(SR * 0.07), r, 200, 0.002, (2000, 7000)) * 0.4 for _ in range(veces)], 0.14)

def rumia(r, k=1.0, d=6.0):
    n = int(SR * d); x = np.zeros(n); p = 0
    while p < n - 6000:
        e = golpe_ruido(r, 0.12, (300 * k, 1800 * k), 0.04) * 0.7 + soplo(r, 0.12, (2000, 5000)) * 0.08
        e = aj(e, min(len(e), n - p)); x[p:p + len(e)] += e; p += int(SR * r.uniform(0.55, 0.7))
    return x

def ronquido(r, k=1.0, d=6.0):
    n = int(SR * d); x = np.zeros(n); per = 2.8 / k ** 0.3; p = 0
    while p < n:
        a = voc(r, 70 * k, ((0, 1), (1, 0.95)), ("o",), per * 0.45, None, escala=0.7 * k ** 0.4, aspero=0.8, aliento=0.6) * 0.8
        b = soplo(r, per * 0.35, (800, 3000), 0.8) * 0.25
        e = concat([a, b], 0.1); e = aj(e, min(len(e), n - p)); x[p:p + len(e)] += e; p += int(SR * per)
    return x

def gorgoteo_camello(r, k=1.0, d=0.9):
    x = voc(r, 90 * k, ((0, 0.9), (0.4, 1.15), (1, 0.75)), ("o", "a", "u"), d, "b", escala=0.75, aspero=0.8, aliento=0.3)
    return x + aj(secuencia([burbuja(r.uniform(150, 300), 0.06, r, 1.5) for _ in range(6)], 0.04), len(x)) * 0.4

def chirrido_capibara(r, k=1.0):
    return secuencia([voc(r, 900 * k, ((0, 1), (1, 1.1)), ("i",), 0.06, None, escala=1.6, aliento=0.3) for _ in range(3)], 0.07)

def clic_capibara(r, d=6.0):
    n = int(SR * d); x = ronroneo(r, 1.4, d) * 0.6
    return x + aj(chasquido(r, 6, (1500, 5000)), n) * 0.0 + salp(n, r, lambda: chasquido(r, 2, (1200, 4000)), 0.5)

def salp(n, r, gen, por_seg, g=1.0):
    x = np.zeros(n); k = max(1, int(por_seg * n / SR))
    for _ in range(k):
        e = gen(); p0 = r.integers(0, max(1, n - len(e))); x[p0:p0 + len(e)] += aj(e, len(x[p0:p0 + len(e)])) * g * r.uniform(0.5, 1.0)
    return x

def tambor_barriga(r, k=1.0):
    return secuencia([modos([90 * k, 150 * k], [0.8, 0.3], [0.08, 0.05], 0.18, r) + golpe_ruido(r, 0.03, (100, 600), 0.01) * 0.5 for _ in range(4)], 0.08)

def aplauso_aletas(r, veces=4):
    return secuencia([golpe_ruido(r, 0.06, (500, 4000), 0.012) + modos([420, 900], [0.3, 0.1], [0.02, 0.01], 0.06, r) for _ in range(veces)], 0.12)

def bostezo_suave(r, k=1.0):
    return voc(r, 260 * k, ((0, 1.2), (0.4, 1.0), (1, 0.7)), ("a", "o", "u"), 0.8, "h", escala=1.0 * k ** 0.4, aliento=0.45)

def golpe_pata(r, k=1.0):  # conejo: golpeteo con la pata trasera
    return modos([110 * k, 240 * k], [0.8, 0.3], [0.04, 0.02], 0.12, r) + golpe_ruido(r, 0.04, (150, 1200), 0.01) * 0.6

def risita(r, k=1.0, f=900):
    return secuencia([voc(r, f * k * (1 + 0.06 * i), ((0, 1.1), (1, 0.95)), ("i", "e"), 0.07, "h", escala=1.6, aliento=0.3) for i in range(4)], 0.05)

def ciervo_bala(r, k=1.0):
    return voc(r, 600 * k, ((0, 0.9), (0.3, 1.15), (1, 0.8)), ("e", "a"), 0.3, None, escala=1.3, aliento=0.3, vibrato=0.02)

def jirafa_hum(r, k=1.0):
    return voc(r, 95 * k, ((0, 0.95), (0.5, 1.05), (1, 0.95)), ("u", "o"), 1.1, "m", escala=0.7, aliento=0.3) * 0.9

def buitre_siseo(r, k=1.0):
    return siseo(r, 0.45, (1200, 6000)) + voc(r, 160 * k, ((0, 1), (1, 0.85)), ("ə",), 0.4, None, escala=0.9, aspero=0.8, aliento=0.6) * 0.4

def suricata_pio(r, k=1.0, veces=3):
    return secuencia([pio(r, 2400 * k * r.uniform(0.95, 1.05), 0.07, 1.4, "sube") for _ in range(veces)], 0.08)

def tortuga_hmf(r, k=1.0):
    return voc(r, 140 * k, ((0, 1), (1, 0.8)), ("u",), 0.18, "h", escala=0.9, aliento=0.5) + siseo(r, 0.15, (1500, 5000)) * 0.3

def armadillo_gru(r, k=1.0):
    return secuencia([voc(r, 260 * k, ((0, 1.05), (1, 0.9)), ("ə",), 0.06, "h", escala=1.1, aspero=0.5, aliento=0.4) for _ in range(3)], 0.05)

def escorpion_chirr(r, k=1.0):
    n = int(SR * 0.4); return crujido(n, r, 260, 0.0009, (3500, 10000)) * np.sin(np.linspace(0, np.pi, n)) ** 0.5

def lagartija_clic(r, k=1.0):
    return secuencia([pio(r, 4200, 0.03, 1.1) * 0.7 + golpe_ruido(r, 0.012, (3000, 9000), 0.002) for _ in range(5)], 0.06)

def rodadora_rebote(r):
    return modos([180, 410, 760], [0.4, 0.2, 0.1], [0.05, 0.03, 0.02], 0.2, r) + crujido(int(SR * 0.2), r, 200, 0.002, (1000, 6000)) * 0.6

for _n in list(globals()):
    _f = globals()[_n]
    if callable(_f) and getattr(_f, "__module__", None) == __name__ and _n not in ("S", "s_", "aj", "tt", "A", "L") and not isinstance(_f, type):
        globals()[_n] = s_(_f)
# ---------- pisadas compartidas ----------
def pisada(tipo, r):
    if tipo == "diminuto":
        return golpe_ruido(r, 0.04, (2500, 9000), 0.006) * 0.6 + golpe_ruido(r, 0.04, (600, 2000), 0.008) * 0.4
    if tipo == "pequeno":
        return golpe_ruido(r, 0.07, (300, 2500), 0.012) + crujido(int(SR * 0.07), r, 120, 0.002, (2000, 7000)) * 0.3
    if tipo == "zarpa":
        return golpe_ruido(r, 0.1, (150, 1600), 0.02) + golpe_ruido(r, 0.1, (2000, 6000), 0.006) * 0.25 + modos([90], [0.4], [0.03], 0.1, r)
    if tipo == "oso":
        return golpe_ruido(r, 0.16, (80, 900), 0.04) * 1.2 + modos([65, 120], [0.8, 0.3], [0.05, 0.03], 0.16, r) + golpe_ruido(r, 0.16, (1500, 5000), 0.012) * 0.2
    if tipo == "pezuna":
        f = r.uniform(380, 520); return modos([f, f * 2.3, f * 3.9], [0.5, 0.25, 0.1], [0.03, 0.02, 0.012], 0.12, r) + golpe_ruido(r, 0.12, (400, 4000), 0.01) * 0.8 + modos([110], [0.4], [0.04], 0.12, r)
    if tipo == "pezuna_grande":
        f = r.uniform(240, 330); return modos([f, f * 2.2, f * 3.7], [0.5, 0.25, 0.1], [0.04, 0.025, 0.015], 0.18, r) + golpe_ruido(r, 0.18, (200, 2500), 0.02) + modos([75], [0.8], [0.06], 0.18, r)
    if tipo == "pesado":
        n = int(SR * 0.4); return modos([42, 68, 110], [1.0, 0.5, 0.25], [0.12, 0.08, 0.05], 0.4, r) + golpe_ruido(r, 0.4, (60, 700), 0.08) * 1.2 + golpe_ruido(r, 0.4, (800, 3000), 0.02) * 0.2
    if tipo == "ave":
        return golpe_ruido(r, 0.05, (1500, 6000), 0.006) * 0.7 + modos([r.uniform(1800, 2600)], [0.2], [0.01], 0.05, r)
    if tipo == "ave_grande":
        return golpe_ruido(r, 0.1, (250, 2500), 0.02) + golpe_ruido(r, 0.06, (2500, 7000), 0.005) * 0.4
    if tipo == "palmipedo":
        return golpe_ruido(r, 0.08, (500, 3500), 0.015) + modos([r.uniform(600, 800)], [0.2], [0.012], 0.08, r)
    if tipo == "pinguino":
        return golpe_ruido(r, 0.08, (800, 6000), 0.02) * 0.6 + crujido(int(SR * 0.1), r, 300, 0.002, (2500, 8000)) * 0.6
    if tipo == "reptante":
        return soplo(r, 0.45, (1500, 7000), 0.8) * 0.6 + crujido(int(SR * 0.45), r, 60, 0.003, (1000, 5000)) * 0.4
    if tipo == "salto":
        return golpe_ruido(r, 0.12, (100, 1200), 0.025) + modos([95], [0.5], [0.04], 0.12, r) + golpe_ruido(r, 0.12, (2000, 6000), 0.008) * 0.2
    if tipo == "alas":
        n = int(SR * 0.28); w = soplo(r, 0.28, (150, 1500), 1.5) * 1.0 + soplo(r, 0.28, (1500, 5000), 2.0) * 0.25
        return w
    if tipo == "alas_peq":
        return secuencia([soplo(r, 0.06, (600, 4000), 1.2) for _ in range(3)], 0.0)
    if tipo == "nado":
        return mezclar(soplo(r, 0.35, (300, 3000), 0.5) * 0.7, aj(secuencia([burbuja(r.uniform(400, 900), 0.05, r, 1.7) for _ in range(5)], 0.02), int(SR * 0.35)) * 0.5)
    if tipo == "aleteo_mariposa":
        return aleteo_mariposa(r, 0.25)
    if tipo == "insecto":
        return chasquido(r, 3, (4000, 11000))
    if tipo == "rodar":
        return rodadora_rebote(r)
    raise ValueError(tipo)
pisada = s_(pisada)

OBJ_PASO = {"diminuto": -27, "pequeno": -25, "zarpa": -23, "oso": -21, "pezuna": -22, "pezuna_grande": -20, "pesado": -18,
            "ave": -26, "ave_grande": -23, "palmipedo": -24, "pinguino": -24, "reptante": -26, "salto": -23,
            "alas": -22, "alas_peq": -25, "nado": -23, "aleteo_mariposa": -27, "insecto": -28, "rodar": -24}

# ---------- 62 animales ----------
# voces: 3 vocalizaciones (voz_1..3), feliz: interacción, extra: {clip: generador}, pasos: set(s), amb: bucle de ambiente
def A(voces, feliz, pasos, extra=None, amb=None, asustado=None): return dict(voces=voces, feliz=feliz, pasos=pasos, extra=extra or {}, amb=amb, asustado=asustado)
L = lambda f, *a, **kw: (lambda r: f(r, *a, **kw))

AN = {
 "perro": A([L(ladrido, 1.0), L(ladrido, 1.0, True), L(gemido, 0.9)], lambda r: secuencia([ladrido(r, 1.1, True), ladrido(r, 1.15, True)], 0.08), "zarpa", {"aullar": L(aullido, 1.0), "jadear": L(jadeo, 1.0, 4.0)}, L(jadeo, 1.0)),
 "coyote": A([L(ladrido, 1.1, True), L(aullido, 1.1, 1.0), L(gemido, 1.0)], lambda r: secuencia([ladrido(r, 1.3, True)] * 1 + [aullido(r, 1.25, 0.5)], 0.05), "zarpa", {"aullar": L(aullido, 1.15, 1.6), "jadear": L(jadeo, 1.1, 4.0)}),
 "zorro": A([lambda r: voc(r, 700, ((0, 0.9), (0.3, 1.3), (1, 0.8)), ("a", "e"), 0.22, "k", escala=1.4, aspero=0.4), L(ladrido, 1.4, True), L(risita, 1.0, 700)], L(risita, 1.1, 800), "zarpa", {"aullar": L(aullido, 1.3, 1.0), "jadear": L(jadeo, 1.3, 4.0)}),
 "zorroartico": A([lambda r: voc(r, 760, ((0, 0.9), (0.3, 1.3), (1, 0.85)), ("e", "i"), 0.2, "k", escala=1.45, aspero=0.35), L(ladrido, 1.5, True), L(risita, 1.1, 760)], L(risita, 1.2, 860), "zarpa", {"aullar": L(aullido, 1.4, 1.0), "jadear": L(jadeo, 1.3, 4.0)}),
 "fenec": A([L(chillido_roedor, 0.7, 2), L(ladrido, 1.9, True), L(risita, 1.4, 900)], L(risita, 1.5, 1000), "pequeno", {"jadear": L(jadeo, 1.8, 4.0)}),
 "gato": A([L(maullido, 1.0, 0), L(maullido, 1.0, 1), L(maullido, 1.0, 2)], L(maullido, 1.1, 2), "pequeno", {}, L(ronroneo, 1.0)),
 "jaguar": A([L(rugido, 1.2, 0.7), L(bufido, 1.0), lambda r: secuencia([grunido(r, 1.5, 0.12) for _ in range(4)], 0.12)], lambda r: ronroneo(r, 0.7, 1.4), "zarpa", {"rugir": L(rugido, 1.1, 1.0)}),
 "leon": A([L(rugido, 1.0, 0.9), L(bufido, 0.9), L(grunido, 1.2, 0.4)], lambda r: ronroneo(r, 0.6, 1.4), "oso", {"rugir": L(rugido, 0.95, 1.3)}),
 "leona": A([L(rugido, 1.15, 0.8), L(bufido, 1.0), L(grunido, 1.35, 0.35)], lambda r: ronroneo(r, 0.7, 1.4), "zarpa", {"rugir": L(rugido, 1.1, 1.1)}),
 "vaca": A([L(mugido, 1.0), L(mugido, 1.15, 0.6), L(resoplido)], L(mugido, 1.3, 0.4), "pezuna_grande", {}, L(rumia, 1.0)),
 "longhorn": A([L(mugido, 0.85), L(mugido, 0.95, 0.7), L(resoplido)], L(mugido, 1.1, 0.4), "pezuna_grande", {}, L(rumia, 0.9)),
 "nu": A([L(gruno_nu, 1.0), L(gruno_nu, 1.2), L(resoplido)], lambda r: secuencia([gruno_nu(r, 1.35)] * 2, 0.1), "pezuna_grande", {}, L(rumia, 1.0)),
 "cabra": A([L(balido, 1.15), L(balido, 1.3, 0.35), L(resoplido)], L(balido, 1.45, 0.3), "pezuna", {"balar": L(balido, 1.2, 0.8)}),
 "oveja": A([L(balido, 0.85), L(balido, 1.0, 0.4), L(olfateo, 1.0, 3)], L(balido, 1.15, 0.3), "pezuna", {"balar": L(balido, 0.9, 0.8)}),
 "caballo": A([L(relincho, 1.0), L(relinchito, 1.0), L(resoplido)], L(relinchito, 1.15), "pezuna_grande", {"resoplar": L(resoplido), "encabritarse": L(relincho, 1.05)}),
 "mustang": A([L(relincho, 1.05), L(relinchito, 1.05), L(resoplido)], L(relinchito, 1.2), "pezuna_grande", {"resoplar": L(resoplido), "encabritarse": L(relincho, 1.1)}),
 "cebra": A([L(cebra_ladra, 1.0), L(relinchito, 1.2), L(resoplido)], L(cebra_ladra, 1.15), "pezuna", {"resoplar": L(resoplido)}),
 "reno": A([L(grunido, 1.3, 0.3), lambda r: secuencia([grunido(r, 1.5, 0.12) for _ in range(3)], 0.08), L(resoplido)], L(ciervo_bala, 0.7), "pezuna", {"resoplar": L(resoplido), "encabritarse": L(grunido, 1.4, 0.4)}),
 "ciervo": A([L(ciervo_bala, 1.0), L(ciervo_bala, 1.2), L(olfateo, 1.0, 3)], L(ciervo_bala, 1.35), "pezuna", {}),
 "jirafa": A([L(jirafa_hum, 1.0), L(resoplido), L(olfateo, 0.8, 3)], lambda r: jirafa_hum(r, 1.3) * 0.9, "pezuna_grande", {}, L(rumia, 0.8)),
 "camello": A([L(gorgoteo_camello, 1.0), L(gorgoteo_camello, 1.15, 0.6), L(resoplido)], L(zumbido_feliz, 0.7), "pezuna_grande", {}, L(rumia, 0.9)),
 "camellito": A([L(gorgoteo_camello, 1.6, 0.6), L(balido, 0.9, 0.4), L(resoplido)], L(zumbido_feliz, 1.2), "pezuna", {}, L(rumia, 1.2)),
 "capibara": A([L(chirrido_capibara, 1.0), lambda r: secuencia([grunido(r, 1.8, 0.1) for _ in range(3)], 0.1), L(olfateo, 1.0, 3)], L(chirrido_capibara, 1.1), "pequeno", {}, L(clic_capibara)),
 "cerdo": A([L(oink, 1.0), lambda r: secuencia([oink(r, 1.1) for _ in range(3)], 0.08), L(olfateo, 0.9, 5)], lambda r: secuencia([oink(r, 1.3) for _ in range(2)], 0.06), "pezuna", {"hozar": L(olfateo, 0.9, 6)}),
 "jabali": A([L(grunido, 1.3, 0.3), lambda r: secuencia([oink(r, 0.8) for _ in range(2)], 0.1), L(olfateo, 0.8, 5)], lambda r: secuencia([oink(r, 1.0) for _ in range(3)], 0.06), "pezuna", {"hozar": L(olfateo, 0.8, 6)}),
 "elefante": A([L(trompeta, 1.0), L(retumbo, 1.0), L(resoplido)], lambda r: trompeta(r, 1.2)[: int(SR * 0.5)], "pesado", {"trompeta": L(trompeta, 1.0)}),
 "elefantito": A([L(trompeta, 1.4), L(retumbo, 1.6, 0.5), L(gemido, 0.6)], lambda r: trompeta(r, 1.6)[: int(SR * 0.45)], "pezuna_grande", {"trompeta": L(trompeta, 1.45)}),
 "rinoceronte": A([L(grunido, 0.9, 0.4), L(resoplido), L(retumbo, 1.3, 0.6)], lambda r: secuencia([grunido(r, 1.2, 0.15)] * 2, 0.08), "pesado", {}),
 "oso": A([L(gruñido_oso, 1.0), L(bufido, 0.8), L(olfateo, 0.8, 4)], L(zumbido_feliz, 0.8), "oso", {}, L(ronquido, 1.0)),
 "osopolar": A([L(gruñido_oso, 0.95), L(bufido, 0.75), L(olfateo, 0.8, 4)], L(zumbido_feliz, 0.75), "oso", {}, L(ronquido, 0.95)),
 "osezno": A([L(balido_oso, 1.0), L(gruñido_oso, 2.0, 0.3), L(olfateo, 1.3, 3)], L(balido_oso, 1.15), "zarpa", {}, L(ronquido, 1.8)),
 "oseznopolar": A([L(balido_oso, 1.05), L(gruñido_oso, 2.1, 0.3), L(olfateo, 1.3, 3)], L(balido_oso, 1.2), "zarpa", {}, L(ronquido, 1.8)),
 "panda": A([L(balido_oso, 0.75), L(gruñido_oso, 1.3, 0.4), L(mastica, 0.9)], L(zumbido_feliz, 1.0), "oso", {"comer_bambu": L(mastica, 0.9, 6)}, L(ronquido, 1.1)),
 "pandita": A([L(balido_oso, 1.15), L(chillido_roedor, 0.5, 2), L(mastica, 1.2)], L(balido_oso, 1.3), "zarpa", {"comer_bambu": L(mastica, 1.2, 6)}, L(ronquido, 1.9)),
 "gallina": A([L(cloqueo, 1.0), lambda r: secuencia([voc(r, 380, ((0, 1.1), (1, 0.9)), ("o",), 0.07, "b", escala=1.2, aspero=0.4) for _ in range(4)], 0.1), L(cloqueo, 1.1, 2)], L(cloqueo, 1.15, 2), "ave", {"poner_huevo": L(cloqueo, 1.05, 5)}, L(lambda r: salp(int(SR * 8.4), r, lambda: voc(r, 380 * r.uniform(0.9, 1.1), ((0, 1.1), (1, 0.9)), ("o",), 0.07, "b", escala=1.2, aspero=0.4), 0.6))),
 "pollito": A([L(pio_pollito, 1.0), L(pio_pollito, 1.05, 5), L(pio_pollito, 0.92, 2)], L(pio_pollito, 1.1, 4), "diminuto", {}),
 "pato": A([L(cuac, 1.0), L(cuac, 1.0, 3), L(cuac, 1.1, 2)], L(cuac, 1.15, 2), "palmipedo", {"nadar": lambda r: pisada("nado", r)}),
 "patito": A([L(pio_pollito, 0.85, 3), L(cuac, 1.9), L(pio_pollito, 0.8, 5)], L(pio_pollito, 0.9, 4), "palmipedo", {"nadar": lambda r: pisada("nado", r)}),
 "pinguino": A([L(rebuzno_pinguino, 1.0), L(rebuzno_pinguino, 1.25), L(cuac, 0.8)], L(rebuzno_pinguino, 1.3), "pinguino", {"nadar": lambda r: pisada("nado", r), "deslizar": lambda r: soplo(r, 0.8, (1500, 7000), 0.6), "tirarse_panza": lambda r: soplo(r, 0.8, (1500, 7000), 0.6)}),
 "loro": A([L(graznido, 1.0), L(silbido, 1.0), L(risita, 1.6, 900)], L(silbido, 1.15), "ave", {"volar": lambda r: pisada("alas", r)}),
 "tucan": A([L(croar_tucan, 1.0), L(croar_tucan, 1.2), L(graznido, 0.6, 0.2)], L(croar_tucan, 1.35), "ave", {"volar": lambda r: pisada("alas", r)}),
 "buitre": A([L(buitre_siseo, 1.0), L(grunido, 1.8, 0.3), L(siseo, 0.4, (1000, 5000))], L(grunido, 2.0, 0.2), "ave_grande", {"volar": lambda r: pisada("alas", r)}),
 "avestruz": A([L(boom_avestruz, 1.0), L(siseo, 0.5, (1500, 6000)), L(grunido, 1.6, 0.25)], L(boom_avestruz, 1.3), "ave_grande", {}),
 "grulla": A([L(clarin_grulla, 1.0), L(clarin_grulla, 1.15), lambda r: voc(r, 620, ((0, 1), (1, 0.9)), ("o",), 0.2, "k", escala=1.2, aspero=0.25)], L(clarin_grulla, 1.25), "ave_grande", {"danza_grulla": L(clarin_grulla, 1.1)}),
 "correcaminos": A([L(coo_correcaminos, 1.0), L(chasquido, 6, (2000, 6000)), L(coo_correcaminos, 1.15)], L(bip_bip), "ave", {"bip_bip": L(bip_bip)}),
 "conejo": A([L(chillido_roedor, 1.0, 2), L(olfateo, 1.6, 4), L(golpe_pata, 1.0)], lambda r: secuencia([golpe_ruido(r, 0.03, (2000, 7000), 0.005) for _ in range(3)], 0.07) + 0, "salto", {"binky": L(chillido_roedor, 1.1, 2)}),
 "liebre": A([L(chillido_roedor, 0.9, 2), L(olfateo, 1.5, 4), L(golpe_pata, 0.9)], L(chillido_roedor, 1.0, 3), "salto", {"binky": L(chillido_roedor, 1.0, 2)}),
 "rana": A([L(croar_rana, 1.0), lambda r: secuencia([croar_rana(r, 1.1)] * 2, 0.12), L(croar_rana, 0.8)], L(croar_rana, 1.3), "salto", {"croar": lambda r: secuencia([croar_rana(r, 1.0)] * 2, 0.15), "atrapar_mosca": lambda r: golpe_ruido(r, 0.06, (1500, 6000), 0.01)}),
 "ardilla": A([L(parloteo, 1.0), L(chillido_roedor, 1.1, 4), L(parloteo, 1.2, 0.35)], L(chillido_roedor, 1.2, 3), "diminuto", {"comer_nuez": L(mastica, 1.6, 5)}),
 "armadillo": A([L(armadillo_gru, 1.0), L(olfateo, 1.3, 5), L(armadillo_gru, 1.2)], L(armadillo_gru, 1.35), "pequeno", {"rodar_bola": lambda r: rodadora_rebote(r), "hacerse_bola": lambda r: crujido_madera(r)}),
 "erizo": A([L(olfateo, 1.8, 5), L(chillido_roedor, 0.9, 2), L(resoplo_pequeno, 1.3)], L(chillido_roedor, 1.0, 3), "diminuto", {"hacerse_bola": lambda r: crujido(int(SR * 0.3), r, 300, 0.002, (2000, 8000)), "rodar_bola": lambda r: crujido(int(SR * 0.4), r, 200, 0.002, (1500, 7000))}),
 "escorpion": A([L(escorpion_chirr), L(chasquido, 4, (3000, 9000)), L(siseo, 0.25, (4000, 10000))], L(chasquido, 6, (4000, 10000)), "insecto", {"pinzas": L(chasquido, 3, (2500, 8000)), "aguijon": lambda r: golpe_ruido(r, 0.05, (2000, 8000), 0.008)}),
 "lagartija": A([L(lagartija_clic), L(siseo, 0.2, (3000, 9000)), L(chillido_roedor, 1.4, 2)], L(lagartija_clic), "diminuto", {}),
 "mono": A([L(mono_uh, 1.0), L(risita, 1.0, 700), L(chillido_roedor, 0.4, 3)], L(risita, 1.1, 760), "pequeno", {"aplaudir": L(aplauso_aletas, 4), "rascarse_cabeza": lambda r: soplo(r, 0.5, (2000, 7000), 0.6) * trem(np.ones(int(SR * 0.5)), 9, 0.8)}),
 "tanuki": A([L(parloteo, 0.7, 0.5), L(gemido, 1.2), L(olfateo, 1.4, 4)], L(risita, 1.0, 650), "pequeno", {"tambor_barriga": L(tambor_barriga, 1.0)}),
 "tortuga": A([L(tortuga_hmf, 1.0), L(siseo, 0.25, (1500, 5000)), L(tortuga_hmf, 1.3)], L(zumbido_feliz, 1.3), "pequeno", {"esconderse": lambda r: crujido_madera(r), "salir": lambda r: crujido_madera(r)}),
 "suricata": A([L(suricata_pio, 1.0), L(parloteo, 1.1, 0.4), L(suricata_pio, 1.15, 2)], L(suricata_pio, 1.2, 4), "diminuto", {"vigilar": L(suricata_pio, 1.3, 2), "excavar": lambda r: crujido(int(SR * 0.6), r, 160, 0.003, (800, 5000))}),
 "foca": A([L(ladrido_foca, 1.0), L(ladrido_foca, 1.15, 2), L(resoplido)], L(ladrido_foca, 1.3, 3), "pinguino", {"aplaudir": L(aplauso_aletas, 4), "nadar": lambda r: pisada("nado", r), "idle_bostezo": L(bostezo_suave, 0.6)}),
 "koi": A([L(blub, 1.0), L(blub, 1.3, 2), lambda r: burbuja(500, 0.1, r, 2.2)], L(blub, 1.5, 4), "nado", {"idle_burbujas": L(blub, 1.1, 5), "idle_coletazo": lambda r: pisada("nado", r)}, L(lambda r: salp(int(SR * 8.4), r, lambda: burbuja(r.uniform(400, 1000), r.uniform(0.03, 0.07), r, 1.8), 1.5) + filtro(ruido(int(SR * 8.4), r, "rosa"), "low", 700) * 0.1)),
 "mariposa": A([L(brillo_magico, 1.0), L(aleteo_mariposa, 0.5), L(brillo_magico, 1.3)], L(brillo_magico, 1.5), "aleteo_mariposa", {"volar": L(aleteo_mariposa, 0.5)}),
 "rodadora": A([L(susurro_planta, 0.8), L(crujido_madera), L(rodadora_rebote)], lambda r: brillo_magico(r, 0.6), "rodar", {"rodar": L(rodadora_rebote), "idle_rafaga": L(susurro_planta, 1.2), "saltito": L(rodadora_rebote)}, L(lambda r: soplo(r, 8.5, (300, 2500), 0.05) * 0.5 + crujido(int(SR * 8.5), r, 15, 0.003, (1500, 6000)))),
 "serpiente": A([L(siseo, 0.7), L(cascabel, 1.0), L(siseo, 0.3, (3500, 10000))], L(siseo, 0.4, (2500, 7000)), "reptante", {"cascabel": L(cascabel, 1.8), "atacar": lambda r: siseo(r, 0.25, (2000, 9000)) + golpe_ruido(r, 0.25, (200, 2000), 0.03)}),
}
# vuelo/nado adicional por especie (además del set de pisadas en tierra)
EXTRA_SETS = {"loro": ["alas"], "tucan": ["alas"], "buitre": ["alas"], "pato": ["nado", "alas_peq"], "patito": ["nado"], "pinguino": ["nado"], "foca": ["nado"],
              "gallina": ["alas_peq"], "pollito": ["alas_peq"], "avestruz": ["alas_peq"], "grulla": ["alas"], "correcaminos": ["alas_peq"]}

TALLA_COMER = {"pequeno": ["ardilla", "armadillo", "conejo", "erizo", "escorpion", "fenec", "gato", "lagartija", "liebre", "mono", "pollito", "rana", "suricata", "tanuki", "tortuga", "patito", "pandita", "osezno", "oseznopolar", "koi", "mariposa", "rodadora", "serpiente", "loro", "tucan", "correcaminos", "gallina", "pato", "pinguino", "zorro", "zorroartico", "capibara"]}

def semilla(nombre): return zlib.crc32(nombre.encode()) & 0xFFFFFFFF

def generar_comun():
    for tipo in OBJ_PASO:
        r = rng(semilla("paso_" + tipo))
        for i in range(3):
            guardar(pisada(tipo, r), f"{OUT}/_comun/pasos/{tipo}_{i+1}", OBJ_PASO[tipo])
    r = rng(7)
    guardar(mastica(r, 1.6, 4), f"{OUT}/_comun/comer_pequeno", -22)
    guardar(mastica(r, 0.7, 4), f"{OUT}/_comun/comer_grande", -20)
    guardar(bucle(ronquido(r, 1.8, 8.4)), f"{OUT}/_comun/dormir_pequeno_bucle", -28, True)
    guardar(bucle(ronquido(r, 0.9, 8.4)), f"{OUT}/_comun/dormir_grande_bucle", -26, True)
    guardar(secuencia([pio(r, 2600, 0.05, 1.3)] * 2, 0.02) * 0.5 + 0, f"{OUT}/_comun/sacudir", -24) if False else None
    n = int(SR * 0.45); guardar(soplo(r, 0.45, (800, 6000), 0.5) * trem(np.ones(n), 14, 0.8), f"{OUT}/_comun/sacudirse", -24)

def generar(nombre, a):
    r = rng(semilla(nombre)); base = f"{OUT}/{nombre}"
    for i, g in enumerate(a["voces"]): guardar(g(r), f"{base}/voz_{i+1}", -16)
    guardar(a["feliz"](r), f"{base}/feliz", -16)
    for clip, g in a["extra"].items():
        x = g(r)
        largo = len(x) / SR > 3
        guardar(bucle(x) if largo else x, f"{base}/{clip}" + ("_bucle" if largo else ""), -22 if largo else -17, largo)
    if a["amb"]:
        x = recortar_silencio(np.asarray(a["amb"](r)), -45)
        guardar(bucle(x), f"{base}/ambiente_bucle", -28, True)

if __name__ == "__main__":
    nombres = sys.argv[1:] or list(AN)
    if not sys.argv[1:]: generar_comun()
    for k in nombres: generar(k, AN[k]); print("ok", k, flush=True)
    os.makedirs(f"{B}/qa", exist_ok=True)
    json.dump(REG, open(f"{B}/qa/registro_animales{'_' + '_'.join(sys.argv[1:]) if sys.argv[1:] else ''}.json", "w"), indent=0)
    json.dump({k: dict(pasos=v["pasos"], extra_pasos=EXTRA_SETS.get(k, []), extra=list(v["extra"]), amb=bool(v["amb"])) for k, v in AN.items()}, open(f"{B}/qa/animales_mapa.json", "w"), indent=1)
