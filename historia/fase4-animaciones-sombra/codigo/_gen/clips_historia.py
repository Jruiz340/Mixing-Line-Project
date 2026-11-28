# FASE 4 · clips de historia de Sordina, los Mudos y Batuta (se suman a los de la Fase 2).  Duraciones en SEGUNDOS REALES (ya compensan el tempo T).
# Convenciones (verificadas con renders): +rx en brazos/piernas = adelante; -rx en body/head = inclinarse/bajar la cabeza al frente;
# armR +rz = hacia fuera/arriba (armL -rz); rotaciones cruzando el pecho: armL +rz, armR -rz.
import math

NUEVOS = {
    "sordina": ["mirar_reloj", "bajar_telon_a_medias", "bajar_telon_despacio", "sonreir_al_silencio", "manos_en_la_cabeza", "mirar_a_lucero", "acercar_dedo",
                "quedate", "pedir_perdon", "alejarse_lento", "girar_hacia_la_plaza", "idle_vigilante", "caer_la_capa", "apagar_dudando", "para_que_terminar",
                "sentir_el_final", "soltar_apagavelas", "inclinar_cono", "sentarse_en_la_butaca", "sentado_escuchando", "llorar_pausa", "tomar_la_batuta", "dirigir_silencio"],
    "batuta": ["dirigir_acorde_final", "acorde_sostenido", "corte_de_golpe", "no_se_apaga", "dar_la_entrada", "silencio_de_corchea", "abrir_los_ojos", "agradecer",
               "entregar_batuta", "decir_sabio", "mirar_al_cielo", "mirar_a_la_linea", "tender_la_batuta", "observar_silencio", "aplaudir"],
    "batuta_dormida": ["latido_dorado"],
    "raso": ["arrastrar_trapo", "mirar_curioso", "idle_vigilar", "estremecerse", "deshacerse_en_pelusa"],
    "plomo": ["arrastrar_trapo", "mirar_curioso", "idle_vigilar", "estremecerse", "deshacerse_en_pelusa", "aplastar_paso", "cansarse"],
    "polilla": ["arrastrar_trapo", "mirar_curioso", "idle_vigilar", "estremecerse", "deshacerse_en_pelusa", "volar_en_circulo", "aletear_fuerte"],
}
ALIAS = {
    "sordina": {"telon": "bajar_telon_a_medias", "perdon": "pedir_perdon", "dedo": "acercar_dedo", "llorar": "llorar_pausa", "sentarse_butaca": "sentarse_en_la_butaca",
                "reloj": "mirar_reloj", "capa": "caer_la_capa", "apagavelas": "apagar_dudando", "reverencia": "inclinar_cono"},
    "batuta": {"entrada": "dar_la_entrada", "silencio_corchea": "silencio_de_corchea", "gracias": "agradecer", "ovacion": "aplaudir", "despertar_directora": "abrir_los_ojos",
               "dirigir_final": "dirigir_acorde_final", "ofrecer": "entregar_batuta"},
    "batuta_dormida": {"respirar": "latido_dorado"},
    "raso": {"pelusa": "deshacerse_en_pelusa", "deshacer": "deshacerse_en_pelusa", "irse": "deshacerse_en_pelusa", "asustarse": "estremecerse"},
    "plomo": {"pelusa": "deshacerse_en_pelusa", "deshacer": "deshacerse_en_pelusa", "irse": "deshacerse_en_pelusa", "asustarse": "estremecerse", "pisar": "aplastar_paso"},
    "polilla": {"pelusa": "deshacerse_en_pelusa", "deshacer": "deshacerse_en_pelusa", "irse": "deshacerse_en_pelusa", "asustarse": "estremecerse", "revolotear": "volar_en_circulo"},
}

def agregar(nombre, sp, G, C, clip, K, O, s, brazos, baston):
    T = G["T"]
    def cl(n, seg, bucle=False, capa="accion", **meta): return clip(n, seg/T, bucle, capa, **meta)
    L, R = "armL", "armR"
    # ===================================================================================== SORDINA
    if nombre == "sordina":
        c = cl("mirar_reloj", 3.8)                                   # C00: saca el reloj sin agujas, lo mira, cierra los ojos
        K(c, L, "rx", [(0, 0), (0.22, 52, "Quad.Out"), (0.72, 52), (0.92, 0)]); K(c, L, "rz", [(0, 0), (0.22, 36), (0.72, 36), (0.92, 0)])
        K(c, "crit1", "rx", [(0, 0), (0.26, 40, "Quad.Out"), (0.72, 40), (0.94, 0)]); O(c, "crit1", "rz", 3, 1, 0.0, desde=0.3, hasta=0.7)
        K(c, "head", "rx", [(0, 0), (0.22, -20), (0.5, -20), (0.58, -4), (0.78, -4), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.22, -6), (0.78, -6), (1, 0)])
        K(c, "body", "py", [(0, 0), (0.55, 0), (0.62, 0.12*s), (0.8, 0.12*s), (1, 0)])
        c = cl("bajar_telon_a_medias", 6.5)                           # C00: dos manos tiran de la cuerda… y se detiene
        for g, k in ((L, -1), (R, 1)):
            K(c, g, "rx", [(0, 0), (0.1, 150, "Back.Out"), (0.27, 55, "Quad.In"), (0.34, 140, "Quad.Out"), (0.5, 45, "Quad.In"), (0.58, 66, "Quad.Out"), (1, 62)])
            K(c, g, "rz", [(0, 0), (0.1, 8*k), (0.9, 6*k), (1, 6*k)]); O(c, g, "rx", 2.2, 7, 0.0 if k < 0 else 0.4, desde=0.62, hasta=1.0)
        K(c, "body", "py", [(0, 0), (0.27, -0.14*s), (0.34, 0.02), (0.5, -0.14*s), (0.6, -0.02), (1, -0.02)]); K(c, "body", "rx", [(0, 0), (0.27, -6), (0.34, 0), (0.5, -6), (0.6, 0), (1, -2)])
        K(c, "head", "rx", [(0, 0), (0.1, 10), (0.55, 10), (0.7, -8), (1, -8)]); K(c, "tail2", "rx", [(0, 0), (0.6, 0), (0.8, 12), (1, 10)])
        c = cl("bajar_telon_despacio", 8.0)                           # C11 / C15·2: manos temblorosas, muy lento; al final se queda escuchando
        for g, k in ((L, -1), (R, 1)):
            K(c, g, "rx", [(0, 0), (0.14, 158, "Sine.Out"), (0.82, 48, "Sine.InOut"), (1, 44)]); K(c, g, "rz", [(0, 0), (0.14, 8*k), (1, 6*k)])
            O(c, g, "rx", 2.6, 12, 0.0 if k < 0 else 0.3, desde=0.16, hasta=0.86)
        K(c, "body", "py", [(0, 0), (0.14, 0), (0.82, -0.4*s), (1, -0.4*s)]); K(c, "body", "rx", [(0, 0), (0.82, -5), (1, -5)])
        K(c, "head", "rx", [(0, 0), (0.14, 8), (0.5, 6), (0.82, -10), (1, -6)]); K(c, "head", "rz", [(0, 0), (0.84, 0), (0.92, 11), (1, 11)]); K(c, "tail2", "rx", [(0, 0), (0.8, 10), (1, 12)])
        c = cl("sonreir_al_silencio", 4.5)                            # C15·2: tras bajar el telón, goza el silencio (cabeza arriba, mano de fieltro al pecho)
        K(c, L, "rx", [(0, 0), (0.25, 46, "Sine.Out"), (0.85, 46), (1, 0)]); K(c, L, "rz", [(0, 0), (0.25, 30), (0.85, 30), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.3, 14), (0.85, 14), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.3, 8), (0.85, 8), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.3, 3), (0.85, 3), (1, 0)])
        O(c, "body", "py", 0.05*s, 1, 0.0); O(c, "tail2", "rx", 2, 1, 0.2)
        c = cl("manos_en_la_cabeza", 5.2)                             # C15·4: la desesperación, sin una palabra
        for g, k in ((L, -1), (R, 1)):
            K(c, g, "rx", [(0, 0), (0.25, 165, "Back.Out"), (0.85, 165), (1, 0)]); K(c, g, "rz", [(0, 0), (0.25, -14*k), (0.85, -14*k), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.3, -22), (0.85, -22), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.3, -12), (0.85, -12), (1, 0)]); K(c, "tail2", "rx", [(0, 0), (0.3, 16), (0.85, 16), (1, 0)])
        O(c, "body", "rz", 1.4, 9, 0.0, desde=0.3, hasta=0.85); O(c, "head", "rz", 2, 7, 0.2, desde=0.3, hasta=0.85)
        c = cl("mirar_a_lucero", 3.6)                                 # C13: se inclina despacio hacia ella
        K(c, "body", "rx", [(0, 0), (0.35, -22, "Sine.InOut"), (1, -22)]); K(c, "head", "rx", [(0, 0), (0.35, -28), (1, -28)]); K(c, "head", "rz", [(0, 0), (0.5, 8), (1, 8)])
        K(c, L, "rx", [(0, 0), (0.4, 16), (1, 16)]); K(c, "tail", "rx", [(0, 0), (0.35, 8), (1, 8)]); K(c, "tail2", "rx", [(0, 0), (0.35, 14), (1, 14)])
        c = cl("acercar_dedo", 7.0)                                   # C13: el disco de fieltro hacia los labios de Lucero (tiembla un poco) y se retira
        K(c, "body", "rx", [(0, -20), (0.25, -32, "Sine.InOut"), (0.78, -32), (1, -8)]); K(c, "head", "rx", [(0, -26), (0.25, -30), (0.78, -30), (1, -8)])
        K(c, L, "rx", [(0, 16), (0.28, 22), (0.52, 100, "Quad.InOut"), (0.78, 102), (0.92, 24, "Quad.InOut"), (1, 0)]); K(c, L, "rz", [(0, 0), (0.52, -4), (0.78, -4), (1, 0)])
        O(c, L, "rx", 1.6, 9, 0.0, desde=0.55, hasta=0.78); K(c, "tail", "rx", [(0, 8), (0.25, 10), (0.78, 10), (1, 0)]); K(c, "tail2", "rx", [(0, 14), (0.25, 18), (0.78, 18), (1, 0)])
        c = cl("quedate", 2.8)                                        # «Quédate.»: la mano de fieltro baja suave, dos veces
        K(c, L, "rx", [(0, 0), (0.2, 72, "Sine.Out"), (0.35, 84), (0.5, 66), (0.65, 84), (0.82, 66), (1, 0)]); K(c, L, "rz", [(0, 0), (0.2, -8), (0.85, -8), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.3, -14), (0.7, -14), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.3, -8), (0.8, -8), (1, 0)])
        c = cl("pedir_perdon", 4.6)                                   # C13: inclina el cono, manos de fieltro al pecho
        K(c, "body", "rx", [(0, 0), (0.3, -20, "Quad.Out"), (0.76, -20), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, -30), (0.76, -30), (1, 0)])
        K(c, L, "rx", [(0, 0), (0.3, 46), (0.76, 46), (1, 0)]); K(c, L, "rz", [(0, 0), (0.3, 26), (0.76, 26), (1, 0)]); K(c, R, "rz", [(0, 0), (0.3, -10), (0.76, -10), (1, 0)])
        K(c, "tail2", "rx", [(0, 0), (0.3, 16), (0.76, 16), (1, 0)]); O(c, "head", "rz", 1.6, 2, 0.0, desde=0.3, hasta=0.76)
        c = cl("alejarse_lento", 3.2, True, "accion", velocidad=1.6)  # C13: se va deslizando, mirando atrás; encima de «caminar»
        K(c, "head", "ry", [(0, 0), (0.3, 34), (0.7, 34), (1, 0)]); K(c, "head", "rx", [(0, -10), (1, -10)]); K(c, "body", "rx", [(0, -4), (1, -4)])
        K(c, "tail", "rx", [(0, 10), (1, 10)]); K(c, "tail2", "rx", [(0, 18), (1, 18)]); K(c, L, "rx", [(0, 10), (1, 10)])
        c = cl("girar_hacia_la_plaza", 5.0)                           # C07: de lejos, vuelve el cono despacio hacia la cámara
        K(c, "head", "ry", [(0, 0), (0.6, 30, "Sine.InOut"), (1, 30)]); K(c, "body", "ry", [(0, 0), (0.7, 16, "Sine.InOut"), (1, 16)]); K(c, "head", "rx", [(0, 0), (0.6, -6), (1, -6)])
        O(c, "tail2", "rx", 3, 1, 0.0); K(c, "crit1", "rx", [(0, 0), (0.7, 6), (1, 6)])
        c = cl("idle_vigilante", 7.0, True, "accion")                 # C07: figura quieta que mira hacia la plaza
        K(c, "head", "ry", [(0, 28), (1, 28)]); K(c, "head", "rx", [(0, -5), (1, -5)]); O(c, "head", "rz", 1.4, 1, 0.1); O(c, "body", "py", 0.04*s, 1, 0.0); O(c, "tail2", "rx", 2, 2, 0.0)
        c = cl("caer_la_capa", 3.2)                                   # se siente descubierto: salta, la capa se abre, se encoge
        for g, k in ((L, -1), (R, 1)):
            K(c, g, "rz", [(0, 0), (0.1, 30*k), (0.2, 82*k, "Back.Out"), (0.62, 74*k), (1, 0)]); K(c, g, "rx", [(0, 0), (0.2, -6), (0.62, -6), (1, 0)])
        K(c, "body", "py", [(0, 0), (0.1, 0.3*s, "Quad.Out"), (0.24, 0), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.1, 8), (0.3, 4), (0.65, -10), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.1, 14), (0.4, 10), (0.7, -18), (1, 0)]); K(c, "tail2", "rx", [(0, 0), (0.12, 26), (0.6, 14), (1, 0)]); K(c, "tail", "rx", [(0, 0), (0.12, 12), (1, 0)])
        c = cl("apagar_dudando", 7.0)                                 # C18: el apagavelas baja sobre la luz… y no la apaga
        K(c, R, "rx", [(0, 0), (0.12, -12, "Back.Out"), (0.4, 104, "Quad.InOut"), (0.52, 134, "Quad.In"), (0.58, 142), (0.74, 140), (0.8, 112, "Quad.Out"), (0.88, 108), (1, 0)])
        O(c, R, "rx", 3, 8, 0.0, desde=0.58, hasta=0.74); K(c, R, "rz", [(0, 0), (0.4, 4), (1, 0)])
        K(c, "body", "rx", [(0.12, -4), (0.4, -22), (0.74, -22), (0.9, -8), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.4, -26), (0.74, -26), (0.82, -12), (1, 0)])
        K(c, "head", "ry", [(0, 0), (0.8, 0), (0.86, 12), (0.92, -12), (0.97, 6), (1, 0)]); K(c, "tail2", "rx", [(0, 0), (0.4, 12), (0.8, 12), (1, 0)])
        c = cl("para_que_terminar", 3.6)                              # «¿Para qué terminar?»: la mano de fieltro abierta, hombros caídos
        K(c, L, "rx", [(0, 0), (0.25, 56, "Sine.Out"), (0.8, 56), (1, 0)]); K(c, L, "rz", [(0, 0), (0.25, -40), (0.8, -40), (1, 0)]); K(c, R, "rz", [(0, 0), (0.25, 10), (0.8, 10), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.25, -9), (0.8, -9), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.25, 12), (0.8, 12), (1, 0)]); K(c, "body", "py", [(0, 0), (0.25, -0.12*s), (0.8, -0.12*s), (1, 0)])
        c = cl("sentir_el_final", 7.0)                                # C19: «…Qué hermoso. Se acabó. Y no duele.» (cabeza arriba, se aflojan las manos)
        K(c, "head", "rx", [(0, 0), (0.25, 16, "Sine.Out"), (0.9, 16), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.3, 8), (0.9, 8), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.3, 4), (0.9, 4), (1, 0)])
        K(c, L, "rx", [(0, 0), (0.3, 30), (0.9, 30), (1, 0)]); K(c, L, "rz", [(0, 0), (0.3, 14), (0.9, 14), (1, 0)]); K(c, R, "rx", [(0, 0), (0.4, 14), (0.9, 14), (1, 0)])
        O(c, "body", "py", 0.05*s, 2, 0.0); O(c, "tail2", "rx", 2.5, 1, 0.3)
        c = cl("soltar_apagavelas", 3.6)                              # C19: abre la mano y deja ir el apagavelas (el atrezo se suelta en la escena)
        K(c, R, "rx", [(0, 0), (0.25, 12), (0.45, 6), (0.7, -4), (1, 0)]); K(c, R, "rz", [(0, 0), (0.3, 30, "Quad.Out"), (0.7, 10), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.4, -12), (0.8, -12), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.4, -12), (0.8, -12), (1, 0)]); K(c, "body", "py", [(0, 0), (0.45, -0.2*s), (1, 0)])
        c = cl("inclinar_cono", 5.0)                                  # C19: reverencia lenta ante el final
        K(c, "body", "rx", [(0, 0), (0.3, -16, "Sine.InOut"), (0.7, -16), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, -30), (0.7, -30), (1, 0)]); K(c, "tail2", "rx", [(0, 0), (0.3, 12), (0.7, 12), (1, 0)])
        K(c, R, "rz", [(0, 0), (0.3, 6), (0.7, 6), (1, 0)])
        c = cl("sentarse_en_la_butaca", 5.0, False, "accion", siguiente="sentado_escuchando")   # C19: baja con cuidado, la capa se acumula
        K(c, "body", "py", [(0, 0), (0.25, 0.08*s), (0.7, -1.55, "Sine.InOut"), (1, -1.6)]); K(c, "body", "rx", [(0, 0), (0.25, -8), (0.7, -10), (1, -8)])
        K(c, "tail", "py", [(0, 0), (0.25, -0.08*s), (0.7, 1.45, "Sine.InOut"), (1, 1.5)]); K(c, "tail2", "py", [(0, 0), (0.7, 1.0), (1, 1.05)])   # el dobladillo de la capa se queda en el suelo: la capa se amontona
        K(c, "head", "rx", [(0, 0), (0.5, -6), (1, 6)]); K(c, "tail", "rx", [(0, 0), (0.3, 0), (0.75, 16), (1, 14)]); K(c, "tail2", "rx", [(0, 0), (0.75, 22), (1, 20)])
        K(c, L, "rx", [(0, 0), (0.7, 30), (1, 30)]); K(c, L, "rz", [(0, 0), (0.7, 14), (1, 14)]); K(c, R, "rx", [(0, 0), (0.7, 20), (1, 20)])
        c = cl("sentado_escuchando", 8.0, True, "accion")             # C19: sentado en la primera butaca, escuchando
        K(c, "body", "py", [(0, -1.6), (1, -1.6)]); K(c, "tail", "py", [(0, 1.5), (1, 1.5)]); K(c, "tail2", "py", [(0, 1.05), (1, 1.05)]); K(c, "body", "rx", [(0, -8), (1, -8)]); K(c, "head", "rx", [(0, 6), (1, 6)]); K(c, "tail", "rx", [(0, 14), (1, 14)]); K(c, "tail2", "rx", [(0, 20), (1, 20)])
        K(c, L, "rx", [(0, 30), (1, 30)]); K(c, L, "rz", [(0, 14), (1, 14)]); K(c, R, "rx", [(0, 20), (1, 20)])
        O(c, "body", "py", 0.04*s, 1, 0.0); O(c, "head", "ry", 6, 1, 0.1); O(c, "head", "rz", 2.5, 1, 0.4)
        c = cl("llorar_pausa", 5.0)                                   # el cono se hunde; los hombros tiemblan despacio y se detienen
        K(c, "head", "rx", [(0, 0), (0.25, -26), (0.88, -26), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.25, -10), (0.88, -10), (1, 0)]); K(c, "body", "py", [(0, 0), (0.25, -0.3*s), (0.88, -0.3*s), (1, 0)])
        K(c, L, "rx", [(0, 0), (0.3, 120, "Sine.Out"), (0.88, 120), (1, 0)]); K(c, L, "rz", [(0, 0), (0.3, 28), (0.88, 28), (1, 0)]); K(c, "tail2", "rx", [(0, 0), (0.25, 18), (0.88, 18), (1, 0)])
        O(c, "body", "rz", 1.6, 8, 0.0, desde=0.25, hasta=0.8); O(c, "head", "rz", 1.2, 8, 0.3, desde=0.25, hasta=0.8)
        c = cl("tomar_la_batuta", 4.6)                                # FB: estira la mano (le tiembla) y la acerca al pecho
        K(c, R, "rx", [(0, 0), (0.3, 72, "Sine.Out"), (0.62, 72), (0.88, 38, "Sine.InOut"), (1, 34)]); K(c, R, "rz", [(0, 0), (0.3, 8), (0.62, 8), (1, -6)])
        O(c, R, "rx", 3, 9, 0.0, desde=0.3, hasta=0.62); K(c, "body", "rx", [(0, 0), (0.3, -8), (0.62, -8), (1, -2)]); K(c, "head", "rx", [(0, 0), (0.3, -12), (0.62, -12), (1, -4)])
        c = cl("dirigir_silencio", 10.0)                              # FB: levanta la batuta temblando; el temblor se apaga; 4 s inmóvil; corte seco
        K(c, R, "rz", [(0, 0), (0.14, 52, "Sine.Out"), (0.3, 96, "Sine.InOut"), (0.82, 96), (0.88, 56, "Quad.In"), (0.94, 40, "Quad.Out"), (1, 0)])
        K(c, R, "rx", [(0, 0), (0.14, 24), (0.3, 36), (0.82, 36), (0.88, 30), (1, 0)])
        O(c, R, "rz", 5, 9, 0.0, desde=0.14, hasta=0.3); O(c, R, "rz", 2.5, 8, 0.2, desde=0.3, hasta=0.45); O(c, R, "rz", 0.8, 6, 0.1, desde=0.45, hasta=0.6)
        K(c, L, "rx", [(0, 0), (0.2, 22), (0.9, 22), (1, 0)]); K(c, L, "rz", [(0, 0), (0.2, -12), (0.9, -12), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.3, 6), (0.82, 6), (0.9, -6), (1, 0)]); K(c, "body", "py", [(0, 0), (0.3, 0.1*s), (0.82, 0.1*s), (0.9, -0.1*s), (1, 0)]); K(c, "tail2", "rx", [(0, 0), (0.3, -4), (1, 0)])
    # ===================================================================================== BATUTA
    if nombre == "batuta":
        c = cl("dirigir_acorde_final", 8.0)                           # C00: el último acorde, crescendo con los brazos cada vez más arriba
        K(c, R, "rz", [(0, 10), (0.2, 35), (0.45, 70), (0.7, 108), (0.85, 124, "Quad.Out"), (1, 124)]); K(c, R, "rx", [(0, 20), (0.2, -8), (0.5, -18), (1, -14)])
        K(c, L, "rz", [(0, -10), (0.3, -45), (0.6, -86), (0.85, -112, "Quad.Out"), (1, -112)]); K(c, L, "rx", [(0, -4), (0.5, -12), (1, -10)])
        O(c, R, "rx", 8, 8, 0.0, desde=0.0, hasta=0.72); O(c, "body", "py", 0.07*s, 8, 0.0, desde=0.0, hasta=0.72)
        for g, k in (("arm2L", -1), ("arm2R", 1)): K(c, g, "rz", [(0, 0), (0.6, 14*k), (1, 22*k)])
        K(c, "head", "rx", [(0, 0), (0.7, 10), (1, 12)]); K(c, "body", "rx", [(0, 0), (0.7, 4), (1, 5)]); K(c, "hair", "rx", [(0, 0), (0.8, -14), (1, -16)])
        c = cl("acorde_sostenido", 5.0, True, "accion")               # C00: el acorde no se apaga: brazos en alto, vibrato
        K(c, R, "rz", [(0, 124), (1, 124)]); K(c, R, "rx", [(0, -14), (1, -14)]); K(c, L, "rz", [(0, -112), (1, -112)]); K(c, L, "rx", [(0, -10), (1, -10)])
        O(c, R, "rz", 1.6, 6, 0.0); O(c, L, "rz", 1.6, 6, 0.3); K(c, "head", "rx", [(0, 12), (1, 12)]); K(c, "body", "rx", [(0, 5), (1, 5)]); O(c, "body", "py", 0.06*s, 1, 0.0)
        for g, k in (("arm2L", -1), ("arm2R", 1)): K(c, g, "rz", [(0, 22*k), (1, 22*k)])
        K(c, "hair", "rx", [(0, -16), (1, -16)]); O(c, "hair", "rx", 4, 2, 0.1)
        c = cl("corte_de_golpe", 1.8)                                 # C00: el corte (cierra el puño); el acorde sigue sonando y ella se queda fría
        K(c, R, "rz", [(0, 124), (0.28, 12, "Quad.In"), (0.36, 6), (1, 8)]); K(c, R, "rx", [(0, -14), (0.28, 38), (1, 30)])
        K(c, L, "rz", [(0, -112), (0.28, -12, "Quad.In"), (1, -10)]); K(c, "body", "rx", [(0, 5), (0.28, -6), (1, -4)]); K(c, "head", "rx", [(0, 12), (0.3, -4), (1, 0)]); K(c, "hair", "rx", [(0, -16), (0.3, 18), (0.7, -4), (1, 0)])
        c = cl("no_se_apaga", 4.0)                                    # C00: el acorde sigue; ladea la cabeza, extrañada
        K(c, "head", "rz", [(0, 0), (0.3, 12), (0.9, 12), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.3, -10), (0.9, -10), (1, 0)]); K(c, R, "rx", [(0, 0), (0.3, 18), (1, 10)])
        K(c, L, "rx", [(0, 0), (0.4, 30), (0.9, 30), (1, 0)]); K(c, L, "rz", [(0, 0), (0.4, 20), (0.9, 20), (1, 0)]); O(c, "hair", "rx", 3, 2, 0.0)
        c = cl("dar_la_entrada", 3.2)                                 # señala a los 25 golems con la batuta y abre la mano libre
        K(c, R, "rx", [(0, 0), (0.2, -20), (0.38, 70, "Back.Out"), (0.7, 66), (0.82, 36), (1, 0)]); K(c, R, "rz", [(0, 0), (0.2, 62), (0.38, 40), (0.7, 40), (1, 0)])
        K(c, L, "rx", [(0, 0), (0.3, 52, "Sine.Out"), (0.75, 52), (1, 0)]); K(c, L, "rz", [(0, 0), (0.3, -30), (0.75, -30), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.38, -4), (0.75, -4), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.38, 14), (0.75, 14), (1, 0)]); K(c, "hair", "rx", [(0, 0), (0.4, 12), (0.8, 0), (1, 0)])
        c = cl("silencio_de_corchea", 5.0)                            # levanta la mano libre: todo calla A PROPÓSITO
        K(c, L, "rx", [(0, 0), (0.25, 95, "Sine.Out"), (0.8, 95), (1, 0)]); K(c, L, "rz", [(0, 0), (0.25, -10), (0.8, -10), (1, 0)])
        K(c, R, "rz", [(0, 0), (0.25, 40), (0.8, 40), (1, 0)]); K(c, R, "rx", [(0, 0), (0.25, 10), (0.8, 10), (1, 0)])
        K(c, "head", "rz", [(0, 0), (0.3, 6), (0.8, 6), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, 4), (0.8, 4), (1, 0)]); K(c, "hair", "rx", [(0, 0), (0.25, 10), (0.5, 0), (1, 0)])
        c = cl("abrir_los_ojos", 3.6)                                 # C19: despierta, inhala, sonríe
        K(c, "body", "py", [(0, -0.05*s), (0.3, 0.14*s, "Sine.Out"), (0.7, 0.0), (1, 0)]); K(c, "head", "rx", [(0, -14), (0.45, 6, "Sine.Out"), (1, 4)]); K(c, "head", "rz", [(0, 0), (0.55, 6), (1, 6)])
        K(c, L, "rx", [(0, 14), (0.6, 8), (1, 6)]); K(c, R, "rz", [(0, 8), (0.7, 26), (1, 24)]); K(c, "hair", "rx", [(0, 14), (0.5, -8), (1, -4)])
        c = cl("agradecer", 4.6)                                      # C19: «Gracias por escuchar hasta el final.»
        K(c, L, "rx", [(0, 0), (0.28, 56, "Sine.Out"), (0.78, 56), (1, 0)]); K(c, L, "rz", [(0, 0), (0.28, 24), (0.78, 24), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.32, -12, "Sine.InOut"), (0.72, -12), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.32, -14), (0.72, -14), (1, 0)]); K(c, "hair", "rx", [(0, 0), (0.34, 16), (0.75, 8), (1, 0)])
        c = cl("entregar_batuta", 6.0)                                # C20: ofrece la batuta en blanco con las dos manos
        K(c, R, "rx", [(0, 0), (0.25, 80, "Sine.Out"), (0.78, 80), (1, 0)]); K(c, R, "rz", [(0, 0), (0.25, 8), (0.78, 8), (1, 0)])
        K(c, L, "rx", [(0, 0), (0.3, 70, "Sine.Out"), (0.78, 70), (1, 0)]); K(c, L, "rz", [(0, 0), (0.3, -4), (0.78, -4), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.3, -8), (0.78, -8), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, -8), (0.78, -8), (1, 0)])
        c = cl("decir_sabio", 4.0)                                    # C20: «Una canción que termina deja sitio a la siguiente.»
        K(c, L, "rx", [(0, 0), (0.25, 55, "Sine.Out"), (0.5, 60), (0.75, 52), (1, 0)]); K(c, L, "rz", [(0, 0), (0.25, -34), (0.5, -28), (0.75, -34), (1, 0)])
        K(c, R, "rz", [(0, 0), (0.25, 25), (0.8, 25), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.3, -8), (0.8, -8), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, 3), (0.8, 3), (1, 0)])
        c = cl("mirar_al_cielo", 6.0)                                 # C20: amanece; mira arriba con los brazos algo abiertos
        K(c, "head", "rx", [(0, 0), (0.35, 24, "Sine.InOut"), (0.9, 24), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.35, 5), (0.9, 5), (1, 0)])
        K(c, R, "rz", [(0, 0), (0.35, 40), (0.9, 40), (1, 0)]); K(c, L, "rz", [(0, 0), (0.35, -40), (0.9, -40), (1, 0)]); K(c, "hair", "rx", [(0, 0), (0.4, -12), (0.9, -12), (1, 0)])
        O(c, "body", "py", 0.05*s, 1, 0.0)
        c = cl("mirar_a_la_linea", 3.0)                               # C20: baja la mirada hacia la línea, mano abierta
        K(c, "head", "rx", [(0, 0), (0.3, -12), (0.85, -12), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.3, 10), (0.85, 10), (1, 0)])
        K(c, L, "rx", [(0, 0), (0.3, 36), (0.85, 36), (1, 0)]); K(c, L, "rz", [(0, 0), (0.3, -16), (0.85, -16), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.3, -5), (0.85, -5), (1, 0)])
        c = cl("tender_la_batuta", 5.5)                               # FB: se la tiende a Sordina (arriba y adelante), firme
        K(c, R, "rx", [(0, 0), (0.3, 72, "Sine.Out"), (0.78, 72), (1, 0)]); K(c, R, "rz", [(0, 0), (0.3, 22), (0.78, 22), (1, 0)])
        K(c, L, "rx", [(0, 0), (0.35, 20), (0.78, 20), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, 8), (0.78, 8), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.3, -10), (0.78, -10), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.3, -4), (0.78, -4), (1, 0)])
        c = cl("observar_silencio", 10.0)                             # FB: manos al pecho, inmóvil; al final empieza a aplaudir
        K(c, L, "rx", [(0, 0), (0.15, 56, "Sine.Out"), (0.88, 56), (1, 70)]); K(c, L, "rz", [(0, 0), (0.15, 38), (0.88, 38), (1, 14)])
        K(c, R, "rx", [(0, 0), (0.15, 52, "Sine.Out"), (0.88, 52), (1, 70)]); K(c, R, "rz", [(0, 0), (0.15, -34), (0.88, -34), (1, -14)])
        K(c, "head", "rx", [(0, 0), (0.15, -4), (0.88, -4), (1, 2)]); O(c, "body", "py", 0.03*s, 1, 0.0); O(c, "hair", "rx", 0.8, 1, 0.0)
        c = cl("aplaudir", 1.6, True, "accion")                       # aplauso (bucle)
        for g, k in ((L, 1), (R, -1)): K(c, g, "rx", [(0, 74), (1, 74)]); K(c, g, "rz", [(0, 6*k), (1, 6*k)]); O(c, g, "rz", 12, 2, 0.0 if k > 0 else 0.5, base=10*k)
        K(c, "head", "rx", [(0, 4), (1, 4)]); O(c, "body", "py", 0.05*s, 2, 0.0)
    if nombre == "batuta_dormida":
        c = cl("latido_dorado", 4.0, True, "accion")                  # C19: antes de despertar, un latido apenas visible bajo el bronce
        O(c, "body", "py", 0.05*s, 1, 0.0); O(c, "body", "rx", 0.6, 1, 0.1); O(c, "hair", "rx", 1.2, 1, 0.2); O(c, R, "rz", 0.8, 1, 0.3, base=0)
    # ===================================================================================== MUDOS (raso / plomo / polilla)
    if nombre in ("raso", "plomo", "polilla"):
        pesado = nombre == "plomo"; vuela = nombre == "polilla"
        c = cl("arrastrar_trapo", 2.8, True, "accion")                # el trapo gris arrastrando; se superpone a «caminar»
        K(c, R, "rx", [(0, -26), (1, -26)]); O(c, R, "rx", 6, 2, 0.0, base=-26); K(c, R, "rz", [(0, 8), (1, 8)]); K(c, "body", "rx", [(0, -8), (1, -8)]); K(c, "head", "rx", [(0, -6), (1, -6)])
        c = cl("mirar_curioso", 3.6)                                  # estudia a Lucero ladeando la cabeza; se inclina hacia ella
        K(c, "head", "rz", [(0, 0), (0.25, 18, "Sine.InOut"), (0.55, -16, "Sine.InOut"), (0.85, 10), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.25, -8), (0.85, -6), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.3, -8 if not pesado else -5), (0.85, -6), (1, 0)])
        c = cl("idle_vigilar", 6.0, True, "accion")                   # vigila: la cabeza barre de lado a lado, el resto quieto
        K(c, "head", "ry", [(0, -26), (0.5, 26), (1, -26)], "Sine.InOut"); O(c, "body", "py", 0.02*s, 1, 0.0)
        c = cl("estremecerse", 1.6)                                   # el compás le acierta: da un respingo
        K(c, "body", "py", [(0, 0), (0.15, 0.25*(0.6 if pesado else 1)), (0.4, 0), (0.55, 0.05), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.15, 8), (0.5, -2), (1, 0)])
        K(c, L, "rz", [(0, 0), (0.15, -38), (0.6, -10), (1, 0)]); K(c, R, "rz", [(0, 0), (0.15, 38), (0.6, 10), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.15, 10), (0.6, 0), (1, 0)])
        O(c, "body", "rz", 3, 6, 0.0, desde=0.1, hasta=0.7)
        c = cl("deshacerse_en_pelusa", 3.4)                           # al acertar el compás: tiembla, se eleva girando como una semilla (la pelusa/transparencia la pone el VFX)
        O(c, "body", "rz", 4, 10, 0.0, desde=0.0, hasta=0.35)
        K(c, "body", "py", [(0, 0), (0.3, 0.04), (0.85, 2.6 if not pesado else 1.6, "Sine.Out"), (1, 2.9 if not pesado else 1.8)]); K(c, "body", "ry", [(0, 0), (0.3, 0), (1, 220, "Sine.Out")])
        for g, k in ((L, -1), (R, 1)): K(c, g, "rz", [(0, 0), (0.35, 70*k, "Back.Out"), (1, 78*k)]); K(c, g, "rx", [(0, 0), (0.4, 14), (1, 8)])
        K(c, "head", "rz", [(0, 0), (0.5, 18), (1, 20)]); K(c, "head", "rx", [(0, 0), (0.5, 10), (1, 14)]); K(c, "legL", "rx", [(0, 0), (0.5, 22), (1, 26)]); K(c, "legR", "rx", [(0, 0), (0.5, 16), (1, 22)])
        if vuela:
            O(c, "wingL", "rz", 30, 14, 0.0, base=6, desde=0.3, hasta=1.0); O(c, "wingR", "rz", -30, 14, 0.0, base=-6, desde=0.3, hasta=1.0)
    if nombre == "plomo":
        c = cl("aplastar_paso", 2.8)                                  # levanta el pie de plomo despacio y lo deja caer (temblor de cámara en la escena)
        K(c, "legR", "rx", [(0, 0), (0.4, 52, "Sine.Out"), (0.52, 54), (0.62, 0, "Quad.In"), (0.8, 0)]); K(c, "legL", "rz", [(0, 0), (0.4, 0), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.4, 6), (0.62, -8), (1, 0)]); K(c, "body", "py", [(0, 0), (0.45, 0.1), (0.62, -0.3, "Quad.In"), (0.7, -0.2), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.62, -12), (1, 0)])
        for g in (L, R): K(c, g, "rx", [(0, 0), (0.4, -18), (0.62, 26), (1, 0)])
        c = cl("cansarse", 4.0)                                       # el peso le gana: se hunde, la cabeza cae, las cadenas cuelgan
        K(c, "body", "py", [(0, 0), (0.4, -0.5, "Sine.InOut"), (0.9, -0.5), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.4, -18), (0.9, -18), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.4, -20), (0.9, -20), (1, 0)])
        for g in (L, R): K(c, g, "rx", [(0, 0), (0.4, 24), (0.9, 24), (1, 0)])
        O(c, "body", "rz", 1.2, 3, 0.0, desde=0.4, hasta=0.9)
    if nombre == "polilla":
        c = cl("volar_en_circulo", 3.2, True, "accion")               # revolotea en órbita: alabeo y subibaja (sobre «caminar»/«flotar»)
        O(c, "body", "rz", 14, 1, 0.0); O(c, "body", "py", 0.3, 2, 0.1); O(c, "head", "rz", -8, 1, 0.1); O(c, "body", "ry", 10, 1, 0.25)
        c = cl("aletear_fuerte", 2.0)                                 # alarma: alas muy abiertas y rápidas
        O(c, "wingL", "rz", 40, 12, 0.0, base=10); O(c, "wingR", "rz", -40, 12, 0.0, base=-10); K(c, "body", "py", [(0, 0), (0.2, 0.3), (0.8, 0.2), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.2, 6), (0.8, 4), (1, 0)])
