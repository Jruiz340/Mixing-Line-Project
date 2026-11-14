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

-- (13/11/2026) La historia entera está en LORE.md (raíz): manda sobre esto.
Story.GUIDE_NAME = "Aria, la Afinadora"
Story.VILLAIN_NAME = "Coda"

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
	escena; StoryClient lo interpreta. Total ≈ 97 s, y se puede saltar.
	El guion plano a plano está en GUION_PROLOGO.md (raíz).
	(13/11/2026, segunda versión: el dueño pidió un lore "denso y heavy",
	con razón para el Silencio. Ver LORE.md: Coda, el Gran Mezclador, perdió
	a su hija Lira y bajó el fader maestro para que nada más terminara; de su
	pena nació el Silencio; la última nota de Lira es la Línea.)
]]
Story.PROLOGUE = {
	-- (13/11/2026, tercera vuelta) El dueño: "algunos diálogos son demasiado
	-- literales, como cuando explica lo que hace la línea; se siente
	-- antinatural". Las frases sugieren; las reglas las enseña el juego.
	{ beat = "open", seconds = 7, text = "Antes de todo hubo una canción. El mundo duraba lo que ella sonara." },
	{ beat = "channels", seconds = 9, text = "Los Mezcladores velaban la Mesa Mayor, para que ningún mundo callara a otro." },
	-- (tercera vuelta) el maestro y el alumno: así pesa la última frase de Aria
	{ beat = "mentor", seconds = 8, text = "Aria le enseñó el oficio. Pronto, el alumno mezclaba mejor que la maestra." },
	-- (14/11, GUION_PROLOGO.md) la caída de Coda en tres planos: la hija, la
	-- voz que se apaga (y él que no la suelta), la súplica de Aria
	{ beat = "lira", seconds = 8, text = "Y cada noche, en el canal de la Melodía, cantaba Lira. Su hija." },
	{ beat = "fading", seconds = 9, text = "Cuando su voz empezó a apagarse, Coda la subió. Noche tras noche. Aunque el mundo se rompiera." },
	{ beat = "plea", seconds = 7, speaker = Story.GUIDE_NAME, text = "Ninguna canción es eterna, Coda. Déjala terminar." },
	{ beat = "fade", seconds = 10, speaker = Story.VILLAIN_NAME, text = "Si nada termina… nada se pierde." },
	{ beat = "silence", seconds = 9, text = "El mundo se detuvo. Y de su pena nació el Silencio: borra el sonido, el color… y el recuerdo." },
	{ beat = "spark", seconds = 6, text = "Pero una nota no quiso callar." },
	{ beat = "line", seconds = 10, text = "Nadie sabe de dónde vino. Solo que, por donde pasa, el mundo recuerda." },
	{ beat = "guide", seconds = 13, speaker = Story.GUIDE_NAME, text = "Yo le enseñé a usar ese fader… Ven. Aún podemos devolverle la voz al mundo. Y a él." },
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
	{ id = "plaza", find = "Plaza", text = "Esto es lo que queda del Campamento. El Silencio también llegó aquí… pero aún podemos arreglarlo." },
	{ id = "jugar", find = "Plaza", ui = "Play", text = "Cuando quieras salir, toca JUGAR. Empieza por Primera Luz: allí caer no cuesta nada." },
	{ id = "tienda", find = "Room_tienda", text = "Ahí viven los ecos: lo que la Línea despierta por el camino. Algunos querrán correr contigo." },
	{ id = "cofre", find = "ChestLid", text = "Pásate por el cofre cada día. Guarda latidos: te devuelven al último lugar seguro." },
	{ id = "taller", find = "Room_taller", text = "El taller del Profe Noob. Dice que cualquiera puede trazar un camino… y tiene razón." },
	{ id = "portales", find = "WorldZone", text = "Esos portales llevan a los mundos. El Silencio aún los cubre. Ya se abrirán." },
	{ id = "fin", find = "Plaza", ui = "Play", text = "Toma, para el viaje: 100 notas y un latido. Escucha bien… la canción te dirá cuándo girar." },
}

--[[
	EL CAMPAMENTO HERIDO (13/11/2026, idea del dueño; LORE.md §6): al
	principio el Silencio también alcanzó el Campamento, y cada canal que la
	Línea recupera le devuelve algo. Un canal se recupera al COMPLETAR su
	nivel (el primero de cada mundo, por ahora). La "etapa" es cuántos hay
	(0 a 4); CampRestore (cliente) pinta lo que toca y, al subir, lo cura.
]]
Story.CAMP_LEVELS = { "PrimeraLuz", "RutaDeAmbar", "SendaDeEscarcha", "LaFragua" }
Story.CAMP_STEPS = {
	"Algo vuelve a sonar en el Campamento: la fogata arde otra vez.",
	"Se oye un tambor a lo lejos. El Campamento se pone en pie.",
	"La fuente vuelve a cantar.",
	"El Silencio se retira del Campamento.",
}

-- Cuántos canales ha recuperado: `progress` es la tabla de progreso
-- (cada nivel es `true` o { done = true, ... }), igual en cliente y servidor.
function Story.campStage(progress)
	local n = 0
	if typeof(progress) ~= "table" then
		return 0
	end
	for _, id in ipairs(Story.CAMP_LEVELS) do
		local raw = progress[id]
		if raw == true or (typeof(raw) == "table" and raw.done == true) then
			n += 1
		end
	end
	return n
end

-- Lo que guarda el jugador: { prologue = true cuando lo terminó o lo saltó,
-- rewarded, camp = la última etapa del Campamento que ya vio curarse }.
function Story.record(raw)
	local r = { prologue = false, rewarded = false, camp = 0 }
	if typeof(raw) == "table" then
		r.prologue = raw.prologue == true
		r.rewarded = raw.rewarded == true
		r.camp = typeof(raw.camp) == "number" and math.clamp(math.floor(raw.camp), 0, #Story.CAMP_LEVELS) or 0
	end
	return r
end

-- Ya vio el Campamento curarse hasta `stage` (nunca más de lo que de
-- verdad ha recuperado, ni hacia atrás).
function Story.seeCamp(record, stage, progress)
	local out = Story.record(record)
	if typeof(stage) ~= "number" or stage ~= stage then
		return out
	end
	out.camp = math.max(out.camp, math.clamp(math.floor(stage), 0, Story.campStage(progress)))
	return out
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
