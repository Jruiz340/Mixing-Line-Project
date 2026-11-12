--[[
	Vida — presets de animación fluida para cuadernos (11/11/2026).

	Traduce principios del original (metrónomo, héroe que surge, despegan,
	estandartes, tensión…) a llamadas del LevelKit. NO toca src/.

	Uso, con un L de Kit.begin ya con route/mesas:
	  local Vida = require("../arquitecto/Vida")  -- desde tools/levels/
	  Vida.apply(L, plan)   -- plan = lista { kind, b0, b1, ... }

	Ver ANIMACIONES.md.
]]

local Vida = {}

Vida.KINDS = {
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
	crumble = true, -- informativo: el crumble real va en bridges/sec.crumble
}

local function r3(n)
	return math.floor(n * 1000 + 0.5) / 1000
end

local function colorOr(c, fallback)
	if type(c) == "table" and #c >= 3 then
		return c
	end
	return fallback
end

--[[
	Cubos que emergen alternando lados (Winter). Ayuda de ritmo barata.
	opts: b0, b1, every=2, size=2.2, height=2.4, gap=3.2, color, sideColor
]]
function Vida.metroCubos(L, opts)
	opts = opts or {}
	local every = opts.every or 2
	local size = opts.size or 2.2
	local height = opts.height or 2.4
	local gap = opts.gap or 3.2
	local col = colorOr(opts.color, { 232, 242, 252 })
	local side = colorOr(opts.sideColor, { 186, 208, 236 })
	local V, beat, at, levelAt, part = L.V, L.beat, L.at, L.levelAt, L.part
	local n, sgn = 0, 1
	local b0, b1 = opts.b0 or 0, opts.b1 or 32
	for b = b0, b1, every do
		local t = beat(b)
		local p = at(t)
		if p then
			local sidePos = L.besideRoad(p, sgn, gap, size / 2 + 0.4)
			if sidePos and L.clearOfRoad(sidePos.X, sidePos.Z, size / 2) and L.farEnough(sidePos, size / 2) then
				local y = levelAt(t)
				local anim = { Anim = "rise", At = r3(t - 0.08), Duration = 0.35, Easing = "back" }
				part({
					n = "Metro",
					p = V(sidePos.X, y + height / 2 - 0.2, sidePos.Z),
					s = V(size, height, size),
					c = side,
					a = anim,
				})
				part({
					n = "MetroTop",
					p = V(sidePos.X, y + height - 0.05, sidePos.Z),
					s = V(size, 0.15, size),
					c = col,
					a = table.clone(anim),
				})
				L.take(sidePos, size / 2)
				n += 1
			end
		end
		sgn = -sgn
	end
	print(string.format("  Vida.metroCubos: %d cubos (golpes %s–%s)", n, tostring(b0), tostring(b1)))
	return n
end

--[[
	Losas que suben al golpe delante de la línea (camino que se forma al pulso).
	Decorativas a los lados del path ya generado (no reemplazan Floor).
	opts: b0, b1, every=1, size=3, color
]]
function Vida.losasAlGolpe(L, opts)
	opts = opts or {}
	local every = opts.every or 1
	local size = opts.size or 3
	local col = colorOr(opts.color, { 245, 230, 200 })
	local V, beat, at, levelAt, part = L.V, L.beat, L.at, L.levelAt, L.part
	local n = 0
	for b = opts.b0 or 0, opts.b1 or 24, every do
		local t = beat(b)
		local p = at(t)
		if p then
			local sidePos = L.besideRoad(p, (n % 2 == 0) and 1 or -1, 2.2, 0.5)
			if sidePos and L.farEnough(sidePos, size / 2) then
				part({
					n = "LosaPulso",
					p = V(sidePos.X, levelAt(t) + 0.15, sidePos.Z),
					s = V(size, 0.35, size * 0.7),
					c = col,
					a = { Anim = "rise", At = r3(t - L.P * 2.2), Duration = 0.45, Easing = "back" },
				})
				L.take(sidePos, size / 2)
				n += 1
			end
		end
	end
	print("  Vida.losasAlGolpe: " .. n)
	return n
end

--[[
	Estandartes / cristales que brotan por frase (At = beat - P).
	opts: beats={...} o b0,b1,every=4; height=5; color
]]
function Vida.estandartes(L, opts)
	opts = opts or {}
	local beats = opts.beats
	if not beats then
		beats = {}
		for b = opts.b0 or 8, opts.b1 or 64, opts.every or 4 do
			table.insert(beats, b)
		end
	end
	local h = opts.height or 5
	local col = colorOr(opts.color, { 220, 90, 90 })
	local pole = colorOr(opts.pole, { 120, 90, 70 })
	local V, beat, at, levelAt, part = L.V, L.beat, L.at, L.levelAt, L.part
	local n = 0
	for _, b in ipairs(beats) do
		local t = beat(b)
		local p = at(t)
		local sidePos = p and L.besideRoad(p, 1, 5.5, 1)
		if sidePos and L.viewClear(sidePos, 2) and L.farEnough(sidePos, 1.5) then
			local y = levelAt(t)
			local anim = { Anim = "rise", At = r3(t - L.P), Duration = 0.55, Easing = "back" }
			part({ n = "Asta", p = V(sidePos.X, y + h / 2, sidePos.Z), s = V(0.35, h, 0.35), c = pole, a = anim })
			part({
				n = "Bandera",
				p = V(sidePos.X + 1.1, y + h - 0.8, sidePos.Z),
				s = V(2.2, 1.4, 0.12),
				c = col,
				a = table.clone(anim),
			})
			L.take(sidePos, 1.5)
			n += 1
		end
	end
	print("  Vida.estandartes: " .. n)
	return n
end

--[[
	Latido en un punto (cristal/farol) al golpe de energía.
	opts: beat, color, size
]]
function Vida.latido(L, opts)
	opts = opts or {}
	local b = opts.beat or opts.b0 or 0
	local t = L.beat(b)
	local p = L.at(t)
	if not p then
		return 0
	end
	local sidePos = L.besideRoad(p, opts.side or -1, opts.gap or 4, 1)
	if not sidePos then
		return 0
	end
	local size = opts.size or 1.6
	local col = colorOr(opts.color, { 180, 230, 255 })
	L.part({
		n = "Latido",
		p = L.V(sidePos.X, L.levelAt(t) + size, sidePos.Z),
		s = L.V(size, size, size),
		c = col,
		m = "Neon",
		a = { Anim = "pulse", At = r3(t) },
	})
	L.take(sidePos, size)
	print("  Vida.latido @ golpe " .. tostring(b))
	return 1
end

--[[
	Objeto héroe que surge cerca (maqueta de sección).
	opts: beat, size={w,h,d}, color, side=1
]]
function Vida.heroeSurge(L, opts)
	opts = opts or {}
	local b = opts.beat or opts.b0 or 0
	local t = L.beat(b)
	local p = L.at(t)
	if not p then
		return 0
	end
	local sidePos = L.besideRoad(p, opts.side or 1, opts.gap or 14, 4)
	if not (sidePos and L.viewClear(sidePos, 6) and L.farEnough(sidePos, 5)) then
		-- más lejos si no cabe
		sidePos = L.besideRoad(p, opts.side or 1, 22, 4)
	end
	if not sidePos then
		return 0
	end
	local s = opts.size or { 8, 14, 8 }
	local col = colorOr(opts.color, { 200, 170, 130 })
	local y = L.levelAt(t)
	L.part({
		n = opts.name or "Heroe",
		p = L.V(sidePos.X, y + s[2] / 2, sidePos.Z),
		s = L.V(s[1], s[2], s[3]),
		c = col,
		a = { Anim = "rise", Area = 220, Spread = 90, Easing = "out" },
	})
	L.take(sidePos, math.max(s[1], s[3]) / 2)
	print("  Vida.heroeSurge @ golpe " .. tostring(b))
	return 1
end

--[[
	Cosas que despegan (farolillos / globos) en una frase.
	opts: b0, count=5, color
]]
function Vida.despegan(L, opts)
	opts = opts or {}
	local b0 = opts.b0 or 0
	local count = opts.count or 5
	local col = colorOr(opts.color, { 255, 200, 140 })
	local V, beat, at, levelAt, part = L.V, L.beat, L.at, L.levelAt, L.part
	local n = 0
	for k = 0, count - 1 do
		local b = b0 + k * 0.5
		local t = beat(b)
		local p = at(t)
		local sidePos = p and L.besideRoad(p, (k % 2 == 0) and 1 or -1, 6 + k * 0.4, 1)
		if sidePos then
			local y = levelAt(t) + 1
			local drift = V((k % 2 == 0) and 8 or -8, 18 + k * 2, 4)
			part({
				n = "Vuelo",
				p = V(sidePos.X + drift.X, y + drift.Y, sidePos.Z + drift.Z),
				s = V(1.2, 1.6, 1.2),
				c = col,
				a = {
					Anim = "slide",
					From = { -drift.X, -(drift.Y + 0.4), -drift.Z },
					At = r3(t + k * 0.2),
					Duration = r3(7 + k * 0.4),
					Easing = "inout",
				},
			})
			n += 1
		end
	end
	print("  Vida.despegan: " .. n)
	return n
end

--[[
	Pilares que salen de lado y se paran cerca (tensión, no matan).
	opts: b0, b1, every=4, color
]]
function Vida.pilaresTension(L, opts)
	opts = opts or {}
	local every = opts.every or 4
	local col = colorOr(opts.color, { 180, 100, 100 })
	local V, beat, at, levelAt, part = L.V, L.beat, L.at, L.levelAt, L.part
	local n = 0
	for b = opts.b0 or 0, opts.b1 or 32, every do
		local t = beat(b)
		local p = at(t)
		if p then
			local sgn = (n % 2 == 0) and 1 or -1
			local sidePos = L.besideRoad(p, sgn, 3.2, 0.8)
			if sidePos and L.clearOfRoad(sidePos.X, sidePos.Z, 1.2) then
				local y = levelAt(t)
				local from = V(sgn * 18, 0, 0)
				part({
					n = "Tension",
					p = V(sidePos.X, y + 3, sidePos.Z),
					s = V(1.6, 6, 1.6),
					c = col,
					a = {
						Anim = "slide",
						From = { from.X, from.Y, from.Z },
						Area = 70,
						Spread = 28,
						Easing = "out",
					},
				})
				L.take(sidePos, 1.2)
				n += 1
			end
		end
	end
	print("  Vida.pilaresTension: " .. n)
	return n
end

--[[
	Ola stagger: fila de bloques que suben uno tras otro.
	opts: beat, count=6, everyBeat=0.25, color, side
]]
function Vida.olaStagger(L, opts)
	opts = opts or {}
	local b0 = opts.beat or opts.b0 or 0
	local count = opts.count or 6
	local step = opts.everyBeat or 0.25
	local col = colorOr(opts.color, { 210, 190, 160 })
	local V, beat, at, levelAt, part = L.V, L.beat, L.at, L.levelAt, L.part
	local n = 0
	for k = 0, count - 1 do
		local b = b0 + k * step
		local t = beat(b)
		local p = at(t)
		local sidePos = p and L.besideRoad(p, opts.side or 1, 4.5, 1)
		if sidePos and L.farEnough(sidePos, 1.2) then
			part({
				n = "Ola",
				p = V(sidePos.X, levelAt(t) + 1.2, sidePos.Z),
				s = V(2.2, 2.4, 2.2),
				c = col,
				a = { Anim = "rise", At = r3(t - 0.05), Duration = 0.4, Easing = "back" },
			})
			L.take(sidePos, 1.2)
			n += 1
		end
	end
	print("  Vida.olaStagger: " .. n)
	return n
end

--[[
	Bob suave en un hito (vida continua).
]]
function Vida.bob(L, opts)
	opts = opts or {}
	local b = opts.beat or opts.b0 or 0
	local t = L.beat(b)
	local p = L.at(t)
	local sidePos = p and L.besideRoad(p, opts.side or 1, opts.gap or 7, 1.5)
	if not sidePos then
		return 0
	end
	local size = opts.size or 2
	L.part({
		n = opts.name or "Vivo",
		p = L.V(sidePos.X, L.levelAt(t) + size, sidePos.Z),
		s = L.V(size, size * 1.4, size),
		c = colorOr(opts.color, { 160, 200, 140 }),
		a = { Anim = "bob", Amplitude = opts.amplitude or 0.35, Speed = opts.speed or 0.9 },
	})
	L.take(sidePos, size)
	print("  Vida.bob @ golpe " .. tostring(b))
	return 1
end

local DISPATCH = {
	metro_cubos = Vida.metroCubos,
	losas_al_golpe = Vida.losasAlGolpe,
	estandartes = Vida.estandartes,
	latido = Vida.latido,
	heroe_surge = Vida.heroeSurge,
	despegan = Vida.despegan,
	pilares_tension = Vida.pilaresTension,
	ola_stagger = Vida.olaStagger,
	bob = Vida.bob,
}

--[[
	Aplica una lista de planes { kind, ...opts }.
	Ignora kind "ninguno" y "crumble" (el crumble va en el spec del kit).
]]
function Vida.apply(L, plans)
	if type(plans) ~= "table" then
		return 0
	end
	local total = 0
	for _, plan in ipairs(plans) do
		local kind = plan.kind or plan[1]
		if kind and kind ~= "ninguno" and kind ~= "crumble" then
			local fn = DISPATCH[kind]
			if not fn then
				error("Vida: kind desconocido " .. tostring(kind) .. " (ver Vida.KINDS / ANIMACIONES.md)")
			end
			total += fn(L, plan) or 0
		end
	end
	return total
end

--[[
	Desde el campo vida de una sección del guion + b0/b1/paleta.
]]
function Vida.plansFromSeccion(sec)
	local v = sec.vida or {}
	local plans = {}
	local function add(kind, extra)
		if kind and kind ~= "ninguno" then
			local p = { kind = kind, b0 = sec.b0, b1 = sec.b1, beat = sec.b0 + (sec.b1 - sec.b0) * 0.45 }
			if extra then
				for k, val in pairs(extra) do
					p[k] = val
				end
			end
			local pal = sec.paleta or {}
			p.color = p.color or pal.path or pal.cap or pal.sky
			table.insert(plans, p)
		end
	end
	add(v.ritmo)
	add(v.heroe, { name = (sec.vocabulario and sec.vocabulario[1]) or "Heroe" })
	add(v.suceso)
	return plans
end

return Vida
