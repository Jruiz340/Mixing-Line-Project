# Clips de Maese Fuelle (golem_fuelle): 30 clips estándar (golems/_gen/clips_golem.py) + clips de La Orquesta del Granero.
# Escribe personajes/roblox/Clips/golem_fuelle.lua
# Rig: rx>0 levanta el brazo hacia delante; rz>0 abre el brazo DERECHO hacia fuera (rz<0 abre el izquierdo).
# crit1 = fuelle del pecho (pz>0 se pliega hacia dentro, pz<0 se estira hacia fuera); crit2 = diapasón del sombrero (vibra en rz).
import sys, os
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
sys.path.insert(0, "/workspace/mixing-line-v4/animaciones/pack/_gen")
import clips_golem as CG
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/4-orquesta/personajes"
CG.RAIZ = OUT
N = "fuelle"
BPM = 96; TB = 60/BPM          # tempo de referencia de la pieza 1 (los clips con meta.bpm se escalan al tempo real)

def construir():
    sp, G, C = CG.construir_clips(N)
    def clip(nm, dur, bucle=True, capa="base", **meta):
        c = CG.Clip(nm, dur, bucle, capa, **meta); C[nm] = c; return c
    def K(c, g, ch, pares, e="Sine.InOut"): c.keys(g, ch, pares, e)
    # ---------- criaturas (ADITIVO): el fuelle respira en 4 tiempos, el diapasón tiembla de vez en cuando
    c = clip("criaturas", 8*TB, True, "base", aditivo=True, bpm=BPM, tiempos=8)
    c.osc("crit1", "pz", 0.14, 2, 0.0)
    K(c, "crit2", "rz", [(0, 0), (0.48, 0), (0.5, 4), (0.52, -4), (0.54, 3), (0.56, -3), (0.58, 0)])
    q = clip("criaturas_quietas", 6.0, True, "base", aditivo=True)
    q.osc("crit1", "pz", 0.06, 1, 0.0)
    # ---------- dirigir (bucle de 1 tiempo): batuta abajo en el tiempo, rebote; el fuelle bombea; cabeceo
    c = clip("dirigir", TB, True, "base", bpm=BPM, tiempos=[0.0], evento="pulso")
    K(c, "armR", "rx", [(0, 55, "Quad.Out"), (0.45, 105), (1, 55)]); K(c, "armR", "rz", [(0, 14)])
    K(c, "armL", "rx", [(0, 40)]); K(c, "armL", "rz", [(0, -12)])
    K(c, "head", "rx", [(0, 8, "Quad.Out"), (0.4, 0), (1, 8)])
    K(c, "body", "py", [(0, -0.08, "Quad.Out"), (0.4, 0), (1, -0.08)])
    K(c, "crit1", "pz", [(0, 0.16, "Quad.Out"), (0.5, -0.08), (1, 0.16)])
    # ---------- dar_entrada_<sec>: aviso un tiempo antes (batuta se alza y señala la sección; el diapasón vibra)
    for sec, ry, rz in (("izq", 30, -10), ("arr", 0, 0), ("der", -30, 10), ("aba", 0, 0)):
        c = clip(f"dar_entrada_{sec}", 2*TB, False, "accion", bpm=BPM, tiempos=[0.0, 0.5], evento=f"entrada_{sec}")
        alto = 150 if sec == "arr" else (60 if sec == "aba" else 110)
        K(c, "body", "ry", [(0, 0), (0.2, ry), (0.8, ry), (1, 0)])
        K(c, "armR", "rx", [(0, 55), (0.18, alto + 20, "Back.Out"), (0.5, alto + 20), (0.56, alto - 25, "Quad.In"), (0.85, alto - 25), (1, 55)])
        K(c, "armR", "rz", [(0, 14), (0.18, 14 + rz*2), (0.85, 14 + rz*2), (1, 14)])
        K(c, "head", "rx", [(0, 0), (0.18, -8 if sec == "arr" else (12 if sec == "aba" else 0)), (0.85, 0), (1, 0)])
        K(c, "crit2", "rz", [(0, 0), (0.05, 6), (0.1, -6), (0.15, 6), (0.2, -6), (0.25, 5), (0.3, -5), (0.35, 0)])
        K(c, "crit1", "pz", [(0, 0), (0.18, -0.16), (0.5, -0.16), (0.56, 0.18, "Quad.In"), (1, 0)])
    # ---------- dar_la: sopla el «la» con el fuelle (se vacía despacio), el diapasón vibra, ojos cerrados (cabeza atrás)
    c = clip("dar_la", 3.0, False, "accion", evento="la", tiempos=[0.1])
    K(c, "crit1", "pz", [(0, -0.2), (0.1, -0.2), (0.85, 0.22, "Sine.Out"), (1, 0)])
    c.osc("crit2", "rz", 6, 24, 0.0, desde=0.1, hasta=0.85)
    K(c, "head", "rx", [(0, 0), (0.12, -14), (0.8, -14), (1, 0)])
    K(c, "armL", "rx", [(0, 0), (0.12, 70), (0.8, 70), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.12, 20), (0.8, 20), (1, 0)])
    K(c, "armR", "rx", [(0, 0), (0.12, 30), (0.8, 30), (1, 0)])
    # ---------- cuenta_atras: 4 tiempos de preparación — batuta en alto, pequeño rebote por tiempo, ¡entrada! en el 4º
    c = clip("cuenta_atras", 4*TB, False, "accion", bpm=BPM, tiempos=[0.0, 0.25, 0.5, 0.75], evento="cuenta")
    K(c, "armR", "rx", [(0, 0), (0.08, 160, "Back.Out"), (0.72, 160), (0.8, 60, "Quad.In"), (1, 55)])
    K(c, "armL", "rx", [(0, 0), (0.08, 120, "Back.Out"), (0.72, 120), (0.8, 40, "Quad.In"), (1, 40)])
    K(c, "armL", "rz", [(0, 0), (0.08, -20), (1, -12)])
    for t in (0.0, 0.25, 0.5):
        K(c, "head", "rx", [(t + 0.01, 0), (t + 0.05, 8, "Quad.Out"), (t + 0.16, 0)])
        K(c, "crit1", "pz", [(t + 0.01, 0), (t + 0.05, 0.12, "Quad.Out"), (t + 0.18, 0)])
    K(c, "body", "rx", [(0.72, 0), (0.8, -8, "Quad.Out"), (1, 0)])
    # ---------- bravo: reverencia exagerada, sombrero en mano (brazo izq.), fuelle se vacía en un suspiro feliz
    c = clip("bravo", 3.2, False, "accion", evento="bravo", tiempos=[0.3])
    K(c, "body", "rx", [(0, 0), (0.25, 0), (0.4, 34, "Quad.Out"), (0.7, 34), (0.85, 0)])
    K(c, "armL", "rx", [(0, 0), (0.12, 165, "Back.Out"), (0.25, 165), (0.4, 40), (0.7, 40), (0.85, 0)])
    K(c, "armR", "rz", [(0, 0), (0.25, 0), (0.4, 70), (0.7, 70), (0.85, 0)])
    K(c, "crit1", "pz", [(0, 0), (0.3, -0.2), (0.6, 0.22), (1, 0)])
    c.osc("crit2", "rz", 5, 8, 0.0, desde=0.4, hasta=0.7)
    # ---------- aplausos (rango medio): aplaude con la batuta bajo el brazo, cabeceo contento
    c = clip("aplausos", 2.4, False, "accion", evento="aplausos", bpm=BPM*2, tiempos=8)
    for g, s in (("armL", -1), ("armR", 1)):
        K(c, g, "rx", [(0, 0), (0.08, 75), (0.92, 75), (1, 0)])
        c.osc(g, "rz", 14, 8, 0.0, base=-14*s, desde=0.08, hasta=0.92)
    c.osc("head", "rx", 6, 4, 0.0, desde=0.08, hasta=0.92); c.osc("crit1", "pz", 0.08, 8, 0.0)
    # ---------- silencio: se tapa la cara con la carpeta, el fuelle se desinfla del todo, el diapasón se queda quieto
    c = clip("silencio", 3.0, False, "accion", evento="silencio")
    K(c, "armL", "rx", [(0, 0), (0.15, 120, "Quad.Out"), (0.8, 120), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.15, 30), (0.8, 30), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.15, 18), (0.8, 18), (1, 0)])
    K(c, "body", "rx", [(0, 0), (0.15, 8), (0.8, 8), (1, 0)]); K(c, "body", "py", [(0, 0), (0.2, -0.15), (0.8, -0.15), (1, 0)])
    K(c, "crit1", "pz", [(0, 0), (0.3, 0.26), (0.8, 0.26), (1, 0)])
    # ---------- fallo: respingo, mira a la sección con las cejas arriba, pero sonríe (perdona)
    c = clip("fallo", 1.4, False, "accion", evento="fallo", tiempos=[0.05])
    K(c, "body", "pz", [(0, 0), (0.08, 0.25, "Quad.Out"), (0.6, 0.25), (1, 0)])
    K(c, "head", "rz", [(0.1, 0), (0.2, 12), (0.6, 12), (0.8, 0)])
    K(c, "armR", "rx", [(0, 55), (0.1, 20), (0.7, 20), (1, 55)])
    K(c, "crit1", "pz", [(0, 0), (0.08, -0.18), (0.5, 0.05), (1, 0)])
    # ---------- animar_publico: se gira hacia la explanada y bate palmas por encima de la cabeza (pide la ovación)
    c = clip("animar_publico", 8*TB, False, "accion", bpm=BPM, tiempos=8, evento="ovacion")
    K(c, "body", "ry", [(0, 0), (0.1, 40), (0.9, 40), (1, 0)])
    for i in range(8):
        t = i/8
        for g, s in (("armL", -1), ("armR", 1)):
            K(c, g, "rx", [(t, 160), (t + 0.04, 170)])
            K(c, g, "rz", [(t, 20*s), (t + 0.03, 4*s, "Quad.In"), (t + 0.1, 20*s)])
        K(c, "body", "py", [(t, 0), (t + 0.03, 0.15, "Quad.Out"), (t + 0.1, 0)])
    K(c, "head", "rx", [(0, 0), (0.1, -10), (0.9, -10), (1, 0)])
    # ---------- esperar (bucle base de 8 tiempos): repasa la carpeta, tararea (fuelle lento), se ajusta el sombrero
    c = clip("esperar", 8*TB, True, "base", bpm=BPM, tiempos=8)
    c.osc("body", "rz", 1.5, 1, 0.0); c.osc("crit1", "pz", 0.1, 2, 0.0)
    K(c, "armL", "rx", [(0, 35), (0.45, 35), (0.5, 60), (0.95, 60), (1, 35)])
    K(c, "head", "rx", [(0, 14), (0.45, 14), (0.5, 0), (1, 14)])
    K(c, "armR", "rx", [(0, 0), (0.55, 0), (0.62, 165), (0.75, 165), (0.82, 0)]); K(c, "armR", "rz", [(0.55, 0), (0.62, -10), (0.75, -10), (0.82, 0)])
    K(c, "crit2", "rz", [(0.62, 0), (0.64, 5), (0.66, -5), (0.68, 4), (0.7, 0)])
    return sp, G, C

JUEGO = ["dirigir", "dar_entrada_izq", "dar_entrada_arr", "dar_entrada_der", "dar_entrada_aba", "dar_la", "cuenta_atras", "bravo", "aplausos",
         "silencio", "fallo", "animar_publico", "esperar"]
ALIAS = {"echarse": "sentado", "dormirse": "dormir", "levantarse": "levantarse_sentado", "embestir": "correr", "gesto": "explicar",
         "pulso": "dirigir", "batuta": "dirigir", "la": "dar_la", "cuenta": "cuenta_atras", "ovacion": "animar_publico", "hype": "animar_publico",
         "rango_bravo": "bravo", "rango_aplausos": "aplausos", "rango_silencio": "silencio", "entrada_izq": "dar_entrada_izq",
         "entrada_arr": "dar_entrada_arr", "entrada_der": "dar_entrada_der", "entrada_aba": "dar_entrada_aba"}

def escribir():
    import construir as cons
    sp, G, C = construir()
    SIN = CG.SIN_SUELO | {"criaturas", "criaturas_quietas"}
    for c in C.values():
        if c.nombre not in SIN:
            CG.suelo(sp, c, "plantar" if c.nombre in (CG.PLANTAR | {"dirigir", "esperar", "aplausos", "dar_la"} | {f"dar_entrada_{s}" for s in ("izq", "arr", "der", "aba")}) else "no_hundir")
        c.ordenar()
        for g, chs in c.pistas.items():
            for ch in list(chs):
                chs[ch] = cons.simplificar(chs[ch], es_rot=ch.startswith("r"))
                if all(abs(v) < 1e-4 for _, v, _ in chs[ch]): del chs[ch]
    cons.ARQUETIPO["golem_" + N] = "golem_" + G["arq"]
    class CX: ts = 1.0
    todos = dict(C); todos.update({a: C[b] for a, b in ALIAS.items()})
    s = cons.escribir_lua("golem_" + N, CX, todos, CG.IDLES)
    s = s.replace("(generado por pack/_gen/construir.py", "(generado por minijuegos-ritmo/4-orquesta/_gen/clips_golem_orquesta.py")
    os.makedirs(f"{OUT}/roblox/Clips", exist_ok=True)
    open(f"{OUT}/roblox/Clips/golem_{N}.lua", "w").write(s)
    return C, s

if __name__ == "__main__":
    C, s = escribir()
    print(N, len(C), "clips +", len(ALIAS), "alias", len(s)//1024, "KB")
