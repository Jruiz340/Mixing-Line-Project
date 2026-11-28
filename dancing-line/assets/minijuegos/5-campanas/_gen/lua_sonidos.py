# SonidosCampanasConfig.lua: perfiles + IDS (vacíos hasta subir) y tabla de eventos de juego -> sonido.
import json, re
B = "/workspace/mixing-line-v5/minijuegos-ritmo/5-campanas"
rutas = json.load(open(f"{B}/_tmp/rutas_sonidos.json"))
def clave(r):
    if r.startswith("golem_fundidor/"): return "fundidor/" + r[len("golem_fundidor/"):]
    if r.startswith("juego/"): return "campanas/" + r
    return r
def ev(n, rutas_, bus, **k):
    ex = "".join(f", {a} = {'true' if v is True else (chr(34) + v + chr(34) if isinstance(v, str) else v)}" for a, v in k.items())
    return f'\t{n} = {{ rutas = {{ {", ".join(chr(34) + x + chr(34) for x in rutas_)} }}, bus = "{bus}"{ex} }},'
J = "campanas/juego/"
NOT = [("do", 60), ("re", 62), ("mi", 64), ("sol", 67), ("la", 69), ("do2", 72)]
EV = []
for i, (nm, midi) in enumerate(NOT, 1):
    EV += [ev(f"campana_{i}", [J + f"campana_{i}_{nm}"], "sfx", midi=midi),
           ev(f"campana_{i}_sostenida", [J + f"campana_{i}_{nm}_sostenida_bucle"], "sfx", bucle=True),
           ev(f"campana_{i}_fallo", [J + f"campana_{i}_{nm}_fallo"], "sfx")]
EV += [ev("campana_mayor", [J + "campana_mayor"], "sfx"), ev("armonia_repique", [J + "armonia_repique"], "sfx"),
       ev("armonia_rota", [J + "armonia_rota"], "sfx"), ev("tano_perfecto", [J + "tano_perfecto"], "sfx"), ev("tano_bien", [J + "tano_bien"], "sfx"),
       ev("tano_vacio", [J + "tano_vacio"], "ui")] + \
      [ev(f"cuenta_{k}", [J + f"cuenta_{k}"], "ui") for k in (1, 2, 3, 4)] + \
      [ev("cancion_empieza", [J + "cancion_empieza"], "sfx"), ev("rango_repique", [J + "rango_repique"], "sfx"),
       ev("rango_aplausos", [J + "rango_aplausos"], "sfx"), ev("rango_silencio", [J + "rango_silencio"], "sfx"),
       ev("unirse", [J + "unirse"], "ui"), ev("pisar_circulo", [J + "pisar_circulo"], "sfx"),
       ev("automata_cuerda", [J + "automata_cuerda"], "sfx"), ev("automata_tictac", [J + "automata_tictac"], "sfx"),
       ev("partitura_entrega", [J + "partitura_entrega"], "sfx"), ev("ambiente", [J + "ambiente_bucle"], "ambiente", bucle=True),
       ev("ui_click", [J + "ui_click"], "ui"), ev("ui_hover", [J + "ui_hover"], "ui"),
       ev("musica_repique_boda", [J + "musica_repique_boda_bucle"], "musica", bucle=True, bpm=100),
       ev("musica_campanas_alba", [J + "musica_campanas_alba_bucle"], "musica", bucle=True, bpm=84),
       ev("musica_tarantela_campanario", [J + "musica_tarantela_campanario_bucle"], "musica", bucle=True, bpm=126),
       ev("fundidor_hmmm", ["fundidor/voz/emote_hmmm"], "voz"), ev("fundidor_bronce", ["fundidor/voz/emote_bronce"], "voz"),
       ev("fundidor_risa", ["fundidor/voz/emote_risa_horno"], "voz"), ev("fundidor_refunfuno", ["fundidor/voz/emote_refunfuno"], "voz"),
       ev("fundidor_martillazo", ["fundidor/sfx/martillazo_1", "fundidor/sfx/martillazo_2", "fundidor/sfx/martillazo_3"], "sfx"),
       ev("fundidor_humo", ["fundidor/sfx/resoplido_humo"], "sfx"), ev("fundidor_colada", ["fundidor/sfx/colada"], "sfx"),
       ev("fundidor_horno", ["fundidor/sfx/horno_bucle"], "ambiente", bucle=True), ev("fundidor_sombrerete", ["fundidor/sfx/sombrerete"], "sfx"),
       ev("fundidor_yunque", ["fundidor/sfx/yunque_suelo"], "sfx"),
       ev("adelina_dindon", ["adelina_repiques/voz/emote_dindon"], "voz"), ev("adelina_que", ["adelina_repiques/voz/emote_que"], "voz"),
       ev("adelina_risa", ["adelina_repiques/voz/emote_risa_abuela"], "voz"), ev("adelina_boda", ["adelina_repiques/voz/emote_suspiro_boda"], "voz"),
       ev("gaspar_crotoreo", ["gaspar_cigueno/voz/emote_crotoreo"], "voz"), ev("gaspar_suspiro", ["gaspar_cigueno/voz/emote_suspiro"], "voz"),
       ev("gaspar_puntual", ["gaspar_cigueno/voz/emote_puntual"], "voz"), ev("gaspar_oh", ["gaspar_cigueno/voz/emote_oh"], "voz")]
L = ["--!strict", "--[[", "\tSonidosCampanasConfig (ModuleScript) · sonidos de La Campanería (formato GolemSonidosConfig / SonidosCore).",
     "\tGenerado por minijuegos-ritmo/5-campanas/_gen/lua_sonidos.py. Archivos en sonidos/<ruta>.ogg, OGG mono 44.1 kHz.",
     "\tRellena IDS con los rbxassetid al subir. fusionar(GolemSonidosConfig) añade PERFIL/IDS/ACCIONES sin pisar nada:",
     "\t  GolemSonidos.agregar(crisol, anim, \"fundidor\") · (adelina, anim, \"adelina_repiques\") · (gaspar, anim, \"gaspar_cigueno\")",
     "\tCAMPANAS: campana_<i> = golpe afinado (Do Re Mi Sol La Do'); campana_<i>_sostenida = bucle de redoble para las notas largas",
     "\t(se para al soltar); campana_<i>_fallo = «clanc» tapado. Los autómatas usan los mismos sonidos.", "]]",
     "local S = {}", "",
     "S.PERFIL = {",
     "\tfundidor = { cadaLetras = 3, variacionTono = 0.1, velocidadTexto = 18, volumenVoz = 0.65, pasoVolumen = 0.45, flota = false },",
     "\tadelina_repiques = { cadaLetras = 2, variacionTono = 0.2, velocidadTexto = 26, volumenVoz = 0.7, pasoVolumen = 0.2, flota = false },",
     "\tgaspar_cigueno = { cadaLetras = 3, variacionTono = 0.12, velocidadTexto = 22, volumenVoz = 0.55, pasoVolumen = 0.15, flota = false },",
     "}", "",
     "-- clip -> sonido (relativo al personaje). Sólo clips nuevos; no pisa los de GolemSonidosConfig.",
     "S.ACCIONES = {", '\tmartillar = "sfx/martillazo_1",', '\ttararear = "voz/emote_hmmm",', '\tarmonia = "sfx/resoplido_humo",',
     '\tbravo = "voz/emote_bronce",', '\tsilencio = "voz/emote_refunfuno",', '\taplausos = "voz/emote_risa_horno",', '\tfallo = "sfx/yunque_suelo",',
     '\tcuenta_atras = "sfx/sombrerete",', '\tanimar_publico = "sfx/martillazo_2",',
     '\ttirar_soga = "voz/emote_dindon",', '\tcontar_dindon = "voz/emote_dindon",', '\tgritar = "voz/emote_que",', '\trecordar_boda = "voz/emote_suspiro_boda",',
     '\treganar = "voz/emote_risa_abuela",', '\tcrotorear = "voz/emote_crotoreo",', '\tsuspirar = "voz/emote_suspiro",', '\tmirar_reloj = "voz/emote_puntual",',
     '\trepartir = "voz/emote_oh",', "}", "",
     "-- evento del juego -> lista de rutas (al azar, o en orden con enOrden) · bus de SonidosCore",
     "S.JUEGO = {"] + EV + ["}", "", "S.IDS = {"]
L += [f'\t["{clave(r)}"] = "",' for r in rutas]
L += ["}", "",
      "function S.fusionar(cfg: any)",
      "\tfor k, v in S.PERFIL do if cfg.PERFIL[k] == nil then cfg.PERFIL[k] = v end end",
      "\tfor k, v in S.ACCIONES do if cfg.ACCIONES[k] == nil then cfg.ACCIONES[k] = v end end",
      "\tfor k, v in S.IDS do if cfg.IDS[k] == nil or cfg.IDS[k] == \"\" then cfg.IDS[k] = v end end",
      "end", "",
      "local rng = Random.new()",
      "local orden: { [string]: number } = {}",
      "function S.id(evento: string): string?",
      "\tlocal e = S.JUEGO[evento]",
      "\tif not e then return nil end",
      "\tlocal i",
      "\tif e.enOrden then orden[evento] = ((orden[evento] or 0) % #e.rutas) + 1; i = orden[evento] else i = rng:NextInteger(1, #e.rutas) end",
      "\tlocal v = S.IDS[e.rutas[i]]",
      "\treturn if v and v ~= \"\" then v else nil",
      "end", "", "return S", ""]
open(f"{B}/sonidos/roblox/SonidosCampanasConfig.lua", "w").write("\n".join(L))
claves = {clave(r) for r in rutas}
falt = [x for e in EV for x in re.findall(r'"([^"]+)"', e.split("rutas = {")[1].split("}")[0]) if x not in claves]
print("ok", len(rutas), len(EV), "eventos; faltan:", falt)
