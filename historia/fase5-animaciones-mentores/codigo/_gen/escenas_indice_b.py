# Fase 5 · ÍNDICE COMPLETO de clips por escena (C00…C20 + FB, con C04 en 25 variantes) -> roblox/EscenasClips.lua + INDICE_ESCENAS.md
# Parte de las 9 escenas de la Fase 4 (animaciones-sombra), las completa con los mentores/Lucero/Pinta/golems y añade las 12 escenas que faltaban.
import os, re, json, importlib.util, copy, math, sys
RAIZ = "/workspace/mixing-line-v5/animaciones-mentores"; SOM = "/workspace/mixing-line-v5/animaciones-sombra"
spec = importlib.util.spec_from_file_location("ei4", f"{SOM}/_gen/escenas_indice.py"); E4 = importlib.util.module_from_spec(spec); spec.loader.exec_module(E4)
sys.path.insert(0, f"{RAIZ}/_gen_golem"); import despertares as D
A, B, E = E4.A, E4.B, E4.E
ORDEN_G = sorted(D.META, key=lambda k: D.META[k][0])              # los 25 golems por capítulo = por tecla (Do3 -> Do5)

def _durs():
    d = {}
    for modulo, ruta in [(f, f"{SOM}/roblox/Clips/{f}.lua") for f in ("sombra_sordina", "sombra_batuta", "sombra_batuta_dormida", "sombra_raso", "sombra_plomo", "sombra_polilla")] + \
                        [(os.path.basename(f)[:-4], f"{RAIZ}/roblox/Clips/{os.path.basename(f)}") for f in os.listdir(f"{RAIZ}/roblox/Clips") if f.endswith(".lua")]:
        s = open(ruta).read(); d[modulo] = {m.group(1): float(m.group(2)) for m in re.finditer(r'\["([\w]+)"\] = \{dur = ([\d.]+)', s)}
    return d
DUR = _durs()
def dur(pj, clip):
    mod = E4.REPARTO_SOMBRA.get(pj) or (f"golem_{pj[6:]}" if pj.startswith("golem:") else f"mentor_{pj}")
    return DUR[mod][clip]

REPARTO = dict(E4.REPARTO_SOMBRA)
REPARTO.update({k: f"mentor_{k}" for k in ("concha", "tarabita", "diapason", "cantera", "barlovento", "pinta", "lucero", "lucero_muda")})
GOLEMS = {k: dict(modulo=f"golem_{k}", cap=v[0], nombre=v[1], tecla=v[2], balbuceo=v[3]) for k, v in D.META.items()}

ESC = {e["id"]: copy.deepcopy(e) for e in E4.ESC}
for e in ESC.values():
    e.pop("externo", None)
    for p in e["pistas"]:
        if p.pop("externo", False): p["fase3"] = True            # clip de la Fase 3 (mentores/Lucero)
def add(i, *pistas, reparto=()):
    ESC[i]["pistas"] += list(pistas)
    for r in reparto:
        if r not in ESC[i]["reparto"]: ESC[i]["reparto"].append(r)
def quitar(i, pj, clip): ESC[i]["pistas"] = [p for p in ESC[i]["pistas"] if not (p.get("pj") == pj and p.get("clip") == clip)]
def F3(p): p["fase3"] = True; return p

# ---------------------------------------------------------------- ajustes a las escenas de la Fase 4
add("C00", *[A(20.0 + 0.22*i, f"golem:{k}", "estatua", f"{GOLEMS[k]['nombre']} se vuelve piedra (en orden de teclas)", mantener=True) for i, k in enumerate(ORDEN_G)], reparto=[f"golem:{k}" for k in ORDEN_G])
add("C07", B(0.0, "lucero", "idle", "Lucero en la plaza, con la mano en el afro"), B(0.0, "pinta", "idle", "Pinta flota junto a ella"),
    A(3.2, "pinta", "asustarse", "Pinta ve la silueta y se sobresalta"), A(3.9, "pinta", "esconderse_en_el_afro", "se esconde en el afro de Lucero", mantener=True),
    A(4.0, "lucero", "cubrir_a_pinta", "Lucero la protege con la mano"), reparto=["lucero", "pinta"])
add("C11", A(0.0, "golem:arrecife", "despertar_historia", "la pinza abre un nicho y salen los peces (si ya está despierto: `explicar`)", ritmo=1.0), reparto=["golem:arrecife"])
add("C13", B(0.0, "pinta", "idle", "Pinta zumba junto a Lucero"), B(0.0, "lucero", "idle", "Lucero espera en el Escenario naranja"),
    A(18.6, "pinta", "apagarse", "Pinta se apaga: cae y las alas se aflojan", mantener=True), A(29.6, "pinta", "zumbido_que_se_apaga", "solo queda su zumbido, cada vez más bajo", mantener=True), reparto=["pinta", "lucero"])
add("C15", B(0.0, "golem:ruinas", "idle", "Golem de las Ruinas, narrador de piedra"), A(3.0, "golem:ruinas", "explicar", "presenta el mural 1"), A(18.0, "golem:ruinas", "explicar", "presenta el mural 3"), A(34.0, "golem:ruinas", "explicar", "presenta el mural 5"),
    A(44.0, "lucero", "bajar_la_cabeza", "Lucero baja la cabeza"), A(44.4, "cantera", "bajar_la_cabeza", "Maruja baja la cabeza"), reparto=["golem:ruinas", "lucero", "cantera"])
add("C18", B(0.0, "lucero_muda", "idle", "Lucero, muda, frente a Sordina"), A(30.0, "lucero_muda", "mirar_al_suelo", "la línea avanza; Lucero baja la mirada un instante"), reparto=["lucero_muda"])
add("C19", A(0.0, "lucero", "cantar_la_ultima_nota", "Lucero sostiene la última nota", bucle=True, hasta=12.0), A(12.0, "lucero", "terminar_la_nota", "la nota se acaba: baja los brazos"),
    A(17.2, "lucero", "quieta_en_el_silencio", "los 4 s de silencio de verdad: inmóvil", bucle=True, hasta=26.0), B(0.0, "pinta", "idle", "Pinta sobre el hombro de Lucero"),
    A(55.0, "lucero", "aplaudir", "aplaude", bucle=True), A(55.5, "pinta", "aplaudir_con_alas", "aplaude con las alas", bucle=True),
    E(56.0, "golems", "aplauso_uno_a_uno:feliz", "los golems aplauden uno a uno, en orden de teclas (GolemHistoria.aplauso)"), reparto=["lucero", "pinta"] + [f"golem:{k}" for k in ORDEN_G])
quitar("C20", "concha", "reir_bajito")
add("C20", E(8.0, "camara", "pm_concha_sale", "PM de Doña Concha saliendo de la concha por primera vez"), A(9.0, "concha", "salir_de_la_concha", "sale de la concha por primera vez", mantener=True),
    E(14.5, "atrezo", "mover:concha_adelante_2.6", "AL FINAL del clip: mover el modelo 2.6 studs hacia delante y soltar la acción en el mismo cuadro"),
    A(14.6, "concha", "ver_la_funcion_de_frente", "«Siempre quise ver la función de frente.»", bucle=True), F3(A(21.0, "concha", "reir_bajito", "ríe bajito, ya fuera de la concha")),
    A(17.2, "lucero", "recibir_la_batuta", "Lucero (la línea) recibe la batuta en blanco"), B(0.0, "lucero", "idle", "Lucero en la plaza al amanecer"), B(0.0, "pinta", "idle", "Pinta"),
    A(47.5, "tarabita", "mirar_al_cielo", "todos miran al cielo"), A(47.8, "diapason", "mirar_al_cielo", "todos miran al cielo"), A(48.1, "cantera", "mirar_al_cielo", "todos miran al cielo"), A(48.4, "barlovento", "mirar_al_cielo", "todos miran al cielo"),
    A(48.0, "lucero", "mirar_al_cielo", "Lucero mira al cielo"), A(52.0, "pinta", "aplaudir_con_alas", "Pinta celebra con las alas", bucle=True), reparto=["concha", "lucero", "pinta", "tarabita", "diapason", "cantera", "barlovento"])
add("FB", A(0.0, "concha", "coser_el_compas", "Doña Concha cose el compás que faltaba en el libreto"), A(5.8, "concha", "leer_la_nota", "«Si lees esto: termina bien. Con cariño. — B.»"),
    A(22.0, "concha", "aplaudir", "aplaude con el libreto", bucle=True, hasta=40.0), A(22.0, "lucero", "aplaudir", "Lucero aplaude", bucle=True, hasta=40.0), A(22.3, "tarabita", "aplaudir", "aplaude", bucle=True, hasta=40.0),
    A(22.6, "diapason", "aplaudir", "aplaude", bucle=True, hasta=40.0), A(22.9, "cantera", "aplaudir", "aplaude", bucle=True, hasta=40.0), A(23.2, "barlovento", "aplaudir", "aplaude", bucle=True, hasta=40.0),
    A(23.0, "pinta", "aplaudir_con_alas", "Pinta aplaude con las alas", bucle=True, hasta=40.0), reparto=["concha", "lucero", "pinta", "tarabita", "diapason", "cantera", "barlovento"])

# ---------------------------------------------------------------- escenas nuevas (las 12 que faltaban)
def esc(i, d, titulo, reparto, pistas): ESC[i] = dict(id=i, dur=d, titulo=titulo, reparto=reparto, pistas=pistas)
esc("C01", 25, "La plaza gris", ["lucero", "pinta"], [
  E(0.0, "camara", "pg_plaza_gris", "PG de la plaza gris, el Calderón enorme arriba"), B(0.0, "pinta", "idle", "Pinta flota"), A(0.0, "lucero", "sentada_en_la_fuente", "Lucero sentada en el borde de la fuente, tocándose el afro", bucle=True, hasta=7.6),
  E(4.0, "camara", "pm_lucero_fuente", "PM de Lucero en el borde de la fuente"), F3(A(3.0, "pinta", "zumbar_voz", "Pinta zumba")),
  A(7.4, "lucero", "ofrecer_la_mano", "tiende la mano"), A(7.8, "pinta", "posarse_en_la_mano", "Pinta se posa en su mano"), E(8.2, "camara", "pp_pinta_en_la_mano", "PP de Pinta posándose en su mano"),
  E(11.0, "camara", "la_linea_entra", "la línea entra por un lado"), A(11.0, "lucero", "levantarse_y_senalar", "«Mira. Las mariquitas se mueven.» — se pone de pie y señala el camino"),
  F3(A(16.0, "lucero", "gesto_sigue", "«Vamos.»")), F3(A(16.2, "pinta", "feliz", "Pinta, contenta")), E(18.0, "camara", "dolly_in_lucero", "DOLLY-IN en Lucero"), E(25.0, "flag", "prologo_visto", "empieza el Tutorial")])
esc("C02", 20, "«Chisss.»", ["concha", "lucero"], [
  E(0.0, "camara", "pg_escenario_apagado", "PG del Escenario apagado"), A(0.0, "concha", "cerrar_la_concha", "estado inicial: dentro de la concha polvorienta (reproducir con ritmo = 50)", ritmo=50, mantener=True),
  B(0.0, "lucero", "idle", "Lucero frente al Escenario"), E(2.0, "camara", "picado_concha", "PICADO a la concha polvorienta"), E(3.0, "sonido", "concha_cruje", "la concha cruje y se abre"),
  A(3.2, "concha", "asomar_de_la_concha", "asoma Doña Concha"), E(6.8, "camara", "pp_mano_con_tinta", "PP de la mano manchada de tinta con el libreto"), A(7.0, "concha", "chisss", "«Chisss. Que hay función.»"),
  F3(A(8.0, "lucero", "escuchar", "Lucero escucha")), F3(A(9.6, "concha", "idle_mirar", "mira a Lucero", ritmo=1.5)), A(11.0, "concha", "buscar_pagina", "«Esa página la tenía yo… ¿dónde la dejé?»", ritmo=1.2),
  F3(A(14.4, "concha", "reir_bajito", "ríe bajito")), A(16.6, "concha", "cerrar_la_concha", "y cierra la concha", ritmo=1.5, mantener=True), E(20.0, "flag", "concha_conocida", "se abre el Acto I")])
esc("C03", 25, "Primera tecla", ["golem:compas", "concha", "lucero"], [
  E(0.0, "camara", "pg_plaza", "PG de la plaza"), B(0.0, "golem:compas", "idle", "el Compás, ya despierto en su sala del piano"), B(0.0, "lucero", "idle", "Lucero"), B(0.0, "concha", "idle", "Concha"),
  E(3.0, "camara", "picado_gran_teclado", "PICADO al Gran Teclado (25 teclas grises)"), A(4.0, "lucero", "asombro", "Lucero se asombra"), E(8.0, "camara", "pp_primera_tecla", "PP de la primera tecla que se hunde"),
  E(8.6, "sonido", "nota:Do3", "suena el Do"), E(8.8, "vfx", "mancha_de_color", "una mancha de color corre por la plaza: el suelo se vuelve nogal y latón"), E(12.0, "camara", "dolly_fila", "DOLLY por la fila de teclas"),
  B(13.0, "golem:compas", "caminar", "el Compás sale de la sala del piano", vel=2.4), A(16.5, "golem:compas", "saludar", "su reverencia", ritmo=1.0), E(17.0, "sonido", "babble:compas", "«¡Pa-pa-RAM, tin-tin-TÍN!» y señala las otras 24 teclas"),
  A(20.0, "concha", "contar_con_la_mano", "«Faltan veinticuatro.»"), E(25.0, "flag", "tecla_1", "estado 1 del Escenario")])
esc("C05", 25, "El primer Dúo", ["lucero", "golem:cerezo", "pinta"], [
  E(0.0, "camara", "pg_cerezo", "PG del cerezo"), B(0.0, "golem:cerezo", "idle", "el Golem del Cerezo, quieto"), B(0.0, "lucero", "idle", "Lucero"), B(0.0, "pinta", "idle", "Pinta"), E(3.0, "camara", "orbita_lucero_linea", "ÓRBITA lenta alrededor de Lucero y la línea"),
  F3(A(2.0, "lucero", "tararear", "tararea, la línea responde", bucle=True, hasta=6.0)), A(6.0, "lucero", "llamar_a_la_linea", "«Otra vez. Tú pones el compás, yo la nota.»"), E(9.4, "camara", "pp_mano_y_hilo", "PP de la mano de Lucero y el hilo de la línea"),
  F3(A(10.0, "lucero", "tocar_nota", "toca la nota; suena junto con la línea")), E(10.6, "vfx", "petalos_caen", "los pétalos caen solo cuando suenan juntas"), F3(A(11.0, "golem:cerezo", "feliz", "el cerezo suspira")),
  E(14.0, "camara", "picado_cielo", "PICADO al cielo"), A(14.2, "lucero", "mirar_al_cielo", "mira al Calderón"), E(16.0, "vfx", "calderon_grieta", "una grieta de luz cruza el arco gris y se cierra"), E(16.0, "sonido", "crac", "el cielo hace «crac»"), E(25.0, "flag", "duo_presentado", "duo_presentado")])
esc("C06", 30, "Primer Pulso", ["lucero", "pinta"], [
  E(0.0, "camara", "picado_espiral", "subida en PICADO por la espiral de plataformas"), B(0.0, "lucero", "caminar", "sube la Torre del Ritmo", vel=3.0), B(0.0, "pinta", "caminar", "Pinta vuela a su lado", vel=3.0),
  E(9.0, "camara", "pg_mundo_calderon", "llega arriba: PG de todo el mundo, el Calderón enorme al fondo"), B(10.0, "lucero", "idle", "se detiene"), B(10.0, "pinta", "idle", "Pinta"),
  E(14.0, "camara", "pp_cartel", "PP del cartel: «Gran Función de Despedida. Mañana, última nota.»"), A(12.0, "lucero", "leer_cartel", "«Eso ya estaba escrito.»"),
  E(20.0, "camara", "contra_linea_pulso", "CONTRA de la línea lanzando un pulso"), E(21.0, "vfx", "pulso_de_luz", "el pulso de luz cruza el mundo"), A(21.4, "lucero", "asombro", "las estatuas tiemblan"), E(22.0, "vfx", "estatuas_tiemblan", "todas las estatuas tiemblan"), E(30.0, "flag", "primer_pulso", "Página 1")])
esc("C08", 20, "La cabina", ["tarabita"], [
  E(0.0, "camara", "pg_canon", "PG del cañón"), E(2.0, "camara", "pan_cable", "PAN lateral siguiendo el cable"), E(5.0, "modelo", "cabina_llega_sola", "la cabina vacía llega sola"), E(7.0, "camara", "pp_tarabita_manivela", "PP de Tarabita girando la manivela"),
  A(0.0, "tarabita", "girar_manivela", "gira la manivela; la polea del sombrero gira", bucle=True, hasta=9.0), A(9.0, "tarabita", "llamar_a_montar", "«¡Móntate, mija, que el cable aguanta!»"),
  A(13.0, "tarabita", "escuchar_el_cable", "(bajito) «Del otro lado se oye algo.»"), F3(A(17.0, "tarabita", "senalar_al_otro_lado", "señala al otro lado", ritmo=1.3)), E(20.0, "flag", "cabina_vista", "Acto II")])
esc("C09", 25, "Cabina llena", ["tarabita", "golem:compas"], [
  E(0.0, "camara", "pg_cielo", "PG del cielo: la cabina cruza el arco del Calderón"), A(0.0, "tarabita", "girar_manivela", "gira la manivela", bucle=True, hasta=12.0), B(0.0, "golem:compas", "idle", "el Compás espera en la plaza"),
  E(8.0, "camara", "pm_cabina_10_golems", "PM de la cabina con los 10 golems asomados"), E(12.0, "camara", "dolly_in_compas", "llegada: DOLLY-IN al Compás"), A(12.0, "tarabita", "frenar_cabina", "frena la cabina en la plaza"),
  A(14.0, "golem:compas", "saludar", "baja la mano para recibirlos: «¡Pa-pa-RAM!»"), E(14.5, "sonido", "babbles_golems", "los golems le contestan cada uno con su balbuceo"), A(18.0, "tarabita", "presentar_cabina", "«Vean pues.»"), E(25.0, "flag", "cabina_llena", "")])
esc("C10", 20, "La Corchea", ["diapason"], [
  E(0.0, "camara", "pg_mar_quieto", "PG del mar quieto"), B(0.0, "diapason", "idle", "la Capitana en la proa"), E(2.0, "camara", "contra_capitana_proa", "CONTRA de la capitana en la proa"), A(2.5, "diapason", "pie_en_la_proa", "bota sobre la borda", bucle=True, hasta=7.5),
  E(7.6, "camara", "pp_diapason_bota", "PP del diapasón al golpear la bota"), A(7.5, "diapason", "golpear_la_bota", "golpea el diapasón contra la bota"), E(9.0, "vfx", "anillos_vibracion", "anillos de vibración corren por el agua y la afinan"),
  A(11.3, "diapason", "afinar_el_mar", "«¡La mar también tiene su La!»"), F3(A(15.4, "diapason", "carcajada", "(carcajada)")), E(16.0, "sonido", "mar_afinado", "las olas suenan: el mar entero afinado"), E(20.0, "flag", "corchea_vista", "")])
esc("C12", 25, "«Era un buen hombre»", ["diapason", "lucero"], [
  E(0.0, "camara", "pg_manglar_atardecer", "PG del manglar al atardecer"), A(0.0, "diapason", "quedarse_mirando_el_mar", "la Capitana de espaldas al mar", bucle=True, hasta=7.5), B(0.0, "lucero", "idle", "Lucero"),
  E(4.0, "camara", "pm_capitana_espaldas", "PM de la Capitana de espaldas al mar"), A(7.5, "diapason", "decir_con_pena", "«Era un buen hombre. Solo tenía miedo.»"), A(12.6, "lucero", "preguntar", "«¿De qué?»"),
  E(13.0, "camara", "pp_lucero_suelo", "PP de Lucero mirando al suelo"), A(16.8, "diapason", "decir_con_pena", "«De que se acabara.»", ritmo=1.15), A(19.4, "lucero", "mirar_al_suelo", "baja la mirada", mantener=True), E(25.0, "flag", "buen_hombre", "")])
esc("C14", 30, "El Foso", ["cantera", "lucero_muda"], [
  E(0.0, "camara", "pg_escenario_noche", "PG del Escenario de noche"), B(0.0, "cantera", "idle", "Maruja Cantera junto a la trampilla"), B(0.0, "lucero_muda", "idle", "Lucero (muda)"),
  E(3.0, "camara", "picado_trampilla", "PICADO a la trampilla"), E(5.0, "camara", "pm_cantera_golpeando", "PM de Cantera golpeando"), A(5.5, "cantera", "toques_tac", "«tac, tac-tac, tac» (pulsos de luz sobre la piedra)"), E(6.5, "vfx", "pulsos_de_luz_en_piedra", "los toques dejan pulsos de luz"),
  A(9.6, "lucero_muda", "entender_toques", "Lucero los entiende y asiente"), A(13.0, "cantera", "toques_tac", "otra frase de toques", ritmo=1.2), A(16.5, "cantera", "invitar_a_bajar", "señala la escalera con la lámpara"),
  B(20.0, "cantera", "caminar", "baja la escalera", vel=2.2), E(23.0, "camara", "pp_ojo_laton_tictac", "PP del ojo de latón de Tictac que se abre"), E(24.5, "sonido", "tictac_llegan_tarde", "Tictac: «Llegan tarde. Pero llegan.»"),
  F3(A(25.0, "lucero_muda", "asentir", "asiente")), E(30.0, "flag", "foso_visto", "")])
esc("C16", 35, "«Sigue.»", ["lucero_muda", "lucero", "pinta", "cantera"], [
  E(0.0, "camara", "pm_lucero", "PM de Lucero"), B(0.0, "lucero_muda", "idle", "Lucero, muda"), B(0.0, "pinta", "idle", "Pinta"), B(0.0, "cantera", "idle", "Cantera"),
  A(1.0, "lucero_muda", "intentar_cantar", "abre la boca: nada"), E(3.0, "camara", "pp_boca", "PP de su boca"), E(7.0, "camara", "pp_pinta_zumbando", "PP de Pinta zumbando a ritmo"), A(6.0, "pinta", "zumbar_a_ritmo", "Pinta zumba a pulso"),
  E(9.5, "camara", "pm_las_dos", "PM de las dos juntas"), F3(A(10.0, "lucero_muda", "tararear", "tararea, primero bajito", bucle=True, hasta=14.0)), E(13.4, "modelo", "lucero_muda->lucero", "vuelve la voz: Mentor.reemplazar(lucero_muda, a, \"lucero\")"),
  A(14.0, "lucero", "cantar_sigue", "«Sigue.»"), A(14.0, "pinta", "volver_a_brillar", "Pinta recupera el color"), E(14.4, "vfx", "pinta_recupera_color", ""), E(15.0, "sonido", "voz_de_lucero", "su voz"),
  A(19.5, "cantera", "golpe_unico", "Cantera golpea la roca una sola vez"), E(21.0, "vfx", "fieltro_cae_lluvia_gris", "el fieltro del techo cae como lluvia gris"), E(21.5, "camara", "picado_techo_se_derrite", "PICADO al techo que se derrite"),
  F3(A(24.0, "lucero", "feliz", "sonríe")), E(35.0, "flag", "lucero_voz", "")])
esc("C17", 40, "Los veinticinco", ["golem:compas", "concha", "tarabita", "diapason", "cantera", "barlovento", "lucero", "pinta"], [
  E(0.0, "camara", "pg_plaza", "PG de la plaza"), B(0.0, "lucero", "idle", "Lucero"), B(0.0, "pinta", "idle", "Pinta"), E(3.0, "camara", "dolly_25_teclas", "recorrido DOLLY por las 25 teclas, cada golem tocando su tecla")] +
  [x for i, k in enumerate(ORDEN_G) for x in (A(4.0 + 0.95*i, f"golem:{k}", "feliz", f"{GOLEMS[k]['nombre']} toca su tecla"), E(4.2 + 0.95*i, "sonido", f"nota:{GOLEMS[k]['tecla']}", f"suena {GOLEMS[k]['tecla']}"))] +
  [A(28.5, "golem:compas", "saludar", "«¡Pa-pa-RAM!»"), A(29.0, "concha", "ya_casi", "«Ya casi.»"), E(31.0, "camara", "pg_todos_juntos", "PG de todos juntos"),
   A(31.0, "tarabita", "aplaudir", "aplaude", bucle=True, hasta=40.0), A(31.4, "diapason", "aplaudir", "aplaude", bucle=True, hasta=40.0), A(31.8, "cantera", "aplaudir", "aplaude", bucle=True, hasta=40.0), A(32.2, "barlovento", "aplaudir", "aplaude", bucle=True, hasta=40.0),
   A(32.0, "lucero", "aplaudir", "Lucero aplaude", bucle=True, hasta=40.0), A(32.4, "pinta", "aplaudir_con_alas", "Pinta aplaude", bucle=True, hasta=40.0),
   E(35.0, "vfx", "silueta_dorada_directora", "al fondo, la silueta dorada de la Directora dentro del Calderón"), E(40.0, "flag", "veinticinco_vistos", "")])

# ---------------------------------------------------------------- C04: plantilla de despertar (25 variantes por datos)
T0 = 3.2                                      # segundos de planos previos (pg_lugar, contra_cara)
DESP = {}
for k in ORDEN_G:
    d0 = dur(f"golem:{k}", "despertar_historia"); r = round(max(1.0, d0/5.6), 2); d1 = d0/r; df = dur(f"golem:{k}", "feliz")
    cap, nombre, tecla, babble, gesto = D.META[k]
    p = [E(0.0, "camara", "pg_lugar", f"PG del lugar con {nombre} de piedra"), A(0.0, f"golem:{k}", "estatua", "estatua de piedra", mantener=True, bucle=True), E(1.6, "camara", "contra_cara", "PICADO/CONTRA lento hacia su cara"),
         E(T0, "camara", "pm_despertar", "PM: abre los ojos y hace su clip de despertar"), A(T0, f"golem:{k}", "despertar_historia", gesto, ritmo=r), E(T0 + 0.3*d1, "ojos", "encender", "se le encienden los ojos"),
         E(T0 + 0.55*d1, "sonido", f"babble:{k}", f"balbuceo: {babble}")]
    for f, ev, val in D.VFX.get(k, []): p.append(E(T0 + f*d1, ev, val, "efecto propio del despertar"))
    tf = T0 + d1 + 0.2
    p += [A(tf, f"golem:{k}", "feliz", "su gesto de «feliz»: mira a la línea", ritmo=r), A(tf + 0.4, "lucero", "asentir", "Lucero asiente"), E(tf + df/r + 0.3, "camara", "corte_tecla", "CORTE en el golpe: su tecla se hunde en el Gran Teclado"),
          E(tf + df/r + 0.3, "sonido", f"nota:{tecla}", f"suena {tecla}"), E(tf + df/r + 1.4, "flag", f"despertar_{k}", "")]
    DESP[k] = dict(id=f"C04:{k}", dur=round(tf + df/r + 1.6, 1), titulo=f"Despertar · {nombre}", golem=f"golem:{k}", cap=cap, tecla=tecla, balbuceo=babble, ritmo=r, reparto=[f"golem:{k}", "lucero"], pistas=p)
ESC["C04"] = dict(id="C04", dur=14, titulo="Despertar de golem (plantilla, 25 variantes)", plantilla=True, variantes="DESPERTAR", reparto=["golem:<clave>", "lucero"], pistas=[
    E(0.0, "camara", "pg_lugar", "(1) PG del lugar con el golem de piedra"), E(1.6, "camara", "contra_cara", "(2) PICADO/CONTRA lento hacia su cara"), E(T0, "camara", "pm_despertar", "(3) PM: abre los ojos y hace su clip de despertar (`despertar_historia`)"),
    A(T0, "golem:<clave>", "despertar_historia", "clip propio del golem (ver DESPERTAR[clave])"), A(T0 + 5.5, "golem:<clave>", "feliz", "su gesto de feliz, mira a la línea"), E(T0 + 8.0, "camara", "corte_tecla", "(4) CORTE en el golpe: su tecla se hunde y suena su nota")])

ORDEN = ["C00", "C01", "C02", "C03", "C04", "C05", "C06", "C07", "C08", "C09", "C10", "C11", "C12", "C13", "C14", "C15", "C16", "C17", "C18", "C19", "C20", "FB"]
for i in ESC: ESC[i]["pistas"] = sorted(ESC[i]["pistas"], key=lambda p: (p["t"], p["tipo"] != "base"))
lua = E4.lua
def escribir():
    out = ["--!strict", "--[[ EscenasClips · ÍNDICE COMPLETO (Fase 5). Reemplaza al de la Fase 4 (superconjunto). 22 escenas: C00…C20 + FB, con C04 en 25 variantes (DESPERTAR).",
           "  Escena -> { dur, reparto, pistas }.  pista: t (s), tipo = accion | base | evento, pj, clip, ritmo, hasta, mantener, bucle, fase3, nota.  evento: ev (camara|sonido|vfx|flag|modelo|atrezo|ojos|golems), valor.",
           "  pj: sordina, batuta, batuta_dormida, raso, plomo, polilla, concha, tarabita, diapason, cantera, barlovento, pinta, lucero, lucero_muda, golem:<clave>.",
           "  REPARTO[pj] = módulo de clips; GOLEMS[clave] = datos del golem. Reproducir con Sombra.escena(id, actores) (id = \"C04:compas\" para una variante: ver ReproductorEscena en GolemHistoria.escena).",
           "  Generado por animaciones-mentores/_gen/escenas_indice_b.py ]]", "local M = {}", "M.REPARTO = " + lua(REPARTO), "M.GOLEMS = " + lua(GOLEMS), "M.ORDEN_GOLEMS = " + lua(ORDEN_G), "M.ESCENAS = {"]
    for i in ORDEN:
        e = dict(ESC[i]); out.append("\t[" + json.dumps(i) + "] = " + lua(e, 1) + ",")
    out += ["}", "M.DESPERTAR = {"]
    for k in ORDEN_G: out.append("\t[" + json.dumps(k) + "] = " + lua(DESP[k], 1) + ",")
    out += ["}", "M.MUDOS = " + lua(E4.MUDOS), "M.MUDOS_NOTA = " + json.dumps(E4.MUDOS_NOTA, ensure_ascii=False), "M.ORDEN = " + lua(ORDEN), "return M", ""]
    open(f"{RAIZ}/roblox/EscenasClips.lua", "w").write("\n".join(out))
    def fila(p):
        if p["tipo"] == "evento": return f"| {p['t']:g} | — | *evento* `{p['ev']}`: {p['valor']} | {p['nota']} |"
        ex = (" 🔁" if p.get("bucle") else "") + (f" ⏹{p['hasta']:g}" if "hasta" in p else "") + (f" ×{p['ritmo']}" if "ritmo" in p else "") + (" *(Fase 3)*" if p.get("fase3") else "") + (" (base)" if p["tipo"] == "base" else "")
        return f"| {p['t']:g} | {p['pj']} | `{p['clip']}`{ex} | {p['nota']} |"
    md = ["# Índice de clips por escena · COMPLETO (Fases 4 + 5)", "", "22 escenas (C00…C20 + Final B) y las **25 variantes** de C04. `t` = segundos desde el inicio de la escena · 🔁 bucle · ⏹ corte (`hasta`) · ×ritmo · *(Fase 3)* = clip que ya existía en los mentores/Lucero.", "",
          "Actores (`pj`): sordina, batuta, batuta_dormida, raso, plomo, polilla *(Fase 4)* · concha, tarabita, diapason, cantera, barlovento, pinta, lucero, lucero_muda, golem:<clave> *(Fase 5)*.", ""]
    for i in ORDEN:
        e = ESC[i]; md += [f"## {i} · {e['titulo']} ({e['dur']} s)", "", f"Reparto: {', '.join(e['reparto'])}", "", "| t | quién | clip | qué pasa |", "|---|---|---|---|"] + [fila(p) for p in e["pistas"]] + [""]
    md += ["## C04 · las 25 variantes de despertar", "", "Misma plantilla de 4 planos; cada golem usa su clip `despertar_historia` (propio), su balbuceo y su nota. `ritmo` = aceleración para que ninguno pase de ~14 s.", "", "| Cap. | Golem | Tecla | Balbuceo | Duración escena | Ritmo del clip | Qué hace al despertar |", "|---|---|---|---|---|---|---|"]
    for k in ORDEN_G: v = DESP[k]; md.append(f"| {v['cap']} | {D.META[k][1]} | {v['tecla']} | {v['balbuceo']} | {v['dur']} s | ×{v['ritmo']} | {D.META[k][4]} |")
    md += ["", "## Mudos en niveles y lobby (no son escenas)", "", "| Mudo | situación → clip |", "|---|---|"] + [f"| {k} | " + " · ".join(f"{a} → `{b}`" for a, b in v.items()) + " |" for k, v in E4.MUDOS.items()] + ["", E4.MUDOS_NOTA, ""]
    open(f"{RAIZ}/INDICE_ESCENAS.md", "w").write("\n".join(md))
    n = sum(len(e["pistas"]) for e in ESC.values()); nd = sum(len(v["pistas"]) for v in DESP.values())
    print("EscenasClips.lua:", len(ORDEN), "escenas,", n, "pistas (+", len(DESP), "variantes de C04 con", nd, "pistas)")
if __name__ == "__main__": escribir()
