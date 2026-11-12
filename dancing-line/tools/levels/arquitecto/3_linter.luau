--[[
	Arquitecto 3 — LINTER DE COMPOSICIÓN (11/11/2026).

	1) Vuelve a validar el guion.
	2) Si pasas un .luau de DATOS (salida de práctica o un nivel), mide
	   cosas que el juez NO mira: densidad de piezas, variedad de color,
	   anchos de Floor, si parece "meseta infinita".

	NUNCA modifica archivos. NUNCA escribe en src/.

	Uso, desde dancing-line:
	  lune run tools/levels/arquitecto/3_linter.luau guiones/_ejemplo_caravana.json
	  lune run tools/levels/arquitecto/3_linter.luau guiones/X.json tools/ver/salida/X.luau
	  lune run tools/levels/arquitecto/3_linter.luau guiones/X.json src/ReplicatedStorage/DancingLine/Levels/RutaDeAmbar.luau
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local Lib = require("./lib")

local guionPath = Lib.argPath("guiones/_ejemplo_caravana.json")
local levelPath = process.args[2]

local g, resolved = Lib.loadGuion(guionPath)
print("Guion: " .. resolved)
local report = Lib.validate(g)
Lib.printReport(report, "Linter · guion")

local errors = { table.unpack(report.errors) }
local warnings = { table.unpack(report.warnings) }

-- Checklist de las 7 preguntas (impreso para el dueño / Claude)
print("")
print("--- Checklist 7 preguntas (ESTUDIO §16.8) ---")
for _, q in ipairs(Lib.PREGUNTAS) do
	local ans = (g.preguntas or {})[q.key] or ""
	local ok = type(ans) == "string" and #string.gsub(ans, "%s", "") >= 12
	print((ok and "  [x] " or "  [ ] ") .. q.label)
	if ok then
		print("       → " .. ans)
	end
end

-- Firmas de suelo
if type(g.secciones) == "table" then
	print("")
	print("--- Suelos por sección (route|mesa) ---")
	local comfort = 0
	for i, sec in ipairs(g.secciones) do
		local sig = Lib.floorSignature(sec)
		local mark = ""
		if sig == "path|meseta" then
			comfort += 1
			mark = "  ← zona de confort"
		end
		print(string.format("  %d. %s  %s%s", i, sec.id or "?", sig, mark))
	end
	if comfort >= 2 then
		table.insert(errors, "demasiadas secciones path|meseta (" .. comfort .. ")")
	elseif comfort == 1 then
		table.insert(warnings, "una sección path|meseta está bien; no encadenes más")
	end
end

-- Métricas del archivo de nivel (solo lectura)
if levelPath and levelPath ~= "" then
	print("")
	print("--- Datos del nivel (solo lectura): " .. levelPath .. " ---")
	if not fs.isFile(levelPath) then
		table.insert(errors, "no existe el archivo de nivel: " .. levelPath)
	else
		local okLoad, level = pcall(function()
			return luau.load(fs.readFile(levelPath), { debugName = levelPath })()
		end)
		if not okLoad then
			table.insert(errors, "no pude cargar el .luau: " .. tostring(level))
		else
			local objects = (level.scene and level.scene.objects) or level.objects or {}
			local nPart, nModel, nFloor, nSolid, nAnim = 0, 0, 0, 0, 0
			local animKinds = {}
			local colors = {}
			local floorWidths = {}
			local names = {}
			for _, o in ipairs(objects) do
				if o.t == "model" then
					nModel += 1
				else
					nPart += 1
				end
				local a = o.a or {}
				if a.Anim then
					nAnim += 1
					animKinds[a.Anim] = (animKinds[a.Anim] or 0) + 1
				end
				if a.Floor and o.s then
					nFloor += 1
					-- ancho aprox = min de X/Z del size (camino suele ser el menor lateral)
					local sx, sz = o.s[1] or 0, o.s[3] or 0
					local w = math.min(sx, sz)
					if w > 0.5 and w < 80 then
						table.insert(floorWidths, w)
					end
				end
				if a.Solid then
					nSolid += 1
				end
				if o.c then
					local key = string.format("%d,%d,%d", o.c[1] or 0, o.c[2] or 0, o.c[3] or 0)
					colors[key] = (colors[key] or 0) + 1
				end
				if o.n then
					names[o.n] = (names[o.n] or 0) + 1
				end
			end
			local nColors = 0
			for _ in pairs(colors) do
				nColors += 1
			end
			print(string.format("  objetos: %d (parts %d, models %d)", #objects, nPart, nModel))
			print(string.format("  Floor=%d  Solid=%d  colores distintos≈%d  con Anim=%d", nFloor, nSolid, nColors, nAnim))
			if nAnim > 0 then
				local bits = {}
				for k, c in pairs(animKinds) do
					table.insert(bits, k .. "=" .. c)
				end
				table.sort(bits)
				print("  anims: " .. table.concat(bits, ", "))
			end
			local ratio = #objects > 0 and (nAnim / #objects) or 0
			if nAnim < 8 then
				table.insert(errors, string.format(
					"casi sin animación (%d piezas con Anim). El original se MUEVE: usa Vida + form por sección (ANIMACIONES.md)",
					nAnim))
			elseif ratio < 0.08 then
				table.insert(warnings, string.format(
					"poca animación (%.0f%% de piezas). Revisa vida del guion / Vida.apply",
					ratio * 100))
			else
				print(string.format("  movimiento: %.0f%% de piezas animadas (bien si >8%%)", ratio * 100))
			end
			-- ¿el guion pedía vida y el nivel quedó quieto?
			if type(g.secciones) == "table" then
				local pedian = 0
				for _, sec in ipairs(g.secciones) do
					local v = sec.vida or {}
					for _, key in ipairs({ "ritmo", "heroe", "suceso" }) do
						if v[key] and v[key] ~= "ninguno" then
							pedian += 1
						end
					end
				end
				if pedian >= 3 and nAnim < 8 then
					table.insert(errors, "el guion pide vida (" .. pedian .. " slots) pero el .luau casi no anima — ¿faltó Vida.apply?")
				end
			end
			if #floorWidths > 0 then
				local sum, mx = 0, 0
				for _, w in ipairs(floorWidths) do
					sum += w
					mx = math.max(mx, w)
				end
				local avg = sum / #floorWidths
				print(string.format("  anchos Floor: media %.1f, máx %.1f (%d muestras)", avg, mx, #floorWidths))
				local escala = g.escala or "winter"
				if (escala == "winter" or escala == "banco") and mx > Lib.WINTER.mesaWidthMax + 2 then
					table.insert(errors, string.format(
						"Floor máx %.1f > escala %s (mesa≤%d). Parece meseta grande / zona de confort",
						mx, escala, Lib.WINTER.mesaWidthMax))
				elseif mx > 40 then
					table.insert(warnings, string.format("Floor máx %.1f: se ve a sector de prueba", mx))
				end
			end
			if nColors > 28 then
				table.insert(warnings, nColors .. " colores distintos: demasiados (Winter gana con pocos)")
			elseif nColors > 0 and nColors <= 6 then
				print("  color: vocabulario corto (bien)")
			end
			if #objects > 3500 then
				table.insert(warnings, "muy denso (>3500 objetos); riesgo de caos visual")
			end
			-- ¿hay Backdrop?
			local hasBackdrop = false
			for _, o in ipairs(objects) do
				if o.a and o.a.Backdrop then
					hasBackdrop = true
					break
				end
			end
			if not hasBackdrop then
				table.insert(warnings, "sin Backdrop: el cielo/bruma de Roblox se come el color de escena")
			end
			print("  tip: mira siempre con  lune run tools/ver/tira.luau " .. levelPath)
		end
	end
else
	print("")
	print("(Sin archivo de nivel: solo guion. Pasa la ruta del .luau para métricas.)")
end

print("")
local final = { ok = #errors == 0, errors = errors, warnings = warnings }
local ok = Lib.printReport(final, "Linter · resultado")
if ok then
	print("")
	print("Listo para enseñar SOLO si además miraste la tira y el dueño lo pidió.")
else
	print("")
	print("NO enseñar al dueño todavía. Arregla guion/escala/suelo y vuelve a generar.")
	process.exit(1)
end
