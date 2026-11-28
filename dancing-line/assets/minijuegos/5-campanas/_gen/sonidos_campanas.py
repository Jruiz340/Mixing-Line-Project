# Sonidos de La Campanería (todo sintetizado, original, OGG mono): seis campanas afinadas (Do Re Mi Sol La Do') con golpe,
# nota sostenida (bucle de redoble suave) y fallo «cazuela»; campana mayor; voces de balbuceo de Tío Crisol, Adelina Repiques y
# Gaspar Cigüeño con emotes; SFX del horno, el martillo y el autómata de latón; cuenta, armonía, rangos, UI y 3 canciones de fondo.
import sys, os, json
sys.path.insert(0, "/workspace/mixing-line-v4/sonidos/_gen"); sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/_gen")
import numpy as np
from dsp import *
from voz import silaba, material
import golems as GS
from comun import guardar, REG
from sonidos_comba import S, poner, click_madera, whoosh, multitud, brass
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/5-campanas/sonidos"

PV = {
 # Tío Crisol: graaave, chisporroteo de brasas (material lava), resopla; habla despacio y con orgullo
 "golem_fundidor": dict(f0=80, escala=0.8, vel=0.75, rango=0.3, material="lava", cons="gbrm", voc="oəu", paso="piedra_pesada", aspero=0.4),
 # Adelina Repiques: abuelita medio sorda que GRITA: aguda, cascada, vocales abiertas
 "adelina_repiques": dict(f0=232, escala=1.06, vel=1.05, rango=0.6, material="ninguno", cons="dnbk", voc="aoe", paso="zueco", ronca=True, grito=True),
 # Gaspar Cigüeño: nasal y melancólico, con crotoreo (clac-clac de pico)
 "gaspar_cigueno": dict(f0=168, escala=1.0, vel=0.95, rango=0.4, material="ninguno", cons="ktp", voc="euə", paso="pata", nasal=True),
}
NOTAS = [("do", 261.63), ("re", 293.66), ("mi", 329.63), ("sol", 392.00), ("la", 440.00), ("do2", 523.25)]

def campana_real(f, d, r, brillo=1.0, golpe=1.0):
    """campana de bronce: parciales de campana de iglesia (hum, prime, tercera menor, quinta, nominal...) con batido."""
    rat = [0.5, 1.0, 1.183, 1.506, 2.0, 2.514, 2.662, 3.011, 4.166]
    amp = [0.35, 0.5, 0.42, 0.18, 0.45*brillo, 0.2*brillo, 0.12*brillo, 0.1*brillo, 0.06*brillo]
    tau = [d*0.9, d*0.6, d*0.45, d*0.3, d*0.35, d*0.2, d*0.15, d*0.12, d*0.08]
    t = t_(d); x = np.zeros(len(t))
    for k, (q, a, ta) in enumerate(zip(rat, amp, tau)):
        fb = f*q*(1 + 0.0015*r.standard_normal())
        x += a*np.sin(2*np.pi*fb*t + r.random()*6)*np.exp(-t/ta)*(1 + 0.08*np.sin(2*np.pi*(0.7 + k*0.3)*t))
    x += filtro(ruido(len(t), r), "bp", (2000, 8000))*np.exp(-t/0.006)*0.5*golpe     # golpe del badajo
    return x*np.clip(t/0.0015, 0, 1)*0.5
def cazuela(f, r):
    """fallo: campana tapada con la mano — clanc corto, desafinado y sin cola."""
    t = t_(0.35)
    x = sum(np.sin(2*np.pi*f*q*1.06*t)*np.exp(-t/0.05)*a for q, a in ((1, 0.5), (1.41, 0.4), (2.3, 0.3), (3.7, 0.2)))
    return S(x*0.5, filtro(ruido(len(t), r), "bp", (500, 3000))*np.exp(-t/0.02)*0.4)
def redoble(f, r, d=2.0):
    """nota sostenida: redoble suave de badajo (bucle perfecto: 16 golpes en d segundos)."""
    x = np.zeros(int(SR*d)); n = 16
    for i in range(n):
        c = campana_real(f, 0.9, r, 0.6, 0.25)*(0.55 + 0.1*(i % 2)); p0 = int(i*d/n*SR)
        e = min(len(c), len(x) - p0); x[p0:p0 + e] += c[:e]; x[:len(c) - e] += c[e:]       # la cola vuelve al principio (bucle)
    return x

def post(x, p, r):
    x = material(x, p, r)
    if p.get("ronca"): x = x + filtro(ruido(len(x), r, "marron"), "bp", (90, 500))*np.abs(x).max()*0.1
    if p.get("grito"): x = np.tanh(x/(np.abs(x).max() + 1e-9)*2.2)*np.abs(x).max()          # saturación de voz gritada
    if p.get("nasal"): x = filtro(x, "bp", (350, 3800))*1.5 + x*0.25
    return x
def clac(r, n=3, sep=0.06):
    x = np.zeros(int(SR*(sep*n + 0.1)))
    for i in range(n): poner(x, S(click_madera(r, 1500 + 200*r.random(), 0.03, 0.6), click_madera(r, 2600, 0.015, 0.3)), i*sep)
    return x
def voz(nombre, p):
    r = rng(sum(map(ord, nombre)) + 55); base = f"{OUT}/{nombre}/voz"
    for i in range(10):
        c = r.choice(list(p["cons"]) + [""]); v = (r.choice(list(p["voc"])),)
        m = 1 + p["rango"]*(r.random() - 0.5)*1.2; d = (0.075 + 0.04*r.random())/p["vel"]**0.4
        guardar(post(silaba(p, r, c, v, d, ((0, m), (1, m*(1 + 0.08*(r.random() - 0.5))))), p, r), f"{base}/silaba_{i+1:02d}", -16)
    for k, x in GS.emotes(p, r).items(): guardar(post(x, dict(p, material="ninguno"), r), f"{base}/emote_{k}", -16)
    for i, (n, fin) in enumerate(((6, "neutral"), (8, "pregunta"), (10, "baja"))):
        guardar(post(GS.frase(p, r, n, final=fin), dict(p, material="ninguno"), r), f"{base}/hablar_{i+1}", -16)
    Sx = lambda c, vv, d, f, **k: silaba(p, r, c, vv, d, f, **k)
    if nombre == "golem_fundidor":
        x = Sx("m", ("ə", "ə", "ə"), 1.4, ((0, 1.0), (1, 1.0)))                       # tararea la nota (hmmmm)
        guardar(post(x, dict(p, material="ninguno"), r), f"{base}/emote_hmmm", -15)
        x = concat([Sx("b", ("o",), 0.2, ((0, 1.0), (1, 1.15))), Sx("r", ("o",), 0.32, ((0, 1.2), (1, 1.3)))], 0.04)
        guardar(post(x, p, r), f"{base}/emote_bronce", -14)                           # «¡bro-ooonce!»
        x = concat([Sx("j", ("o",), 0.14, ((0, 1.0 - 0.04*k), (1, 0.96 - 0.04*k))) for k in range(4)], 0.03)
        guardar(post(x, p, r), f"{base}/emote_risa_horno", -15)
        x = concat([Sx("g", ("u",), 0.3, ((0, 0.95), (1, 0.8))), Sx("r", ("u",), 0.3, ((0, 0.85), (1, 0.75)))], 0.03)
        guardar(post(x, p, r), f"{base}/emote_refunfuno", -15)
    if nombre == "adelina_repiques":
        x = concat([Sx("d", ("i",), 0.18, ((0, 1.3), (1, 1.3))), Sx("d", ("o",), 0.3, ((0, 1.0), (1, 0.95)))], 0.12)
        guardar(post(x, p, r), f"{base}/emote_dindon", -14)
        x = concat([Sx("k", ("e",), 0.35, ((0, 1.1), (1, 1.6)))], 0)
        guardar(post(x, p, r), f"{base}/emote_que", -14)                              # «¡¿QUÉEE?!»
        x = concat([Sx("h", ("i",), 0.09, ((0, 1.5 - 0.05*k), (1, 1.45 - 0.05*k))) for k in range(5)], 0.03)
        guardar(post(x, p, r), f"{base}/emote_risa_abuela", -15)
        x = concat([Sx("", ("a", "i"), 0.6, ((0, 1.2), (1, 0.9)))], 0)
        guardar(post(x, dict(p, grito=False), r), f"{base}/emote_suspiro_boda", -16)
    if nombre == "gaspar_cigueno":
        guardar(clac(r, 4, 0.07), f"{base}/emote_crotoreo", -15)
        x = concat([Sx("h", ("a", "a"), 0.9, ((0, 1.15), (1, 0.7)))], 0)
        guardar(post(x, p, r), f"{base}/emote_suspiro", -16)
        x = concat([Sx("p", ("u",), 0.12, ((0, 1.1), (1, 1.1))), Sx("t", ("u",), 0.2, ((0, 1.2), (1, 1.0)))], 0.03)
        guardar(S(post(x, p, r), poner(np.zeros(len(x) + int(SR*0.3)), clac(r, 2, 0.05), len(x)/SR)), f"{base}/emote_puntual", -15)
        x = concat([Sx("", ("o",), 0.4, ((0, 1.3), (1, 0.8)))], 0); guardar(post(x, p, r), f"{base}/emote_oh", -15)

def pasos(nombre, p):
    r = rng(sum(map(ord, nombre)) + 7); base = f"{OUT}/{nombre}/sfx"
    for i in range(3):
        if p["paso"] == "piedra_pesada": x = S(GS.pisada("piedra_pesada", r, 1.0), modos([120 + 10*i, 260], [0.4, 0.2], [0.08, 0.04], 0.3, r)*0.4)
        elif p["paso"] == "zueco": x = S(click_madera(r, 900 + 120*r.random(), 0.08, 0.6), click_madera(r, 1800, 0.03, 0.2))
        else: x = S(filtro(ruido(int(SR*0.06), r), "bp", (300, 1500))*decaer(int(SR*0.06), 0.015)*0.4, click_madera(r, 2200, 0.02, 0.2))
        guardar(np.pad(x, (0, int(SR*0.05))), f"{base}/paso_{i+1}", -20)

def golem_sfx():
    r = rng(106); b = f"{OUT}/golem_fundidor/sfx"; pG = dict(GS.P["volcan"], f0=80)
    guardar(GS.sentarse(pG, r), f"{b}/sentarse", -19); guardar(GS.emerger(pG, r), f"{b}/emerger", -17)
    guardar(GS.estatua(pG, r), f"{b}/estatua", -18); guardar(GS.despertar_estatua(pG, r), f"{b}/despertar_estatua", -17)
    for i, f in enumerate((1318, 1568, 1760)):     # martillo de afinar contra bronce
        guardar(S(campana_real(f, 1.0, r, 1.2, 1.5)*0.6, click_madera(r, 3000, 0.02, 0.3)), f"{b}/martillazo_{i+1}", -16)
    n = int(SR*6); t = np.arange(n)/SR                                                   # horno encendido (bucle)
    x = filtro(ruido(n, r, "marron"), "low", 300)*0.4*(1 + 0.3*np.sin(2*np.pi*0.5*t))
    for _ in range(40):
        c = filtro(ruido(int(SR*0.01), r), "bp", (1500, 6000))*decaer(int(SR*0.01), 0.002)*r.uniform(0.2, 0.8); p0 = r.integers(0, n - len(c)); x[p0:p0 + len(c)] += c
    guardar(x, f"{b}/horno_bucle", -24, bucle=True)
    t = t_(1.2); guardar(filtro(ruido(len(t), r), "bp", (200, 2500))*np.sin(np.pi*t/1.2)**0.6*0.6, f"{b}/resoplido_humo", -18)
    t = t_(1.4); x = filtro(ruido(len(t), r, "rosa"), "bp", (400, 4000))*np.exp(-t/0.5)*0.5
    guardar(S(x, campana_real(659, 1.4, r, 0.4, 0.2)*0.2), f"{b}/colada", -17)            # vierte bronce del crisol (siseo)
    guardar(S(modos([90, 210], [0.6, 0.3], [0.15, 0.06], 0.5, r), click_madera(r, 600, 0.1, 0.4)), f"{b}/yunque_suelo", -16)
    guardar(S(modos([620, 1450], [0.3, 0.2], [0.04, 0.02], 0.2, r), click_madera(r, 1700, 0.03, 0.3)), f"{b}/sombrerete", -19)

def musica(r, bpm, cancion):
    """acompañamiento de 4 compases (16 tiempos); la melodía la ponen las campanas de los jugadores.
    1 «Repique de Boda» (marcha alegre), 2 «Campanas del Alba» (pad lento y arpegio suave), 3 «Tarantela del Campanario» (tresillos rápidos)."""
    b = 60.0/bpm; d = 16*b; x = np.zeros(int(SR*d))
    prog = {1: [(130.8, (262, 330, 392)), (87.3, (262, 349, 440)), (98.0, (247, 294, 392)), (130.8, (262, 330, 392))],
            2: [(87.3, (220, 262, 349)), (130.8, (196, 262, 330)), (110.0, (220, 262, 330)), (98.0, (196, 247, 294))],
            3: [(110.0, (220, 262, 330)), (146.8, (220, 294, 349)), (164.8, (247, 330, 415)), (110.0, (220, 262, 330))]}[cancion]
    def organo(f, dur, amp=0.3):
        t = t_(dur); y = sum(np.sin(2*np.pi*f*k*t)/k**1.6 for k in (1, 2, 3, 4, 6)); return y*np.clip(t/0.05, 0, 1)*np.clip((dur - t)/0.08, 0, 1)*amp
    def pizz(f, amp=0.4):
        t = t_(0.4); return sum(np.sin(2*np.pi*f*k*t)/k**2 for k in (1, 2, 3))*np.exp(-t/0.12)*amp
    def tambor(amp=0.5):
        t = t_(0.3); return np.sin(fase(110*np.exp(-t*8) + 50))*np.exp(-t/0.1)*amp
    for i in range(16):
        bajo, ac = prog[i//4]
        if cancion == 1:
            if i % 2 == 0: poner(x, pizz(bajo*(1 if i % 4 == 0 else 1.5)/2, 0.7), i*b); poner(x, tambor(0.4), i*b)
            poner(x, S(*[organo(f, b*0.35, 0.12) for f in ac]), i*b + b/2)
            poner(x, click_madera(r, 2600, 0.02, 0.12), i*b)
        elif cancion == 2:
            if i % 4 == 0: poner(x, S(*[organo(f, b*3.9, 0.08) for f in (bajo, *ac)]), i*b)
            for h in range(2): poner(x, pizz(ac[(i*2 + h) % 3]*2, 0.12), i*b + h*b/2)
        else:
            for h in range(3):    # tresillos de tarantela
                if h == 0: poner(x, pizz(bajo/2, 0.7), i*b); poner(x, tambor(0.35 if i % 2 else 0.5), i*b)
                else: poner(x, S(*[pizz(f, 0.12) for f in ac]), i*b + h*b/3)
            if i % 2 == 1: poner(x, filtro(ruido(int(SR*0.08), r), "bp", (3000, 9000))*decaer(int(SR*0.08), 0.02)*0.25, i*b)  # pandereta
    return reverb_corta(x, r, 0.06, 0.45, 0.22)[:len(x)]
CANCIONES = {1: ("repique_boda", 100), 2: ("campanas_alba", 84), 3: ("tarantela_campanario", 126)}

def juego():
    r = rng(5055); base = f"{OUT}/juego"
    for i, (nm, f) in enumerate(NOTAS, 1):
        guardar(campana_real(f, 2.4, r), f"{base}/campana_{i}_{nm}", -14)
        guardar(redoble(f, r), f"{base}/campana_{i}_{nm}_sostenida_bucle", -18, bucle=True)
        guardar(cazuela(f, r), f"{base}/campana_{i}_{nm}_fallo", -17)
    guardar(campana_real(130.81, 6.0, r, 0.8, 1.3), f"{base}/campana_mayor", -12)
    x = np.zeros(int(SR*5.0))                                                            # repique de armonía: mayor + carrillón
    poner(x, campana_real(130.81, 4.5, r, 0.8), 0.0)
    for k, (_, f) in enumerate(NOTAS): poner(x, campana_real(f*2, 1.6, r, 0.9)*0.4, 0.12 + k*0.09)
    guardar(x, f"{base}/armonia_repique", -13)
    guardar(S(campana_real(1046.5, 0.6, r, 1.2)*0.4, whoosh(r, 0.2, (2000, 7000), 0.15)), f"{base}/tano_perfecto", -16)
    guardar(campana_real(880, 0.4, r, 0.8)*0.25, f"{base}/tano_bien", -18)
    guardar(S(click_madera(r, 700, 0.05, 0.3), filtro(ruido(int(SR*0.1), r), "low", 900)*decaer(int(SR*0.1), 0.02)*0.3), f"{base}/tano_vacio", -21)
    t = t_(0.8); guardar(np.sin(fase(392*np.exp(-t*0.8)))*np.exp(-t/0.35)*0.3, f"{base}/armonia_rota", -17)
    for k in range(1, 5): guardar(S(click_madera(r, 1700, 0.06, 0.5), campana_real((523.25, 523.25, 523.25, 1046.5)[k - 1], 0.8, r)*0.35), f"{base}/cuenta_{k}", -15)
    x = np.zeros(int(SR*2.2))                                                             # canción empieza: volteo descendente
    for k, (_, f) in enumerate(reversed(NOTAS)): poner(x, campana_real(f, 1.4, r)*0.4, k*0.12)
    guardar(x, f"{base}/cancion_empieza", -14)
    x = np.zeros(int(SR*5.0))                                                             # rango Repique: volteo general + aplausos
    for v in range(3):
        for k, (_, f) in enumerate(NOTAS): poner(x, campana_real(f, 1.6, r)*0.35, v*0.75 + k*0.11)
    poner(x, campana_real(130.81, 2.8, r)*0.6, 2.2); poner(x, multitud(r, 3.0)*0.5, 1.6)
    guardar(x, f"{base}/rango_repique", -12)
    x = np.zeros(int(SR*3.0)); poner(x, brass(r, [523, 659, 784], 0.08, 1.4)*0.5, 0.0); poner(x, multitud(r, 2.6)*0.6, 0.2)
    guardar(x, f"{base}/rango_aplausos", -14)
    x = np.zeros(int(SR*3.0)); poner(x, campana_real(196, 2.4, r, 0.3)*0.4, 0.2)
    poner(x, filtro(ruido(int(SR*1.5), r, "rosa"), "bp", (2000, 6000))*0.03, 0.8)          # una campana solitaria + grillos
    guardar(x, f"{base}/rango_silencio", -18)
    guardar(click_madera(r, 2500, 0.06, 0.5), f"{base}/ui_click", -18)
    guardar(click_madera(r, 3100, 0.04, 0.25), f"{base}/ui_hover", -24)
    guardar(S(campana_real(1318, 0.5, r, 0.6)*0.4, click_madera(r, 1400, 0.04, 0.3)), f"{base}/unirse", -18)
    guardar(S(modos([300, 700], [0.4, 0.2], [0.05, 0.03], 0.25, r), click_madera(r, 1000, 0.04, 0.3)), f"{base}/pisar_circulo", -17)
    guardar(S(click_madera(r, 1900, 0.03, 0.4), modos([880, 2100, 3300], [0.3, 0.2, 0.1], [0.06, 0.04, 0.02], 0.3, r)), f"{base}/automata_cuerda", -18)
    x = np.zeros(int(SR*1.2))
    for i in range(10): poner(x, click_madera(r, 3200 + 200*(i % 2), 0.012, 0.25), i*0.1)
    guardar(x, f"{base}/automata_tictac", -20)
    guardar(S(click_madera(r, 900, 0.1, 0.4), filtro(ruido(int(SR*0.3), r), "bp", (800, 3000))*decaer(int(SR*0.3), 0.08)*0.3), f"{base}/partitura_entrega", -18)
    n = int(SR*10); x = filtro(ruido(n, r, "rosa"), "bp", (200, 1200))*0.04                 # plaza del pueblo: pájaros, gente lejos
    for _ in range(14):
        c = GS.frase(dict(PV["adelina_repiques"], f0=r.uniform(130, 280)), r, 4)*0.05; p0 = r.integers(0, n - len(c)); x[p0:p0 + len(c)] += c
    for _ in range(10):
        c = GS.pio(r, r.uniform(2800, 4200)); p0 = r.integers(0, n - len(c)); x[p0:p0 + len(c)] += c*0.1
    guardar(x, f"{base}/ambiente_bucle", -30, bucle=True)
    for k, (nm, bpm) in CANCIONES.items():
        guardar(musica(r, bpm, k), f"{base}/musica_{nm}_bucle", -19, bucle=True)

if __name__ == "__main__":
    for n, p in PV.items():
        voz(n, p); pasos(n, p)
    golem_sfx(); juego()
    import glob
    for w in glob.glob(f"{OUT}/**/*.wav", recursive=True): os.remove(w)
    json.dump(REG, open(f"{OUT}/registro.json", "w"), indent=0)
    print(len(REG), "sonidos", round(sum(x[1] for x in REG), 1), "s")
