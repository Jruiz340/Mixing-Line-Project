# Ajustes y clips propios de cada personaje de la sombra (sobre el pack base de clips_sombra.py).
import math
SIN_SUELO = {"sordina": {"idle", "caminar", "correr", "girar_izq", "girar_der", "bailar", "hablar", "sentarse", "sentado", "levantarse_sentado", "dormir", "despertar", "estatua", "despertar_estatua", "feliz", "enojado", "triste", "reir"},
             "polilla": {"idle", "caminar", "correr", "girar_izq", "girar_der", "bailar", "hablar"}}
ALIAS = {"sordina": {"deslizar": "caminar", "silencio": "shhh", "apagar_velas": "apagar"},
         "raso": {"tapar": "cubrir"}, "plomo": {"tapar": "cubrir"},
         "polilla": {"volar": "caminar", "flotar": "idle", "comer": "comer_color"},
         "batuta": {"dirigir": "marcar_compas", "reverencia": "saludar"}, "batuta_dormida": {"dirigir": "marcar_compas", "reverencia": "saludar"}}
import clips_historia as _H
for _n, _v in _H.ALIAS.items(): ALIAS.setdefault(_n, {}).update(_v)
SIN_SUELO["sordina"] |= set(_H.NUEVOS["sordina"])
for _n in ("raso", "plomo"): SIN_SUELO.setdefault(_n, set()).add("deshacerse_en_pelusa")
SIN_SUELO["polilla"] |= {"volar_en_circulo", "aletear_fuerte", "deshacerse_en_pelusa", "arrastrar_trapo", "estremecerse"}
IDLES = {"sordina": ["idle_escuchar"], "raso": [], "plomo": [], "polilla": [], "batuta": [], "batuta_dormida": []}

def ajustar(sp, G, nombre):
    if nombre == "sordina": G["hip"] = 0.8
    if nombre.startswith("batuta"): G["cuatro"] = False; G["hip"] = 2.4

def extras(nombre, sp, G, C, clip, K, O, s, brazos, baston):
    T = G["T"]
    # ======================================================= clips comunes de «movimiento secundario» (aditivos; siempre encendidos)
    c = clip("secundario", 8.0/T, True, "base", aditivo=True); q = clip("secundario_quieto", 6.0/T, True, "base", aditivo=True)
    if nombre == "sordina":
        O(c, "tail", "rx", 2.2, 2, 0.0); O(c, "tail", "rz", 1.4, 1, 0.3); O(c, "tail2", "rx", 3.6, 2, 0.18); O(c, "tail2", "rz", 1.8, 1, 0.5)
        O(c, "crit1", "rx", 7, 2, 0.1); O(c, "crit1", "rz", 3.5, 1, 0.35)
        O(q, "tail", "rx", 0.6, 1, 0.0); O(q, "tail2", "rx", 1.0, 1, 0.2); O(q, "crit1", "rx", 1.5, 1, 0.1)
    elif nombre == "polilla":
        O(c, "wingL", "rz", 24, 16, 0.0, base=6); O(c, "wingR", "rz", -24, 16, 0.0, base=-6)         # aleteo de hover
        O(c, "wingL", "ry", 6, 16, 0.25); O(c, "wingR", "ry", -6, 16, 0.25); O(c, "body", "py", 0.12, 3, 0.0)
        O(q, "wingL", "rz", 3, 1, 0.0, base=4); O(q, "wingR", "rz", -3, 1, 0.0, base=-4)
    elif nombre.startswith("batuta"):
        O(c, "hair", "rx", 3.5, 2, 0.0); O(c, "hair", "rz", 4, 1, 0.3); O(c, "tail", "rx", 1.2, 2, 0.1); O(c, "tail2", "rx", 2.2, 2, 0.3)
        O(c, "arm2L", "rz", 3, 3, 0.0); O(c, "arm2R", "rz", -3, 3, 0.15); O(c, "arm2L", "rx", 3, 2, 0.2); O(c, "arm2R", "rx", 3, 2, 0.5)
        O(q, "hair", "rx", 0.8, 1, 0.0)
    else:   # raso / plomo: un temblor mínimo (para que el aditivo exista)
        O(c, "body", "rz", 0.35, 1, 0.0); O(q, "body", "rz", 0.1, 1, 0.0)

    # ======================================================= SORDINA
    if nombre == "sordina":
        # deslizar: no hay pasos; la capa arrastra y el cuerpo se inclina hacia delante
        for n, dur, vel, lean, tl, t2 in (("caminar", 2.0, 3.4, 4, 7, 14), ("correr", 1.15, 6.8, 11, 16, 30)):
            c = clip(n, dur, velocidad=vel)
            K(c, "body", "rx", [(0, -lean), (1, -lean)]); O(c, "body", "rz", 1.4, 1, 0.0); O(c, "body", "ry", 2.5, 1, 0.25); O(c, "body", "py", 0.05*s, 2, 0.0)
            O(c, "tail", "rx", tl*0.45, 1, 0.1, base=tl); O(c, "tail2", "rx", t2*0.4, 1, 0.3, base=t2)
            O(c, "head", "rx", 1.5, 2, 0.1, base=lean*0.3); O(c, "head", "rz", -1.4, 1, 0.1)
            O(c, "armL", "rx", 3 + lean*0.4, 1, 0.1, base=lean*0.5); O(c, "armR", "rx", 1.5, 1, 0.3)
            O(c, "armL", "rz", 2, 1, 0.1, base=-3); O(c, "armR", "rz", 1.5, 1, 0.4, base=2)
            O(c, "legL", "rx", 8, 1, 0.0); O(c, "legR", "rx", 8, 1, 0.5)
        # shhh: «silencio»: la mano de fieltro sube al frente, la cabeza se inclina
        c = clip("shhh", 2.6, False, "accion")
        K(c, "armL", "rx", [(0, 0), (0.2, 100, "Back.Out"), (0.75, 98), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.2, -18), (0.75, -18), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.2, -10), (0.75, -10), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.2, -5), (0.75, -5), (1, 0)])
        K(c, "head", "rz", [(0.1, 0), (0.25, -6), (0.75, -6), (1, 0)]); K(c, "tail", "rx", [(0, 0), (0.2, 6), (0.8, 3), (1, 0)])
        # escuchar: ladea la cabeza hacia un lado, la mano de fieltro junto a la oreja imaginaria
        c = clip("escuchar", 3.4, False, "accion")
        K(c, "head", "rz", [(0, 0), (0.2, 16, "Quad.Out"), (0.8, 16), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.25, 10), (0.7, 10), (1, 0)])
        K(c, "armL", "rx", [(0, 0), (0.25, 40), (0.8, 40), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.25, -62), (0.8, -62), (1, 0)])
        K(c, "body", "rz", [(0, 0), (0.25, 3), (0.8, 3), (1, 0)])
        c = clip("idle_escuchar", 4.0, False, "accion")
        K(c, "head", "rz", [(0, 0), (0.25, 12), (0.55, 12), (0.65, -8), (0.85, -8), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.25, 14), (0.55, 14), (0.65, -12), (0.85, -12), (1, 0)])
        # apagar: baja el apagavelas hacia delante, sofoca y levanta
        c = clip("apagar", 3.0, False, "accion")
        K(c, "armR", "rx", [(0, 0), (0.18, -10), (0.42, 52, "Quad.In"), (0.52, 50), (0.62, 54), (0.82, 4, "Quad.Out"), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.4, -8), (0.62, -8), (0.85, 0), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.4, -10), (0.62, -10), (1, 0)])
        K(c, "tail2", "rx", [(0, 0), (0.45, 10), (1, 0)])
    # ======================================================= MUDOS
    if nombre in ("raso", "plomo"):
        c = clip("cubrir", 2.8, False, "accion")        # levanta el trapo y lo deja caer sobre algo
        K(c, "armR", "rx", [(0, 0), (0.2, 150, "Back.Out"), (0.5, 148), (0.62, 40, "Quad.In"), (0.72, 30), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.2, 10), (0.6, 10), (1, 0)])
        K(c, "armL", "rx", [(0, 0), (0.2, 60), (0.62, 40), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.2, -6), (0.5, -6), (0.62, 10), (0.8, 0), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.62, 14), (1, 0)])
    if nombre == "polilla":
        # volar/flotar: ya cubierto por caminar (desliza en el aire). Reescribir idle, caminar y correr como vuelo
        c = clip("idle", 3.0); O(c, "body", "py", 0.18, 1, 0.0); O(c, "body", "rx", 2, 1, 0.1); O(c, "head", "rz", 3, 1, 0.3)
        O(c, "legL", "rx", 8, 1, 0.1, base=14); O(c, "legR", "rx", 8, 1, 0.4, base=14)
        for g, k in (("armL", -1), ("armR", 1)): O(c, g, "rz", 3, 1, 0.2, base=3*k); O(c, g, "rx", 3, 1, 0.1)
        for n, vel, lean, dur in (("caminar", 2.4, 8, 1.6), ("correr", 5.0, 20, 1.0)):
            c = clip(n, dur, velocidad=vel)
            K(c, "body", "rx", [(0, -lean), (1, -lean)]); O(c, "body", "py", 0.2, 2, 0.0); O(c, "body", "rz", 3, 1, 0.1)
            O(c, "legL", "rx", 10, 2, 0.0, base=lean + 8); O(c, "legR", "rx", 10, 2, 0.5, base=lean + 8)
            for g, k in (("armL", -1), ("armR", 1)): K(c, g, "rx", [(0, 20 + lean), (1, 20 + lean)]); O(c, g, "rz", 4, 2, 0.2, base=10*k)
            O(c, "head", "rx", 2, 2, 0.1, base=lean*0.6)
        c = clip("comer_color", 3.2, False, "accion")    # se lanza sobre lo que brilla y se lo traga
        K(c, "body", "py", [(0, 0), (0.25, 0.3, "Quad.Out"), (0.45, -0.5, "Quad.In"), (0.6, -0.4), (0.85, 0.1), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.45, -26, "Quad.In"), (0.65, -22), (0.9, 0), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.45, 18), (0.55, 4), (0.62, 16), (0.7, 4), (1, 0)])
        for g, k in (("armL", -1), ("armR", 1)): K(c, g, "rx", [(0, 0), (0.45, 70), (0.65, 60), (1, 0)])
    # ======================================================= BATUTA (y su versión dormida)
    if nombre.startswith("batuta"):
        c = clip("saludar", 3.0, False, "accion")        # reverencia solemne
        K(c, "body", "rx", [(0, 0), (0.28, -16, "Quad.InOut"), (0.62, -16), (0.9, 0, "Quad.InOut"), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.28, -10), (0.62, -10), (0.9, 0), (1, 0)])
        K(c, "armL", "rx", [(0, 0), (0.28, -14), (0.62, -14), (1, 0)]); K(c, "armR", "rx", [(0, 0), (0.28, -20), (0.62, -20), (1, 0)])
        K(c, "hair", "rx", [(0, 0), (0.3, 24), (0.62, 20), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.28, -8), (1, 0)])
        c = clip("feliz", 2.2, False, "accion")          # contenida: levanta la batuta y mira arriba
        K(c, "armR", "rz", [(0, 0), (0.25, 62, "Back.Out"), (0.7, 58), (1, 0)]); K(c, "armR", "rx", [(0, 0), (0.25, 20), (0.7, 20), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.25, 10), (0.7, 8), (1, 0)]); K(c, "body", "py", [(0, 0), (0.2, 0.08*s), (0.4, 0), (1, 0)]); K(c, "hair", "rx", [(0, 0), (0.25, -10), (1, 0)])
        K(c, "armL", "rz", [(0, 0), (0.25, -26), (0.7, -22), (1, 0)])
        c = clip("marcar_compas", 60/120*2/T, True, "accion", bpm=120, tiempos=2)     # dirige: golpe abajo y rebote arriba
        K(c, "armR", "rx", [(0, 28), (0.1, 36, "Quad.Out"), (0.5, -26, "Quad.InOut"), (0.62, -34)]); K(c, "armR", "rz", [(0, 10), (0.5, 16)])
        K(c, "armL", "rx", [(0, -6), (0.5, 22)]); K(c, "armL", "rz", [(0, -12), (0.5, -26)])
        K(c, "body", "py", [(0, -0.1*s), (0.12, -0.14*s, "Quad.Out"), (0.5, 0.0), (0.62, -0.08*s)]); O(c, "body", "ry", 3, 1, 0.1)
        O(c, "head", "rx", 3, 2, 0.05); O(c, "hair", "rx", 6, 2, 0.15); K(c, "arm2R", "rz", [(0, 0), (0.5, -8)]); K(c, "arm2L", "rz", [(0, 0), (0.5, 8)])
        c = clip("abrir_mangas", 3.4, False, "accion")    # las mangas se abren como alas
        for g, k in (("armL", -1), ("armR", 1)):
            K(c, g, "rz", [(0, 0), (0.2, 10*k), (0.42, 78*k, "Back.Out"), (0.75, 74*k), (1, 0)]); K(c, g, "rx", [(0, 0), (0.42, -8), (0.75, -8), (1, 0)])
        for g, k in (("arm2L", -1), ("arm2R", 1)): K(c, g, "rz", [(0, 0), (0.42, 14*k), (0.75, 10*k), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.4, 5), (0.75, 4), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.4, 8), (0.75, 6), (1, 0)])
        K(c, "hair", "rx", [(0, 0), (0.42, -18), (0.8, -12), (1, 0)])

    import clips_historia as H
    H.agregar(nombre, sp, G, C, clip, K, O, s, brazos, baston)

def est(nombre, G):
    """pose de estatua propia (clip «estatua» / «despertar_estatua»)."""
    if nombre == "batuta_dormida":
        return {"body": [-4, 0, 0, 0, 0, 0], "legL": [0, 0, 0, 0, 0, 0], "legR": [0, 0, 0, 0, 0, 0], "head": [10, 0, 0, 0, 0, 0],
                "armL": [10, 0, -38, 0, 0, 0], "armR": [24, 0, 42, 0, 0, 0], "arm2L": [0, 0, -6, 0, 0, 0], "arm2R": [0, 0, 6, 0, 0, 0]}
    if nombre == "batuta":
        return {"body": [-3, 0, 0, 0, 0, 0], "head": [6, 0, 0, 0, 0, 0], "armL": [8, 0, -30, 0, 0, 0], "armR": [20, 0, 36, 0, 0, 0]}
    if nombre == "sordina":
        return {"body": [-6, 0, 0, 0, 0, 0], "head": [-20, 0, 4, 0, 0, 0], "armL": [6, 0, 0, 0, 0, 0], "armR": [0, 0, 0, 0, 0, 0], "legL": [0, 0, 0, 0, 0, 0], "legR": [0, 0, 0, 0, 0, 0]}
    return {}
