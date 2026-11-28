# Sonidos del Duelo de Líneas (todo sintetizado, original, OGG mono): voces de balbuceo de Don Agujas, Paco Bocina y
# Tomasa Remaches + SFX de arena, giros (en el tiempo / dorados), choques, segmentos dorados, cuenta atrás y bucles de música.
import sys, os, json
sys.path.insert(0, "/workspace/mixing-line-v4/sonidos/_gen"); sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/_gen")
import numpy as np
from dsp import *
from voz import silaba, material
import golems as GS
from comun import guardar, REG
from sonidos_comba import S, poner, click_madera, campana, whoosh, multitud, brass, silbato
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/3-duelo/sonidos"

PV = {
 # Don Agujas: voz media-grave de pizarra con resoplidos de vapor al final de cada sílaba; ceremonioso, pausado
 "golem_guardagujas": dict(f0=98, escala=0.86, vel=0.85, rango=0.3, material="piedra", cons="ptkʃ"[:3] + "s", voc="oaə", paso="rueda", vapor=0.5),
 # Paco Bocina: locutor de radio, rápido, dramático, con «bocina» (paso banda) y graznidos de urraca
 "paco_bocina": dict(f0=205, escala=1.08, vel=1.55, rango=0.6, material="ninguno", cons="kdtb", voc="aeo", paso="garra", subida=True, bocina=True),
 # Tomasa Remaches: grave y ronca, frases cortas y secas
 "tomasa_remaches": dict(f0=158, escala=0.98, vel=1.0, rango=0.25, material="ninguno", cons="gmrd", voc="oau", paso="bota", ronca=True),
}
def vapor(n, r, amp=0.4):
    t = np.arange(n)/SR; d = n/SR
    return filtro(ruido(n, r), "bp", (2500, 8000))*np.clip(t/0.02, 0, 1)*np.exp(-t/max(0.05, d*0.5))*amp
def post(x, p, r):
    x = material(x, p, r)
    if p.get("vapor"):
        cola = vapor(int(SR*0.18), r, p["vapor"]*0.5); x = np.concatenate([x, np.zeros(int(SR*0.02))]); x = S(x, np.pad(cola, (max(0, len(x) - int(SR*0.12)), 0)))
    if p.get("bocina"): x = saturar(filtro(x, "bp", (450, 3600))*1.6, 1.4)*0.8 + x*0.25
    if p.get("ronca"): x = x + filtro(ruido(len(x), r, "marron"), "bp", (90, 500))*np.abs(x).max()*0.12
    return x
def voz(nombre, p):
    r = rng(sum(map(ord, nombre)) + 33); base = f"{OUT}/{nombre}/voz"
    for i in range(10):
        c = r.choice(list(p["cons"]) + [""]); v = (r.choice(list(p["voc"])),)
        m = 1 + p["rango"]*(r.random() - 0.5)*1.2; d = (0.075 + 0.04*r.random())/p["vel"]**0.4
        guardar(post(silaba(p, r, c, v, d, ((0, m), (1, m*(1 + 0.08*(r.random() - 0.5))))), p, r), f"{base}/silaba_{i+1:02d}", -16)
    for k, x in GS.emotes(p, r).items(): guardar(post(x, dict(p, material="ninguno"), r) if p.get("bocina") else x, f"{base}/emote_{k}", -16)
    for i, (n, fin) in enumerate(((6, "neutral"), (8, "pregunta"), (10, "baja"))):
        x = GS.frase(p, r, n, final=fin)
        if p.get("bocina"): x = saturar(filtro(x, "bp", (450, 3600))*1.6, 1.4)*0.8 + x*0.25
        guardar(x, f"{base}/hablar_{i+1}", -16)
    Sx = lambda c, vv, d, f, **k: silaba(p, r, c, vv, d, f, **k)
    if nombre == "golem_guardagujas":
        t = t_(0.9); guardar(vapor(len(t), r, 0.6)*(0.6 + 0.4*np.sin(2*np.pi*3*t)**2), f"{base}/emote_resoplido", -17)
        guardar(silbato_tren(r, 1.3), f"{base}/emote_silbato", -15)
        guardar(silbato_tren(r, 1.6, caida=True), f"{base}/emote_descarrilo", -15)
        x = concat([Sx("t", ("o",), 0.14, ((0, 1.0), (1, 1.0))), Sx("k", ("a",), 0.2, ((0, 1.1), (1, 0.9)))], 0.12)
        guardar(post(x, p, r), f"{base}/emote_en_hora", -15)
    if nombre == "paco_bocina":
        x = concat([Sx("k", ("a",), 0.09, ((0, 1.9), (1, 1.6))) for _ in range(4)], 0.05)
        guardar(saturar(filtro(x, "bp", (900, 5000))*2, 1.6), f"{base}/emote_graznido", -16)
        x = concat([Sx("g", ("o",), 0.12, ((0, 1.2), (1, 1.4))), Sx("l", ("o", "o", "o"), 0.9, ((0, 1.4), (0.5, 1.7), (1, 1.2)))], 0.03)
        guardar(post(x, p, r), f"{base}/emote_gooool", -14)
        x = concat([Sx("", ("o", "u"), 0.5, ((0, 1.5), (1, 0.8)))], 0)
        guardar(post(x, p, r), f"{base}/emote_uuuy", -15)
    if nombre == "tomasa_remaches":
        x = concat([Sx("m", ("u",), 0.16, ((0, 0.9), (1, 0.85))), Sx("r", ("o",), 0.22, ((0, 0.8), (1, 0.72))), Sx("m", ("u",), 0.2, ((0, 0.78), (1, 0.7)))], 0.04)
        guardar(post(x, p, r), f"{base}/emote_refunfuno", -15)
        x = concat([Sx("h", ("a",), 0.1, ((0, 1.1 - 0.04*k), (1, 1.05 - 0.04*k))) for k in range(5)], 0.04)
        guardar(post(x, p, r), f"{base}/emote_risa_ronca", -15)
        t = t_(0.8); guardar(filtro(ruido(len(t), r), "bp", (300, 1800))*np.sin(np.pi*t/0.8)**2*0.4, f"{base}/emote_resoplo", -18)

def silbato_tren(r, d=1.2, caida=False):
    n = int(SR*d); t = t_(d)
    f = np.full(n, 1.0) if not caida else np.linspace(1.0, 0.72, n)**1.5
    x = sum(np.sin(fase(fb*f))*a for fb, a in ((440, 0.5), (554, 0.4), (659, 0.35)))
    x = x*(np.clip(t/0.08, 0, 1)*np.clip((d - t)/0.2, 0, 1)) + vapor(n, r, 0.25)
    return x*0.5
def clac_metal(r, f=1400, d=0.12, amp=0.6):
    return modos([f, f*2.3, f*3.9], [0.6, 0.35, 0.2], [0.03, 0.02, 0.01], d, r)*amp
def pasos(nombre, p):
    r = rng(sum(map(ord, nombre)) + 7); base = f"{OUT}/{nombre}/sfx"
    for i in range(3):
        if p["paso"] == "rueda":     # traqueteo de rueda de vagoneta sobre una junta de carril
            x = S(clac_metal(r, 600 + 60*i, 0.18, 0.6), poner(np.zeros(int(SR*0.3)), clac_metal(r, 650, 0.15, 0.45), 0.09), GS.pisada("piedra_pesada", r, 1.0)*0.5)
        elif p["paso"] == "garra":
            x = S(click_madera(r, 2600 + 300*r.random(), 0.05, 0.3), click_madera(r, 3400, 0.03, 0.15))
        else:
            x = S(click_madera(r, 1300 + 200*r.random(), 0.1, 0.5), modos([110], [0.4], [0.05], 0.16, r))
        guardar(np.pad(x, (0, int(SR*0.05))), f"{base}/paso_{i+1}", -20)

def golem_sfx():
    r = rng(104); b = f"{OUT}/golem_guardagujas/sfx"; pG = dict(GS.P["compas"], f0=98)
    guardar(GS.sentarse(pG, r), f"{b}/sentarse", -19); guardar(GS.emerger(pG, r), f"{b}/emerger", -17)
    guardar(GS.estatua(pG, r), f"{b}/estatua", -18); guardar(GS.despertar_estatua(pG, r), f"{b}/despertar_estatua", -17)
    guardar(S(campana(r, 1175, 1.2)*0.7, clac_metal(r, 2350, 0.2, 0.2)), f"{b}/ding", -16)
    x = np.zeros(int(SR*1.6))
    for i in range(24): poner(x, clac_metal(r, 3000 + 400*(i % 3), 0.03, 0.25*(1 - i/30)), 0.04*i + 0.002*i*i)
    guardar(x, f"{b}/aguja_giro", -20)
    guardar(S(clac_metal(r, 900, 0.25, 0.7), GS.pisada("piedra_pesada", r, 0.6)*0.3), f"{b}/semaforo_clac", -17)
    guardar(S(clac_metal(r, 500, 0.3, 0.6), click_madera(r, 800, 0.12, 0.4), poner(np.zeros(int(SR*0.5)), clac_metal(r, 1200, 0.2, 0.5), 0.12)), f"{b}/palanca_agujas", -16)
    t = t_(1.4); guardar(vapor(len(t), r, 0.7)*np.clip((1.4 - t)/0.6, 0, 1), f"{b}/vapor", -18)
    x = np.zeros(int(SR*1.2))
    for i in range(4): poner(x, S(clac_metal(r, 1500, 0.08, 0.4), filtro(ruido(int(SR*0.1), r), "bp", (2000, 6000))*decaer(int(SR*0.1), 0.03)*0.4), i*0.15)
    guardar(x, f"{b}/bandera_agitar", -18)

# ---------------------------------------------------------------- SFX de juego
def giro(r, f=1800, brillo=1.0):
    d = 0.22; n = int(SR*d); t = t_(d)
    clic = clac_metal(r, f, 0.1, 0.55)
    sw = filtro(ruido(n, r), "bp", (1500, 6000))*np.sin(np.pi*np.clip(t/0.16, 0, 1))**2*0.25*brillo
    return S(clic, sw)
def chispa_dorada(r, base=1568, d=1.0):
    x = np.zeros(int(SR*d))
    for i, f in enumerate((base, base*1.25, base*1.5, base*2)): poner(x, campana(r, f, 0.7, 0.8)*0.35, i*0.045)
    x += filtro(ruido(len(x), r), "high", 6000)*np.exp(-t_(d)/0.25)*0.06
    return x
def choque(r, peso=1.0, d=1.2):
    n = int(SR*d); t = t_(d)
    golpe = np.sin(fase(80*(1 + 1.2*np.exp(-t/0.02))))*np.exp(-t/0.14)*0.9*peso
    cruj = filtro(ruido(n, r), "bp", (800, 6000))*np.exp(-t/0.08)*0.6
    x = S(golpe, cruj)
    for _ in range(14):   # escombros de madera y chispas de latón
        c = click_madera(r, r.uniform(700, 2400), 0.05, r.uniform(0.1, 0.35)) if r.random() < 0.6 else clac_metal(r, r.uniform(2500, 5000), 0.05, r.uniform(0.05, 0.2))
        poner(x, c, 0.05 + r.random()*0.6)
    return saturar(x, 1.2)
def tic(r, f=2400, amp=0.4): return click_madera(r, f, 0.05, amp)
def musica(r, bpm):
    """bucle de duelo de 4 compases (16 tiempos): bombo en cada tiempo (el pulso de los giros), caja a contratiempo seco,
    ostinato de bajo pulsado en corcheas, metales de duelo cada 2 compases y una campanita en el 1 de cada compás."""
    b = 60.0/bpm; d = 16*b; n = int(SR*d); x = np.zeros(n)
    bajos = [73.4, 73.4, 87.3, 65.4]; acordes = [(294, 349, 440), (294, 349, 440), (262, 349, 440), (247, 330, 392)]
    for i in range(16):
        tk = t_(0.25); poner(x, np.sin(fase(55*(1 + 1.5*np.exp(-tk/0.015))))*np.exp(-tk/0.09)*0.7, i*b)
        poner(x, filtro(ruido(int(SR*0.06), r), "bp", (5000, 10000))*decaer(int(SR*0.06), 0.01)*0.15, i*b + b/2)
        if i % 2 == 1: poner(x, S(filtro(ruido(int(SR*0.12), r), "bp", (900, 4000))*decaer(int(SR*0.12), 0.03)*0.35, click_madera(r, 400, 0.08, 0.2)), i*b)
        for h in range(2):
            f = bajos[i//4]*(1 if h == 0 else 2 if i % 4 == 3 else 1.5); tb = t_(b*0.45)
            poner(x, (np.sin(2*np.pi*f*tb) + 0.5*np.sin(4*np.pi*f*tb) + 0.2*np.sin(6*np.pi*f*tb))*np.exp(-tb/(b*0.2))*0.3, i*b + h*b/2)
        if i % 4 == 0: poner(x, campana(r, 1175, 0.4, 0.5)*0.1, i*b)
        if i in (0, 8):
            poner(x, brass(r, list(acordes[i//4]), 0.0, b*1.5)*0.45, i*b)
        if i in (6, 14):
            poner(x, brass(r, [acordes[i//4][2], acordes[i//4][1]], b*0.5, b*1.5)*0.35, i*b)
    return x

def juego():
    r = rng(3033); base = f"{OUT}/juego"
    for i in range(3): guardar(giro(r, 1700 + 250*i), f"{base}/giro_{i+1}", -15)
    guardar(tic(r, 3200, 0.3), f"{base}/giro_encolado", -22)
    guardar(S(giro(r, 2100, 1.3), chispa_dorada(r)), f"{base}/giro_dorado", -13)
    guardar(tic(r, 2200, 0.35), f"{base}/pulso_tic", -24)
    guardar(S(tic(r, 1700, 0.5), campana(r, 1175, 0.25, 0.4)*0.2), f"{base}/pulso_acento", -21)
    guardar(choque(r), f"{base}/choque", -12)
    guardar(choque(r, 1.3, 1.4), f"{base}/choque_muro", -12)
    guardar(S(choque(r, 1.4, 1.6), poner(np.zeros(int(SR*1.6)), choque(r, 1.0, 1.2), 0.06)), f"{base}/choque_doble", -12)
    d = 1.4; t = t_(d); guardar(S(np.sin(fase(660*np.exp(-t*1.1)))*np.exp(-t/0.5)*0.3, campana(r, 440, 1.2)*0.3), f"{base}/eliminado", -15)
    x = np.zeros(int(SR*1.6))
    for i in range(10): poner(x, campana(r, 2093 + 140*(i % 3), 0.5, 0.6)*0.12, i*0.1)
    x += filtro(ruido(len(x), r), "high", 7000)*np.sin(np.pi*t_(1.6)/1.6)**2*0.05
    guardar(x, f"{base}/dorado_segmento", -18)
    guardar(chispa_dorada(r, 2093, 0.9), f"{base}/nota_dorada", -15)
    guardar(S(chispa_dorada(r, 1318, 1.4), brass(r, [784, 988, 1175], 0.06, 1.2)*0.5), f"{base}/racha_dorada", -14)
    for i, f in enumerate((988, 1175, 1318)): guardar(S(campana(r, f, 0.6, 0.6)*0.5, clac_metal(r, f*1.4, 0.12, 0.3)), f"{base}/cuenta_{3 - i}", -14)
    guardar(S(silbato_tren(r, 0.7), brass(r, [587, 740, 880, 1175], 0.0, 1.0)*0.5), f"{base}/cuenta_ya", -12)
    d = 1.2; n = int(SR*d); tt = t_(d)
    guardar(filtro(ruido(n, r), "bp", (800, 6000))*np.linspace(0, 1, n)**2*0.35 + np.sin(fase(220*2**(tt*1.5)))*np.linspace(0, 1, n)**2*0.15, f"{base}/tempo_sube", -15)
    guardar(S(silbato(r, 0.5, 2600), brass(r, [587, 523], 0.15, 0.9)*0.5), f"{base}/ronda_fin", -14)
    x = np.zeros(int(SR*4.0)); poner(x, silbato_tren(r, 1.0), 0.0)
    for i in range(6): poner(x, campana(r, (1175, 1480, 1760)[i % 3], 1.2)*0.4, 0.9 + i*0.12)
    poner(x, brass(r, [587, 740, 880, 1175], 0.0, 2.2), 1.6); guardar(x, f"{base}/victoria", -12)
    guardar(brass(r, [659, 587, 523], 0.18, 1.4)*0.8, f"{base}/resultado_suave", -16)
    guardar(click_madera(r, 2500, 0.06, 0.5), f"{base}/ui_click", -18)
    guardar(click_madera(r, 3100, 0.04, 0.25), f"{base}/ui_hover", -24)
    t = t_(0.5); guardar(S(clac_metal(r, 500, 0.3, 0.5), filtro(ruido(len(t), r), "low", 900)*np.exp(-t/0.05)*0.4), f"{base}/sello_rango", -14)
    guardar(campana(r, 1760, 0.5, 0.6)*0.6, f"{base}/unirse", -18)
    guardar(S(clac_metal(r, 420, 0.35, 0.7), click_madera(r, 900, 0.1, 0.3)), f"{base}/palanca_bots_on", -16)
    guardar(S(clac_metal(r, 360, 0.35, 0.7), click_madera(r, 700, 0.1, 0.3)), f"{base}/palanca_bots_off", -16)
    guardar(S(whoosh(r, 0.5, (300, 1800)), clac_metal(r, 700, 0.3, 0.3)), f"{base}/puerta_salida", -17)
    guardar(multitud(r), f"{base}/aplauso_publico", -18)
    guardar(S(multitud(r, 2.0)*0.6, choque(r, 0.4, 1.0)*0.2), f"{base}/publico_uy", -19)
    n = int(SR*10); x = filtro(ruido(n, r, "rosa"), "bp", (150, 900))*0.05
    for _ in range(16):
        c = GS.frase(dict(PV["tomasa_remaches"], f0=r.uniform(140, 260)), r, 4)*0.06; p0 = r.integers(0, n - len(c)); x[p0:p0 + len(c)] += c
    guardar(x, f"{base}/ambiente_bucle", -30, bucle=True)
    for bpm in (100, 112, 124, 136):
        guardar(musica(r, bpm), f"{base}/musica_{bpm}_bucle", -18, bucle=True)

if __name__ == "__main__":
    for n, p in PV.items():
        voz(n, p); pasos(n, p)
    golem_sfx(); juego()
    import glob
    for w in glob.glob(f"{OUT}/**/*.wav", recursive=True): os.remove(w)
    json.dump(REG, open(f"{OUT}/registro.json", "w"), indent=0)
    print(len(REG), "sonidos", round(sum(x[1] for x in REG), 1), "s")
