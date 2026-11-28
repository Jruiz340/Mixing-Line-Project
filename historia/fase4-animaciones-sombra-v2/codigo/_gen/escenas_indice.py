# Índice de clips por escena (C00…FB) para Sordina, los Mudos y Batuta  ->  roblox/EscenasClips.lua  +  INDICE_ESCENAS.md
# Cada pista: t = segundo de inicio dentro de la escena; ritmo = multiplicador de velocidad; hasta = corte forzado; mantener = deja la pose al terminar.
# `externo` = clips de la Fase 3 (Lucero, Concha…) que se citan para sincronizar; no se regeneran aquí.
import os, json
RAIZ = "/workspace/mixing-line-v5/animaciones-sombra"
def A(t, pj, clip, nota, **k): return dict(tipo="accion", t=t, pj=pj, clip=clip, nota=nota, **k)
def B(t, pj, clip, nota, **k): return dict(tipo="base", t=t, pj=pj, clip=clip, nota=nota, **k)
def E(t, ev, valor, nota, **k): return dict(tipo="evento", t=t, ev=ev, valor=valor, nota=nota, **k)
REPARTO_SOMBRA = {"sordina": "sombra_sordina", "batuta": "sombra_batuta", "batuta_dormida": "sombra_batuta_dormida", "raso": "sombra_raso", "plomo": "sombra_plomo", "polilla": "sombra_polilla"}
ESC = [
 dict(id="C00", dur=30, titulo="Apertura: «La nota última»", reparto=["batuta", "sordina"], pistas=[
   A(0.0, "batuta", "dirigir_acorde_final", "la Directora dirige el acorde final, crescendo (8 s)"),
   B(0.0, "sordina", "idle", "Sordina de espaldas, quieto junto a la cuerda del telón"),
   A(6.0, "sordina", "mirar_reloj", "mira su reloj sin agujas y cierra los ojos"),
   A(8.0, "batuta", "acorde_sostenido", "el acorde se sostiene", bucle=True, hasta=14.0),
   A(10.0, "sordina", "bajar_telon_a_medias", "baja el telón a medias… y lo detiene (el temblor al final es de la mano)", mantener=True),
   E(13.8, "sonido", "acorde_no_se_apaga", "Sordina detiene el telón; el acorde NO se apaga"),
   A(14.0, "batuta", "corte_de_golpe", "ella corta el compás; nada se apaga"),
   A(16.0, "batuta", "no_se_apaga", "extrañada: el acorde sigue sonando"),
   E(20.0, "vfx", "golems_a_piedra", "los 25 golems se vuelven piedra en orden de teclas (VFX de escena)"),
   E(26.0, "camara", "calderon_baja", "baja el Calderón: se corta todo menos una nota aguda"),
 ]),
 dict(id="C07", dur=15, titulo="Una silueta", reparto=["sordina", "raso", "plomo", "polilla"], pistas=[
   B(0.0, "sordina", "idle", "cono torcido y capa de telón, lejísimos, entre la niebla"),
   A(0.5, "sordina", "idle_vigilante", "quieto, la cabeza vuelta hacia la plaza", bucle=True, hasta=9.0),
   A(1.0, "sordina", "girar_hacia_la_plaza", "vuelve el cono despacio hacia la cámara", mantener=True),
   A(0.0, "polilla", "volar_en_circulo", "una polilla revolotea entre los trapos", bucle=True, hasta=15.0),
   A(2.0, "raso", "cubrir", "un Mudo cubre un farol con un trapo gris"),
   A(4.5, "plomo", "cubrir", "otro Mudo tapa un banco"),
   A(8.5, "sordina", "apagar", "apaga una luz del Escenario con el apagavelas"),
   E(11.2, "vfx", "luz_escenario_off", "se apaga una luz del Escenario"),
   E(12.0, "flag", "sordina_visto", "marca el flag al terminar"),
 ]),
 dict(id="C11", dur=30, titulo="El recuerdo del arrecife", reparto=["sordina"], pistas=[
   B(0.0, "sordina", "idle", "recuerdo en sepia (la imagen es de Sordina, esa noche)"),
   E(5.0, "vfx", "recuerdo_sepia", "borde redondeado y tono sepia desaturado"),
   A(6.0, "sordina", "bajar_telon_despacio", "baja el telón despacio, con las manos temblando", mantener=True),
   A(18.0, "sordina", "escuchar", "se queda un segundo escuchando el silencio"),
   E(22.0, "camara", "pp_ojos", "CORTE al primer plano de sus ojos de luz"),
 ]),
 dict(id="C13", dur=40, titulo="Un dedo de fieltro", reparto=["sordina"], externo={"lucero": "mentor_lucero", "lucero_muda": "mentor_lucero_muda", "pinta": "mentor_pinta"}, pistas=[
   B(2.0, "sordina", "caminar", "aparece y se desliza sin tocar el suelo (velocidad 3.4)", vel=3.4),
   B(9.5, "sordina", "idle", "se detiene frente a Lucero"),
   A(10.5, "sordina", "mirar_a_lucero", "se inclina despacio hacia ella", mantener=True),
   A(8.0, "lucero", "escuchar", "Lucero lo escucha llegar", externo=True),
   A(14.0, "sordina", "acercar_dedo", "el disco de fieltro hacia los labios de Lucero"),
   E(17.6, "sonido", "soplo_fieltro", "«Shhh.» (burbuja gris sin lacre)"),
   E(18.5, "vfx", "pinta_gris", "Pinta se apaga: gris"),
   A(22.0, "sordina", "quedate", "«Quédate.»"),
   E(23.0, "modelo", "lucero->lucero_muda", "cambio de variante: Mentor.reemplazar(lucero, a, \"lucero_muda\")"),
   A(25.0, "lucero_muda", "tocar_labios", "Lucero abre la boca y no sale sonido", externo=True),
   A(27.0, "sordina", "pedir_perdon", "inclina el cono, como pidiendo perdón"),
   E(29.5, "sonido", "musica_se_corta", "la música se corta; solo queda el zumbido de Pinta, cada vez más bajo"),
   B(32.0, "sordina", "caminar", "se va deslizando", vel=1.6),
   A(32.0, "sordina", "alejarse_lento", "mirando atrás mientras se aleja", bucle=True),
   E(40.0, "flag", "lucero_muda", "flag lucero_muda; Acto IV; Foso"),
 ]),
 dict(id="C15", dur=50, titulo="Seis piedras (murales)", reparto=["batuta", "sordina"], pistas=[
   A(3.0, "batuta", "marcar_compas", "mural 1: la Directora dirige y los golems tocan", bucle=True, hasta=10.5),
   A(10.5, "sordina", "bajar_telon_despacio", "mural 2: baja el telón cada noche", ritmo=1.35),
   A(16.5, "sordina", "sonreir_al_silencio", "…y sonríe al silencio", ritmo=1.3),
   E(18.0, "camara", "mural_3", "mural 3: el cartel «Última Función» (sin personajes)"),
   A(26.0, "sordina", "manos_en_la_cabeza", "mural 4: Sordina con las manos en la cabeza"),
   A(34.0, "batuta", "corte_de_golpe", "mural 5: el Calderón baja y los golems se vuelven piedra"),
   E(41.0, "camara", "mural_6", "mural 6: un hilo de luz sale corriendo por la puerta"),
 ]),
 dict(id="C18", dur=45, titulo="El Calderón", reparto=["sordina"], externo={"lucero": "mentor_lucero_muda"}, pistas=[
   B(0.0, "sordina", "idle", "teatro de fieltro gris; Sordina junto al telón a medio bajar"),
   A(6.0, "sordina", "quedate", "«Quédate.»"),
   A(10.0, "lucero_muda", "negar", "«No.» (Lucero niega con la cabeza)", externo=True),
   A(14.0, "sordina", "apagar_dudando", "baja el apagavelas sobre la luz… y no la apaga"),
   E(18.1, "vfx", "luz_no_se_apaga", "la luz sigue encendida"),
   A(22.0, "sordina", "para_que_terminar", "«¿Para qué terminar?»"),
   E(26.0, "camara", "linea_avanza", "la línea avanza"),
 ]),
 dict(id="C19", dur=60, titulo="La última nota", reparto=["batuta_dormida", "batuta", "sordina"], pistas=[
   B(0.0, "batuta_dormida", "estatua", "Madama Batuta, estatua dorada dentro del Calderón"),
   B(0.0, "sordina", "idle", "Sordina de pie"),
   E(14.0, "sonido", "silencio_4s", "la nota se acaba: 4 s de silencio de verdad"),
   A(12.0, "batuta_dormida", "latido_dorado", "un latido apenas visible bajo el bronce", bucle=True, hasta=22.0),
   A(22.0, "batuta_dormida", "despertar_estatua", "la estatua despierta"),
   E(26.0, "modelo", "batuta_dormida->batuta", "el bronce se vuelve bata burdeos (fundido; Sombra.estatua + cambio de modelo)"),
   A(26.0, "batuta", "abrir_los_ojos", "despierta y sonríe"),
   A(30.0, "batuta", "agradecer", "«Gracias por escuchar hasta el final.»"),
   A(35.5, "sordina", "inclinar_cono", "Sordina, de pie, inclina el cono"),
   A(40.0, "sordina", "sentir_el_final", "«…Qué hermoso. Se acabó. Y no duele.»"),
   A(47.0, "sordina", "soltar_apagavelas", "deja ir el apagavelas"),
   E(48.5, "atrezo", "soltar:apagavelas", "separar la pieza del puño y dejarla caer al suelo"),
   A(50.5, "sordina", "sentarse_en_la_butaca", "se sienta en la primera butaca (encadena sentado_escuchando)"),
   A(55.0, "batuta", "aplaudir", "los animales aplauden; ella también", bucle=True),
 ]),
 dict(id="C20", dur=60, titulo="Bis", reparto=["batuta", "sordina"], externo={"concha": "mentor_concha"}, pistas=[
   B(0.0, "sordina", "sentado", "Sordina, Guardián del Descanso, en la primera butaca"),
   A(0.0, "sordina", "sentado_escuchando", "escuchando todo el epílogo", bucle=True),
   A(4.0, "batuta", "mirar_al_cielo", "amanece en la plaza"),
   A(14.0, "concha", "reir_bajito", "Doña Concha sale de la concha por primera vez", externo=True),
   A(16.0, "batuta", "entregar_batuta", "entrega la batuta en blanco", mantener=False),
   E(19.0, "atrezo", "transferir:baton_blanca", "la batuta pasa de Batuta a la línea (Lucero)"),
   A(24.0, "batuta", "decir_sabio", "«Una canción que termina deja sitio a la siguiente.»"),
   A(30.0, "batuta", "mirar_a_la_linea", "«No eras la única nota. Eras la que no se quedó quieta.»"),
   A(40.0, "batuta", "abrir_mangas", "créditos: las mangas se abren como alas"),
   A(48.0, "batuta", "mirar_al_cielo", "órbita final de todos mirando al cielo"),
 ]),
 dict(id="FB", dur=40, titulo="Un compás de silencio (Final B)", reparto=["batuta", "sordina"], pistas=[
   B(0.0, "sordina", "sentado", "Sordina sentado en la primera butaca"),
   A(0.5, "sordina", "levantarse_sentado", "se levanta"),
   A(4.0, "batuta", "tender_la_batuta", "le tiende la batuta a Sordina"),
   A(6.0, "sordina", "tomar_la_batuta", "la toma con la mano temblorosa"),
   E(7.5, "atrezo", "transferir:batuta", "la batuta pasa al puño derecho de Sordina"),
   A(11.0, "batuta", "observar_silencio", "ella lo mira, inmóvil, las manos al pecho"),
   A(12.0, "sordina", "dirigir_silencio", "dirige un compás de silencio: el temblor se apaga, 4 s inmóvil, corte seco"),
   E(16.5, "sonido", "silencio_dirigido_4s", "todo el teatro calla A PROPÓSITO (4 s)"),
   A(22.0, "batuta", "aplaudir", "estalla el aplauso", bucle=True, hasta=40.0),
   A(22.5, "sordina", "inclinar_cono", "Sordina inclina el cono ante el aplauso"),
   E(22.5, "sonido", "aplauso_sala", "estalla el aplauso"),
 ]),
]
# uso en NIVELES / lobby (no son escenas): qué clip usar para cada situación de los Mudos
MUDOS = {
  "raso":    dict(aparece="emerger", marcha="caminar", marcha_con_trapo="arrastrar_trapo", cubrir="cubrir", vigila="idle_vigilar", curioso="mirar_curioso", acierto="estremecerse", se_va="deshacerse_en_pelusa"),
  "plomo":   dict(aparece="emerger", marcha="caminar", marcha_con_trapo="arrastrar_trapo", cubrir="cubrir", vigila="idle_vigilar", curioso="mirar_curioso", acierto="estremecerse", tramo_lento="aplastar_paso", cansado="cansarse", se_va="deshacerse_en_pelusa"),
  "polilla": dict(aparece="emerger", vuelo="volar", revolotea="volar_en_circulo", come="comer_color", alarma="aletear_fuerte", vigila="idle_vigilar", curioso="mirar_curioso", acierto="estremecerse", se_va="deshacerse_en_pelusa"),
}
MUDOS_NOTA = "Al acertar el compás: estremecerse (0,3 s) y luego deshacerse_en_pelusa (3,4 s). La pelusa/transparencia y el vuelo como semillas los pone el VFX; el modelo se destruye al terminar el clip."

def lua(v, ind=0):
    if isinstance(v, bool): return "true" if v else "false"
    if isinstance(v, (int, float)): return repr(round(v, 3)) if isinstance(v, float) else str(v)
    if isinstance(v, str): return json.dumps(v, ensure_ascii=False)
    pad = "\t"*(ind + 1)
    if isinstance(v, list):
        if all(not isinstance(x, (dict, list)) for x in v): return "{ " + ", ".join(lua(x) for x in v) + " }"
        return "{\n" + "".join(pad + lua(x, ind + 1) + ",\n" for x in v) + "\t"*ind + "}"
    if isinstance(v, dict):
        items = [f"{k} = {lua(x, ind + 1)}" if k.isidentifier() else f"[{json.dumps(k)}] = {lua(x, ind + 1)}" for k, x in v.items()]
        if all(not isinstance(x, (dict, list)) or (isinstance(x, list) and all(not isinstance(y, (dict, list)) for y in x)) for x in v.values()) and sum(len(i) for i in items) < 170:
            return "{ " + ", ".join(items) + " }"
        return "{\n" + "".join(pad + i + ",\n" for i in items) + "\t"*ind + "}"
def escribir():
    out = ["--!strict", "--[[ EscenasClips · Fase 4. Índice de clips de Sordina, los Mudos y Batuta por escena (biblia 8.3).",
           "  Escena -> { dur, reparto, externo, pistas }.  pista: t (s), tipo = accion | base | evento, pj, clip, ritmo, hasta, mantener, bucle, nota.",
           "  Generado por animaciones-sombra/_gen/escenas_indice.py. Usar con Sombra.escena(id, actores, opciones) (ver Sombra.lua). ]]",
           "local M = {}", "M.REPARTO = " + lua(REPARTO_SOMBRA), "M.ESCENAS = {"]
    for e in ESC:
        e = dict(e); e["pistas"] = sorted(e["pistas"], key=lambda p: (p["t"], p["tipo"] != "base"))
        out.append("\t[" + json.dumps(e["id"]) + "] = " + lua(e, 1) + ",")
    out += ["}", "M.MUDOS = " + lua(MUDOS), "M.MUDOS_NOTA = " + json.dumps(MUDOS_NOTA, ensure_ascii=False),
            "M.ORDEN = { " + ", ".join(json.dumps(e["id"]) for e in ESC) + " }", "return M", ""]
    open(f"{RAIZ}/roblox/EscenasClips.lua", "w").write("\n".join(out))
    md = ["# Índice de clips por escena · Fase 4 (Sordina, Mudos, Batuta)", "", "Tiempos `t` en segundos desde el inicio de la escena. 🔁 = bucle · ⏹ = corte (`hasta`). Lo marcado *(Fase 3)* es de Lucero/Concha.", ""]
    for e in ESC:
        md += [f"## {e['id']} · {e['titulo']} ({e['dur']} s)", "", "| t | quién | clip | qué pasa |", "|---|---|---|---|"]
        for p in sorted(e["pistas"], key=lambda p: (p["t"], p["tipo"] != "base")):
            if p["tipo"] == "evento": md.append(f"| {p['t']:g} | — | *evento* `{p['ev']}`: {p['valor']} | {p['nota']} |")
            else:
                ex = (" 🔁" if p.get("bucle") else "") + (f" ⏹{p['hasta']:g}" if "hasta" in p else "") + (f" ×{p['ritmo']}" if "ritmo" in p else "") + (" *(Fase 3)*" if p.get("externo") else "") + (" (base)" if p["tipo"] == "base" else "")
                md.append(f"| {p['t']:g} | {p['pj']} | `{p['clip']}`{ex} | {p['nota']} |")
        md.append("")
    md += ["## Mudos en niveles y lobby (no son escenas)", "", "| Mudo | situación → clip |", "|---|---|"]
    for k, v in MUDOS.items(): md.append(f"| {k} | " + " · ".join(f"{a} → `{b}`" for a, b in v.items()) + " |")
    md += ["", MUDOS_NOTA, ""]
    open(f"{RAIZ}/INDICE_ESCENAS.md", "w").write("\n".join(md))
    print("EscenasClips.lua", len(ESC), "escenas,", sum(len(e["pistas"]) for e in ESC), "pistas")
if __name__ == "__main__": escribir()
