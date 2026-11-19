# Núcleo de síntesis: todo el audio de Mixing Line sale de aquí (fuentes propias, sin muestras externas).
import numpy as np
from scipy import signal
SR = 44100
def t_(d): return np.arange(int(SR * d)) / SR
def rng(seed): return np.random.default_rng(seed)

def curva(puntos, n):
    """puntos [(x0..1, valor)] -> curva de n muestras (interp. suave)"""
    xs = np.array([p[0] for p in puntos]); ys = np.array([p[1] for p in puntos])
    x = np.linspace(0, 1, n)
    return np.interp(x, xs, ys)

def fase(f):  # f: array de Hz -> fase acumulada
    return 2 * np.pi * np.cumsum(f) / SR

def glotal(f0, r, brillo=1.0, jitter=0.01, shimmer=0.05):
    """tren de pulsos glotales band-limited (suma de armónicos con caída)"""
    n = len(f0)
    f = f0 * (1 + jitter * signal.lfilter([1], [1, -0.995], r.standard_normal(n)) * 0.05)
    ph = fase(f)
    out = np.zeros(n)
    nyq = SR / 2
    for k in range(1, 60):
        amp = (1.0 / k ** (1.6 - 0.5 * brillo))
        mask = (k * f < nyq * 0.9)
        if not mask.any(): break
        out += amp * np.sin(k * ph) * mask
    out *= 1 + shimmer * np.sin(fase(np.full(n, 5.3)) + r.random() * 6)
    return out

def biquad_bp(x, fc, q):
    """banda pasante variable (fc puede ser array) con un estado SVF"""
    n = len(x); fc = np.broadcast_to(np.asarray(fc, float), (n,))
    y = np.zeros(n); lp = bp = 0.0
    g = np.tan(np.pi * np.clip(fc, 20, SR * 0.45) / SR)
    k = 1.0 / q
    for i in range(n):
        gi = g[i]
        hp = (x[i] - (k + gi) * bp - lp) / (1 + gi * (k + gi))
        bp2 = gi * hp + bp
        lp = gi * bp2 + lp + gi * (gi * hp)  # aproximación estable
        bp = bp2
        y[i] = bp
    return y

def resonador(x, fc, bw, bloque=64):
    """resonador de 2 polos con fc variable: coeficientes por bloques con estado continuo"""
    n = len(x); fc = np.broadcast_to(np.asarray(fc, float), (n,)); bw = np.broadcast_to(np.asarray(bw, float), (n,))
    y = np.zeros(n); zi = np.zeros(2)
    for i0 in range(0, n, bloque):
        i1 = min(n, i0 + bloque); m = (i0 + i1) // 2
        R = np.exp(-np.pi * bw[m] / SR); th = 2 * np.pi * min(fc[m], SR * 0.45) / SR
        a = [1, -2 * R * np.cos(th), R * R]
        y[i0:i1], zi = signal.lfilter([1 - R], a, x[i0:i1], zi=zi)
    return y

VOCALES = {  # F1 F2 F3 (voz de referencia ~ adulto medio)
    "a": (800, 1250, 2600), "e": (500, 1800, 2550), "i": (320, 2250, 2900),
    "o": (520, 900, 2450), "u": (340, 750, 2350), "ə": (550, 1400, 2500), "æ": (680, 1700, 2500),
}

def formantes(src, vocal_seq, escala=1.0, anchos=(90, 110, 160), mezcla=(1.0, 0.6, 0.25)):
    """filtra src con 3 formantes que se mueven por la secuencia de vocales"""
    n = len(src)
    F = []
    for j in range(3):
        pts = [(i / max(1, len(vocal_seq) - 1), VOCALES[v][j] * escala) for i, v in enumerate(vocal_seq)]
        F.append(curva(pts, n))
    out = np.zeros(n)
    for j in range(3):
        out += mezcla[j] * resonador(src, F[j], anchos[j] * (0.8 + 0.4 * escala))
    return out

def ruido(n, r, color="blanco"):
    x = r.standard_normal(n)
    if color == "rosa":
        b, a = [0.049922035, -0.095993537, 0.050612699, -0.004408786], [1, -2.494956002, 2.017265875, -0.522189400]
        x = signal.lfilter(b, a, x) * 6
    elif color == "marron":
        x = signal.lfilter([1], [1, -0.995], x) * 0.08
    return x

def filtro(x, tipo, f, orden=2):
    if tipo == "bp":
        b, a = signal.butter(orden, [max(20, f[0]) / (SR / 2), min(SR / 2 * 0.98, f[1]) / (SR / 2)], "band")
    else:
        b, a = signal.butter(orden, min(0.98, max(20, f) / (SR / 2)), tipo)
    return signal.lfilter(b, a, x)

def env(n, a=0.005, d=None, s=1.0, rel=0.03, forma="exp"):
    e = np.ones(n)
    na = max(1, int(a * SR)); nr = max(1, int(rel * SR))
    e[:na] = np.linspace(0, 1, na) ** 1.5
    if nr < n: e[-nr:] *= np.linspace(1, 0, nr) ** 2
    return e

def decaer(n, tau):
    return np.exp(-np.arange(n) / (SR * tau))

def modos(freqs, amps, taus, d, r, golpe=0.002):
    """síntesis modal (madera, cristal, metal, piedra)"""
    n = int(SR * d); t = np.arange(n) / SR; out = np.zeros(n)
    for f, a, tau in zip(freqs, amps, taus):
        out += a * np.sin(2 * np.pi * f * t + r.random() * 6) * np.exp(-t / tau)
    exc = np.exp(-t / golpe)
    return out * (1 - np.exp(-t / 0.0007)) + 0.0 * exc

def crujido(n, r, densidad=60, tau=0.004, fc=(1500, 7000)):
    """impulsos aleatorios filtrados (chisporroteo, crepitar)"""
    x = np.zeros(n)
    k = r.poisson(densidad * n / SR)
    pos = r.integers(0, n, k)
    x[pos] = r.standard_normal(k) * r.random(k) ** 2
    ker = np.exp(-np.arange(int(SR * tau * 4)) / (SR * tau))
    x = np.convolve(x, ker)[:n]
    return filtro(x, "bp", fc)

def burbuja(f0, d, r, sube=1.6):
    n = int(SR * d); tt = np.arange(n) / SR
    f = f0 * (1 + (sube - 1) * (tt / d) ** 0.7)
    return np.sin(fase(f)) * np.exp(-tt / (d * 0.35)) * (1 - np.exp(-tt / 0.002))

def peine(x, retardo_s, fb=0.6):
    d = max(1, int(retardo_s * SR)); y = np.copy(x)
    for i in range(d, len(x)): y[i] += fb * y[i - d]
    return y

def coro(x, r, prof=0.004, vel=0.8, mezcla=0.5):
    n = len(x); idx = np.arange(n)
    lfo = (np.sin(2 * np.pi * vel * idx / SR + r.random() * 6) * 0.5 + 0.5) * prof * SR + 20
    j = np.clip(idx - lfo, 0, n - 1)
    return x * (1 - mezcla) + np.interp(j, idx, x) * mezcla

def reverb_corta(x, r, tam=0.06, cola=0.25, mezcla=0.2):
    n = int(SR * (tam + cola * 3)); t = np.arange(n) / SR
    ir = r.standard_normal(n) * np.exp(-t / cola) * (t > tam * 0.15)
    ir = filtro(ir, "low", 6000); ir /= np.sqrt((ir ** 2).sum()) + 1e-9
    w = signal.fftconvolve(x, ir)[: len(x) + int(SR * cola * 2)]
    seco = np.concatenate([x, np.zeros(len(w) - len(x))])
    return seco * (1 - mezcla) + w * mezcla * 0.6

def anillo(x, f, prof=0.5):
    t = np.arange(len(x)) / SR
    return x * (1 - prof + prof * np.sin(2 * np.pi * f * t))

def saturar(x, k=2.0):
    return np.tanh(k * x) / np.tanh(k)

def triturar(x, bits=6, sh=4):
    y = np.repeat(x[::sh], sh)[: len(x)]
    q = 2 ** bits
    return np.round(y * q) / q

def concat(partes, hueco=0.0):
    out = []
    for i, p in enumerate(partes):
        out.append(p)
        if hueco and i < len(partes) - 1: out.append(np.zeros(int(SR * hueco)))
    return np.concatenate(out) if out else np.zeros(1)

def mezclar(*capas):
    n = max(len(c) for c in capas)
    out = np.zeros(n)
    for c in capas: out[: len(c)] += c
    return out

def recortar_silencio(x, umbral_db=-50):
    a = np.abs(x); th = a.max() * 10 ** (umbral_db / 20)
    idx = np.where(a > th)[0]
    if len(idx) == 0: return x
    i0 = max(0, idx[0] - int(0.002 * SR)); i1 = min(len(x), idx[-1] + int(0.01 * SR))
    return x[i0:i1]

def fundidos(x, fi=0.003, fo=0.012):
    x = x.copy(); a = min(len(x) // 3, int(fi * SR)); b = min(len(x) // 3, int(fo * SR))
    if a > 0: x[:a] *= np.linspace(0, 1, a)
    if b > 0: x[-b:] *= np.linspace(1, 0, b) ** 1.5
    return x

def bucle_sin_costura(x, cruce=0.4):
    """hace un bucle: funde el final sobre el principio"""
    c = int(SR * cruce); c = min(c, len(x) // 3)
    cuerpo = x[: len(x) - c].copy()
    w = np.linspace(0, 1, c)
    cuerpo[:c] = cuerpo[:c] * np.sqrt(w) + x[len(x) - c:] * np.sqrt(1 - w)
    return cuerpo
