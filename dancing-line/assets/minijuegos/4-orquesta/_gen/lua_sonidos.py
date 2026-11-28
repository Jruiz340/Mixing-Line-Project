# SonidosOrquestaConfig.lua: perfiles + IDS (vacíos hasta subir) y tabla de eventos de juego -> sonido.
import json, re
B = "/workspace/mixing-line-v5/minijuegos-ritmo/4-orquesta"
rutas = json.load(open(f"{B}/_tmp/rutas_sonidos.json"))
def clave(r):
    if r.startswith("golem_fuelle/"): return "fuelle/" + r[len("golem_fuelle/"):]
    if r.startswith("juego/"): return "orquesta/" + r
    return r
def ev(n, rutas_, bus, **k):
    ex = "".join(f", {a} = {'true' if v is True else (chr(34) + v + chr(34) if isinstance(v, str) else v)}" for a, v in k.items())
    return f'\t{n} = {{ rutas = {{ {", ".join(chr(34) + x + chr(34) for x in rutas_)} }}, bus = "{bus}"{ex} }},'
J = "orquesta/juego/"
ESP = ("rana", "gallina", "vaca", "pato")
EV = [ev(f"nota_{e}", [J + f"nota_{e}"], "sfx", notaBase={"rana": 48, "gallina": 72, "vaca": 36, "pato": 60}[e]) for e in ESP] + \
     [ev(f"aviso_{e}", [J + f"aviso_{e}"], "sfx") for e in ESP] + \
     [ev("entrada_perfecta", [J + f"entrada_perfecta_{i}" for i in (1, 2, 3)], "sfx", enOrden=True), ev("entrada_bien", [J + "entrada_bien"], "sfx"),
      ev("entrada_fallo", [J + "entrada_fallo"], "sfx"), ev("gesto_vacio", [J + "gesto_vacio"], "ui"), ev("batuta_swish", [J + "batuta_swish"], "sfx")] + \
     [ev(f"armonia_{k}", [J + f"armonia_{k}"], "sfx") for k in (1, 2, 3, 4)] + \
     [ev("armonia_rota", [J + "armonia_rota"], "sfx"), ev("palmada", [J + f"palmada_{i}" for i in (1, 2, 3)], "sfx"),
      ev("ovacion_llena", [J + "ovacion_llena"], "sfx"), ev("aplauso_publico", [J + "aplauso_publico"], "ambiente")] + \
     [ev(f"cuenta_{k}", [J + f"cuenta_{k}"], "ui") for k in (1, 2, 3, 4)] + \
     [ev("pieza_empieza", [J + "pieza_empieza"], "sfx"), ev("rango_bravo", [J + "rango_bravo"], "sfx"), ev("rango_aplausos", [J + "rango_aplausos"], "sfx"),
      ev("rango_silencio", [J + "rango_silencio"], "sfx"), ev("sello_rango", [J + "sello_rango"], "ui"), ev("unirse", [J + "unirse"], "ui"),
      ev("subir_atril", [J + "subir_atril"], "sfx"), ev("ambiente", [J + "ambiente_bucle"], "ambiente", bucle=True),
      ev("ui_click", [J + "ui_click"], "ui"), ev("ui_hover", [J + "ui_hover"], "ui"),
      ev("musica_polca_pajar", [J + "musica_polca_pajar_bucle"], "musica", bucle=True, bpm=104),
      ev("musica_nana_vaca", [J + "musica_nana_vaca_bucle"], "musica", bucle=True, bpm=88),
      ev("musica_galop_gallinas", [J + "musica_galop_gallinas_bucle"], "musica", bucle=True, bpm=120),
      ev("fuelle_bravisimo", ["fuelle/voz/emote_bravisimo"], "voz"), ev("fuelle_risa", ["fuelle/voz/emote_risa_acorde"], "voz"),
      ev("fuelle_laaa", ["fuelle/voz/emote_laaa"], "voz"), ev("fuelle_oh_no", ["fuelle/voz/emote_oh_no"], "voz"),
      ev("fuelle_fuellazo", ["fuelle/voz/emote_fuellazo"], "voz"), ev("fuelle_acorde", ["fuelle/sfx/fuelle_acorde"], "sfx"),
      ev("fuelle_diapason", ["fuelle/sfx/diapason"], "sfx"), ev("fuelle_teclas", ["fuelle/sfx/tecla_1", "fuelle/sfx/tecla_2", "fuelle/sfx/tecla_3"], "sfx"),
      ev("fuelle_batuta", ["fuelle/sfx/batuta_aire"], "sfx"),
      ev("remigio_maestro", ["remigio_pajares/voz/emote_maestro"], "voz"), ev("remigio_risa", ["remigio_pajares/voz/emote_risa_vieja"], "voz"),
      ev("remigio_carraspeo", ["remigio_pajares/voz/emote_carraspeo"], "voz"), ev("remigio_emocion", ["remigio_pajares/voz/emote_emocion"], "voz"),
      ev("lula_la440", ["lula_clavijas/voz/emote_la440"], "voz"), ev("lula_risita", ["lula_clavijas/voz/emote_risita"], "voz"),
      ev("lula_uy", ["lula_clavijas/voz/emote_uy_desafina"], "voz"), ev("lula_tarari", ["lula_clavijas/voz/emote_tarari"], "voz")]
L = ["--!strict", "--[[", "\tSonidosOrquestaConfig (ModuleScript) · sonidos de La Orquesta del Granero (formato GolemSonidosConfig / SonidosCore).",
     "\tGenerado por minijuegos-ritmo/4-orquesta/_gen/lua_sonidos.py. Archivos en sonidos/<ruta>.ogg, OGG mono 44.1 kHz.",
     "\tRellena IDS con los rbxassetid al subir. fusionar(GolemSonidosConfig) añade PERFIL/IDS/ACCIONES sin pisar nada:",
     "\t  GolemSonidos.agregar(fuelle, anim, \"fuelle\") · (remigio, anim, \"remigio_pajares\") · (lula, anim, \"lula_clavijas\")",
     "\tVOCES DE LOS ANIMALES: cada sección «canta» con las voces del pack v4 (animales/<especie>/voz_1..3) por encima de su timbre",
     "\t(nota_<especie>, transpuesto con PlaybackSpeed = 2^((midi - notaBase)/12)). S.vozAnimal(especie) devuelve la ruta.", "]]",
     "local S = {}", "",
     "S.PERFIL = {",
     "\tfuelle = { cadaLetras = 3, variacionTono = 0.14, velocidadTexto = 20, volumenVoz = 0.6, pasoVolumen = 0.35, flota = false },",
     "\tremigio_pajares = { cadaLetras = 3, variacionTono = 0.06, velocidadTexto = 22, volumenVoz = 0.55, pasoVolumen = 0.2, flota = false },",
     "\tlula_clavijas = { cadaLetras = 2, variacionTono = 0.16, velocidadTexto = 36, volumenVoz = 0.55, pasoVolumen = 0.15, flota = false },",
     "}", "",
     "-- clip -> sonido (relativo al personaje). Sólo clips nuevos; no pisa los de GolemSonidosConfig.",
     "S.ACCIONES = {", '\tdirigir = "sfx/batuta_aire",', '\tdar_la = "sfx/diapason",', '\tbravo = "voz/emote_bravisimo",', '\tsilencio = "voz/emote_oh_no",',
     '\taplausos = "voz/emote_risa_acorde",', '\tanimar_publico = "sfx/fuelle_acorde",', '\tcuenta_atras = "sfx/fuelle_inspira",',
     '\temocionarse = "voz/emote_emocion",', '\tlimpiar_gafas = "voz/emote_carraspeo",', '\tgolpear_diapason = "voz/emote_la440",',
     '\ttararear = "voz/emote_tarari",', '\tsonrojarse = "voz/emote_risita",', "}", "",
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
      "end", "",
      "-- PlaybackSpeed para que el timbre de una especie suene a la nota MIDI pedida",
      "function S.velocidadNota(especie: string, midi: number): number",
      "\tlocal e = S.JUEGO[\"nota_\" .. especie] or S.JUEGO.nota_pato",
      "\treturn 2 ^ ((midi - (e :: any).notaBase) / 12)",
      "end", "",
      "-- ruta de una voz del pack v4 de animales (la busca el SonidosCore del lobby)",
      "function S.vozAnimal(especie: string, n: number?): string",
      "\treturn (\"animales/%s/voz_%d\"):format(especie, n or rng:NextInteger(1, 3))",
      "end", "", "return S", ""]
open(f"{B}/sonidos/roblox/SonidosOrquestaConfig.lua", "w").write("\n".join(L))
claves = {clave(r) for r in rutas}
falt = [x for e in EV for x in re.findall(r'"([^"]+)"', e.split("rutas = {")[1].split("}")[0]) if x not in claves]
print("ok", len(rutas), len(EV), "eventos; faltan:", falt)
