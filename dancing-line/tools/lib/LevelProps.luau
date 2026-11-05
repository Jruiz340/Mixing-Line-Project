--[[
	LevelProps — el CATÁLOGO de decorado para los niveles (05/11/2026).

	Piezas que cualquier nivel puede poner, ya probadas en Primera Luz y con
	el estilo del juego (voxel, colores apagados, liso: nada de texturas
	ruidosas; nada infantil). Cada nivel nuevo que invente algo bueno lo
	pasa aquí, para que el siguiente no empiece de cero (ver
	tools/levels/MANUAL.md).

	Uso:  local Props = require("../lib/LevelProps").bind(L)  (L = Kit.begin)
	      DESPUÉS de L.sculpt (todo se apoya en L.groundTop).

	Lo que hay:
	  pine(x, z, h, tint)        pino de 3 copas (no tapa la cámara, no en el agua)
	  rock(x, z, size, color)    roca de 2 bloques
	  hayStack(p, yaw)           pacas de heno
	  cabin(x, z, yaw)           cabaña de troncos con chimenea que humea
	  windmill(x, z)             molino de yeso con aspas
	  fruitTree(p, h)            frutal con su fruta
	  flocks(beats)              rebaños de ovejas que cruzan un llano al pasar
	  birds(beats)               un ave grande que vuela junto a la línea
	  mountains(colorOf)         el marco del fondo, a los dos lados de todo
]]

local Props = {}

function Props.bind(L)
	local V, mix = L.V, L.mix
	local P = {}
	--[[
		(06/11/2026) LAS MONTAÑAS SALEN: picos, montañas y mesetas lejanas
		suben de la bruma cuando la línea se acerca (Area: empiezan a 460
		studs y están arriba a 310). El dueño: "a las montañas movimiento
		cuando salen; que todo se vaya generando a medida que pasamos".
	]]
	P.MOUNTAIN_RISE = { Anim = "rise", Area = 460, Spread = 150, Easing = "out" }

	-- (06/11/2026) Un diseño del catálogo DECOR (los 106 del editor: faro,
	-- molino, barco, globo, iceberg, farolillos...), apoyado en el suelo y si
	-- no tapa la cámara (radio r). opts: las de Decor (palette, scale, yaw,
	-- tint = {r,g,b}, detail...); la semilla sale del azar del nivel.
	function P.decor(id, p, opts, r, anim)
		opts = table.clone(opts or {})
		opts.seed = opts.seed or math.floor(L.rnd() * 1e6) + 1
		return P.shape(id, p, L.decor(id, opts), r, anim)
	end

	P.GREENS = { { 58, 92, 72 }, { 66, 102, 76 }, { 50, 82, 70 }, { 72, 106, 70 } }

	-- UN PINO de cubitos (4 piezas).
	function P.pine(x, z, h, tint)
		if not L.viewClear(V(x, 0, z), h * 0.26) then
			return false
		end
		local base = L.groundTop(V(x, 0, z))
		if base < L.bandBase(V(x, 0, z)) - 4 then
			return false -- en un cañón con agua o en el fondo del valle, no
		end
		local g = L.pick(P.GREENS)
		if tint then
			g = mix(g, tint[4] or 0.25, tint)
		end
		local yaw = math.floor(L.rnd() * 90)
		L.model("Pino", nil, {
			{ n = "Tronco", p = V(x, base + h * 0.14, z), s = V(h * 0.08, h * 0.28, h * 0.08), c = { 74, 54, 40 }, m = "Wood" },
			{ n = "Copa", p = V(x, base + h * 0.36, z), s = V(h * 0.5, h * 0.22, h * 0.5), r = { 0, yaw, 0 }, c = g, m = "SmoothPlastic" },
			{ n = "Copa", p = V(x, base + h * 0.58, z), s = V(h * 0.36, h * 0.22, h * 0.36), r = { 0, (yaw + 30) % 90, 0 }, c = mix(g, 0.06), m = "SmoothPlastic" },
			{ n = "Copa", p = V(x, base + h * 0.8, z), s = V(h * 0.2, h * 0.24, h * 0.2), r = { 0, (yaw + 60) % 90, 0 }, c = mix(g, 0.12), m = "SmoothPlastic" },
		})
		L.take(V(x, 0, z), h * 0.25)
		L.count("pinos")
		return true
	end

	function P.rock(x, z, s, color)
		local base = L.groundTop(V(x, 0, z))
		color = color or { 108, 106, 100 }
		L.model("Roca", nil, {
			{ n = "Roca", p = V(x, base + s * 0.35, z), s = V(s * 1.3, s * 0.9, s * 1.1), r = { 0, math.floor(L.rnd() * 90), 0 }, c = mix(color, L.rnd() * 0.08), m = "Slate" },
			{ n = "Roca", p = V(x + s * 0.3, base + s * 0.75, z - s * 0.2), s = V(s * 0.8, s * 0.6, s * 0.7), r = { 0, math.floor(L.rnd() * 90), 0 }, c = mix(color, 0.08), m = "Slate" },
		})
		L.take(V(x, 0, z), s)
		L.count("rocas")
	end

	function P.hayStack(p, yaw)
		local base = L.groundTop(p)
		L.model("Paca", nil, {
			{ n = "Paca", p = V(p.X, base + 1.1, p.Z), s = V(2.8, 2.2, 1.8), r = { 0, yaw, 0 }, c = { 196, 168, 100 }, m = "Fabric" },
			{ n = "Paca", p = V(p.X + 0.5, base + 3.2, p.Z + 0.3), s = V(2.8, 2, 1.8), r = { 0, yaw + 90, 0 }, c = { 186, 160, 96 }, m = "Fabric" },
		})
		L.take(p, 2.2)
		L.count("pacas")
	end

	function P.cabin(x, z, yaw)
		local base = L.groundTop(V(x, 0, z))
		local ry = math.rad(yaw)
		local function off(dx, dz)
			return V(x + dx * math.cos(ry) + dz * math.sin(ry), 0, z - dx * math.sin(ry) + dz * math.cos(ry))
		end
		local parts = {
			{ n = "Zocalo", p = V(x, base + 0.4, z), s = V(11, 0.8, 8), r = { 0, yaw, 0 }, c = { 120, 114, 106 }, m = "Cobblestone" },
			{ n = "Paredes", p = V(x, base + 3.6, z), s = V(10, 5.6, 7), r = { 0, yaw, 0 }, c = { 150, 112, 78 }, m = "WoodPlanks" },
		}
		for _, sgn in ipairs({ -1, 1 }) do
			local p = off(0, sgn * 2.1)
			table.insert(parts, { n = "Tejado", p = V(p.X, base + 7.6, p.Z), s = V(11.4, 0.5, 5), r = { sgn * 30, yaw, 0 }, c = { 78, 70, 66 }, m = "Slate" })
		end
		local ch = off(3, 1.5)
		table.insert(parts, { n = "Chimenea", p = V(ch.X, base + 8.4, ch.Z), s = V(1.3, 3.6, 1.3), c = { 120, 114, 106 }, m = "Cobblestone" })
		for _, dx in ipairs({ -2.4, 2.4 }) do
			local w = off(dx, -3.55)
			table.insert(parts, { n = "Ventana", p = V(w.X, base + 3.8, w.Z), s = V(1.6, 1.4, 0.2), r = { 0, yaw, 0 }, c = { 240, 190, 120 }, m = "Neon" })
		end
		L.model("Cabana", nil, parts)
		L.part({ n = "Humo", p = V(ch.X, base + 11, ch.Z), s = V(1.4, 1, 1.4), c = { 200, 196, 190 }, tr = 0.5, a = { Emit = "dust", At = 0, Rate = 4 } })
		L.take(V(x, 0, z), 9)
		L.count("cabanas")
	end

	function P.windmill(x, z)
		local base = L.groundTop(V(x, 0, z))
		local parts = {}
		for k = 0, 3 do
			local w = 9 - k * 1.4
			table.insert(parts, { n = "Torre", p = V(x, base + 2.5 + k * 5, z), s = V(w, 5, w), c = mix({ 214, 200, 176 }, k * 0.03, { 0, 0, 0 }), m = "Plaster" })
		end
		table.insert(parts, { n = "Tejado", p = V(x, base + 21.5, z), s = V(5.6, 3, 5.6), r = { 0, 45, 0 }, c = { 96, 74, 60 }, m = "Slate" })
		L.model("Molino", nil, parts)
		local hub = V(x, base + 18, z) - L.headNear(V(x, 0, z)) * 3.6
		L.model("Aspas", nil, {
			{ n = "Eje", p = hub, s = V(1.4, 1.4, 1.4), r = { 0, 45, 0 }, c = { 92, 66, 46 }, m = "Wood" },
			{ n = "Aspa", p = hub, s = V(1.4, 22, 0.4), r = { 0, 45, 0 }, c = { 196, 178, 150 }, m = "WoodPlanks" },
			{ n = "Aspa", p = hub, s = V(22, 1.4, 0.4), r = { 0, 45, 0 }, c = { 196, 178, 150 }, m = "WoodPlanks" },
		})
		L.take(V(x, 0, z), 10)
		L.count("molinos")
	end

	function P.fruitTree(p, h)
		if not L.viewClear(p, h * 0.3) then
			return false
		end
		local base = L.groundTop(p)
		local leaf = L.pick({ { 92, 120, 64 }, { 104, 128, 68 }, { 84, 112, 62 } })
		L.model("Frutal", nil, {
			{ n = "Tronco", p = V(p.X, base + h * 0.25, p.Z), s = V(h * 0.12, h * 0.5, h * 0.12), c = { 92, 66, 46 }, m = "Wood" },
			{ n = "Copa", p = V(p.X, base + h * 0.64, p.Z), s = V(h * 0.62, h * 0.42, h * 0.62), r = { 0, 45, 0 }, c = leaf, m = "SmoothPlastic" },
			{ n = "Fruta", p = V(p.X + h * 0.18, base + h * 0.6, p.Z - h * 0.18), s = V(0.7, 0.7, 0.7), c = { 178, 70, 52 } },
		})
		L.take(p, h * 0.3)
		L.count("frutales")
		return true
	end

	-- LA VIDA (del video del original): rebaños y aves.
	local function rotOff(yaw, dx, dz)
		local ry = math.rad(yaw)
		return V(dx * math.cos(ry) + dz * math.sin(ry), 0, -dx * math.sin(ry) + dz * math.cos(ry))
	end
	function P.sheep(p, yaw, anim)
		local base = L.groundTop(p)
		local wool = mix({ 232, 228, 216 }, L.rnd() * 0.06, { 200, 190, 170 })
		local dark = { 56, 50, 48 }
		local parts = {
			{ n = "Lana", p = V(p.X, base + 1.45, p.Z), s = V(2.3, 1.5, 1.5), r = { 0, yaw, 0 }, c = wool, m = "SmoothPlastic" },
			{ n = "Lomo", p = V(p.X, base + 2.25, p.Z), s = V(1.8, 0.4, 1.2), r = { 0, yaw, 0 }, c = mix(wool, 0.08), m = "SmoothPlastic" },
		}
		local head = p + rotOff(yaw, 1.45, 0)
		table.insert(parts, { n = "Cabeza", p = V(head.X, base + 1.85, head.Z), s = V(0.9, 0.85, 0.75), r = { 0, yaw, 0 }, c = dark })
		for _, lg in ipairs({ { 0.75, 0.45 }, { 0.75, -0.45 }, { -0.75, 0.45 }, { -0.75, -0.45 } }) do
			local q = p + rotOff(yaw, lg[1], lg[2])
			table.insert(parts, { n = "Pata", p = V(q.X, base + 0.4, q.Z), s = V(0.3, 0.8, 0.3), c = dark })
		end
		L.model("Oveja", anim, parts)
		L.count("ovejas")
	end
	-- Un llano donde caminar: mismo suelo en todo el paseo, lejos del
	-- camino y a la vista.
	local function flatWalk(p, d)
		local h = L.groundTop(p)
		for k = 0, 4 do
			local q = p - d * (k / 4)
			if math.abs(L.groundTop(q) - h) > 0.01 or not L.clearOfRoad(q.X, q.Z, 3) then
				return false
			end
		end
		return L.viewClear(p, 4)
	end
	-- Un rebaño de 5 que cruza un llano junto al camino cuando la línea pasa
	-- por cada golpe de `beats`.
	function P.flocks(beats)
		local n = 0
		for _, fb in ipairs(beats) do
			local pos, dir = L.at(L.beat(fb))
			local sgn = (fb % 4 == 0) and 1 or -1
			for far = 14, 40, 4 do
				local p = L.besideRoad(pos, sgn, far)
				local walkDir = dir * 18
				if p and flatWalk(p, walkDir) and L.farEnough(p, 6) then
					local yaw = math.deg(math.atan2(-dir.Z, dir.X))
					local t0 = L.r3(L.beat(fb) - 2.5)
					for k = 1, 5 do
						local off = L.sideNear(p) * ((k % 3 - 1) * 2.6 * sgn) + dir * (-(k - 1) * 1.9 + L.rnd() * 0.6)
						local q = p + off
						if L.clearOfRoad(q.X, q.Z, 2) then
							P.sheep(q, yaw + (L.rnd() - 0.5) * 16, { Anim = "slide", From = { -walkDir.X, 0, -walkDir.Z }, At = t0, Duration = L.r3(9 + L.rnd() * 2), Easing = "inout" })
						end
					end
					L.take(p, 6)
					n += 1
					break
				end
			end
		end
		L.counts.rebanos = n
	end
	-- Un ave grande que acompaña a la línea un rato y se adelanta.
	function P.birds(beats)
		for _, ab in ipairs(beats) do
			local pos = L.at(L.beat(ab))
			local head, dn = L.headAt(L.beat(ab)), L.sideAt(L.beat(ab))
			local yaw = math.floor(math.deg(math.atan2(head.X, head.Z)) + 0.5) -- 45 en la diagonal de siempre
			local side = dn * ((ab % 2 == 0) and 9 or -9)
			local p = pos + side + head * 26 + V(0, L.levelAt(L.beat(ab)) + 13, 0)
			local fly = head * 70 + V(0, 4, 0)
			local wing = { 92, 70, 52 }
			L.model("Ave", { Anim = "slide", From = { -fly.X, -fly.Y, -fly.Z }, At = L.r3(L.beat(ab) - 1.2), Duration = 5.5, Easing = "inout" }, {
				{ n = "Cuerpo", p = p, s = V(1.1, 0.8, 2.4), r = { 0, yaw, 0 }, c = wing },
				{ n = "Cabeza", p = p + head * 1.5 + V(0, 0.25, 0), s = V(0.7, 0.7, 0.7), r = { 0, yaw, 0 }, c = { 236, 230, 214 } },
				{ n = "Ala", p = p + dn * 2 + V(0, 0.3, 0), s = V(1.3, 0.18, 3.4), r = { 0, yaw + 90, 8 }, c = mix(wing, 0.1, { 0, 0, 0 }) },
				{ n = "Ala", p = p - dn * 2 + V(0, 0.3, 0), s = V(1.3, 0.18, 3.4), r = { 0, yaw + 90, -8 }, c = mix(wing, 0.1, { 0, 0, 0 }) },
				{ n = "Cola", p = p - head * 1.6, s = V(1, 0.15, 1.2), r = { 0, yaw, 0 }, c = mix(wing, 0.15, { 0, 0, 0 }) },
			})
			L.count("aves")
		end
	end

	-- LAS MONTAÑAS del fondo, a los dos lados de todo el recorrido: el
	-- marco del nivel. colorOf(sección) da su color.
	function P.mountains(colorOf)
		L.walk(70, 0, L.TOTAL, function(pos, _, t, sec)
			for _, sgn in ipairs({ -1, 1 }) do
				local p = pos + L.sideAt(t) * (sgn * (230 + L.rnd() * 100)) + L.headAt(t) * ((L.rnd() - 0.5) * 40)
				local base = L.bandBase(p) - 30
				local w, h = 50 + L.rnd() * 60, 70 + L.rnd() * 80
				if #L.heads > 0 and not L.farFromRoad(p, w / 2 + 60) then
					continue
				end
				local color = colorOf(sec)
				L.model("Montana", table.clone(P.MOUNTAIN_RISE), {
					{ n = "Montana", p = V(p.X, base + h * 0.35, p.Z), s = V(w, h * 0.7, w * 0.8), r = { 0, 45, 0 }, c = color, m = "Slate" },
					{ n = "Montana", p = V(p.X, base + h * 0.75, p.Z), s = V(w * 0.6, h * 0.5, w * 0.5), r = { 0, 45 + math.floor(L.rnd() * 20), 0 }, c = mix(color, 0.08), m = "Slate" },
					{ n = "Cumbre", p = V(p.X, base + h * 1.02, p.Z), s = V(w * 0.3, h * 0.12, w * 0.26), r = { 0, 45, 0 }, c = mix(color, 0.45), m = "Snow" },
				})
				L.count("montanas")
			end
		end)
	end

	------------------------------------------------------------------
	-- ARTE v2 (05/11/2026): formas FACETADAS (bloques girados al azar:
	-- con el sol de lado cada cara sale de un tono), grandes y en grupos.
	------------------------------------------------------------------
	local function ang()
		return math.floor(L.rnd() * 360)
	end
	-- Árbol de copa facetada (3 bloques girados). crown = { c1, c2, c3 }.
	function P.facetTree(p, h, crown, trunk)
		if not L.viewClear(p, h * 0.3) then
			return false
		end
		local base = L.groundTop(p)
		local parts = { { n = "Tronco", p = V(p.X, base + h * 0.3, p.Z), s = V(h * 0.12, h * 0.6, h * 0.12), c = trunk or { 132, 88, 78 } } }
		for k = 1, 3 do
			local s = h * (0.64 - k * 0.08)
			table.insert(parts, { n = "Copa", p = V(p.X + (L.rnd() - 0.5) * 1.6, base + h * (0.62 + k * 0.09), p.Z + (L.rnd() - 0.5) * 1.6),
				s = V(s, s * 0.85, s), r = { ang(), ang(), ang() }, c = crown[k] or crown[1] })
		end
		L.model("Arbol", nil, parts)
		L.take(p, h * 0.3)
		L.count("arboles")
		return true
	end
	-- Pino facetado: tronco y tres conos de bloques girados 45°.
	function P.facetPine(p, h, green)
		if not L.viewClear(p, h * 0.22) then
			return false
		end
		local base = L.groundTop(p)
		local g = green or { 92, 168, 132 }
		local parts = { { n = "Tronco", p = V(p.X, base + h * 0.12, p.Z), s = V(h * 0.08, h * 0.24, h * 0.08), c = { 120, 84, 72 } } }
		for k = 0, 2 do
			local w = h * (0.46 - k * 0.12)
			table.insert(parts, { n = "Copa", p = V(p.X, base + h * (0.32 + k * 0.22), p.Z), s = V(w, h * 0.24, w), r = { 0, 45 + k * 15, 0 }, c = mix(g, k * 0.07) })
		end
		L.model("Pino", nil, parts)
		L.take(p, h * 0.2)
		L.count("pinos")
		return true
	end
	-- Roca facetada (2-3 bloques girados).
	function P.facetRock(p, s, color)
		local base = L.groundTop(p)
		local parts = {}
		for k = 1, 2 + math.floor(L.rnd() * 2) do
			local k2 = 1 - (k - 1) * 0.28
			table.insert(parts, { n = "Roca", p = V(p.X + (L.rnd() - 0.5) * s * 0.6, base + s * 0.25 * k2, p.Z + (L.rnd() - 0.5) * s * 0.6),
				s = V(s * 1.3 * k2, s * k2, s * 1.1 * k2), r = { math.floor((L.rnd() - 0.5) * 50), ang(), math.floor((L.rnd() - 0.5) * 50) }, c = mix(color, (k - 1) * 0.06) })
		end
		L.model("Roca", nil, parts)
		L.take(p, s)
		L.count("rocas")
	end
	-- Un arco sobre el camino (el momento de una sección). Se levanta al pasar.
	function P.arch(pos, dir, stone, roof, y)
		local normal = V(-dir.Z, 0, dir.X)
		local half = L.HALF + 3
		local parts = {}
		for _, sgn in ipairs({ -1, 1 }) do
			local q = pos + normal * (sgn * half)
			table.insert(parts, { n = "Pilar", p = V(q.X, y + 6, q.Z), s = V(3, 12, 3), c = stone })
			table.insert(parts, { n = "Capitel", p = V(q.X, y + 12.8, q.Z), s = V(3.8, 1.6, 3.8), c = mix(stone, 0.06, { 0, 0, 0 }) })
		end
		local len = half * 2 + 4
		table.insert(parts, { n = "Dintel", p = V(pos.X, y + 14.2, pos.Z), s = dir.X ~= 0 and V(4, 2, len) or V(len, 2, 4), c = stone })
		table.insert(parts, { n = "Tejado", p = V(pos.X, y + 15.7, pos.Z), s = dir.X ~= 0 and V(4.4, 1, len + 0.8) or V(len + 0.8, 1, 4.4), c = roof })
		L.model("Arco", { Anim = "rise", Area = 70, Spread = 30, Easing = "back" }, parts)
		L.count("arcos")
	end
	-- MESETAS LEJANAS: pocas, grandes, que se funden en el cielo. colorOf(sec)
	-- devuelve { cap, body }.
	function P.farMesas(step, colorOf)
		L.walk(step or 90, 0, L.TOTAL, function(pos, _, t, sec)
			for _, sgn in ipairs({ -1, 1 }) do
				if L.rnd() < 0.75 then
					local p = pos + L.sideAt(t) * (sgn * (140 + L.rnd() * 110)) + L.headAt(t) * ((L.rnd() - 0.5) * 60)
					local w, h = 40 + L.rnd() * 50, 50 + L.rnd() * 70
					if #L.heads > 0 and not L.farFromRoad(p, w / 2 + 60) then
						continue
					end
					local base = L.bandBase(p) - 110
					local col = colorOf(sec)
					local yaw = 45 + math.floor((L.rnd() - 0.5) * 16)
					L.model("Lejana", table.clone(P.MOUNTAIN_RISE), {
						{ n = "Roca", p = V(p.X, base + h / 2, p.Z), s = V(w, h, w * 0.85), r = { 0, yaw, 0 }, c = col.body },
						{ n = "Cesped", p = V(p.X, base + h + 0.8, p.Z), s = V(w + 0.4, 1.6, w * 0.85 + 0.4), r = { 0, yaw, 0 }, c = col.cap },
					})
					L.count("lejanas")
				end
			end
		end)
	end
	------------------------------------------------------------------
	-- ARTE v3 (05/11/2026, tras comparar con Spring, Spring Lullaby, The
	-- Memory, The First...): conos de verdad y copas redondas facetadas.
	------------------------------------------------------------------
	-- Las formas salen de Shapes.luau (las mismas que el editor del juego):
	-- aquí solo se ponen en su sitio, sobre el suelo, y se cuentan.
	local Shapes = L.Shapes
	local function place(name, p, base, parts, anim)
		local list = {}
		for _, q in ipairs(parts) do
			table.insert(list, { n = q.n, shape = q.shape, p = V(p.X, base, p.Z) + q.p, s = q.s, r = q.r, c = q.c, m = q.m })
		end
		local a = anim or L.ambientAnim
		L.model(name, a and table.clone(a) or nil, list)
	end
	P.place = place

	-- PINO de conos (pirámides de cuñas), como los de las referencias.
	function P.conePine(p, h, green)
		if not L.viewClear(p, h * 0.2) then
			return false
		end
		local base = L.groundTop(p)
		if base < L.bandBase(p) - 30 then
			return false
		end
		place("Pino", p, base, Shapes.conePine(h, green, L.rnd))
		L.take(p, h * 0.2)
		L.count("pinos")
		return true
	end
	-- ÁRBOL de copa redonda facetada (una gema), con fruta si se pide.
	-- Grande: las referencias los ponen de 4 a 6 veces el ancho del camino.
	function P.gemTree(p, h, crown, fruit, anim)
		if not L.viewClear(p, h * 0.32) then
			return false
		end
		place("Arbol", p, L.groundTop(p), Shapes.gemTree(h, crown, fruit, L.rnd), anim)
		L.take(p, h * 0.32)
		L.count("arboles")
		return true
	end
	-- PICOS lejanos: montañas de pirámide con la cumbre clara, del color de
	-- la sección mezclado con el cielo. colorOf(sec) = { body, cap }.
	function P.peaks(step, colorOf)
		L.walk(step or 110, 0, L.TOTAL, function(pos, _, t, sec)
			for _, sgn in ipairs({ -1, 1 }) do
				if L.rnd() < 0.7 then
					local p = pos + L.sideAt(t) * (sgn * (170 + L.rnd() * 140)) + L.headAt(t) * ((L.rnd() - 0.5) * 80)
					local w, h = 70 + L.rnd() * 80, 60 + L.rnd() * 90
					-- (con rumbos: lejos de TODO el camino y fuera de la vista; en la herradura
					-- un pico cercano tapaba la curva)
					if #L.heads > 0 and not (L.farFromRoad(p, w / 2 + 110) and L.viewClear(p, w * 0.4)) then
						continue
					end
					local col = colorOf(sec)
					place("Montana", p, L.bandBase(p) - 90, Shapes.peak(w, h, col.body, col.cap, math.floor(L.rnd() * 90)), table.clone(P.MOUNTAIN_RISE))
					L.count("picos")
				end
			end
		end)
	end
	-- CUALQUIER forma de Shapes, apoyada en el suelo, si no tapa la cámara
	-- (radio r). Devuelve si la puso.
	function P.shape(name, p, parts, r, anim)
		if r and not L.viewClear(p, r) then
			return false
		end
		place(name, p, L.groundTop(p), parts, anim)
		L.take(p, r or 1)
		L.count(name)
		return true
	end
	-- CARAVANAS: tres o cuatro camellos en fila que cruzan un llano junto al
	-- camino cuando la línea pasa por cada golpe de `beats` (como los rebaños).
	--[[
		(05/11/2026) Lo mismo con cualquier animal: P.caravans(beats, color,
		make, name, count, gap), make(color) = piezas mirando a +X.
	]]
	function P.caravans(beats, color, make, name, count, gap)
		local n = 0
		for _, fb in ipairs(beats) do
			local pos, dir = L.at(L.beat(fb))
			local sgn = (math.floor(fb) % 4 == 0) and 1 or -1
			for far = 14, 44, 4 do
				local p = L.besideRoad(pos, sgn, far)
				local walkDir = dir * 22
				if p and L.farEnough(p, 8) then
					local h = L.groundTop(p)
					local flat = true
					for k = 0, 4 do
						local q = p - walkDir * (k / 4) - dir * 12
						if math.abs(L.groundTop(q) - h) > 0.01 or not L.clearOfRoad(q.X, q.Z, 3) then
							flat = false
							break
						end
					end
					-- (con otro animal, 06/11/2026: los ciervos de Senda de Escarcha
					-- caminaban en el aire sobre el lago) TODO el recorrido de la
					-- manada, cada 3 studs, sobre un suelo de verdad y llano
					if flat and make then
						local span = 22 + (count or 4) * (gap or 5) + 2
						for d = 0, span, 3 do
							local q = p - dir * d
							if math.abs(L.groundTop(q) - h) > 0.01 or h < L.bandBase(q) - 30 then
								flat = false
								break
							end
						end
					end
					if flat and L.viewClear(p, 5) then
						local yaw = math.deg(math.atan2(-dir.Z, dir.X))
						for k = 0, (count or 4) - 1 do
							local q = p - dir * (k * (gap or 5))
							local parts = (make or Shapes.camel)(color)
							-- girar el camello hacia donde camina
							local ry = math.rad(yaw)
							for _, part in ipairs(parts) do
								local x, z = part.p.X, part.p.Z
								part.p = V(x * math.cos(ry) + z * math.sin(ry), part.p.Y, -x * math.sin(ry) + z * math.cos(ry))
								local r = part.r or { 0, 0, 0 }
								part.r = { r[1], r[2] + yaw, r[3] }
							end
							place(name or "Camello", q, h, parts, { Anim = "slide", From = { -walkDir.X, 0, -walkDir.Z }, At = L.r3(L.beat(fb) - 3), Duration = 12, Easing = "inout" })
							L.count(name or "camellos")
						end
						L.take(p, 10)
						n += 1
						break
					end
				end
			end
		end
		L.counts.caravanas = n
	end

	-- MATAS de hierba y FLORES junto al camino (escala; pocas).
	function P.tuft(p, color)
		place("Mata", p, L.groundTop(p), Shapes.tuft(color))
	end
	function P.flower(p, petal, heart)
		place("Flor", p, L.groundTop(p), Shapes.flower(petal, heart))
	end

	-- Farol de poste con luz cálida (se enciende al pasar).
	function P.lamp(p, y)
		L.model("Farol", nil, {
			{ n = "Poste", p = V(p.X, y + 2.6, p.Z), s = V(0.4, 5.2, 0.4), c = { 96, 72, 64 } },
			{ n = "Tejadillo", p = V(p.X, y + 5.5, p.Z), s = V(1.2, 0.25, 1.2), c = { 96, 72, 64 } },
		})
		L.part({ n = "Luz", p = V(p.X, y + 5, p.Z), s = V(0.8, 0.8, 0.8), c = { 255, 214, 150 }, m = "Neon", a = { Anim = "appear", Area = 40, Spread = 14 } })
		L.count("faroles")
	end

	return P
end

return Props
