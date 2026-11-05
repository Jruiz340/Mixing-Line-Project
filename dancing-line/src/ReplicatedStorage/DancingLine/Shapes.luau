--[[
	Shapes — las FORMAS del arte de los niveles, descritas una sola vez
	(05/11/2026).

	Cada función devuelve una lista de piezas en coordenadas LOCALES (el pie
	en 0,0,0):  { n, shape, p = Vector3, s = Vector3, r = { x, y, z } grados,
	c = { r, g, b } }.  Así la MISMA forma la usan:
	  - el kit de niveles (tools/lib/LevelProps.luau, en Lune), que la
	    convierte en datos de nivel, y
	  - el EDITOR del juego (Editor/Catalog.luau, categoría "Valle"), que la
	    convierte en piezas de Roblox.
	Lo que se mejore aquí mejora en los dos sitios.

	Es Luau puro (solo usa Vector3): nada de Instance ni de servicios.
	`rnd` es una función que da un número en [0, 1) (la semilla la pone
	quien llama, para que todo salga siempre igual).

	El estilo (MANUAL de niveles, "La dirección de arte"): formas grandes y
	limpias, facetadas, lisas (SmoothPlastic), una familia de color.
]]

local Shapes = {}

local function V(x, y, z)
	return Vector3.new(x, y, z)
end
local function mix(c, k, to)
	to = to or { 255, 255, 255 }
	return { math.floor(c[1] + (to[1] - c[1]) * k + 0.5), math.floor(c[2] + (to[2] - c[2]) * k + 0.5), math.floor(c[3] + (to[3] - c[3]) * k + 0.5) }
end
Shapes.mix = mix

--[[
	PIRÁMIDE de cuatro cuñas de esquina (CornerWedge). El pico de una
	CornerWedge está en su esquina (+X, -Z): cada cuarto se gira 90° y se
	corre hacia dentro para que los cuatro picos se junten en el centro
	(probado en Studio). base = el centro de abajo.
]]
function Shapes.pyramid(name, base, w, h, color, yaw)
	local parts = {}
	for k = 0, 3 do
		local deg = k * 90 + (yaw or 0)
		local ry = math.rad(deg)
		local lx, lz = -w / 4, w / 4
		local off = V(lx * math.cos(ry) + lz * math.sin(ry), h / 2, -lx * math.sin(ry) + lz * math.cos(ry))
		table.insert(parts, { n = name, shape = "CornerWedge", p = base + off, s = V(w / 2, h, w / 2), r = { 0, deg, 0 }, c = color })
	end
	return parts
end

-- PINO de tres conos, de alto h.
function Shapes.conePine(h, green, rnd)
	local g = green or { 92, 168, 132 }
	local yaw = math.floor(rnd() * 90)
	local parts = { { n = "Tronco", p = V(0, h * 0.1, 0), s = V(h * 0.08, h * 0.2, h * 0.08), c = { 120, 84, 72 } } }
	local tiers = { { 0.16, 0.5, 0.36 }, { 0.38, 0.4, 0.32 }, { 0.6, 0.28, 0.34 } }
	for k, tr in ipairs(tiers) do
		for _, q in ipairs(Shapes.pyramid("Copa", V(0, h * tr[1], 0), h * tr[2], h * tr[3], mix(g, (k - 1) * 0.08), yaw + k * 12)) do
			table.insert(parts, q)
		end
	end
	return parts
end

-- ÁRBOL de copa redonda facetada: cuatro cubos girados en ejes distintos
-- (una gema). crown = un color o una lista; fruit = color de la fruta o nil.
local GEM = { { 0, 0, 0 }, { 0, 45, 0 }, { 45, 0, 0 }, { 0, 0, 45 } }
function Shapes.gemTree(h, crown, fruit, rnd)
	local s = h * 0.55
	local cy = h * 0.62
	local parts = { { n = "Tronco", p = V(0, h * 0.25, 0), s = V(h * 0.1, h * 0.5, h * 0.1), c = { 132, 88, 78 } } }
	local c = type(crown[1]) == "table" and crown or { crown }
	for k, r in ipairs(GEM) do
		table.insert(parts, { n = "Copa", p = V(0, cy, 0), s = V(s, s * 0.92, s), r = r, c = c[1 + ((k - 1) % #c)] })
	end
	if fruit then
		for k = 1, 7 do
			local a = k * 2.4 + rnd()
			table.insert(parts, { n = "Fruta", p = V(math.cos(a) * s * 0.62, cy + (rnd() - 0.3) * s * 0.5, math.sin(a) * s * 0.62), s = V(0.9, 0.9, 0.9), r = { k * 20, k * 40, 0 }, c = fruit })
		end
	end
	return parts
end

-- ROCA facetada (2-3 bloques girados), de tamaño s.
function Shapes.facetRock(s, color, rnd)
	local parts = {}
	for k = 1, 2 + math.floor(rnd() * 2) do
		local k2 = 1 - (k - 1) * 0.28
		table.insert(parts, { n = "Roca", p = V((rnd() - 0.5) * s * 0.6, s * 0.25 * k2, (rnd() - 0.5) * s * 0.6),
			s = V(s * 1.3 * k2, s * k2, s * 1.1 * k2), r = { math.floor((rnd() - 0.5) * 50), math.floor(rnd() * 360), math.floor((rnd() - 0.5) * 50) }, c = mix(color, (k - 1) * 0.06) })
	end
	return parts
end

-- PICO: una montaña de pirámide con la cumbre clara.
function Shapes.peak(w, h, body, cap, yaw)
	local parts = Shapes.pyramid("Pico", V(0, 0, 0), w, h, body, yaw)
	for _, q in ipairs(Shapes.pyramid("Cumbre", V(0, h * 0.68, 0), w * 0.32, h * 0.32 + 0.2, cap, yaw)) do
		table.insert(parts, q)
	end
	return parts
end

-- MATA de hierba (tres hojas) y FLOR de seis pétalos: detalles de escala.
function Shapes.tuft(color)
	local parts = {}
	for k = 1, 3 do
		table.insert(parts, { n = "Hoja", p = V((k - 2) * 0.35, 0.5, (k % 2) * 0.3), s = V(0.18, 1, 0.5), r = { 0, 45 + k * 30, (k - 2) * 18 }, c = color })
	end
	return parts
end
function Shapes.flower(petal, heart)
	local parts = { { n = "Centro", p = V(0, 0.25, 0), s = V(0.6, 0.2, 0.6), r = { 0, 45, 0 }, c = heart or { 252, 230, 140 } } }
	for k = 0, 5 do
		local a = math.rad(k * 60)
		table.insert(parts, { n = "Petalo", p = V(math.cos(a) * 0.65, 0.2, math.sin(a) * 0.65), s = V(0.7, 0.15, 0.55), r = { 0, -k * 60, 0 }, c = petal })
	end
	return parts
end

-- ARCO de piedra clara con tejado (a lo largo de X; ancho libre `span`).
function Shapes.arch(span, stone, roof)
	local half = span / 2 + 1.5
	local darker = mix(stone, 0.06, { 0, 0, 0 })
	local parts = {}
	for _, sgn in ipairs({ -1, 1 }) do
		table.insert(parts, { n = "Pilar", p = V(0, 6, sgn * half), s = V(3, 12, 3), c = stone })
		table.insert(parts, { n = "Capitel", p = V(0, 12.8, sgn * half), s = V(3.8, 1.6, 3.8), c = darker })
	end
	table.insert(parts, { n = "Dintel", p = V(0, 14.2, 0), s = V(4, 2, half * 2 + 4), c = stone })
	table.insert(parts, { n = "Tejado", p = V(0, 15.7, 0), s = V(4.4, 1, half * 2 + 4.8), c = roof })
	return parts
end

--[[
	La categoría del EDITOR ("Valle"): los mismos diseños listos para poner,
	con colores de la paleta del primer nivel. Cada item: { id, label, size,
	shape = function(rnd) -> piezas }. Catalog los convierte en piezas.
]]
Shapes.EDITOR_ITEMS = {
	{ id = "valleConePine", label = "Pino de conos", size = V(8, 18, 8), shape = function(rnd) return Shapes.conePine(18, { 92, 176, 150 }, rnd) end },
	{ id = "valleConePineBig", label = "Pino alto", size = V(12, 28, 12), shape = function(rnd) return Shapes.conePine(28, { 80, 160, 140 }, rnd) end },
	{ id = "valleCherry", label = "Cerezo", size = V(10, 16, 10), shape = function(rnd) return Shapes.gemTree(16, { { 248, 168, 178 }, { 252, 200, 200 }, { 244, 150, 166 } }, nil, rnd) end },
	{ id = "valleFruit", label = "Frutal", size = V(10, 16, 10), shape = function(rnd) return Shapes.gemTree(16, { { 132, 196, 96 }, { 120, 186, 88 }, { 146, 204, 104 } }, { 230, 96, 84 }, rnd) end },
	{ id = "valleGreen", label = "Árbol redondo", size = V(10, 16, 10), shape = function(rnd) return Shapes.gemTree(16, { { 172, 206, 96 }, { 188, 214, 104 }, { 160, 196, 90 } }, nil, rnd) end },
	{ id = "valleRock", label = "Roca facetada", size = V(5, 4, 5), shape = function(rnd) return Shapes.facetRock(3.5, { 226, 200, 190 }, rnd) end },
	{ id = "vallePeak", label = "Pico nevado", size = V(60, 50, 60), shape = function() return Shapes.peak(60, 50, { 232, 170, 150 }, { 255, 250, 246 }, 0) end },
	{ id = "valleTuft", label = "Mata de hierba", size = V(1.5, 1, 1.5), shape = function() return Shapes.tuft({ 124, 190, 104 }) end },
	{ id = "valleFlower", label = "Flor", size = V(2, 0.4, 2), shape = function() return Shapes.flower({ 150, 176, 236 }) end },
	{ id = "valleArch", label = "Arco del valle", size = V(4, 16, 18), shape = function() return Shapes.arch(8, { 250, 242, 230 }, { 240, 150, 128 }) end },
}

----------------------------------------------------------------------
-- EL DESIERTO (05/11/2026, para el segundo nivel, "Ruta de Ámbar")
----------------------------------------------------------------------

-- Una columna octogonal (dos bloques, uno girado 45°): facetas sin redondos.
local function octo(name, base, w, h, color)
	return {
		{ n = name, p = base + V(0, h / 2, 0), s = V(w, h, w), c = color },
		{ n = name, p = base + V(0, h / 2, 0), s = V(w, h, w), r = { 0, 45, 0 }, c = color },
	}
end
local function add(list, more)
	for _, q in ipairs(more) do
		table.insert(list, q)
	end
	return list
end

-- CACTUS de columna con uno o dos brazos.
function Shapes.cactus(h, green, rnd)
	local g = green or { 120, 172, 108 }
	local w = h * 0.18
	local parts = octo("Tallo", V(0, 0, 0), w, h, g)
	local arms = 1 + math.floor(rnd() * 2)
	for k = 1, arms do
		local sgn = (k == 1) and 1 or -1
		local y = h * (0.4 + rnd() * 0.2)
		local reach = w * 1.4
		local up = h * (0.25 + rnd() * 0.15)
		table.insert(parts, { n = "Brazo", p = V(sgn * reach / 2, y, 0), s = V(reach, w * 0.7, w * 0.7), c = mix(g, 0.05) })
		add(parts, octo("Brazo", V(sgn * reach, y - w * 0.3, 0), w * 0.7, up, mix(g, 0.05)))
	end
	-- una flor arriba, a veces
	if rnd() < 0.5 then
		table.insert(parts, { n = "Flor", p = V(0, h + 0.3, 0), s = V(w * 0.6, 0.6, w * 0.6), r = { 0, 45, 0 }, c = { 250, 170, 160 } })
	end
	return parts
end

-- PALMERA: tronco de segmentos que se inclinan y una corona de hojas
-- (cuñas finas que caen desde el centro).
function Shapes.palm(h, rnd)
	local parts = {}
	local lean = (rnd() - 0.5) * 0.25
	local segs = 5
	local top = V(0, 0, 0)
	for k = 0, segs - 1 do
		local y = h * (k + 0.5) / segs
		local x = lean * h * ((k + 0.5) / segs) ^ 2
		table.insert(parts, { n = "Tronco", p = V(x, y, 0), s = V(h * 0.09, h / segs + 0.1, h * 0.09), r = { 0, k * 20, math.deg(lean) * 0.8 }, c = mix({ 168, 120, 84 }, (k % 2) * 0.08) })
		top = V(x, h, 0)
	end
	local frond = { 112, 176, 96 }
	for k = 0, 5 do
		local a = k * 60 + math.floor(rnd() * 20)
		local ra = math.rad(a)
		local len = h * 0.55
		local c = top + V(math.cos(ra) * len * 0.42, -h * 0.06, math.sin(ra) * len * 0.42)
		table.insert(parts, { n = "Hoja", shape = "Wedge", p = c, s = V(h * 0.16, h * 0.08, len), r = { 0, 90 - a, 0 }, c = mix(frond, (k % 2) * 0.1) })
	end
	table.insert(parts, { n = "Cocos", p = top + V(0, -h * 0.04, 0), s = V(h * 0.12, h * 0.1, h * 0.12), r = { 0, 45, 0 }, c = { 140, 98, 64 } })
	return parts
end

-- DUNA: una pirámide muy baja y ancha (y otra encima, corrida): arena suave
-- sin redondos.
function Shapes.dune(w, h, color, rnd)
	local parts = Shapes.pyramid("Duna", V(0, 0, 0), w, h, color, math.floor(rnd() * 90))
	add(parts, Shapes.pyramid("Duna", V(w * 0.18, 0, -w * 0.12), w * 0.6, h * 1.35, mix(color, 0.06), math.floor(rnd() * 90)))
	return parts
end

-- OBELISCO de piedra con la punta dorada.
function Shapes.obelisk(h, stone, tip)
	local w = h * 0.14
	local parts = { { n = "Basa", p = V(0, w * 0.4, 0), s = V(w * 1.8, w * 0.8, w * 1.8), c = mix(stone, 0.08, { 0, 0, 0 }) } }
	table.insert(parts, { n = "Fuste", p = V(0, w * 0.8 + h * 0.42, 0), s = V(w, h * 0.84, w), c = stone })
	add(parts, Shapes.pyramid("Punta", V(0, w * 0.8 + h * 0.84, 0), w, h * 0.14, tip or { 240, 196, 100 }, 0))
	return parts
end

-- COLUMNA de las ruinas (octogonal, con capitel); rota, con el trozo caído.
function Shapes.column(h, stone, broken, rnd)
	local w = 2.4
	local parts = { { n = "Basa", p = V(0, 0.5, 0), s = V(w + 1, 1, w + 1), c = mix(stone, 0.08, { 0, 0, 0 }) } }
	local shaft = broken and h * (0.45 + rnd() * 0.25) or h
	add(parts, octo("Fuste", V(0, 1, 0), w, shaft, stone))
	if broken then
		-- el trozo caído, tumbado al pie
		table.insert(parts, { n = "Trozo", p = V(w * 1.6, w * 0.45, 0.6), s = V(h * 0.3, w * 0.9, w * 0.9), r = { 0, math.floor(rnd() * 60) - 30, 0 }, c = mix(stone, 0.05) })
	else
		table.insert(parts, { n = "Capitel", p = V(0, 1 + shaft + 0.5, 0), s = V(w + 1.2, 1, w + 1.2), c = mix(stone, 0.06, { 0, 0, 0 }) })
	end
	return parts
end

-- Escala unas piezas (posición y tamaño) desde el pie.
function Shapes.scale(parts, k)
	for _, q in ipairs(parts) do
		q.p = q.p * k
		q.s = q.s * k
	end
	return parts
end

-- CAMELLO de bloques (mira a +X). k = escala (1,6 se ve junto a un cactus).
function Shapes.camel(color, k)
	return Shapes.scale(Shapes.camelParts(color), k or 1.6)
end
function Shapes.camelParts(color)
	local c = color or { 214, 168, 116 }
	local d = mix(c, 0.18, { 60, 40, 30 })
	local parts = {
		{ n = "Cuerpo", p = V(0, 3.2, 0), s = V(3.6, 1.6, 1.5), c = c },
		{ n = "Cuello", p = V(2.1, 4.1, 0), s = V(0.6, 2.2, 0.6), r = { 0, 0, -25 }, c = c },
		{ n = "Cabeza", p = V(2.8, 5.2, 0), s = V(1.3, 0.6, 0.6), c = c },
	}
	add(parts, Shapes.pyramid("Joroba", V(-0.2, 4, 0), 1.6, 1.1, mix(c, 0.06), 45))
	for _, lg in ipairs({ { 1.3, 0.5 }, { 1.3, -0.5 }, { -1.3, 0.5 }, { -1.3, -0.5 } }) do
		table.insert(parts, { n = "Pata", p = V(lg[1], 1.2, lg[2]), s = V(0.4, 2.4, 0.4), c = d })
	end
	-- una manta de color sobre el lomo
	table.insert(parts, { n = "Manta", p = V(-0.9, 4.05, 0), s = V(1.1, 0.2, 1.7), c = { 196, 84, 80 } })
	return parts
end

-- La categoría del editor "Dunas".
Shapes.EDITOR_DESERT = {
	{ id = "dunaCactus", label = "Cactus", size = V(5, 8, 3), shape = function(rnd) return Shapes.cactus(8, nil, rnd) end },
	{ id = "dunaPalm", label = "Palmera", size = V(10, 14, 10), shape = function(rnd) return Shapes.palm(14, rnd) end },
	{ id = "dunaDune", label = "Duna", size = V(30, 6, 30), shape = function(rnd) return Shapes.dune(30, 5, { 244, 210, 150 }, rnd) end },
	{ id = "dunaObelisk", label = "Obelisco", size = V(4, 22, 4), shape = function() return Shapes.obelisk(22, { 236, 200, 150 }) end },
	{ id = "dunaColumn", label = "Columna", size = V(4, 14, 4), shape = function(rnd) return Shapes.column(12, { 240, 214, 172 }, false, rnd) end },
	{ id = "dunaColumnBroken", label = "Columna rota", size = V(8, 9, 4), shape = function(rnd) return Shapes.column(12, { 240, 214, 172 }, true, rnd) end },
	{ id = "dunaCamel", label = "Camello", size = V(6, 6, 2), shape = function() return Shapes.camel() end },
}

----------------------------------------------------------------------
-- LA NIEVE (05/11/2026, para el tercer nivel, "Senda de Escarcha")
----------------------------------------------------------------------

--[[
	Un "gorro" de nieve sobre una pirámide (de base w a la altura y0, alto
	h): la parte de arriba, un poco MÁS GRANDE y más alta que la pirámide
	(si coincidieran las caras, parpadearían). frac = cuánto de arriba cubre.
]]
local function snowCap(name, y0, w, h, frac, white, yaw)
	local yb = y0 + h * (1 - frac)
	local half = (w / 2) * frac + 0.15
	local top = y0 + h * 1.04
	return Shapes.pyramid(name, V(0, yb, 0), half * 2, top - yb, white, yaw)
end
Shapes.snowCap = snowCap

-- ABETO NEVADO: tres conos, cada uno con la punta de nieve.
function Shapes.snowPine(h, green, snow, rnd)
	local g = green or { 70, 132, 128 }
	local white = snow or { 250, 252, 255 }
	local yaw = math.floor(rnd() * 90)
	local parts = { { n = "Tronco", p = V(0, h * 0.08, 0), s = V(h * 0.08, h * 0.16, h * 0.08), c = { 120, 92, 96 } } }
	local tiers = { { 0.12, 0.52, 0.38 }, { 0.36, 0.42, 0.34 }, { 0.58, 0.3, 0.36 } }
	for k, tr in ipairs(tiers) do
		local y, w, th = h * tr[1], h * tr[2], h * tr[3]
		local ry = yaw + k * 12
		add(parts, Shapes.pyramid("Copa", V(0, y, 0), w, th, mix(g, (k - 1) * 0.07), ry))
		add(parts, snowCap("Nieve", y, w, th, k == 3 and 0.5 or 0.38, white, ry))
	end
	return parts
end

-- CRISTALES DE HIELO: tres prismas octogonales con la punta en pirámide.
function Shapes.iceCrystal(h, color, rnd)
	local c = color or { 170, 222, 240 }
	local parts = {}
	local spots = { { 0, 0, 1 }, { 0.32, 0.2, 0.62 }, { -0.28, -0.22, 0.5 } }
	for k, sp in ipairs(spots) do
		local hh = h * sp[3] * (0.85 + rnd() * 0.3)
		local w = h * 0.2 * (0.7 + sp[3] * 0.3)
		local base = V(sp[1] * h * 0.5, 0, sp[2] * h * 0.5)
		local col = mix(c, (k - 1) * 0.12)
		add(parts, octo("Cristal", base, w, hh * 0.78, col))
		add(parts, Shapes.pyramid("Punta", base + V(0, hh * 0.78, 0), w, hh * 0.22, mix(col, 0.3), 0))
	end
	return parts
end

-- ROCA con nieve encima.
function Shapes.snowRock(s, rock, snow, rnd)
	local parts = Shapes.facetRock(s, rock or { 168, 170, 200 }, rnd)
	table.insert(parts, { n = "Nieve", p = V(0, s * 0.62, 0), s = V(s * 1.1, s * 0.22, s * 0.95), r = { 0, math.floor(rnd() * 90), 0 }, c = snow or { 250, 252, 255 } })
	return parts
end

-- MONTÍCULO de nieve (como una duna, blanca).
function Shapes.drift(w, h, color, rnd)
	return Shapes.dune(w, h, color or { 244, 248, 255 }, rnd)
end

-- CABAÑA de madera con tejado en pirámide nevado, chimenea y una ventana
-- encendida (que mira a +X).
function Shapes.cabin(w, wall, roof, rnd)
	local h = w * 0.6
	local wallC = wall or { 176, 120, 100 }
	local roofC = roof or { 120, 96, 120 }
	local parts = {
		{ n = "Zocalo", p = V(0, 0.4, 0), s = V(w + 0.6, 0.8, w + 0.6), c = { 150, 150, 176 } },
		{ n = "Pared", p = V(0, h / 2, 0), s = V(w, h, w), c = wallC },
		{ n = "Ventana", p = V(w / 2 + 0.05, h * 0.55, w * 0.2), s = V(0.2, h * 0.32, w * 0.24), c = { 255, 214, 150 }, m = "Neon" },
		{ n = "Puerta", p = V(w / 2 + 0.05, h * 0.32, -w * 0.18), s = V(0.2, h * 0.64, w * 0.2), c = mix(wallC, 0.3, { 40, 30, 30 }) },
		{ n = "Chimenea", p = V(-w * 0.22, h + w * 0.35, w * 0.22), s = V(w * 0.14, w * 0.5, w * 0.14), c = { 150, 140, 160 } },
	}
	local rw, rh = w + 1.6, w * 0.5
	local yaw = 0
	add(parts, Shapes.pyramid("Tejado", V(0, h, 0), rw, rh, roofC, yaw))
	add(parts, snowCap("Nieve", h, rw, rh, 0.6, { 250, 252, 255 }, yaw))
	local _ = rnd
	return parts
end

-- FAROL de piedra (de jardín de invierno): luz cálida bajo un tejadito.
function Shapes.lantern(h, stone, light)
	local s = stone or { 200, 196, 216 }
	local parts = {
		{ n = "Basa", p = V(0, h * 0.06, 0), s = V(h * 0.36, h * 0.12, h * 0.36), c = mix(s, 0.08, { 0, 0, 0 }) },
		{ n = "Poste", p = V(0, h * 0.35, 0), s = V(h * 0.14, h * 0.5, h * 0.14), c = s },
		{ n = "Luz", p = V(0, h * 0.7, 0), s = V(h * 0.26, h * 0.2, h * 0.26), c = light or { 255, 214, 150 }, m = "Neon" },
	}
	add(parts, Shapes.pyramid("Tejadillo", V(0, h * 0.8, 0), h * 0.5, h * 0.2, mix(s, 0.1, { 0, 0, 0 }), 45))
	return parts
end

-- CIERVO de bloques (mira a +X). k = escala.
function Shapes.deerParts(color)
	local c = color or { 176, 128, 104 }
	local d = mix(c, 0.2, { 60, 40, 40 })
	local horn = { 236, 220, 196 }
	local parts = {
		{ n = "Cuerpo", p = V(0, 2.6, 0), s = V(3, 1.3, 1.2), c = c },
		{ n = "Cuello", p = V(1.6, 3.4, 0), s = V(0.5, 1.6, 0.5), r = { 0, 0, -20 }, c = c },
		{ n = "Cabeza", p = V(2.1, 4.2, 0), s = V(1.1, 0.55, 0.55), c = c },
		{ n = "Cola", p = V(-1.6, 2.9, 0), s = V(0.3, 0.5, 0.4), c = { 246, 240, 232 } },
	}
	for _, lg in ipairs({ { 1.1, 0.4 }, { 1.1, -0.4 }, { -1.1, 0.4 }, { -1.1, -0.4 } }) do
		table.insert(parts, { n = "Pata", p = V(lg[1], 1, lg[2]), s = V(0.3, 2, 0.3), c = d })
	end
	for _, sgn in ipairs({ -1, 1 }) do
		table.insert(parts, { n = "Asta", p = V(2.0, 5.0, sgn * 0.35), s = V(0.15, 1.2, 0.15), r = { sgn * 20, 0, 10 }, c = horn })
		table.insert(parts, { n = "Asta", p = V(2.15, 5.35, sgn * 0.55), s = V(0.6, 0.15, 0.15), r = { 0, sgn * 30, 30 }, c = horn })
	end
	return parts
end
function Shapes.deer(color, k)
	return Shapes.scale(Shapes.deerParts(color), k or 1.5)
end

-- La categoría del editor "Nieve".
Shapes.EDITOR_SNOW = {
	{ id = "nieveAbeto", label = "Abeto nevado", size = V(10, 20, 10), shape = function(rnd) return Shapes.snowPine(20, nil, nil, rnd) end },
	{ id = "nieveAbetoAlto", label = "Abeto alto", size = V(15, 30, 15), shape = function(rnd) return Shapes.snowPine(30, { 64, 120, 124 }, nil, rnd) end },
	{ id = "nieveCristal", label = "Cristales de hielo", size = V(6, 10, 6), shape = function(rnd) return Shapes.iceCrystal(10, nil, rnd) end },
	{ id = "nieveRoca", label = "Roca nevada", size = V(5, 4, 5), shape = function(rnd) return Shapes.snowRock(3.5, nil, nil, rnd) end },
	{ id = "nieveMonticulo", label = "Montículo de nieve", size = V(24, 5, 24), shape = function(rnd) return Shapes.drift(24, 4, nil, rnd) end },
	{ id = "nieveCabana", label = "Cabaña", size = V(10, 12, 10), shape = function(rnd) return Shapes.cabin(9, nil, nil, rnd) end },
	{ id = "nieveFarol", label = "Farol de piedra", size = V(2, 5, 2), shape = function() return Shapes.lantern(5) end },
	{ id = "nieveArco", label = "Arco de hielo", size = V(4, 16, 18), shape = function() return Shapes.arch(8, { 226, 240, 250 }, { 150, 196, 226 }) end },
	{ id = "nieveCiervo", label = "Ciervo", size = V(5, 8, 2), shape = function() return Shapes.deer() end },
}

-- Las categorías del editor que salen de aquí (Catalog las añade).
Shapes.EDITOR_CATEGORIES = {
	{ id = "valle", label = "Valle", items = Shapes.EDITOR_ITEMS, terrain = true },
	{ id = "dunas", label = "Dunas", items = Shapes.EDITOR_DESERT },
	{ id = "nieve", label = "Nieve", items = Shapes.EDITOR_SNOW },
}

return Shapes
