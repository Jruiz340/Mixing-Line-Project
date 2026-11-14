--[[
	Story (13/11/2026) — LA HISTORIA: "LA GRAN MEZCLA" (fase D de
	PLAN_HISTORIA_Y_ECONOMIA.md; el dueño dijo sí el 13/11/2026).

	El mundo de Mixing Line era una canción: cada bioma, un canal de una mesa
	de mezclas (la primavera, la melodía; el desierto, el ritmo; la nieve,
	la armonía; el volcán, los graves). Llegó el Silencio, una bruma gris que
	borra el color y el sonido, y apagó los canales. Solo quedó una chispa:
	la Línea, que vive mientras avanza al pulso. La Afinadora, la vieja
	técnica de sonido del Campamento de los Mezcladores, la recoge: si la
	Línea recorre los mundos, su música vuelve.

	Aquí solo hay DATOS y reglas (sin Roblox: se prueban en Lune): los planos
	de la cinemática del prólogo, las paradas del recorrido por el
	campamento, lo que dice la Afinadora y el premio de la primera vez. Lo
	monta StoryClient (cliente, cada jugador ve su propia historia, como los
	animales); el servidor guarda `_story` y da el premio (StoryDone).
]]

local Story = {}

Story.GUIDE_NAME = "La Afinadora"

-- El premio del prólogo, una sola vez: para el viaje.
Story.REWARD = { notas = 100, hearts = 1 }

-- Los cuatro canales de la mesa: su mundo, su portada y lo que suenan.
Story.CHANNELS = {
	{ id = "primavera", cover = "alba", label = "LA MELODÍA", color = { 120, 206, 160 } },
	{ id = "desierto", cover = "ambar", label = "EL RITMO", color = { 246, 190, 110 } },
	{ id = "nieve", cover = "escarcha", label = "LA ARMONÍA", color = { 170, 196, 255 } },
	{ id = "volcan", cover = "fragua", label = "LOS GRAVES", color = { 255, 130, 104 } },
}

--[[
	LA CINEMÁTICA DEL PRÓLOGO: planos con su duración y su frase (una por
	plano, nunca más: "mostrar, no explicar"). `beat` dice qué pasa en la
	escena; StoryClient lo interpreta. Total ≈ 62 s, y se puede saltar.
]]
Story.PROLOGUE = {
	{ beat = "open", seconds = 7, text = "Al principio, el mundo era una canción." },
	{ beat = "channels", seconds = 10, text = "Cada mundo sonaba en su canal: la melodía, el ritmo, la armonía y los graves." },
	{ beat = "silence", seconds = 10, text = "Hasta que llegó el Silencio, y los apagó uno a uno." },
	{ beat = "spark", seconds = 7, text = "Solo quedó una chispa…" },
	{ beat = "line", seconds = 11, text = "…la Línea. No puede detenerse: solo gira con el pulso." },
	{ beat = "guide", seconds = 10, speaker = Story.GUIDE_NAME, text = "Si la Línea recorre los mundos, su música volverá. Ven: te enseño el campamento." },
	{ beat = "close", seconds = 3, text = "" },
}

function Story.prologueSeconds()
	local total = 0
	for _, shot in ipairs(Story.PROLOGUE) do
		total += shot.seconds
	end
	return total
end

--[[
	EL RECORRIDO por el campamento: cinco paradas cortas, una frase cada una.
	`find` es el nombre de lo que se busca en el lobby (Workspace.Lobby)
	para mirar hacia allí; `ui` señala un botón de la interfaz.
]]
Story.TOUR = {
	{ id = "plaza", find = "Plaza", text = "Este es el Campamento de los Mezcladores. Aquí vuelve todo lo que la Línea recupera." },
	{ id = "jugar", find = "Plaza", ui = "Play", text = "Con JUGAR eliges un tramo de canción. Empieza por Primera Luz: allí revivir y la guía son gratis." },
	{ id = "tienda", find = "Room_tienda", text = "En la tienda viven los ecos: personajes que la Línea despertó. Con tus notas puedes llevarlos." },
	{ id = "cofre", find = "ChestLid", text = "Cada día, el cofre: notas y corazones. Un corazón te devuelve al último checkpoint." },
	{ id = "taller", find = "Room_taller", text = "El taller del Profe Noob: aquí se construyen caminos nuevos. Cualquiera puede hacer niveles." },
	{ id = "portales", find = "WorldZone", text = "Los portales llevan a los mundos. El Silencio aún los cubre: se abrirán al recuperar cada canal." },
	{ id = "fin", find = "Plaza", ui = "Play", text = "Toma: 100 notas y un corazón para el viaje. Cuando quieras, toca JUGAR." },
}

-- Lo que guarda el jugador: { prologue = true cuando lo terminó o lo saltó, rewarded }.
function Story.record(raw)
	local r = { prologue = false, rewarded = false }
	if typeof(raw) == "table" then
		r.prologue = raw.prologue == true
		r.rewarded = raw.rewarded == true
	end
	return r
end

-- Acabar el prólogo (verlo entero o saltarlo): el premio, una sola vez.
function Story.finish(record)
	local out = Story.record(record)
	local first = not out.rewarded
	out.prologue = true
	out.rewarded = true
	return out, first and Story.REWARD or nil
end

return Story
