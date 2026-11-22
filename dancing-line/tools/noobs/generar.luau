--[[
	Genera los 20 TRAJES POR ZONA de los noobs (22/11/2026; el dueño: "al
	menos unas 20 variantes por bioma de ropa de noob, que haya muchos tipos
	de noobs").

	  - los 5 primeros de cada zona: los de siempre (RopaNoob.ZONAS);
	  - del 6 al 15: combinaciones de la paleta de la zona (camisas,
	    pantalones, acentos, estampados, prendas y sombreros que le van);
	  - del 16 al 20: ROPA DE TRABAJO, para los noobs con oficio (TRABAJO).
	El azar es de este script (siempre el mismo: semilla fija): el juego no
	lo repite, lee el resultado ya escrito en Animales/RopaNoobTrajes.luau.

	lune run tools/noobs/generar.luau   (luego ropa_json.luau y ropa.ps1)
]]
local fs = require("@lune/fs")
local R = require("../../src/ReplicatedStorage/DancingLine/Animales/RopaNoob")

-- un azar propio (el mismo siempre)
local semilla = 20261122
local function azar(n)
	semilla = (semilla * 1103515245 + 12345) % 2147483648
	return semilla % n + 1
end
local function uno(t)
	return t[azar(#t)]
end

local PALETA = {
	granja = {
		camisas = { { 176, 72, 60 }, { 220, 190, 92 }, { 96, 132, 82 }, { 226, 220, 206 }, { 74, 104, 150 }, { 196, 140, 90 }, { 150, 170, 120 }, { 214, 120, 96 } },
		pantalones = { { 62, 92, 140 }, { 110, 84, 60 }, { 104, 110, 70 }, { 80, 76, 70 } },
		acentos = { { 112, 40, 36 }, { 120, 88, 60 }, { 62, 92, 140 }, { 40, 56, 90 } },
		overs = { { "peto" }, { "tirantes" }, { "botones", "cuello" }, { "bolsillos" }, { "peto", "botones" } },
		povers = { { "botas" }, { "botas", "cinturon" }, { "botas", "rodilleras" } },
		hats = { { "paja" }, { "paja" }, { "gorra", { 176, 72, 60 } }, { "gorra", { 74, 104, 150 } }, { "panuelo", { 176, 72, 60 } }, { "panuelo", { 62, 92, 140 } } },
	},
	otono = {
		camisas = { { 168, 58, 48 }, { 74, 112, 74 }, { 70, 92, 140 }, { 130, 92, 62 }, { 214, 126, 54 }, { 150, 110, 60 }, { 110, 60, 50 }, { 196, 160, 90 } },
		pantalones = { { 96, 78, 60 }, { 84, 70, 56 }, { 70, 64, 58 }, { 62, 70, 90 } },
		acentos = { { 60, 30, 30 }, { 34, 50, 36 }, { 36, 44, 70 }, { 176, 120, 60 } },
		overs = { { "botones" }, { "chaleco" }, { "bolsillos" }, { "chaleco", "cuello" }, { "bufanda" } },
		povers = { { "botas", "cinturon" }, { "botas" }, { "botas", "rodilleras" } },
		hats = { { "lana", { 90, 130, 96 } }, { "lana", { 176, 70, 56 } }, { "lana", { 214, 150, 60 } }, { "orejeras" }, { "gorra", { 150, 110, 60 } } },
	},
	bambu = {
		camisas = { { 58, 66, 108 }, { 150, 56, 50 }, { 88, 116, 90 }, { 120, 116, 112 }, { 206, 170, 96 }, { 226, 214, 196 }, { 96, 70, 110 }, { 70, 100, 110 } },
		pantalones = { { 48, 48, 58 }, { 56, 60, 56 }, { 70, 56, 46 }, { 90, 86, 80 } },
		acentos = { { 232, 226, 210 }, { 40, 38, 42 }, { 150, 56, 50 }, { 226, 214, 180 } },
		overs = { { "kimono", "faja" } },
		povers = { { "tunica" }, {} },
		hats = { { "conico" }, { "conico", { 200, 170, 120 } }, { "panuelo", { 232, 226, 210 } }, { "panuelo", { 58, 66, 108 } }, { "conico" } },
	},
	selva = {
		camisas = { { 176, 156, 104 }, { 110, 120, 76 }, { 226, 222, 206 }, { 196, 170, 120 }, { 84, 118, 84 }, { 150, 140, 96 }, { 120, 100, 70 } },
		pantalones = { { 110, 112, 74 }, { 150, 132, 92 }, { 84, 90, 62 }, { 100, 84, 64 } },
		acentos = { { 110, 86, 58 }, { 84, 66, 48 }, { 150, 70, 50 } },
		overs = { { "bolsillos", "botones" }, { "bolsillos", "cuello" }, { "botones", "tirantes" }, { "bolsillos" } },
		povers = { { "botas", "bolsillos" }, { "botas" }, { "botas", "rodilleras" } },
		hats = { { "safari" }, { "safari" }, { "panuelo", { 110, 120, 76 } }, { "gorra", { 110, 120, 76 } }, { "casco" } },
		e3d = { "mochila" },
	},
	oeste = {
		camisas = { { 222, 214, 196 }, { 110, 140, 176 }, { 176, 64, 54 }, { 214, 200, 160 }, { 226, 220, 206 }, { 150, 90, 70 }, { 96, 120, 90 }, { 196, 176, 140 } },
		pantalones = { { 62, 84, 126 }, { 70, 60, 54 }, { 110, 84, 60 }, { 90, 80, 70 } },
		acentos = { { 112, 76, 50 }, { 40, 36, 36 }, { 226, 214, 190 }, { 96, 120, 90 }, { 160, 70, 50 } },
		overs = { { "chaleco", "bufanda" }, { "chaleco", "botones" }, { "poncho" }, { "botones", "bufanda" }, { "chaleco" } },
		povers = { { "cinturon", "botas" }, { "botas" } },
		hats = { { "vaquero" }, { "vaquero", { 200, 176, 130 } }, { "vaquero", { 150, 112, 70 } }, { "plano" }, { "plano", { 90, 64, 50 } } },
	},
	desierto = {
		camisas = { { 222, 206, 172 }, { 240, 236, 226 }, { 54, 70, 110 }, { 176, 104, 70 }, { 150, 140, 96 }, { 200, 160, 110 }, { 110, 76, 60 } },
		pantalones = { { 210, 194, 160 }, { 226, 222, 210 }, { 46, 56, 84 }, { 196, 176, 140 } },
		acentos = { { 150, 70, 50 }, { 70, 96, 140 }, { 214, 190, 120 }, { 222, 206, 172 } },
		overs = { { "faja", "cuello" }, { "faja" }, { "faja", "botones" } },
		povers = { { "tunica" } },
		hats = { { "turbante" }, { "turbante", { 240, 236, 226 } }, { "turbante", { 90, 110, 160 } }, { "turbante", { 176, 104, 70 } }, { "fez" } },
	},
	sabana = {
		camisas = { { 150, 146, 98 }, { 110, 116, 76 }, { 196, 176, 130 }, { 226, 222, 206 }, { 176, 120, 70 }, { 130, 110, 80 }, { 160, 150, 120 } },
		pantalones = { { 126, 100, 70 }, { 176, 156, 110 }, { 110, 84, 60 }, { 110, 116, 76 } },
		acentos = { { 90, 66, 44 }, { 70, 54, 40 }, { 140, 70, 50 } },
		overs = { { "bolsillos", "botones" }, { "bolsillos", "cuello" }, { "chaleco", "bolsillos" }, { "bolsillos", "tirantes" } },
		povers = { { "cinturon", "botas" }, { "botas" }, { "botas", "rodilleras" } },
		hats = { { "casco" }, { "safari" }, { "gorra", { 110, 116, 76 } }, { "casco" }, { "safari" } },
	},
	invierno = {
		camisas = { { 200, 96, 62 }, { 176, 52, 50 }, { 66, 104, 160 }, { 76, 120, 90 }, { 120, 90, 150 }, { 214, 176, 70 }, { 90, 96, 110 }, { 196, 196, 204 } },
		pantalones = { { 70, 74, 84 }, { 60, 62, 70 }, { 90, 80, 70 } },
		acentos = { { 232, 196, 80 }, { 236, 232, 224 }, { 200, 96, 62 }, { 120, 200, 200 } },
		overs = { { "parka", "bufanda" }, { "parka" } },
		povers = { { "botas" } },
		manos = { { 70, 90, 120 }, { 40, 40, 44 }, { 200, 96, 62 }, { 176, 52, 50 }, { 236, 232, 224 } },
		hats = { { "lana", { 70, 100, 140 } }, { "lana", { 176, 52, 50 } }, { "orejeras" }, { "orejerasRedondas", { 236, 232, 224 } }, { "orejerasRedondas", { 120, 200, 200 } } },
	},
}

-- La ropa de trabajo (16-20) y el oficio que hacen con ella
local TRABAJO = {
	granja = {
		{ c = { 176, 72, 60 }, a = { 112, 40, 36 }, p = { 62, 92, 140 }, s = "largo", pat = "cuadros", over = { "peto" }, pover = { "botas" }, hat = "paja", oficio = "rake" },
		{ c = { 226, 220, 206 }, a = { 62, 92, 140 }, p = { 62, 92, 140 }, s = "corto", pat = "liso", over = { "peto" }, pover = { "botas", "rodilleras" }, hat = "paja", oficio = "hoe" },
		{ c = { 96, 132, 82 }, a = { 40, 56, 90 }, p = { 110, 84, 60 }, s = "corto", pat = "liso", over = { "tirantes" }, pover = { "botas" }, hat = "gorra", tint = { 176, 72, 60 }, oficio = "water" },
		{ c = { 220, 190, 92 }, a = { 120, 88, 60 }, p = { 62, 92, 140 }, s = "largo", pat = "cuadros", over = { "peto" }, pover = { "botas" }, hat = "paja", oficio = "pick" },
		{ c = { 74, 104, 150 }, a = { 40, 56, 90 }, p = { 104, 110, 70 }, s = "largo", pat = "liso", over = { "bolsillos" }, pover = { "botas", "cinturon" }, hat = "panuelo", tint = { 176, 72, 60 }, oficio = "rake" },
	},
	otono = {
		{ c = { 168, 58, 48 }, a = { 60, 30, 30 }, p = { 96, 78, 60 }, s = "largo", pat = "cuadros", over = { "tirantes" }, pover = { "botas" }, hat = "lana", tint = { 90, 130, 96 }, oficio = "chop" },
		{ c = { 74, 112, 74 }, a = { 34, 50, 36 }, p = { 84, 70, 56 }, s = "largo", pat = "cuadros", over = { "chaleco" }, pover = { "botas" }, hat = "orejeras", oficio = "rake" },
		{ c = { 214, 126, 54 }, a = { 110, 60, 36 }, p = { 70, 64, 58 }, s = "largo", pat = "liso", over = { "chaleco", "bolsillos" }, pover = { "botas" }, hat = "lana", tint = { 176, 70, 56 }, oficio = "sweep" },
		{ c = { 130, 92, 62 }, a = { 176, 120, 60 }, p = { 96, 78, 60 }, s = "largo", pat = "cuadros", over = { "botones" }, pover = { "botas", "rodilleras" }, hat = "gorra", tint = { 150, 110, 60 }, oficio = "chop" },
		{ c = { 70, 92, 140 }, a = { 36, 44, 70 }, p = { 84, 70, 56 }, s = "largo", pat = "cuadros", over = { "bufanda" }, pover = { "botas" }, hat = "lana", tint = { 214, 150, 60 }, oficio = "pick" },
	},
	bambu = {
		{ c = { 58, 66, 108 }, a = { 232, 226, 210 }, p = { 48, 48, 58 }, s = "largo", pat = "liso", over = { "kimono", "faja" }, pover = { "tunica" }, hat = "conico", oficio = "sweep" },
		{ c = { 120, 116, 112 }, a = { 40, 38, 42 }, p = { 48, 48, 58 }, s = "largo", pat = "liso", over = { "kimono", "faja" }, pover = {}, hat = "conico", oficio = "rake" },
		{ c = { 88, 116, 90 }, a = { 226, 214, 180 }, p = { 56, 60, 56 }, s = "largo", pat = "liso", over = { "kimono", "faja" }, pover = {}, hat = "panuelo", tint = { 232, 226, 210 }, oficio = "water" },
		{ c = { 206, 170, 96 }, a = { 58, 66, 108 }, p = { 70, 56, 46 }, s = "largo", pat = "rayas", over = { "kimono", "faja" }, pover = { "tunica" }, hat = "conico", tint = { 200, 170, 120 }, oficio = "sweep" },
		{ c = { 150, 56, 50 }, a = { 40, 38, 42 }, p = { 48, 48, 58 }, s = "largo", pat = "liso", over = { "kimono", "faja" }, pover = {}, hat = "conico", oficio = "pick" },
	},
	selva = {
		{ c = { 176, 156, 104 }, a = { 110, 86, 58 }, p = { 110, 112, 74 }, s = "corto", pat = "liso", over = { "bolsillos", "botones" }, pover = { "botas", "bolsillos" }, hat = "safari", oficio = "machete" },
		{ c = { 110, 120, 76 }, a = { 84, 66, 48 }, p = { 150, 132, 92 }, s = "corto", pat = "liso", over = { "bolsillos" }, pover = { "botas" }, hat = "panuelo", tint = { 110, 120, 76 }, oficio = "pick" },
		{ c = { 226, 222, 206 }, a = { 96, 74, 52 }, p = { 110, 112, 74 }, s = "largo", pat = "liso", over = { "botones", "tirantes" }, pover = { "botas" }, hat = "casco", oficio = "binoculars" },
		{ c = { 84, 118, 84 }, a = { 110, 86, 58 }, p = { 150, 132, 92 }, s = "corto", pat = "liso", over = { "bolsillos", "botones" }, pover = { "botas", "rodilleras" }, hat = "safari", oficio = "machete" },
		{ c = { 196, 170, 120 }, a = { 150, 70, 50 }, p = { 84, 90, 62 }, s = "corto", pat = "liso", over = { "bolsillos" }, pover = { "botas" }, hat = "gorra", tint = { 110, 120, 76 }, oficio = "shovel" },
	},
	oeste = {
		{ c = { 222, 214, 196 }, a = { 112, 76, 50 }, p = { 62, 84, 126 }, s = "largo", pat = "liso", over = { "chaleco", "bufanda" }, pover = { "cinturon", "botas" }, hat = "vaquero", oficio = "lasso" },
		{ c = { 176, 64, 54 }, a = { 226, 214, 190 }, p = { 62, 84, 126 }, s = "largo", pat = "cuadros", over = { "tirantes" }, pover = { "botas" }, hat = "vaquero", tint = { 150, 112, 70 }, oficio = "shovel" },
		{ c = { 214, 200, 160 }, a = { 96, 120, 90 }, p = { 110, 84, 60 }, s = "largo", pat = "liso", over = { "bolsillos", "tirantes" }, pover = { "botas", "rodilleras" }, hat = "plano", tint = { 90, 64, 50 }, oficio = "pan" },
		{ c = { 110, 140, 176 }, a = { 40, 36, 36 }, p = { 70, 60, 54 }, s = "largo", pat = "liso", over = { "chaleco" }, pover = { "cinturon", "botas" }, hat = "plano", oficio = "sweep" },
		{ c = { 150, 90, 70 }, a = { 226, 214, 190 }, p = { 62, 84, 126 }, s = "largo", pat = "liso", over = { "poncho" }, pover = { "botas" }, hat = "vaquero", oficio = "lasso" },
	},
	desierto = {
		{ c = { 222, 206, 172 }, a = { 150, 70, 50 }, p = { 210, 194, 160 }, s = "largo", pat = "liso", over = { "faja" }, pover = { "tunica" }, hat = "turbante", oficio = "shovel" },
		{ c = { 196, 176, 140 }, a = { 110, 76, 50 }, p = { 150, 132, 92 }, s = "corto", pat = "liso", over = { "bolsillos", "botones" }, pover = { "botas" }, hat = "safari", oficio = "pan" },
		{ c = { 240, 236, 226 }, a = { 70, 96, 140 }, p = { 226, 222, 210 }, s = "largo", pat = "liso", over = { "faja", "cuello" }, pover = { "tunica" }, hat = "turbante", tint = { 240, 236, 226 }, oficio = "sweep" },
		{ c = { 176, 104, 70 }, a = { 222, 206, 172 }, p = { 196, 176, 140 }, s = "largo", pat = "rayas", over = { "faja" }, pover = { "tunica" }, hat = "fez", oficio = "shovel" },
		{ c = { 150, 140, 96 }, a = { 110, 76, 50 }, p = { 196, 176, 140 }, s = "largo", pat = "liso", over = { "faja", "botones" }, pover = { "tunica" }, hat = "turbante", tint = { 90, 110, 160 }, oficio = "binoculars" },
	},
	sabana = {
		{ c = { 150, 146, 98 }, a = { 90, 66, 44 }, p = { 126, 100, 70 }, s = "corto", pat = "liso", over = { "bolsillos", "botones" }, pover = { "cinturon", "botas" }, hat = "casco", oficio = "binoculars" },
		{ c = { 110, 116, 76 }, a = { 70, 54, 40 }, p = { 176, 156, 110 }, s = "corto", pat = "liso", over = { "bolsillos", "cuello" }, pover = { "cinturon", "botas" }, hat = "safari", oficio = "binoculars" },
		{ c = { 196, 176, 130 }, a = { 140, 70, 50 }, p = { 110, 84, 60 }, s = "largo", pat = "liso", over = { "chaleco", "bolsillos" }, pover = { "botas" }, hat = "casco", oficio = "shovel" },
		{ c = { 226, 222, 206 }, a = { 90, 66, 44 }, p = { 126, 100, 70 }, s = "corto", pat = "liso", over = { "bolsillos", "tirantes" }, pover = { "botas" }, hat = "safari", oficio = "water" },
		{ c = { 176, 120, 70 }, a = { 70, 54, 40 }, p = { 110, 116, 76 }, s = "corto", pat = "liso", over = { "bolsillos" }, pover = { "botas", "rodilleras" }, hat = "gorra", tint = { 110, 116, 76 }, oficio = "machete" },
	},
	invierno = {
		{ c = { 200, 96, 62 }, a = { 232, 196, 80 }, p = { 70, 74, 84 }, s = "largo", pat = "liso", over = { "parka", "bufanda" }, pover = { "botas" }, mano = { 70, 90, 120 }, hat = "orejeras", oficio = "icepick" },
		{ c = { 66, 104, 160 }, a = { 236, 232, 224 }, p = { 60, 62, 70 }, s = "largo", pat = "liso", over = { "parka" }, pover = { "botas" }, mano = { 40, 40, 44 }, hat = "lana", tint = { 176, 52, 50 }, oficio = "icepick" },
		{ c = { 176, 52, 50 }, a = { 232, 196, 80 }, p = { 70, 74, 84 }, s = "largo", pat = "liso", over = { "parka", "bufanda" }, pover = { "botas" }, mano = { 200, 96, 62 }, hat = "lana", tint = { 70, 100, 140 }, oficio = "chop" },
		{ c = { 76, 120, 90 }, a = { 120, 200, 200 }, p = { 60, 62, 70 }, s = "largo", pat = "liso", over = { "parka" }, pover = { "botas" }, mano = { 236, 232, 224 }, hat = "orejerasRedondas", tint = { 236, 232, 224 }, oficio = "shovel" },
		{ c = { 214, 176, 70 }, a = { 200, 96, 62 }, p = { 90, 80, 70 }, s = "largo", pat = "liso", over = { "parka", "bufanda" }, pover = { "botas" }, mano = { 176, 52, 50 }, hat = "lana", tint = { 66, 104, 160 }, oficio = "sweep" },
	},
}

local function copia(t)
	local c = {}
	for k, v in t do
		c[k] = type(v) == "table" and table.clone(v) or v
	end
	return c
end

local salida = {}
local orden = { "granja", "otono", "bambu", "selva", "oeste", "desierto", "sabana", "invierno" }
for _, zona in orden do
	local lista = {}
	for i = 1, 5 do
		table.insert(lista, copia(R.ZONAS[zona][i]))
	end
	local P = PALETA[zona]
	local vistos = {}
	while #lista < 15 do
		local c = uno(P.camisas)
		local p = uno(P.pantalones)
		local a = uno(P.acentos)
		if c ~= a then
			local h = uno(P.hats)
			local t = {
				c = c, a = a, p = p,
				s = (zona == "selva" or zona == "sabana" or zona == "granja") and (azar(2) == 1 and "corto" or "largo") or "largo",
				pat = (zona == "granja" or zona == "otono" or zona == "oeste") and uno({ "liso", "cuadros", "cuadros", "rayas" }) or uno({ "liso", "liso", "rayas" }),
				over = table.clone(uno(P.overs)),
				pover = table.clone(uno(P.povers)),
				hat = h[1], tint = h[2],
			}
			if P.manos then
				t.mano = uno(P.manos)
			end
			if P.e3d and azar(2) == 1 then
				t.e3d = table.clone(P.e3d)
			end
			local clave = table.concat(c, ",") .. "|" .. table.concat(p, ",") .. "|" .. table.concat(a, ",") .. "|" .. t.pat .. "|" .. table.concat(t.over, "+") .. "|" .. t.hat
			if not vistos[clave] then
				vistos[clave] = true
				table.insert(lista, t)
			end
		end
	end
	for _, t in TRABAJO[zona] do
		table.insert(lista, t)
	end
	salida[zona] = lista
end

-- escribe el módulo (los ids de las plantillas los añade ids_ropa.luau)
local function num(t)
	return "{ " .. table.concat(t, ", ") .. " }"
end
local function strs(t)
	local q = {}
	for _, s in t do
		table.insert(q, '"' .. s .. '"')
	end
	return "{ " .. table.concat(q, ", ") .. " }"
end
local L = {
	"-- GENERADO por tools/noobs/generar.luau (22/11/2026): no editar a mano.",
	"-- Los 20 trajes de cada zona (1-5 los de RopaNoob, 6-15 combinados, 16-20 de",
	"-- trabajo con su oficio). Las plantillas: tools/noobs/ids_ropa.luau.",
	"local T = {}",
	"T.ZONAS = {",
}
for _, zona in orden do
	table.insert(L, "\t" .. zona .. " = {")
	for _, t in salida[zona] do
		local campos = { "c = " .. num(t.c), "a = " .. num(t.a), "p = " .. num(t.p), 's = "' .. t.s .. '"', 'pat = "' .. t.pat .. '"', "over = " .. strs(t.over), "pover = " .. strs(t.pover), 'hat = "' .. t.hat .. '"' }
		if t.tint then
			table.insert(campos, "tint = " .. num(t.tint))
		end
		if t.mano then
			table.insert(campos, "mano = " .. num(t.mano))
		end
		if t.e3d then
			table.insert(campos, "e3d = " .. strs(t.e3d))
		end
		if t.oficio then
			table.insert(campos, 'oficio = "' .. t.oficio .. '"')
		end
		table.insert(L, "\t\t{ " .. table.concat(campos, ", ") .. " },")
	end
	table.insert(L, "\t},")
end
table.insert(L, "}")
table.insert(L, "T.IDS = {}")
table.insert(L, "return T")
fs.writeFile("src/ReplicatedStorage/DancingLine/Animales/RopaNoobTrajes.luau", table.concat(L, "\n") .. "\n")
local n = 0
for _, l in salida do
	n += #l
end
print("trajes:", n)
