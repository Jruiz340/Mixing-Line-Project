--!nonstrict
-- Ecualizador: un bafle circular con 16 barras de colores que saltan al
-- ritmo, topes que caen con gravedad y notas musicales en órbita.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp, exp, abs = math.sin, math.cos, math.clamp, math.exp, math.abs

local BARS = 16
local BAR_H = 0.5
local RING_R = 0.36
local BPM = 124

local function note(b, bone, pos, col, double)
	b:ellipsoid(bone, V(0.09, 0.065, 0.05), CF(pos) * A(0, 0, 25), col, "Neon")
	b:rod(bone, pos + V(0.04, 0.0, 0), pos + V(0.04, 0.2, 0), 0.016, col, "Neon")
	if double then
		local p2 = pos + V(0.14, 0.03, 0)
		b:ellipsoid(bone, V(0.09, 0.065, 0.05), CF(p2) * A(0, 0, 25), col, "Neon")
		b:rod(bone, p2 + V(0.04, 0.0, 0), p2 + V(0.04, 0.23, 0), 0.016, col, "Neon")
		b:box(bone, V(0.15, 0.035, 0.016), CF(pos + V(0.11, 0.215, 0)) * A(0, 0, 12), col, "Neon")
	else
		b:tri(bone, pos + V(0.04, 0.2, 0), pos + V(0.04, 0.13, 0), pos + V(0.11, 0.1, 0), col, "Neon", 0, 0.016)
	end
end

local function level(i, t, energy)
	-- espectro falso: graves fuertes en el beat, agudos más nerviosos
	local beatT = (t * BPM / 60) % 1
	local kick = exp(-beatT * 7)
	local band = (i - 1) / (BARS - 1)
	local bass = kick * (1 - band) * 0.9
	local mid = (0.5 + 0.5 * sin(t * 7.3 + i * 1.3)) * 0.45
	local hi = (0.5 + 0.5 * sin(t * 13.1 + i * 2.7)) * 0.35 * band
	return clamp(0.12 + (bass + mid + hi) * (0.55 + energy * 0.45), 0.08, 1)
end

return {
	id = "ecualizador",
	name = "Ecualizador",
	theme = "Abstractas",
	rarity = "Épica",
	description = "Un bafle con barras de colores que saltan al ritmo de la música. ¡Hecho para bailar!",
	line = { color = "#e040fb", material = "Neon" },

	build = function(b)
		b:bone("deck", "root", V(0, -0.38, 0))
		b:bone("woofer", "deck", V(0, 0.08, 0))
		b:bone("notes", "deck", V(0, 0.55, 0))
		for i = 1, BARS do
			local a = (i - 1) / BARS * math.pi * 2
			local cf = CF(math.cos(a) * RING_R, 0.06, math.sin(a) * RING_R) * A(0, -math.deg(a) - 90, 0)
			b:bone("bar" .. i, "deck", cf)
			b:bone("cap" .. i, "bar" .. i, V(0, BAR_H + 0.03, 0))
		end

		-- plataforma
		b:cyl("deck", 0.08, 1.0, CF(0, 0, 0) * A(0, 0, 90), "#1d1f27", "SmoothPlastic")
		b:collect("rim", function()
			b:ring("deck", CF(0, 0.04, 0), 0.5, 0.025, 32, "#e040fb", "Neon")
			b:ring("deck", CF(0, -0.04, 0), 0.5, 0.02, 32, "#40c4ff", "Neon")
		end)
		for i = 0, 15 do
			local a = math.rad(i * 22.5 + 11.25)
			b:box("deck", V(0.015, 0.03, 0.08), CF(math.cos(a) * 0.46, 0.04, math.sin(a) * 0.46) * A(0, -math.deg(a), 0), "#3a3d4a", "Metal")
		end

		-- barras con degradado arcoíris
		for i = 1, BARS do
			local hue = (i - 1) / BARS
			local col = Color3.fromHSV(hue, 0.75, 1)
			local dark = Color3.fromHSV(hue, 0.8, 0.55)
			local bar = "bar" .. i
			-- segmentos tipo LED
			for k = 0, 4 do
				b:box(bar, V(0.09, BAR_H / 5 - 0.012, 0.06), CF(0, (k + 0.5) * BAR_H / 5, 0), k < 3 and col or col:Lerp(Color3.new(1, 1, 1), 0.4), "Neon")
			end
			b:box(bar, V(0.1, BAR_H, 0.02), CF(0, BAR_H / 2, 0.035), dark, "SmoothPlastic")
			b:box("cap" .. i, V(0.1, 0.025, 0.07), CF(), "#ffffff", "Neon")
		end

		-- woofer central
		b:ring("woofer", CF(0, 0.0, 0), 0.2, 0.05, 24, "#2a2d36", "Rubber")
		local ring, inner = {}, {}
		for k = 0, 13 do
			local a = math.rad(k * 360 / 14)
			ring[k + 1] = V(math.cos(a) * 0.18, 0.0, math.sin(a) * 0.18)
			inner[k + 1] = V(math.cos(a) * 0.07, -0.05, math.sin(a) * 0.07)
		end
		for k = 1, 14 do
			local n = k % 14 + 1
			b:quad("woofer", inner[k], inner[n], ring[n], ring[k], k % 2 == 0 and "#3a3d4a" or "#33363f", "SmoothPlastic", 0, 0.012)
		end
		b:ellipsoid("woofer", V(0.15, 0.07, 0.15), CF(0, -0.03, 0), "#50535f", "Metal")
		b:collect("dust", function()
			b:ball("woofer", 0.06, V(0, 0.0, 0), "#e040fb", "Neon")
		end)

		-- notas en órbita
		note(b, "notes", V(0.48, 0, 0), "#ffd84d", false)
		note(b, "notes", V(-0.6, 0.08, 0.05), "#40c4ff", true)
		note(b, "notes", V(0.0, 0.15, -0.5), "#ff6ad5", false)

		b:collect("light", function()
			b:light("woofer", V(0, 0.3, 0), "#e040fb", 10, 1.5)
		end)
		b:collect("drop", function()
			b:emitter("woofer", CF(0, 0.05, 0), "sparkle", { Rate = 0, Color = { "#e040fb", "#40c4ff", "#ffd84d" }, Speed = { 1, 2.5 }, SpreadAngle = { 50, 50 }, Size = { 0.14, 0 } })
		end)
	end,

	init = function(fx, s)
		s.peaks = {}
		s.lastBeat = 0
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local energy = m + s.turn
		p.deck = CF(0, 0, 0) * A(-6 * m, t * 20, -s.lean * 18)
		p.notes = CF(0, sin(t * 2) * 0.05, 0) * A(0, -t * 80, 0)
		for i = 1, BARS do
			local lv = level(i, t, energy)
			fx:stretch("bar" .. i, V(1, lv, 1))
			-- topes con caída
			local pk = s.peaks[i] or 0
			pk = math.max(lv, pk - s.dt * 1.6)
			s.peaks[i] = pk
			p["cap" .. i] = CF(0, BAR_H * (pk - 1), 0)
		end
		local beatT = (t * BPM / 60) % 1
		local kick = exp(-beatT * 7)
		fx:stretch("woofer", V(1, 1 + kick * 1.5, 1))
		fx:stretch("deck", V(1 + kick * 0.03, 1, 1 + kick * 0.03))
		fx:light("light", 1 + kick * 2.5)
		local beat = math.floor(t * BPM / 60)
		if beat ~= s.lastBeat then
			s.lastBeat = beat
			if beat % 4 == 0 then
				fx:emit("drop", 6)
			end
		end
	end,

	decor = {
		every = 1.1,
		life = 2,
		variants = 2,
		max = 20,
		build = function(b, v)
			b:bone("n", "root", V(v == 1 and -0.2 or 0.2, 0.6, 0))
			note(b, "n", V(-0.05, -0.1, 0), v == 1 and "#ffd84d" or "#40c4ff", v == 2)
		end,
		animate = function(p, age, seed, fx)
			p.n = CF(math.sin(age * 5 + seed) * 0.08, age * 0.35, 0) * A(0, math.sin(age * 3) * 30, math.sin(age * 4) * 15)
			local g = clamp(age / 0.2, 0, 1)
			fx:stretch("n", V(g, g, g))
		end,
	},
}
