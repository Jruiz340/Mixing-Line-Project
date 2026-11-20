-- Configuración de sonidos de los golems (generado por sonidos/_gen/config_luau.py).
-- 1) Sube los .ogg de sonidos/golems a Roblox (Asset Manager → Bulk Import).
-- 2) Pega cada id como "rbxassetid://123..." en IDS (la clave es la ruta del archivo sin .ogg).
--    Los ids vacíos simplemente no suenan (no da error).
return {
	-- 3D y móvil
	DISTANCIA_MIN = 10,      -- studs a volumen completo
	DISTANCIA_MAX = 70,      -- studs en que se deja de oír (RollOff InverseTapered)
	VOLUMEN_GENERAL = 1.0,
	MAX_VOCES = 10,          -- sonidos simultáneos (todas las fuentes) antes de descartar los nuevos menos importantes
	PASOS_DISTANCIA = 24,    -- más lejos de la cámara no se reproducen pisadas (19/11/2026: antes 45)
	AMBIENTE_DISTANCIA = 40, -- el bucle de criaturas solo suena cerca
	VOLUMEN = { voz = 0.55, emote = 0.6, paso = 0.32, sfx = 0.6, ambiente = 0.22, ding = 0.5 },

	-- clip de animación → sonido (los emotes están en voz/, los efectos en sfx/)
	ACCIONES = {
		saludar = "voz/emote_saludo", asentir = "voz/emote_afirmar", negar = "voz/emote_negar",
		reir = "voz/emote_risa", feliz = "voz/emote_risa", enojado = "voz/emote_enojo", triste = "voz/emote_triste",
		senalar = "voz/emote_pregunta", explicar = "voz/hablar_*", despertar = "voz/emote_sorpresa",
		dormir = "voz/emote_bostezo", sentarse = "sfx/sentarse", levantarse_sentado = "sfx/sentarse",
		emerger = "sfx/emerger", estatua = "sfx/estatua", despertar_estatua = "sfx/despertar_estatua",
	},
	-- mientras el clip "hablar" está activo y no hay burbuja escribiendo: frases hablar_1..3 con pausas
	HABLAR = { clip = "hablar", pausaMin = 0.25, pausaMax = 0.8 },
	MARCHAS = { caminar = 0.45, correr = 0.5 }, -- volumen relativo de pisadas por clip (19/11/2026: más bajas)

	-- personalidad → blips de diálogo
	PERFIL = {
	primavera = { cadaLetras = 3, variacionTono = 0.115, velocidadTexto = 26.0, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	invierno = { cadaLetras = 3, variacionTono = 0.076, velocidadTexto = 25.2, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	desierto = { cadaLetras = 3, variacionTono = 0.1, velocidadTexto = 26.8, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	otono = { cadaLetras = 4, variacionTono = 0.085, velocidadTexto = 22.9, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	selva = { cadaLetras = 2, variacionTono = 0.175, velocidadTexto = 29.1, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	pantano = { cadaLetras = 2, variacionTono = 0.13, velocidadTexto = 31.9, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	volcan = { cadaLetras = 3, variacionTono = 0.13, velocidadTexto = 26.0, volumenVoz = 0.55, pasoVolumen = 0.45, flota = false },
	arrecife = { cadaLetras = 2, variacionTono = 0.145, velocidadTexto = 28.3, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	cristal = { cadaLetras = 3, variacionTono = 0.13, velocidadTexto = 25.2, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	hongos = { cadaLetras = 3, variacionTono = 0.145, velocidadTexto = 24.4, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	bambu = { cadaLetras = 3, variacionTono = 0.07, velocidadTexto = 26.0, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	sabana = { cadaLetras = 3, variacionTono = 0.094, velocidadTexto = 24.8, volumenVoz = 0.55, pasoVolumen = 0.45, flota = false },
	aurora = { cadaLetras = 4, variacionTono = 0.115, velocidadTexto = 23.7, volumenVoz = 0.5, pasoVolumen = 0.32, flota = true },
	montana = { cadaLetras = 4, variacionTono = 0.085, velocidadTexto = 22.5, volumenVoz = 0.55, pasoVolumen = 0.45, flota = false },
	cerezo = { cadaLetras = 3, variacionTono = 0.13, velocidadTexto = 24.8, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	oeste = { cadaLetras = 3, variacionTono = 0.106, velocidadTexto = 24.4, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	glaciar = { cadaLetras = 4, variacionTono = 0.1, velocidadTexto = 22.9, volumenVoz = 0.55, pasoVolumen = 0.45, flota = false },
	girasoles = { cadaLetras = 2, variacionTono = 0.175, velocidadTexto = 28.3, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	manglar = { cadaLetras = 4, variacionTono = 0.094, velocidadTexto = 24.0, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	luciernagas = { cadaLetras = 3, variacionTono = 0.115, velocidadTexto = 27.6, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	tormenta = { cadaLetras = 2, variacionTono = 0.16, velocidadTexto = 28.3, volumenVoz = 0.5, pasoVolumen = 0.32, flota = true },
	oasis = { cadaLetras = 4, variacionTono = 0.1, velocidadTexto = 24.0, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	ruinas = { cadaLetras = 4, variacionTono = 0.1, velocidadTexto = 23.7, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	playa = { cadaLetras = 3, variacionTono = 0.166, velocidadTexto = 27.2, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	compas = { cadaLetras = 3, variacionTono = 0.18, velocidadTexto = 26.8, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false },
	},

	-- (Mixing Line) los ids salen de las hojas subidas: SonidosHojas (tools/audio)
	IDS = require(script.Parent.SonidosHojas).golems,
}
