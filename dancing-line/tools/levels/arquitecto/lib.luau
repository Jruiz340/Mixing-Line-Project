--[[
	Arquitecto — biblioteca compartida (11/11/2026).

	NO toca el código del juego (src/). Solo lee/valida guiones JSON y ayuda
	a generar cuadernos de práctica en tools/. Ver LEEME.md.
]]

local fs = require("@lune/fs")
local serde = require("@lune/serde")
local process = require("@lune/process")

local Lib = {}

Lib.ROUTE_STYLES = {
	path = true, planks = true, rails = true, racing = true, stones = true,
	walkway = true, trench = true, keys = true, none = true, bridge = true,
}
Lib.MESA_STYLES = {
	pillars = true, island = true, wall = true, lake = true, plane = true,
	-- sin "style" = meseta-cinta (el default / zona de confort)
}
Lib.FORMS = { rise = true, float = true, side = true, none = true }

-- Presets de Vida.luau (animación fluida). "crumble" se declara en vida pero
-- se aplica con bridges/sec.crumble en el cuaderno.
Lib.VIDA_KINDS = {
	ninguno = true,
	metro_cubos = true,
	losas_al_golpe = true,
	estandartes = true,
	latido = true,
	heroe_surge = true,
	despegan = true,
	pilares_tension = true,
	ola_stagger = true,
	bob = true,
	crumble = true,
}

-- Escala Winter (banco copia_winter): senda estrecha, mesetas chicas.
Lib.WINTER = {
	width = 5,
	mesaWidthMax = 8,
	spbHint = 13, -- con BPM ~84 ≈ 18 studs/s en el ejercicio; en niveles reales ≥28
	propHint = "props 1–2× el ancho de la línea; nada de pilares de 60",
}

Lib.PREGUNTAS = {
	{ key = "1_viaje", label = "¿Cuál es el viaje, en una frase con dirección?" },
	{ key = "2_forma", label = "¿Cuál es la forma única del nivel, y de cuántas maneras se ordena?" },
	{ key = "3_musical", label = "¿Qué forma musical tiene? (¿vuelve algo? ¿escala? ¿se transforma?)" },
	{ key = "4_contraste", label = "¿Cuál es su contraste, y dónde va?" },
	{ key = "5_color", label = "¿Qué color se guarda, y para cuándo?" },
	{ key = "6_mirar", label = "¿Qué se mira en cada escena?" },
	{ key = "7_camara", label = "¿Qué hace la cámara en cada escena?" },
}

local function isRgb(c)
	return type(c) == "table" and #c >= 3
		and type(c[1]) == "number" and type(c[2]) == "number" and type(c[3]) == "number"
end

local function nonempty(s, minLen)
	minLen = minLen or 8
	if type(s) ~= "string" then
		return false
	end
	local stripped = string.gsub(s, "%s", "")
	return #stripped >= minLen
end

function Lib.resolvePath(path)
	if fs.isFile(path) then
		return path
	end
	local under = "tools/levels/arquitecto/" .. path
	if fs.isFile(under) then
		return under
	end
	local guion = "tools/levels/arquitecto/guiones/" .. path
	if fs.isFile(guion) then
		return guion
	end
	if not string.find(path, "%.json$") then
		return Lib.resolvePath(path .. ".json")
	end
	return nil
end

function Lib.loadGuion(path)
	local resolved = Lib.resolvePath(path)
	assert(resolved, "no encuentro el guion: " .. tostring(path)
		.. " (prueba tools/levels/arquitecto/guiones/<nombre>.json)")
	return serde.decode("json", fs.readFile(resolved)), resolved
end

function Lib.floorSignature(sec)
	local route = (sec.route and sec.route.style) or "path"
	local mesa = (sec.mesa and sec.mesa.style) or "meseta"
	return route .. "|" .. mesa
end

--[[
	Valida el guion. Devuelve { ok, errors = {}, warnings = {} }.
	errors = bloquean plantilla / checklist.
	warnings = zona de confort, escala, etc.
]]
function Lib.validate(g)
	local errors, warnings = {}, {}
	local function err(msg)
		table.insert(errors, msg)
	end
	local function warn(msg)
		table.insert(warnings, msg)
	end

	if type(g) ~= "table" then
		return { ok = false, errors = { "el guion no es una tabla JSON" }, warnings = {} }
	end
	if type(g.id) ~= "string" or not string.match(g.id, "^[%w_]+$") then
		err("id: obligatorio, solo letras/números/_ (ej. RutaDeAmbar)")
	end
	if not nonempty(g.name, 3) then
		err("name: nombre visible del nivel")
	end

	local P = g.preguntas or {}
	for _, q in ipairs(Lib.PREGUNTAS) do
		if not nonempty(P[q.key], 12) then
			err("preguntas." .. q.key .. ": " .. q.label .. " (mín. ~12 caracteres; del tema PROPIO, no del original)")
		end
	end

	-- atajos de las 7 preguntas también pueden vivir arriba (viaje, etc.)
	if nonempty(g.viaje, 8) and not nonempty(P["1_viaje"], 12) then
		-- ok si está arriba; ya falló arriba si faltaba en preguntas
	end

	local audio = g.audio or {}
	if type(audio.bpm) ~= "number" or audio.bpm < 60 or audio.bpm > 220 then
		err("audio.bpm: número entre 60 y 220 (medir con tools/levels/tempo/)")
	end
	if type(audio.offset) ~= "number" then
		err("audio.offset: primer golpe en segundos (número)")
	end
	if type(audio.spb) ~= "number" or audio.spb < 8 then
		err("audio.spb: studs por golpe (número ≥ 8)")
	elseif audio.bpm and audio.spb then
		local speed = audio.spb * audio.bpm / 60
		local escala = g.escala or "winter"
		if escala ~= "banco" and speed < 27.5 then
			err(string.format("velocidad %.1f studs/s < 28 (mínimo del juego). Sube spb o bpm, o usa escala \"banco\" solo para ejercicios", speed))
		elseif escala == "banco" and speed < 10 then
			warn(string.format("ejercicio de banco a %.1f studs/s (copia_winter usó ~18)", speed))
		end
	end
	if type(audio.audioId) ~= "string" or #audio.audioId < 3 then
		warn("audio.audioId vacío: el cuaderno saldrá sin canción hasta que lo pongas")
	end

	if g.mapeo ~= nil and type(g.mapeo) ~= "string" then
		err("mapeo: ruta string al JSON del dueño, o null")
	elseif type(g.mapeo) == "string" and not fs.isFile(g.mapeo) then
		err("mapeo: no existe el archivo " .. g.mapeo)
	end
	if g.mapeo == nil and (g.taps == nil or type(g.taps) ~= "table" or #g.taps < 8) then
		warn("sin mapeo ni taps (≥8): la plantilla dejará TAPS = {} para que los rellenes; lo ideal es mapeo del dueño")
	end

	local secs = g.secciones
	if type(secs) ~= "table" or #secs < 4 then
		err("secciones: mínimo 4 terrenos (lo bueno: 6–8, como Winter)")
	elseif #secs < 6 then
		warn("solo " .. #secs .. " secciones; el estudio pide 6–8 terrenos con vocabulario corto")
	elseif #secs > 10 then
		warn(#secs .. " secciones: riesgo de caos; Winter suele ir a 6–8")
	end

	local escala = g.escala or "winter"
	if escala ~= "winter" and escala ~= "normal" and escala ~= "banco" then
		err("escala: \"winter\" (recomendado), \"normal\" o \"banco\" (solo ejercicios)")
	end
	if escala == "normal" then
		warn("escala normal: fácil caer en mesetas enormes. Preferir winter (senda 5, mesa ≤8)")
	end

	local seenIds = {}
	local pathOnlyStreak = 0
	if type(secs) == "table" then
		for i, sec in ipairs(secs) do
			local tag = "secciones[" .. i .. "]"
			if type(sec) ~= "table" then
				err(tag .. ": no es un objeto")
			else
				if type(sec.id) ~= "string" or #sec.id < 1 then
					err(tag .. ".id obligatorio")
				elseif seenIds[sec.id] then
					err(tag .. ".id duplicado: " .. sec.id)
				else
					seenIds[sec.id] = true
				end
				if type(sec.b0) ~= "number" or type(sec.b1) ~= "number" or sec.b1 <= sec.b0 then
					err(tag .. ": b0 < b1 en golpes")
				end
				if i > 1 and type(secs[i - 1]) == "table" and type(secs[i - 1].b1) == "number" and type(sec.b0) == "number" then
					if math.abs(sec.b0 - secs[i - 1].b1) > 0.01 then
						warn(tag .. ": b0 no encaja con b1 de la sección anterior (hueco o solape)")
					end
				end
				local form = sec.form or "rise"
				if not Lib.FORMS[form] then
					err(tag .. ".form: rise|float|side|none")
				end
				local rs = sec.route and sec.route.style or "path"
				if not Lib.ROUTE_STYLES[rs] then
					err(tag .. ".route.style inválido: " .. tostring(rs))
				end
				local ms = sec.mesa and sec.mesa.style
				if ms ~= nil and not Lib.MESA_STYLES[ms] then
					err(tag .. ".mesa.style inválido: " .. tostring(ms))
				end
				if not nonempty(sec.se_mira, 6) then
					err(tag .. ".se_mira: qué mira el jugador en esta escena")
				end
				if not nonempty(sec.momento, 6) then
					err(tag .. ".momento: un set piece / suceso de esta sección")
				end
				if type(sec.vocabulario) ~= "table" or #sec.vocabulario < 1 or #sec.vocabulario > 4 then
					err(tag .. ".vocabulario: 1–4 formas/palabras (pocas, grandes, limpias)")
				end
				if not sec.camara or type(sec.camara) ~= "table" then
					err(tag .. ".camara: { fov, offset=[x,y,z], ... }")
				elseif type(sec.camara.fov) ~= "number" or type(sec.camara.offset) ~= "table" or #sec.camara.offset < 3 then
					err(tag .. ".camara: fov numérico y offset de 3 números")
				end
				local pal = sec.paleta or {}
				for _, key in ipairs({ "sky", "path" }) do
					if not isRgb(pal[key]) then
						err(tag .. ".paleta." .. key .. ": RGB {r,g,b}")
					end
				end
				-- suelo que se pisa: cap o water según lake
				if ms == "lake" then
					if not isRgb(pal.water) and not isRgb(pal.cap) then
						err(tag .. ".paleta: lake necesita water o cap")
					end
				elseif not isRgb(pal.cap) then
					err(tag .. ".paleta.cap: color del suelo (no solo del adorno)")
				end
				if not isRgb(pal.body) and ms ~= "lake" and ms ~= "none" then
					warn(tag .. ".paleta.body ausente (acantilado/bajo)")
				end

				local mw = sec.mesa and sec.mesa.width
				local pathW = (escala == "winter" or escala == "banco") and Lib.WINTER.width or 8
				-- Mínimos reales del kit (LevelKit): muralla y surco.
				if ms == "wall" then
					local need = pathW + 2.6
					if type(mw) ~= "number" or mw + 1e-3 < need then
						err(tag .. string.format(".mesa.style=wall necesita width ≥ %.1f (path %d); tienes %s", need, pathW, tostring(mw)))
					end
				end
				if rs == "trench" then
					local need = pathW + 4 -- hw*2 + 2*wall(2)
					if type(mw) ~= "number" or mw + 1e-3 < need then
						err(tag .. string.format(".route=trench necesita mesa.width ≥ %.0f con path %d; tienes %s. En escala winter usa rails/stones/walkway", need, pathW, tostring(mw)))
					elseif (escala == "winter" or escala == "banco") and need > Lib.WINTER.mesaWidthMax then
						err(tag .. ": trench no cabe en escala winter (pide meseta ≥ " .. need .. ", máx winter " .. Lib.WINTER.mesaWidthMax .. "). Elige otro route.style")
					end
				end
				if escala == "winter" or escala == "banco" then
					if type(mw) == "number" and mw > Lib.WINTER.mesaWidthMax then
						err(tag .. string.format(".mesa.width=%s > %d (escala %s)", tostring(mw), Lib.WINTER.mesaWidthMax, escala))
					elseif mw == nil and ms ~= "lake" then
						warn(tag .. ".mesa.width: conviene fijarlo ≤ " .. Lib.WINTER.mesaWidthMax .. " en escala " .. escala)
					end
				elseif type(mw) == "number" and mw > 24 then
					warn(tag .. ".mesa.width=" .. mw .. " enorme (zona de confort / sector de prueba)")
				end

				-- zona de confort: path + meseta por defecto
				local comfort = (rs == "path") and (ms == nil)
				if comfort then
					pathOnlyStreak += 1
				else
					pathOnlyStreak = 0
				end
				if pathOnlyStreak >= 2 then
					err(tag .. ": dos o más secciones seguidas con route=path y mesa por defecto (meseta-cinta). Cambia el SUELO (route.style o mesa.style), no solo el adorno")
				end
				if i > 1 and type(secs[i - 1]) == "table" then
					if Lib.floorSignature(sec) == Lib.floorSignature(secs[i - 1]) then
						err(tag .. ": mismo suelo que la sección anterior (" .. Lib.floorSignature(sec) .. "). El original cambia el camino, no solo el decorado")
					end
				end
				if sec.vacio ~= true and sec.vacio ~= false then
					warn(tag .. ".vacio: true/false (¿esta escena respira?)")
				end

				-- Vida / animación fluida (ANIMACIONES.md)
				local vida = sec.vida
				if type(vida) ~= "table" then
					err(tag .. ".vida: obligatorio { llegada, ritmo, heroe, suceso } — ver arquitecto/ANIMACIONES.md")
				else
					local llegada = vida.llegada or sec.form
					if llegada and not Lib.FORMS[llegada] then
						err(tag .. ".vida.llegada: rise|float|side|none")
					elseif llegada and sec.form and llegada ~= sec.form then
						warn(tag .. ".vida.llegada≠form: unifica (form del kit = llegada)")
					end
					local active = 0
					for _, key in ipairs({ "ritmo", "heroe", "suceso" }) do
						local kind = vida[key] or "ninguno"
						if not Lib.VIDA_KINDS[kind] then
							err(tag .. ".vida." .. key .. " inválido: " .. tostring(kind))
						elseif kind ~= "ninguno" then
							active += 1
						end
					end
					if active == 0 then
						err(tag .. ".vida: al menos uno de ritmo/heroe/suceso ≠ ninguno (si no, la sección está muerta)")
					end
					if i > 1 and type(secs[i - 1]) == "table" and type(secs[i - 1].vida) == "table" then
						local prev = secs[i - 1]
						local sameMotion = (vida.ritmo or "ninguno") == (prev.vida.ritmo or "ninguno")
							and (vida.heroe or "ninguno") == (prev.vida.heroe or "ninguno")
							and (vida.suceso or "ninguno") == (prev.vida.suceso or "ninguno")
						local sameForm = (sec.form or "rise") == (prev.form or "rise")
						if sameMotion and sameForm then
							err(tag .. ": misma llegada+vida que la sección anterior. Cambia form y/o ritmo/heroe/suceso")
						end
					end
				end
			end
		end
	end

	-- contraste y color guardado deben citar secciones existentes
	local contraste = g.contraste
	if type(contraste) == "table" then
		if not nonempty(contraste.que, 6) then
			err("contraste.que: qué es el contraste (del tema propio)")
		end
		if type(contraste.donde) == "string" and secs and not seenIds[contraste.donde] then
			err("contraste.donde: sección desconocida " .. contraste.donde)
		end
	else
		warn("contraste: { que, donde } recomendado (pregunta 4)")
	end
	local cg = g.color_guardado
	if type(cg) == "table" then
		if not nonempty(cg.que, 4) then
			err("color_guardado.que")
		end
		if type(cg.cuando) == "string" and secs and not seenIds[cg.cuando] then
			err("color_guardado.cuando: sección desconocida " .. cg.cuando)
		end
	else
		warn("color_guardado: { que, cuando } recomendado (pregunta 5)")
	end

	return { ok = #errors == 0, errors = errors, warnings = warnings }
end

function Lib.printReport(report, title)
	print("=== " .. (title or "Arquitecto") .. " ===")
	if #report.errors == 0 then
		print("OK: sin errores")
	else
		print("ERRORES (" .. #report.errors .. "):")
		for _, e in ipairs(report.errors) do
			print("  ✗ " .. e)
		end
	end
	if #report.warnings > 0 then
		print("Avisos (" .. #report.warnings .. "):")
		for _, w in ipairs(report.warnings) do
			print("  ! " .. w)
		end
	end
	return report.ok
end

function Lib.argPath(defaultName)
	local a = process.args[1]
	if a and a ~= "" then
		return a
	end
	return defaultName or "guiones/_ejemplo_caravana.json"
end

function Lib.ensureDir(path)
	-- path relativo tipo tools/levels/arquitecto/borradores
	if fs.isDir(path) then
		return
	end
	local parts = string.split(path, "/")
	local cur = ""
	for i, p in ipairs(parts) do
		cur = i == 1 and p or (cur .. "/" .. p)
		if not fs.isDir(cur) then
			fs.writeDir(cur)
		end
	end
end

return Lib
