--!strict
--[[
	SonidosDueloConfig (ModuleScript) · sonidos del Duelo de Líneas (formato GolemSonidosConfig / SonidosCore).
	Generado por minijuegos-ritmo/3-duelo/_gen/lua_sonidos.py. Archivos en sonidos/<ruta>.ogg, OGG mono 44.1 kHz.
	Rellena IDS con los rbxassetid al subir. fusionar(GolemSonidosConfig) añade PERFIL/IDS/ACCIONES sin pisar nada:
	  GolemSonidos.agregar(agujas, anim, "guardagujas") · (paco, anim, "paco_bocina") · (tomasa, anim, "tomasa_remaches")
	Los giros, choques y la música NO van por clip: los dispara DueloJuego en el tiempo exacto con JUEGO[evento].
]]
local S = {}

S.PERFIL = {
	guardagujas = { cadaLetras = 3, variacionTono = 0.07, velocidadTexto = 20, volumenVoz = 0.6, pasoVolumen = 0.4, flota = false },
	paco_bocina = { cadaLetras = 2, variacionTono = 0.18, velocidadTexto = 38, volumenVoz = 0.55, pasoVolumen = 0.15, flota = false },
	tomasa_remaches = { cadaLetras = 3, variacionTono = 0.06, velocidadTexto = 24, volumenVoz = 0.55, pasoVolumen = 0.25, flota = false },
}

-- clip -> sonido (relativo al personaje). Sólo clips nuevos; no pisa los de GolemSonidosConfig.
S.ACCIONES = {
	agitar_bandera = "sfx/bandera_agitar",
	senalar_ganador = "sfx/aguja_giro",
	reaccion_choque = "voz/emote_sorpresa",
	cuenta_atras = "sfx/semaforo_clac",
	animar_publico = "voz/emote_saludo",
	silbato = "voz/emote_silbato",
	megafono_grito = "voz/emote_gooool",
	narrar = "voz/hablar_1",
	refunfunar = "voz/emote_refunfuno",
	vitorear = "voz/emote_saludo",
	secar_frente = "voz/emote_resoplo",
}

-- evento del juego -> lista de rutas (se elige una al azar, o en orden) · bus de SonidosCore
S.JUEGO = {
	giro = { rutas = { "duelo/juego/giro_1", "duelo/juego/giro_2", "duelo/juego/giro_3" }, bus = "sfx" },
	giro_encolado = { rutas = { "duelo/juego/giro_encolado" }, bus = "ui" },
	giro_dorado = { rutas = { "duelo/juego/giro_dorado" }, bus = "sfx" },
	pulso_tic = { rutas = { "duelo/juego/pulso_tic" }, bus = "ui" },
	pulso_acento = { rutas = { "duelo/juego/pulso_acento" }, bus = "ui" },
	choque = { rutas = { "duelo/juego/choque" }, bus = "sfx" },
	choque_muro = { rutas = { "duelo/juego/choque_muro" }, bus = "sfx" },
	choque_doble = { rutas = { "duelo/juego/choque_doble" }, bus = "sfx" },
	eliminado = { rutas = { "duelo/juego/eliminado" }, bus = "sfx" },
	dorado_segmento = { rutas = { "duelo/juego/dorado_segmento" }, bus = "sfx" },
	nota_dorada = { rutas = { "duelo/juego/nota_dorada" }, bus = "sfx" },
	racha_dorada = { rutas = { "duelo/juego/racha_dorada" }, bus = "sfx" },
	cuenta_3 = { rutas = { "duelo/juego/cuenta_3" }, bus = "ui" },
	cuenta_2 = { rutas = { "duelo/juego/cuenta_2" }, bus = "ui" },
	cuenta_1 = { rutas = { "duelo/juego/cuenta_1" }, bus = "ui" },
	cuenta_ya = { rutas = { "duelo/juego/cuenta_ya" }, bus = "sfx" },
	tempo_sube = { rutas = { "duelo/juego/tempo_sube" }, bus = "sfx" },
	ronda_fin = { rutas = { "duelo/juego/ronda_fin" }, bus = "sfx" },
	victoria = { rutas = { "duelo/juego/victoria" }, bus = "sfx" },
	resultado_suave = { rutas = { "duelo/juego/resultado_suave" }, bus = "sfx" },
	sello_rango = { rutas = { "duelo/juego/sello_rango" }, bus = "ui" },
	unirse = { rutas = { "duelo/juego/unirse" }, bus = "ui" },
	palanca_bots_on = { rutas = { "duelo/juego/palanca_bots_on" }, bus = "sfx" },
	palanca_bots_off = { rutas = { "duelo/juego/palanca_bots_off" }, bus = "sfx" },
	puerta_salida = { rutas = { "duelo/juego/puerta_salida" }, bus = "sfx" },
	aplauso_publico = { rutas = { "duelo/juego/aplauso_publico" }, bus = "ambiente" },
	publico_uy = { rutas = { "duelo/juego/publico_uy" }, bus = "ambiente" },
	ambiente = { rutas = { "duelo/juego/ambiente_bucle" }, bus = "ambiente", bucle = true },
	ui_click = { rutas = { "duelo/juego/ui_click" }, bus = "ui" },
	ui_hover = { rutas = { "duelo/juego/ui_hover" }, bus = "ui" },
	musica_100 = { rutas = { "duelo/juego/musica_100_bucle" }, bus = "musica", bucle = true, bpm = 100 },
	musica_112 = { rutas = { "duelo/juego/musica_112_bucle" }, bus = "musica", bucle = true, bpm = 112 },
	musica_124 = { rutas = { "duelo/juego/musica_124_bucle" }, bus = "musica", bucle = true, bpm = 124 },
	musica_136 = { rutas = { "duelo/juego/musica_136_bucle" }, bus = "musica", bucle = true, bpm = 136 },
	agujas_silbato = { rutas = { "guardagujas/voz/emote_silbato" }, bus = "voz" },
	agujas_descarrilo = { rutas = { "guardagujas/voz/emote_descarrilo" }, bus = "voz" },
	agujas_resoplido = { rutas = { "guardagujas/voz/emote_resoplido" }, bus = "voz" },
	agujas_en_hora = { rutas = { "guardagujas/voz/emote_en_hora" }, bus = "voz" },
	agujas_aguja = { rutas = { "guardagujas/sfx/aguja_giro" }, bus = "sfx" },
	agujas_semaforo = { rutas = { "guardagujas/sfx/semaforo_clac" }, bus = "sfx" },
	agujas_palanca = { rutas = { "guardagujas/sfx/palanca_agujas" }, bus = "sfx" },
	agujas_vapor = { rutas = { "guardagujas/sfx/vapor" }, bus = "sfx" },
	agujas_bandera = { rutas = { "guardagujas/sfx/bandera_agitar" }, bus = "sfx" },
	paco_gooool = { rutas = { "paco_bocina/voz/emote_gooool" }, bus = "voz" },
	paco_uuuy = { rutas = { "paco_bocina/voz/emote_uuuy" }, bus = "voz" },
	paco_graznido = { rutas = { "paco_bocina/voz/emote_graznido" }, bus = "voz" },
	tomasa_refunfuno = { rutas = { "tomasa_remaches/voz/emote_refunfuno" }, bus = "voz" },
	tomasa_risa = { rutas = { "tomasa_remaches/voz/emote_risa_ronca" }, bus = "voz" },
	tomasa_resoplo = { rutas = { "tomasa_remaches/voz/emote_resoplo" }, bus = "voz" },
}

-- (Mixing Line, 28/11/2026) "rbxassetid://<hoja>|<inicio>|<duración>" (SonidosHojasDuelo, generado
-- por tools/minijuegos/hojas_duelo.luau)
S.IDS = require(script.Parent:WaitForChild("SonidosHojasDuelo"))


function S.fusionar(cfg: any)
	for k, v in S.PERFIL do if cfg.PERFIL[k] == nil then cfg.PERFIL[k] = v end end
	for k, v in S.ACCIONES do if cfg.ACCIONES[k] == nil then cfg.ACCIONES[k] = v end end
	for k, v in S.IDS do if cfg.IDS[k] == nil or cfg.IDS[k] == "" then cfg.IDS[k] = v end end
end

local rng = Random.new()
local orden: { [string]: number } = {}
function S.id(evento: string): string?
	local e = S.JUEGO[evento]
	if not e then return nil end
	local i
	if e.enOrden then orden[evento] = ((orden[evento] or 0) % #e.rutas) + 1; i = orden[evento] else i = rng:NextInteger(1, #e.rutas) end
	local v = S.IDS[e.rutas[i]]
	return if v and v ~= "" then v else nil
end

-- bucle de música más cercano al bpm pedido (devuelve evento y PlaybackSpeed para encajar el tempo exacto)
function S.musicaPara(bpm: number): (string, number)
	local mejor, dmin = 100, math.huge
	for _, b in { 100, 112, 124, 136 } do if math.abs(b - bpm) < dmin then mejor, dmin = b, math.abs(b - bpm) end end
	return "musica_" .. mejor, bpm / mejor
end

return S
