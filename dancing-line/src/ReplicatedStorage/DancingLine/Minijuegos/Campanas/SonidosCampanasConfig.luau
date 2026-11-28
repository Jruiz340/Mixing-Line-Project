--!strict
--[[
	SonidosCampanasConfig (ModuleScript) · sonidos de La Campanería (formato GolemSonidosConfig / SonidosCore).
	Generado por minijuegos-ritmo/5-campanas/_gen/lua_sonidos.py. Archivos en sonidos/<ruta>.ogg, OGG mono 44.1 kHz.
	Rellena IDS con los rbxassetid al subir. fusionar(GolemSonidosConfig) añade PERFIL/IDS/ACCIONES sin pisar nada:
	  GolemSonidos.agregar(crisol, anim, "fundidor") · (adelina, anim, "adelina_repiques") · (gaspar, anim, "gaspar_cigueno")
	CAMPANAS: campana_<i> = golpe afinado (Do Re Mi Sol La Do'); campana_<i>_sostenida = bucle de redoble para las notas largas
	(se para al soltar); campana_<i>_fallo = «clanc» tapado. Los autómatas usan los mismos sonidos.
]]
local S = {}

S.PERFIL = {
	fundidor = { cadaLetras = 3, variacionTono = 0.1, velocidadTexto = 18, volumenVoz = 0.65, pasoVolumen = 0.45, flota = false },
	adelina_repiques = { cadaLetras = 2, variacionTono = 0.2, velocidadTexto = 26, volumenVoz = 0.7, pasoVolumen = 0.2, flota = false },
	gaspar_cigueno = { cadaLetras = 3, variacionTono = 0.12, velocidadTexto = 22, volumenVoz = 0.55, pasoVolumen = 0.15, flota = false },
}

-- clip -> sonido (relativo al personaje). Sólo clips nuevos; no pisa los de GolemSonidosConfig.
S.ACCIONES = {
	martillar = "sfx/martillazo_1",
	tararear = "voz/emote_hmmm",
	armonia = "sfx/resoplido_humo",
	bravo = "voz/emote_bronce",
	silencio = "voz/emote_refunfuno",
	aplausos = "voz/emote_risa_horno",
	fallo = "sfx/yunque_suelo",
	cuenta_atras = "sfx/sombrerete",
	animar_publico = "sfx/martillazo_2",
	tirar_soga = "voz/emote_dindon",
	contar_dindon = "voz/emote_dindon",
	gritar = "voz/emote_que",
	recordar_boda = "voz/emote_suspiro_boda",
	reganar = "voz/emote_risa_abuela",
	crotorear = "voz/emote_crotoreo",
	suspirar = "voz/emote_suspiro",
	mirar_reloj = "voz/emote_puntual",
	repartir = "voz/emote_oh",
}

-- evento del juego -> lista de rutas (al azar, o en orden con enOrden) · bus de SonidosCore
S.JUEGO = {
	campana_1 = { rutas = { "campanas/juego/campana_1_do" }, bus = "sfx", midi = 60 },
	campana_1_sostenida = { rutas = { "campanas/juego/campana_1_do_sostenida_bucle" }, bus = "sfx", bucle = true },
	campana_1_fallo = { rutas = { "campanas/juego/campana_1_do_fallo" }, bus = "sfx" },
	campana_2 = { rutas = { "campanas/juego/campana_2_re" }, bus = "sfx", midi = 62 },
	campana_2_sostenida = { rutas = { "campanas/juego/campana_2_re_sostenida_bucle" }, bus = "sfx", bucle = true },
	campana_2_fallo = { rutas = { "campanas/juego/campana_2_re_fallo" }, bus = "sfx" },
	campana_3 = { rutas = { "campanas/juego/campana_3_mi" }, bus = "sfx", midi = 64 },
	campana_3_sostenida = { rutas = { "campanas/juego/campana_3_mi_sostenida_bucle" }, bus = "sfx", bucle = true },
	campana_3_fallo = { rutas = { "campanas/juego/campana_3_mi_fallo" }, bus = "sfx" },
	campana_4 = { rutas = { "campanas/juego/campana_4_sol" }, bus = "sfx", midi = 67 },
	campana_4_sostenida = { rutas = { "campanas/juego/campana_4_sol_sostenida_bucle" }, bus = "sfx", bucle = true },
	campana_4_fallo = { rutas = { "campanas/juego/campana_4_sol_fallo" }, bus = "sfx" },
	campana_5 = { rutas = { "campanas/juego/campana_5_la" }, bus = "sfx", midi = 69 },
	campana_5_sostenida = { rutas = { "campanas/juego/campana_5_la_sostenida_bucle" }, bus = "sfx", bucle = true },
	campana_5_fallo = { rutas = { "campanas/juego/campana_5_la_fallo" }, bus = "sfx" },
	campana_6 = { rutas = { "campanas/juego/campana_6_do2" }, bus = "sfx", midi = 72 },
	campana_6_sostenida = { rutas = { "campanas/juego/campana_6_do2_sostenida_bucle" }, bus = "sfx", bucle = true },
	campana_6_fallo = { rutas = { "campanas/juego/campana_6_do2_fallo" }, bus = "sfx" },
	campana_mayor = { rutas = { "campanas/juego/campana_mayor" }, bus = "sfx" },
	armonia_repique = { rutas = { "campanas/juego/armonia_repique" }, bus = "sfx" },
	armonia_rota = { rutas = { "campanas/juego/armonia_rota" }, bus = "sfx" },
	tano_perfecto = { rutas = { "campanas/juego/tano_perfecto" }, bus = "sfx" },
	tano_bien = { rutas = { "campanas/juego/tano_bien" }, bus = "sfx" },
	tano_vacio = { rutas = { "campanas/juego/tano_vacio" }, bus = "ui" },
	cuenta_1 = { rutas = { "campanas/juego/cuenta_1" }, bus = "ui" },
	cuenta_2 = { rutas = { "campanas/juego/cuenta_2" }, bus = "ui" },
	cuenta_3 = { rutas = { "campanas/juego/cuenta_3" }, bus = "ui" },
	cuenta_4 = { rutas = { "campanas/juego/cuenta_4" }, bus = "ui" },
	cancion_empieza = { rutas = { "campanas/juego/cancion_empieza" }, bus = "sfx" },
	rango_repique = { rutas = { "campanas/juego/rango_repique" }, bus = "sfx" },
	rango_aplausos = { rutas = { "campanas/juego/rango_aplausos" }, bus = "sfx" },
	rango_silencio = { rutas = { "campanas/juego/rango_silencio" }, bus = "sfx" },
	unirse = { rutas = { "campanas/juego/unirse" }, bus = "ui" },
	pisar_circulo = { rutas = { "campanas/juego/pisar_circulo" }, bus = "sfx" },
	automata_cuerda = { rutas = { "campanas/juego/automata_cuerda" }, bus = "sfx" },
	automata_tictac = { rutas = { "campanas/juego/automata_tictac" }, bus = "sfx" },
	partitura_entrega = { rutas = { "campanas/juego/partitura_entrega" }, bus = "sfx" },
	ambiente = { rutas = { "campanas/juego/ambiente_bucle" }, bus = "ambiente", bucle = true },
	ui_click = { rutas = { "campanas/juego/ui_click" }, bus = "ui" },
	ui_hover = { rutas = { "campanas/juego/ui_hover" }, bus = "ui" },
	musica_repique_boda = { rutas = { "campanas/juego/musica_repique_boda_bucle" }, bus = "musica", bucle = true, bpm = 100 },
	musica_campanas_alba = { rutas = { "campanas/juego/musica_campanas_alba_bucle" }, bus = "musica", bucle = true, bpm = 84 },
	musica_tarantela_campanario = { rutas = { "campanas/juego/musica_tarantela_campanario_bucle" }, bus = "musica", bucle = true, bpm = 126 },
	fundidor_hmmm = { rutas = { "fundidor/voz/emote_hmmm" }, bus = "voz" },
	fundidor_bronce = { rutas = { "fundidor/voz/emote_bronce" }, bus = "voz" },
	fundidor_risa = { rutas = { "fundidor/voz/emote_risa_horno" }, bus = "voz" },
	fundidor_refunfuno = { rutas = { "fundidor/voz/emote_refunfuno" }, bus = "voz" },
	fundidor_martillazo = { rutas = { "fundidor/sfx/martillazo_1", "fundidor/sfx/martillazo_2", "fundidor/sfx/martillazo_3" }, bus = "sfx" },
	fundidor_humo = { rutas = { "fundidor/sfx/resoplido_humo" }, bus = "sfx" },
	fundidor_colada = { rutas = { "fundidor/sfx/colada" }, bus = "sfx" },
	fundidor_horno = { rutas = { "fundidor/sfx/horno_bucle" }, bus = "ambiente", bucle = true },
	fundidor_sombrerete = { rutas = { "fundidor/sfx/sombrerete" }, bus = "sfx" },
	fundidor_yunque = { rutas = { "fundidor/sfx/yunque_suelo" }, bus = "sfx" },
	adelina_dindon = { rutas = { "adelina_repiques/voz/emote_dindon" }, bus = "voz" },
	adelina_que = { rutas = { "adelina_repiques/voz/emote_que" }, bus = "voz" },
	adelina_risa = { rutas = { "adelina_repiques/voz/emote_risa_abuela" }, bus = "voz" },
	adelina_boda = { rutas = { "adelina_repiques/voz/emote_suspiro_boda" }, bus = "voz" },
	gaspar_crotoreo = { rutas = { "gaspar_cigueno/voz/emote_crotoreo" }, bus = "voz" },
	gaspar_suspiro = { rutas = { "gaspar_cigueno/voz/emote_suspiro" }, bus = "voz" },
	gaspar_puntual = { rutas = { "gaspar_cigueno/voz/emote_puntual" }, bus = "voz" },
	gaspar_oh = { rutas = { "gaspar_cigueno/voz/emote_oh" }, bus = "voz" },
}

-- (Mixing Line, 28/11/2026) "rbxassetid://<hoja>|<inicio>|<duración>" (SonidosHojasCampanas, generado
-- por tools/minijuegos/hojas_campanas.luau)
S.IDS = require(script.Parent:WaitForChild("SonidosHojasCampanas"))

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

return S
