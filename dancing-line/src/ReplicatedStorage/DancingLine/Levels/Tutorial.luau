--[[
	Tutorial
	El unico nivel del juego por ahora (los demas los hace el dueno con el
	editor). Ensena todo en orden, con textos en pantalla en el momento
	justo y sin prisa:

	  1. la linea avanza sola; tocar es girar (giros cada 4 beats);
	  2. las flechas del suelo avisan donde girar;
	  3. diamantes y coronas: pasar por encima;
	  4. la caja con corazon: el checkpoint para continuar;
	  5. mas rapido, con el golpe de la musica (cada 2 beats);
	  6. giros seguidos (cada beat) y el final.

	Un pasillo (sin fieldWidth): el camino se ve claro y no hay arboles.
	Tema "tutorial": la sala de practica, con cubos de colores y pizarras.

	Datos que solo usan los niveles de archivo:
	  hints           = { { t, text, dur } }  textos en pantalla
	  crownTimes      = segundos donde van las coronas (sobre la linea)
	  checkpointTimes = segundos donde van las cajas con corazon
]]

-- 100 bpm: un beat = 0.6 s.
local B = 0.6

local turns = {}
local function add(t)
	table.insert(turns, math.floor(t * 1000 + 0.5) / 1000)
end
-- 1. Cuatro giros con mucho aire (4 beats).
for i = 0, 3 do
	add(6 * B + i * 4 * B)
end
-- 2. Respiro y seis giros cada 2 beats.
for i = 0, 5 do
	add(22 * B + i * 2 * B)
end
-- 3. Respiro y otros seis cada 2 beats.
local respiro = 22 * B + 5 * 2 * B + 4 * B
add(respiro)
for i = 1, 6 do
	add(respiro + i * 2 * B)
end
-- 4. Respiro y cuatro seguidos, uno por beat.
local seguidos = turns[#turns] + 4 * B
for i = 0, 3 do
	add(seguidos + i * B)
end
-- 5. El ultimo giro, con calma.
add(turns[#turns] + 4 * B)

local last = turns[#turns]

return {
	name = "Tutorial",
	theme = "tutorial",

	-- Pista con licencia de Roblox (la misma de antes). Cambiala por una
	-- tuya en el editor (Ritmo > Cancion) o aqui.
	audioId = "rbxassetid://91109027785901",
	bpm = 100,
	firstBeatOffset = 0,
	studsPerBeat = 7,

	turns = turns,

	crownTimes = { turns[3] + 2 * B, turns[8] + B, turns[15] + B },
	checkpointTimes = { turns[5] + B, turns[16] + 2 * B },

	-- Cada texto entra cuando hace falta y se va antes del siguiente.
	hints = {
		{ t = 0.2, dur = 2.2, text = "¡Bienvenido a Mixing Line! La línea avanza sola." },
		{ t = 2.4, dur = 1.0, text = "Toca la pantalla, haz clic o pulsa Espacio para GIRAR" },
		{ t = turns[1] - 0.2, dur = 0.5, text = "¡Ahora!" },
		{ t = turns[1] + 0.3, dur = 2.0, text = "¡Eso es! Las flechas del suelo te dicen dónde girar." },
		{ t = turns[2] + 0.3, dur = 1.9, text = "Pasa por encima de los diamantes para recogerlos." },
		{ t = turns[3] + 0.3, dur = 1.9, text = "¡Una corona! Hay tres en cada nivel." },
		{ t = turns[4] + 0.3, dur = 2.0, text = "Ahora más rápido: gira con el golpe de la música." },
		{ t = turns[5] + 0.1, dur = 2.6, text = "Caja con corazón: si mueres después, puedes continuar desde aquí." },
		{ t = turns[8] + 0.1, dur = 1.1, text = "¡Otra corona!" },
		{ t = turns[11] + 0.3, dur = 2.4, text = "Escucha el ritmo: la música te dice cuándo girar." },
		{ t = turns[15] + 0.1, dur = 1.1, text = "La última corona…" },
		{ t = turns[17] + 0.3, dur = 1.8, text = "Ahora cuatro seguidos: uno, dos, tres, cuatro." },
		{ t = turns[#turns] - 2, dur = 1.8, text = "Y el último…" },
		{ t = last + 0.6, dur = 3, text = "¡Tutorial completado! Ya sabes jugar." },
	},
}
