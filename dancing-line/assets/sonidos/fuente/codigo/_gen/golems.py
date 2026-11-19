# Voces y efectos de los 25 golems v2 (todo sintetizado aquí).
import sys, os, json, numpy as np
sys.path.insert(0, os.path.dirname(__file__))
from dsp import *
from voz import silaba, material
from comun import guardar, REG
B = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = f"{B}/golems"

# f0 = tono (tamaño), escala = formantes (tamaño), vel = velocidad (personalidad), rango = cuánto sube/baja,
# cons = consonantes favoritas, voc = vocales favoritas, paso = material de pisadas, crit = criaturas del ambiente
P = {
 "primavera":  dict(f0=128, escala=0.86, vel=1.0,  rango=0.25, material="tierra", cons="bmdgl", voc="aoə", paso="tierra", crit="abejas_pajaros", ding="madera", aliento=0.12),
 "invierno":   dict(f0=118, escala=0.88, vel=0.9,  rango=0.12, material="nieve", cons="kgdhm", voc="əou", paso="nieve", crit="viento_copos", ding="hielo", aspero=0.35, caida=True),
 "desierto":   dict(f0=172, escala=0.92, vel=1.1,  rango=0.2, material="arena", cons="hfsmn", voc="iəe", paso="arena", crit="viento_arena", ding="arena", aliento=0.3),
 "otono":      dict(f0=138, escala=0.95, vel=0.6,  rango=0.15, material="hojas", cons="mhbl", voc="aəo", paso="hojas", crit="hojas_ardilla", ding="madera", aliento=0.2, caida=True),
 "selva":      dict(f0=212, escala=1.02, vel=1.4,  rango=0.45, material="liana", cons="bkdtg", voc="aiou", paso="madera", crit="selva", ding="madera", vibrato=0.0),
 "pantano":    dict(f0=262, escala=1.12, vel=1.75, rango=0.3, material="agua", cons="pbktm", voc="iəe", paso="barro", crit="libelulas_ranas", ding="agua", jitter=0.05, vibrato=0.03, vib_hz=9),
 "volcan":     dict(f0=96,  escala=0.82, vel=1.0,  rango=0.3, material="lava", cons="gdbkr", voc="aoə", paso="piedra_pesada", crit="lava", ding="lava", aspero=0.5),
 "arrecife":   dict(f0=238, escala=1.08, vel=1.3,  rango=0.35, material="coral", cons="tkpb", voc="eiə", paso="pinzas", crit="agua_peces", ding="agua", subida=True),
 "cristal":    dict(f0=162, escala=0.95, vel=0.9,  rango=0.3, material="cristal", cons="tlsn", voc="eiaə", paso="cristal", crit="cueva", ding="cristal", brillo=1.3, subida=True),
 "hongos":     dict(f0=198, escala=1.0,  vel=0.8,  rango=0.35, material="hongo", cons="mbnl", voc="uoə", paso="blando", crit="bosque_noche", ding="hongo", vibrato=0.04, vib_hz=4.5),
 "bambu":      dict(f0=126, escala=0.9,  vel=1.0,  rango=0.1, material="bambu", cons="tkdp", voc="aoə", paso="madera", crit="grillos", ding="bambu", ataque=0.004),
 "sabana":     dict(f0=104, escala=0.84, vel=0.85, rango=0.18, material="piedra", cons="mbgh", voc="oaə", paso="piedra_pesada", crit="sabana", ding="piedra"),
 "aurora":     dict(f0=150, escala=0.94, vel=0.7,  rango=0.25, material="aurora", cons="hmnl", voc="ouə", paso="desliz", crit="aurora", ding="aurora", aliento=0.35),
 "montana":    dict(f0=84,  escala=0.8,  vel=0.55, rango=0.15, material="piedra", cons="mhgb", voc="oəa", paso="piedra_pesada", crit="montana", ding="piedra", aspero=0.25, temblor=24, caida=True),
 "cerezo":     dict(f0=192, escala=1.02, vel=0.85, rango=0.3, material="flor", cons="lmhn", voc="eia", paso="raices", crit="abejas_pajaros", ding="flor", aliento=0.22, vibrato=0.025),
 "oeste":      dict(f0=110, escala=0.86, vel=0.8,  rango=0.22, material="roca_roja", cons="hgdm", voc="aəo", paso="piedra", crit="desierto_noche", ding="espuela", caida=True),
 "glaciar":    dict(f0=70,  escala=0.76, vel=0.6,  rango=0.2, material="hielo", cons="bmgd", voc="oua", paso="hielo_pesado", crit="pinguinos", ding="hielo"),
 "girasoles":  dict(f0=242, escala=1.08, vel=1.3,  rango=0.45, material="flor", cons="bpdl", voc="aie", paso="tierra_suave", crit="abejas_pajaros", ding="flor", subida=True),
 "manglar":    dict(f0=134, escala=0.9,  vel=0.75, rango=0.18, material="raices", cons="mhlb", voc="oəu", paso="raices_agua", crit="manglar", ding="madera"),
 "luciernagas":dict(f0=332, escala=1.2,  vel=1.2,  rango=0.25, material="farol", cons="tpln", voc="ie", paso="vidrio", crit="luciernagas", ding="farol", aliento=0.25),
 "tormenta":   dict(f0=142, escala=0.92, vel=1.3,  rango=0.4, material="electrico", cons="kdtg", voc="aəo", paso="flotar", crit="tormenta", ding="electrico", aspero=0.3, brillo=1.5),
 "oasis":      dict(f0=150, escala=0.95, vel=0.75, rango=0.2, material="agua", cons="mhlb", voc="aoə", paso="tortuga", crit="oasis", ding="agua"),
 "ruinas":     dict(f0=114, escala=0.88, vel=0.7,  rango=0.2, material="marmol", cons="mlhn", voc="oəu", paso="marmol", crit="ruinas", ding="marmol", caida=True, vibrato=0.015),
 "playa":      dict(f0=176, escala=0.98, vel=1.15, rango=0.42, material="arena", cons="bdpl", voc="aoi", paso="arena", crit="playa", ding="concha"),
 "compas":     dict(f0=150, escala=0.95, vel=1.1,  rango=0.5, material="musical", cons="bdpm", voc="aoe", paso="tambor", crit="notas", ding="musical", brillo=1.6, cuantizar=True),
}

def prosodia(p, r, n_sil, tipo="neutral"):
    """multiplicadores de tono por sílaba según personalidad"""
    rg = p["rango"]
    base = 1 + rg * (r.random(n_sil) - 0.5)
    if p.get("caida"): base *= np.linspace(1.05, 0.88, n_sil)
    if p.get("subida"): base *= np.linspace(0.95, 1.08, n_sil)
    return base

def frase(p, r, n, vel=None, final="neutral", amp=1.0, separacion=0.02):
    vel = vel or p["vel"]
    mult = prosodia(p, r, n)
    partes = []
    for i in range(n):
        c = r.choice(list(p["cons"]) + [""]) if r.random() > 0.15 else ""
        v = (r.choice(list(p["voc"])),) if r.random() < 0.7 else (r.choice(list(p["voc"])), r.choice(list(p["voc"])))
        d = (0.09 + 0.07 * r.random()) / vel
        m = mult[i]; f = ((0, m), (1, m * (1 + 0.06 * (r.random() - 0.5))))
        if i == n - 1:
            d *= 1.5
            if final == "pregunta": f = ((0, m), (0.4, m), (1, m * 1.45))
            elif final == "baja": f = ((0, m), (1, m * 0.78))
            else: f = ((0, m * 1.03), (1, m * 0.86))
        partes.append(silaba(p, r, c, v, d, f, amp=amp * (0.85 + 0.3 * r.random())))
        if separacion and r.random() < 0.25: partes.append(np.zeros(int(SR * separacion / vel)))
    x = concat(partes)
    return material(x, p, r)

def emotes(p, r):
    v = p["vel"]; o = {}
    S = lambda c, vv, d, f, **k: silaba(p, r, c, vv, d / v ** 0.5, f, **k)
    o["saludo"] = concat([S("h", ("a", "e"), 0.13, ((0, 1.0), (1, 1.18))), S("l", ("o", "i"), 0.22, ((0, 1.25), (0.5, 1.3), (1, 1.05)))])
    o["pregunta"] = concat([S(p["cons"][0], (p["voc"][0],), 0.12, ((0, 1), (1, 1))), S("m", ("ə", "e"), 0.28, ((0, 0.98), (0.4, 1.0), (1, 1.5)))])
    o["afirmar"] = concat([S("m", ("ə",), 0.12, ((0, 1.1), (1, 1.15))), S("h", ("ə", "a"), 0.18, ((0, 1.15), (1, 0.9)))], 0.03)
    o["negar"] = concat([S("", ("ə",), 0.13, ((0, 1.1), (1, 1.05))), S("", ("ə",), 0.2, ((0, 0.98), (1, 0.82)))], 0.06)
    o["risa"] = concat([S("h", ("a",), 0.085 + 0.01 * k, ((0, 1.35 - 0.07 * k), (1, 1.3 - 0.07 * k))) for k in range(5)], 0.025)
    o["enojo"] = concat([S("g", ("ə", "a"), 0.12, ((0, 0.8), (1, 0.85)), aspero=0.9), S("r", ("a", "o"), 0.34, ((0, 0.9), (0.3, 0.95), (1, 0.7)), aspero=1.0)])
    o["triste"] = S("h", ("o", "u", "ə"), 0.6, ((0, 1.1), (0.3, 1.12), (1, 0.72)), aliento=0.3)
    o["sorpresa"] = S("", ("o", "a"), 0.3, ((0, 0.95), (0.25, 1.55), (1, 1.4)))
    o["bostezo"] = concat([S("h", ("a", "a", "o"), 0.75, ((0, 0.9), (0.35, 1.3), (1, 0.7)), aliento=0.45), S("m", ("u", "ə"), 0.3, ((0, 0.75), (1, 0.65)), amp=0.6)])
    for k in o:
        o[k] = material(o[k], p, r)
    return o

# ---------------- efectos ----------------
def aj(y, n):
    y = y[:n]
    return np.pad(y, (0, n - len(y)))

def pisada(tipo, r, peso=1.0):
    d = 0.45
    n = int(SR * d); tt = t_(d)
    thud = np.sin(2 * np.pi * (55 + 30 * r.random()) / peso ** 0.3 * tt * (1 - 0.3 * tt)) * decaer(n, 0.05 * peso ** 0.5)
    click = filtro(ruido(n, r), "bp", (300, 3000)) * decaer(n, 0.008)
    if tipo in ("piedra", "piedra_pesada", "marmol"):
        grit = crujido(n, r, 400, 0.003, (800, 5000)) * decaer(n, 0.06)
        x = thud * (1.4 if tipo == "piedra_pesada" else 1.0) + click * 0.5 + grit * 0.8
        if tipo == "marmol": x = x + modos([820, 1460, 2300], [0.12, 0.08, 0.05], [0.12, 0.08, 0.05], d, r)
    elif tipo in ("tierra", "tierra_suave"):
        x = thud * 0.9 + filtro(ruido(n, r), "bp", (200, 1800)) * decaer(n, 0.04) * 0.6 + crujido(n, r, 150, 0.004, (600, 3000)) * decaer(n, 0.05) * 0.5
    elif tipo == "nieve":
        x = thud * 0.6 + crujido(n, r, 1800, 0.0015, (1500, 7000)) * decaer(n, 0.09) * 1.2
    elif tipo in ("hielo_pesado", "hielo", "cristal", "vidrio"):
        f = {"hielo_pesado": 900, "hielo": 1400, "cristal": 1900, "vidrio": 2600}[tipo] * (0.9 + 0.2 * r.random())
        ping = modos([f, f * 2.76, f * 5.4], [0.25, 0.12, 0.06], [0.15, 0.1, 0.06], d, r)
        x = thud * (1.5 if tipo == "hielo_pesado" else 0.5) + ping + crujido(n, r, 500, 0.002, (2000, 8000)) * decaer(n, 0.04) * 0.6
    elif tipo == "arena":
        x = thud * 0.4 + filtro(ruido(n, r), "bp", (1500, 8000)) * np.exp(-((tt - 0.05) / 0.04) ** 2) * 0.7
    elif tipo == "hojas":
        x = thud * 0.6 + crujido(n, r, 900, 0.003, (1500, 8000)) * decaer(n, 0.1) * 1.1
    elif tipo == "madera":
        f = 180 + 80 * r.random()
        x = modos([f, f * 2.3, f * 3.9], [0.6, 0.3, 0.15], [0.06, 0.04, 0.025], d, r) + thud * 0.5 + click * 0.3
    elif tipo in ("raices", "raices_agua"):
        cr = crujido(n, r, 200, 0.006, (300, 1800)) * decaer(n, 0.12)
        x = thud * 0.7 + cr * 1.2 + modos([210, 480], [0.3, 0.15], [0.05, 0.03], d, r)
        if tipo == "raices_agua": x = x + aj(burbuja(500, 0.06, r, 1.7), n) * 0.4 + filtro(ruido(n, r), "bp", (400, 2500)) * decaer(n, 0.05) * 0.5
    elif tipo == "barro":
        x = thud * 0.7 + filtro(ruido(n, r), "bp", (200, 1500)) * decaer(n, 0.07) * 0.9 + aj(burbuja(320 + 200 * r.random(), 0.07, r, 1.9), n) * 0.6
    elif tipo == "pinzas":
        x = thud * 0.4
        for k in range(3):
            c = modos([2400 + 400 * r.random(), 4100], [0.4, 0.2], [0.012, 0.008], 0.05, r)
            p0 = int(SR * (0.03 * k + 0.01 * r.random())); x[p0: p0 + len(c)] += c
    elif tipo == "blando":
        x = filtro(thud, "low", 300) * 0.8 + filtro(ruido(n, r), "low", 900) * decaer(n, 0.05) * 0.6
    elif tipo == "desliz":
        env2 = np.sin(np.linspace(0, np.pi, n)) ** 2
        x = filtro(ruido(n, r), "bp", (500, 3000)) * env2 * 0.4 + np.sin(2 * np.pi * 300 * tt) * env2 * 0.05
    elif tipo == "tortuga":
        x = thud * 1.0 + filtro(ruido(n, r), "bp", (150, 900)) * decaer(n, 0.05) * 0.5 + aj(burbuja(700, 0.05, r, 1.5), n) * 0.2
    elif tipo == "tambor":
        f = 90 + 20 * r.random()
        drum = np.sin(2 * np.pi * f * tt * (1 + 0.5 * np.exp(-tt / 0.02))) * decaer(n, 0.12)
        brass = modos([f * 4.1, f * 6.3], [0.08, 0.05], [0.2, 0.15], d, r)
        x = drum * 1.2 + brass + click * 0.4
    elif tipo == "flotar":  # Tormenta: zumbido + chispa en vez de pisada
        hum = np.sin(2 * np.pi * 100 * tt) * 0.3 + np.sign(np.sin(2 * np.pi * 50 * tt)) * 0.08
        x = filtro(hum, "low", 1200) * np.sin(np.linspace(0, np.pi, n)) ** 2 + crujido(n, r, 80, 0.0008, (2500, 9000)) * 0.6
    else:
        x = thud
    if tipo not in ("flotar", "desliz"):  # cuerpo medio: que la pisada se oiga en el celular
        cuerpo = filtro(ruido(n, r), "bp", (160, 1100)) * decaer(n, 0.035 * peso ** 0.4)
        x = x + cuerpo * 0.45 * peso ** 0.3
    return x

def ruido_terremoto(d, r, intens=1.0):
    n = int(SR * d)
    rum = filtro(ruido(n, r, "marron"), "low", 120) * 2
    rum = rum / (np.abs(rum).max() + 1e-9)
    deb = crujido(n, r, 250, 0.004, (600, 5000))
    deb = deb / (np.abs(deb).max() + 1e-9)
    return rum * intens, deb

def emerger(p, r):
    d = 2.6; n = int(SR * d)
    rum, deb = ruido_terremoto(d, r)
    sube = np.linspace(0, 1, n) ** 1.5
    x = rum * sube * 0.9 + deb * sube * 0.5
    fin = pisada(p["paso"], r, 1.5); p0 = n - int(SR * 0.5); x[p0: p0 + len(fin)] += fin[: n - p0] * 1.2
    v = material(silaba(p, r, "h", ("o", "a"), 0.5, ((0, 0.8), (1, 1.1)), amp=0.6), p, r)
    p1 = n - len(v) - int(SR * 0.05); x[p1: p1 + len(v)] += v * 0.5
    return x

def estatua(p, r):
    d = 1.6; n = int(SR * d); tt = t_(d)
    rum, deb = ruido_terremoto(d, r, 0.6)
    baja = np.exp(-tt / 0.6)
    grind = filtro(ruido(n, r, "marron"), "bp", (60, 700)); grind /= np.abs(grind).max() + 1e-9
    x = grind * baja * 0.6 + deb * baja * 0.3
    th = pisada("piedra_pesada", r, 1.6); p0 = int(SR * 0.9); x[p0: p0 + len(th)] += th[: n - p0]
    return x

def despertar_estatua(p, r):
    d = 2.2; n = int(SR * d); tt = t_(d)
    rum, deb = ruido_terremoto(d, r, 0.8)
    temblor = (0.5 + 0.5 * np.sin(2 * np.pi * 11 * tt)) * np.clip(tt / 0.5, 0, 1) * np.clip((d - tt) / 0.6, 0, 1)
    crack = crujido(n, r, 50, 0.002, (1000, 8000)) * 2
    x = rum * temblor * 0.6 + deb * temblor * 0.6 + crack * (tt < 0.6)
    ch = chime(p["ding"], r, 1.2) * 0.6; p0 = int(SR * 1.2); x[p0: p0 + len(ch)] += ch[: n - p0]
    v = material(silaba(p, r, "", ("ə", "a", "o"), 0.45, ((0, 0.9), (0.5, 1.2), (1, 1.0))), p, r); p1 = int(SR * 1.4)
    x[p1: p1 + len(v)] += v[: n - p1] * 0.6
    return x

def sentarse(p, r):
    d = 1.0; n = int(SR * d)
    x = np.zeros(n)
    a = pisada(p["paso"], r, 1.8); x[: len(a)] += a * 1.2
    b = material(silaba(p, r, "h", ("a", "ə"), 0.35, ((0, 1.0), (1, 0.82)), aliento=0.5, amp=0.5), p, r)
    p0 = int(SR * 0.15); x[p0: p0 + len(b)] += b[: n - p0] * 0.6
    return x

def chime(tipo, r, d=0.9):
    n = int(SR * d); tt = t_(d)
    notas = {"madera": (523, 784, "madera"), "hielo": (1047, 1568, "campana"), "arena": (659, 988, "suave"), "agua": (784, 1175, "gota"),
             "lava": (392, 587, "calido"), "cristal": (1319, 1976, "campana"), "hongo": (587, 880, "suave"), "bambu": (440, 659, "madera"),
             "piedra": (330, 494, "piedra"), "aurora": (880, 1319, "campana"), "flor": (784, 1175, "suave"), "espuela": (1175, 1568, "metal"),
             "farol": (1568, 2093, "campana"), "electrico": (698, 1047, "electrico"), "marmol": (494, 740, "piedra"), "concha": (988, 1319, "gota"),
             "musical": (523, 659, "brass")}
    f1, f2, timbre = notas[tipo]
    def nota(f, dd):
        m = int(SR * dd); ts = np.arange(m) / SR
        if timbre == "madera": return modos([f, f * 2.5, f * 4.1], [0.6, 0.25, 0.1], [0.12, 0.06, 0.03], dd, r)
        if timbre == "campana": return modos([f, f * 2.76, f * 5.4], [0.5, 0.25, 0.12], [0.6, 0.3, 0.15], dd, r)
        if timbre == "metal": return modos([f, f * 2.0, f * 3.7], [0.5, 0.3, 0.15], [0.5, 0.3, 0.2], dd, r)
        if timbre == "piedra": return modos([f, f * 2.2, f * 3.3], [0.6, 0.2, 0.1], [0.18, 0.1, 0.06], dd, r)
        if timbre == "gota": return mezclar(burbuja(f, dd * 0.5, r, 1.25) * 0.8, modos([f * 2], [0.15], [0.2], dd, r))
        if timbre == "electrico": return triturar(np.sign(np.sin(2 * np.pi * f * ts)) * 0.3 * np.exp(-ts / 0.2), 5, 2)
        if timbre == "brass":
            s = sum(np.sin(2 * np.pi * f * k * ts) / k ** 1.1 for k in range(1, 9))
            return s * np.clip(ts / 0.02, 0, 1) * np.exp(-ts / 0.35) * 0.3
        if timbre == "calido": return (np.sin(2 * np.pi * f * ts) + 0.3 * np.sin(4 * np.pi * f * ts)) * np.exp(-ts / 0.35) * 0.5
        return (np.sin(2 * np.pi * f * ts) + 0.2 * np.sin(6 * np.pi * f * ts)) * np.exp(-ts / 0.3) * np.clip(ts / 0.01, 0, 1) * 0.6
    x = np.zeros(n)
    a = nota(f1, d); x[: len(a)] += a
    b = nota(f2, d - 0.11); p0 = int(SR * 0.11); x[p0: p0 + len(b)] += b[: n - p0]
    return reverb_corta(x, r, 0.04, 0.25, 0.2)[:n]

# ------------- ambientes (bucles de las criaturas) -------------
def abeja(n, r, f=210):
    tt = np.arange(n) / SR; fm = f * (1 + 0.04 * np.sin(2 * np.pi * r.uniform(0.3, 0.8) * tt + r.random() * 6))
    s = np.sign(np.sin(fase(fm))) * 0.5 + np.sin(fase(fm * 2)) * 0.3
    return filtro(s, "bp", (180, 2500)) * (0.5 + 0.5 * np.sin(2 * np.pi * r.uniform(0.1, 0.3) * tt + r.random() * 6)) ** 2

def pio(r, f=3200, d=0.09, sube=1.25):
    n = int(SR * d); tt = t_(d)
    fm = f * (1 + (sube - 1) * np.sin(np.pi * tt / d)) * (1 + 0.03 * np.sin(2 * np.pi * 40 * tt))
    return np.sin(fase(fm)) * np.sin(np.pi * tt / d) ** 2

def grillo(n, r, f=4300, ritmo=2.5):
    tt = np.arange(n) / SR
    g = (np.sin(2 * np.pi * ritmo * tt) > 0.3) * (np.sin(2 * np.pi * 30 * tt) > 0)
    return np.sin(2 * np.pi * f * tt) * filtro(g.astype(float), "low", 200)

def viento(n, r, fc=600, prof=0.6):
    x = ruido(n, r, "rosa"); tt = np.arange(n) / SR
    mod = 0.5 + 0.5 * np.sin(2 * np.pi * 0.12 * tt + r.random() * 6)
    return filtro(x, "bp", (fc * 0.4, fc * 2.5)) * (1 - prof + prof * mod)

def salpicar_eventos(n, r, gen, por_seg, ganancia=1.0):
    x = np.zeros(n); k = max(1, int(por_seg * n / SR))
    for _ in range(k):
        e = gen(); p0 = r.integers(0, max(1, n - len(e))); x[p0: p0 + len(e)] += e * ganancia * r.uniform(0.5, 1.0)
    return x

def ambiente(tipo, r, d=8.0):
    n = int(SR * (d + 0.5))
    if tipo == "abejas_pajaros":
        x = abeja(n, r, 205) * 0.25 + abeja(n, r, 236) * 0.2 + salpicar_eventos(n, r, lambda: concat([pio(r, r.uniform(2800, 4200), 0.07) for _ in range(r.integers(2, 4))], 0.04), 0.5, 0.5) + viento(n, r, 500, 0.4) * 0.08
    elif tipo == "viento_copos":
        x = viento(n, r, 700, 0.7) * 0.6 + salpicar_eventos(n, r, lambda: modos([r.uniform(3000, 5000)], [0.2], [0.15], 0.3, r), 1.2, 0.5)
    elif tipo == "viento_arena":
        x = viento(n, r, 900, 0.6) * 0.5 + filtro(ruido(n, r), "high", 4000) * 0.05 + salpicar_eventos(n, r, lambda: crujido(int(SR * 0.3), r, 300, 0.001, (3000, 9000)), 0.5, 0.6)
    elif tipo == "hojas_ardilla":
        x = viento(n, r, 600, 0.5) * 0.25 + crujido(n, r, 60, 0.004, (1500, 7000)) * 0.6 + salpicar_eventos(n, r, lambda: concat([pio(r, 5200, 0.03, 1.1) for _ in range(5)], 0.02), 0.3, 0.4)
    elif tipo == "selva":
        x = salpicar_eventos(n, r, lambda: pio(r, r.uniform(1500, 2600), 0.18, 1.5), 0.6, 0.6) + grillo(n, r, 5200, 3) * 0.08 + salpicar_eventos(n, r, lambda: abeja(int(SR * 0.4), r, 400) * np.hanning(int(SR * 0.4)), 0.4, 0.5)
    elif tipo == "libelulas_ranas":
        rib = lambda: concat([filtro(np.sign(np.sin(2 * np.pi * 380 * t_(0.04))) * np.hanning(int(SR * 0.04)), "bp", (300, 1800)) for _ in range(3)], 0.015)
        x = salpicar_eventos(n, r, rib, 0.4, 0.6) + salpicar_eventos(n, r, lambda: abeja(int(SR * 0.5), r, 120) * np.hanning(int(SR * 0.5)), 0.6, 0.4) + viento(n, r, 400, 0.3) * 0.1
    elif tipo == "lava":
        x = crujido(n, r, 50, 0.004, (600, 6000)) * 1.0 + filtro(ruido(n, r, "marron"), "low", 150) * 0.6 + salpicar_eventos(n, r, lambda: burbuja(r.uniform(90, 200), 0.18, r, 1.4), 0.8, 0.5)
    elif tipo == "agua_peces":
        x = salpicar_eventos(n, r, lambda: burbuja(r.uniform(500, 1600), r.uniform(0.02, 0.06), r, 1.8), 3, 0.5) + filtro(ruido(n, r, "rosa"), "low", 800) * 0.15
    elif tipo == "cueva":
        x = salpicar_eventos(n, r, lambda: reverb_corta(burbuja(r.uniform(900, 1600), 0.03, r, 1.3), r, 0.1, 0.6, 0.5), 0.6, 0.6) + viento(n, r, 250, 0.5) * 0.12 + salpicar_eventos(n, r, lambda: concat([pio(r, 9000, 0.008, 1.0) for _ in range(4)], 0.03), 0.4, 0.2)
    elif tipo == "bosque_noche":
        x = grillo(n, r, 4100, 2.0) * 0.08 + viento(n, r, 400, 0.4) * 0.12 + salpicar_eventos(n, r, lambda: abeja(int(SR * 0.3), r, 60) * np.hanning(int(SR * 0.3)), 0.4, 0.4)
    elif tipo == "grillos":
        x = grillo(n, r, 4400, 2.4) * 0.12 + grillo(n, r, 3900, 1.7) * 0.08 + viento(n, r, 500, 0.3) * 0.08
    elif tipo == "sabana":
        x = viento(n, r, 500, 0.6) * 0.3 + grillo(n, r, 5000, 4) * 0.04 + salpicar_eventos(n, r, lambda: concat([pio(r, 2500, 0.06, 1.3), pio(r, 2200, 0.08, 0.9)], 0.05), 0.35, 0.5)
    elif tipo == "aurora":
        tt = np.arange(n) / SR
        pad = sum(np.sin(2 * np.pi * f * tt + r.random() * 6) * (0.5 + 0.5 * np.sin(2 * np.pi * r.uniform(0.05, 0.15) * tt + r.random() * 6)) for f in (220, 330, 440, 554))
        x = pad * 0.08 + viento(n, r, 900, 0.5) * 0.15 + salpicar_eventos(n, r, lambda: modos([r.choice([1760, 2217, 2637])], [0.15], [0.8], 1.2, r), 0.6, 0.5)
    elif tipo == "montana":
        x = viento(n, r, 350, 0.8) * 0.6 + salpicar_eventos(n, r, lambda: reverb_corta(pio(r, 1800, 0.35, 0.8), r, 0.1, 0.8, 0.4), 0.15, 0.5)
    elif tipo == "desierto_noche":
        x = grillo(n, r, 3600, 1.4) * 0.1 + viento(n, r, 500, 0.6) * 0.25 + salpicar_eventos(n, r, lambda: crujido(int(SR * 0.4), r, 150, 0.003, (800, 3000)), 0.3, 0.4)
    elif tipo == "pinguinos":
        honk = lambda: material(silaba(dict(f0=r.uniform(380, 480), escala=1.2, material="hielo"), r, "", ("a", "o"), 0.18, ((0, 1), (1, 0.9)), aliento=0.2), dict(f0=420, material="nieve"), r) * 0.4
        x = viento(n, r, 600, 0.6) * 0.35 + salpicar_eventos(n, r, honk, 0.35, 0.7)
    elif tipo == "manglar":
        x = salpicar_eventos(n, r, lambda: burbuja(r.uniform(300, 700), 0.05, r, 1.6), 1.0, 0.4) + filtro(ruido(n, r, "rosa"), "low", 600) * 0.12 + salpicar_eventos(n, r, lambda: crujido(int(SR * 0.2), r, 300, 0.001, (3000, 7000)), 0.5, 0.4) + grillo(n, r, 3000, 1.2) * 0.04
    elif tipo == "luciernagas":
        x = grillo(n, r, 4800, 2.2) * 0.06 + salpicar_eventos(n, r, lambda: modos([r.uniform(2500, 4000)], [0.15], [0.25], 0.4, r), 1.2, 0.5) + viento(n, r, 300, 0.3) * 0.06
    elif tipo == "tormenta":
        tt = np.arange(n) / SR
        x = filtro(ruido(n, r, "marron"), "low", 90) * 0.8 + filtro(np.sign(np.sin(2 * np.pi * 60 * tt)), "low", 400) * 0.03 + crujido(n, r, 25, 0.0008, (2000, 9000)) * 0.8
    elif tipo == "oasis":
        x = salpicar_eventos(n, r, lambda: burbuja(r.uniform(600, 1100), 0.04, r, 1.5), 0.8, 0.4) + viento(n, r, 700, 0.5) * 0.15 + crujido(n, r, 40, 0.004, (2000, 6000)) * 0.3 + salpicar_eventos(n, r, lambda: concat([pio(r, 3000, 0.05)] * 2, 0.03), 0.25, 0.4)
    elif tipo == "ruinas":
        x = viento(n, r, 300, 0.7) * 0.4 + salpicar_eventos(n, r, lambda: reverb_corta(crujido(int(SR * 0.2), r, 200, 0.003, (500, 3000)), r, 0.1, 0.5, 0.4), 0.3, 0.5) + salpicar_eventos(n, r, lambda: concat([pio(r, 7000, 0.01)] * 3, 0.02), 0.2, 0.2)
    elif tipo == "playa":
        tt = np.arange(n) / SR
        ola = filtro(ruido(n, r, "rosa"), "bp", (200, 2500)) * (0.35 + 0.65 * (0.5 + 0.5 * np.sin(2 * np.pi * tt / ((d) / 2)))) ** 2
        x = ola * 0.6 + salpicar_eventos(n, r, lambda: pio(r, 1500, 0.25, 1.4) * 0.7, 0.25, 0.5)
    elif tipo == "notas":
        esc = [523, 587, 659, 784, 880, 1047]
        x = salpicar_eventos(n, r, lambda: modos([r.choice(esc)], [0.3], [0.5], 0.8, r) + modos([r.choice(esc) * 2], [0.1], [0.3], 0.8, r), 1.0, 0.6)
    else:
        x = viento(n, r)
    return bucle_sin_costura(x, 0.5)

def generar(nombre, p):
    r = rng(abs(hash(nombre)) % 2 ** 31 + 7)
    base = f"{OUT}/{nombre}"
    # 1. sílabas para el tecleo de las burbujas
    for i in range(10):
        c = r.choice(list(p["cons"]) + [""]); v = (r.choice(list(p["voc"])),)
        m = 1 + p["rango"] * (r.random() - 0.5) * 1.2
        d = (0.075 + 0.04 * r.random()) / p["vel"] ** 0.4
        x = material(silaba(p, r, c, v, d, ((0, m), (1, m * (1 + 0.08 * (r.random() - 0.5))))), p, r)
        guardar(x, f"{base}/voz/silaba_{i+1:02d}", -16)
    # 2. emotes
    for k, x in emotes(p, r).items():
        guardar(x, f"{base}/voz/emote_{k}", -16)
    # 3. frases (balbuceo largo)
    for i, (n, fin) in enumerate(((6, "neutral"), (8, "pregunta"), (10, "baja"))):
        guardar(frase(p, r, n, final=fin), f"{base}/voz/hablar_{i+1}", -16)
    # 4. efectos
    peso = 1.6 if p["f0"] < 100 else (0.7 if p["f0"] > 220 else 1.0)
    for i in range(3):
        guardar(pisada(p["paso"], r, peso), f"{base}/sfx/paso_{i+1}", -20)
    guardar(emerger(p, r), f"{base}/sfx/emerger", -17)
    guardar(estatua(p, r), f"{base}/sfx/estatua", -18)
    guardar(despertar_estatua(p, r), f"{base}/sfx/despertar_estatua", -17)
    guardar(sentarse(p, r), f"{base}/sfx/sentarse", -19)
    guardar(ambiente(p["crit"], r), f"{base}/sfx/ambiente_bucle", -26, bucle=True)
    guardar(chime(p["ding"], r), f"{base}/sfx/ding", -16)

if __name__ == "__main__":
    import json
    lista = sys.argv[1:] or list(P)
    for nm in lista:
        generar(nm, P[nm]); print("ok", nm, flush=True)
    json.dump(REG, open(f"{B}/qa/registro_golems_{'_'.join(lista) if len(lista) < 3 else 'todos'}.json", "w"))
