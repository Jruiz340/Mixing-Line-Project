-- Prueba pura (sin Roblox): datos + clips de los personajes de la Fase 3 (mentores, Pinta, Lucero). Ejecutar: luau test_mentores.luau
local Data = require("./roblox/MentoresData")
local NOMBRES = { "concha", "tarabita", "diapason", "cantera", "barlovento", "pinta", "lucero", "lucero_muda" }
local LISTA = { "body", "neck", "head", "earL", "earR", "jaw", "jawL", "jawR", "tail", "tail2", "wingL", "wingR", "leg1", "leg2", "leg3", "leg4", "hair", "bugHair", "bug1", "bug2", "bug3", "armL", "armR", "legL", "legR", "bugSide", "arm2L", "arm2R", "crit1", "crit2", "crit3", "crit4" }
local ORDEN = {}
for i, g in LISTA do ORDEN[g] = i end
local REQ = { "idle", "caminar", "correr", "girar_izq", "girar_der", "saludar", "hablar", "explicar", "senalar", "asentir", "negar", "feliz", "enojado", "triste", "reir",
	"sentarse", "sentado", "levantarse_sentado", "dormir", "despertar", "bailar", "emerger", "estatua", "despertar_estatua", "secundario", "secundario_quieto",
	"criaturas", "criaturas_quietas", "idle_mirar", "idle_estirar", "idle_sacudir", "idle_criaturas", "echarse", "dormirse", "levantarse", "embestir", "gesto" }
local REQ_L = { "idle", "caminar", "correr", "girar_izq", "girar_der", "saludar", "hablar", "asentir", "negar", "feliz", "triste", "senalar", "tocar_afro", "mirar_mariquita", "timida", "bailar", "sentarse", "levantarse_sentado", "mariquitas", "criaturas",
	"tararear", "tocar_labios", "callar", "gesto_sigue", "escuchar", "llorar_sin_voz", "cantar", "tocar_nota", "apoyarse_borde", "buscar_con_la_mano", "gestos_mudos" }
local EXTRA = { concha = { "soplar_texto", "pasar_pagina", "lampara", "asomarse", "reir_bajito" }, tarabita = { "girar_manivela", "silbar_cable", "asomar_por_ventana", "senalar_al_otro_lado" },
	diapason = { "golpear_diapason", "brindar", "mirar_horizonte", "carcajada", "timon" }, cantera = { "tocar_roca", "alumbrar", "cargar_soga", "asentir_seca" },
	barlovento = { "bufanda_al_viento", "leer_nubes", "soltar", "sonreir_despacio" }, pinta = { "zumbar_voz", "idle_curiosa" } }
local errores, total = 0, 0
local function err(s) errores += 1; print("ERROR: " .. s) end
local totalParts, totalClips = 0, 0
for _, n in NOMBRES do
	local d = Data["mentor_" .. n]
	if not d then err("falta datos " .. n) continue end
	if d.blocks ~= #d.parts then err(n .. ": blocks != #parts") end
	totalParts += #d.parts
	for g, _ in d.pivots do
		if not ORDEN[g] then err(n .. ": grupo fuera de ORDEN: " .. g) end
		local pa = d.parents[g]
		if not pa or (pa ~= "Raiz" and not d.pivots[pa]) then err(n .. ": padre inválido de " .. g)
		elseif pa ~= "Raiz" and ORDEN[pa] and ORDEN[g] and ORDEN[pa] >= ORDEN[g] then err(n .. ": el padre " .. pa .. " se crea después de " .. g) end
	end
	local nombres = {}
	for _, p in d.parts do
		if not d.pivots[p.group] then err(n .. ": pieza " .. p.name .. " con grupo sin pivote " .. p.group) end
		if nombres[p.name] then err(n .. ": nombre repetido " .. p.name) end
		nombres[p.name] = true
		if #p.size ~= 3 or p.size[1] <= 0 or p.size[2] <= 0 or p.size[3] <= 0 then err(n .. ": tamaño inválido " .. p.name) end
		if not p.color:match("^#%x%x%x%x%x%x$") then err(n .. ": color inválido " .. p.name) end
	end
	for _, g in { "body", "head", "armL", "armR", "legL", "legR" } do if not d.pivots[g] then err(n .. ": falta pivote " .. g) end end
	-- clips
	local C = require("./roblox/Clips/mentor_" .. n)
	if C.especie ~= "mentor_" .. n then err(n .. ": especie del clip") end
	local nc = 0
	for k, c in C.clips do
		nc += 1
		if type(c) == "string" then
			if not C.clips[c] or type(C.clips[c]) == "string" then err(n .. ": alias roto " .. k .. " -> " .. c) end
			continue
		end
		if c.dur <= 0 then err(n .. ": dur " .. k) end
		for g, chs in c.pistas do
			if not d.pivots[g] then err(n .. ": clip " .. k .. " usa grupo sin pivote " .. g) end
			for ch, tr in chs do
				local last = -1
				for i, t in tr.t do
					if t < last - 1e-6 or t < -1e-6 or t > 1 + 1e-6 then err(n .. ": tiempos " .. k .. "." .. g .. "." .. ch) break end
					last = t
				end
				if #tr.t ~= #tr.v then err(n .. ": t/v " .. k .. "." .. g .. "." .. ch) end
			end
		end
	end
	totalClips += nc
	for _, r in (EXTRA[n] or {}) do if not C.clips[r] then err(n .. ": falta clip propio " .. r) end end
	for _, r in (if n:sub(1, 6) == "lucero" then REQ_L else REQ) do if not C.clips[r] then err(n .. ": falta clip " .. r) end end
	print(string.format("%-15s piezas=%d clips(con alias)=%d alto=%.1f", n, #d.parts, nc, d.totalSize[2]))
end
print(string.format("TOTAL %d piezas, %d clips", totalParts, totalClips))
if errores == 0 then print("TODO BIEN") else print("ERRORES: " .. errores) end
