# Voz de balbuceo (sin idioma) por síntesis de formantes + capa de material.
import numpy as np
from dsp import *

def consonante(c, perfil, r, f0):
    """devuelve (ataque, ok) : ruido/explosión de la consonante, antes de la vocal"""
    esc = perfil["escala"]
    if c in "ptk":
        n = int(SR * 0.018); x = ruido(n, r) * decaer(n, 0.005)
        fc = {"p": (500, 2500), "t": (2500, 7000), "k": (1200, 3500)}[c]
        return filtro(x, "bp", (fc[0] * esc, fc[1] * min(1.2, esc + 0.2))) * 0.7
    if c in "bdg":
        n = int(SR * 0.012); x = ruido(n, r) * decaer(n, 0.004)
        fc = {"b": (300, 1500), "d": (1500, 4500), "g": (800, 2500)}[c]
        tt = t_(0.012)
        voz = np.sin(2 * np.pi * f0 * tt) * 0.4
        return filtro(x, "bp", fc) * 0.5 + voz * np.linspace(0.3, 1, n)
    if c in "sfh":
        d = 0.05 if c == "s" else 0.035
        n = int(SR * d); x = ruido(n, r) * np.sin(np.linspace(0, np.pi, n)) ** 0.7
        fc = {"s": (4500, 9000), "f": (1500, 7000), "h": (600, 3000)}[c]
        return filtro(x, "bp", fc) * (0.35 if c == "s" else 0.25)
    if c in "mn":
        d = 0.045; n = int(SR * d); tt = t_(d)
        src = glotal(np.full(n, f0), r, brillo=0.6)
        hum = filtro(src, "low", 400 * esc) * 0.35
        return hum * np.linspace(0.2, 1, n)
    return np.zeros(0)

def silaba(perfil, r, c="b", v=("a",), d=0.12, f=((0, 1.0), (1, 1.0)), amp=1.0, aliento=None, aspero=None):
    f0b = perfil["f0"]
    n = int(SR * d)
    f0 = curva(f, n) * f0b
    if perfil.get("cuantizar"):  # musical: notas de una escala
        esc = np.array([0, 2, 4, 7, 9, 12, 14, 16, 19])
        semi = 12 * np.log2(f0 / f0b)
        semi = esc[np.argmin(np.abs(semi[:, None] - esc[None, :]), axis=1)].astype(float)
        semi = signal.lfilter([0.02], [1, -0.98], semi - semi[0]) + semi[0]
        f0 = f0b * 2 ** (semi / 12)
    vib = perfil.get("vibrato", 0)
    if vib: f0 = f0 * (1 + vib * np.sin(2 * np.pi * perfil.get("vib_hz", 5.5) * t_(d)))
    src = glotal(f0, r, brillo=perfil.get("brillo", 1.0), jitter=perfil.get("jitter", 0.01))
    al = perfil.get("aliento", 0.1) if aliento is None else aliento
    if al: src = src * (1 - al) + filtro(ruido(n, r), "high", 300) * al * 1.2
    asp = perfil.get("aspero", 0) if aspero is None else aspero
    if asp:  # aspereza: subarmónico + modulación irregular
        src = src * (1 + asp * signal.lfilter([1], [1, -0.97], r.standard_normal(n)) * 0.25)
        src = src + asp * 0.4 * glotal(f0 / 2, r, brillo=0.8)
    vs = list(v) if len(v) > 1 else [v[0], v[0]]
    vo = formantes(src, vs, escala=perfil["escala"])
    vo = vo / (np.abs(vo).max() + 1e-9)
    e = np.ones(n)
    a = int(SR * perfil.get("ataque", 0.012)); rr = int(SR * min(d * 0.45, 0.06))
    e[:a] = np.linspace(0, 1, a); e[-rr:] *= np.linspace(1, 0, rr) ** 1.6
    vo *= e * amp
    ini = consonante(c, perfil, r, f0[0]) if c else np.zeros(0)
    if len(ini):
        ini = ini / (np.abs(ini).max() + 1e-9) * 0.55 * amp
        solape = max(8, min(len(ini) // 3, int(SR * 0.006)))
        ini[-solape:] *= np.linspace(1, 0, solape) ** 1.5  # fundido cruzado consonante→vocal
        ini[: min(32, len(ini))] *= np.linspace(0, 1, min(32, len(ini)))
        out = np.zeros(len(ini) + n - solape)
        out[: len(ini)] += ini; out[len(ini) - solape:] += vo
        return out
    return vo

# ---------- capas de material ----------
def material(x, perfil, r):
    m = perfil["material"]; n = len(x); envo = np.abs(signal.hilbert(x)); envo = filtro(envo, "low", 30)
    envo = envo / (envo.max() + 1e-9)
    if m in ("piedra", "tierra", "roca_roja", "marmol"):
        x = filtro(x, "low", 3800 if m != "tierra" else 4500)
        grind = filtro(ruido(n, r, "marron"), "bp", (80, 900)) * envo * (0.5 if m == "piedra" else 0.3)
        x = anillo(x, perfil.get("temblor", 33), 0.18) + grind / (np.abs(grind).max() + 1e-9) * 0.18
        if m == "roca_roja": x += filtro(ruido(n, r), "bp", (2000, 6000)) * envo * 0.04
        if m == "marmol": x = reverb_corta(x, r, 0.05, 0.35, 0.3)[:n]
        if m == "tierra": x += crujido(n, r, 30, 0.003, (1500, 5000)) * envo * 0.6
    elif m in ("nieve",):
        x = filtro(x, "low", 4200) + crujido(n, r, 120, 0.002, (2500, 7000)) * envo * 0.9
    elif m in ("hielo", "cristal", "farol"):
        f0 = perfil["f0"]; tt = (np.arange(n) / SR)
        rat = (2.76, 5.40, 8.93) if m != "farol" else (3.0, 6.2, 9.8)
        bell = sum(np.sin(2 * np.pi * f0 * k * tt + r.random() * 6) / (i + 1.5) for i, k in enumerate(rat))
        x = x + bell * envo * (0.22 if m == "hielo" else 0.3)
        x = coro(x, r, 0.003, 0.7, 0.4)
        if m != "farol": x = reverb_corta(x, r, 0.03, 0.22 if m == "cristal" else 0.15, 0.25)[:n]
    elif m in ("arena",):
        x = x + crujido(n, r, 200, 0.0015, (2500, 9000)) * envo * 0.5
    elif m in ("hojas", "flor"):
        x = x + filtro(ruido(n, r), "bp", (3000, 9000)) * envo * (0.05 if m == "flor" else 0.08)
        if m == "hojas": x += crujido(n, r, 80, 0.004, (1200, 6000)) * envo * 0.5
    elif m in ("liana", "bambu", "raices"):
        x = peine(x, 1 / (perfil["f0"] * (2.5 if m == "bambu" else 3.2)), 0.45 if m == "bambu" else 0.35)
        x = x / (np.abs(x).max() + 1e-9)
        if m == "raices": x += crujido(n, r, 25, 0.008, (300, 2000)) * envo * 0.7
    elif m in ("agua", "coral"):
        lfo = 1 + 0.08 * np.sin(2 * np.pi * 7 * (np.arange(n) / SR))
        x = x * lfo
        k = max(1, int(n / SR * (8 if m == "agua" else 5)))
        for _ in range(k):
            b = burbuja(r.uniform(600, 1800), r.uniform(0.02, 0.05), r, 1.8) * 0.25
            p = r.integers(0, max(1, n - len(b))); x[p: p + len(b)] += b * envo[p]
        if m == "coral": x += crujido(n, r, 40, 0.0008, (3000, 8000)) * envo * 0.8
    elif m == "lava":
        x = saturar(x * 1.4, 2.5) + crujido(n, r, 90, 0.003, (800, 6000)) * (0.4 + envo) * 0.6
        x += filtro(ruido(n, r, "marron"), "low", 200) * envo * 0.4
    elif m == "hongo":
        x = filtro(x, "low", 2600)
    elif m == "aurora":
        x = coro(coro(x, r, 0.006, 0.4, 0.5), r, 0.004, 0.9, 0.4)
        f0 = perfil["f0"]; tt = (np.arange(n) / SR)
        x += np.sin(2 * np.pi * f0 * 4.0 * tt) * envo * 0.08 + np.sin(2 * np.pi * f0 * 6.01 * tt) * envo * 0.05
        x = reverb_corta(x, r, 0.08, 0.5, 0.35)[:n]
    elif m == "electrico":
        x = triturar(x * 0.9, 5, 3) * 0.7 + x * 0.3
        x = anillo(x, 110, 0.25) + crujido(n, r, 60, 0.0006, (2000, 9000)) * (0.3 + envo) * 0.8
    elif m == "musical":
        x = saturar(x * 1.3, 1.6)
        x = reverb_corta(x, r, 0.03, 0.2, 0.18)[:n]
    return x
