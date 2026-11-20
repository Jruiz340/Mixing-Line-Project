# Clips de los dos golems giradores: 30 clips estándar (golems/_gen/clips_golem.py) + clips de juego de la Comba.
# Escribe personajes/roblox/Clips/golem_cabrestante.lua y golem_campanario.lua
# Convención de la cuerda: el golem mira al centro y gira la cuerda con el brazo DERECHO; en t=0 (el tiempo) la mano
# está ABAJO -> la cuerda toca la tarima justo en el tiempo (meta.tiempos = {0}). meta.bpm = bpm nativo del clip.
import sys, os
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
sys.path.insert(0, "/workspace/mixing-line-v4/animaciones/pack/_gen")
import clips_golem as CG
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/personajes"
CG.RAIZ = OUT

PERFIL = {
    "cabrestante": dict(rx0=58, amp=26, rz0=-14, cuerpo=0.10, rock=4, crit_giro=True),     # vueltas grandes y pesadas
    "campanario": dict(rx0=42, amp=14, rz0=-10, cuerpo=0.04, rock=2, crit_giro=False),    # círculo pequeño y estirado
}

def construir(n):
    sp, G, C = CG.construir_clips(n)
    T = G["T"]; P = PERFIL[n]; A = n == "cabrestante"
    def clip(nm, dur, bucle=True, capa="base", escala=False, **meta):
        c = CG.Clip(nm, dur*(T if escala else 1.0), bucle, capa, **meta); C[nm] = c; return c
    def K(c, g, ch, pares, e="Sine.InOut"): c.keys(g, ch, pares, e)

    # ---------- criaturas (ADITIVO, siempre encendido)
    c = clip("criaturas", 4.8, True, "base", aditivo=True, bpm=100, tiempos=8)
    if A:
        K(c, "crit1", "rz", [(0, 0), (1, -360*2)], "Linear")          # rueda de la espalda
        K(c, "crit2", "ry", [(0, 0), (1, 360)], "Linear")             # molinete de la coronilla
    else:
        K(c, "crit1", "rx", [(i/4, 12 if i % 2 == 0 else -12) for i in range(4)])   # campana en vaivén (1 cada 2 tiempos)
        K(c, "crit2", "ry", [(0, 0), (0.3, 35), (0.55, 20), (0.8, -30), (1, 0)])    # veleta caprichosa
    q = clip("criaturas_quietas", 6.0, True, "base", aditivo=True)
    K(q, "crit1", "rz" if A else "rx", [(0, 2), (0.5, -2), (1, 2)])

    # ---------- girar la cuerda (bucles de 1 tiempo: una vuelta por tiempo)
    def girar(nm, bpm, extra_amp=1.0):
        dur = 60.0/bpm
        c = clip(nm, dur, True, "base", bpm=bpm, tiempos=[0.0], evento="cuerda_suelo")
        a = P["amp"]*extra_amp
        c.osc("armR", "rx", a, 1, 0.75, base=P["rx0"])              # abajo en t=0, arriba en t=0.5
        c.osc("armR", "rz", a*0.8, 1, 0.0, base=P["rz0"])   # fase 0: abajo en t=0, arriba en t=0.5 (círculo limpio)
        if A:   # el brazo izquierdo acompaña tirando de la barba / se apoya
            K(c, "armL", "rx", [(0, 18)]); K(c, "armL", "rz", [(0, -22)])
            c.osc("body", "ry", P["rock"]*extra_amp, 1, 0.0); c.osc("body", "py", P["cuerpo"], 2, 0.25)
            c.osc("head", "rz", 3, 1, 0.1); c.osc("crit1", "rz", 30, 1, 0.0)
        else:   # dama estirada: mano izquierda a la cintura, cabeza altiva siguiendo la cuerda
            K(c, "armL", "rx", [(0, -14)]); K(c, "armL", "rz", [(0, -38)])
            c.osc("body", "ry", P["rock"], 1, 0.0); c.osc("body", "py", P["cuerpo"], 2, 0.25)
            c.osc("head", "rx", 4, 1, 0.75); c.osc("crit1", "rx", 10, 1, 0.0)
        return c
    girar("girar_cuerda_lento", 90, 1.0)
    girar("girar_cuerda_medio", 120, 0.9)
    girar("girar_cuerda_rapido", 160, 0.75)

    # ---------- pausa_silencio: la cuerda se queda ARRIBA, congelado; mira a los saltadores (2 tiempos a 120 = 1.0 s, se alarga con speed)
    c = clip("pausa_silencio", 1.6, False, "accion", evento="silencio")
    up = P["rx0"] + P["amp"]
    K(c, "armR", "rx", [(0, P["rx0"] - P["amp"]), (0.12, up + 10, "Back.Out"), (0.85, up + 10), (1, P["rx0"] - P["amp"])])
    K(c, "armR", "rz", [(0, P["rz0"]), (0.12, P["rz0"]), (1, P["rz0"])])
    if A:   # contiene la respiración: se infla, ojos al frente, brazo izquierdo tapándose la boca
        K(c, "body", "py", [(0, 0), (0.15, 0.18, "Quad.Out"), (0.85, 0.18), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.15, 4), (0.85, 4), (1, 0)])
        K(c, "armL", "rx", [(0, 0), (0.15, 120, "Back.Out"), (0.85, 120), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.15, -40), (0.85, -40), (1, 0)])
        K(c, "head", "ry", [(0.15, 0), (0.35, 18), (0.55, -18), (0.75, 0)])
    else:   # «shh»: dedo a los labios, se inclina hacia los saltadores
        K(c, "armL", "rx", [(0, 0), (0.15, 150, "Back.Out"), (0.85, 150), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.15, -28), (0.85, -28), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.18, -10), (0.85, -10), (1, 0)])
        K(c, "head", "rz", [(0, 0), (0.2, 14), (0.85, 14), (1, 0)])
        K(c, "crit1", "rx", [(0, 0), (0.1, 0), (1, 0)])

    # ---------- amago: arranca a bajar la cuerda y frena en seco (finta para pillar a los impacientes)
    c = clip("amago", 1.2, False, "accion", evento="amago", tiempos=[0.35])
    K(c, "armR", "rx", [(0, up), (0.2, up + 14, "Quad.Out"), (0.35, P["rx0"], "Quad.In"), (0.42, P["rx0"] + 6), (0.6, up + 10, "Back.Out"), (1, up)])
    K(c, "armR", "rz", [(0, P["rz0"])])
    K(c, "body", "rx", [(0, 0), (0.35, -6, "Quad.In"), (0.6, 3), (1, 0)])
    if A:
        K(c, "head", "rx", [(0.35, 0), (0.45, 10), (0.7, -6), (1, 0)]); K(c, "head", "rz", [(0.4, 0), (0.55, -12), (0.9, -12), (1, 0)])
        K(c, "armL", "rz", [(0.4, 0), (0.55, 40), (0.9, 40), (1, 0)])        # «¡uy, casi!»
    else:
        K(c, "head", "ry", [(0.35, 0), (0.5, 22), (0.85, 22), (1, 0)]); K(c, "head", "rz", [(0.35, 0), (0.5, 10), (0.85, 10), (1, 0)])
        K(c, "armL", "rx", [(0.4, 0), (0.55, 70), (0.9, 70), (1, 0)]); K(c, "armL", "rz", [(0.4, 0), (0.55, -30), (0.9, -30), (1, 0)])  # se tapa la risita

    # ---------- celebrar_superviviente
    c = clip("celebrar_superviviente", 2.2, False, "accion")
    for g, k in (("armL", -1), ("armR", 1)):
        K(c, g, "rx", [(0, 0), (0.15, 165, "Back.Out"), (0.8, 165), (1, 0)])
        K(c, g, "rz", [(0, 0), (0.15, 18*k), (0.3, 30*k), (0.45, 12*k), (0.6, 30*k), (0.8, 18*k), (1, 0)])
    if A:   # pisotones de alegría
        K(c, "body", "py", [(0, 0), (0.15, 0.4, "Quad.Out"), (0.25, 0, "Quad.In"), (0.4, 0.4, "Quad.Out"), (0.5, 0, "Quad.In"), (0.65, 0.4, "Quad.Out"), (0.75, 0, "Bounce.Out"), (1, 0)])
        K(c, "legL", "rx", [(0, 0), (0.12, 30), (0.25, 0), (0.62, 30), (0.75, 0)]); K(c, "legR", "rx", [(0.25, 0), (0.37, 30), (0.5, 0)])
        K(c, "crit2", "ry", [(0, 0), (0.8, 720), (1, 720)], "Quad.Out")
    else:   # repique: la campana enloquece y gira sobre sí misma
        K(c, "crit1", "rx", [(0, 0)] + [(0.05 + i*0.05, 40 if i % 2 == 0 else -40) for i in range(15)] + [(0.85, 0)])
        K(c, "body", "ry", [(0, 0), (0.6, 360, "Quad.InOut"), (1, 360)])
        K(c, "body", "py", [(0, 0), (0.15, 0.25), (0.6, 0.25), (0.75, 0, "Bounce.Out")])
        K(c, "head", "rz", [(0.1, 0), (0.25, 10), (0.4, -10), (0.55, 10), (0.7, 0)])

    # ---------- reir (cuando alguien tropieza; cariñoso, no burlón)
    c = clip("reir", 2.0, False, "accion")
    if A:   # carcajada de barriga
        K(c, "head", "rx", [(0, 0), (0.12, 16), (0.85, 16), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.12, 8), (0.85, 8), (1, 0)])
        c.osc("body", "py", 0.08, 10, 0.0, desde=0.1, hasta=0.9)
        c.osc("head", "rz", 4, 5, 0.0, desde=0.1, hasta=0.9)
        K(c, "armL", "rx", [(0, 0), (0.12, 40), (0.85, 40), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.12, -30), (0.85, -30), (1, 0)])
        K(c, "armR", "rx", [(0, 0), (0.12, 50), (0.85, 50), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.12, 20), (0.85, 20), (1, 0)])
        K(c, "crit2", "ry", [(0, 0), (1, 540)], "Quad.Out")
    else:   # risita tapándose la boca, con la campana tintineando
        K(c, "armL", "rx", [(0, 0), (0.15, 140, "Back.Out"), (0.85, 140), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.15, -30), (0.85, -30), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.15, -8), (0.85, -8), (1, 0)])
        c.osc("body", "rz", 3, 4, 0.0, desde=0.1, hasta=0.9)
        c.osc("crit1", "rx", 14, 6, 0.0, desde=0.1, hasta=0.9)
        K(c, "head", "rz", [(0, 0), (0.15, -12), (0.85, -12), (1, 0)])

    # ---------- compadecer: «ay, pobre...» mano al pecho, cabeza ladeada
    c = clip("compadecer", 2.2, False, "accion")
    K(c, "head", "rz", [(0, 0), (0.2, 16), (0.8, 16), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.2, -8), (0.45, -2), (0.6, -10), (0.8, -8), (1, 0)])
    K(c, "armL", "rx", [(0, 0), (0.2, 70), (0.8, 70), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.2, -45), (0.8, -45), (1, 0)])
    K(c, "body", "py", [(0, 0), (0.25, -0.06), (0.8, -0.06), (1, 0)])
    if A:
        K(c, "armR", "rx", [(0, 0), (0.25, 46), (0.8, 46), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.25, 18), (0.8, 18), (1, 0)])
    else:
        K(c, "crit1", "rx", [(0.2, 0), (0.35, -8), (0.55, 5), (0.75, 0)])

    # ---------- esperar (bucle base de 8 tiempos a 100 bpm)
    c = clip("esperar", 4.8, True, "base", bpm=100, tiempos=8)
    if A:   # pie marcando el pulso, se enrolla la barba con un dedo, mira a la entrada
        for i in range(8):
            t = i/8; K(c, "legR", "rx", [(t, 0), (t + 0.04, 12, "Quad.Out"), (t + 0.09, 0, "Quad.In")])
        K(c, "armL", "rx", [(0, 0), (0.3, 0), (0.38, 95), (0.7, 95), (0.78, 0)]); K(c, "armL", "rz", [(0.3, 0), (0.38, -40), (0.7, -40), (0.78, 0)])
        K(c, "head", "ry", [(0, 0), (0.1, 0), (0.18, -20), (0.3, -20), (0.38, 0)])
        c.osc("body", "py", 0.03, 2, 0.0); c.osc("body", "rz", 1.5, 1, 0.3)
    else:   # mira por encima del hombro, tamborilea dedos en la cintura, se coloca una trenza
        K(c, "armL", "rx", [(0, -14)]); K(c, "armL", "rz", [(0, -38)])
        K(c, "head", "ry", [(0, 0), (0.15, 28), (0.4, 28), (0.5, -18), (0.7, -18), (0.8, 0)])
        K(c, "head", "rx", [(0, 4)])
        K(c, "armR", "rx", [(0, 0), (0.55, 0), (0.62, 140, "Back.Out"), (0.75, 140), (0.82, 0)]); K(c, "armR", "rz", [(0.55, 0), (0.62, -30), (0.75, -30), (0.82, 0)])
        c.osc("body", "py", 0.02, 1, 0.0); c.osc("body", "rz", 1.0, 1, 0.3)
    return sp, G, C

JUEGO = ["girar_cuerda_lento", "girar_cuerda_medio", "girar_cuerda_rapido", "pausa_silencio", "amago", "celebrar_superviviente", "reir", "compadecer", "esperar"]

def escribir(n):
    import construir as cons
    sp, G, C = construir(n)
    SIN = CG.SIN_SUELO | {"criaturas", "criaturas_quietas"}
    for c in C.values():
        if c.nombre not in SIN:
            CG.suelo(sp, c, "plantar" if c.nombre in (CG.PLANTAR | set(JUEGO) - {"celebrar_superviviente"}) else "no_hundir")
        c.ordenar()
        for g, chs in c.pistas.items():
            for ch in list(chs):
                chs[ch] = cons.simplificar(chs[ch], es_rot=ch.startswith("r"))
                if all(abs(v) < 1e-4 for _, v, _ in chs[ch]): del chs[ch]
    cons.ARQUETIPO["golem_" + n] = "golem_" + G["arq"]
    class CX: ts = 1.0
    ALIAS = {"echarse": "sentado", "dormirse": "dormir", "levantarse": "levantarse_sentado", "embestir": "correr", "gesto": "explicar",
             "girar_cuerda": "girar_cuerda_medio", "silencio": "pausa_silencio", "celebrar": "celebrar_superviviente",
             "risa": "reir", "consolar": "compadecer"}
    todos = dict(C); todos.update({a: C[b] for a, b in ALIAS.items()})
    s = cons.escribir_lua("golem_" + n, CX, todos, CG.IDLES)
    s = s.replace("(generado por pack/_gen/construir.py", "(generado por minijuegos-ritmo/2-comba/_gen/clips_golems_comba.py")
    os.makedirs(f"{OUT}/roblox/Clips", exist_ok=True)
    open(f"{OUT}/roblox/Clips/golem_{n}.lua", "w").write(s)
    return C, ALIAS, s

if __name__ == "__main__":
    for n in ("cabrestante", "campanario"):
        C, A_, s = escribir(n)
        print(n, len(C), "clips +", len(A_), "alias", len(s)//1024, "KB")
