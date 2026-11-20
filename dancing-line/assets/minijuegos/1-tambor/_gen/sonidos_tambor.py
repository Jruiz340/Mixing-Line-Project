# Sonidos del Tambor del Compás (todo sintetizado): voces de balbuceo del golem y los 2 personajes + SFX de juego.
# Usa la librería de sonidos/_gen (dsp, voz, golems, comun.guardar -> wav + ogg normalizados a LUFS).
import sys, os, json
sys.path.insert(0, "/workspace/mixing-line-v4/sonidos/_gen")
import numpy as np
from dsp import *
from voz import silaba, material
import golems as GS
import comun
from comun import guardar, REG
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor/sonidos"
BEAT = 0.6

def S(*xs):
    n = max(len(x) for x in xs); return sum(np.pad(x, (0, n - len(x))) for x in xs)
def click_madera(r, f=1900, d=0.05, amp=0.5):
    return modos([f, f*1.6, f*2.7], [0.6, 0.3, 0.12], [0.012, 0.008, 0.005], d, r)*amp

# ---------------------------------------------------------------- perfiles de voz
PV = {
 # golem: grave, seco, medido; cada sílaba lleva un "tic" de madera (habla a compás)
 "golem_metronomo": dict(f0=92, escala=0.84, vel=0.85, rango=0.14, material="bambu", cons="tkdm", voc="oəa", paso="madera", ding="madera", aspero=0.15, caida=True, tic=True),
 # maestra: voz media-aguda, cálida, clara, entonación de maestra (sube al final)
 "maestra_celestina": dict(f0=228, escala=1.1, vel=1.15, rango=0.38, material="ninguno", cons="tkpbl", voc="aeio", paso="tacon", ding="madera", aliento=0.12, subida=True),
 # garza: nasal y teatral, rango enorme; capa de megáfono (banda estrecha + saturación)
 "don_garzon": dict(f0=176, escala=1.02, vel=1.3, rango=0.6, material="ninguno", cons="dbkpn", voc="aoeə", paso="garras", ding="musical", megafono=True),
}
def post(x, p, r):
    x = material(x, p, r)
    if p.get("megafono"):
        x = filtro(x, "bp", (420, 3600)); x = saturar(x*1.8, 2.2); x = x + reverb_corta(x, r, 0.02, 0.12, 0.15)[:len(x)]*0.3
    return x
def sil(p, r, *a, **k):
    x = silaba(p, r, *a, **k)
    if p.get("tic"):
        c = click_madera(r, 1700 + 300*r.random(), 0.04, 0.35); m = min(len(c), len(x)); x = x.copy(); x[:m] += c[:m]
    return x

def voz(nombre, p):
    r = rng(sum(map(ord, nombre)) + 11)
    base = f"{OUT}/{nombre}/voz"
    for i in range(10):
        c = r.choice(list(p["cons"]) + [""]); v = (r.choice(list(p["voc"])),)
        m = 1 + p["rango"]*(r.random() - 0.5)*1.2
        d = (0.075 + 0.04*r.random())/p["vel"]**0.4
        guardar(post(sil(p, r, c, v, d, ((0, m), (1, m*(1 + 0.08*(r.random() - 0.5))))), p, r), f"{base}/silaba_{i+1:02d}", -16)
    o = GS.emotes(p, r)
    for k, x in o.items(): guardar(post(x, dict(p, material="ninguno"), r) if p.get("megafono") else x, f"{base}/emote_{k}", -16)
    for i, (n, fin) in enumerate(((6, "neutral"), (8, "pregunta"), (10, "baja"))):
        x = GS.frase(p, r, n, final=fin)
        if p.get("megafono"): x = post(x, dict(p, material="ninguno"), r)
        guardar(x, f"{base}/hablar_{i+1}", -16)
    # extra por personaje
    if nombre == "maestra_celestina":
        for i, k in enumerate(("un", "dos", "tres", "cua")):      # conteo cantado (balbuceo con tono de conteo, no palabras reales)
            m = (1.0, 1.06, 1.12, 1.26)[i]
            guardar(post(sil(p, r, "t" if i % 2 else "d", ("o",) if i < 3 else ("a",), 0.16, ((0, m), (1, m*0.98))), p, r), f"{base}/contar_{i+1}", -15)
        guardar(post(concat([sil(p, r, "b", ("i",), 0.11, ((0, 1.2), (1, 1.25))), sil(p, r, "", ("e", "e"), 0.3, ((0, 1.3), (0.5, 1.45), (1, 1.2)))]), p, r), f"{base}/emote_bravo", -15)
        guardar(post(concat([sil(p, r, "s", ("i",), 0.05), sil(p, r, "", ("ə",), 0.08, ((0, 1.0), (1, 0.9)))]), p, r), f"{base}/emote_chist", -17)
    if nombre == "don_garzon":
        for i in range(2):
            x = GS.frase(p, r, 7 + 3*i, vel=1.0, final="neutral", amp=1.2)
            guardar(post(x, dict(p, material="ninguno"), r), f"{base}/anunciar_{i+1}", -14)
        x = concat([sil(p, r, "", ("o",), 0.18, ((0, 1.0), (1, 1.5))), sil(p, r, "l", ("e",), 0.5, ((0, 1.5), (0.5, 1.7), (1, 1.4)))])
        guardar(post(x, dict(p, material="ninguno"), r), f"{base}/emote_ole", -14)
        x = concat([sil(p, r, "k", ("a",), 0.06, ((0, 1.6), (1, 1.5))) for _ in range(3)], 0.05)
        guardar(post(x, dict(p, material="ninguno"), r), f"{base}/graznido", -15)

def pasos(nombre, p):
    r = rng(sum(map(ord, nombre)) + 3); base = f"{OUT}/{nombre}/sfx"
    for i in range(3):
        if p["paso"] == "tacon":
            x = S(click_madera(r, 2400 + 300*r.random(), 0.12, 0.6), modos([180], [0.3], [0.03], 0.12, r))
        elif p["paso"] == "garras":
            x = concat([click_madera(r, 3200 + 400*r.random(), 0.03, 0.35) for _ in range(3)], 0.012)
            x = np.pad(x, (0, int(SR*0.05)))
        else:
            x = GS.pisada("madera", r, 1.5)
        guardar(x, f"{base}/paso_{i+1}", -20)

# ---------------------------------------------------------------- SFX del golem (formato GolemSonidos)
def golem_sfx():
    p = PV["golem_metronomo"]; r = rng(77); base = f"{OUT}/golem_metronomo/sfx"
    guardar(GS.sentarse(dict(GS.P["bambu"], f0=92), r), f"{base}/sentarse", -19)
    guardar(GS.emerger(dict(GS.P["bambu"], f0=92), r), f"{base}/emerger", -17)
    guardar(GS.estatua(dict(GS.P["bambu"], f0=92), r), f"{base}/estatua", -18)
    guardar(GS.despertar_estatua(dict(GS.P["bambu"], f0=92), r), f"{base}/despertar_estatua", -17)
    guardar(GS.chime("madera", r), f"{base}/ding", -16)
    # ambiente: tic-tac de péndulo a 100 bpm (8 tiempos = 4.8 s) + cuerda que chirría suave
    n = int(SR*8*BEAT); x = np.zeros(n)
    for i in range(8):
        c = click_madera(r, 2100 if i % 2 == 0 else 1650, 0.06, 0.55); p0 = int(SR*i*BEAT); x[p0:p0 + len(c)] += c[:n - p0]
    x += filtro(ruido(n, r, "rosa"), "bp", (200, 1200))*0.008
    guardar(x, f"{base}/ambiente_bucle", -26, bucle=True)

# ---------------------------------------------------------------- SFX de juego
def taiko(r, f0=88, d=1.1, brillo=1.0):
    n = int(SR*d); t = t_(d)
    f = f0*(1 + 0.6*np.exp(-t/0.03))
    body = np.sin(fase(f))*np.exp(-t/0.32)
    over = np.sin(fase(f*1.52))*np.exp(-t/0.12)*0.3 + np.sin(fase(f*2.3))*np.exp(-t/0.06)*0.15
    skin = filtro(ruido(n, r), "bp", (300, 2500))*np.exp(-t/0.018)*0.5*brillo
    return saturar((body + over + skin)*0.9, 1.4)
def rim(r, f=1800, d=0.35):
    t = t_(d); n = len(t)
    wood = modos([f, f*1.48, f*2.6], [0.6, 0.35, 0.15], [0.03, 0.02, 0.012], d, r)
    metal = modos([f*2.2, f*3.1], [0.12, 0.08], [0.12, 0.08], d, r)
    crack = filtro(ruido(n, r), "bp", (2500, 8000))*np.exp(-t/0.004)*0.6
    return S(wood, metal, crack, taiko(r, 140, d, 0.2)*0.15)
def platillo(r, d=2.6):
    n = int(SR*d); t = t_(d)
    x = filtro(ruido(n, r), "high", 3500)*np.exp(-t/0.8)*0.5
    x += sum(np.sin(2*np.pi*f*t + r.random()*6)*np.exp(-t/(0.6 + r.random())) for f in r.uniform(3000, 9000, 40))*0.01
    return x*np.clip(t/0.002, 0, 1)
def redoble(r, d=1.4, crescendo=True):
    n = int(SR*d); x = np.zeros(n); k = 0; tt = 0.0
    while tt < d - 0.05:
        a = (0.3 + 0.7*tt/d) if crescendo else 0.7
        c = filtro(ruido(int(SR*0.06), r), "bp", (900, 6000))*decaer(int(SR*0.06), 0.012)*a + modos([210], [0.25*a], [0.03], 0.06, r)
        p0 = int(SR*tt); x[p0:p0 + len(c)] += c[:n - p0]; tt += 0.035 + 0.004*r.random(); k += 1
    return x
def chime_notas(r, notas, sep=0.09, d=1.2, timbre="campana"):
    n = int(SR*d); x = np.zeros(n)
    for i, f in enumerate(notas):
        dd = d - i*sep
        if timbre == "campana": a = modos([f, f*2.76, f*5.4], [0.5, 0.22, 0.1], [0.5, 0.25, 0.12], dd, r)
        else:
            ts = t_(dd); a = sum(np.sin(2*np.pi*f*k*ts)/k**1.1 for k in range(1, 8))*np.clip(ts/0.02, 0, 1)*np.exp(-ts/0.3)*0.25
        p0 = int(SR*i*sep); x[p0:p0 + len(a)] += a[:n - p0]
    return reverb_corta(x, r, 0.04, 0.3, 0.22)[:n]
def multitud(r, d=3.0):
    n = int(SR*d); t = t_(d); x = np.zeros(n)
    for _ in range(int(d*90)):
        c = filtro(ruido(int(SR*0.03), r), "bp", (800, 5000))*decaer(int(SR*0.03), 0.006)
        p0 = r.integers(0, n - len(c)); x[p0:p0 + len(c)] += c*r.uniform(0.2, 1.0)
    e = np.clip(t/0.25, 0, 1)*np.clip((d - t)/1.2, 0, 1)
    return x*e + filtro(ruido(n, r, "rosa"), "bp", (300, 2000))*0.02*e

def juego():
    r = rng(2026); base = f"{OUT}/juego"
    for i in range(3): guardar(taiko(r, 84 + 6*i), f"{base}/pum_{i+1}", -12)
    for i in range(3): guardar(rim(r, 1750 + 120*i), f"{base}/tac_{i+1}", -13)
    guardar(S(taiko(r, 96, 1.2, 1.4), chime_notas(r, [1568, 2093], 0.03, 0.9)*0.35), f"{base}/pum_perfecto", -11)
    guardar(S(rim(r, 1900), chime_notas(r, [2093, 2637], 0.03, 0.9)*0.35), f"{base}/tac_perfecto", -12)
    guardar(chime_notas(r, [1568, 2349], 0.05, 0.8), f"{base}/juicio_perfecto", -16)
    guardar(chime_notas(r, [1175], 0.05, 0.6), f"{base}/juicio_bien", -18)
    t = t_(0.5); fallo = S(taiko(r, 60, 0.5, 0.3)*0.6, filtro(np.sign(np.sin(2*np.pi*70*t)), "low", 400)*np.exp(-t/0.12)*0.25)
    guardar(fallo, f"{base}/fallo", -16)
    guardar(redoble(r), f"{base}/redoble", -14)
    guardar(platillo(r), f"{base}/platillo", -14)
    guardar(click_madera(r, 2100, 0.12, 0.7), f"{base}/metronomo_tic", -15)
    guardar(click_madera(r, 1600, 0.12, 0.6), f"{base}/metronomo_toc", -16)
    for i, f in enumerate((1320, 1480, 1660)):
        guardar(S(click_madera(r, f, 0.25, 0.7), modos([f/2], [0.2], [0.08], 0.25, r)), f"{base}/cuenta_{3 - i}", -14)
    ya = S(taiko(r, 92, 1.0), platillo(r)*0.6)
    guardar(ya, f"{base}/cuenta_ya", -12)
    guardar(chime_notas(r, [784, 988, 1175, 1568], 0.08, 1.3, "brass"), f"{base}/frase_completa", -15)
    # fiebre: subida (riser) + platillo
    d = 1.6; n = int(SR*d); tt = t_(d)
    riser = filtro(ruido(n, r), "bp", (800, 6000))*np.linspace(0, 1, n)**2*0.4 + np.sin(fase(200*2**(tt*2)))*np.linspace(0, 1, n)**2*0.15
    guardar(np.concatenate([riser, S(platillo(r)*0.9, taiko(r, 88, 1.0))]), f"{base}/fiebre_on", -12)
    # bucle de fiebre: shaker en corcheas + pandereta a 100 bpm (8 tiempos)
    n = int(SR*8*BEAT); x = np.zeros(n)
    for i in range(16):
        c = filtro(ruido(int(SR*0.08), r), "high", 5000)*decaer(int(SR*0.08), 0.02)*(0.5 if i % 2 else 0.3)
        p0 = int(SR*i*BEAT/2); x[p0:p0 + len(c)] += c[:n - p0]
    for i in range(1, 8, 2):
        c = platillo(r, 0.3)*0.4; p0 = int(SR*i*BEAT); x[p0:p0 + len(c)] += c[:n - p0]
    guardar(x, f"{base}/fiebre_bucle", -20, bucle=True)
    # victoria: fanfarria de tambores (pum pum tac pum + redoble + platillo + acorde de metal)
    n = int(SR*4.0); x = np.zeros(n)
    for tt_, k in ((0, "p"), (0.3, "p"), (0.6, "t"), (0.9, "p")):
        c = taiko(r, 90) if k == "p" else rim(r); p0 = int(SR*tt_); x[p0:p0 + len(c)] += c[:n - p0]
    c = redoble(r, 0.9); p0 = int(SR*1.2); x[p0:p0 + len(c)] += c[:n - p0]
    c = S(platillo(r)*0.8, chime_notas(r, [523, 659, 784, 1047], 0.0, 2.0, "brass")); p0 = int(SR*2.1); x[p0:p0 + len(c)] += c[:n - p0]
    guardar(x, f"{base}/victoria", -12)
    guardar(chime_notas(r, [659, 587, 523], 0.18, 1.4, "brass")*0.8, f"{base}/resultado_suave", -16)
    guardar(click_madera(r, 2500, 0.06, 0.5), f"{base}/ui_click", -18)
    guardar(click_madera(r, 3100, 0.04, 0.25), f"{base}/ui_hover", -24)
    t = t_(0.5); sello = S(taiko(r, 70, 0.5, 0.2)*0.5, filtro(ruido(len(t), r), "low", 900)*np.exp(-t/0.05)*0.4)
    guardar(sello, f"{base}/sello_rango", -14)
    guardar(multitud(r), f"{base}/aplauso_publico", -18)
    n = int(SR*10); x = filtro(ruido(n, r, "rosa"), "bp", (150, 900))*0.05
    for _ in range(14):
        c = GS.frase(dict(PV["maestra_celestina"], f0=r.uniform(150, 260)), r, 4)*0.06; p0 = r.integers(0, n - len(c)); x[p0:p0 + len(c)] += c
    guardar(x, f"{base}/ambiente_escenario_bucle", -30, bucle=True)
    # palmadas de los personajes
    for i in range(3):
        c = filtro(ruido(int(SR*0.12), r), "bp", (900, 4500))*decaer(int(SR*0.12), 0.012)
        guardar(np.pad(c, (0, int(SR*0.1))), f"{OUT}/maestra_celestina/sfx/palmada_{i+1}", -16)
        c2 = filtro(ruido(int(SR*0.16), r), "bp", (400, 2500))*decaer(int(SR*0.16), 0.03)
        guardar(np.pad(c2, (0, int(SR*0.1))), f"{OUT}/don_garzon/sfx/aleteo_{i+1}", -18)
    t = t_(0.6); fb = np.sin(2*np.pi*2200*t)*np.clip(t/0.2, 0, 1)*np.exp(-t/0.25)*0.2
    guardar(fb, f"{OUT}/don_garzon/sfx/megafono_encender", -22)

if __name__ == "__main__":
    for n, p in PV.items():
        voz(n, p); pasos(n, p)
    golem_sfx(); juego()
    json.dump(REG, open(f"{OUT}/registro.json", "w"), indent=0)
    print(len(REG), "sonidos", round(sum(x[1] for x in REG), 1), "s")
