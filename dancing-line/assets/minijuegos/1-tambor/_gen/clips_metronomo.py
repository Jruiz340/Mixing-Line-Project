# Clips del Golem Metrónomo: los 30 clips estándar de golems/_gen/clips_golem.py (misma personalidad v2)
# + clips de juego del Tambor del Compás. Escribe personajes/roblox/Clips/golem_metronomo.lua
import sys, os
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
sys.path.insert(0, "/workspace/mixing-line-v4/animaciones/pack/_gen")
import clips_golem as CG
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor/personajes"
CG.RAIZ = OUT
BEAT = 0.6            # Calibrate.luau / lobby: 100 bpm

def construir():
    sp, G, C = CG.construir_clips("metronomo")
    T = G["T"]
    def clip(n, dur, bucle=True, capa="base", escala=True, **meta):
        c = CG.Clip(n, dur*(T if escala else 1.0), bucle, capa, **meta); C[n] = c; return c
    def K(c, g, ch, pares, e="Sine.InOut"): c.keys(g, ch, pares, e)

    # ---------- péndulo (ADITIVO, siempre encendido): 1 vaivén cada 2 tiempos a 100 bpm, llave de cuerda girando
    c = clip("criaturas", 8*BEAT, True, "base", escala=False, aditivo=True, bpm=100, tiempos=8)
    pares = [(i/8, 22 if i % 2 == 0 else -22) for i in range(8)]     # extremo en cada tiempo (tic-tac)
    K(c, "crit1", "rz", pares)
    K(c, "crit2", "rz", [(0, 0), (1, 180)], "Linear")
    q = clip("criaturas_quietas", 6.0, True, "base", escala=False, aditivo=True)
    K(q, "crit1", "rz", [(0, 2), (0.5, -2), (1, 2)])

    # ---------- idle_criaturas -> revisa su péndulo: mira al pecho, ajusta la pesa con la maza, da cuerda a la llave
    c = clip("idle_criaturas", 5.0, False, "accion")
    K(c, "head", "rx", [(0, 0), (0.12, -24), (0.62, -24), (0.72, 4), (0.85, 4), (1, 0)])
    K(c, "head", "rz", [(0, 0), (0.2, 6), (0.55, 6), (0.7, 0)])
    K(c, "armR", "rx", [(0, 0), (0.18, 62, "Back.Out"), (0.28, 58), (0.33, 64), (0.38, 58), (0.6, 60), (0.72, 0)])
    K(c, "armR", "rz", [(0, 0), (0.18, -24), (0.6, -24), (0.72, 0)])
    K(c, "armL", "rz", [(0.6, 0), (0.7, -32), (0.92, -32), (1, 0)]); K(c, "armL", "rx", [(0.6, 0), (0.7, -38), (0.92, -38), (1, 0)])
    K(c, "crit2", "rz", [(0.7, 0), (0.78, 90), (0.86, 180), (0.94, 270)])
    K(c, "body", "rx", [(0, 0), (0.15, -4), (0.6, -4), (0.75, 2), (1, 0)])

    # ---------- golpes (el código programa el clip para que el impacto caiga en el tiempo: meta.tiempos = {t_impacto})
    def golpe(nombre, dur, ti, brazos, sube, baja, rz_dentro, cabeza=6, cuerpo=0.0):
        c = clip(nombre, dur, False, "accion", escala=False, evento=nombre, tiempos=[ti])
        for g, k in brazos:
            K(c, g, "rx", [(0, 0), (ti*0.55, sube, "Quad.Out"), (ti, baja, "Quad.In"), (ti + 0.08, baja + 6, "Quad.Out"), (1, 0)])
            K(c, g, "rz", [(0, 0), (ti*0.55, -rz_dentro*k), (ti, -rz_dentro*k), (1, 0)])
        K(c, "head", "rx", [(0, 0), (ti*0.6, 3), (ti, -cabeza, "Quad.In"), (ti + 0.15, 0), (1, 0)])
        K(c, "body", "py", [(0, 0), (ti*0.6, 0.06), (ti, -0.08 - cuerpo, "Quad.In"), (ti + 0.2, 0, "Quad.Out"), (1, 0)])
        K(c, "body", "rx", [(0, 0), (ti*0.6, 2), (ti, -4, "Quad.In"), (1, 0)])
        K(c, "crit1", "rz", [(ti, 0), (ti + 0.06, 5), (ti + 0.2, -3), (ti + 0.4, 0)])   # el péndulo vibra con el golpe
        return c
    golpe("golpe_pum", 0.5, 0.5, [("armL", -1), ("armR", 1)], 48, 6, 12, cabeza=8, cuerpo=0.04)
    golpe("golpe_tac", 0.4, 0.45, [("armR", 1)], 30, 10, -3, cabeza=4)
    c = C["golpe_tac"]; K(c, "head", "rz", [(0, 0), (0.45, -6), (1, 0)])

    # ---------- redoble (bucle): mazas alternas muy rápidas
    c = clip("redoble", 0.24, True, "accion", escala=False)
    K(c, "armL", "rx", [(0, 22), (0.5, 8)]); K(c, "armR", "rx", [(0, 8), (0.5, 22)])
    K(c, "armL", "rz", [(0, 10)]); K(c, "armR", "rz", [(0, -10)])
    c.osc("body", "py", 0.02, 2, 0.0); K(c, "head", "rx", [(0, -6)])

    # ---------- contar_entrada: marca 4 tiempos con la maza en alto (meta.tiempos = los 4 tiempos)
    c = clip("contar_entrada", 4*BEAT, False, "accion", escala=False, tiempos=[0.0, 0.25, 0.5, 0.75], bpm=100)
    pr = [(0, 0)]
    for i in range(4):
        t = i*0.25
        pr += [(t + 0.02, 132, "Quad.Out"), (t + 0.12, 112, "Quad.In"), (t + 0.2, 128)]
    pr += [(0.95, 30), (1, 0)]
    K(c, "armR", "rx", pr); K(c, "armR", "rz", [(0, 0), (0.05, -14), (0.9, -14), (1, 0)])
    K(c, "head", "rx", [(0, 0)] + [(i*0.25 + 0.1, -7 if i % 2 == 0 else 2) for i in range(4)] + [(1, 0)])
    K(c, "legR", "rx", [(0, 0)] + sum([[(i*0.25 + 0.02, 10, "Quad.Out"), (i*0.25 + 0.12, 0, "Quad.In")] for i in range(4)], []))
    K(c, "body", "rx", [(0, 0), (0.1, 3), (0.9, 3), (1, 0)])

    # ---------- escuchar (bucle de 4 tiempos): se inclina, ladea la cabeza hacia el jugador, maza izquierda en alto "shh, escucho"
    c = clip("escuchar", 4*BEAT, True, "accion", escala=False, bpm=100, tiempos=4)
    K(c, "head", "rz", [(0, 16)]); K(c, "head", "ry", [(0, -10)])
    c.osc("head", "rx", 4, 4, 0.0, base=-6)                 # asiente en cada tiempo
    K(c, "body", "rx", [(0, -8)]); K(c, "body", "rz", [(0, 4)])
    K(c, "armL", "rx", [(0, 96)]); K(c, "armL", "rz", [(0, 26)]); c.osc("armL", "rz", 3, 1, 0.2)
    K(c, "armR", "rx", [(0, 12)]); K(c, "armR", "rz", [(0, 4)])
    c.osc("body", "py", 0.015, 4, 0.0)

    # ---------- aprobar: dos cabeceos secos + maza derecha arriba (como "bien hecho"), ceja… y vuelve
    c = clip("aprobar", 1.5, False, "accion")
    K(c, "head", "rx", [(0, 0), (0.1, -14, "Quad.Out"), (0.2, 4), (0.3, -14, "Quad.Out"), (0.42, 2), (1, 0)])
    K(c, "armR", "rx", [(0, 0), (0.25, 150, "Back.Out"), (0.75, 150), (1, 0)])
    K(c, "armR", "rz", [(0, 0), (0.25, -8), (0.75, -8), (1, 0)])
    K(c, "armL", "rx", [(0, 0), (0.25, 20), (0.75, 20), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.25, 22), (0.75, 22), (1, 0)])
    K(c, "body", "py", [(0, 0), (0.22, 0.12, "Quad.Out"), (0.32, 0, "Bounce.Out"), (1, 0)])
    K(c, "body", "rx", [(0, 0), (0.25, 4), (0.75, 4), (1, 0)])

    # ---------- decepcion: suspiro largo, se encorva, niega despacio, mazas colgando
    c = clip("decepcion", 2.4, False, "accion")
    K(c, "body", "py", [(0, 0), (0.15, 0.1, "Quad.Out"), (0.4, -0.16), (0.85, -0.16), (1, 0)])
    K(c, "body", "rx", [(0, 0), (0.15, 4), (0.4, -10), (0.85, -10), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.15, 8), (0.4, -22), (0.85, -22), (1, 0)])
    K(c, "head", "ry", [(0.4, 0), (0.5, 14), (0.6, -14), (0.7, 12), (0.8, 0)])
    for g, k in (("armL", -1), ("armR", 1)):
        K(c, g, "rz", [(0, 0), (0.15, 14*k), (0.4, 2*k), (0.85, 2*k), (1, 0)])
        K(c, g, "rx", [(0, 0), (0.4, -8), (0.85, -8), (1, 0)])
    K(c, "crit1", "rz", [(0.3, 0), (0.45, -12), (0.7, 6), (0.9, 0)])

    # ---------- celebrar_fiebre (bucle de 2 tiempos): baile marcial, mazas al aire alternas, rebote, cabeza al compás
    c = clip("celebrar_fiebre", 2*BEAT, True, "accion", escala=False, bpm=100, tiempos=2)
    c.osc("body", "py", 0.12, 2, 0.25, base=0.06); c.osc("body", "rz", 5, 1, 0.0); c.osc("body", "ry", 8, 1, 0.25)
    K(c, "armR", "rx", [(0, 165), (0.5, 60)]); K(c, "armL", "rx", [(0, 60), (0.5, 165)])
    K(c, "armR", "rz", [(0, -10), (0.5, 20)]); K(c, "armL", "rz", [(0, -20), (0.5, 10)])
    K(c, "legL", "rx", [(0, 0), (0.25, 22, "Quad.Out"), (0.5, 0), (1, 0)]); K(c, "legR", "rx", [(0, 0), (0.5, 0), (0.75, 22, "Quad.Out"), (1, 0)])
    c.osc("head", "rx", 6, 2, 0.0); c.osc("head", "rz", 8, 1, 0.1)

    # ---------- esperar (bucle base de 8 tiempos): pie marcando el pulso, mira hacia la entrada, se ajusta el monóculo
    c = clip("esperar", 10*BEAT, True, "base", escala=False, bpm=100, tiempos=10)
    for i in range(10):
        t = i/10
        K(c, "legR", "rx", [(t, 0), (t + 0.03, 9, "Quad.Out"), (t + 0.07, 0, "Quad.In")])
    K(c, "head", "ry", [(0, 0), (0.2, 0), (0.28, 26), (0.5, 26), (0.58, 0)])
    K(c, "head", "rx", [(0.2, 0), (0.28, 4), (0.5, 4), (0.58, 0)])
    K(c, "armR", "rx", [(0, 0), (0.62, 0), (0.7, 128, "Back.Out"), (0.86, 128), (0.94, 0)])
    K(c, "armR", "rz", [(0, 0), (0.62, 0), (0.7, -22), (0.86, -22), (0.94, 0)])
    c.osc("armR", "rz", 1.5, 1, 0.1); c.osc("armL", "rz", 1.5, 1, 0.3, base=2)
    c.osc("body", "py", 0.02, 1, 0.0); c.osc("body", "rz", 0.8, 1, 0.3)

    # ---------- ensenar: señala al jugador con la maza, luego al tambor, y da un golpecito de ejemplo
    c = clip("ensenar", 2.6, False, "accion")
    K(c, "armR", "rx", [(0, 0), (0.15, 88, "Back.Out"), (0.4, 88), (0.5, 40), (0.65, 40), (0.72, 58, "Quad.Out"), (0.78, 22, "Quad.In"), (0.9, 30), (1, 0)])
    K(c, "armR", "rz", [(0, 0), (0.15, -6), (0.4, -6), (0.5, -14), (0.9, -14), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.15, 6), (0.4, 6), (0.5, -14), (0.9, -14), (1, 0)])
    K(c, "head", "rz", [(0, 0), (0.15, -6), (0.4, -6), (0.5, 0)])
    K(c, "armL", "rx", [(0, 0), (0.15, 30), (0.9, 30), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.15, 30), (0.9, 30), (1, 0)])
    K(c, "body", "rx", [(0, 0), (0.15, 3), (0.45, 3), (0.55, -5), (0.9, -5), (1, 0)])

    # ---------- reverencia_final: para el cierre del outro (más lenta y solemne que saludar)
    c = clip("reverencia_final", 2.4, False, "accion")
    K(c, "body", "rx", [(0, 0), (0.3, -28, "Quad.Out"), (0.7, -28), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.3, -10), (0.7, -10), (1, 0)])
    K(c, "armR", "rx", [(0, 0), (0.3, 70), (0.7, 70), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.3, -38), (0.7, -38), (1, 0)])
    K(c, "armL", "rx", [(0, 0), (0.3, -30), (0.7, -30), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.3, -20), (0.7, -20), (1, 0)])
    return sp, G, C

JUEGO = ["golpe_pum", "golpe_tac", "redoble", "contar_entrada", "escuchar", "aprobar", "decepcion", "celebrar_fiebre", "esperar", "ensenar", "reverencia_final"]
SIN_SUELO = CG.SIN_SUELO | {"criaturas", "criaturas_quietas"}

def escribir():
    import construir as cons
    sp, G, C = construir()
    for c in C.values():
        if c.nombre not in SIN_SUELO:
            CG.suelo(sp, c, "plantar" if c.nombre in (CG.PLANTAR | {"esperar", "escuchar", "celebrar_fiebre"}) else "no_hundir")
        c.ordenar()
        for g, chs in c.pistas.items():
            for ch in list(chs):
                chs[ch] = cons.simplificar(chs[ch], es_rot=ch.startswith("r"))
                if all(abs(v) < 1e-4 for _, v, _ in chs[ch]): del chs[ch]
    cons.ARQUETIPO["golem_metronomo"] = "golem_" + G["arq"]
    class CX: ts = 1.0
    ALIAS = {"echarse": "sentado", "dormirse": "dormir", "levantarse": "levantarse_sentado", "embestir": "correr", "gesto": "explicar",
             "tocar_frase": "golpe_pum", "celebrar": "celebrar_fiebre", "senalar_jugador": "ensenar"}
    todos = dict(C); todos.update({a: C[b] for a, b in ALIAS.items()})
    s = cons.escribir_lua("golem_metronomo", CX, todos, CG.IDLES)
    s = s.replace("(generado por pack/_gen/construir.py", "(generado por minijuegos-ritmo/1-tambor/_gen/clips_metronomo.py")
    os.makedirs(f"{OUT}/roblox/Clips", exist_ok=True)
    open(f"{OUT}/roblox/Clips/golem_metronomo.lua", "w").write(s)
    return C, ALIAS, s

if __name__ == "__main__":
    C, A, s = escribir()
    print(len(C), "clips +", len(A), "alias", len(s)//1024, "KB"); print(sorted(C))
