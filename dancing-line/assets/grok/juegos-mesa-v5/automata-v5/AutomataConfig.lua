--[[
	AutomataConfig (ModuleScript) · automata-v5 · Mixing Line
	El contrincante: retratos por ánimo y globos de diálogo para la pantalla del tablero (tablero-v5).
	Cada elemento: { t, p, r = {x, y, w, h}, id, anim } (+ png, fuente, tam, color, alin).
	- r en píxeles 1x, RELATIVO a la tarjeta de la máquina ("tarjeta_der" de TableroConfig), con los MISMOS números que dibujan las maquetas.
	- El retrato sustituye a tarjeta_der_retrato (mismo tamaño y encuadre: 68x68 escritorio, 74x74 móvil), entre retrato_fondo y retrato_marco.
	- Globos 9-slice, SliceScale 0.5; r ya incluye la sombra (pad/2). El texto lo pones tú (nunito, tinta #3A281B).
	- Solo se muestra UN globo a la vez. ZIndex: por encima de la cabecera del panel.
	- Escritorio: cola a la izquierda y globo hacia el borde derecho para no tapar el subtítulo de la cabecera; frases cortas (≤ 12 letras, p. ej. "¡Tu turno!"). Si una frase es más larga, ensancha w (el globo puede salirse del panel hasta el borde de la pantalla).
	- Con títulos largos (SERPIENTES Y ESCALERAS) baja el globo 12 px y usa h = 80, como en la maqueta 09.
]]
local Config = {}
Config.SliceScale = 0.5
Config.Retratos = { neutral = "automata_retrato_neutral", pensando = "automata_retrato_pensando", contento = "automata_retrato_contento", sorpresa = "automata_retrato_sorpresa", triste = "automata_retrato_triste" }
-- qué ánimo poner en cada momento de la partida
Config.Eventos = { esperando = "neutral", su_turno = "pensando", buena_jugada_suya = "contento", gana = "contento", buena_jugada_tuya = "sorpresa", pierde = "triste", empate = "neutral" }
-- puntos de "pensando": 3 frames en bucle
Config.PuntosPensando = { frames = {"puntos_pensando_1", "puntos_pensando_2", "puntos_pensando_3"}, segundos_por_frame = 0.25 }
-- animaciones sugeridas: aparecer_globo = escala 0.6→1 con rebote (0,18 s) desde la punta de la cola; cambio de ánimo = fundido 0,12 s
Config.Elementos = {
	escritorio = {
		{ t = "ImageLabel", p = "tarjeta_der", r = {x = 278, y = 22, w = 68, h = 68}, id = "retrato", anim = nil, png = "automata_retrato_neutral" },
		{ t = "ImageLabel", p = "tarjeta_der", r = {x = 257, y = -98, w = 178, h = 118}, id = "globo_normal", anim = "aparecer_globo", png = "globo_normal_izq" },
		{ t = "TextLabel", p = "globo_normal", r = {x = 29, y = 21, w = 120, h = 58}, id = "globo_normal_texto", anim = nil, fuente = "nunito", tam = 21, color = "tinta", alin = "centro" },
		{ t = "ImageLabel", p = "tarjeta_der", r = {x = 248, y = -108, w = 186, h = 126}, id = "globo_grito", anim = "aparecer_globo", png = "globo_grito_izq" },
		{ t = "TextLabel", p = "globo_grito", r = {x = 37, y = 29, w = 112, h = 54}, id = "globo_grito_texto", anim = nil, fuente = "nunito", tam = 22, color = "tinta", alin = "centro" },
		{ t = "ImageLabel", p = "tarjeta_der", r = {x = 264, y = -95, w = 164, h = 118}, id = "globo_pensando", anim = "aparecer_globo", png = "globo_pensando_izq" },
		{ t = "ImageLabel", p = "globo_pensando", r = {x = 48, y = 32, w = 68, h = 28}, id = "globo_pensando_puntos", anim = "puntos_pensando", png = "puntos_pensando_2" },
	},
	movil = {
		{ t = "ImageLabel", p = "tarjeta_der", r = {x = 23, y = 23, w = 74, h = 74}, id = "retrato", anim = nil, png = "automata_retrato_neutral" },
		{ t = "ImageLabel", p = "tarjeta_der", r = {x = 31, y = -97, w = 314, h = 118}, id = "globo_normal", anim = "aparecer_globo", png = "globo_normal_izq" },
		{ t = "TextLabel", p = "globo_normal", r = {x = 29, y = 21, w = 256, h = 58}, id = "globo_normal_texto", anim = nil, fuente = "nunito", tam = 21, color = "tinta", alin = "centro" },
		{ t = "ImageLabel", p = "tarjeta_der", r = {x = 22, y = -107, w = 224, h = 126}, id = "globo_grito", anim = "aparecer_globo", png = "globo_grito_izq" },
		{ t = "TextLabel", p = "globo_grito", r = {x = 37, y = 29, w = 150, h = 54}, id = "globo_grito_texto", anim = nil, fuente = "nunito", tam = 22, color = "tinta", alin = "centro" },
		{ t = "ImageLabel", p = "tarjeta_der", r = {x = 38, y = -94, w = 204, h = 118}, id = "globo_pensando", anim = "aparecer_globo", png = "globo_pensando_izq" },
		{ t = "ImageLabel", p = "globo_pensando", r = {x = 68, y = 32, w = 68, h = 28}, id = "globo_pensando_puntos", anim = "puntos_pensando", png = "puntos_pensando_2" },
	},
}
return Config
