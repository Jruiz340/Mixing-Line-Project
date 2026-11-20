# Sonidos de La Comba de los Golems (todo sintetizado, original): voces de balbuceo de los 2 golems y los 2 personajes
# + SFX de juego (cuerda, saltos, silencios, campana, silbato, matraca) + bucles de música por tempo.
import sys, os, json
sys.path.insert(0, "/workspace/mixing-line-v4/sonidos/_gen")
import numpy as np
from dsp import *
from voz import silaba, material
import golems as GS
import comun
from comun import guardar, REG
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/sonidos"

def S(*xs):
    n = max(len(x) for x in xs); return sum(np.pad(x, (0, n - len(x))) for x in xs)
def poner(x, c, t):
    p0 = int(SR*t)
    if p0 >= len(x): return x
    m = min(len(c), len(x) - p0); x[p0:p0 + m] += c[:m]; return x
def click_madera(r, f=1900, d=0.05, amp=0.5):
    return modos([f, f*1.6, f*2.7], [0.6, 0.3, 0.12], [0.012, 0.008, 0.005], d, r)*amp
def campana(r, f=880, d=1.8, brillo=1.0):
    return modos([f, f*2.0, f*2.76, f*4.07, f*5.4], [0.5, 0.25, 0.3*brillo, 0.12*brillo, 0.08*brillo], [d*0.5, d*0.35, d*0.25, d*0.15, d*0.1], d, r)

# ---------------------------------------------------------------- perfiles de voz
PV = {
 # Tío Molinete: grave, retumbante, con crujido de madera y cuerda; risa fácil
 "golem_cabrestante": dict(f0=76, escala=0.8, vel=0.9, rango=0.32, material="raices", cons="bmgd", voc="oaə", paso="piedra_pesada", ding="madera", aspero=0.3),
 # Doña Badajo: aguda, estirada, timbre de campana (parciales metálicos sobre la voz)
 "golem_campanario": dict(f0=212, escala=1.04, vel=1.15, rango=0.45, material="farol", cons="tlnd", voc="eiə", paso="madera", ding="farol", subida=True),
 # Doña Pita: rapidísima, aguda y precisa (ráfagas)
 "pita_cuentasaltos": dict(f0=262, escala=1.16, vel=1.7, rango=0.3, material="ninguno", cons="tkpd", voc="iea", paso="liebre", ding="madera"),
 # Tito Cordel: chaval, rango enorme, entusiasta, sube al final
 "tito_cordel": dict(f0=188, escala=1.05, vel=1.3, rango=0.55, material="ninguno", cons="bdgl", voc="aoe", paso="bota", ding="madera", subida=True),
}
def voz(nombre, p):
    r = rng(sum(map(ord, nombre)) + 21)
    base = f"{OUT}/{nombre}/voz"
    for i in range(10):
        c = r.choice(list(p["cons"]) + [""]); v = (r.choice(list(p["voc"])),)
        m = 1 + p["rango"]*(r.random() - 0.5)*1.2
        d = (0.075 + 0.04*r.random())/p["vel"]**0.4
        guardar(material(silaba(p, r, c, v, d, ((0, m), (1, m*(1 + 0.08*(r.random() - 0.5))))), p, r), f"{base}/silaba_{i+1:02d}", -16)
    for k, x in GS.emotes(p, r).items(): guardar(x, f"{base}/emote_{k}", -16)
    for i, (n, fin) in enumerate(((6, "neutral"), (8, "pregunta"), (10, "baja"))):
        guardar(GS.frase(p, r, n, final=fin), f"{base}/hablar_{i+1}", -16)
    Sx = lambda c, vv, d, f, **k: silaba(p, r, c, vv, d, f, **k)
    if nombre == "golem_cabrestante":   # carcajada larga de barriga
        x = concat([Sx("h", ("o",), 0.11, ((0, 1.25 - 0.05*k), (1, 1.2 - 0.05*k))) for k in range(8)], 0.03)
        guardar(material(x, p, r), f"{base}/emote_carcajada", -14)
    if nombre == "golem_campanario":    # risita tintineante y «shhh»
        x = concat([Sx("t", ("i",), 0.06, ((0, 1.5 + 0.04*k), (1, 1.45 + 0.04*k))) for k in range(5)], 0.02)
        guardar(S(material(x, p, r), campana(r, 1760, 0.6)*0.15), f"{base}/emote_risita", -15)
        n = int(SR*0.7); sh = filtro(ruido(n, r), "bp", (2500, 7000))*np.clip(t_(0.7)/0.08, 0, 1)*np.clip((0.7 - t_(0.7))/0.25, 0, 1)*0.4
        guardar(sh, f"{base}/emote_chist", -18)
    if nombre == "pita_cuentasaltos":   # conteo en ráfaga (balbuceo con tono de conteo)
        for i in range(4):
            m = (1.0, 1.08, 1.16, 1.3)[i]
            guardar(material(Sx("t" if i % 2 else "d", ("i",) if i < 3 else ("a",), 0.12, ((0, m), (1, m*0.97))), p, r), f"{base}/contar_{i+1}", -15)
        guardar(material(concat([Sx("f", ("u",), 0.1, ((0, 1.2), (1, 1.1))), Sx("", ("e", "a"), 0.22, ((0, 1.3), (1, 0.9)))]), p, r), f"{base}/emote_fuera", -14)
    if nombre == "tito_cordel":          # «¡vaaamos!» y «¡ooooh!»
        guardar(material(concat([Sx("b", ("a",), 0.14, ((0, 1.1), (1, 1.3))), Sx("m", ("o", "o"), 0.45, ((0, 1.35), (0.5, 1.6), (1, 1.4)))]), p, r), f"{base}/emote_vamos", -14)
        guardar(material(Sx("", ("o", "o", "u"), 0.7, ((0, 1.5), (0.4, 1.2), (1, 0.8))), p, r), f"{base}/emote_oooh", -15)

def pasos(nombre, p):
    r = rng(sum(map(ord, nombre)) + 5); base = f"{OUT}/{nombre}/sfx"
    for i in range(3):
        if p["paso"] == "liebre":
            x = S(filtro(ruido(int(SR*0.08), r), "low", 900)*decaer(int(SR*0.08), 0.02)*0.6, modos([140], [0.3], [0.03], 0.12, r))
        elif p["paso"] == "bota":
            x = S(click_madera(r, 1500 + 200*r.random(), 0.1, 0.5), modos([120], [0.35], [0.04], 0.14, r))
        elif p["paso"] == "madera":
            x = S(click_madera(r, 900 + 150*r.random(), 0.16, 0.6), modos([95], [0.4], [0.06], 0.2, r))   # zanco de madera
        else:
            x = GS.pisada("piedra_pesada", r, 1.6)
        guardar(np.pad(x, (0, int(SR*0.05))), f"{base}/paso_{i+1}", -20)

def golem_sfx():
    r = rng(91)
    b = f"{OUT}/golem_cabrestante/sfx"; pA = dict(GS.P["sabana"], f0=76)
    guardar(GS.sentarse(pA, r), f"{b}/sentarse", -19); guardar(GS.emerger(pA, r), f"{b}/emerger", -17)
    guardar(GS.estatua(pA, r), f"{b}/estatua", -18); guardar(GS.despertar_estatua(pA, r), f"{b}/despertar_estatua", -17)
    guardar(GS.chime("madera", r), f"{b}/ding", -16)
    # rueda-molinete: trinquete de madera (8 clics por vuelta) a 120 bpm, 4 tiempos
    n = int(SR*2.0); x = np.zeros(n)
    for i in range(32): poner(x, click_madera(r, 1300 + 200*(i % 2), 0.04, 0.35 + 0.15*(i % 4 == 0)), i*2.0/32)
    x += filtro(ruido(n, r, "marron"), "bp", (120, 600))*0.02
    guardar(x, f"{b}/rueda_bucle", -24, bucle=True)
    b = f"{OUT}/golem_campanario/sfx"; pB = dict(GS.P["luciernagas"], f0=212)
    guardar(GS.sentarse(pB, r), f"{b}/sentarse", -19); guardar(GS.emerger(pB, r), f"{b}/emerger", -17)
    guardar(GS.estatua(pB, r), f"{b}/estatua", -18); guardar(GS.despertar_estatua(pB, r), f"{b}/despertar_estatua", -17)
    guardar(campana(r, 1046, 1.4), f"{b}/ding", -16)
    guardar(campana(r, 660, 2.2), f"{b}/campana_pecho", -15)
    x = np.zeros(int(SR*2.2))
    for i, f in enumerate((1046, 1318, 1568, 1318, 1046, 1568, 2093)): poner(x, campana(r, f, 1.0)*0.6, i*0.16)
    guardar(x, f"{b}/repique", -14)

# ---------------------------------------------------------------- SFX de juego
def whoosh(r, d=0.45, fc=(500, 2600), amp=0.6):
    n = int(SR*d); t = t_(d)
    e = np.sin(np.pi*np.clip(t/d, 0, 1))**2.2
    lo = filtro(ruido(n, r), "bp", fc)*e
    tono = np.sin(fase(np.linspace(fc[0]*0.4, fc[0]*0.25, n)))*e*0.12
    return (lo + tono)*amp
def golpe_cuerda(r, f=70, brillo=1.0):
    d = 0.45; n = int(SR*d); t = t_(d)
    thud = np.sin(fase(f*(1 + 0.8*np.exp(-t/0.02))))*np.exp(-t/0.12)
    slap = filtro(ruido(n, r), "bp", (1200, 6000))*np.exp(-t/0.008)*0.7*brillo
    tabla = modos([180, 410, 690], [0.3, 0.15, 0.08], [0.06, 0.04, 0.02], d, r)
    return saturar((thud*0.9 + slap + tabla)*0.9, 1.3)
def aterrizar(r, peso=1.0):
    d = 0.35; n = int(SR*d); t = t_(d)
    pie = np.sin(fase(110*(1 + 0.5*np.exp(-t/0.015))))*np.exp(-t/0.07)*0.7*peso
    tiza = filtro(ruido(n, r), "bp", (1500, 7000))*np.exp(-t/0.09)*0.18*np.clip(t/0.01, 0, 1)
    return S(pie + tiza, click_madera(r, 700, 0.1, 0.25))
def silbato(r, d=0.6, f=2900, trino=32):
    n = int(SR*d); t = t_(d)
    am = 0.7 + 0.3*np.sin(2*np.pi*trino*t)
    fm = f*(1 + 0.012*np.sin(2*np.pi*trino*t))
    x = (np.sin(fase(fm)) + 0.25*np.sin(fase(fm*2)))*am
    x += filtro(ruido(n, r), "bp", (2200, 4200))*0.12
    return x*np.clip(t/0.02, 0, 1)*np.clip((d - t)/0.05, 0, 1)*0.5
def matraca(r, d=0.6, clics=14):
    x = np.zeros(int(SR*d))
    for i in range(clics): poner(x, click_madera(r, 1100 + 300*r.random(), 0.035, 0.6), i*d/clics)
    return x
def cuenta(r, f): return S(campana(r, f, 0.6, 0.6)*0.5, click_madera(r, f*1.4, 0.15, 0.4))
def multitud(r, d=3.0):
    n = int(SR*d); t = t_(d); x = np.zeros(n)
    for _ in range(int(d*90)):
        c = filtro(ruido(int(SR*0.03), r), "bp", (800, 5000))*decaer(int(SR*0.03), 0.006)
        p0 = r.integers(0, n - len(c)); x[p0:p0 + len(c)] += c*r.uniform(0.2, 1.0)
    e = np.clip(t/0.25, 0, 1)*np.clip((d - t)/1.2, 0, 1)
    return x*e + filtro(ruido(n, r, "rosa"), "bp", (300, 2000))*0.02*e
def brass(r, notas, sep, d):
    x = np.zeros(int(SR*d))
    for i, f in enumerate(notas):
        dd = d - i*sep; ts = t_(dd)
        a = sum(np.sin(2*np.pi*f*k*ts)/k**1.1 for k in range(1, 8))*np.clip(ts/0.02, 0, 1)*np.exp(-ts/0.35)*0.25
        poner(x, a, i*sep)
    return reverb_corta(x, r, 0.04, 0.3, 0.22)[:len(x)]

def musica(r, bpm, compases=4):
    """bucle folk de 4 compases (16 tiempos): bombo en cada tiempo (= golpe de cuerda), palmas a contratiempo,
    bajo de cuerdas pulsadas y acordeón sintético. El juego lo para en los silencios."""
    b = 60.0/bpm; d = 16*b; n = int(SR*d); x = np.zeros(n)
    acordes = [(196, 247, 294), (220, 262, 330), (175, 220, 262), (196, 247, 294)]
    bajos = [98, 110, 87.3, 98]
    for i in range(16):
        poner(x, golpe_cuerda(r, 62, 0.5)*0.55, i*b)
        poner(x, filtro(ruido(int(SR*0.09), r), "bp", (1000, 5000))*decaer(int(SR*0.09), 0.015)*0.35, i*b + b/2)
        f = bajos[i//4]; tb = t_(b*0.9)
        bajo = (np.sin(2*np.pi*f*tb) + 0.4*np.sin(4*np.pi*f*tb))*np.exp(-tb/(b*0.5))*0.35
        poner(x, bajo, i*b)
        if i % 2 == 1:
            ta = t_(b*0.45); ac = sum(sum(np.sin(2*np.pi*fa*k*ta + k)/k**1.3 for k in range(1, 6)) for fa in acordes[i//4])
            poner(x, ac*np.clip(ta/0.015, 0, 1)*np.exp(-ta/(b*0.25))*0.06, i*b + b*0.5)
    return x

def juego():
    r = rng(2027); base = f"{OUT}/juego"
    for i, (nm, d, fc) in enumerate((("lento", 0.6, (400, 2000)), ("medio", 0.45, (500, 2600)), ("rapido", 0.3, (700, 3400)))):
        guardar(whoosh(r, d, fc), f"{base}/cuerda_whoosh_{nm}", -16)
    for i in range(3): guardar(golpe_cuerda(r, 66 + 6*i), f"{base}/cuerda_golpe_{i+1}", -13)
    for i in range(3): guardar(aterrizar(r, 0.8 + 0.2*i), f"{base}/salto_{i+1}", -17)
    guardar(S(aterrizar(r), campana(r, 1568, 0.8)*0.3, campana(r, 2093, 0.7)*0.2), f"{base}/salto_perfecto", -15)
    # tropiezo / enredo: fricción de cuerda + golpe + «boing» cómico descendente
    d = 1.0; n = int(SR*d); t = t_(d)
    fric = filtro(ruido(n, r), "bp", (600, 3000))*np.exp(-t/0.25)*(0.6 + 0.4*np.sin(2*np.pi*23*t))*0.4
    boing = np.sin(fase(420*np.exp(-t*1.6)*(1 + 0.05*np.sin(2*np.pi*14*t))))*np.exp(-t/0.35)*0.3
    guardar(S(fric, poner(np.zeros(n), golpe_cuerda(r, 55, 0.6), 0.12), boing), f"{base}/tropiezo", -14)
    # silencio: la música se corta con un «ffft» y queda un tic suave en cada tiempo; aviso y fin
    d = 0.5; tt = t_(d); corte = filtro(ruido(len(tt), r), "high", 3000)*np.exp(-tt/0.06)*0.3 + np.sin(fase(np.linspace(600, 200, len(tt))))*np.exp(-tt/0.08)*0.2
    guardar(corte, f"{base}/silencio_corte", -16)
    guardar(click_madera(r, 2600, 0.08, 0.3), f"{base}/silencio_tic", -24)
    guardar(S(campana(r, 1318, 0.5, 0.5)*0.4, campana(r, 988, 0.6, 0.5)*0.3), f"{base}/silencio_aviso", -16)
    guardar(S(golpe_cuerda(r, 70), brass(r, [392, 523], 0.0, 0.6)*0.6), f"{base}/silencio_fin", -13)
    guardar(campana(r, 740, 2.0), f"{base}/campana_eliminado", -14)
    x = np.zeros(int(SR*3.0))
    for i in range(10): poner(x, campana(r, (740, 988, 1175, 1480)[i % 4], 1.4)*0.55, i*0.13)
    guardar(x, f"{base}/campana_victoria", -13)
    guardar(silbato(r, 0.25), f"{base}/silbato_corto", -15)
    guardar(silbato(r, 0.9), f"{base}/silbato_largo", -15)
    guardar(concat([silbato(r, 0.12), silbato(r, 0.12), silbato(r, 0.45)], 0.07), f"{base}/silbato_triple", -15)
    guardar(click_madera(r, 3300, 0.05, 0.6), f"{base}/cronometro_clic", -18)
    guardar(matraca(r), f"{base}/matraca", -16)
    d = 1.2; n = int(SR*d); tt = t_(d)
    riser = filtro(ruido(n, r), "bp", (800, 6000))*np.linspace(0, 1, n)**2*0.35 + np.sin(fase(220*2**(tt*1.5)))*np.linspace(0, 1, n)**2*0.15
    guardar(riser, f"{base}/tempo_sube", -15)
    guardar(S(riser[:int(SR*0.6)]*0.8, poner(np.zeros(int(SR*1.2)), brass(r, [523, 659, 784], 0.05, 0.8), 0.5)), f"{base}/doble_tiempo", -14)
    for i, f in enumerate((988, 1175, 1318)): guardar(cuenta(r, f), f"{base}/cuenta_{3 - i}", -14)
    guardar(S(golpe_cuerda(r, 72), campana(r, 1568, 1.2)*0.4, brass(r, [523, 659, 784, 1047], 0.0, 1.0)*0.5), f"{base}/cuenta_ya", -12)
    # victoria: repique + fanfarria
    x = np.zeros(int(SR*4.0))
    for i, tt_ in enumerate((0, 0.25, 0.5, 0.75)): poner(x, golpe_cuerda(r, 70), tt_)
    for i in range(6): poner(x, campana(r, (988, 1318, 1568)[i % 3], 1.2)*0.4, 1.0 + i*0.12)
    poner(x, brass(r, [523, 659, 784, 1047], 0.0, 2.2), 1.8)
    guardar(x, f"{base}/victoria", -12)
    guardar(brass(r, [659, 587, 523], 0.18, 1.4)*0.8, f"{base}/resultado_suave", -16)
    guardar(click_madera(r, 2500, 0.06, 0.5), f"{base}/ui_click", -18)
    guardar(click_madera(r, 3100, 0.04, 0.25), f"{base}/ui_hover", -24)
    t = t_(0.5); guardar(S(golpe_cuerda(r, 60, 0.2)*0.5, filtro(ruido(len(t), r), "low", 900)*np.exp(-t/0.05)*0.4), f"{base}/sello_rango", -14)
    guardar(brass(r, [784, 988], 0.06, 0.6), f"{base}/racha", -17)
    guardar(campana(r, 1760, 0.5, 0.6)*0.6, f"{base}/unirse", -18)
    guardar(multitud(r), f"{base}/aplauso_publico", -18)
    n = int(SR*10); x = filtro(ruido(n, r, "rosa"), "bp", (150, 900))*0.05
    for _ in range(14):
        c = GS.frase(dict(PV["tito_cordel"], f0=r.uniform(150, 260)), r, 4)*0.06; p0 = r.integers(0, n - len(c)); x[p0:p0 + len(c)] += c
    guardar(x, f"{base}/ambiente_bucle", -30, bucle=True)
    for bpm in (100, 120, 140, 160):
        guardar(musica(r, bpm), f"{base}/musica_{bpm}_bucle", -18, bucle=True)

if __name__ == "__main__":
    for n, p in PV.items():
        voz(n, p); pasos(n, p)
    golem_sfx(); juego()
    json.dump(REG, open(f"{OUT}/registro.json", "w"), indent=0)
    print(len(REG), "sonidos", round(sum(x[1] for x in REG), 1), "s")
