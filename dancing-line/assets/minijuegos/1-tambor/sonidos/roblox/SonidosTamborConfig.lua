--!strict
--[[
	SonidosTamborConfig (ModuleScript) · sonidos del Tambor del Compás (formato GolemSonidosConfig / SonidosCore).
	Generado por minijuegos-ritmo/1-tambor/_gen/lua_sonidos.py. Archivos en sonidos/<ruta>.ogg (wav al lado).
	Rellena IDS con los rbxassetid al subir. fusionar(GolemSonidosConfig) añade PERFIL/IDS/ACCIONES sin pisar nada:
	  GolemSonidos.agregar(golem, anim, "metronomo") · GolemSonidos.agregar(maestra, anim, "maestra_celestina") · ("don_garzon")
	Los golpes del juego NO van por clip: los dispara el código del juego en el tiempo exacto con JUEGO[evento].
]]
local S = {}

S.PERFIL = {
	metronomo = { cadaLetras = 3, variacionTono = 0.05, velocidadTexto = 20, volumenVoz = 0.55, pasoVolumen = 0.4, flota = false },
	maestra_celestina = { cadaLetras = 2, variacionTono = 0.1, velocidadTexto = 30, volumenVoz = 0.5, pasoVolumen = 0.22, flota = false },
	don_garzon = { cadaLetras = 2, variacionTono = 0.16, velocidadTexto = 34, volumenVoz = 0.55, pasoVolumen = 0.18, flota = false },
}

-- clip -> sonido (relativo al personaje). Sólo clips nuevos; no pisa los de GolemSonidosConfig.
S.ACCIONES = {
	aprobar = "voz/emote_afirmar",
	decepcion = "voz/emote_negar",
	celebrar_fiebre = "voz/emote_risa",
	ensenar = "voz/emote_pregunta",
	reverencia_final = "sfx/ding",
	vitorear = "voz/emote_saludo",
	reganar = "voz/emote_enojo",
	anunciar = "voz/hablar_1",
}

-- evento del juego -> lista de rutas (se elige una al azar) · tipo de bus de SonidosCore
S.JUEGO = {
	pum = { rutas = { "tambor/juego/pum_1", "tambor/juego/pum_2", "tambor/juego/pum_3" }, bus = "sfx" },
	tac = { rutas = { "tambor/juego/tac_1", "tambor/juego/tac_2", "tambor/juego/tac_3" }, bus = "sfx" },
	pum_perfecto = { rutas = { "tambor/juego/pum_perfecto" }, bus = "sfx" },
	tac_perfecto = { rutas = { "tambor/juego/tac_perfecto" }, bus = "sfx" },
	juicio_perfecto = { rutas = { "tambor/juego/juicio_perfecto" }, bus = "ui" },
	juicio_bien = { rutas = { "tambor/juego/juicio_bien" }, bus = "ui" },
	fallo = { rutas = { "tambor/juego/fallo" }, bus = "sfx" },
	metronomo_tic = { rutas = { "tambor/juego/metronomo_tic" }, bus = "ui" },
	metronomo_toc = { rutas = { "tambor/juego/metronomo_toc" }, bus = "ui" },
	cuenta_3 = { rutas = { "tambor/juego/cuenta_3" }, bus = "ui" },
	cuenta_2 = { rutas = { "tambor/juego/cuenta_2" }, bus = "ui" },
	cuenta_1 = { rutas = { "tambor/juego/cuenta_1" }, bus = "ui" },
	cuenta_ya = { rutas = { "tambor/juego/cuenta_ya" }, bus = "sfx" },
	frase_completa = { rutas = { "tambor/juego/frase_completa" }, bus = "ui" },
	redoble = { rutas = { "tambor/juego/redoble" }, bus = "sfx" },
	platillo = { rutas = { "tambor/juego/platillo" }, bus = "sfx" },
	fiebre_on = { rutas = { "tambor/juego/fiebre_on" }, bus = "sfx" },
	fiebre_bucle = { rutas = { "tambor/juego/fiebre_bucle" }, bus = "musica", bucle = true },
	victoria = { rutas = { "tambor/juego/victoria" }, bus = "sfx" },
	resultado_suave = { rutas = { "tambor/juego/resultado_suave" }, bus = "sfx" },
	sello_rango = { rutas = { "tambor/juego/sello_rango" }, bus = "ui" },
	aplauso_publico = { rutas = { "tambor/juego/aplauso_publico" }, bus = "ambiente" },
	ambiente_escenario = { rutas = { "tambor/juego/ambiente_escenario_bucle" }, bus = "ambiente", bucle = true },
	ui_click = { rutas = { "tambor/juego/ui_click" }, bus = "ui" },
	ui_hover = { rutas = { "tambor/juego/ui_hover" }, bus = "ui" },
	maestra_contar = { rutas = { "maestra_celestina/voz/contar_1", "maestra_celestina/voz/contar_2", "maestra_celestina/voz/contar_3", "maestra_celestina/voz/contar_4" }, bus = "voz", enOrden = true },
	maestra_palmada = { rutas = { "maestra_celestina/sfx/palmada_1", "maestra_celestina/sfx/palmada_2", "maestra_celestina/sfx/palmada_3" }, bus = "sfx" },
	garzon_anunciar = { rutas = { "don_garzon/voz/anunciar_1", "don_garzon/voz/anunciar_2" }, bus = "voz" },
	garzon_ole = { rutas = { "don_garzon/voz/emote_ole" }, bus = "voz" },
	garzon_aleteo = { rutas = { "don_garzon/sfx/aleteo_1", "don_garzon/sfx/aleteo_2", "don_garzon/sfx/aleteo_3" }, bus = "sfx" },
}

S.IDS = {
	["don_garzon/sfx/aleteo_1"] = "",
	["don_garzon/sfx/aleteo_2"] = "",
	["don_garzon/sfx/aleteo_3"] = "",
	["don_garzon/sfx/megafono_encender"] = "",
	["don_garzon/sfx/paso_1"] = "",
	["don_garzon/sfx/paso_2"] = "",
	["don_garzon/sfx/paso_3"] = "",
	["don_garzon/voz/anunciar_1"] = "",
	["don_garzon/voz/anunciar_2"] = "",
	["don_garzon/voz/emote_afirmar"] = "",
	["don_garzon/voz/emote_bostezo"] = "",
	["don_garzon/voz/emote_enojo"] = "",
	["don_garzon/voz/emote_negar"] = "",
	["don_garzon/voz/emote_ole"] = "",
	["don_garzon/voz/emote_pregunta"] = "",
	["don_garzon/voz/emote_risa"] = "",
	["don_garzon/voz/emote_saludo"] = "",
	["don_garzon/voz/emote_sorpresa"] = "",
	["don_garzon/voz/emote_triste"] = "",
	["don_garzon/voz/graznido"] = "",
	["don_garzon/voz/hablar_1"] = "",
	["don_garzon/voz/hablar_2"] = "",
	["don_garzon/voz/hablar_3"] = "",
	["don_garzon/voz/silaba_01"] = "",
	["don_garzon/voz/silaba_02"] = "",
	["don_garzon/voz/silaba_03"] = "",
	["don_garzon/voz/silaba_04"] = "",
	["don_garzon/voz/silaba_05"] = "",
	["don_garzon/voz/silaba_06"] = "",
	["don_garzon/voz/silaba_07"] = "",
	["don_garzon/voz/silaba_08"] = "",
	["don_garzon/voz/silaba_09"] = "",
	["don_garzon/voz/silaba_10"] = "",
	["metronomo/sfx/ambiente_bucle"] = "",
	["metronomo/sfx/despertar_estatua"] = "",
	["metronomo/sfx/ding"] = "",
	["metronomo/sfx/emerger"] = "",
	["metronomo/sfx/estatua"] = "",
	["metronomo/sfx/paso_1"] = "",
	["metronomo/sfx/paso_2"] = "",
	["metronomo/sfx/paso_3"] = "",
	["metronomo/sfx/sentarse"] = "",
	["metronomo/voz/emote_afirmar"] = "",
	["metronomo/voz/emote_bostezo"] = "",
	["metronomo/voz/emote_enojo"] = "",
	["metronomo/voz/emote_negar"] = "",
	["metronomo/voz/emote_pregunta"] = "",
	["metronomo/voz/emote_risa"] = "",
	["metronomo/voz/emote_saludo"] = "",
	["metronomo/voz/emote_sorpresa"] = "",
	["metronomo/voz/emote_triste"] = "",
	["metronomo/voz/hablar_1"] = "",
	["metronomo/voz/hablar_2"] = "",
	["metronomo/voz/hablar_3"] = "",
	["metronomo/voz/silaba_01"] = "",
	["metronomo/voz/silaba_02"] = "",
	["metronomo/voz/silaba_03"] = "",
	["metronomo/voz/silaba_04"] = "",
	["metronomo/voz/silaba_05"] = "",
	["metronomo/voz/silaba_06"] = "",
	["metronomo/voz/silaba_07"] = "",
	["metronomo/voz/silaba_08"] = "",
	["metronomo/voz/silaba_09"] = "",
	["metronomo/voz/silaba_10"] = "",
	["tambor/juego/ambiente_escenario_bucle"] = "",
	["tambor/juego/aplauso_publico"] = "",
	["tambor/juego/cuenta_1"] = "",
	["tambor/juego/cuenta_2"] = "",
	["tambor/juego/cuenta_3"] = "",
	["tambor/juego/cuenta_ya"] = "",
	["tambor/juego/fallo"] = "",
	["tambor/juego/fiebre_bucle"] = "",
	["tambor/juego/fiebre_on"] = "",
	["tambor/juego/frase_completa"] = "",
	["tambor/juego/juicio_bien"] = "",
	["tambor/juego/juicio_perfecto"] = "",
	["tambor/juego/metronomo_tic"] = "",
	["tambor/juego/metronomo_toc"] = "",
	["tambor/juego/platillo"] = "",
	["tambor/juego/pum_1"] = "",
	["tambor/juego/pum_2"] = "",
	["tambor/juego/pum_3"] = "",
	["tambor/juego/pum_perfecto"] = "",
	["tambor/juego/redoble"] = "",
	["tambor/juego/resultado_suave"] = "",
	["tambor/juego/sello_rango"] = "",
	["tambor/juego/tac_1"] = "",
	["tambor/juego/tac_2"] = "",
	["tambor/juego/tac_3"] = "",
	["tambor/juego/tac_perfecto"] = "",
	["tambor/juego/ui_click"] = "",
	["tambor/juego/ui_hover"] = "",
	["tambor/juego/victoria"] = "",
	["maestra_celestina/sfx/palmada_1"] = "",
	["maestra_celestina/sfx/palmada_2"] = "",
	["maestra_celestina/sfx/palmada_3"] = "",
	["maestra_celestina/sfx/paso_1"] = "",
	["maestra_celestina/sfx/paso_2"] = "",
	["maestra_celestina/sfx/paso_3"] = "",
	["maestra_celestina/voz/contar_1"] = "",
	["maestra_celestina/voz/contar_2"] = "",
	["maestra_celestina/voz/contar_3"] = "",
	["maestra_celestina/voz/contar_4"] = "",
	["maestra_celestina/voz/emote_afirmar"] = "",
	["maestra_celestina/voz/emote_bostezo"] = "",
	["maestra_celestina/voz/emote_bravo"] = "",
	["maestra_celestina/voz/emote_chist"] = "",
	["maestra_celestina/voz/emote_enojo"] = "",
	["maestra_celestina/voz/emote_negar"] = "",
	["maestra_celestina/voz/emote_pregunta"] = "",
	["maestra_celestina/voz/emote_risa"] = "",
	["maestra_celestina/voz/emote_saludo"] = "",
	["maestra_celestina/voz/emote_sorpresa"] = "",
	["maestra_celestina/voz/emote_triste"] = "",
	["maestra_celestina/voz/hablar_1"] = "",
	["maestra_celestina/voz/hablar_2"] = "",
	["maestra_celestina/voz/hablar_3"] = "",
	["maestra_celestina/voz/silaba_01"] = "",
	["maestra_celestina/voz/silaba_02"] = "",
	["maestra_celestina/voz/silaba_03"] = "",
	["maestra_celestina/voz/silaba_04"] = "",
	["maestra_celestina/voz/silaba_05"] = "",
	["maestra_celestina/voz/silaba_06"] = "",
	["maestra_celestina/voz/silaba_07"] = "",
	["maestra_celestina/voz/silaba_08"] = "",
	["maestra_celestina/voz/silaba_09"] = "",
	["maestra_celestina/voz/silaba_10"] = "",
}

-- añade PERFIL / ACCIONES / IDS a la config de GolemSonidos (misma tabla compartida por require)
function S.fusionar(cfg: any)
	for k, v in S.PERFIL do if cfg.PERFIL[k] == nil then cfg.PERFIL[k] = v end end
	for k, v in S.ACCIONES do if cfg.ACCIONES[k] == nil then cfg.ACCIONES[k] = v end end
	for k, v in S.IDS do if cfg.IDS[k] == nil or cfg.IDS[k] == "" then cfg.IDS[k] = v end end
end

-- id de un evento de juego (nil si aún no se ha subido)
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

return S
