# Sonidos de La Orquesta del Granero (todo sintetizado, original, OGG mono): voces de balbuceo de Maese Fuelle, Remigio Pajares y
# Lula Clavijas + SFX de dirección (avisos de sección, entradas, armonía, ovación), timbres de sección para la melodía, 3 piezas de fondo.
# Las «voces» de los animales músicos NO se generan aquí: se reutilizan las del pack v4 (animales/<especie>/voz_N).
import sys, os, json
sys.path.insert(0, "/workspace/mixing-line-v4/sonidos/_gen"); sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/_gen")
import numpy as np
from dsp import *
from voz import silaba, material
import golems as GS
from comun import guardar, REG
from sonidos_comba import S, poner, click_madera, campana, whoosh, multitud, brass, silbato
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/4-orquesta/sonidos"

PV = {
 # Maese Fuelle: voz grave y aireada de armonio, con «musette» (copia desafinada) y soplo de fuelle; teatral, alarga las vocales
 "golem_fuelle": dict(f0=104, escala=0.88, vel=0.8, rango=0.55, material="ninguno", cons="fbmv", voc="oaə", paso="rueda", fuelle=True),
 # Remigio Pajares: anciano, pausado, voz cascada y algo nasal
 "remigio_pajares": dict(f0=126, escala=0.96, vel=0.85, rango=0.3, material="ninguno", cons="pdmk", voc="oeu", paso="zapato", ronca=True),
 # Lula Clavijas: joven, rápida, aguda y luminosa; tararea «laaa»
 "lula_clavijas": dict(f0=262, escala=1.12, vel=1.4, rango=0.55, material="ninguno", cons="ltnd", voc="aie", paso="botin"),
}
def soplo(n, r, amp=0.35):
    t = np.arange(n)/SR; d = n/SR
    return filtro(ruido(n, r), "bp", (500, 3000))*np.clip(t/0.05, 0, 1)*np.clip((d - t)/0.1, 0, 1)*amp
def post(x, p, r):
    x = material(x, p, r)
    if p.get("fuelle"):
        n = len(x); tt = np.arange(n)/SR
        y = np.interp(np.arange(n)*1.012, np.arange(n), x, right=0)       # copia desafinada (+20 cents): musette de acordeón
        x = (x + 0.55*y)*(1 + 0.12*np.sin(2*np.pi*6*tt)) + soplo(n, r, np.abs(x).max()*0.15)
    if p.get("ronca"): x = x + filtro(ruido(len(x), r, "marron"), "bp", (90, 500))*np.abs(x).max()*0.1
    return x
def voz(nombre, p):
    r = rng(sum(map(ord, nombre)) + 44); base = f"{OUT}/{nombre}/voz"
    for i in range(10):
        c = r.choice(list(p["cons"]) + [""]); v = (r.choice(list(p["voc"])),)
        m = 1 + p["rango"]*(r.random() - 0.5)*1.2; d = (0.075 + 0.04*r.random())/p["vel"]**0.4
        guardar(post(silaba(p, r, c, v, d, ((0, m), (1, m*(1 + 0.08*(r.random() - 0.5))))), p, r), f"{base}/silaba_{i+1:02d}", -16)
    for k, x in GS.emotes(p, r).items(): guardar(post(x, dict(p, material="ninguno"), r), f"{base}/emote_{k}", -16)
    for i, (n, fin) in enumerate(((6, "neutral"), (8, "pregunta"), (10, "baja"))):
        guardar(post(GS.frase(p, r, n, final=fin), dict(p, material="ninguno"), r), f"{base}/hablar_{i+1}", -16)
    Sx = lambda c, vv, d, f, **k: silaba(p, r, c, vv, d, f, **k)
    if nombre == "golem_fuelle":
        x = concat([Sx("b", ("a",), 0.16, ((0, 1.0), (1, 1.1))), Sx("v", ("i",), 0.18, ((0, 1.25), (1, 1.2))), Sx("s", ("i",), 0.3, ((0, 1.5), (1, 1.6)))], 0.04)
        guardar(post(x, p, r), f"{base}/emote_bravisimo", -14)
        x = concat([Sx("h", ("a",), 0.12, ((0, 1.0 + 0.25*k), (1, 1.0 + 0.25*k))) for k in (0, 1, 2, 3)], 0.02)   # se ríe en arpegio
        guardar(post(x, p, r), f"{base}/emote_risa_acorde", -15)
        t = t_(1.1); guardar(soplo(len(t), r, 0.6)*np.sin(np.pi*t/1.1), f"{base}/emote_fuellazo", -17)
        x = Sx("l", ("a", "a", "a"), 1.3, ((0, 1.0), (1, 1.0)))
        guardar(post(x, p, r), f"{base}/emote_laaa", -15)
        x = concat([Sx("", ("o",), 0.5, ((0, 1.3), (1, 0.75)))], 0); guardar(post(x, p, r), f"{base}/emote_oh_no", -15)
    if nombre == "remigio_pajares":
        x = concat([Sx("m", ("a",), 0.14, ((0, 1.0), (1, 0.95))), Sx("s", ("e",), 0.16, ((0, 1.05), (1, 0.9))), Sx("t", ("o",), 0.24, ((0, 0.95), (1, 0.8)))], 0.05)
        guardar(post(x, p, r), f"{base}/emote_maestro", -15)
        x = concat([Sx("h", ("e",), 0.1, ((0, 1.0 - 0.03*k), (1, 0.97 - 0.03*k))) for k in range(4)], 0.05)
        guardar(post(x, p, r), f"{base}/emote_risa_vieja", -15)
        x = concat([Sx("m", ("u",), 0.2, ((0, 1.0), (1, 0.85))), Sx("h", ("u",), 0.3, ((0, 0.9), (1, 0.8)))], 0.05)
        guardar(post(x, p, r), f"{base}/emote_carraspeo", -16)
        x = concat([Sx("", ("o", "u"), 0.5, ((0, 1.1), (1, 1.4))), Sx("", ("e",), 0.3, ((0, 1.4), (1, 1.2)))], 0.02)   # se le quiebra la voz
        guardar(post(x, p, r), f"{base}/emote_emocion", -15)
    if nombre == "lula_clavijas":
        x = Sx("l", ("a", "a", "a"), 1.1, ((0, 1.682), (1, 1.682)))       # el «la» de 440 Hz (f0 262 x 1,68)
        guardar(post(x, p, r), f"{base}/emote_la440", -15)
        x = concat([Sx("d", ("i",), 0.08, ((0, 1.2 + 0.1*k), (1, 1.25 + 0.1*k))) for k in range(5)], 0.03)
        guardar(post(x, p, r), f"{base}/emote_risita", -15)
        x = concat([Sx("", ("u",), 0.2, ((0, 1.0), (1, 1.3))), Sx("p", ("i",), 0.12, ((0, 1.3), (1, 1.3)))], 0.04)
        guardar(post(x, p, r), f"{base}/emote_uy_desafina", -15)
        x = concat([Sx("t", ("a",), 0.1, ((0, 1.2), (1, 1.2))), Sx("r", ("a",), 0.1, ((0, 1.4), (1, 1.4))), Sx("r", ("i",), 0.2, ((0, 1.6), (1, 1.5)))], 0.02)
        guardar(post(x, p, r), f"{base}/emote_tarari", -15)

def tabla(r, f=1300, d=0.1, amp=0.5): return click_madera(r, f, d, amp)
def pasos(nombre, p):
    r = rng(sum(map(ord, nombre)) + 9); base = f"{OUT}/{nombre}/sfx"
    for i in range(3):
        if p["paso"] == "rueda":     # ruedecilla de latón sobre tablas + crujido del mueble
            x = S(modos([520 + 40*i, 1300], [0.5, 0.2], [0.04, 0.02], 0.2, r)*0.5, GS.pisada("piedra_pesada", r, 0.8)*0.4, tabla(r, 700, 0.12, 0.3))
        elif p["paso"] == "zapato":
            x = S(tabla(r, 1100 + 150*r.random(), 0.09, 0.5), modos([140], [0.3], [0.04], 0.14, r))
        else:
            x = S(tabla(r, 1600 + 250*r.random(), 0.07, 0.4), tabla(r, 2600, 0.03, 0.15))
        guardar(np.pad(x, (0, int(SR*0.05))), f"{base}/paso_{i+1}", -20)

def lengueta(f, d, r, brillo=1.0, vibr=0.0, ataque=0.03, tau=None):
    """voz de lengüeta (armonio/acordeón): diente de sierra suavizado + pulso, con ataque de fuelle."""
    t = t_(d); ph = fase(f*(1 + vibr*np.sin(2*np.pi*5.5*t)))
    x = sum(np.sin(k*ph)/k**(1.25 - 0.25*brillo) for k in range(1, 12))
    e = np.clip(t/ataque, 0, 1)*np.clip((d - t)/0.06, 0, 1)
    if tau: e = e*np.exp(-t/tau)
    return x*e*0.25
def golem_sfx():
    r = rng(105); b = f"{OUT}/golem_fuelle/sfx"; pG = dict(GS.P["compas"], f0=104)
    guardar(GS.sentarse(pG, r), f"{b}/sentarse", -19); guardar(GS.emerger(pG, r), f"{b}/emerger", -17)
    guardar(GS.estatua(pG, r), f"{b}/estatua", -18); guardar(GS.despertar_estatua(pG, r), f"{b}/despertar_estatua", -17)
    t = t_(1.6); guardar(soplo(len(t), r, 0.5)*np.sin(np.pi*t/1.6)**0.5, f"{b}/fuelle_inspira", -18)
    x = S(lengueta(220, 1.6, r, 0.8), lengueta(277.2, 1.6, r, 0.8)*0.7, lengueta(329.6, 1.6, r, 0.8)*0.6) + soplo(int(SR*1.6), r, 0.08)
    guardar(x, f"{b}/fuelle_acorde", -16)
    t = t_(2.2); x = np.sin(2*np.pi*440*t)*np.exp(-t/1.2)*0.5 + np.sin(2*np.pi*440*2.0*t)*np.exp(-t/0.2)*0.12
    guardar(x*(1 + 0.04*np.sin(2*np.pi*3*t)), f"{b}/diapason", -16)
    for i, f in enumerate((262, 330, 392)): guardar(S(tabla(r, 2000, 0.03, 0.3), lengueta(f, 0.35, r, 1.0, tau=0.25)), f"{b}/tecla_{i+1}", -17)
    x = np.zeros(int(SR*1.0))
    for i in range(3): poner(x, whoosh(r, 0.25, (1200, 5000), 0.4), i*0.28)
    guardar(x, f"{b}/batuta_aire", -19)
    guardar(S(tabla(r, 900, 0.15, 0.6), modos([180, 410], [0.4, 0.2], [0.1, 0.05], 0.4, r)), f"{b}/carpeta_cierra", -17)

# ---------------------------------------------------------------- timbres de sección (una nota base; el juego la transpone con PlaybackSpeed)
def timbre(sec, r, f, d=0.6):
    t = t_(d)
    if sec == "rana":     # fagot con croar: lengüeta grave + modulación gutural al inicio
        x = lengueta(f, d, r, 0.6, 0.01, 0.02)*(1 + 0.5*np.exp(-t/0.06)*np.sin(2*np.pi*28*t))
        x = filtro(x, "low", 2200)
    elif sec == "gallina":  # clarinete picado con «cloc» de ataque
        ph = fase(np.full(len(t), f)); x = sum(np.sin(k*ph)/k for k in (1, 3, 5, 7, 9))*np.clip(t/0.012, 0, 1)*np.exp(-t/0.22)*0.3
        x = S(x, tabla(r, 1800, 0.03, 0.25))
    elif sec == "vaca":     # tuba con mugido: subida de tono al inicio, cencerro suave
        ff = f*(0.94 + 0.06*np.clip(t/0.12, 0, 1)); ph = fase(ff)
        x = sum(np.sin(k*ph)/k**1.4 for k in range(1, 9))*np.clip(t/0.05, 0, 1)*np.clip((d - t)/0.1, 0, 1)*0.3
        x = S(filtro(x, "low", 1500), campana(r, 740, 0.4, 0.5)*0.06)
    else:                   # pato: oboe nasal con «cuac» (formante abierto que se cierra)
        x = lengueta(f, d, r, 1.2, 0.015, 0.015)
        x = filtro(x, "bp", (600, 3500))*1.6 + x*0.2
        x = x*np.clip((d - t)/0.08, 0, 1)
    return reverb_corta(x, r, 0.04, 0.3, 0.2)[:len(x)]
NOTA_BASE = {"rana": 130.81, "gallina": 523.25, "vaca": 65.41, "pato": 261.63}     # C3, C5, C2, C4
def aviso(sec, r):
    """la señal UN tiempo antes (estilo Rhythm Heaven): rana = garganta que se infla, gallina = cabeza arriba (cloqueo),
    vaca = cencerro, pato = aleteo. Siempre con forma y sonido propios (no depende del color)."""
    if sec == "rana":
        d = 0.35; t = t_(d); return np.sin(fase(180*(1 + 1.4*t/d)))*np.sin(np.pi*t/d)*0.5
    if sec == "gallina":
        return S(tabla(r, 1500, 0.04, 0.5), poner(np.zeros(int(SR*0.3)), tabla(r, 1900, 0.04, 0.4), 0.11))
    if sec == "vaca":
        return S(campana(r, 620, 0.6, 0.7)*0.6, tabla(r, 800, 0.06, 0.4))
    x = np.zeros(int(SR*0.4))
    for i in range(4): poner(x, filtro(ruido(int(SR*0.05), r), "bp", (700, 3000))*decaer(int(SR*0.05), 0.015)*0.6, i*0.07)
    return x
def musica(r, bpm, pieza):
    """fondo de 4 compases (16 tiempos) — la melodía la ponen las secciones en cada entrada.
    pieza 1 «Polca del Pajar» (bajo-acorde de polca), 2 «Nana de la Vaca» (arpegios lentos), 3 «Galop de las Gallinas» (galope)."""
    b = 60.0/bpm; d = 16*b; x = np.zeros(int(SR*d))
    prog = {1: [(130.8, (262, 330, 392)), (98.0, (247, 294, 392)), (110.0, (262, 330, 440)), (98.0, (247, 294, 392))],
            2: [(87.3, (220, 262, 349)), (98.0, (247, 294, 392)), (65.4, (196, 262, 330)), (98.0, (247, 294, 392))],
            3: [(146.8, (294, 370, 440)), (110.0, (277, 330, 440)), (123.5, (294, 370, 494)), (110.0, (277, 330, 440))]}[pieza]
    for i in range(16):
        bajo, ac = prog[i//4]
        if pieza == 1:    # polca: bajo en 1 y 3, acorde de armonio a contratiempo
            if i % 2 == 0: poner(x, lengueta(bajo*(1 if i % 4 == 0 else 1.5)/2, b*0.45, r, 0.5, tau=b*0.4)*1.2, i*b)
            poner(x, S(*[lengueta(f, b*0.3, r, 0.8, tau=b*0.2)*0.4 for f in ac]), i*b + b/2)
            poner(x, tabla(r, 2400, 0.03, 0.15), i*b)
        elif pieza == 2:  # nana: arpegio en corcheas, bajo largo en cada compás
            if i % 4 == 0: poner(x, lengueta(bajo, b*3.8, r, 0.4, 0.004, 0.2)*0.8, i*b)
            for h in range(2): poner(x, campana(r, ac[(i*2 + h) % 3]*2, b*1.2, 0.5)*0.12, i*b + h*b/2)
        else:             # galop: bajo en cada tiempo, acorde corto en las corcheas débiles, caja en 2 y 4
            poner(x, lengueta(bajo/2, b*0.35, r, 0.6, tau=b*0.25)*1.1, i*b)
            poner(x, S(*[lengueta(f, b*0.18, r, 1.0, tau=b*0.1)*0.35 for f in ac]), i*b + b/2)
            if i % 2 == 1: poner(x, filtro(ruido(int(SR*0.1), r), "bp", (1200, 5000))*decaer(int(SR*0.1), 0.025)*0.3, i*b)
        if i % 4 == 0: poner(x, campana(r, 1046.5, 0.5, 0.4)*0.06, i*b)
    return reverb_corta(x, r, 0.05, 0.35, 0.18)[:len(x)]
PIEZAS = {1: ("polca_pajar", 104), 2: ("nana_vaca", 88), 3: ("galop_gallinas", 120)}

def juego():
    r = rng(4044); base = f"{OUT}/juego"
    for sec in ("rana", "gallina", "vaca", "pato"):
        guardar(timbre(sec, r, NOTA_BASE[sec]), f"{base}/nota_{sec}", -15)
        guardar(aviso(sec, r), f"{base}/aviso_{sec}", -16)
    for i, f in enumerate((1568, 1760, 2093)): guardar(S(campana(r, f, 0.5, 0.7)*0.35, whoosh(r, 0.2, (2000, 7000), 0.2)), f"{base}/entrada_perfecta_{i+1}", -15)
    guardar(S(campana(r, 1318, 0.35, 0.5)*0.25, tabla(r, 2600, 0.03, 0.2)), f"{base}/entrada_bien", -17)
    t = t_(0.6); guardar(S(lengueta(233, 0.6, r, 1.0, 0.04)*0.6, lengueta(247, 0.6, r, 1.0)*0.5)*np.exp(-t/0.3), f"{base}/entrada_fallo", -16)  # nota agria (semitono)
    guardar(tabla(r, 900, 0.05, 0.25), f"{base}/gesto_vacio", -22)
    guardar(whoosh(r, 0.22, (1500, 6000), 0.5), f"{base}/batuta_swish", -18)
    for k in range(1, 5):
        x = np.zeros(int(SR*0.9))
        for j in range(k): poner(x, campana(r, 784*2**(j*4/12), 0.6, 0.6)*0.25, j*0.05)
        guardar(x, f"{base}/armonia_{k}", -16)
    t = t_(0.9); guardar(np.sin(fase(523*np.exp(-t*0.9)))*np.exp(-t/0.4)*0.3, f"{base}/armonia_rota", -17)
    for i in range(3): guardar(S(filtro(ruido(int(SR*0.05), r), "bp", (900, 4500))*decaer(int(SR*0.05), 0.012)*0.8, tabla(r, 1200 + 200*i, 0.02, 0.2)), f"{base}/palmada_{i+1}", -17)
    x = S(multitud(r, 3.5), brass(r, [523, 659, 784, 1046], 0.08, 2.2)*0.5); guardar(x, f"{base}/ovacion_llena", -13)
    guardar(multitud(r, 2.5)*0.8, f"{base}/aplauso_publico", -18)
    for i in range(4): guardar(S(tabla(r, 1700, 0.06, 0.5), campana(r, (784, 784, 784, 1046.5)[i], 0.4, 0.5)*0.3), f"{base}/cuenta_{i+1}", -15)
    guardar(S(brass(r, [523, 659, 784, 1046], 0.05, 1.4), soplo(int(SR*1.4), r, 0.1)), f"{base}/pieza_empieza", -14)
    x = np.zeros(int(SR*4.0)); poner(x, brass(r, [523, 659, 784, 1046, 1318], 0.07, 2.5), 0.0); poner(x, multitud(r, 3.6), 0.3)
    guardar(x, f"{base}/rango_bravo", -12)
    x = np.zeros(int(SR*3.0)); poner(x, brass(r, [523, 659, 784], 0.08, 1.6)*0.8, 0.0); poner(x, multitud(r, 2.6)*0.6, 0.2)
    guardar(x, f"{base}/rango_aplausos", -14)
    x = np.zeros(int(SR*3.0)); poner(x, tabla(r, 600, 0.2, 0.3), 0.2)
    for i in range(3): poner(x, filtro(ruido(int(SR*0.04), r), "bp", (900, 4000))*decaer(int(SR*0.04), 0.01)*0.4, 1.0 + i*0.55)   # tres palmadas sueltas
    poner(x, filtro(ruido(int(SR*1.2), r, "rosa"), "bp", (2000, 6000))*0.03, 0.0)            # grillos/silencio
    guardar(x, f"{base}/rango_silencio", -18)
    guardar(tabla(r, 2500, 0.06, 0.5), f"{base}/ui_click", -18)
    guardar(tabla(r, 3100, 0.04, 0.25), f"{base}/ui_hover", -24)
    t = t_(0.5); guardar(S(tabla(r, 500, 0.3, 0.6), filtro(ruido(len(t), r), "low", 900)*np.exp(-t/0.05)*0.4), f"{base}/sello_rango", -14)
    guardar(campana(r, 1760, 0.5, 0.6)*0.6, f"{base}/unirse", -18)
    guardar(S(tabla(r, 700, 0.12, 0.4), lengueta(392, 0.4, r, 0.8, tau=0.3)*0.4), f"{base}/subir_atril", -17)
    n = int(SR*10); x = filtro(ruido(n, r, "rosa"), "bp", (150, 900))*0.05
    for _ in range(16):
        c = GS.frase(dict(PV["remigio_pajares"], f0=r.uniform(130, 280)), r, 4)*0.06; p0 = r.integers(0, n - len(c)); x[p0:p0 + len(c)] += c
    for _ in range(5):   # afinación de fondo: notas largas sueltas
        c = lengueta(r.choice([220, 330, 440]), 1.2, r, 0.6, 0.01, 0.2)*0.05; p0 = r.integers(0, n - len(c)); x[p0:p0 + len(c)] += c
    guardar(x, f"{base}/ambiente_bucle", -30, bucle=True)
    for k, (nm, bpm) in PIEZAS.items():
        guardar(musica(r, bpm, k), f"{base}/musica_{nm}_bucle", -18, bucle=True)

if __name__ == "__main__":
    for n, p in PV.items():
        voz(n, p); pasos(n, p)
    golem_sfx(); juego()
    import glob
    for w in glob.glob(f"{OUT}/**/*.wav", recursive=True): os.remove(w)
    json.dump(REG, open(f"{OUT}/registro.json", "w"), indent=0)
    print(len(REG), "sonidos", round(sum(x[1] for x in REG), 1), "s")
