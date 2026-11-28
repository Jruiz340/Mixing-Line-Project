# Fase 5 · clips de HISTORIA de los mentores (Concha, Tarabita, Diapasón, Cantera, Barlovento), Pinta y Lucero.
# Se engancha a clips_extra.extras (mentores y Pinta) y a clips_lucero (Lucero). Duraciones en SEGUNDOS reales (cl = clip(n, seg/T)).
# Convenciones (verificadas en Fase 4): body/head -rx = inclinarse/mirar abajo, +rx = atrás/arriba; brazos +rx = adelante/arriba;
# armR +rz = hacia fuera, armL -rz = hacia fuera (cruzar el pecho = signo contrario); alas de Pinta: wingL +rz abre, wingR -rz abre.
import math
GENERICOS = ["aplaudir", "mirar_al_cielo", "bajar_la_cabeza", "escuchar_atento"]
NUEVOS = {
 "concha": ["asomar_de_la_concha", "cerrar_la_concha", "chisss", "buscar_pagina", "contar_con_la_mano", "ya_casi", "salir_de_la_concha", "ver_la_funcion_de_frente", "coser_el_compas", "leer_la_nota"] + GENERICOS,
 "tarabita": ["llamar_a_montar", "escuchar_el_cable", "presentar_cabina", "frenar_cabina"] + GENERICOS,
 "diapason": ["pie_en_la_proa", "golpear_la_bota", "afinar_el_mar", "decir_con_pena", "quedarse_mirando_el_mar"] + GENERICOS,
 "cantera": ["toques_tac", "golpe_unico", "invitar_a_bajar"] + GENERICOS,
 "barlovento": ["hoy_sopla_del_sur", "entregar_la_bufanda"] + GENERICOS,
 "pinta": ["posarse_en_la_mano", "esconderse_en_el_afro", "apagarse", "zumbido_que_se_apaga", "zumbar_a_ritmo", "volver_a_brillar", "asustarse", "aplaudir_con_alas"],
 "lucero": ["sentada_en_la_fuente", "levantarse_y_senalar", "asombro", "llamar_a_la_linea", "leer_cartel", "mirar_al_suelo", "preguntar", "entender_toques", "intentar_cantar", "cantar_sigue",
            "cantar_la_ultima_nota", "terminar_la_nota", "quieta_en_el_silencio", "recibir_la_batuta", "ofrecer_la_mano", "cubrir_a_pinta"] + GENERICOS,
}
NUEVOS["lucero_muda"] = list(NUEVOS["lucero"])
ALIAS = {
 "concha": {"abrir_concha": "asomar_de_la_concha", "cerrar_concha": "cerrar_la_concha", "silencio": "chisss", "buscar": "buscar_pagina", "faltan": "contar_con_la_mano", "salir": "salir_de_la_concha", "coser": "coser_el_compas", "leer_libreto": "leer_la_nota", "ovacion": "aplaudir", "cielo": "mirar_al_cielo"},
 "tarabita": {"montar": "llamar_a_montar", "oir_cable": "escuchar_el_cable", "vean_pues": "presentar_cabina", "frenar": "frenar_cabina", "ovacion": "aplaudir", "cielo": "mirar_al_cielo"},
 "diapason": {"proa": "pie_en_la_proa", "bota": "golpear_la_bota", "afinar_mar": "afinar_el_mar", "pena": "decir_con_pena", "mar": "quedarse_mirando_el_mar", "ovacion": "aplaudir", "cielo": "mirar_al_cielo"},
 "cantera": {"toques": "toques_tac", "golpe": "golpe_unico", "escalera": "invitar_a_bajar", "ovacion": "aplaudir", "cielo": "mirar_al_cielo"},
 "barlovento": {"viento_sur": "hoy_sopla_del_sur", "dar_bufanda": "entregar_la_bufanda", "ovacion": "aplaudir", "cielo": "mirar_al_cielo"},
 "pinta": {"posarse": "posarse_en_la_mano", "esconderse": "esconderse_en_el_afro", "gris": "apagarse", "ritmo": "zumbar_a_ritmo", "revivir": "volver_a_brillar", "susto": "asustarse", "ovacion": "aplaudir_con_alas"},
 "lucero": {"fuente": "sentada_en_la_fuente", "senalar_camino": "levantarse_y_senalar", "linea": "llamar_a_la_linea", "cartel": "leer_cartel", "suelo": "mirar_al_suelo", "ultima_nota": "cantar_la_ultima_nota", "silencio_4s": "quieta_en_el_silencio", "batuta": "recibir_la_batuta", "ovacion": "aplaudir", "cielo": "mirar_al_cielo"},
 "lucero_muda": {"fuente": "sentada_en_la_fuente", "senalar_camino": "levantarse_y_senalar", "linea": "llamar_a_la_linea", "cartel": "leer_cartel", "suelo": "mirar_al_suelo", "silencio_4s": "quieta_en_el_silencio", "batuta": "recibir_la_batuta", "ovacion": "aplaudir", "cielo": "mirar_al_cielo"},
}
SIN_SUELO = {"concha": {"asomar_de_la_concha", "cerrar_la_concha", "salir_de_la_concha"},
             "pinta": set(NUEVOS["pinta"]),
             "lucero": {"sentada_en_la_fuente", "levantarse_y_senalar"}, "lucero_muda": {"sentada_en_la_fuente", "levantarse_y_senalar"}}

def osc_v(c, g, ch, amp, cyc, ph=0.0, base=0.0, desde=0.0, hasta=1.0):
    """oscilación en una VENTANA [desde, hasta] con entrada y salida suaves (vuelve a 0 fuera): c.osc deja el último extremo sostenido."""
    if abs(amp) < 1e-9 and abs(base) < 1e-9: return
    span = hasta - desde; n = max(6, int(math.ceil(span*max(cyc, 1)*8))); pts = []
    if desde > 1e-6: pts.append((0.0, 0.0))
    for i in range(n + 1):
        u = i/n; t = desde + span*u; env = math.sin(math.pi*u)**0.4
        pts.append((t, env*(base + amp*math.sin(2*math.pi*(cyc*t + ph)))))
    if hasta < 1 - 1e-6: pts.append((1.0, 0.0))
    c.keys(g, ch, pts, "Linear")
def _meet(sp, la):                                   # ángulo de brazo hacia dentro para que las manos se junten delante (brazo ~70° adelante)
    w = abs(float(sp.piv["armR"][0])); return math.degrees(math.asin(min(0.95, w/(max(la, 0.1)*0.94))))

def comunes(nombre, sp, G, cl, K, O, s):
    """aplaudir, mirar_al_cielo, bajar_la_cabeza, escuchar_atento: mismos para los 5 mentores y Lucero."""
    lib = ("armR", 1) if nombre == "concha" else ("armL", -1)
    m = _meet(sp, G["la"])
    c = cl("aplaudir", 2.0, True)
    O(c, "armL", "rz", m*0.4, 4, 0.0, base=m*0.62); O(c, "armR", "rz", -m*0.4, 4, 0.0, base=-m*0.62)
    K(c, "armL", "rx", [(0, 70), (1, 70)]); K(c, "armR", "rx", [(0, 70), (1, 70)])
    O(c, "body", "py", 0.05*s, 4, 0.0); O(c, "head", "rx", 3, 4, 0.1); O(c, "head", "rz", 3, 1, 0.2); O(c, "body", "rx", 1.5, 4, 0.1)
    c = cl("mirar_al_cielo", 4.6)
    K(c, "head", "rx", [(0, 0), (0.25, 26, "Back.Out"), (0.85, 24), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.25, 5), (0.85, 4), (1, 0)])
    K(c, lib[0], "rx", [(0, 0), (0.28, 118, "Quad.Out"), (0.85, 116), (1, 0)]); K(c, lib[0], "rz", [(0, 0), (0.28, -lib[1]*10), (0.85, -lib[1]*10), (1, 0)])   # mano de visera
    O(c, "head", "ry", 5, 1, 0.1, desde=0.3, hasta=0.85)
    c = cl("bajar_la_cabeza", 3.4)
    K(c, "head", "rx", [(0, 0), (0.3, -28, "Quad.Out"), (0.85, -26), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.3, -8), (0.85, -7), (1, 0)])
    for g, k in (("armL", -1), ("armR", 1)): K(c, g, "rx", [(0, 0), (0.3, 8), (0.85, 8), (1, 0)]); K(c, g, "rz", [(0, 0), (0.3, -k*3), (0.85, -k*3), (1, 0)])
    K(c, "body", "py", [(0.3, 0), (0.45, -0.04*s), (0.85, -0.04*s), (1, 0)])
    c = cl("escuchar_atento", 4.0, True)
    O(c, "head", "rz", 6, 1, 0.0, base=5); O(c, "head", "ry", 5, 1, 0.25); O(c, "body", "py", 0.03*s, 1, 0.0); O(c, "body", "rz", 1.2, 1, 0.3)
    K(c, lib[0], "rx", [(0, 8), (1, 8)])

def agregar(nombre, sp, G, C, clip, K, O, s, brazos, baston):
    T = G["T"]
    def cl(n, seg, bucle=False, capa="accion", **m): return clip(n, seg/T, bucle, capa, **m)
    def O(c, g, ch, amp, cyc, ph=0.0, base=0.0, desde=0.0, hasta=1.0):
        if g not in sp.grupos: return
        if desde <= 1e-9 and hasta >= 1 - 1e-9: c.osc(g, ch, amp, cyc, ph, base=base)
        else: osc_v(c, g, ch, amp, cyc, ph, base, desde, hasta)
    if nombre in ("concha", "tarabita", "diapason", "cantera", "barlovento"): comunes(nombre, sp, G, cl, K, O, s)
    lg, lk = ("armR", 1) if nombre == "concha" else ("armL", -1)       # brazo libre y su signo ("hacia fuera" = lk*rz)
    og, ok = ("armL", -1) if nombre == "concha" else ("armR", 1)       # brazo ocupado (libreto / herramienta)
    m = _meet(sp, G["la"])
    # =================================================================================== DOÑA CONCHA
    if nombre == "concha":
        c = cl("asomar_de_la_concha", 3.8, False, siguiente="idle")       # C02: la concha cruje y se abre; ella sube desde dentro
        K(c, "body", "py", [(0, -1.55), (0.22, -1.55), (0.3, -1.5), (0.6, -0.12, "Quad.Out"), (0.74, 0.04), (0.88, 0), (1, 0)])
        O(c, "body", "rz", 1.6, 8, 0.0, desde=0.0, hasta=0.45); K(c, "head", "rx", [(0, -20), (0.5, -20), (0.72, 8, "Back.Out"), (0.88, 0), (1, 0)])
        K(c, "tail2", "rx", [(0, -24), (0.5, -24), (0.8, 4, "Back.Out"), (1, 0)]); K(c, "crit1", "rx", [(0, -34), (0.55, -34), (0.85, 0, "Back.Out"), (1, 0)])
        K(c, lg, "rx", [(0, 30), (0.6, 30), (0.78, 74, "Quad.Out"), (0.86, 70), (1, 0)]); K(c, lg, "rz", [(0.6, 0), (0.78, -lk*18), (1, 0)])   # se sacude el polvo
        O(c, lg, "rz", 8, 3, 0.0, desde=0.8, hasta=0.96)
        c = cl("cerrar_la_concha", 2.8, False, mantener=True)              # se ríe y vuelve a su concha
        K(c, "body", "py", [(0, 0), (0.25, 0.04), (0.8, -1.55, "Quad.In"), (0.9, -1.5), (1, -1.55)]); K(c, "head", "rx", [(0, 0), (0.4, -6), (0.8, -22), (1, -22)])
        K(c, "tail2", "rx", [(0, 0), (0.6, 0), (0.95, -24), (1, -24)]); K(c, "crit1", "rx", [(0, 0), (0.6, 0), (0.95, -34), (1, -34)])
        c = cl("chisss", 2.4)                                              # dedo a los labios: «Chisss. Que hay función.»
        K(c, lg, "rx", [(0, 0), (0.2, 112, "Back.Out"), (0.82, 110), (1, 0)]); K(c, lg, "rz", [(0, 0), (0.2, -lk*16), (0.82, -lk*14), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.2, 3), (0.82, 3), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.2, -5), (0.82, -4), (1, 0)]); O(c, "head", "rx", 3, 2, 0.0, desde=0.25, hasta=0.75)
        c = cl("buscar_pagina", 4.2)                                       # «¿Dónde la dejé?»
        K(c, "head", "ry", [(0, 0), (0.15, -28), (0.33, 28), (0.5, -14), (0.68, 0), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.15, -6), (0.5, -2), (0.7, 0), (1, 0)])
        K(c, lg, "rx", [(0, 0), (0.45, 0), (0.55, 104, "Back.Out"), (0.7, 102), (0.8, 24), (1, 0)]); K(c, lg, "rz", [(0.45, 0), (0.55, -lk*20), (0.7, -lk*20), (0.82, lk*30), (1, 0)])
        O(c, lg, "rx", 4, 3, 0.0, desde=0.6, hasta=0.72); K(c, "body", "py", [(0.78, 0), (0.84, 0.05*s), (0.92, 0)]); K(c, "armL", "rx", [(0, 0), (0.2, 34), (0.4, 18), (0.6, 30), (1, 0)])
        c = cl("contar_con_la_mano", 3.2)                                  # «Faltan veinticuatro.»
        K(c, lg, "rx", [(0, 0), (0.2, 76, "Back.Out"), (0.85, 74), (1, 0)]); K(c, lg, "rz", [(0, 0), (0.2, lk*22), (0.85, lk*22), (1, 0)]); O(c, lg, "rx", 9, 3, 0.0, desde=0.25, hasta=0.8)
        K(c, "head", "rx", [(0, 0), (0.25, -4), (0.85, -3), (1, 0)]); O(c, "head", "rx", 3, 3, 0.1, desde=0.25, hasta=0.8); K(c, "body", "rx", [(0, 0), (0.25, -3), (0.85, -3), (1, 0)])
        c = cl("ya_casi", 2.6)                                             # «Ya casi.»
        K(c, lg, "rx", [(0, 0), (0.2, 44), (0.85, 42), (1, 0)]); K(c, lg, "rz", [(0, 0), (0.2, lk*30), (0.85, lk*30), (1, 0)]); O(c, lg, "rx", 7, 2, 0.0, desde=0.25, hasta=0.8)
        K(c, "head", "rz", [(0, 0), (0.25, 8), (0.85, 8), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, -8), (0.45, 2), (0.6, -8), (0.9, 0), (1, 0)])
        c = cl("salir_de_la_concha", 5.4, False, mantener=True)            # C20: sale de la concha por primera vez. AL FINAL mover el modelo 2.6 studs hacia delante (evento atrezo).
        K(c, "body", "pz", [(0, 0), (0.25, 0), (0.78, -2.6, "Quad.InOut"), (1, -2.6)]); K(c, "body", "py", [(0, 0), (0.15, 0.1*s), (0.25, 0), (0.4, 0.05*s), (0.55, 0), (0.7, 0.05*s), (0.85, 0)])
        K(c, "legL", "rx", [(0, 0), (0.25, 0), (0.38, 26), (0.5, -8), (0.62, 20), (0.78, 0), (1, 0)]); K(c, "legR", "rx", [(0, 0), (0.25, 0), (0.38, -8), (0.5, 26), (0.62, -8), (0.72, 18), (0.84, 0), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.2, -6), (0.5, 4), (0.8, 12, "Back.Out"), (1, 10)]); K(c, "head", "ry", [(0.2, 0), (0.4, 16), (0.6, -14), (0.85, 0)])
        K(c, lg, "rx", [(0, 0), (0.3, 18), (0.78, 30), (1, 40)]); K(c, lg, "rz", [(0.3, 0), (0.78, lk*26), (1, lk*30)]); K(c, "armL" if lg == "armR" else "armR", "rx", [(0, 0), (0.78, 12), (1, 16)])
        K(c, "body", "rx", [(0, 0), (0.78, 2), (1, 3)])
        c = cl("ver_la_funcion_de_frente", 6.0, True)                      # «Siempre quise ver la función de frente.» (ya fuera de la concha)
        for g, k in (("armL", -1), ("armR", 1)): K(c, g, "rx", [(0, 54), (1, 54)]); K(c, g, "rz", [(0, -k*m*0.7), (1, -k*m*0.7)]); O(c, g, "rx", 2.5, 1, 0.2)
        O(c, "head", "rx", 2, 1, 0.0, base=9); O(c, "head", "ry", 12, 1, 0.1); O(c, "body", "py", 0.04*s, 1, 0.0); O(c, "body", "rz", 1.6, 1, 0.3)
        c = cl("coser_el_compas", 5.4)                                     # Final B: cose el compás que faltaba en el libreto
        K(c, "armL", "rx", [(0, 0), (0.18, 62, "Back.Out"), (0.9, 60), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.18, m*0.5), (0.9, m*0.5), (1, 0)])
        K(c, lg, "rx", [(0, 0), (0.18, 72), (0.9, 70), (1, 0)]); K(c, lg, "rz", [(0, 0), (0.18, -lk*m*0.55), (0.9, -lk*m*0.55), (1, 0)]); O(c, lg, "rx", 8, 6, 0.0, desde=0.25, hasta=0.88); O(c, lg, "rz", 5, 6, 0.25, desde=0.25, hasta=0.88)
        K(c, "head", "rx", [(0, 0), (0.18, -20), (0.88, -18), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.18, -7), (0.88, -6), (1, 0)]); O(c, "head", "ry", 3, 2, 0.1, desde=0.25, hasta=0.85)
        c = cl("leer_la_nota", 5.6)                                        # Final B: «Si lees esto: termina bien. Con cariño. — B.»
        for g, k in (("armL", -1), ("armR", 1)): K(c, g, "rx", [(0, 0), (0.2, 74, "Back.Out"), (0.85, 72), (1, 0)]); K(c, g, "rz", [(0, 0), (0.2, -k*m*0.45), (0.85, -k*m*0.45), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.2, -14), (0.55, -12), (0.7, 6, "Back.Out"), (0.88, 4), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.2, -4), (0.88, -2), (1, 0)]); O(c, "body", "rz", 1.5, 1, 0.1, desde=0.6, hasta=0.9)
    # =================================================================================== DOÑA TARABITA
    if nombre == "tarabita":
        c = cl("llamar_a_montar", 3.0)                                     # «¡Móntate, mija, que el cable aguanta!»
        K(c, "armL", "rx", [(0, 0), (0.18, 112, "Back.Out"), (0.88, 108), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.18, -34), (0.88, -30), (1, 0)]); O(c, "armL", "rx", 22, 3, 0.0, desde=0.22, hasta=0.85)
        K(c, "body", "rx", [(0, 0), (0.2, -7), (0.88, -6), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.2, 4), (0.88, 3), (1, 0)]); O(c, "head", "rz", 4, 3, 0.0, desde=0.22, hasta=0.85)
        K(c, "crit2", "rx", [(0, 0), (1, 360)], "Linear"); K(c, "crit1", "rz", [(0, 0), (1, -540)], "Linear")
        c = cl("escuchar_el_cable", 4.0)                                   # «Del otro lado se oye algo.»
        K(c, "armL", "rz", [(0, 0), (0.22, -112, "Back.Out"), (0.82, -108), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.22, 28), (0.82, 26), (1, 0)])
        K(c, "head", "rz", [(0, 0), (0.22, 16), (0.82, 16), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.22, -12), (0.82, -12), (1, 0)]); K(c, "body", "rz", [(0, 0), (0.22, 5), (0.82, 5), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.22, -4), (0.82, -4), (1, 0)])
        O(c, "tail2", "rx", 2, 2, 0.0); K(c, "crit1", "rz", [(0, 0), (0.3, -60), (1, -90)], "Linear")
        c = cl("presentar_cabina", 3.4)                                    # «Vean pues.»
        K(c, "armL", "rx", [(0, 0), (0.22, 60, "Back.Out"), (0.85, 58), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.22, -66), (0.85, -62), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.22, 5), (0.85, 4), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.22, 22), (0.85, 20), (1, 0)]); K(c, "body", "ry", [(0, 0), (0.25, 10), (0.85, 9), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.25, 3), (0.85, 3), (1, 0)])
        c = cl("frenar_cabina", 2.8)                                       # la cabina llega a la plaza: frena la manivela
        K(c, "armR", "rx", [(0, 0), (0.25, -26, "Quad.Out"), (0.75, -20), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.25, 8, "Quad.Out"), (0.8, 6), (1, 0)]); K(c, "legL", "rx", [(0, 0), (0.25, 10), (0.8, 8), (1, 0)]); K(c, "legR", "rx", [(0, 0), (0.25, -8), (0.8, -6), (1, 0)])
        K(c, "crit2", "rx", [(0, 0), (0.5, 200, "Quad.Out"), (1, 260)]); K(c, "crit1", "rz", [(0, 0), (0.5, -300, "Quad.Out"), (1, -380)]); K(c, "head", "rx", [(0, 0), (0.25, 5), (0.8, 3), (1, 0)])
    # =================================================================================== CAPITANA DIAPASÓN
    if nombre == "diapason":
        c = cl("pie_en_la_proa", 5.0, True)                                # C10: de pie en la proa, una bota sobre la borda
        K(c, "legR", "rx", [(0, 64), (1, 64)]); K(c, "legR", "rz", [(0, 4), (1, 4)]); K(c, "body", "rx", [(0, -9), (1, -9)]); O(c, "body", "rx", 1.2, 1, 0.0); O(c, "body", "rz", 1.5, 1, 0.3)
        K(c, "armL", "rx", [(0, 52), (1, 52)]); K(c, "armL", "rz", [(0, -8), (1, -8)]); K(c, "head", "rx", [(0, 6), (1, 6)]); O(c, "head", "ry", 5, 1, 0.1); O(c, "tail", "rx", 2.5, 2, 0.0); O(c, "hair", "rx", 4, 2, 0.1)
        K(c, "armR", "rx", [(0, 18), (1, 18)]); O(c, "armR", "rx", 2, 1, 0.2)
        c = cl("golpear_la_bota", 3.6)                                     # el diapasón contra la bota y luego a la oreja
        K(c, "legR", "rx", [(0, 0), (0.2, 62, "Quad.Out"), (0.7, 62), (0.85, 30), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.2, -8), (0.7, -6), (1, 0)])
        K(c, "armR", "rx", [(0, 0), (0.18, 52), (0.26, 20, "Quad.In"), (0.33, 52), (0.4, 20, "Quad.In"), (0.5, 40), (0.68, 140, "Quad.Out"), (0.88, 138), (1, 0)])
        K(c, "armR", "rz", [(0, 0), (0.5, 4), (0.7, 32), (0.88, 30), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.55, 0), (0.72, -12), (0.88, -12), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.2, -6), (0.5, -4), (0.7, 0), (1, 0)])
        O(c, "armR", "rx", 1.5, 14, 0.0, desde=0.7, hasta=0.88)
        c = cl("afinar_el_mar", 4.0)                                       # «¡La mar también tiene su La!»: tiende el diapasón al mar y vibra
        K(c, "armR", "rx", [(0, 0), (0.28, 108, "Back.Out"), (0.88, 100), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.28, 8), (0.88, 8), (1, 0)]); O(c, "armR", "rx", 3, 12, 0.0, desde=0.35, hasta=0.85)
        K(c, "body", "rx", [(0, 0), (0.28, -9), (0.88, -8), (1, 0)]); K(c, "legL", "rx", [(0, 0), (0.28, -8), (0.88, -8), (1, 0)]); K(c, "legR", "rx", [(0, 0), (0.28, 12), (0.88, 12), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.28, 6), (0.88, 5), (1, 0)])
        K(c, "armL", "rz", [(0, 0), (0.28, -26), (0.88, -24), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.28, 14), (0.88, 12), (1, 0)]); O(c, "tail", "rx", 4, 3, 0.0)
        c = cl("decir_con_pena", 4.4)                                      # «Era un buen hombre. Solo tenía miedo… De que se acabara.»
        K(c, "head", "rx", [(0, 0), (0.22, -16), (0.62, -14), (0.74, 4, "Back.Out"), (0.9, 2), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.22, -5), (0.7, -4), (1, 0)]); K(c, "body", "py", [(0.2, 0), (0.3, -0.06*s), (0.7, -0.05*s), (1, 0)])
        K(c, "armL", "rx", [(0, 0), (0.25, 20), (0.8, 18), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.25, 6), (0.8, 6), (1, 0)]); K(c, "armR", "rx", [(0, 0), (0.25, 10), (0.8, 10), (1, 0)]); K(c, "head", "ry", [(0.62, 0), (0.74, 14), (0.9, 10), (1, 0)])
        c = cl("quedarse_mirando_el_mar", 7.0, True)                       # de espaldas / de perfil, quieta, con el viento
        K(c, "armL", "rz", [(0, -16), (1, -16)]); K(c, "armL", "rx", [(0, 28), (1, 28)]); K(c, "armR", "rx", [(0, 12), (1, 12)])
        O(c, "head", "ry", 5, 1, 0.0); O(c, "head", "rx", 2, 1, 0.3, base=-3); O(c, "body", "rz", 1.6, 1, 0.1); O(c, "body", "py", 0.03*s, 1, 0.0); O(c, "tail", "rx", 2.5, 2, 0.0); O(c, "tail2", "rz", 3, 1, 0.2); O(c, "hair", "rz", 4, 1, 0.3)
    # =================================================================================== MARUJA CANTERA
    if nombre == "cantera":
        c = cl("toques_tac", 3.8)                                          # «tac, tac-tac, tac»: habla en toques
        golpes = [0.12, 0.38, 0.52, 0.8]; ks = [(0, 0)]
        for g_ in golpes: ks += [(g_ - 0.07, 66, "Quad.Out"), (g_, 8, "Quad.In"), (g_ + 0.05, 14)]
        ks.append((1, 0)); K(c, "armR", "rx", ks)
        bk = [(0, 0)]; hk = [(0, 0)]; pk = [(0, 0)]
        for g_ in golpes: bk += [(g_ - 0.07, 2), (g_, -6), (g_ + 0.06, -1)]; hk += [(g_ - 0.06, 3), (g_, -9), (g_ + 0.07, -2)]; pk += [(g_ - 0.03, 0), (g_, -0.07*s), (g_ + 0.06, 0)]
        K(c, "body", "rx", bk + [(1, 0)]); K(c, "head", "rx", hk + [(1, 0)]); K(c, "body", "py", pk + [(1, 0)]); K(c, "armL", "rx", [(0, 0), (0.1, 14), (0.9, 14), (1, 0)])
        c = cl("golpe_unico", 3.4)                                         # C16: un solo golpe a la roca; cae el fieltro
        K(c, "armR", "rx", [(0, 0), (0.14, 60), (0.42, 168, "Back.Out"), (0.56, 170), (0.64, 6, "Quad.In"), (0.74, 22), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.42, 6), (0.56, 6), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.42, 80), (0.56, 80), (0.66, 20), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.42, 12, "Quad.Out"), (0.56, 12), (0.64, -16, "Quad.In"), (0.8, -6), (1, 0)]); K(c, "body", "py", [(0.56, 0), (0.64, -0.14*s), (0.78, 0), (1, 0)])
        K(c, "legL", "rx", [(0.4, 0), (0.64, 14), (1, 0)]); K(c, "legR", "rx", [(0.4, 0), (0.64, -10), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.42, 8), (0.56, 8), (0.64, -12), (1, 0)])
        c = cl("invitar_a_bajar", 3.4)                                     # C14: señala la escalera de la trampilla con la lámpara
        K(c, "armL", "rx", [(0, 0), (0.22, 58, "Back.Out"), (0.85, 56), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.22, -10), (0.85, -10), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.22, -18), (0.85, -16), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.22, -9), (0.85, -8), (1, 0)]); K(c, "crit1", "rx", [(0, 0), (0.25, -22), (0.85, -20), (1, 0)]); K(c, "armR", "rx", [(0, 0), (0.25, 10), (0.85, 10), (1, 0)])
        K(c, "head", "ry", [(0.5, 0), (0.62, 14), (0.78, 0)])
    # =================================================================================== ANÍBAL BARLOVENTO
    if nombre == "barlovento":
        c = cl("hoy_sopla_del_sur", 4.6)                                   # «Hoy sopla del Sur.»: prueba el viento con la mano
        K(c, "armL", "rx", [(0, 0), (0.25, 150, "Back.Out"), (0.85, 146), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.25, -24), (0.85, -22), (1, 0)]); O(c, "armL", "rz", 5, 2, 0.0, desde=0.3, hasta=0.85)
        K(c, "head", "ry", [(0, 0), (0.25, 22), (0.85, 20), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.25, 10), (0.85, 8), (1, 0)]); K(c, "body", "rz", [(0, 0), (0.3, 4), (0.85, 4), (1, 0)])
        for i, g in enumerate(("tail", "tail2", "hair", "bug1")): O(c, g, "ry", 16 + 3*i, 2, 0.1*i, desde=0.2, hasta=0.9); O(c, g, "rx", 12 + 2*i, 3, 0.1*i + 0.2, desde=0.2, hasta=0.9)
        c = cl("entregar_la_bufanda", 6.4)                                 # el hilo: se quita la bufanda y la entrega (atrezo transferir:bufanda_hilo)
        for g, k in (("armL", -1), ("armR", 1)): K(c, g, "rx", [(0, 0), (0.2, 128, "Back.Out"), (0.42, 150), (0.62, 84, "Quad.Out"), (0.88, 80), (1, 0)]); K(c, g, "rz", [(0, 0), (0.2, -k*14), (0.42, -k*20), (0.62, -k*12), (0.88, -k*12), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.2, -8), (0.45, -10), (0.62, -14), (0.88, -12), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.45, -2), (0.62, -10), (0.88, -9), (1, 0)])
        for i, g in enumerate(("tail", "tail2", "hair", "bug1")): O(c, g, "ry", 14 + 3*i, 2, 0.1*i, desde=0.4, hasta=1.0); K(c, g, "rx", [(0, 0), (0.45, 0), (0.7, -22 - 4*i), (1, -12)])
    # =================================================================================== PINTA
    if nombre == "pinta":
        def aleteo(c, a, ciclos, d0, d1, base=0): O(c, "wingL", "rz", a, ciclos, 0.0, base=base, desde=d0, hasta=d1); O(c, "wingR", "rz", -a, ciclos, 0.0, base=-base, desde=d0, hasta=d1)
        c = cl("posarse_en_la_mano", 2.6, False, siguiente="sentado")      # C01: se posa en la mano de Lucero
        K(c, "body", "py", [(0, 0), (0.35, -0.1), (0.75, -0.78, "Quad.Out"), (0.88, -0.72), (1, -0.74)]); aleteo(c, 24, 20, 0.0, 0.75, base=12)
        K(c, "wingL", "rz", [(0.75, 12), (0.95, 3)]); K(c, "wingR", "rz", [(0.75, -12), (0.95, -3)]); K(c, "legL", "rx", [(0.6, 0), (0.85, -10), (1, -8)]); K(c, "legR", "rx", [(0.6, 0), (0.85, -10), (1, -8)])
        K(c, "armL", "rx", [(0, 0), (0.5, 18), (0.9, -6), (1, 0)]); K(c, "armR", "rx", [(0, 0), (0.5, 18), (0.9, -6), (1, 0)]); K(c, "head", "rz", [(0.8, 0), (0.9, 8), (1, 0)])
        c = cl("esconderse_en_el_afro", 2.4, False, mantener=True)         # C07: se esconde en el afro de Lucero
        K(c, "body", "py", [(0, 0), (0.4, -0.1), (0.8, -0.55, "Quad.In"), (1, -0.55)]); K(c, "body", "rx", [(0, 0), (0.7, 24), (1, 24)]); aleteo(c, 24, 18, 0.0, 0.5, base=10)
        K(c, "wingL", "rz", [(0.5, 10), (0.85, -4), (1, -4)]); K(c, "wingR", "rz", [(0.5, -10), (0.85, 4), (1, 4)]); K(c, "armL", "rx", [(0, 0), (0.8, -34), (1, -34)]); K(c, "armR", "rx", [(0, 0), (0.8, -34), (1, -34)]); K(c, "head", "rx", [(0, 0), (0.8, -18), (1, -18)])
        c = cl("apagarse", 4.4, False, mantener=True)                      # C13: se apaga (gris): cae, las alas se aflojan
        K(c, "body", "py", [(0, 0), (0.3, 0.08), (0.7, -0.6, "Quad.In"), (1, -0.62)]); K(c, "body", "rx", [(0, 0), (0.7, 18), (1, 20)]); K(c, "head", "rx", [(0, 0), (0.7, -28), (1, -30)])
        aleteo(c, 14, 10, 0.0, 0.5, base=6); aleteo(c, 4, 4, 0.5, 0.75, base=2); K(c, "wingL", "rz", [(0.75, 2), (1, -10)]); K(c, "wingR", "rz", [(0.75, -2), (1, 10)])
        K(c, "armL", "rx", [(0, 0), (0.7, -40), (1, -44)]); K(c, "armR", "rx", [(0, 0), (0.7, -40), (1, -44)])
        c = cl("zumbido_que_se_apaga", 6.0, False)                         # el zumbido cada vez más bajo: temblor que se apaga
        O(c, "body", "py", 0.07, 12, 0.0, desde=0.0, hasta=0.4); O(c, "body", "py", 0.03, 8, 0.0, desde=0.4, hasta=0.8); K(c, "body", "py", [(0.8, 0), (1, -0.5)])
        aleteo(c, 18, 36, 0.0, 0.4, base=8); aleteo(c, 8, 16, 0.4, 0.8, base=4); K(c, "wingL", "rz", [(0.8, 4), (1, -6)]); K(c, "wingR", "rz", [(0.8, -4), (1, 6)]); K(c, "head", "rx", [(0.4, 0), (1, -26)])
        c = cl("zumbar_a_ritmo", 3.2, False)                               # C16: zumba a pulso (4 golpes) junto a Lucero
        pb = [(0, 0)]; wk = [(0, 0)]
        for b in (0.1, 0.35, 0.6, 0.85): pb += [(b, 0.28, "Quad.Out"), (b + 0.12, 0, "Quad.In")]; wk += [(b, 26), (b + 0.12, 4)]
        K(c, "body", "py", pb + [(1, 0)]); K(c, "wingL", "rz", wk + [(1, 0)]); K(c, "wingR", "rz", [(t, -v) for t, v in wk] + [(1, 0)]); K(c, "head", "rz", [(0, 0), (0.25, 6), (0.5, -6), (0.75, 6), (1, 0)])
        K(c, "armL", "rx", [(0, 0), (0.1, 16), (0.35, -6), (0.6, 16), (0.85, -6), (1, 0)]); K(c, "armR", "rx", [(0, 0), (0.1, -6), (0.35, 16), (0.6, -6), (0.85, 16), (1, 0)])
        c = cl("volver_a_brillar", 3.2, False)                             # C16: recupera el color; sube y aletea otra vez
        K(c, "body", "py", [(0, -0.6), (0.3, 0.32, "Back.Out"), (0.55, 0.06), (1, 0)]); K(c, "body", "rx", [(0, 18), (0.3, -8), (0.6, 0), (1, 0)]); K(c, "head", "rx", [(0, -28), (0.3, 8), (0.6, 0), (1, 0)])
        K(c, "armL", "rx", [(0, -40), (0.3, 24), (0.6, 8), (1, 0)]); K(c, "armR", "rx", [(0, -40), (0.3, 24), (0.6, 8), (1, 0)]); aleteo(c, 22, 22, 0.1, 0.8, base=8); K(c, "wingL", "rz", [(0, -10), (0.1, 6)]); K(c, "wingR", "rz", [(0, 10), (0.1, -6)])
        c = cl("asustarse", 1.8, False)                                    # un respingo: antenas tiesas, alas abiertas
        K(c, "body", "py", [(0, 0), (0.12, 0.45, "Quad.Out"), (0.5, 0.2), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.12, -12), (0.6, -4), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.12, 40), (0.7, 30), (1, 0)]); K(c, "armR", "rx", [(0, 0), (0.12, 40), (0.7, 30), (1, 0)])
        aleteo(c, 28, 24, 0.05, 0.85, base=22); K(c, "head", "rz", [(0, 0), (0.12, -10), (0.3, 8), (0.55, -5), (1, 0)])
        c = cl("aplaudir_con_alas", 2.0, True)                             # el aplauso final: las alas se cierran de golpe una y otra vez
        O(c, "wingL", "rz", 18, 5, 0.0, base=16); O(c, "wingR", "rz", -18, 5, 0.0, base=-16); O(c, "body", "py", 0.08, 5, 0.1); O(c, "armL", "rx", 8, 5, 0.0); O(c, "armR", "rx", 8, 5, 0.5)

def lucero(clip, K, C):
    """Clips de historia de Lucero (pack de la novia: clip(n, dur_seg, bucle, capa); c.osc para bucles, osc_v para ventanas)."""
    import math as _m
    m = _meet_lucero()
    def Kx(c, g, ch, p): K(c, g, ch, p)
    # --- sentada en el borde de la fuente (C01): la pose de sentarse + mano en el afro
    c = clip("sentada_en_la_fuente", 6.0, True, "accion")
    K(c, "body", "py", [(0, -0.98), (1, -0.98)]); K(c, "legL", "rx", [(0, 88), (1, 88)]); K(c, "legR", "rx", [(0, 88), (1, 88)]); K(c, "armL", "rx", [(0, 30), (1, 30)]); K(c, "armL", "rz", [(0, -6), (1, -6)])
    K(c, "armR", "rx", [(0, 150), (1, 150)]); K(c, "armR", "rz", [(0, 10), (1, 10)]); c.osc("armR", "rz", 6, 2, 0.0); c.osc("head", "ry", 8, 1, 0.1); c.osc("head", "rz", 3, 1, 0.3); c.osc("body", "py", 0.02, 1, 0.0); c.osc("hair", "rz", 2, 1, 0.3)
    c = clip("levantarse_y_senalar", 4.2, False, "accion")                  # «Mira. Las mariquitas se mueven.» — se levanta y señala; «Vamos.»
    K(c, "body", "py", [(0, -0.98), (0.12, -1.02), (0.4, 0.05, "Quad.Out"), (0.5, 0), (1, 0)]); K(c, "legL", "rx", [(0, 88), (0.12, 92), (0.4, 6, "Quad.Out"), (0.5, 0), (1, 0)]); K(c, "legR", "rx", [(0, 88), (0.12, 92), (0.4, 6, "Quad.Out"), (0.5, 0), (1, 0)])
    K(c, "body", "rx", [(0, 0), (0.2, -12), (0.42, 2), (0.6, -4), (0.88, -3), (1, 0)]); K(c, "armL", "rx", [(0, 30), (0.2, 50), (0.45, -4), (0.6, 8), (1, 0)]); K(c, "armL", "rz", [(0, -6), (0.5, 0), (1, 0)])
    K(c, "armR", "rx", [(0, 150), (0.3, 120), (0.45, 40), (0.6, 92, "Back.Out"), (0.9, 90), (1, 0)]); K(c, "armR", "rz", [(0, 10), (0.6, 8), (0.9, 8), (1, 0)])
    K(c, "head", "ry", [(0.45, 0), (0.62, -14), (0.9, -12), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.6, 4), (0.9, 3), (1, 0)]); K(c, "legL", "rx", [(0.86, 0), (0.94, 14), (1, 0)])
    c = clip("asombro", 3.8, False, "accion")                               # ante el Gran Teclado: se echa atrás, manos al pecho
    K(c, "head", "rx", [(0, 0), (0.2, 16, "Back.Out"), (0.8, 14), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.2, 4), (0.8, 3), (1, 0)]); K(c, "body", "py", [(0.1, 0), (0.2, 0.05), (0.4, 0), (1, 0)])
    for g, s in (("armL", -1), ("armR", 1)): K(c, g, "rx", [(0, 0), (0.22, 56, "Back.Out"), (0.8, 54), (1, 0)]); K(c, g, "rz", [(0, 0), (0.22, 24*s), (0.8, 22*s), (1, 0)])
    c.osc("hair", "rz", 2, 1, 0.2)
    c = clip("llamar_a_la_linea", 3.6, False, "accion")                     # «Otra vez. Tú pones el compás, yo la nota.»
    K(c, "armR", "rx", [(0, 0), (0.2, 82, "Back.Out"), (0.9, 80), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.2, 8), (0.9, 8), (1, 0)]); osc_v(c, "armR", "rx", 14, 4, 0.0, desde=0.25, hasta=0.85)
    K(c, "body", "rx", [(0, 0), (0.2, -5), (0.9, -4), (1, 0)]); osc_v(c, "body", "py", 0.04, 4, 0.0, desde=0.25, hasta=0.85); K(c, "head", "rz", [(0, 0), (0.25, 7), (0.9, 6), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.3, 18), (0.9, 16), (1, 0)])
    c = clip("leer_cartel", 4.6, False, "accion")                           # «Eso ya estaba escrito.»
    K(c, "head", "rx", [(0, 0), (0.2, 12, "Back.Out"), (0.6, 10), (0.75, -6), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.3, 6), (0.6, 5), (1, 0)]); K(c, "armR", "rx", [(0, 0), (0.25, 118, "Back.Out"), (0.8, 114), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.25, -10), (0.8, -10), (1, 0)])
    K(c, "head", "ry", [(0.62, 0), (0.7, 10), (0.78, -10), (0.86, 6), (0.95, 0)]); K(c, "body", "rx", [(0, 0), (0.25, 2), (0.8, 2), (1, 0)])
    c = clip("mirar_al_suelo", 5.0, False, "accion")                        # C12: cabizbaja, manos juntas delante
    K(c, "head", "rx", [(0, 0), (0.25, -26, "Quad.Out"), (0.85, -24), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.25, -6), (0.85, -5), (1, 0)])
    for g, s in (("armL", -1), ("armR", 1)): K(c, g, "rx", [(0, 0), (0.25, 26), (0.85, 24), (1, 0)]); K(c, g, "rz", [(0, 0), (0.25, -14*s), (0.85, -13*s), (1, 0)])
    K(c, "body", "py", [(0.25, 0), (0.4, -0.03), (0.85, -0.03), (1, 0)]); c.osc("hair", "rz", 1.2, 1, 0.2)
    c = clip("preguntar", 3.2, False, "accion")                             # «¿De qué?» — manos abiertas
    for g, s in (("armL", -1), ("armR", 1)): K(c, g, "rx", [(0, 0), (0.22, 52, "Back.Out"), (0.85, 50), (1, 0)]); K(c, g, "rz", [(0, 0), (0.22, 26*s), (0.85, 24*s), (1, 0)])
    K(c, "head", "rz", [(0, 0), (0.22, 14), (0.85, 13), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.22, 4), (0.85, 3), (1, 0)]); K(c, "body", "py", [(0.15, 0), (0.22, 0.04), (0.4, 0)])
    c = clip("entender_toques", 3.6, False, "accion")                       # asiente al ritmo de «tac, tac-tac, tac»
    hk = [(0, 0)]
    for g_ in (0.14, 0.4, 0.54, 0.82): hk += [(g_ - 0.05, 4), (g_, -12), (g_ + 0.06, 0)]
    K(c, "head", "rx", hk + [(1, 0)]); K(c, "head", "ry", [(0, 0), (0.12, 14), (0.9, 14), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.12, -3), (0.9, -3), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.15, 28), (0.9, 26), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.15, 10), (0.9, 10), (1, 0)])
    c = clip("intentar_cantar", 4.6, False, "accion")                       # C16: abre la boca… y nada
    K(c, "armR", "rx", [(0, 0), (0.2, 100, "Back.Out"), (0.7, 98), (0.88, 30), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.2, -12), (0.7, -12), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.25, 12, "Back.Out"), (0.62, 10), (0.8, -18, "Quad.In"), (0.9, -14), (1, 0)]); K(c, "body", "py", [(0.15, 0), (0.45, 0.06), (0.62, 0.05), (0.8, -0.05), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.45, 3), (0.62, 3), (0.8, -6), (1, 0)])
    K(c, "armL", "rx", [(0, 0), (0.3, 16), (0.7, 14), (1, 0)]); osc_v(c, "body", "py", 0.02, 4, 0.0, desde=0.5, hasta=0.65)
    c = clip("cantar_sigue", 4.4, False, "accion")                          # «Sigue.»: primero bajito, luego su voz
    for g, s in (("armL", -1), ("armR", 1)): K(c, g, "rz", [(0, 0), (0.3, 18*s), (0.55, 52*s, "Back.Out"), (0.9, 48*s), (1, 0)]); K(c, g, "rx", [(0, 40), (0.3, 70), (0.55, 20), (0.9, 18), (1, 0)])
    K(c, "head", "rx", [(0, 0), (0.3, 4), (0.55, 14, "Back.Out"), (0.9, 12), (1, 0)]); K(c, "body", "py", [(0, 0), (0.3, 0.02), (0.55, 0.1), (0.9, 0.06), (1, 0)]); K(c, "body", "rx", [(0.5, 0), (0.6, 4), (0.9, 3), (1, 0)]); osc_v(c, "hair", "rz", 3, 2, 0.1, desde=0.5, hasta=0.95)
    c = clip("cantar_la_ultima_nota", 8.0, True, "accion")                  # C19: la nota larga: brazos abiertos, cabeza arriba, respira con ella
    for g, s in (("armL", -1), ("armR", 1)): K(c, g, "rz", [(0, 54*s), (1, 54*s)]); K(c, g, "rx", [(0, 20), (1, 20)]); c.osc(g, "rz", 4, 1, 0.1 if s > 0 else 0.15)
    K(c, "head", "rx", [(0, 13), (1, 13)]); c.osc("head", "rz", 3, 1, 0.1); c.osc("body", "py", 0.07, 1, 0.0, base=0.06); K(c, "body", "rx", [(0, 3), (1, 3)]); c.osc("hair", "rz", 3, 2, 0.1); c.osc("hair", "py", 0.05, 2, 0.0)
    c = clip("terminar_la_nota", 4.6, False, "accion")                      # la nota se acaba: los brazos bajan despacio, cabeza abajo
    for g, s in (("armL", -1), ("armR", 1)): K(c, g, "rz", [(0, 54*s), (0.55, 20*s, "Quad.InOut"), (1, 0)]); K(c, g, "rx", [(0, 20), (0.55, 10), (1, 0)])
    K(c, "head", "rx", [(0, 13), (0.55, 0), (0.8, -12), (1, 0)]); K(c, "body", "py", [(0, 0.06), (0.55, 0), (0.7, -0.05), (1, 0)]); K(c, "body", "rx", [(0, 3), (0.6, -3), (1, 0)])
    c = clip("quieta_en_el_silencio", 4.6, True, "accion")                  # los 4 s de silencio de verdad: casi inmóvil
    K(c, "head", "rx", [(0, -6), (1, -6)]); c.osc("body", "py", 0.012, 1, 0.0); c.osc("hair", "rz", 0.6, 1, 0.0); K(c, "armL", "rx", [(0, 4), (1, 4)]); K(c, "armR", "rx", [(0, 4), (1, 4)])
    c = clip("recibir_la_batuta", 4.0, False, "accion")                     # C20: recibe la batuta en blanco con las dos manos
    for g, s in (("armL", -1), ("armR", 1)): K(c, g, "rx", [(0, 0), (0.25, 72, "Back.Out"), (0.55, 70), (0.78, 108, "Quad.InOut"), (0.92, 106), (1, 0)]); K(c, g, "rz", [(0, 0), (0.25, 4*s), (0.55, -s*m*0.55), (0.78, -s*m*0.35), (1, 0)])
    K(c, "body", "rx", [(0, 0), (0.25, -9), (0.55, -8), (0.8, -3), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.25, -10), (0.55, -10), (0.8, -4), (1, 0)])
    c = clip("ofrecer_la_mano", 3.4, False, "accion")                       # C01: tiende la mano para que Pinta se pose
    K(c, "armR", "rx", [(0, 0), (0.25, 80, "Back.Out"), (0.85, 78), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.25, 8), (0.85, 8), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.25, -12), (0.85, -10), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.25, -12), (0.85, -12), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.25, -4), (0.85, -3), (1, 0)])
    c = clip("cubrir_a_pinta", 2.8, False, "accion")                        # C07: protege a Pinta que se esconde en su afro
    K(c, "armR", "rx", [(0, 0), (0.22, 160, "Back.Out"), (0.8, 158), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.22, -14), (0.8, -14), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.22, -4), (0.8, -3), (1, 0)]); K(c, "body", "py", [(0, 0), (0.22, -0.1), (0.8, -0.08), (1, 0)])
    K(c, "armL", "rx", [(0, 0), (0.25, 22), (0.8, 20), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.22, -8), (0.8, -6), (1, 0)]); K(c, "head", "ry", [(0.3, 0), (0.5, 22), (0.75, 22), (1, 0)])
    for g, s in (("armL", -1), ("armR", 1)): pass
    # --- genéricos (misma idea que los de los mentores, a escala de Lucero)
    c = clip("aplaudir", 2.0, True, "accion")
    c.osc("armL", "rz", m*0.4, 4, 0.0, base=m*0.62); c.osc("armR", "rz", -m*0.4, 4, 0.0, base=-m*0.62)
    K(c, "armL", "rx", [(0, 70), (1, 70)]); K(c, "armR", "rx", [(0, 70), (1, 70)]); c.osc("body", "py", 0.05, 4, 0.0); c.osc("head", "rx", 3, 4, 0.1); c.osc("hair", "rz", 2, 4, 0.2)
    c = clip("mirar_al_cielo", 4.6, False, "accion")
    K(c, "head", "rx", [(0, 0), (0.25, 26, "Back.Out"), (0.85, 24), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.25, 5), (0.85, 4), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.28, 118, "Quad.Out"), (0.85, 116), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.28, 10), (0.85, 10), (1, 0)])
    osc_v(c, "head", "ry", 5, 1, 0.1, desde=0.3, hasta=0.85); c.osc("hair", "rz", 2, 1, 0.2)
    c = clip("bajar_la_cabeza", 3.4, False, "accion")
    K(c, "head", "rx", [(0, 0), (0.3, -28, "Quad.Out"), (0.85, -26), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.3, -8), (0.85, -7), (1, 0)])
    for g, s in (("armL", -1), ("armR", 1)): K(c, g, "rx", [(0, 0), (0.3, 8), (0.85, 8), (1, 0)]); K(c, g, "rz", [(0, 0), (0.3, -s*3), (0.85, -s*3), (1, 0)])
    c = clip("escuchar_atento", 4.0, True, "accion")
    c.osc("head", "rz", 6, 1, 0.0, base=5); c.osc("head", "ry", 5, 1, 0.25); c.osc("body", "py", 0.03, 1, 0.0); c.osc("hair", "rz", 1.5, 1, 0.3)

def _meet_lucero():
    return 22.0         # brazo corto y hombros estrechos: ~28° hacia dentro juntan las manos delante
