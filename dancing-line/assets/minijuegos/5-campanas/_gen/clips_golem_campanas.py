# Clips de Tío Crisol (golem_fundidor): 30 clips estándar (golems/_gen/clips_golem.py) + clips de La Campanería.
# Escribe personajes/roblox/Clips/golem_fundidor.lua
# Rig: rx>0 levanta el brazo hacia delante; rz>0 abre el brazo DERECHO hacia fuera (rz<0 abre el izquierdo).
# crit1 = brasas de la boca del horno (laten en py/pz); crit2 = sombrerete de la chimenea (bota en py, se ladea en rz).
import sys, os
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
sys.path.insert(0, "/workspace/mixing-line-v4/animaciones/pack/_gen")
import clips_golem as CG
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/5-campanas/personajes"
CG.RAIZ = OUT
N = "fundidor"
BPM = 100; TB = 60/BPM          # tempo de referencia («Repique de Boda»); los clips con meta.bpm se escalan al tempo real

def construir():
    sp, G, C = CG.construir_clips(N)
    def clip(nm, dur, bucle=True, capa="base", **meta):
        c = CG.Clip(nm, dur, bucle, capa, **meta); C[nm] = c; return c
    def K(c, g, ch, pares, e="Sine.InOut"): c.keys(g, ch, pares, e)
    # ---------- criaturas (ADITIVO): las brasas laten a negras, el sombrerete da un saltito cada 8 tiempos (humo)
    c = clip("criaturas", 8*TB, True, "base", aditivo=True, bpm=BPM, tiempos=8)
    c.osc("crit1", "pz", 0.05, 8, 0.0)
    K(c, "crit2", "py", [(0, 0), (0.86, 0), (0.9, 0.22, "Quad.Out"), (0.97, 0, "Bounce.Out")])
    q = clip("criaturas_quietas", 6.0, True, "base", aditivo=True)
    q.osc("crit1", "pz", 0.03, 2, 0.0)
    # ---------- martillar (bucle de 1 tiempo): golpe de martillo de afinar en el tiempo, cuerpo se agacha, brasas saltan
    c = clip("martillar", TB, True, "base", bpm=BPM, tiempos=[0.0], evento="pulso")
    K(c, "armR", "rx", [(0, 40, "Quad.In"), (0.08, 20, "Quad.Out"), (0.55, 95), (1, 40, "Quad.In")]); K(c, "armR", "rz", [(0, 8)])
    K(c, "armL", "rx", [(0, 35)]); K(c, "armL", "rz", [(0, -8)])
    K(c, "body", "py", [(0, -0.12, "Quad.Out"), (0.4, 0), (1, -0.12)])
    K(c, "head", "rx", [(0, 6, "Quad.Out"), (0.4, 0), (1, 6)])
    K(c, "crit1", "py", [(0, 0.12, "Quad.Out"), (0.3, 0), (1, 0.12)])
    # ---------- tararear: prueba la nota de una campana (cabeza atrás, ojos cerrados, brasas encendidas, sombrerete vibra)
    c = clip("tararear", 3.0, False, "accion", evento="nota", tiempos=[0.1])
    K(c, "head", "rx", [(0, 0), (0.12, -16), (0.8, -16), (1, 0)])
    K(c, "armL", "rx", [(0, 0), (0.12, 60), (0.8, 60), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.12, -20), (0.8, -20), (1, 0)])
    K(c, "armR", "rx", [(0, 0), (0.12, 25), (0.8, 25), (1, 0)])
    c.osc("crit2", "rz", 4, 20, 0.0, desde=0.12, hasta=0.8)
    K(c, "crit1", "pz", [(0, 0), (0.12, -0.1), (0.8, -0.1), (1, 0)])
    # ---------- senalar_<i>: avisa a una campana (gira el cuerpo hacia el arco y apunta con el martillo)
    for i, ry in enumerate((-40, -24, -8, 8, 24, 40), 1):
        c = clip(f"senalar_{i}", 2*TB, False, "accion", bpm=BPM, tiempos=[0.0, 0.5], evento=f"campana_{i}")
        K(c, "body", "ry", [(0, 0), (0.2, ry), (0.8, ry), (1, 0)])
        K(c, "armR", "rx", [(0, 40), (0.18, 110, "Back.Out"), (0.5, 110), (0.56, 70, "Quad.In"), (0.85, 70), (1, 40)])
        K(c, "crit2", "py", [(0.5, 0), (0.56, 0.15, "Quad.Out"), (0.7, 0)])
    # ---------- cuenta_atras: 4 tiempos, golpea la palma con el martillo en cada uno; ¡ya! en el 4º (brazos arriba)
    c = clip("cuenta_atras", 4*TB, False, "accion", bpm=BPM, tiempos=[0.0, 0.25, 0.5, 0.75], evento="cuenta")
    K(c, "armL", "rx", [(0, 0), (0.06, 75, "Back.Out"), (0.72, 75), (0.82, 150, "Back.Out"), (1, 35)])
    for t in (0.0, 0.25, 0.5):
        K(c, "armR", "rx", [(t + 0.01, 110), (t + 0.05, 75, "Quad.In"), (t + 0.18, 110)])
        K(c, "crit1", "py", [(t + 0.01, 0), (t + 0.05, 0.1, "Quad.Out"), (t + 0.18, 0)])
    K(c, "armR", "rx", [(0.72, 110), (0.82, 165, "Back.Out"), (1, 40)])
    K(c, "body", "py", [(0.72, 0), (0.8, 0.25, "Quad.Out"), (0.9, 0, "Bounce.Out")])
    # ---------- armonia: frase perfecta del coro — mejillas al rojo, resopla humo (sombrerete salta dos veces), brazos al aire
    c = clip("armonia", 2.0, False, "accion", evento="armonia", tiempos=[0.1])
    for g, s in (("armL", -1), ("armR", 1)):
        K(c, g, "rx", [(0, 0), (0.15, 160, "Back.Out"), (0.75, 160), (1, 0)]); K(c, g, "rz", [(0, 0), (0.15, 25*s), (0.75, 25*s), (1, 0)])
    K(c, "body", "py", [(0, 0), (0.12, 0.3, "Quad.Out"), (0.3, 0, "Bounce.Out")])
    K(c, "crit2", "py", [(0, 0), (0.1, 0.35, "Quad.Out"), (0.25, 0, "Bounce.Out"), (0.4, 0.3, "Quad.Out"), (0.55, 0, "Bounce.Out")])
    K(c, "crit1", "pz", [(0, 0), (0.1, -0.15), (0.7, -0.15), (1, 0)])
    # ---------- bravo: golpe triunfal de martillo contra la campanita de las tenazas y reverencia rechoncha
    c = clip("bravo", 3.2, False, "accion", evento="bravo", tiempos=[0.3])
    K(c, "armL", "rx", [(0, 0), (0.12, 90, "Back.Out"), (0.4, 90), (0.55, 0)])
    K(c, "armR", "rx", [(0, 0), (0.15, 150, "Back.Out"), (0.28, 150), (0.32, 85, "Quad.In"), (0.4, 95), (0.55, 0)])
    K(c, "armR", "rz", [(0, 0), (0.15, -20), (0.4, -20), (0.55, 0)])
    K(c, "body", "rx", [(0, 0), (0.55, 0), (0.68, 26, "Quad.Out"), (0.85, 26), (1, 0)])
    K(c, "crit2", "py", [(0.3, 0), (0.34, 0.3, "Quad.Out"), (0.5, 0, "Bounce.Out")])
    # ---------- aplausos (rango medio): aplaude con los guanteletes, cabecea contento
    c = clip("aplausos", 2.4, False, "accion", evento="aplausos", bpm=BPM*2, tiempos=8)
    for g, s in (("armL", -1), ("armR", 1)):
        K(c, g, "rx", [(0, 0), (0.08, 75), (0.92, 75), (1, 0)])
        c.osc(g, "rz", 12, 8, 0.0, base=-12*s, desde=0.08, hasta=0.92)
    c.osc("head", "rx", 6, 4, 0.0, desde=0.08, hasta=0.92); c.osc("crit1", "py", 0.05, 8, 0.0)
    # ---------- silencio: refunfuña — brazos cruzados, cabeza gacha, brasas se apagan (se hunden), sombrerete ladeado
    c = clip("silencio", 3.0, False, "accion", evento="silencio")
    for g, s in (("armL", -1), ("armR", 1)):
        K(c, g, "rx", [(0, 0), (0.15, 80, "Quad.Out"), (0.8, 80), (1, 0)]); K(c, g, "rz", [(0, 0), (0.15, 35*s), (0.8, 35*s), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.15, 16), (0.8, 16), (1, 0)])
    K(c, "crit1", "py", [(0, 0), (0.3, -0.15), (0.8, -0.15), (1, 0)])
    K(c, "crit2", "rz", [(0, 0), (0.2, 14), (0.8, 14), (1, 0)])
    # ---------- fallo: alguien se adelanta — respingo, mira de reojo y golpea el suelo con el martillo
    c = clip("fallo", 1.4, False, "accion", evento="fallo", tiempos=[0.05])
    K(c, "body", "pz", [(0, 0), (0.08, 0.2, "Quad.Out"), (0.6, 0.2), (1, 0)])
    K(c, "head", "rz", [(0.1, 0), (0.2, -12), (0.6, -12), (0.8, 0)])
    K(c, "armR", "rx", [(0, 40), (0.2, 120), (0.32, -10, "Quad.In"), (0.7, -10), (1, 40)])
    K(c, "crit2", "py", [(0.3, 0), (0.33, 0.18, "Quad.Out"), (0.45, 0)])
    # ---------- animar_publico: martillo en alto marcando 8 tiempos hacia la plaza
    c = clip("animar_publico", 8*TB, False, "accion", bpm=BPM, tiempos=8, evento="ovacion")
    K(c, "body", "ry", [(0, 0), (0.1, 30), (0.9, 30), (1, 0)])
    for i in range(8):
        t = i/8
        K(c, "armR", "rx", [(t, 165), (t + 0.04, 140, "Quad.In"), (t + 0.1, 165)])
        K(c, "armL", "rx", [(t, 120), (t + 0.04, 130)])
        K(c, "body", "py", [(t, 0), (t + 0.03, 0.12, "Quad.Out"), (t + 0.1, 0)])
        K(c, "crit1", "py", [(t, 0), (t + 0.03, 0.08), (t + 0.1, 0)])
    # ---------- esperar (bucle base de 8 tiempos): sopla la campanita de las tenazas, la golpea suave, escucha
    c = clip("esperar", 8*TB, True, "base", bpm=BPM, tiempos=8)
    c.osc("body", "rz", 1.2, 1, 0.0); c.osc("crit1", "pz", 0.04, 2, 0.0)
    K(c, "armL", "rx", [(0, 40), (0.45, 40), (0.5, 75), (0.95, 75), (1, 40)])
    K(c, "armR", "rx", [(0, 20), (0.55, 20), (0.6, 70), (0.64, 55, "Quad.In"), (0.7, 70), (0.74, 55, "Quad.In"), (0.85, 20)])
    K(c, "head", "rz", [(0, 0), (0.62, 0), (0.7, 14), (0.95, 14), (1, 0)])
    return sp, G, C

JUEGO = ["martillar", "tararear", "senalar_1", "senalar_2", "senalar_3", "senalar_4", "senalar_5", "senalar_6", "cuenta_atras", "armonia",
         "bravo", "aplausos", "silencio", "fallo", "animar_publico", "esperar"]
ALIAS = {"echarse": "sentado", "dormirse": "dormir", "levantarse": "levantarse_sentado", "embestir": "correr", "gesto": "explicar",
         "pulso": "martillar", "martillo": "martillar", "nota": "tararear", "afinar": "tararear", "cuenta": "cuenta_atras",
         "ovacion": "animar_publico", "hype": "animar_publico", "frase_perfecta": "armonia", "rango_bravo": "bravo",
         "rango_aplausos": "aplausos", "rango_silencio": "silencio", **{f"campana_{i}": f"senalar_{i}" for i in range(1, 7)}}

def escribir():
    import construir as cons
    sp, G, C = construir()
    SIN = CG.SIN_SUELO | {"criaturas", "criaturas_quietas"}
    PL = CG.PLANTAR | {"martillar", "esperar", "aplausos", "tararear", "silencio"} | {f"senalar_{i}" for i in range(1, 7)}
    for c in C.values():
        if c.nombre not in SIN:
            CG.suelo(sp, c, "plantar" if c.nombre in PL else "no_hundir")
        c.ordenar()
        for g, chs in c.pistas.items():
            for ch in list(chs):
                chs[ch] = cons.simplificar(chs[ch], es_rot=ch.startswith("r"))
                if all(abs(v) < 1e-4 for _, v, _ in chs[ch]): del chs[ch]
    cons.ARQUETIPO["golem_" + N] = "golem_" + G["arq"]
    class CX: ts = 1.0
    todos = dict(C); todos.update({a: C[b] for a, b in ALIAS.items()})
    s = cons.escribir_lua("golem_" + N, CX, todos, CG.IDLES)
    s = s.replace("(generado por pack/_gen/construir.py", "(generado por minijuegos-ritmo/5-campanas/_gen/clips_golem_campanas.py")
    os.makedirs(f"{OUT}/roblox/Clips", exist_ok=True)
    open(f"{OUT}/roblox/Clips/golem_{N}.lua", "w").write(s)
    return C, s

if __name__ == "__main__":
    C, s = escribir()
    print(N, len(C), "clips +", len(ALIAS), "alias", len(s)//1024, "KB")
