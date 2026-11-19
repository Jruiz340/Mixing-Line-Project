-- Sonidos de golems y animales (18/11/2026): cada sonido que piden los
-- módulos está en una hoja subida, con su trozo bien escrito.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Carpeta = Modules:WaitForChild("Animales")

return function(t)
	local S = Carpeta:WaitForChild("Sonidos")
	local Hojas = require(S:WaitForChild("SonidosHojas"))
	local GCFG = require(S:WaitForChild("GolemSonidosConfig"))
	local ACFG = require(S:WaitForChild("AnimalSonidosConfig"))
	local AnimalesData = require(Carpeta:WaitForChild("AnimalesData"))

	local function bien(id)
		if type(id) ~= "string" then
			return false
		end
		local base, ini, dur = id:match("^rbxassetid://(%d+)|([%d%.]+)|([%d%.]+)$")
		return base ~= nil and tonumber(ini) >= 0 and tonumber(dur) > 0 and tonumber(dur) < 30
	end

	t.test("sonidos: todas las entradas de las hojas con id, inicio y duración", function()
		local n = 0
		for _, grupo in { Hojas.golems, Hojas.animales } do
			for clave, id in grupo do
				n += 1
				t.ok(bien(id), clave)
			end
		end
		t.eq(n, 1170, "los 1170 sonidos del paquete")
		t.ok(GCFG.IDS == Hojas.golems and ACFG.IDS == Hojas.animales, "los configs leen las hojas")
	end)

	t.test("sonidos: cada golem tiene sus 31 (voces, emotes, pasos, efectos)", function()
		for nombre in GCFG.PERFIL do
			for _, r in { "sfx/ambiente_bucle", "sfx/ding", "sfx/paso_1", "sfx/paso_3", "voz/silaba_01", "voz/silaba_10", "voz/hablar_3" } do
				t.ok(bien(GCFG.IDS[nombre .. "/" .. r]), nombre .. "/" .. r)
			end
			for _, ruta in GCFG.ACCIONES do
				local r = ruta:gsub("%*", "1")
				t.ok(bien(GCFG.IDS[nombre .. "/" .. r]), nombre .. "/" .. r)
			end
		end
	end)

	t.test("sonidos: cada animal del lobby tiene voces, feliz, pisadas y sus clips propios", function()
		for especie, datos in ACFG.ESPECIES do
			for k = 1, 3 do
				t.ok(bien(ACFG.IDS[especie .. "/voz_" .. k]), especie .. " voz " .. k)
			end
			t.ok(bien(ACFG.IDS[especie .. "/feliz"]), especie .. " feliz")
			for _, set in datos.pasos do
				t.ok(bien(ACFG.IDS["_comun/pasos/" .. set .. "_1"]), especie .. " pasos " .. set)
			end
			for _, r in datos.extra do
				t.ok(bien(ACFG.IDS[especie .. "/" .. r]), especie .. "/" .. r)
			end
			if datos.ambiente then
				t.ok(bien(ACFG.IDS[especie .. "/ambiente_bucle"]), especie .. " ambiente")
			end
			t.ok(bien(ACFG.IDS["_comun/comer_" .. datos.talla]), especie .. " comer")
		end
		-- y todos los animales que se construyen tienen sonidos
		for especie, d in AnimalesData do
			if type(d) == "table" and d.tipo ~= "golem" and especie ~= "novia" and not tostring(especie):find("^golem_") then
				t.ok(ACFG.ESPECIES[especie] ~= nil, especie .. ": tiene sonidos")
			end
		end
	end)
end
