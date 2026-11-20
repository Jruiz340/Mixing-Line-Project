--!strict
--[[
	SonidosCombaConfig (ModuleScript) · sonidos de La Comba de los Golems (formato GolemSonidosConfig / SonidosCore).
	Generado por minijuegos-ritmo/2-comba/_gen/lua_sonidos.py. Archivos en sonidos/<ruta>.ogg (wav al lado), OGG mono 44.1 kHz.
	Rellena IDS con los rbxassetid al subir. fusionar(GolemSonidosConfig) añade PERFIL/IDS/ACCIONES sin pisar nada:
	  GolemSonidos.agregar(molinete, anim, "cabrestante") · (badajo, anim, "campanario")
	  GolemSonidos.agregar(pita, anim, "pita_cuentasaltos") · (tito, anim, "tito_cordel")
	Los golpes de cuerda / música NO van por clip: los dispara CombaJuego en el tiempo exacto con JUEGO[evento].
]]
local S = {}

S.PERFIL = {
	cabrestante = { cadaLetras = 3, variacionTono = 0.08, velocidadTexto = 18, volumenVoz = 0.6, pasoVolumen = 0.45, flota = false },
	campanario = { cadaLetras = 2, variacionTono = 0.12, velocidadTexto = 26, volumenVoz = 0.5, pasoVolumen = 0.3, flota = false },
	pita_cuentasaltos = { cadaLetras = 2, variacionTono = 0.08, velocidadTexto = 40, volumenVoz = 0.5, pasoVolumen = 0.18, flota = false },
	tito_cordel = { cadaLetras = 2, variacionTono = 0.16, velocidadTexto = 32, volumenVoz = 0.55, pasoVolumen = 0.22, flota = false },
}

-- clip -> sonido (relativo al personaje). Sólo clips nuevos; no pisa los de GolemSonidosConfig.
S.ACCIONES = {
	reir = "voz/emote_risa",
	compadecer = "voz/emote_triste",
	celebrar_superviviente = "voz/emote_saludo",
	amago = "voz/emote_risa",
	pausa_silencio = "voz/emote_sorpresa",
	vitorear = "voz/emote_saludo",
	reaccion_eliminado = "voz/emote_sorpresa",
	silencio_aviso = "voz/emote_negar",
	animar = "voz/emote_afirmar",
}

-- evento del juego -> lista de rutas (se elige una al azar, o en orden) · bus de SonidosCore
S.JUEGO = {
	cuerda_whoosh_lento = { rutas = { "comba/juego/cuerda_whoosh_lento" }, bus = "sfx" },
	cuerda_whoosh_medio = { rutas = { "comba/juego/cuerda_whoosh_medio" }, bus = "sfx" },
	cuerda_whoosh_rapido = { rutas = { "comba/juego/cuerda_whoosh_rapido" }, bus = "sfx" },
	cuerda_golpe = { rutas = { "comba/juego/cuerda_golpe_1", "comba/juego/cuerda_golpe_2", "comba/juego/cuerda_golpe_3" }, bus = "sfx" },
	salto = { rutas = { "comba/juego/salto_1", "comba/juego/salto_2", "comba/juego/salto_3" }, bus = "sfx" },
	salto_perfecto = { rutas = { "comba/juego/salto_perfecto" }, bus = "sfx" },
	tropiezo = { rutas = { "comba/juego/tropiezo" }, bus = "sfx" },
	silencio_corte = { rutas = { "comba/juego/silencio_corte" }, bus = "sfx" },
	silencio_tic = { rutas = { "comba/juego/silencio_tic" }, bus = "ui" },
	silencio_aviso = { rutas = { "comba/juego/silencio_aviso" }, bus = "ui" },
	silencio_fin = { rutas = { "comba/juego/silencio_fin" }, bus = "sfx" },
	campana_eliminado = { rutas = { "comba/juego/campana_eliminado" }, bus = "sfx" },
	campana_victoria = { rutas = { "comba/juego/campana_victoria" }, bus = "sfx" },
	silbato_corto = { rutas = { "comba/juego/silbato_corto" }, bus = "sfx" },
	silbato_largo = { rutas = { "comba/juego/silbato_largo" }, bus = "sfx" },
	silbato_triple = { rutas = { "comba/juego/silbato_triple" }, bus = "sfx" },
	cronometro_clic = { rutas = { "comba/juego/cronometro_clic" }, bus = "ui" },
	matraca = { rutas = { "comba/juego/matraca" }, bus = "sfx" },
	tempo_sube = { rutas = { "comba/juego/tempo_sube" }, bus = "sfx" },
	doble_tiempo = { rutas = { "comba/juego/doble_tiempo" }, bus = "sfx" },
	cuenta_3 = { rutas = { "comba/juego/cuenta_3" }, bus = "ui" },
	cuenta_2 = { rutas = { "comba/juego/cuenta_2" }, bus = "ui" },
	cuenta_1 = { rutas = { "comba/juego/cuenta_1" }, bus = "ui" },
	cuenta_ya = { rutas = { "comba/juego/cuenta_ya" }, bus = "sfx" },
	victoria = { rutas = { "comba/juego/victoria" }, bus = "sfx" },
	resultado_suave = { rutas = { "comba/juego/resultado_suave" }, bus = "sfx" },
	sello_rango = { rutas = { "comba/juego/sello_rango" }, bus = "ui" },
	racha = { rutas = { "comba/juego/racha" }, bus = "ui" },
	unirse = { rutas = { "comba/juego/unirse" }, bus = "ui" },
	aplauso_publico = { rutas = { "comba/juego/aplauso_publico" }, bus = "ambiente" },
	ambiente = { rutas = { "comba/juego/ambiente_bucle" }, bus = "ambiente", bucle = true },
	ui_click = { rutas = { "comba/juego/ui_click" }, bus = "ui" },
	ui_hover = { rutas = { "comba/juego/ui_hover" }, bus = "ui" },
	musica_100 = { rutas = { "comba/juego/musica_100_bucle" }, bus = "musica", bucle = true, bpm = 100 },
	musica_120 = { rutas = { "comba/juego/musica_120_bucle" }, bus = "musica", bucle = true, bpm = 120 },
	musica_140 = { rutas = { "comba/juego/musica_140_bucle" }, bus = "musica", bucle = true, bpm = 140 },
	musica_160 = { rutas = { "comba/juego/musica_160_bucle" }, bus = "musica", bucle = true, bpm = 160 },
	molinete_carcajada = { rutas = { "cabrestante/voz/emote_carcajada" }, bus = "voz" },
	molinete_rueda = { rutas = { "cabrestante/sfx/rueda_bucle" }, bus = "sfx", bucle = true },
	badajo_risita = { rutas = { "campanario/voz/emote_risita" }, bus = "voz" },
	badajo_chist = { rutas = { "campanario/voz/emote_chist" }, bus = "voz" },
	badajo_campana = { rutas = { "campanario/sfx/campana_pecho" }, bus = "sfx" },
	badajo_repique = { rutas = { "campanario/sfx/repique" }, bus = "sfx" },
	pita_contar = { rutas = { "pita_cuentasaltos/voz/contar_1", "pita_cuentasaltos/voz/contar_2", "pita_cuentasaltos/voz/contar_3", "pita_cuentasaltos/voz/contar_4" }, bus = "voz", enOrden = true },
	pita_fuera = { rutas = { "pita_cuentasaltos/voz/emote_fuera" }, bus = "voz" },
	tito_vamos = { rutas = { "tito_cordel/voz/emote_vamos" }, bus = "voz" },
	tito_oooh = { rutas = { "tito_cordel/voz/emote_oooh" }, bus = "voz" },
}

-- (Mixing Line) los sonidos van en HOJAS de audio subidas (tools/audio/hojas.luau):
-- "rbxassetid://<hoja>|<inicio>|<duración>" (SonidosHojasComba, generado)
S.IDS = require(script.Parent:WaitForChild("SonidosHojasComba"))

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
	local mejor, dmin = 120, math.huge
	for _, b in { 100, 120, 140, 160 } do if math.abs(b - bpm) < dmin then mejor, dmin = b, math.abs(b - bpm) end end
	return "musica_" .. mejor, bpm / mejor
end

return S
