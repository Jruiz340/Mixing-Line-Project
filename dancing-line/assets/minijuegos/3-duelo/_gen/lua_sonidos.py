# SonidosDueloConfig.lua: perfiles + IDS (vacíos hasta subir) y tabla de eventos de juego -> sonido.
import json
B = "/workspace/mixing-line-v5/minijuegos-ritmo/3-duelo"
rutas = json.load(open(f"{B}/_tmp/rutas_sonidos.json"))
def clave(r):
    if r.startswith("golem_guardagujas/"): return "guardagujas/" + r[len("golem_guardagujas/"):]
    if r.startswith("juego/"): return "duelo/" + r
    return r
def ev(n, rutas_, bus, **k):
    ex = "".join(f", {a} = {'true' if v is True else v}" for a, v in k.items())
    return f'\t{n} = {{ rutas = {{ {", ".join(chr(34) + x + chr(34) for x in rutas_)} }}, bus = "{bus}"{ex} }},'
J = "duelo/juego/"
EV = [ev("giro", [J + f"giro_{i}" for i in (1, 2, 3)], "sfx"), ev("giro_encolado", [J + "giro_encolado"], "ui"), ev("giro_dorado", [J + "giro_dorado"], "sfx"),
      ev("pulso_tic", [J + "pulso_tic"], "ui"), ev("pulso_acento", [J + "pulso_acento"], "ui"),
      ev("choque", [J + "choque"], "sfx"), ev("choque_muro", [J + "choque_muro"], "sfx"), ev("choque_doble", [J + "choque_doble"], "sfx"),
      ev("eliminado", [J + "eliminado"], "sfx"), ev("dorado_segmento", [J + "dorado_segmento"], "sfx"), ev("nota_dorada", [J + "nota_dorada"], "sfx"),
      ev("racha_dorada", [J + "racha_dorada"], "sfx"),
      ev("cuenta_3", [J + "cuenta_3"], "ui"), ev("cuenta_2", [J + "cuenta_2"], "ui"), ev("cuenta_1", [J + "cuenta_1"], "ui"), ev("cuenta_ya", [J + "cuenta_ya"], "sfx"),
      ev("tempo_sube", [J + "tempo_sube"], "sfx"), ev("ronda_fin", [J + "ronda_fin"], "sfx"),
      ev("victoria", [J + "victoria"], "sfx"), ev("resultado_suave", [J + "resultado_suave"], "sfx"), ev("sello_rango", [J + "sello_rango"], "ui"),
      ev("unirse", [J + "unirse"], "ui"), ev("palanca_bots_on", [J + "palanca_bots_on"], "sfx"), ev("palanca_bots_off", [J + "palanca_bots_off"], "sfx"),
      ev("puerta_salida", [J + "puerta_salida"], "sfx"),
      ev("aplauso_publico", [J + "aplauso_publico"], "ambiente"), ev("publico_uy", [J + "publico_uy"], "ambiente"),
      ev("ambiente", [J + "ambiente_bucle"], "ambiente", bucle=True),
      ev("ui_click", [J + "ui_click"], "ui"), ev("ui_hover", [J + "ui_hover"], "ui"),
      ev("musica_100", [J + "musica_100_bucle"], "musica", bucle=True, bpm=100), ev("musica_112", [J + "musica_112_bucle"], "musica", bucle=True, bpm=112),
      ev("musica_124", [J + "musica_124_bucle"], "musica", bucle=True, bpm=124), ev("musica_136", [J + "musica_136_bucle"], "musica", bucle=True, bpm=136),
      ev("agujas_silbato", ["guardagujas/voz/emote_silbato"], "voz"), ev("agujas_descarrilo", ["guardagujas/voz/emote_descarrilo"], "voz"),
      ev("agujas_resoplido", ["guardagujas/voz/emote_resoplido"], "voz"), ev("agujas_en_hora", ["guardagujas/voz/emote_en_hora"], "voz"),
      ev("agujas_aguja", ["guardagujas/sfx/aguja_giro"], "sfx"), ev("agujas_semaforo", ["guardagujas/sfx/semaforo_clac"], "sfx"),
      ev("agujas_palanca", ["guardagujas/sfx/palanca_agujas"], "sfx"), ev("agujas_vapor", ["guardagujas/sfx/vapor"], "sfx"),
      ev("agujas_bandera", ["guardagujas/sfx/bandera_agitar"], "sfx"),
      ev("paco_gooool", ["paco_bocina/voz/emote_gooool"], "voz"), ev("paco_uuuy", ["paco_bocina/voz/emote_uuuy"], "voz"),
      ev("paco_graznido", ["paco_bocina/voz/emote_graznido"], "voz"),
      ev("tomasa_refunfuno", ["tomasa_remaches/voz/emote_refunfuno"], "voz"), ev("tomasa_risa", ["tomasa_remaches/voz/emote_risa_ronca"], "voz"),
      ev("tomasa_resoplo", ["tomasa_remaches/voz/emote_resoplo"], "voz")]
L = ["--!strict", "--[[", "\tSonidosDueloConfig (ModuleScript) · sonidos del Duelo de Líneas (formato GolemSonidosConfig / SonidosCore).",
     "\tGenerado por minijuegos-ritmo/3-duelo/_gen/lua_sonidos.py. Archivos en sonidos/<ruta>.ogg, OGG mono 44.1 kHz.",
     "\tRellena IDS con los rbxassetid al subir. fusionar(GolemSonidosConfig) añade PERFIL/IDS/ACCIONES sin pisar nada:",
     "\t  GolemSonidos.agregar(agujas, anim, \"guardagujas\") · (paco, anim, \"paco_bocina\") · (tomasa, anim, \"tomasa_remaches\")",
     "\tLos giros, choques y la música NO van por clip: los dispara DueloJuego en el tiempo exacto con JUEGO[evento].", "]]",
     "local S = {}", "",
     "S.PERFIL = {",
     "\tguardagujas = { cadaLetras = 3, variacionTono = 0.07, velocidadTexto = 20, volumenVoz = 0.6, pasoVolumen = 0.4, flota = false },",
     "\tpaco_bocina = { cadaLetras = 2, variacionTono = 0.18, velocidadTexto = 38, volumenVoz = 0.55, pasoVolumen = 0.15, flota = false },",
     "\ttomasa_remaches = { cadaLetras = 3, variacionTono = 0.06, velocidadTexto = 24, volumenVoz = 0.55, pasoVolumen = 0.25, flota = false },",
     "}", "",
     "-- clip -> sonido (relativo al personaje). Sólo clips nuevos; no pisa los de GolemSonidosConfig.",
     "S.ACCIONES = {", '\tagitar_bandera = "sfx/bandera_agitar",', '\tsenalar_ganador = "sfx/aguja_giro",', '\treaccion_choque = "voz/emote_sorpresa",',
     '\tcuenta_atras = "sfx/semaforo_clac",', '\tanimar_publico = "voz/emote_saludo",', '\tsilbato = "voz/emote_silbato",',
     '\tmegafono_grito = "voz/emote_gooool",', '\tnarrar = "voz/hablar_1",', '\trefunfunar = "voz/emote_refunfuno",', '\tvitorear = "voz/emote_saludo",',
     '\tsecar_frente = "voz/emote_resoplo",', "}", "",
     "-- evento del juego -> lista de rutas (se elige una al azar, o en orden) · bus de SonidosCore",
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
      "-- bucle de música más cercano al bpm pedido (devuelve evento y PlaybackSpeed para encajar el tempo exacto)",
      "function S.musicaPara(bpm: number): (string, number)",
      "\tlocal mejor, dmin = 100, math.huge",
      "\tfor _, b in { 100, 112, 124, 136 } do if math.abs(b - bpm) < dmin then mejor, dmin = b, math.abs(b - bpm) end end",
      "\treturn \"musica_\" .. mejor, bpm / mejor",
      "end", "", "return S", ""]
open(f"{B}/sonidos/roblox/SonidosDueloConfig.lua", "w").write("\n".join(L))
# comprobar que cada ruta de evento existe
claves = {clave(r) for r in rutas}; import re
falt = [x for e in EV for x in re.findall(r'"([^"]+)"', e.split("rutas = {")[1].split("}")[0]) if x not in claves]
print("ok", len(rutas), len(EV), "eventos; faltan:", falt)
