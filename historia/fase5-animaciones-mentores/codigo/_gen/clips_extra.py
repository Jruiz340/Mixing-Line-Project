# Ajustes y clips propios de cada personaje de la Fase 3 (sobre el pack base de clips_mentor.py).
import math
HOVER = {"pinta"}
SIN_SUELO = {"pinta": {"idle", "caminar", "correr", "girar_izq", "girar_der", "bailar", "hablar", "sentarse", "sentado", "levantarse_sentado", "dormir", "despertar", "estatua", "despertar_estatua", "feliz", "enojado", "triste", "reir",
                       "saludar", "explicar", "senalar", "asentir", "negar", "emerger", "idle_mirar", "idle_estirar", "idle_sacudir", "idle_criaturas"}}
ALIAS = {
    "concha": {"susurrar": "soplar_texto", "hojear": "pasar_pagina", "alumbrar": "lampara", "espiar": "asomarse", "reir_suave": "reir_bajito"},
    "tarabita": {"manivela": "girar_manivela", "silbar": "silbar_cable", "ventana": "asomar_por_ventana", "senalar_otro_lado": "senalar_al_otro_lado", "cantar_bajito": "idle_cantar"},
    "diapason": {"diapason": "golpear_diapason", "afinar": "golpear_diapason", "reir_fuerte": "carcajada", "timonear": "timon", "horizonte": "mirar_horizonte"},
    "cantera": {"golpear_roca": "tocar_roca", "alumbrar_adelante": "alumbrar", "soga": "cargar_soga", "asentir_seco": "asentir_seca", "toques": "tocar_roca"},
    "barlovento": {"bufanda": "bufanda_al_viento", "nubes": "leer_nubes", "dejar_ir": "soltar", "sonreir": "sonreir_despacio"},
    "pinta": {"volar": "caminar", "flotar": "idle", "zumbar": "zumbar_voz", "hablar_zumbando": "zumbar_voz", "voz": "zumbar_voz", "aterrizar": "sentarse", "despegar": "levantarse_sentado"},
    "lucero": {"acariciar_afro": "tocar_afro", "seguir": "gesto_sigue", "tarareo": "tararear"},
    "lucero_muda": {"acariciar_afro": "tocar_afro", "seguir": "gesto_sigue", "tarareo": "tararear", "sin_voz": "tocar_labios", "silencio": "callar"},
}
IDLES = {"concha": ["idle_leer"], "tarabita": ["idle_cantar"], "diapason": ["idle_marinero"], "cantera": ["idle_escuchar_piedra"], "barlovento": ["idle_nubes"], "pinta": ["idle_curiosa"], "lucero": [], "lucero_muda": []}

def ajustar(sp, G, nombre):
    G["anciano"] = True            # mano derecha ocupada (herramienta): los gestos usan armL
    G["cuatro"] = False
    if nombre == "concha": G["hip"] = 1.75
    if nombre == "pinta": G["bajo"] = False; G["arq"] = "flotante"

def extras(nombre, sp, G, C, clip, K, O, s, brazos, baston):
    T = G["T"]; H = G["H"]
    c = clip("secundario", 8.0/T, True, "base", aditivo=True); q = clip("secundario_quieto", 6.0/T, True, "base", aditivo=True)
    # ======================================================= movimiento secundario (siempre encendido)
    if nombre == "concha":
        O(c, "tail2", "rx", 0.8, 1, 0.0); O(c, "crit1", "rx", 1.6, 1, 0.1); O(c, "crit1", "rz", 1.0, 2, 0.4); O(c, "hair", "rz", 1.5, 1, 0.2); O(c, "hair", "rx", 1.2, 2, 0.35)
        O(q, "crit1", "rx", 0.6, 1, 0.1); O(q, "hair", "rz", 0.5, 1, 0.0)
    elif nombre == "tarabita":
        K(c, "crit1", "rz", [(0, 0), (1, -360)], "Linear"); O(c, "tail", "rx", 1.2, 2, 0.0); O(c, "tail2", "rx", 3.0, 2, 0.2); O(c, "tail2", "rz", 1.6, 1, 0.5); O(c, "hair", "rx", 3.5, 2, 0.1); O(c, "hair", "rz", 3, 1, 0.3)
        O(c, "crit2", "rx", 10, 1, 0.0)
        O(q, "crit1", "rz", 3, 1, 0.0); O(q, "hair", "rx", 1, 1, 0.0)
    elif nombre == "diapason":
        O(c, "tail", "rx", 2.0, 2, 0.0); O(c, "tail", "rz", 1.4, 1, 0.3); O(c, "tail2", "rx", 3.4, 2, 0.2); O(c, "hair", "rx", 4.5, 2, 0.1); O(c, "hair", "rz", 3, 1, 0.4)
        O(q, "tail", "rx", 0.6, 1, 0.0); O(q, "hair", "rx", 1.2, 1, 0.1)
    elif nombre == "cantera":
        O(c, "tail", "rx", 2.5, 2, 0.0); O(c, "tail", "rz", 2.2, 1, 0.4); O(c, "hair", "rx", 2.5, 2, 0.1); O(c, "hair", "rz", 1.8, 1, 0.3); O(c, "crit1", "rx", 0.8, 1, 0.2)
        O(q, "tail", "rx", 0.6, 1, 0.0)
    elif nombre == "barlovento":
        for i, g in enumerate(("tail", "tail2", "hair", "bug1")):          # onda que viaja por la bufanda
            O(c, g, "ry", 9 + 2*i, 1, 0.10*i); O(c, g, "rx", 7 + 2*i, 2, 0.10*i + 0.2); O(c, g, "rz", 5 + 3*i, 1, 0.14*i + 0.4)
        O(c, "crit1", "ry", 70, 1, 0.0); O(c, "crit2", "rx", 5, 1, 0.1); O(c, "crit2", "rz", 4, 2, 0.5); O(c, "crit3", "rx", 2.5, 2, 0.1)
        for i, g in enumerate(("tail", "tail2", "hair", "bug1")): O(q, g, "ry", 3 + i, 1, 0.1*i); O(q, g, "rx", 3 + i, 1, 0.1*i + 0.3)
        O(q, "crit1", "ry", 25, 1, 0.0); O(q, "crit2", "rx", 2, 1, 0.0)
    elif nombre == "pinta":
        O(c, "wingL", "rz", 5, 14, 0.0, base=3); O(c, "wingR", "rz", -5, 14, 0.0, base=-3); O(c, "tail", "rz", 26, 18, 0.0, base=8); O(c, "tail2", "rz", -26, 18, 0.0, base=-8)
        O(c, "armL", "rx", 6, 2, 0.1); O(c, "armR", "rx", 6, 2, 0.3); O(c, "body", "py", 0.05, 3, 0.0)
        O(q, "armL", "rx", 2, 1, 0.1); O(q, "armR", "rx", 2, 1, 0.3)
    else:   # lucero: mariquitas orbitando (idéntico al clip original)
        pass

    # ======================================================= DOÑA CONCHA
    if nombre == "concha":
        c = clip("soplar_texto", 3.0, False, "accion")       # se lleva la mano a la boca y sopla el texto a quien lo olvida
        K(c, "armR", "rx", [(0, 0), (0.22, 62, "Back.Out"), (0.55, 60), (0.62, 34, "Quad.Out"), (0.9, 30), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.22, -22), (0.55, -22), (0.62, -8), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.22, -8), (0.55, -8), (0.62, 6, "Quad.Out"), (0.9, 2), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.55, -3), (0.62, -9, "Quad.Out"), (0.9, -3), (1, 0)])
        K(c, "tail2", "rx", [(0, 0), (0.6, 0), (0.7, 4), (1, 0)]); K(c, "crit1", "rx", [(0, 0), (0.62, -6), (1, 0)])
        c = clip("pasar_pagina", 2.4, False, "accion")        # pasa la página con la mano manchada de tinta
        K(c, "armR", "rx", [(0, 0), (0.2, 22), (0.5, 12), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.2, -34, "Quad.Out"), (0.45, 8, "Quad.In"), (0.6, 4), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.2, -10), (0.7, -8), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.3, -5), (0.7, 4), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.45, 4), (0.6, -3), (1, 0)])
        c = clip("lampara", 3.4, False, "accion")             # baja el brazo de latón para alumbrar al jugador
        K(c, "crit1", "rx", [(0, 0), (0.3, -34, "Back.Out"), (0.8, -30), (1, 0)]); K(c, "crit1", "rz", [(0, 0), (0.3, -4), (0.8, -4), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.3, 6), (0.8, 6), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.25, 10), (0.55, -8), (0.85, -4), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.3, -4), (0.8, -4), (1, 0)])
        c = clip("asomarse", 3.0, False, "accion")            # se asoma por encima del mostrador con la lámpara y el abanico levantado
        K(c, "body", "py", [(0, 0), (0.3, 0.22, "Back.Out"), (0.75, 0.2), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.3, -12), (0.75, -10), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, 8), (0.75, 6), (1, 0)])
        K(c, "head", "ry", [(0, 0), (0.35, 26), (0.55, -26), (0.8, 8), (1, 0)]); K(c, "tail2", "rx", [(0, 0), (0.3, 10), (0.8, 8), (1, 0)]); K(c, "crit1", "rx", [(0, 0), (0.35, -16), (0.8, -10), (1, 0)])
        c = clip("reir_bajito", 2.2, False, "accion")         # risita de apuntadora: con la mano en la boca, sin ruido
        K(c, "armR", "rx", [(0, 0), (0.15, 58), (0.85, 58), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.15, -24), (0.85, -24), (1, 0)])
        O(c, "body", "py", 0.03, 8, 0.0, desde=0.15, hasta=0.85); O(c, "head", "rz", 3, 4, 0.0, desde=0.15, hasta=0.85); K(c, "head", "rx", [(0, 0), (0.15, -6), (0.85, -6), (1, 0)])
        c = clip("idle_leer", 5.0, False, "accion")           # sigue el texto con la mirada y mueve los labios
        K(c, "head", "ry", [(0, 0), (0.15, -10), (0.45, 10), (0.55, -10), (0.85, 10), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.1, -10), (0.9, -10), (1, 0)]); K(c, "armR", "rx", [(0, 0), (0.5, 8), (0.55, 18), (0.7, 6), (1, 0)])
    # ======================================================= DOÑA TARABITA
    if nombre == "tarabita":
        c = clip("girar_manivela", 2.0, True, "accion")       # la manivela y la polea giran de verdad
        K(c, "crit2", "rx", [(0, 0), (1, 360)], "Linear"); K(c, "crit1", "rz", [(0, 0), (1, -720)], "Linear")
        K(c, "armR", "rx", [(0, 0), (1, 0)]); O(c, "armR", "rx", 6, 1, 0.0); O(c, "armR", "rz", 4, 1, 0.25); O(c, "body", "rx", 2.5, 1, 0.1); O(c, "body", "ry", 3, 1, 0.0); O(c, "body", "py", 0.05, 2, 0.1)
        O(c, "head", "rz", 3, 1, 0.3); O(c, "armL", "rx", 4, 1, 0.5, base=6); O(c, "tail2", "rx", 3, 2, 0.0)
        c = clip("silbar_cable", 3.4, False, "accion")        # echa la cabeza atrás y silba al cable; manos a la cintura
        K(c, "head", "rx", [(0, 0), (0.2, 14, "Back.Out"), (0.8, 12), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.2, 4), (0.8, 3), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.2, -38), (0.8, -36), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.2, 10), (0.8, 8), (1, 0)])
        O(c, "body", "rz", 3, 2, 0.0, desde=0.25, hasta=0.8); O(c, "head", "rz", 2.5, 2, 0.25, desde=0.25, hasta=0.8); K(c, "crit1", "rz", [(0, 0), (0.5, -180), (1, -540)], "Linear")
        c = clip("asomar_por_ventana", 3.2, False, "accion")  # se vuelve a mirar por la ventana de la cabina que lleva a la espalda
        K(c, "head", "ry", [(0, 0), (0.25, 70, "Quad.Out"), (0.8, 66), (1, 0)]); K(c, "body", "ry", [(0, 0), (0.25, 28, "Quad.Out"), (0.8, 26), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.25, -4), (0.8, -4), (1, 0)])
        K(c, "armL", "rx", [(0, 0), (0.25, -40), (0.8, -40), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.25, -26), (0.8, -26), (1, 0)]); K(c, "tail", "rx", [(0, 0), (0.3, 5), (1, 0)])
        c = clip("senalar_al_otro_lado", 3.0, False, "accion") # señala al otro lado del cañón: «del otro lado se oye algo»
        K(c, "armL", "rx", [(0, 0), (0.15, -10), (0.28, 100, "Back.Out"), (0.8, 98), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.28, -12), (0.8, -12), (1, 0)])
        K(c, "head", "ry", [(0, 0), (0.2, 12), (0.8, 12), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.28, 5), (0.8, 5), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.28, -8), (0.8, -7), (1, 0)]); K(c, "body", "ry", [(0, 0), (0.25, 8), (0.8, 8), (1, 0)])
        c = clip("idle_cantar", 5.0, False, "accion")         # canturrea bajito mientras trabaja
        O(c, "body", "rz", 2.5, 2, 0.0); O(c, "head", "rz", 3, 2, 0.15); O(c, "head", "rx", 2, 4, 0.0); O(c, "armL", "rz", 3, 2, 0.3, base=-4); K(c, "crit1", "rz", [(0, 0), (1, -360)], "Linear")
    # ======================================================= CAPITANA DIAPASÓN
    if nombre == "diapason":
        c = clip("golpear_diapason", 3.0, False, "accion")    # levanta la pierna, golpea el diapasón contra la bota y lo alza para que suene
        K(c, "armR", "rx", [(0, 0), (0.18, 26, "Back.Out"), (0.4, 30), (0.5, -6, "Quad.In"), (0.56, 6, "Back.Out"), (0.8, 52), (0.9, 54), (1, 0)])
        K(c, "legR", "rx", [(0, 0), (0.18, 34, "Quad.Out"), (0.5, 36), (0.7, 0), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.3, -4), (0.5, -9, "Quad.In"), (0.6, -5), (0.9, 3), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.5, -8), (0.62, 0), (0.85, 12), (0.95, 12), (1, 0)]); O(c, "armR", "rx", 1.8, 12, 0.0, desde=0.56, hasta=0.85); O(c, "armR", "rz", 1.8, 12, 0.25, desde=0.56, hasta=0.85)
        K(c, "body", "py", [(0, 0), (0.5, -0.08*s), (0.56, 0.0), (1, 0)])
        c = clip("brindar", 2.8, False, "accion")             # alza el puño izquierdo, con la cabeza atrás
        K(c, "armL", "rz", [(0, 0), (0.2, -10), (0.38, -68, "Back.Out"), (0.8, -62), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.38, 112), (0.8, 108), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.38, 12), (0.8, 10), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.38, 5), (0.8, 4), (1, 0)]); O(c, "body", "py", 0.04*s, 3, 0.0, desde=0.45, hasta=0.85)
        c = clip("mirar_horizonte", 3.6, False, "accion")     # la mano en visera sobre los ojos, barre la mar
        K(c, "armL", "rx", [(0, 0), (0.2, 132, "Back.Out"), (0.85, 128), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.2, -36), (0.85, -34), (1, 0)])
        K(c, "head", "ry", [(0, 0), (0.25, -20), (0.5, 22), (0.78, -8), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.2, 4), (0.85, 4), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.2, -3), (0.85, -3), (1, 0)])
        c = clip("carcajada", 3.0, False, "accion")           # se ríe a mandíbula batiente con el diapasón temblando
        K(c, "head", "rx", [(0, 0), (0.12, 18, "Back.Out"), (0.85, 14), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.12, 7), (0.85, 6), (1, 0)])
        O(c, "body", "py", 0.07*s, 9, 0.0, desde=0.12, hasta=0.88); O(c, "head", "rz", 3, 4, 0.1, desde=0.12, hasta=0.88)
        K(c, "armL", "rx", [(0, 0), (0.15, 40), (0.85, 40), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.15, -12), (0.85, -12), (1, 0)]); O(c, "armR", "rx", 3, 9, 0.0, desde=0.12, hasta=0.88)
        c = clip("timon", 4.0, True, "accion")                # a la caña del timón: pies abiertos, mece el cuerpo con la barca
        K(c, "armL", "rx", [(0, 66), (1, 66)]); K(c, "armL", "rz", [(0, -16), (1, -16)]); O(c, "armL", "rx", 8, 1, 0.0, base=0); O(c, "body", "rz", 4, 1, 0.0); O(c, "body", "ry", 5, 1, 0.25); O(c, "head", "rz", -2.5, 1, 0.1)
        K(c, "legL", "rz", [(0, -4), (1, -4)]); K(c, "legR", "rz", [(0, 4), (1, 4)]); O(c, "body", "py", 0.05*s, 2, 0.0)
        c = clip("idle_marinero", 4.0, False, "accion")       # balanceo de quien pisa cubierta
        O(c, "body", "rz", 3.5, 1, 0.0); O(c, "legL", "rz", 2, 1, 0.5); O(c, "legR", "rz", 2, 1, 0.5); O(c, "head", "ry", 14, 1, 0.1); O(c, "armL", "rz", 3, 1, 0.3, base=-4)
    # ======================================================= MARUJA CANTERA
    if nombre == "cantera":
        c = clip("tocar_roca", 2.6, False, "accion")          # un toque seco con el martillo (la luz se queda en la piedra)
        K(c, "armR", "rx", [(0, 0), (0.2, 18, "Back.Out"), (0.4, -62, "Quad.In"), (0.46, -58), (0.54, -70), (0.9, -4), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.4, -14), (0.9, 0), (1, 0)])
        K(c, "body", "rx", [(0, 0), (0.2, 3), (0.4, -14, "Quad.In"), (0.54, -14), (0.9, -2), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.4, -12), (0.54, -12), (0.9, 0), (1, 0)]); K(c, "body", "py", [(0, 0), (0.4, -0.15*s), (0.54, -0.15*s), (1, 0)])
        K(c, "crit1", "rx", [(0, 0), (0.4, -6), (0.7, -3), (1, 0)]); K(c, "tail", "rx", [(0, 0), (0.4, 10), (0.6, 4), (1, 0)])
        c = clip("alumbrar", 3.2, False, "accion")            # gira la cabeza: el cono de luz barre la oscuridad
        K(c, "head", "ry", [(0, 0), (0.2, -34, "Quad.Out"), (0.5, 34), (0.8, 4), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.2, -4), (0.8, 6), (1, 0)]); K(c, "body", "ry", [(0, 0), (0.25, -8), (0.5, 8), (0.8, 0), (1, 0)])
        K(c, "crit1", "rx", [(0, 0), (0.25, -8), (0.5, 4), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.25, 30), (0.8, 24), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.25, -30), (0.8, -26), (1, 0)])
        c = clip("cargar_soga", 3.0, False, "accion")         # se acomoda la soga de bandolera sobre el hombro
        K(c, "armL", "rx", [(0, 0), (0.2, 62, "Back.Out"), (0.45, 70), (0.6, 40), (0.8, 8), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.2, -22), (0.45, -34), (0.7, -10), (1, 0)])
        K(c, "body", "rz", [(0, 0), (0.45, 4), (0.65, -2), (1, 0)]); K(c, "body", "py", [(0.45, 0), (0.55, 0.05*s), (0.65, 0), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.3, -6), (0.8, -3), (1, 0)]); K(c, "tail", "rx", [(0, 0), (0.5, 12), (0.8, -4), (1, 0)])
        c = clip("asentir_seca", 1.2, False, "accion")        # un cabeceo seco y corto (una sola vez)
        K(c, "head", "rx", [(0, 0), (0.18, -11, "Quad.Out"), (0.4, 1), (0.52, -4), (0.7, 0), (1, 0)]); K(c, "body", "py", [(0, 0), (0.18, -0.03*s), (0.5, 0), (1, 0)])
        c = clip("idle_escuchar_piedra", 4.5, False, "accion")  # se agacha un poco y pega la oreja a la roca
        K(c, "body", "py", [(0, 0), (0.25, -0.5*s), (0.8, -0.5*s), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.25, -18), (0.8, -18), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.25, 44), (0.8, 44), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.25, 10), (0.8, 10), (1, 0)])
        K(c, "legL", "rx", [(0, 0), (0.25, 36), (0.8, 36), (1, 0)]); K(c, "legR", "rx", [(0, 0), (0.25, 30), (0.8, 30), (1, 0)]); K(c, "armL", "rx", [(0, 0), (0.25, 52), (0.8, 52), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.25, -14), (0.8, -14), (1, 0)])
    # ======================================================= ANÍBAL BARLOVENTO
    if nombre == "barlovento":
        c = clip("bufanda_al_viento", 3.0, True, "accion")    # la bufanda es un hilo de Parts: onda larga que viaja hacia la punta
        for i, g in enumerate(("tail", "tail2", "hair", "bug1")):
            O(c, g, "ry", 16 + 4*i, 1, 0.12*i); O(c, g, "rx", 13 + 4*i, 1, 0.12*i + 0.25); O(c, g, "rz", 10 + 6*i, 1, 0.12*i + 0.5)
        O(c, "body", "rz", 1.5, 1, 0.1); O(c, "crit1", "ry", 120, 1, 0.0); O(c, "crit3", "rx", 5, 1, 0.1); O(c, "crit2", "rz", 8, 1, 0.3); O(c, "head", "rx", 1.5, 1, 0.4)
        c = clip("leer_nubes", 4.4, False, "accion")          # alza la cabeza y la mano en visera: lee el cielo
        K(c, "head", "rx", [(0, 0), (0.25, 24, "Quad.Out"), (0.82, 22), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.3, -10), (0.55, 14), (0.82, 4), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.25, 5), (0.82, 4), (1, 0)])
        K(c, "armL", "rx", [(0, 0), (0.25, 128, "Back.Out"), (0.82, 124), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.25, -28), (0.82, -26), (1, 0)]); K(c, "crit1", "ry", [(0, 0), (0.5, 120), (1, 70)])
        c = clip("soltar", 3.6, False, "accion")              # abre la mano y deja ir algo: la mirada sigue lo que se va
        K(c, "armL", "rx", [(0, 0), (0.22, 44, "Back.Out"), (0.5, 50), (0.62, 86, "Quad.Out"), (0.85, 84), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.22, -18), (0.62, -30), (0.85, -28), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.22, -6), (0.5, -6), (0.7, 16), (0.88, 18), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.62, 0), (0.8, 20), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.3, -3), (0.7, 4), (1, 0)])
        K(c, "tail", "rx", [(0, 0), (0.62, 0), (0.75, -10), (1, 0)]); K(c, "bug1", "rx", [(0, 0), (0.62, 0), (0.8, -22), (1, 0)])
        c = clip("sonreir_despacio", 3.0, False, "accion")    # una sonrisa lenta: casi no se mueve, solo la cabeza
        K(c, "head", "rz", [(0, 0), (0.4, 7), (0.8, 6), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.4, 3), (0.8, 2), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.4, 3), (0.8, 2), (1, 0)]); K(c, "armL", "rz", [(0, 0), (0.5, -4), (1, 0)])
        c = clip("idle_nubes", 5.0, False, "accion")
        K(c, "head", "rx", [(0, 0), (0.25, 16), (0.7, 16), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.3, 18), (0.55, -14), (0.8, 6), (1, 0)])
    # ======================================================= PINTA (vuelo: reescribe el pack base)
    if nombre == "pinta":
        def aletea(c, amp=22, f=20, desde=0.0, hasta=1.0, base=10):
            O(c, "wingL", "rz", amp, f, 0.0, base=base, desde=desde, hasta=hasta); O(c, "wingR", "rz", -amp, f, 0.0, base=-base, desde=desde, hasta=hasta)
            O(c, "tail", "rz", amp*1.6, f, 0.05, base=base*1.5, desde=desde, hasta=hasta); O(c, "tail2", "rz", -amp*1.6, f, 0.05, base=-base*1.5, desde=desde, hasta=hasta)
        c = clip("idle", 3.0); O(c, "body", "py", 0.14, 1, 0.0); O(c, "body", "rx", 2.5, 1, 0.15); O(c, "head", "rz", 3, 1, 0.3); aletea(c, 16, 24, base=8)
        for g in ("legL", "legR"): O(c, g, "rx", 5, 1, 0.1, base=8)
        O(c, "armL", "rz", 6, 2, 0.0, base=-4); O(c, "armR", "rz", 6, 2, 0.4, base=4)
        for n_, vel, lean, dur in (("caminar", 3.2, 10, 1.4), ("correr", 6.5, 24, 0.8)):
            c = clip(n_, dur, velocidad=vel); K(c, "body", "rx", [(0, -lean), (1, -lean)]); O(c, "body", "py", 0.16, 2, 0.0); O(c, "body", "rz", 3, 1, 0.1); aletea(c, 26, 26, base=14)
            for g in ("legL", "legR"): K(c, g, "rx", [(0, 30 + lean), (1, 30 + lean)])
            for g, k in (("armL", -1), ("armR", 1)): K(c, g, "rx", [(0, -18 - lean*0.6), (1, -18 - lean*0.6)]); O(c, g, "rz", 4, 2, 0.2, base=-6*k)
            O(c, "head", "rx", 2, 2, 0.1, base=lean*0.5)
        for n_, sg in (("girar_izq", 1), ("girar_der", -1)):
            c = clip(n_, 0.8, giro=90*sg); K(c, "body", "rz", [(0, 0), (0.3, -14*sg), (0.8, -4*sg), (1, 0)]); aletea(c, 22, 20, base=10); K(c, "head", "ry", [(0, 0), (0.25, 20*sg), (0.8, 6*sg), (1, 0)])
        c = clip("saludar", 2.4, False, "accion")             # un loop corto y las dos antenas arriba
        K(c, "body", "rz", [(0, 0), (0.25, 360, "Quad.InOut"), (0.3, 360), (1, 360)]) if False else K(c, "body", "rx", [(0, 0), (0.3, -360, "Quad.InOut"), (0.31, 0), (1, 0)])
        K(c, "body", "py", [(0, 0), (0.15, 0.3, "Quad.Out"), (0.3, 0.45), (0.5, 0.1), (1, 0)]); aletea(c, 28, 24, 0.0, 0.5, base=12)
        for g, k in (("armL", -1), ("armR", 1)): K(c, g, "rz", [(0, 0), (0.5, 22*k, "Back.Out"), (0.62, 10*k), (0.74, 22*k), (0.86, 10*k), (1, 0)])
        K(c, "head", "rx", [(0, 0), (0.5, -8), (0.9, -6), (1, 0)])
        c = clip("hablar", 2.6, True, "accion"); O(c, "head", "rx", 4, 4, 0.0); O(c, "body", "rx", 3, 2, 0.1); O(c, "body", "py", 0.05, 3, 0.2); aletea(c, 14, 30, base=8)
        O(c, "armL", "rz", 12, 3, 0.0, base=-4); O(c, "armR", "rz", 12, 3, 0.3, base=4)
        c = clip("explicar", 2.4, False, "accion"); K(c, "body", "rx", [(0, 0), (0.2, -8), (0.8, -6), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, 6), (0.6, -6), (0.85, 4), (1, 0)])
        for g, k in (("armL", -1), ("armR", 1)): K(c, g, "rz", [(0, 0), (0.25, 30*k, "Back.Out"), (0.8, 24*k), (1, 0)]); K(c, g, "rx", [(0, 0), (0.3, 20), (0.8, 14), (1, 0)])
        c = clip("senalar", 2.2, False, "accion"); K(c, "armR", "rx", [(0, 0), (0.2, 40, "Back.Out"), (0.8, 38), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.2, 22), (0.8, 22), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.2, -14), (0.8, -12), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.2, -12), (0.8, -12), (1, 0)])
        K(c, "armL", "rz", [(0, 0), (0.2, -34), (0.8, -34), (1, 0)])
        c = clip("asentir", 1.2, False, "accion"); K(c, "body", "rx", [(0, 0), (0.2, -16), (0.4, 2), (0.6, -12), (0.8, 0), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.2, -10), (0.6, -8), (1, 0)])
        c = clip("negar", 1.4, False, "accion"); K(c, "body", "ry", [(0, 0), (0.15, 24), (0.35, -24), (0.55, 18), (0.75, -10), (1, 0)]); K(c, "head", "ry", [(0, 0), (0.15, 14), (0.35, -14), (0.55, 10), (1, 0)])
        c = clip("feliz", 1.8, False, "accion"); K(c, "body", "py", [(0, 0), (0.2, 0.6, "Quad.Out"), (0.4, 0.1), (0.55, 0.7, "Quad.Out"), (0.8, 0.0), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.55, -380, "Quad.InOut"), (0.56, -20), (1, 0)]); aletea(c, 30, 26, 0, 0.9, base=14)
        for g, k in (("armL", -1), ("armR", 1)): K(c, g, "rz", [(0, 0), (0.2, 26*k), (0.9, 16*k), (1, 0)])
        c = clip("enojado", 2.4, False, "accion")             # cabezona: se hincha, da la espalda y no obedece
        K(c, "body", "ry", [(0, 0), (0.25, 160, "Quad.Out"), (0.8, 160), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.25, 8), (0.8, 8), (1, 0)]); K(c, "wingL", "rz", [(0, 0), (0.3, 30), (0.8, 24), (1, 0)]); K(c, "wingR", "rz", [(0, 0), (0.3, -30), (0.8, -24), (1, 0)])
        K(c, "armL", "rx", [(0, 0), (0.3, -30), (0.8, -30), (1, 0)]); K(c, "armR", "rx", [(0, 0), (0.3, -30), (0.8, -30), (1, 0)]); O(c, "body", "rz", 3, 5, 0.0, desde=0.3, hasta=0.8)
        c = clip("triste", 3.4, False, "accion"); K(c, "body", "py", [(0, 0), (0.3, -0.35), (0.85, -0.3), (1, 0)]); K(c, "body", "rx", [(0, 0), (0.3, 14), (0.85, 12), (1, 0)]); K(c, "head", "rx", [(0, 0), (0.3, -16), (0.85, -14), (1, 0)])
        K(c, "wingL", "rz", [(0, 0), (0.3, -4), (0.85, -4), (1, 0)]); K(c, "wingR", "rz", [(0, 0), (0.3, 4), (0.85, 4), (1, 0)])
        for g, k in (("armL", -1), ("armR", 1)): K(c, g, "rz", [(0, 0), (0.3, -24*k), (0.85, -22*k), (1, 0)]); K(c, g, "rx", [(0, 0), (0.3, -26), (0.85, -24), (1, 0)])
        c = clip("reir", 2.0, False, "accion"); O(c, "body", "py", 0.08, 7, 0.0, desde=0.1, hasta=0.85); aletea(c, 20, 30, 0.1, 0.85, base=8); K(c, "head", "rx", [(0, 0), (0.12, 10), (0.85, 8), (1, 0)])
        c = clip("zumbar_voz", 60/100*4, True, "accion", bpm=100, tiempos=4)   # su «voz»: zumbidos en el ritmo de lo que Lucero quiere decir (corto-corto-largo-corto)
        for i, (t0, t1) in enumerate(((0.0, 0.1), (0.15, 0.25), (0.35, 0.68), (0.78, 0.88))):
            aletea(c, 34, 34, t0, t1, base=14); O(c, "body", "py", 0.09, 6, 0.0, desde=t0, hasta=t1); O(c, "body", "rx", 6, 5, 0.0, desde=t0, hasta=t1); O(c, "head", "rx", 5, 3, 0.2, desde=t0, hasta=t1)
        K(c, "armL", "rz", [(0, 0), (0.1, -14), (0.25, 0), (0.35, -16), (0.68, -14), (0.78, 0), (0.88, -12), (1, 0)]); K(c, "armR", "rz", [(0, 0), (0.1, 14), (0.25, 0), (0.35, 16), (0.68, 14), (0.78, 0), (0.88, 12), (1, 0)])
        c = clip("idle_curiosa", 3.4, False, "accion"); K(c, "head", "ry", [(0, 0), (0.2, 26), (0.45, 26), (0.6, -22), (0.85, -22), (1, 0)]); K(c, "head", "rz", [(0, 0), (0.2, 8), (0.6, -8), (1, 0)])
        K(c, "armL", "rx", [(0, 0), (0.2, 14), (0.4, -8), (0.6, 16), (0.85, -6), (1, 0)]); K(c, "armR", "rx", [(0, 0), (0.2, -8), (0.4, 14), (0.6, -6), (0.85, 16), (1, 0)]); K(c, "body", "ry", [(0, 0), (0.25, 14), (0.6, -12), (1, 0)])
        c = clip("sentarse", 1.4, False, "accion", siguiente="sentado")      # aterriza (en la mano de Lucero, en un hombro…)
        K(c, "body", "py", [(0, 0), (0.4, -0.1), (0.8, -0.78, "Quad.Out"), (0.9, -0.72), (1, -0.74)]); aletea(c, 24, 22, 0.0, 0.7, base=12)
        K(c, "wingL", "rz", [(0.7, 0), (1, 0)]); K(c, "legL", "rx", [(0.6, 0), (0.85, -10), (1, -8)]); K(c, "legR", "rx", [(0.6, 0), (0.85, -10), (1, -8)])
        c = clip("sentado", 4.0, True, "accion"); c.pose(0, {"body": [0, 0, 0, 0, -0.74, 0], "legL": [-8, 0, 0, 0, 0, 0], "legR": [-8, 0, 0, 0, 0, 0]}); O(c, "armL", "rx", 8, 1, 0.1); O(c, "armR", "rx", 8, 1, 0.5); O(c, "head", "ry", 8, 1, 0.2)
        c = clip("levantarse_sentado", 1.0, False, "accion"); K(c, "body", "py", [(0, -0.74), (0.3, -0.8), (0.75, 0.2, "Quad.Out"), (1, 0)]); aletea(c, 28, 26, 0.2, 1.0, base=12)
        c = clip("dormir", 6.0, True, "accion"); c.pose(0, {"body": [4, 0, 0, 0, -0.74, 0], "head": [-14, 0, 0, 0, 0, 0], "armL": [-30, 0, -20, 0, 0, 0], "armR": [-30, 0, 20, 0, 0, 0]}); O(c, "body", "py", 0.02, 1, 0.0)
        c = clip("bailar", 60/110*2/T, True, "accion", bpm=110, tiempos=2); O(c, "body", "py", 0.3, 2, 0.0, base=0.15); O(c, "body", "rz", 12, 1, 0.0); O(c, "body", "rx", 8, 2, 0.1); aletea(c, 24, 20, base=10); O(c, "head", "rz", 8, 2, 0.1)
        O(c, "armL", "rz", 14, 2, 0.0, base=-14); O(c, "armR", "rz", 14, 2, 0.25, base=14)

    # ======================================================= LUCERO (gestos nuevos de historia; el resto viene del pack de la novia)

def est(nombre, G):
    """pose de estatua propia (clip «estatua» / «despertar_estatua»): los mentores no se vuelven estatua; pose neutra."""
    return {}

# ---- Fase 5: clips de historia (clips_historia_m.py)
import clips_historia_m as _HM
_extras0 = extras
def extras(nombre, sp, G, C, clip, K, O, s, brazos, baston):
    _extras0(nombre, sp, G, C, clip, K, O, s, brazos, baston)
    _HM.agregar(nombre, sp, G, C, clip, K, O, s, brazos, baston)
for _k, _v in _HM.ALIAS.items(): ALIAS.setdefault(_k, {}).update(_v)
for _k, _v in _HM.SIN_SUELO.items(): SIN_SUELO[_k] = set(SIN_SUELO.get(_k, set())) | _v
