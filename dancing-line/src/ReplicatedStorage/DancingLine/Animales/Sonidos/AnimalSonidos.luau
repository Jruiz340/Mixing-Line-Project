--!strict
-- AnimalSonidos: vocalizaciones, sonido feliz, pisadas/alas/nado y ambiente de los 62 animales del lobby.
-- Va en el CLIENTE, junto al AnimalAnimator (animaciones/pack/roblox).
--
--   local AnimalSonidos = require(path.AnimalSonidos)
--   local a = gestor:agregar(modelo)                       -- AnimalAnimator
--   AnimalSonidos.agregar(modelo, a)                       -- especie = atributo "Especie" del modelo
--   AnimalSonidos.feliz(modelo)                            -- al acariciar / interactuar
--   AnimalSonidos.voz(modelo)                              -- una vocalización al azar
--
-- Los clips disparan solos su sonido (feliz, comer, dormir, aullar, rugir, trompeta, cascabel, croar…).
local Core = require(script.Parent.SonidosCore)
local CFG = require(script.Parent.AnimalSonidosConfig)
local FASES = require(script.Parent.FasesPasos).animales

local AnimalSonidos = {}
local porModelo: { [Model]: any } = {}
local rng = Random.new()
local grupo = Core.grupo("Animales")
grupo.Volume = CFG.VOLUMEN_GRUPO or 1 -- (19/11/2026) todo un poco más bajo

local function ruta(f: any, r: string): (string?, number)
	local tono = 1
	local at = r:find("@")
	if at then tono = tonumber(r:sub(at + 1)) or 1; r = r:sub(1, at - 1) end
	r = r:gsub("<talla>", f.ani.esp.talla)
	if r:find("%*") then r = r:gsub("%*", tostring(rng:NextInteger(1, 3))) end
	local clave = if r:sub(1, 7) == "_comun/" then r else f.ani.especie .. "/" .. r
	return CFG.IDS[clave], tono
end

local function contiene(t: { string }, x: string): boolean
	for _, v in t do if v == x then return true end end
	return false
end

local function actualizarBucles(f: any)
	local A = f.ani
	local anim = A.anim
	local base = anim.base and anim.base.c and anim.base.c.nombre or "idle"
	local acc = anim.acc and not anim.acc.saliendo and anim.acc.c and anim.acc.c.nombre or nil
	local actual = acc or base
	local cerca = Core.cerca(f, CFG.AMBIENTE_DISTANCIA)
	-- dormir: ronquido compartido por talla (los osos usan su propio bucle de ambiente)
	local dormido = contiene(CFG.DORMIR.clips, actual)
	if dormido and cerca and not (A.esp.ambiente and contiene(A.esp.ambienteEn, "dormir")) then
		Core.bucle(f, "dormir", (ruta(f, CFG.DORMIR.sonido)), "ambiente")
	else
		Core.bucle(f, "dormir", nil, "ambiente")
	end
	-- ambiente propio (ronroneo, rumia, burbujas…)
	if A.esp.ambiente and cerca and contiene(A.esp.ambienteEn, actual) then
		Core.bucle(f, "ambiente", CFG.IDS[A.especie .. "/ambiente_bucle"], "ambiente")
	else
		Core.bucle(f, "ambiente", nil, "ambiente")
	end
	-- clips extra en bucle (jadear, comer_bambu largo…) mientras dura el clip
	for clip, r in A.esp.extra do
		if r:find("_bucle$") then
			Core.bucle(f, "extra_" .. clip, if actual == clip and cerca then CFG.IDS[A.especie .. "/" .. r] else nil, "sfx")
		end
	end
end

function AnimalSonidos.agregar(modelo: Model, anim: any, especie: string?)
	local esp = especie or (modelo:GetAttribute("Especie") :: string)
	local datos = CFG.ESPECIES[esp]
	if not datos then warn("AnimalSonidos: especie sin sonidos", esp); return nil end
	local ancla = modelo:FindFirstChild("Pivote_head", true) or modelo:FindFirstChild("cabeza", true) or modelo.PrimaryPart
	if not (ancla and ancla:IsA("BasePart")) then ancla = modelo.PrimaryPart end
	local f = Core.fuente(modelo, ancla :: BasePart, CFG, grupo)
	f.ani = { especie = esp, esp = datos, anim = anim, t = 0, proxVoz = rng:NextNumber(CFG.VOCES_ESPONTANEAS.min, CFG.VOCES_ESPONTANEAS.max) }
	porModelo[modelo] = f
	Core.observar(f, anim, FASES[esp], {
		alPisar = function(f2, clip, i)
			local set = datos.pasos[clip.nombre]
			if not set or not Core.cerca(f2, CFG.PASOS_DISTANCIA) then return end
			local n = #(FASES[esp] and FASES[esp][clip.nombre] or { 0, 0.5 })
			-- cuadrúpedos: 4 apoyos por ciclo → las patas traseras más suaves
			local vol = if n >= 4 and i % 2 == 0 then 0.6 else 1
			Core.tocar(f2, CFG.IDS["_comun/pasos/" .. set .. "_" .. tostring(rng:NextInteger(1, 3))], "paso", { volumen = vol, variacion = 0.07 })
		end,
		alCambiarBase = function(f2, clip)
			-- marchas sin patas (serpiente, koi, mariposa, rodadora): un sonido al empezar y el ritmo lo pone cadaFrame
			f2.ani.tMarcha = 0
		end,
		alAccion = function(f2, clip)
			local n = clip.nombre
			local r = datos.extra[n]
			if r then
				if not r:find("_bucle$") then Core.tocar(f2, CFG.IDS[esp .. "/" .. r], "voz", { variacion = 0.03 }) end
				return
			end
			local comun = CFG.ACCIONES[n]
			if comun then
				local id, tono = ruta(f2, comun)
				Core.tocar(f2, id, if comun:find("_comun") then "sfx" else "voz", { tono = tono, variacion = 0.04 })
			end
		end,
		cadaFrame = function(f2, dt)
			local A = f2.ani
			A.t += dt
			-- marchas sin fases (sin patas): pisada/aleteo/nado a ritmo fijo
			local b = anim.base and anim.base.c
			if b and datos.pasos[b.nombre] and not (FASES[esp] and FASES[esp][b.nombre]) then
				A.tMarcha = (A.tMarcha or 0) + dt * (anim.base.ritmo or 1)
				local periodo = math.max(0.25, b.dur / 2)
				if A.tMarcha >= periodo and Core.cerca(f2, CFG.PASOS_DISTANCIA) then
					A.tMarcha = 0
					Core.tocar(f2, CFG.IDS["_comun/pasos/" .. datos.pasos[b.nombre] .. "_" .. tostring(rng:NextInteger(1, 3))], "paso", { variacion = 0.07 })
				end
			end
			if A.t >= 0.5 then
				-- voces espontáneas en idle con jugador cerca
				A.proxVoz -= A.t
				if A.proxVoz <= 0 then
					A.proxVoz = rng:NextNumber(CFG.VOCES_ESPONTANEAS.min, CFG.VOCES_ESPONTANEAS.max)
					local enIdle = (b and b.nombre == "idle") and not anim.acc
					if enIdle and Core.cerca(f2, CFG.VOCES_ESPONTANEAS.distancia) then AnimalSonidos.voz(f2.modelo) end
				end
				A.t = 0
				actualizarBucles(f2)
			end
		end,
	})
	return f
end

function AnimalSonidos.quitar(modelo: Model)
	local f = porModelo[modelo]
	if f then Core.olvidar(f); porModelo[modelo] = nil end
end

function AnimalSonidos.voz(modelo: Model, cual: number?)
	local f = porModelo[modelo]; if not f then return end
	Core.tocar(f, CFG.IDS[f.ani.especie .. "/voz_" .. tostring(cual or rng:NextInteger(1, 3))], "voz", { variacion = 0.05 })
end

function AnimalSonidos.feliz(modelo: Model)
	local f = porModelo[modelo]; if not f then return end
	Core.tocar(f, CFG.IDS[f.ani.especie .. "/feliz"], "voz", { variacion = 0.03 })
end

return AnimalSonidos
