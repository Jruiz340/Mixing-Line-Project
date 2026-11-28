# Capa de personalidad de los golems v2: reescribe idle/caminar/correr/saludar/feliz (y descanso de cuadrúpedos/flotantes)
# según sp.d["animacion"] = {tempo, energia, marcha, saludo, feliz, idle} y el arquetipo.
import math

def personalizar(sp, G, C, clip, K, O, s, brazos, baston):
    P = sp.d.get("animacion", {}) or {}
    e = P.get("energia", 1.0); arq = G["arq"]; hip = G["hip"]
    cuad, flot = arq == "cuadrupedo", arq == "flotante"
    mano, km = ("armL", -1) if baston else ("armR", 1)
    otra, ko = ("armR", 1) if mano == "armL" else ("armL", -1)
    if baston: otra = None

    # ---------- postura de personalidad (capa constante en todos los clips base para que no haya saltos)
    POST = {"timido": {"head": {"rx": -9, "rz": 5}, "body": {"rx": -3}},
            "perezoso": {"head": {"rx": -10}, "body": {"rx": -2}},
            "orgulloso": {"head": {"rx": 7}, "body": {"rx": 3}},
            "gruñon": {"head": {"rx": -5}, "body": {"rx": -3}},
            "sonador": {"head": {"rx": 5, "rz": -4}},
            "relajado": {"head": {"rz": 6}, "body": {"rz": 2}},
            "curioso": {"head": {"rz": -7}},
            "sabio": {"head": {"rx": -4}},
            }.get(P.get("idle", ""), {})
    def postura(c):
        for g, chs in POST.items():
            for ch, v in chs.items(): K(c, g, ch, [(0, v), (1, v)])

    # ---------- IDLE: base calmada + rasgo del carácter
    st = P.get("idle", "calmo")
    c = clip("idle", 4.0)
    resp = 0.035*s*(1.4 if st in ("perezoso", "sonador") else 1.0)
    O(c, "body", "py", resp, 1 if st not in ("nervioso", "inquieto", "alegre", "ritmo") else 2, 0.0)
    O(c, "body", "rx", 0.8, 1, 0.05)
    for g, k in brazos:
        O(c, g, "rz", 1.6*e, 1, 0.12 + (0.1 if g.startswith("arm2") else 0), base=(0 if cuad else 2*k)); O(c, g, "rx", 1.4*e, 1, 0.2 + 0.25*(k > 0))
    if st == "calmo":
        O(c, "head", "ry", 5, 1, 0.2); O(c, "head", "rx", 1.4, 2, 0.1); O(c, "body", "rz", 0.7, 1, 0.3)
    elif st == "gruñon":   # resopla y mira de reojo con desdén
        K(c, "head", "ry", [(0, 0), (0.3, 0), (0.36, -14, "Quad.Out"), (0.62, -14), (0.7, 0)]); K(c, "body", "py", [(0.32, 0), (0.36, 0.05*s, "Quad.Out"), (0.46, 0)])
        O(c, "head", "rz", 1.0, 1, 0.4)
    elif st == "timido":   # mira de lado y vuelve rápido; se encoge
        K(c, "head", "ry", [(0, 0), (0.25, 0), (0.33, 22, "Quad.Out"), (0.45, 22), (0.5, 0, "Quad.In"), (1, 0)])
        K(c, "head", "rx", [(0.45, 0), (0.52, -6), (0.7, 0)]); O(c, "body", "rz", 0.6, 1, 0.3)
        for g, k in brazos[:2]: K(c, g, "rx", [(0, 10), (1, 10)]); K(c, g, "rz", [(0, -5*k), (1, -5*k)])
    elif st == "perezoso":  # se le cierran los ojos: cabeza que cae y se recupera
        K(c, "head", "rx", [(0, 0), (0.45, -4), (0.62, -16, "Quad.In"), (0.66, -2, "Back.Out"), (0.8, -3), (1, 0)]); O(c, "body", "rz", 2.2, 1, 0.3)
    elif st == "nervioso":  # mira a todos lados a saltos
        K(c, "head", "ry", [(0, 0), (0.1, 24, "Quad.Out"), (0.22, 24), (0.28, -20, "Quad.Out"), (0.42, -20), (0.48, 10, "Quad.Out"), (0.6, 10), (0.66, 0), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.1, 6), (0.28, 2), (0.48, 8), (0.66, 0)]); O(c, "body", "rz", 1.2, 4, 0.0)
    elif st == "orgulloso":
        O(c, "head", "ry", 7, 1, 0.2); O(c, "body", "ry", 3, 1, 0.25)
    elif st == "sereno":
        O(c, "head", "ry", 3, 1, 0.2); O(c, "head", "rx", 1.0, 1, 0.1)
    elif st == "inquieto":  # pasa el peso de un pie a otro, todo se mueve
        O(c, "body", "rz", 3.2, 2, 0.0); O(c, "body", "px", 0.06*s, 2, 0.25); O(c, "head", "rz", -3, 2, 0.05); O(c, "head", "ry", 12, 1, 0.3)
        K(c, "legL", "rx", [(0, 0), (0.1, 6), (0.2, 0)]); K(c, "legR", "rx", [(0.5, 0), (0.6, 6), (0.7, 0)])
    elif st == "alegre":
        O(c, "body", "py", 0.05*s, 4, 0.0); O(c, "head", "rz", 6, 2, 0.1); O(c, "body", "rz", 2, 2, 0.05)
    elif st == "curioso":
        K(c, "head", "rz", [(0, 0), (0.2, 14, "Back.Out"), (0.45, 14), (0.55, -10, "Back.Out"), (0.8, -10), (1, 0)]); O(c, "head", "ry", 8, 1, 0.2)
    elif st == "sonador":
        O(c, "body", "rz", 3, 1, 0.0); O(c, "head", "rz", 4, 1, 0.15); O(c, "head", "ry", 6, 1, 0.3)
    elif st == "relajado":
        O(c, "body", "rz", 2.5, 1, 0.0); O(c, "head", "ry", 6, 1, 0.3); O(c, "head", "rz", 3, 1, 0.1)
    elif st == "sabio":
        K(c, "head", "rx", [(0, 0), (0.5, 0), (0.58, -7), (0.68, 0), (0.74, -5), (0.84, 0)]); O(c, "head", "ry", 4, 1, 0.2)
    elif st == "ritmo":
        O(c, "body", "py", 0.06*s, 4, 0.0); O(c, "head", "rx", 5, 4, 0.1); O(c, "body", "rz", 2, 2, 0.0)
    if flot: O(c, "body", "py", 0.14*s, 1, 0.0); O(c, "legL", "rx", 8, 1, 0.1); O(c, "legR", "rx", 8, 1, 0.35)
    postura(c)

    # ---------- MARCHA según personalidad
    m = P.get("marcha", "pesado")
    TAB = {  # dur, A, brazo, rebote_extra(+arriba), lean, rodar
        "pesado": (1.45, 18, 12, 0.0, 2, 4.5), "bamboleo": (1.3, 13, 8, 0.0, 0, 9), "timido": (1.2, 14, 5, 0.0, 4, 2.5),
        "saltarin": (0.9, 24, 24, 0.14, 2, 3), "nervioso": (0.85, 16, 10, 0.03, 5, 2.5), "arrastre": (1.75, 11, 4, 0.0, 3, 5),
        "orgulloso": (1.3, 20, 14, 0.0, -3, 2), "marcial": (1.1, 22, 22, 0.0, 0, 1), "anciano": (1.65, 13, 6, 0.0, 6, 3.5),
        "patizambo": (1.35, 18, 12, 0.0, 0, 8), "zancos": (1.6, 15, 6, 0.0, 2, 2), "relajado": (1.25, 18, 18, 0.0, 1, 5),
        "ritmo": (1.0, 18, 16, 0.1, 1, 6), "flotante_suave": (1.4, 12, 8, 0.0, 1, 3), "lateral": (0.9, 16, 6, 0.04, 0, 2),
        "cuadrupedo": (1.4, 16, 0, 0.0, 0, 2.5), "flotar": (1.3, 0, 10, 0.0, 8, 3), "deslizar": (1.5, 6, 6, 0.0, 2, 1.5)}
    def marcha(n, mult):
        dur, A, brazo, sube, lean, rodar = TAB.get(m, TAB["pesado"])
        if n == "correr": dur, A, brazo, sube, lean, rodar = dur*0.62, (A + 12 if A else 0), brazo*1.8, sube + 0.06, lean + 8, rodar*1.2
        baja = 0.06*s*mult + hip*(1 - math.cos(math.radians(A)))
        vel = 4*hip*math.sin(math.radians(max(A, 10)))/(dur*G["T"])
        if flot: vel = (1.8 if n == "caminar" else 3.6)/G["T"]
        c = clip(n, dur, velocidad=round(vel, 3))
        if cuad:   # paso diagonal: delantera izq con trasera der
            K(c, "legL", "rx", [(0, A), (0.5, -A)]); K(c, "legR", "rx", [(0, -A), (0.5, A)])
            K(c, "armR", "rx", [(0.04, A), (0.54, -A)]); K(c, "armL", "rx", [(0.04, -A), (0.54, A)])
            K(c, "body", "py", [(0, -baja), (0.25, 0), (0.5, -baja), (0.75, 0)]); O(c, "body", "rz", rodar, 1, 0.0)
            O(c, "head", "rx", 3, 2, 0.12); O(c, "head", "ry", 4, 1, 0.3)
        elif flot:  # flota: sin pasos, se inclina y deja los brazos atrás
            O(c, "body", "py", 0.12*s, 2, 0.0); K(c, "body", "rx", [(0, -lean), (1, -lean)]); O(c, "body", "rz", rodar, 1, 0.0)
            for g, k in brazos: K(c, g, "rx", [(0, -brazo), (1, -brazo)]); O(c, g, "rx", 5, 2, 0.15)
            O(c, "legL", "rx", 12, 2, 0.1); O(c, "legR", "rx", 12, 2, 0.35); O(c, "head", "rx", 2, 2, 0.2)
        else:
            K(c, "legL", "rx", [(0, A), (0.5, -A)]); K(c, "legR", "rx", [(0, -A), (0.5, A)])
            for g, k in brazos:
                fase = 0.06 if not g.startswith("arm2") else 0.12; sgn = -1 if k < 0 else 1
                amp = brazo*(1.25 if G["agach"] else 1.0); ini = sgn*amp if not G["agach"] else -sgn*amp
                if baston and g == "armR": amp, ini = 3, 3
                K(c, g, "rx", [(fase, ini + lean*0.5), (fase + 0.5, -ini + lean*0.5)]); K(c, g, "rz", [(0, 4*k), (1, 4*k)])
            if sube:   # saltito en cada paso
                K(c, "body", "py", [(0, -baja), (0.1, -baja*1.1, "Quad.Out"), (0.3, sube*s, "Quad.Out"), (0.5, -baja), (0.6, -baja*1.1, "Quad.Out"), (0.8, sube*s, "Quad.Out")])
            else:
                K(c, "body", "py", [(0, -baja), (0.12, -baja*1.25, "Quad.Out"), (0.32, 0.0), (0.5, -baja), (0.62, -baja*1.25, "Quad.Out"), (0.82, 0.0)])
            O(c, "body", "rz", rodar, 1, 0.0); O(c, "body", "ry", A*0.18, 1, 0.25)
            if lean: K(c, "body", "rx", [(0, -lean), (1, -lean)])
            O(c, "head", "rz", -rodar*0.8, 1, 0.06); O(c, "head", "ry", -A*0.12, 1, 0.25); O(c, "head", "rx", 1.5, 2, 0.15)
            if m == "nervioso": K(c, "head", "ry", [(0, 0), (0.2, 14), (0.3, 14), (0.4, -10), (0.55, -10), (0.65, 0)])
            if m == "zancos": O(c, "head", "pz", 0.18*s, 2, 0.1)                       # cabeceo de garza
            if m == "orgulloso": K(c, "head", "rx", [(0, 4), (1, 4)])
            if m == "patizambo":
                K(c, "legL", "rz", [(0, -6), (1, -6)]); K(c, "legR", "rz", [(0, 6), (1, 6)])
            if m == "marcial":
                for g, k in brazos[:2]: K(c, g, "rz", [(0, 2*k), (1, 2*k)])
        postura(c)
        return c
    marcha("caminar", 1.0); marcha("correr", 2.0)
    for n in ("girar_izq", "girar_der"):
        if n in C: postura(C[n])

    # ---------- SALUDAR
    sl = P.get("saludo", "suave")
    c = clip("saludar", 2.6 if sl not in ("seco", "perezoso") else 1.8, False, "accion")
    def ola(g, k, alto, n, t0=0.2, t1=0.7, amp=22, rx=14):
        pts = [(0, 0), (0.08, -8*k), (t0, alto*k, "Back.Out")]
        for i in range(n): pts.append((t0 + (t1 - t0)*(i + 0.5)/n, (alto - amp*(1 if i % 2 == 0 else 0))*k))
        pts += [(t1, alto*k), (1.0, 0)]
        K(c, g, "rz", pts); K(c, g, "rx", [(0, 0), (t0, rx), (t1, rx), (1, 0)])
    if cuad:      # levanta una pata delantera y la sacude
        K(c, "armR", "rx", [(0, 0), (0.15, -10), (0.3, 55, "Back.Out"), (0.4, 45), (0.5, 58), (0.6, 45), (0.72, 55), (1, 0)])
        K(c, "body", "rz", [(0, 0), (0.3, -4), (0.72, -4), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, 10), (0.75, 10), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.3, 8), (0.75, 8), (1, 0)])
    elif sl == "pinza":
        K(c, "armR", "rx", [(0, 0), (0.15, -10), (0.3, 70, "Back.Out"), (0.8, 70), (1, 0)])
        K(c, "armR", "rz", [(0.3, 0), (0.38, 14), (0.44, 0), (0.52, 14), (0.58, 0), (0.66, 14), (0.72, 0)])
        K(c, "head", "rz", [(0, 0), (0.3, 10), (0.8, 10), (1, 0)]); K(c, "body", "py", [(0, 0), (0.15, -0.06*s), (0.3, 0.04*s), (0.4, 0)])
    elif sl == "seco":   # levanta la mano una vez, gruñe y la baja
        K(c, mano, "rz", [(0, 0), (0.15, -6*km), (0.3, 95*km, "Back.Out"), (0.6, 95*km), (0.8, 0, "Quad.In"), (1, 0)]); K(c, mano, "rx", [(0, 0), (0.3, 20), (0.6, 20), (0.85, 0)])
        K(c, "head", "rx", [(0, 0), (0.3, -10), (0.38, 4), (0.5, -8), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.3, -10*km), (0.8, -10*km), (1, 0)])
    elif sl == "timido":  # ola chiquita junto a la cara, mirando al suelo
        K(c, mano, "rx", [(0, 0), (0.2, 70, "Quad.Out"), (0.75, 70), (1, 0)]); K(c, mano, "rz", [(0, 0), (0.2, 20*km), (0.3, 35*km), (0.4, 20*km), (0.5, 35*km), (0.6, 20*km), (0.75, 30*km), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.2, -12), (0.75, -12), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.2, 10*km), (0.75, 10*km), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.2, -4), (0.75, -4), (1, 0)])
    elif sl == "grande":  # salto pequeño y ola enorme con todo el cuerpo
        ola(mano, km, 150, 4, amp=30, rx=10)
        K(c, "body", "py", [(0, 0), (0.08, -0.12*s*e), (0.2, 0.18*s*e, "Quad.Out"), (0.32, 0, "Quad.In"), (1, 0)]); K(c, "body", "rz", [(0, 0), (0.2, -5*km), (0.7, -5*km), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.2, 10), (0.7, 10), (1, 0)])
        if otra: K(c, otra, "rz", [(0, 0), (0.2, 40*ko), (0.7, 40*ko), (1, 0)])
    elif sl == "reverencia":  # inclinación con la mano al pecho
        K(c, "body", "rx", [(0, 0), (0.15, 2), (0.4, -26, "Quad.InOut"), (0.65, -26), (0.9, 0, "Back.Out")]); K(c, "head", "rx", [(0, 0), (0.4, -14), (0.65, -14), (0.9, 0)])
        gb = "armL" if baston else "armR"; kb = -1 if baston else 1
        K(c, gb, "rx", [(0, 0), (0.35, 70), (0.7, 70), (0.95, 0)]); K(c, gb, "rz", [(0, 0), (0.35, -35*kb), (0.7, -35*kb), (0.95, 0)])
    elif sl == "doble":   # todos los brazos saludan
        for g, k in brazos:
            ola(g, k, 130 if not g.startswith("arm2") else 70, 4, t0=0.2 + (0.06 if g.startswith("arm2") else 0), amp=25)
        K(c, "body", "py", [(0, 0), (0.1, -0.1*s), (0.22, 0.12*s, "Quad.Out"), (0.34, 0), (0.5, 0.08*s, "Quad.Out"), (0.6, 0)])
    elif sl == "perezoso":  # levanta la mano a medias y la deja caer
        K(c, mano, "rz", [(0, 0), (0.35, 55*km, "Sine.Out"), (0.55, 50*km), (0.7, 0, "Quad.In"), (0.78, 6*km), (0.86, 0)]); K(c, mano, "rx", [(0, 0), (0.35, 20), (0.7, 0)])
        K(c, "head", "rx", [(0, -4), (0.35, 4), (0.7, -6), (1, 0)])
    elif sl == "sombrero":  # se toca el ala del sombrero
        K(c, mano, "rx", [(0, 0), (0.25, 150, "Back.Out"), (0.6, 150), (0.85, 0)]); K(c, mano, "rz", [(0, 0), (0.25, 22*km), (0.6, 22*km), (0.85, 0)])
        K(c, "head", "rx", [(0, 0), (0.3, -8), (0.45, 4), (0.6, -2), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.3, 6), (0.8, 6), (1, 0)])
    else:  # suave
        ola(mano, km, 110, 3, t0=0.24, t1=0.72, amp=18, rx=12)
        K(c, "head", "rz", [(0, 0), (0.24, -6*km), (0.72, -6*km), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.24, 5), (0.8, 5), (1, 0)])

    # ---------- FELIZ
    fz = P.get("feliz", "salto")
    c = clip("feliz", {"giro": 2.0, "baile": 2.2, "refunfuno": 1.8, "pose": 2.2}.get(fz, 1.8), False, "accion")
    if fz == "salto":
        K(c, "body", "py", [(0, 0), (0.14, -0.22*s), (0.34, 0.45*s*e, "Quad.Out"), (0.52, 0, "Quad.In"), (0.6, -0.14*s, "Quad.Out"), (0.75, 0.02*s), (1, 0)])
        for g, k in brazos:
            if baston and g == "armR": continue
            hi = 150 if not g.startswith("arm2") else 75
            K(c, g, "rz", [(0, 0), (0.14, 10*k), (0.34, hi*k, "Back.Out"), (0.62, (hi - 25)*k), (0.72, (hi - 10)*k), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.14, -6), (0.34, 14), (0.6, -4), (1, 0)])
        K(c, "legL", "rx", [(0, 0), (0.3, 0), (0.4, 14), (0.55, 0)]); K(c, "legR", "rx", [(0, 0), (0.34, 0), (0.44, -12), (0.55, 0)])
    elif fz == "saltito":  # saltito contenido con las manos juntas
        K(c, "body", "py", [(0, 0), (0.15, -0.1*s), (0.3, 0.16*s, "Quad.Out"), (0.42, 0, "Quad.In"), (0.5, -0.05*s), (0.6, 0)])
        for g, k in brazos[:2]:
            if baston and g == "armR": continue
            K(c, g, "rx", [(0, 0), (0.2, 55), (0.8, 55), (1, 0)]); K(c, g, "rz", [(0, 0), (0.2, -18*k), (0.8, -18*k), (1, 0)])
        K(c, "head", "rz", [(0, 0), (0.2, 10), (0.45, -8), (0.7, 6), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.25, 8), (0.8, 4), (1, 0)])
    elif fz == "balanceo":  # se mece de lado a lado, contento
        O(c, "body", "rz", 6*e, 2, 0.0, desde=0.05, hasta=0.85); O(c, "head", "rz", -5, 2, 0.08, desde=0.05, hasta=0.85)
        for g, k in brazos[:2]:
            if baston and g == "armR": continue
            K(c, g, "rz", [(0, 0), (0.15, 35*k), (0.85, 35*k), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.15, 8), (0.85, 8), (1, 0)]); K(c, "body", "py", [(0, 0), (0.2, -0.04*s), (0.4, 0), (0.6, -0.04*s), (0.8, 0)])
    elif fz == "refunfuno":  # "hmph": cruza los brazos, asiente orgulloso y se le escapa una sonrisa
        for g, k in brazos[:2]: K(c, g, "rx", [(0, 0), (0.2, 50), (0.8, 50), (1, 0)]); K(c, g, "rz", [(0, 0), (0.2, -40*k), (0.8, -40*k), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.25, 10), (0.4, -6), (0.55, 8), (0.8, 4), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.25, 12), (0.8, 12), (1, 0)])
        K(c, "body", "py", [(0.2, 0), (0.25, 0.04*s), (0.35, 0)])
    elif fz == "pisoton":  # dos pisotones y puños arriba
        K(c, "legL", "rx", [(0, 0), (0.1, 22), (0.2, 0, "Quad.In")]); K(c, "legR", "rx", [(0.25, 0), (0.35, 22), (0.45, 0, "Quad.In")])
        K(c, "body", "py", [(0, 0), (0.2, -0.1*s, "Quad.In"), (0.25, 0), (0.45, -0.1*s, "Quad.In"), (0.5, 0)])
        for g, k in brazos[:2]: K(c, g, "rz", [(0, 0), (0.5, 20*k), (0.62, 150*k, "Back.Out"), (0.85, 140*k), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.5, -4), (0.62, 16), (0.85, 12), (1, 0)])
    elif fz == "pose":  # pose orgullosa, puños a la cintura
        K(c, "body", "rx", [(0, 0), (0.2, 6), (0.8, 6), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.2, 14), (0.8, 14), (1, 0)])
        for g, k in brazos[:2]:
            if baston and g == "armR": continue
            K(c, g, "rz", [(0, 0), (0.2, 38*k, "Back.Out"), (0.8, 38*k), (1, 0)]); K(c, g, "rx", [(0, 0), (0.2, -25), (0.8, -25), (1, 0)])
        K(c, "body", "py", [(0, 0), (0.12, -0.06*s), (0.24, 0.06*s, "Quad.Out"), (0.34, 0)])
    elif fz == "giro":  # da una vuelta completa
        K(c, "body", "ry", [(0, 0), (0.15, -12), (0.7, 360, "Quad.InOut"), (1, 360)])
        K(c, "body", "py", [(0, 0), (0.15, -0.08*s), (0.45, 0.14*s, "Quad.Out"), (0.75, 0, "Quad.In"), (0.82, -0.04*s), (1, 0)])
        for g, k in brazos:
            if baston and g == "armR": continue
            K(c, g, "rz", [(0, 0), (0.2, 70*k), (0.7, 70*k), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.2, 10), (0.75, 10), (1, 0)])
    elif fz == "cabeceo":  # cuadrúpedo contento: cabecea y da un brinquito de patas delanteras
        K(c, "head", "rx", [(0, 0), (0.15, 18), (0.3, -8), (0.45, 16), (0.6, -6), (0.8, 4), (1, 0)])
        K(c, "armL", "rx", [(0.3, 0), (0.4, 30, "Quad.Out"), (0.55, 0, "Quad.In")]); K(c, "armR", "rx", [(0.3, 0), (0.4, 30, "Quad.Out"), (0.55, 0, "Quad.In")])
        K(c, "body", "rx", [(0.3, 0), (0.4, 8, "Quad.Out"), (0.55, 0, "Quad.In")]); K(c, "body", "py", [(0.3, 0), (0.4, 0.15*s, "Quad.Out"), (0.55, 0, "Quad.In"), (0.6, -0.04*s), (0.7, 0)])
    elif fz == "asentir":  # asiente satisfecho con las manos juntas
        K(c, "head", "rx", [(0, 0), (0.2, -10), (0.35, 4), (0.5, -8), (0.65, 3), (1, 0)])
        g = "armL" if baston else "armR"
        K(c, g, "rx", [(0, 0), (0.2, 50), (0.8, 50), (1, 0)]); K(c, g, "rz", [(0, 0), (0.2, -25*(-1 if baston else 1)), (0.8, -25*(-1 if baston else 1)), (1, 0)])
        K(c, "body", "py", [(0, 0), (0.2, 0.03*s), (0.5, 0), (0.8, 0.02*s), (1, 0)])
    elif fz == "baile":  # meneíto rápido
        O(c, "body", "rz", 7, 4, 0.0, desde=0.05, hasta=0.9); O(c, "body", "py", 0.08*s, 8, 0.0, desde=0.05, hasta=0.9)
        for g, k in brazos:
            if baston and g == "armR": continue
            K(c, g, "rz", [(0, 0), (0.1, 60*k), (0.9, 60*k), (1, 0)]); O(c, g, "rx", 35, 4, 0.25 if k > 0 else 0.75, desde=0.1, hasta=0.9)
        O(c, "head", "rz", 8, 4, 0.1, desde=0.05, hasta=0.9)

    # ---------- descanso para cuadrúpedos y flotantes (las piernas no se doblan como sentarse)
    if cuad or flot:
        bj = -hip*(0.55 if cuad else 0.5)
        SENT = {"body": [0, 0, 0, 0, bj, 0], "head": [-6, 0, 0, 0, 0, 0]}
        if cuad: SENT.update(armL=[0, 0, -70, 0, 0, 0], armR=[0, 0, 70, 0, 0, 0], legL=[0, 0, -70, 0, 0, 0], legR=[0, 0, 70, 0, 0, 0])
        else: SENT.update(armL=[20, 0, -8, 0, 0, 0], armR=[20, 0, 8, 0, 0, 0], legL=[30, 0, 0, 0, 0, 0], legR=[30, 0, 0, 0, 0, 0])
        DUER = {g: list(v) for g, v in SENT.items()}; DUER["head"] = [-22, 0, 8, 0, 0, 0]; DUER["body"] = [-4, 0, 0, 0, bj*1.05, 0]
        def trans(n, dur, A, B, **meta):
            c = clip(n, dur, False, "accion", **meta)
            for g in set(A) | set(B):
                a, b = A.get(g, [0]*6), B.get(g, [0]*6)
                for i, ch in enumerate(("rx", "ry", "rz", "px", "py", "pz")):
                    if abs(a[i]) < 1e-6 and abs(b[i]) < 1e-6: continue
                    K(c, g, ch, [(0, a[i]), (0.2, a[i] + (b[i] - a[i])*0.08), (0.8, b[i] + (b[i] - a[i])*0.04, "Quad.Out"), (1, b[i])])
            return c
        Z = {}
        trans("sentarse", 1.6, Z, SENT, siguiente="sentado")
        c = clip("sentado", 4.5, True, "accion"); c.pose(0, SENT); O(c, "body", "py", 0.03*s, 1, 0.0); O(c, "head", "ry", 7, 1, 0.2)
        trans("levantarse_sentado", 1.5, SENT, Z)
        c = clip("dormir", 6.0, True, "accion"); c.pose(0, DUER); O(c, "body", "py", 0.05*s, 1, 0.0); O(c, "head", "rx", 2.5, 1, 0.1)
        c = trans("despertar", 3.0, DUER, SENT); K(c, "head", "ry", [(0.4, 0), (0.55, 14), (0.7, -10), (0.85, 0)])
