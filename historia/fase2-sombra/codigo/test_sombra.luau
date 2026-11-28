-- Prueba pura (sin Roblox): datos + clips de los personajes de la sombra. Ejecutar: luau test_sombra.luau
local Data = require("./roblox/PersonajesHistoriaData")
local NOMBRES = { "sordina", "raso", "plomo", "polilla", "batuta", "batuta_dormida" }
local ORDEN = { body=1, neck=1, head=1, earL=1, earR=1, jaw=1, jawL=1, jawR=1, tail=1, tail2=1, wingL=1, wingR=1, leg1=1, leg2=1, leg3=1, leg4=1, hair=1, bugHair=1, bug1=1, bug2=1, bug3=1, armL=1, armR=1, legL=1, legR=1, bugSide=1, arm2L=1, arm2R=1, crit1=1, crit2=1, crit3=1, crit4=1 }
local REQ = { "idle", "caminar", "correr", "girar_izq", "girar_der", "saludar", "hablar", "explicar", "senalar", "asentir", "negar", "feliz", "enojado", "triste", "reir",
	"sentarse", "sentado", "levantarse_sentado", "dormir", "despertar", "bailar", "emerger", "estatua", "despertar_estatua", "secundario", "secundario_quieto",
	"criaturas", "criaturas_quietas", "idle_mirar", "idle_estirar", "idle_sacudir", "idle_criaturas", "echarse", "dormirse", "levantarse", "embestir", "gesto" }
local errores, total = 0, 0
local function err(s) errores += 1; print("ERROR: " .. s) end
local totalParts, totalClips = 0, 0
for _, n in NOMBRES do
	local d = Data["sombra_" .. n]
	if not d then err("falta datos " .. n) continue end
	if d.blocks ~= #d.parts then err(n .. ": blocks != #parts") end
	totalParts += #d.parts
	for g, _ in d.pivots do
		if not ORDEN[g] then err(n .. ": grupo fuera de ORDEN: " .. g) end
		local pa = d.parents[g]
		if not pa or (pa ~= "Raiz" and not d.pivots[pa]) then err(n .. ": padre inválido de " .. g) end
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
	local C = require("./roblox/Clips/sombra_" .. n)
	if C.especie ~= "sombra_" .. n then err(n .. ": especie del clip") end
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
	for _, r in REQ do if not C.clips[r] then err(n .. ": falta clip " .. r) end end
	print(string.format("%-15s piezas=%d clips(con alias)=%d alto=%.1f", n, #d.parts, nc, d.totalSize[2]))
end
print(string.format("TOTAL %d piezas, %d clips", totalParts, totalClips))
if errores == 0 then print("TODO BIEN") else print("ERRORES: " .. errores) end
