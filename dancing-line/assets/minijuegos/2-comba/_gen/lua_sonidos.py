# SonidosCombaConfig.lua: perfiles + IDS (vacíos hasta subir) y tabla de eventos de juego -> sonido.
import json
B = "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba"
rutas = json.load(open(f"{B}/_tmp/rutas_sonidos.json"))
def clave(r):
    for g in ("cabrestante", "campanario"):
        if r.startswith(f"golem_{g}/"): return g + "/" + r[len(f"golem_{g}/"):]
    if r.startswith("juego/"): return "comba/" + r
    return r
def ev(n, rutas_, bus, **k):
    ex = "".join(f", {a} = {'true' if v is True else v}" for a, v in k.items())
    return f'\t{n} = {{ rutas = {{ {", ".join(chr(34) + x + chr(34) for x in rutas_)} }}, bus = "{bus}"{ex} }},'
J = "comba/juego/"
EV = [ev("cuerda_whoosh_lento", [J + "cuerda_whoosh_lento"], "sfx"), ev("cuerda_whoosh_medio", [J + "cuerda_whoosh_medio"], "sfx"),
      ev("cuerda_whoosh_rapido", [J + "cuerda_whoosh_rapido"], "sfx"),
      ev("cuerda_golpe", [J + f"cuerda_golpe_{i}" for i in (1, 2, 3)], "sfx"),
      ev("salto", [J + f"salto_{i}" for i in (1, 2, 3)], "sfx"), ev("salto_perfecto", [J + "salto_perfecto"], "sfx"),
      ev("tropiezo", [J + "tropiezo"], "sfx"), ev("silencio_corte", [J + "silencio_corte"], "sfx"), ev("silencio_tic", [J + "silencio_tic"], "ui"),
      ev("silencio_aviso", [J + "silencio_aviso"], "ui"), ev("silencio_fin", [J + "silencio_fin"], "sfx"),
      ev("campana_eliminado", [J + "campana_eliminado"], "sfx"), ev("campana_victoria", [J + "campana_victoria"], "sfx"),
      ev("silbato_corto", [J + "silbato_corto"], "sfx"), ev("silbato_largo", [J + "silbato_largo"], "sfx"), ev("silbato_triple", [J + "silbato_triple"], "sfx"),
      ev("cronometro_clic", [J + "cronometro_clic"], "ui"), ev("matraca", [J + "matraca"], "sfx"),
      ev("tempo_sube", [J + "tempo_sube"], "sfx"), ev("doble_tiempo", [J + "doble_tiempo"], "sfx"),
      ev("cuenta_3", [J + "cuenta_3"], "ui"), ev("cuenta_2", [J + "cuenta_2"], "ui"), ev("cuenta_1", [J + "cuenta_1"], "ui"), ev("cuenta_ya", [J + "cuenta_ya"], "sfx"),
      ev("victoria", [J + "victoria"], "sfx"), ev("resultado_suave", [J + "resultado_suave"], "sfx"), ev("sello_rango", [J + "sello_rango"], "ui"),
      ev("racha", [J + "racha"], "ui"), ev("unirse", [J + "unirse"], "ui"), ev("aplauso_publico", [J + "aplauso_publico"], "ambiente"),
      ev("ambiente", [J + "ambiente_bucle"], "ambiente", bucle=True),
      ev("ui_click", [J + "ui_click"], "ui"), ev("ui_hover", [J + "ui_hover"], "ui"),
      ev("musica_100", [J + "musica_100_bucle"], "musica", bucle=True, bpm=100), ev("musica_120", [J + "musica_120_bucle"], "musica", bucle=True, bpm=120),
      ev("musica_140", [J + "musica_140_bucle"], "musica", bucle=True, bpm=140), ev("musica_160", [J + "musica_160_bucle"], "musica", bucle=True, bpm=160),
      ev("molinete_carcajada", ["cabrestante/voz/emote_carcajada"], "voz"), ev("molinete_rueda", ["cabrestante/sfx/rueda_bucle"], "sfx", bucle=True),
      ev("badajo_risita", ["campanario/voz/emote_risita"], "voz"), ev("badajo_chist", ["campanario/voz/emote_chist"], "voz"),
      ev("badajo_campana", ["campanario/sfx/campana_pecho"], "sfx"), ev("badajo_repique", ["campanario/sfx/repique"], "sfx"),
      ev("pita_contar", [f"pita_cuentasaltos/voz/contar_{i}" for i in (1, 2, 3, 4)], "voz", enOrden=True),
      ev("pita_fuera", ["pita_cuentasaltos/voz/emote_fuera"], "voz"),
      ev("tito_vamos", ["tito_cordel/voz/emote_vamos"], "voz"), ev("tito_oooh", ["tito_cordel/voz/emote_oooh"], "voz")]
L = ["--!strict", "--[[", "\tSonidosCombaConfig (ModuleScript) · sonidos de La Comba de los Golems (formato GolemSonidosConfig / SonidosCore).",
     "\tGenerado por minijuegos-ritmo/2-comba/_gen/lua_sonidos.py. Archivos en sonidos/<ruta>.ogg (wav al lado), OGG mono 44.1 kHz.",
     "\tRellena IDS con los rbxassetid al subir. fusionar(GolemSonidosConfig) añade PERFIL/IDS/ACCIONES sin pisar nada:",
     "\t  GolemSonidos.agregar(molinete, anim, \"cabrestante\") · (badajo, anim, \"campanario\")",
     "\t  GolemSonidos.agregar(pita, anim, \"pita_cuentasaltos\") · (tito, anim, \"tito_cordel\")",
     "\tLos golpes de cuerda / música NO van por clip: los dispara CombaJuego en el tiempo exacto con JUEGO[evento].", "]]",
     "local S = {}", "",
     "S.PERFIL = {",
     "\tcabrestante = { cadaLetras = 3, variacionTono = 0.08, velocidadTexto = 18, volumenVoz = 0.6, pasoVolumen = 0.45, flota = false },",
     "\tcampanario = { cadaLetras = 2, variacionTono = 0.12, velocidadTexto = 26, volumenVoz = 0.5, pasoVolumen = 0.3, flota = false },",
     "\tpita_cuentasaltos = { cadaLetras = 2, variacionTono = 0.08, velocidadTexto = 40, volumenVoz = 0.5, pasoVolumen = 0.18, flota = false },",
     "\ttito_cordel = { cadaLetras = 2, variacionTono = 0.16, velocidadTexto = 32, volumenVoz = 0.55, pasoVolumen = 0.22, flota = false },",
     "}", "",
     "-- clip -> sonido (relativo al personaje). Sólo clips nuevos; no pisa los de GolemSonidosConfig.",
     "S.ACCIONES = {", '\treir = "voz/emote_risa",', '\tcompadecer = "voz/emote_triste",', '\tcelebrar_superviviente = "voz/emote_saludo",',
     '\tamago = "voz/emote_risa",', '\tpausa_silencio = "voz/emote_sorpresa",', '\tvitorear = "voz/emote_saludo",',
     '\treaccion_eliminado = "voz/emote_sorpresa",', '\tsilencio_aviso = "voz/emote_negar",', '\tanimar = "voz/emote_afirmar",', "}", "",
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
      "\tlocal mejor, dmin = 120, math.huge",
      "\tfor _, b in { 100, 120, 140, 160 } do if math.abs(b - bpm) < dmin then mejor, dmin = b, math.abs(b - bpm) end end",
      "\treturn \"musica_\" .. mejor, bpm / mejor",
      "end", "", "return S", ""]
open(f"{B}/sonidos/roblox/SonidosCombaConfig.lua", "w").write("\n".join(L))
print("ok", len(rutas), len(EV), "eventos")
