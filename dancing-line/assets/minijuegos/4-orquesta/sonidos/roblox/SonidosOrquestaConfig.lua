--!strict
--[[
	SonidosOrquestaConfig (ModuleScript) · sonidos de La Orquesta del Granero (formato GolemSonidosConfig / SonidosCore).
	Generado por minijuegos-ritmo/4-orquesta/_gen/lua_sonidos.py. Archivos en sonidos/<ruta>.ogg, OGG mono 44.1 kHz.
	Rellena IDS con los rbxassetid al subir. fusionar(GolemSonidosConfig) añade PERFIL/IDS/ACCIONES sin pisar nada:
	  GolemSonidos.agregar(fuelle, anim, "fuelle") · (remigio, anim, "remigio_pajares") · (lula, anim, "lula_clavijas")
	VOCES DE LOS ANIMALES: cada sección «canta» con las voces del pack v4 (animales/<especie>/voz_1..3) por encima de su timbre
	(nota_<especie>, transpuesto con PlaybackSpeed = 2^((midi - notaBase)/12)). S.vozAnimal(especie) devuelve la ruta.
]]
local S = {}

S.PERFIL = {
	fuelle = { cadaLetras = 3, variacionTono = 0.14, velocidadTexto = 20, volumenVoz = 0.6, pasoVolumen = 0.35, flota = false },
	remigio_pajares = { cadaLetras = 3, variacionTono = 0.06, velocidadTexto = 22, volumenVoz = 0.55, pasoVolumen = 0.2, flota = false },
	lula_clavijas = { cadaLetras = 2, variacionTono = 0.16, velocidadTexto = 36, volumenVoz = 0.55, pasoVolumen = 0.15, flota = false },
}

-- clip -> sonido (relativo al personaje). Sólo clips nuevos; no pisa los de GolemSonidosConfig.
S.ACCIONES = {
	dirigir = "sfx/batuta_aire",
	dar_la = "sfx/diapason",
	bravo = "voz/emote_bravisimo",
	silencio = "voz/emote_oh_no",
	aplausos = "voz/emote_risa_acorde",
	animar_publico = "sfx/fuelle_acorde",
	cuenta_atras = "sfx/fuelle_inspira",
	emocionarse = "voz/emote_emocion",
	limpiar_gafas = "voz/emote_carraspeo",
	golpear_diapason = "voz/emote_la440",
	tararear = "voz/emote_tarari",
	sonrojarse = "voz/emote_risita",
}

-- evento del juego -> lista de rutas (al azar, o en orden con enOrden) · bus de SonidosCore
S.JUEGO = {
	nota_rana = { rutas = { "orquesta/juego/nota_rana" }, bus = "sfx", notaBase = 48 },
	nota_gallina = { rutas = { "orquesta/juego/nota_gallina" }, bus = "sfx", notaBase = 72 },
	nota_vaca = { rutas = { "orquesta/juego/nota_vaca" }, bus = "sfx", notaBase = 36 },
	nota_pato = { rutas = { "orquesta/juego/nota_pato" }, bus = "sfx", notaBase = 60 },
	aviso_rana = { rutas = { "orquesta/juego/aviso_rana" }, bus = "sfx" },
	aviso_gallina = { rutas = { "orquesta/juego/aviso_gallina" }, bus = "sfx" },
	aviso_vaca = { rutas = { "orquesta/juego/aviso_vaca" }, bus = "sfx" },
	aviso_pato = { rutas = { "orquesta/juego/aviso_pato" }, bus = "sfx" },
	entrada_perfecta = { rutas = { "orquesta/juego/entrada_perfecta_1", "orquesta/juego/entrada_perfecta_2", "orquesta/juego/entrada_perfecta_3" }, bus = "sfx", enOrden = true },
	entrada_bien = { rutas = { "orquesta/juego/entrada_bien" }, bus = "sfx" },
	entrada_fallo = { rutas = { "orquesta/juego/entrada_fallo" }, bus = "sfx" },
	gesto_vacio = { rutas = { "orquesta/juego/gesto_vacio" }, bus = "ui" },
	batuta_swish = { rutas = { "orquesta/juego/batuta_swish" }, bus = "sfx" },
	armonia_1 = { rutas = { "orquesta/juego/armonia_1" }, bus = "sfx" },
	armonia_2 = { rutas = { "orquesta/juego/armonia_2" }, bus = "sfx" },
	armonia_3 = { rutas = { "orquesta/juego/armonia_3" }, bus = "sfx" },
	armonia_4 = { rutas = { "orquesta/juego/armonia_4" }, bus = "sfx" },
	armonia_rota = { rutas = { "orquesta/juego/armonia_rota" }, bus = "sfx" },
	palmada = { rutas = { "orquesta/juego/palmada_1", "orquesta/juego/palmada_2", "orquesta/juego/palmada_3" }, bus = "sfx" },
	ovacion_llena = { rutas = { "orquesta/juego/ovacion_llena" }, bus = "sfx" },
	aplauso_publico = { rutas = { "orquesta/juego/aplauso_publico" }, bus = "ambiente" },
	cuenta_1 = { rutas = { "orquesta/juego/cuenta_1" }, bus = "ui" },
	cuenta_2 = { rutas = { "orquesta/juego/cuenta_2" }, bus = "ui" },
	cuenta_3 = { rutas = { "orquesta/juego/cuenta_3" }, bus = "ui" },
	cuenta_4 = { rutas = { "orquesta/juego/cuenta_4" }, bus = "ui" },
	pieza_empieza = { rutas = { "orquesta/juego/pieza_empieza" }, bus = "sfx" },
	rango_bravo = { rutas = { "orquesta/juego/rango_bravo" }, bus = "sfx" },
	rango_aplausos = { rutas = { "orquesta/juego/rango_aplausos" }, bus = "sfx" },
	rango_silencio = { rutas = { "orquesta/juego/rango_silencio" }, bus = "sfx" },
	sello_rango = { rutas = { "orquesta/juego/sello_rango" }, bus = "ui" },
	unirse = { rutas = { "orquesta/juego/unirse" }, bus = "ui" },
	subir_atril = { rutas = { "orquesta/juego/subir_atril" }, bus = "sfx" },
	ambiente = { rutas = { "orquesta/juego/ambiente_bucle" }, bus = "ambiente", bucle = true },
	ui_click = { rutas = { "orquesta/juego/ui_click" }, bus = "ui" },
	ui_hover = { rutas = { "orquesta/juego/ui_hover" }, bus = "ui" },
	musica_polca_pajar = { rutas = { "orquesta/juego/musica_polca_pajar_bucle" }, bus = "musica", bucle = true, bpm = 104 },
	musica_nana_vaca = { rutas = { "orquesta/juego/musica_nana_vaca_bucle" }, bus = "musica", bucle = true, bpm = 88 },
	musica_galop_gallinas = { rutas = { "orquesta/juego/musica_galop_gallinas_bucle" }, bus = "musica", bucle = true, bpm = 120 },
	fuelle_bravisimo = { rutas = { "fuelle/voz/emote_bravisimo" }, bus = "voz" },
	fuelle_risa = { rutas = { "fuelle/voz/emote_risa_acorde" }, bus = "voz" },
	fuelle_laaa = { rutas = { "fuelle/voz/emote_laaa" }, bus = "voz" },
	fuelle_oh_no = { rutas = { "fuelle/voz/emote_oh_no" }, bus = "voz" },
	fuelle_fuellazo = { rutas = { "fuelle/voz/emote_fuellazo" }, bus = "voz" },
	fuelle_acorde = { rutas = { "fuelle/sfx/fuelle_acorde" }, bus = "sfx" },
	fuelle_diapason = { rutas = { "fuelle/sfx/diapason" }, bus = "sfx" },
	fuelle_teclas = { rutas = { "fuelle/sfx/tecla_1", "fuelle/sfx/tecla_2", "fuelle/sfx/tecla_3" }, bus = "sfx" },
	fuelle_batuta = { rutas = { "fuelle/sfx/batuta_aire" }, bus = "sfx" },
	remigio_maestro = { rutas = { "remigio_pajares/voz/emote_maestro" }, bus = "voz" },
	remigio_risa = { rutas = { "remigio_pajares/voz/emote_risa_vieja" }, bus = "voz" },
	remigio_carraspeo = { rutas = { "remigio_pajares/voz/emote_carraspeo" }, bus = "voz" },
	remigio_emocion = { rutas = { "remigio_pajares/voz/emote_emocion" }, bus = "voz" },
	lula_la440 = { rutas = { "lula_clavijas/voz/emote_la440" }, bus = "voz" },
	lula_risita = { rutas = { "lula_clavijas/voz/emote_risita" }, bus = "voz" },
	lula_uy = { rutas = { "lula_clavijas/voz/emote_uy_desafina" }, bus = "voz" },
	lula_tarari = { rutas = { "lula_clavijas/voz/emote_tarari" }, bus = "voz" },
}

S.IDS = {
	["fuelle/sfx/batuta_aire"] = "",
	["fuelle/sfx/carpeta_cierra"] = "",
	["fuelle/sfx/despertar_estatua"] = "",
	["fuelle/sfx/diapason"] = "",
	["fuelle/sfx/emerger"] = "",
	["fuelle/sfx/estatua"] = "",
	["fuelle/sfx/fuelle_acorde"] = "",
	["fuelle/sfx/fuelle_inspira"] = "",
	["fuelle/sfx/paso_1"] = "",
	["fuelle/sfx/paso_2"] = "",
	["fuelle/sfx/paso_3"] = "",
	["fuelle/sfx/sentarse"] = "",
	["fuelle/sfx/tecla_1"] = "",
	["fuelle/sfx/tecla_2"] = "",
	["fuelle/sfx/tecla_3"] = "",
	["fuelle/voz/emote_afirmar"] = "",
	["fuelle/voz/emote_bostezo"] = "",
	["fuelle/voz/emote_bravisimo"] = "",
	["fuelle/voz/emote_enojo"] = "",
	["fuelle/voz/emote_fuellazo"] = "",
	["fuelle/voz/emote_laaa"] = "",
	["fuelle/voz/emote_negar"] = "",
	["fuelle/voz/emote_oh_no"] = "",
	["fuelle/voz/emote_pregunta"] = "",
	["fuelle/voz/emote_risa"] = "",
	["fuelle/voz/emote_risa_acorde"] = "",
	["fuelle/voz/emote_saludo"] = "",
	["fuelle/voz/emote_sorpresa"] = "",
	["fuelle/voz/emote_triste"] = "",
	["fuelle/voz/hablar_1"] = "",
	["fuelle/voz/hablar_2"] = "",
	["fuelle/voz/hablar_3"] = "",
	["fuelle/voz/silaba_01"] = "",
	["fuelle/voz/silaba_02"] = "",
	["fuelle/voz/silaba_03"] = "",
	["fuelle/voz/silaba_04"] = "",
	["fuelle/voz/silaba_05"] = "",
	["fuelle/voz/silaba_06"] = "",
	["fuelle/voz/silaba_07"] = "",
	["fuelle/voz/silaba_08"] = "",
	["fuelle/voz/silaba_09"] = "",
	["fuelle/voz/silaba_10"] = "",
	["orquesta/juego/ambiente_bucle"] = "",
	["orquesta/juego/aplauso_publico"] = "",
	["orquesta/juego/armonia_1"] = "",
	["orquesta/juego/armonia_2"] = "",
	["orquesta/juego/armonia_3"] = "",
	["orquesta/juego/armonia_4"] = "",
	["orquesta/juego/armonia_rota"] = "",
	["orquesta/juego/aviso_gallina"] = "",
	["orquesta/juego/aviso_pato"] = "",
	["orquesta/juego/aviso_rana"] = "",
	["orquesta/juego/aviso_vaca"] = "",
	["orquesta/juego/batuta_swish"] = "",
	["orquesta/juego/cuenta_1"] = "",
	["orquesta/juego/cuenta_2"] = "",
	["orquesta/juego/cuenta_3"] = "",
	["orquesta/juego/cuenta_4"] = "",
	["orquesta/juego/entrada_bien"] = "",
	["orquesta/juego/entrada_fallo"] = "",
	["orquesta/juego/entrada_perfecta_1"] = "",
	["orquesta/juego/entrada_perfecta_2"] = "",
	["orquesta/juego/entrada_perfecta_3"] = "",
	["orquesta/juego/gesto_vacio"] = "",
	["orquesta/juego/musica_galop_gallinas_bucle"] = "",
	["orquesta/juego/musica_nana_vaca_bucle"] = "",
	["orquesta/juego/musica_polca_pajar_bucle"] = "",
	["orquesta/juego/nota_gallina"] = "",
	["orquesta/juego/nota_pato"] = "",
	["orquesta/juego/nota_rana"] = "",
	["orquesta/juego/nota_vaca"] = "",
	["orquesta/juego/ovacion_llena"] = "",
	["orquesta/juego/palmada_1"] = "",
	["orquesta/juego/palmada_2"] = "",
	["orquesta/juego/palmada_3"] = "",
	["orquesta/juego/pieza_empieza"] = "",
	["orquesta/juego/rango_aplausos"] = "",
	["orquesta/juego/rango_bravo"] = "",
	["orquesta/juego/rango_silencio"] = "",
	["orquesta/juego/sello_rango"] = "",
	["orquesta/juego/subir_atril"] = "",
	["orquesta/juego/ui_click"] = "",
	["orquesta/juego/ui_hover"] = "",
	["orquesta/juego/unirse"] = "",
	["lula_clavijas/sfx/paso_1"] = "",
	["lula_clavijas/sfx/paso_2"] = "",
	["lula_clavijas/sfx/paso_3"] = "",
	["lula_clavijas/voz/emote_afirmar"] = "",
	["lula_clavijas/voz/emote_bostezo"] = "",
	["lula_clavijas/voz/emote_enojo"] = "",
	["lula_clavijas/voz/emote_la440"] = "",
	["lula_clavijas/voz/emote_negar"] = "",
	["lula_clavijas/voz/emote_pregunta"] = "",
	["lula_clavijas/voz/emote_risa"] = "",
	["lula_clavijas/voz/emote_risita"] = "",
	["lula_clavijas/voz/emote_saludo"] = "",
	["lula_clavijas/voz/emote_sorpresa"] = "",
	["lula_clavijas/voz/emote_tarari"] = "",
	["lula_clavijas/voz/emote_triste"] = "",
	["lula_clavijas/voz/emote_uy_desafina"] = "",
	["lula_clavijas/voz/hablar_1"] = "",
	["lula_clavijas/voz/hablar_2"] = "",
	["lula_clavijas/voz/hablar_3"] = "",
	["lula_clavijas/voz/silaba_01"] = "",
	["lula_clavijas/voz/silaba_02"] = "",
	["lula_clavijas/voz/silaba_03"] = "",
	["lula_clavijas/voz/silaba_04"] = "",
	["lula_clavijas/voz/silaba_05"] = "",
	["lula_clavijas/voz/silaba_06"] = "",
	["lula_clavijas/voz/silaba_07"] = "",
	["lula_clavijas/voz/silaba_08"] = "",
	["lula_clavijas/voz/silaba_09"] = "",
	["lula_clavijas/voz/silaba_10"] = "",
	["remigio_pajares/sfx/paso_1"] = "",
	["remigio_pajares/sfx/paso_2"] = "",
	["remigio_pajares/sfx/paso_3"] = "",
	["remigio_pajares/voz/emote_afirmar"] = "",
	["remigio_pajares/voz/emote_bostezo"] = "",
	["remigio_pajares/voz/emote_carraspeo"] = "",
	["remigio_pajares/voz/emote_emocion"] = "",
	["remigio_pajares/voz/emote_enojo"] = "",
	["remigio_pajares/voz/emote_maestro"] = "",
	["remigio_pajares/voz/emote_negar"] = "",
	["remigio_pajares/voz/emote_pregunta"] = "",
	["remigio_pajares/voz/emote_risa"] = "",
	["remigio_pajares/voz/emote_risa_vieja"] = "",
	["remigio_pajares/voz/emote_saludo"] = "",
	["remigio_pajares/voz/emote_sorpresa"] = "",
	["remigio_pajares/voz/emote_triste"] = "",
	["remigio_pajares/voz/hablar_1"] = "",
	["remigio_pajares/voz/hablar_2"] = "",
	["remigio_pajares/voz/hablar_3"] = "",
	["remigio_pajares/voz/silaba_01"] = "",
	["remigio_pajares/voz/silaba_02"] = "",
	["remigio_pajares/voz/silaba_03"] = "",
	["remigio_pajares/voz/silaba_04"] = "",
	["remigio_pajares/voz/silaba_05"] = "",
	["remigio_pajares/voz/silaba_06"] = "",
	["remigio_pajares/voz/silaba_07"] = "",
	["remigio_pajares/voz/silaba_08"] = "",
	["remigio_pajares/voz/silaba_09"] = "",
	["remigio_pajares/voz/silaba_10"] = "",
}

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

-- PlaybackSpeed para que el timbre de una especie suene a la nota MIDI pedida
function S.velocidadNota(especie: string, midi: number): number
	local e = S.JUEGO["nota_" .. especie] or S.JUEGO.nota_pato
	return 2 ^ ((midi - (e :: any).notaBase) / 12)
end

-- ruta de una voz del pack v4 de animales (la busca el SonidosCore del lobby)
function S.vozAnimal(especie: string, n: number?): string
	return ("animales/%s/voz_%d"):format(especie, n or rng:NextInteger(1, 3))
end

return S
