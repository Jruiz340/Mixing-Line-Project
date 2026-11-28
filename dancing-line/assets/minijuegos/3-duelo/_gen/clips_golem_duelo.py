# Clips de Don Agujas (golem_guardagujas): 30 clips estándar (golems/_gen/clips_golem.py) + clips del Duelo de Líneas.
# Escribe personajes/roblox/Clips/golem_guardagujas.lua
# Convenciones del rig: rx>0 levanta el brazo hacia delante; rz>0 abre el brazo DERECHO hacia fuera (rz<0 abre el izquierdo).
# crit1 = aguja de la rosa del pecho (gira en rz); crit2 = pala del semáforo (rz<0 sube a «vía libre», rz>0 baja a «alto»).
import sys, os
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
sys.path.insert(0, "/workspace/mixing-line-v4/animaciones/pack/_gen")
import clips_golem as CG
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/3-duelo/personajes"
CG.RAIZ = OUT
N = "guardagujas"

def construir():
    sp, G, C = CG.construir_clips(N)
    T = G["T"]
    def clip(nm, dur, bucle=True, capa="base", **meta):
        c = CG.Clip(nm, dur, bucle, capa, **meta); C[nm] = c; return c
    def K(c, g, ch, pares, e="Sine.InOut"): c.keys(g, ch, pares, e)
    # ---------- criaturas (ADITIVO): la aguja tiembla buscando el norte, el semáforo se mece
    c = clip("criaturas", 4.8, True, "base", aditivo=True, bpm=100, tiempos=8)
    K(c, "crit1", "rz", [(0, 0), (0.2, 25), (0.35, -12), (0.55, 8), (0.7, -30), (0.85, 5), (1, 0)])
    K(c, "crit2", "rz", [(0, 0), (0.5, -4), (1, 0)])
    q = clip("criaturas_quietas", 6.0, True, "base", aditivo=True)
    K(q, "crit1", "rz", [(0, 3), (0.5, -3), (1, 3)])

    # ---------- agitar_bandera (bucle de 2 tiempos a 100 bpm): banderín alto, barridos amplios
    c = clip("agitar_bandera", 1.2, True, "base", bpm=100, tiempos=[0.0, 0.5], evento="bandera")
    K(c, "armR", "rx", [(0, 165)])
    c.osc("armR", "rz", 28, 2, 0.0, base=22)
    c.osc("body", "rz", 3, 2, 0.5); c.osc("body", "py", 0.05, 4, 0.0)
    K(c, "armL", "rx", [(0, 12)]); K(c, "armL", "rz", [(0, -10)])
    c.osc("head", "rz", 5, 2, 0.25); c.osc("crit2", "rz", 6, 2, 0.0)

    # ---------- senalar_ganador: la aguja da vueltas, se para; palanca al frente señalando, banderín arriba
    c = clip("senalar_ganador", 2.6, False, "accion", evento="ganador", tiempos=[0.45])
    K(c, "crit1", "rz", [(0, 0), (0.42, 900, "Quad.Out"), (0.5, 720 + 8), (0.58, 720)])
    K(c, "armL", "rx", [(0, 0), (0.12, 30), (0.45, 30), (0.55, 92, "Back.Out"), (0.9, 92), (1, 0)])
    K(c, "armL", "rz", [(0.45, 0), (0.55, 4), (0.9, 4), (1, 0)])
    K(c, "armR", "rx", [(0, 0), (0.5, 0), (0.6, 170, "Back.Out"), (0.9, 170), (1, 0)])
    K(c, "armR", "rz", [(0.5, 0), (0.6, 30), (0.68, 10), (0.76, 30), (0.84, 10), (0.9, 30), (1, 0)])
    K(c, "body", "rx", [(0, 0), (0.45, 0), (0.55, -6), (0.9, -6), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.15, 12), (0.42, 12), (0.52, -6), (0.9, -6), (1, 0)])
    K(c, "crit2", "rz", [(0.45, 0), (0.55, -50, "Back.Out"), (0.9, -50), (1, 0)])

    # ---------- reaccion_choque: respingo, manos a la gorra, semáforo cae a «alto», cabeza que niega
    c = clip("reaccion_choque", 2.0, False, "accion", evento="choque", tiempos=[0.05])
    K(c, "body", "pz", [(0, 0), (0.08, 0.35, "Quad.Out"), (0.7, 0.35), (1, 0)])
    K(c, "body", "rx", [(0, 0), (0.08, 10, "Quad.Out"), (0.2, 6), (0.7, 6), (1, 0)])
    for g, s in (("armL", -1), ("armR", 1)):
        K(c, g, "rx", [(0, 0), (0.1, 160, "Back.Out"), (0.75, 160), (1, 0)])
        K(c, g, "rz", [(0, 0), (0.1, -18*s), (0.75, -18*s), (1, 0)])
    K(c, "head", "ry", [(0.15, 0), (0.25, 20), (0.35, -20), (0.45, 18), (0.55, -18), (0.65, 0)])
    K(c, "head", "rx", [(0, 0), (0.08, -10), (0.7, -4), (1, 0)])
    K(c, "crit2", "rz", [(0, 0), (0.1, 75, "Bounce.Out"), (0.85, 75), (1, 0)])
    K(c, "crit1", "rz", [(0, 0), (0.1, 180), (0.2, 120), (0.35, 260), (0.6, 200), (1, 360)])

    # ---------- cuenta_atras: 3 tiempos + ¡ya! (a 100 bpm = 0,6 s/tiempo). El semáforo sube un escalón por tiempo y en el
    # cuarto el banderín baja de golpe. meta.tiempos = instantes normalizados de 3, 2, 1, ¡ya!
    c = clip("cuenta_atras", 3.0, False, "accion", evento="cuenta", tiempos=[0.0, 0.2, 0.4, 0.6], bpm=100)
    K(c, "armR", "rx", [(0, 0), (0.06, 175, "Back.Out"), (0.58, 175), (0.64, 25, "Quad.In"), (0.8, 25), (1, 0)])
    K(c, "armR", "rz", [(0, 0), (0.06, 12), (0.58, 12), (0.64, 18), (1, 0)])
    K(c, "crit2", "rz", [(0, 0), (0.02, 0), (0.06, -15, "Back.Out"), (0.2, -15), (0.26, -30, "Back.Out"), (0.4, -30), (0.46, -48, "Back.Out"), (0.85, -48), (1, 0)])
    K(c, "armL", "rx", [(0, 0), (0.1, 35), (0.58, 35), (0.64, 70, "Back.Out"), (0.8, 70), (1, 0)])
    for i, t in enumerate((0.0, 0.2, 0.4)):
        K(c, "head", "rx", [(t + 0.01, 0), (t + 0.05, 8, "Quad.Out"), (t + 0.14, 0)])
        K(c, "body", "py", [(t + 0.01, 0), (t + 0.04, -0.08, "Quad.Out"), (t + 0.12, 0)])
    K(c, "body", "rx", [(0.58, 0), (0.64, -8, "Quad.Out"), (0.8, -8), (1, 0)])
    K(c, "crit1", "rz", [(0.58, 0), (0.75, 360, "Quad.Out")])

    # ---------- animar_publico: se vuelve hacia una grada y luego a la otra, brazos arriba alternos, saltitos sobre las ruedas
    c = clip("animar_publico", 3.6, False, "accion", evento="hype", bpm=100, tiempos=6)
    K(c, "body", "ry", [(0, 0), (0.12, 28), (0.45, 28), (0.58, -28), (0.9, -28), (1, 0)])
    for i in range(6):
        t = i/6
        K(c, "body", "py", [(t, 0), (t + 0.05, 0.22, "Quad.Out"), (t + 0.16, 0, "Quad.In")])
        g = "armR" if i % 2 == 0 else "armL"; s = 1 if g == "armR" else -1
        K(c, g, "rx", [(t, 30), (t + 0.06, 170, "Back.Out"), (t + 0.15, 40)])
        K(c, g, "rz", [(t, 10*s), (t + 0.06, 25*s), (t + 0.15, 10*s)])
    K(c, "head", "rx", [(0, 0), (0.1, -10), (0.9, -10), (1, 0)])
    c.osc("crit2", "rz", 20, 6, 0.0, base=-20, desde=0.05, hasta=0.95)

    # ---------- marcar_compas (bucle de 1 tiempo): cabeceo y bombeo de la palanca en el tiempo (t=0)
    c = clip("marcar_compas", 0.6, True, "base", bpm=100, tiempos=[0.0], evento="pulso")
    K(c, "head", "rx", [(0, 7, "Quad.Out"), (0.35, 0), (1, 7)])
    K(c, "armL", "rx", [(0, 34, "Quad.Out"), (0.4, 18), (1, 34)])
    K(c, "body", "py", [(0, -0.06, "Quad.Out"), (0.4, 0), (1, -0.06)])
    K(c, "armR", "rx", [(0, 20)]); K(c, "armR", "rz", [(0, 8)])

    # ---------- senalar_giro_izq / der: brazo extendido al lado, semáforo inclinado, el cuerpo acompaña
    for lado, g, s in (("izq", "armL", -1), ("der", "armR", 1)):
        c = clip(f"senalar_giro_{lado}", 1.4, False, "accion", evento="giro")
        K(c, g, "rz", [(0, 0), (0.18, 88*s, "Back.Out"), (0.75, 88*s), (1, 0)])
        K(c, g, "rx", [(0, 0), (0.18, 12), (0.75, 12), (1, 0)])
        K(c, "body", "ry", [(0, 0), (0.2, -14*s), (0.75, -14*s), (1, 0)])
        K(c, "body", "rz", [(0, 0), (0.2, 5*s), (0.75, 5*s), (1, 0)])
        K(c, "head", "ry", [(0, 0), (0.2, -30*s), (0.75, -30*s), (1, 0)])
        K(c, "crit2", "rz", [(0, 0), (0.2, -35 if s > 0 else 35), (0.75, -35 if s > 0 else 35), (1, 0)])

    # ---------- silbato: celebra un giro dorado (la chimenea resopla: se infla y sacude)
    c = clip("silbato", 1.6, False, "accion", evento="dorado", tiempos=[0.2])
    K(c, "body", "py", [(0, 0), (0.15, 0.2, "Quad.Out"), (0.3, -0.05), (0.45, 0)])
    K(c, "head", "rx", [(0, 0), (0.15, -16, "Back.Out"), (0.6, -16), (0.8, 0)])
    c.osc("head", "rz", 4, 6, 0.0, desde=0.15, hasta=0.6)
    K(c, "armR", "rx", [(0, 0), (0.15, 150, "Back.Out"), (0.7, 150), (1, 0)])
    c.osc("armR", "rz", 15, 4, 0.0, base=20, desde=0.15, hasta=0.7)
    K(c, "crit1", "rz", [(0, 0), (0.6, 360, "Quad.Out")])

    # ---------- esperar (bucle base de 8 tiempos a 100 bpm): se balancea sobre las ruedas, consulta la aguja, pule la palanca
    c = clip("esperar", 4.8, True, "base", bpm=100, tiempos=8)
    c.osc("body", "px", 0.12, 1, 0.0); c.osc("body", "rz", 1.5, 1, 0.25)
    K(c, "head", "rx", [(0, 0), (0.15, 0), (0.22, 22), (0.4, 22), (0.48, 0)])
    K(c, "armR", "rx", [(0, 0), (0.15, 0), (0.22, 50), (0.4, 50), (0.48, 0)]); K(c, "armR", "rz", [(0.15, 0), (0.22, -25), (0.4, -25), (0.48, 0)])
    K(c, "armL", "rx", [(0, 0), (0.55, 0), (0.62, 40), (0.9, 40), (0.97, 0)])
    c.osc("armL", "rz", 6, 6, 0.0, desde=0.62, hasta=0.9)
    K(c, "head", "ry", [(0.5, 0), (0.6, -24), (0.88, -24), (0.96, 0)])
    return sp, G, C

JUEGO = ["agitar_bandera", "senalar_ganador", "reaccion_choque", "cuenta_atras", "animar_publico", "marcar_compas",
         "senalar_giro_izq", "senalar_giro_der", "silbato", "esperar"]
ALIAS = {"echarse": "sentado", "dormirse": "dormir", "levantarse": "levantarse_sentado", "embestir": "correr", "gesto": "explicar",
         "bandera": "agitar_bandera", "ganador": "senalar_ganador", "choque": "reaccion_choque", "cuenta": "cuenta_atras",
         "hype": "animar_publico", "animar": "animar_publico", "pulso": "marcar_compas", "dorado": "silbato"}

def escribir():
    import construir as cons
    sp, G, C = construir()
    SIN = CG.SIN_SUELO | {"criaturas", "criaturas_quietas"}
    for c in C.values():
        if c.nombre not in SIN:
            CG.suelo(sp, c, "plantar" if c.nombre in (CG.PLANTAR | {"marcar_compas", "senalar_giro_izq", "senalar_giro_der", "esperar"}) else "no_hundir")
        c.ordenar()
        for g, chs in c.pistas.items():
            for ch in list(chs):
                chs[ch] = cons.simplificar(chs[ch], es_rot=ch.startswith("r"))
                if all(abs(v) < 1e-4 for _, v, _ in chs[ch]): del chs[ch]
    cons.ARQUETIPO["golem_" + N] = "golem_" + G["arq"]
    class CX: ts = 1.0
    todos = dict(C); todos.update({a: C[b] for a, b in ALIAS.items()})
    s = cons.escribir_lua("golem_" + N, CX, todos, CG.IDLES)
    s = s.replace("(generado por pack/_gen/construir.py", "(generado por minijuegos-ritmo/3-duelo/_gen/clips_golem_duelo.py")
    os.makedirs(f"{OUT}/roblox/Clips", exist_ok=True)
    open(f"{OUT}/roblox/Clips/golem_{N}.lua", "w").write(s)
    return C, s

if __name__ == "__main__":
    C, s = escribir()
    print(N, len(C), "clips +", len(ALIAS), "alias", len(s)//1024, "KB")
    print(sorted(C))
