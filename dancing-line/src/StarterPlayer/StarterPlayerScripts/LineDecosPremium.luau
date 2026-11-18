--[[
	LineDecosPremium (18/11/2026) — LOS ADORNOS DE PAGO, hechos de nuevo.

	El dueño: "lo que estamos ofreciendo ahorita es terrible ... las alas de
	oro se ven terribles y no vale la pena. Toca que todos nuestros
	productos, sobre todo los de pago con Robux, sean de muy buena calidad,
	buena proporción y que valga la pena".

	Reglas que se siguen aquí (las del juego): vóxel y piezas limpias, sin
	neón ni luces (12/11/2026), metales de verdad (Foil = oro pulido, Metal
	= latón), cristal donde hay gemas, tela (Fabric) en la capa. Lo que los
	distingue de los adornos de notas es la FORMA (siluetas grandes y
	reconocibles, varias capas), el DETALLE (perlas, engastes, filos) y el
	MOVIMIENTO propio (cada uno tiene su animación).

	Medidas: la punta de la línea es un cubo de 2.8 con el centro en el
	origen; arriba es y = 1.4, delante (hacia donde va) es z = -1.4 y la
	cámara mira desde detrás (+z).

	Cada adorno puede traer `animate(rest, t)`: `rest` es la lista de piezas
	{ part, rest = CFrame relativo al adorno } y devuelve, para cada pieza
	que se mueve, su CFrame relativo nuevo (LineLook lo multiplica por el
	sitio del adorno en cada frame). Las piezas que se animan llevan nombre.

	Se carga desde LineLook, después de los 102 adornos (LineDecosExtra), y
	SUSTITUYE alasoro y coronadiamante.
]]

return function(DECOS, vox, piece, pixels, rgb, INK, BRASS, CREAM)
	local FOIL = Enum.Material.Foil
	local METAL = Enum.Material.Metal
	local GLASS = Enum.Material.Glass
	local FABRIC = Enum.Material.Fabric
	local PLASTIC = Enum.Material.SmoothPlastic

	local GOLD = rgb(240, 186, 66)
	local GOLD_PALE = rgb(255, 228, 150)
	local GOLD_DEEP = rgb(200, 132, 36)

	local function named(p, name)
		p.Name = name
		return p
	end

	-- Una barra entre dos puntos (en el espacio del adorno).
	local function bar(m, a, b, thick, color, material)
		local d = b - a
		return piece(m, Vector3.new(thick, thick, d.Magnitude + thick * 0.4), CFrame.lookAt((a + b) / 2, b), color, material)
	end

	-- Un anillo de `n` segmentos (radio r, a la altura y), con su giro `tilt`.
	local function ring(m, n, r, y, size, color, material, tilt, name)
		local out = {}
		for k = 0, n - 1 do
			local a = k * 2 * math.pi / n
			local cf = (tilt or CFrame.new()) * CFrame.new(math.cos(a) * r, y, math.sin(a) * r) * CFrame.Angles(0, -a + math.pi / 2, 0)
			local p = piece(m, size, cf, color, material)
			if name then
				p.Name = name
			end
			table.insert(out, p)
		end
		return out
	end

	-- Un dibujo de cubitos con desplazamiento (filas de arriba a abajo).
	local function grid(m, rows, size, depth, colors, material, ox, oy, oz, name)
		local h, w = #rows, #rows[1]
		for r, row in ipairs(rows) do
			for c = 1, w do
				local ch = string.sub(row, c, c)
				local spec = colors[ch]
				if spec then
					local p = vox(m, ox + (c - (w + 1) / 2) * size, oy + ((h + 1) / 2 - r) * size, oz, size, size, depth, spec[1], spec[2] or material)
					if spec[3] then
						p.Transparency = spec[3]
					end
					if spec[4] then
						p.Reflectance = spec[4]
					end
					if name then
						p.Name = name
					end
				end
			end
		end
	end

	-- Las piezas de `rest` cuyo nombre empieza por `prefix`, en orden.
	local function group(rest, prefix)
		local out = {}
		for _, r in ipairs(rest) do
			if r.part.Name:sub(1, #prefix) == prefix then
				table.insert(out, r)
			end
		end
		return out
	end

	------------------------------------------------------------------
	-- 1. ALAS DE ORO (Pack Premium), rehechas.
	--    Tres filas de plumas como un ala de verdad: cobertoras cortas y
	--    claras arriba, secundarias que cuelgan, y seis primarias largas
	--    que se abren en abanico desde la punta, cada una con la punta más
	--    clara y un cañón de latón. En el hombro, un broche de latón con un
	--    zafiro. Aletean despacio (como antes, por la bisagra) y las
	--    primarias se abren y cierran un poco en cada aleteo.
	------------------------------------------------------------------
	local function feather(wing, hinge, side, rx, ry, z, angle, len, width, color, tipColor, name)
		local base = hinge * CFrame.new(side * rx, ry, z) * CFrame.Angles(0, 0, side * math.rad(angle))
		local blade = piece(wing, Vector3.new(len, width, 0.16), base * CFrame.new(side * len / 2, 0, 0), color, FOIL)
		blade.Reflectance = 0.12
		blade.Name = name
		local tip = piece(wing, Vector3.new(len * 0.28, width * 0.82, 0.18), base * CFrame.new(side * (len - len * 0.14), 0, 0), tipColor, FOIL)
		tip.Reflectance = 0.15
		tip.Name = name
		local quill = piece(wing, Vector3.new(len * 0.86, 0.07, 0.2), base * CFrame.new(side * len * 0.45, 0, 0), GOLD_DEEP, METAL)
		quill.Name = name
	end

	DECOS.alasoro = { float = false, flap = true, build = function(m)
		local S = 0.8
		for _, side in ipairs({ -1, 1 }) do
			local wing = Instance.new("Model")
			wing.Name = side < 0 and "LeftWing" or "RightWing"
			local hinge = CFrame.new(side * 1.45, 0.9, 0.5) * CFrame.Angles(0, side * math.rad(-14), side * math.rad(18))
			-- el hueso del ala, de latón
			piece(wing, Vector3.new(3.5 * S, 0.4, 0.34), hinge * CFrame.new(side * 1.7 * S, 0.42 * S, 0) * CFrame.Angles(0, 0, side * math.rad(10)), GOLD_DEEP, METAL)
			-- secundarias: seis plumas anchas que cuelgan del brazo y se solapan
			for i = 0, 5 do
				local rx = (0.2 + i * 0.34) * S
				feather(wing, hinge, side, rx, (0.25 + i * 0.07) * S, -0.06 - (i % 2) * 0.04, -(97 - i * 2), (1.75 + i * 0.06) * S, 0.62 * S, GOLD, GOLD_PALE, "WingS")
			end
			-- primarias: ocho repartidas por la "mano" (no desde un punto), cada
			-- vez más largas y más abiertas hacia fuera: el borde de atrás hace
			-- la curva de un ala de verdad
			for i = 0, 7 do
				local f = i / 7
				local rx = (2.0 + f * 1.45) * S
				local ry = (0.62 + f * 0.5) * S
				local angle = -84 + f * 70
				local len = (2.0 + f * 1.15) * S
				feather(wing, hinge, side, rx, ry, 0.08 - (i % 2) * 0.05, angle, len, 0.64 * S, GOLD_DEEP, GOLD_PALE, "WingP")
			end
			-- cobertoras: una fila clara sobre el brazo, delante para la cámara
			for i = 0, 8 do
				local rx = (0.15 + i * 0.38) * S
				feather(wing, hinge, side, rx, (0.55 + i * 0.07) * S, 0.16, -76 + i * 3, 1.05 * S, 0.56 * S, GOLD_PALE, rgb(255, 244, 200), "WingC")
			end
			for i = 0, 7 do
				local rx = (0.1 + i * 0.42) * S
				local p = piece(wing, Vector3.new(0.5 * S, 0.42 * S, 0.24), hinge * CFrame.new(side * rx, (0.62 + i * 0.075) * S, 0.24) * CFrame.Angles(0, 0, side * math.rad(10 - 45)), rgb(255, 244, 200), FOIL)
				p.Reflectance = 0.15
			end
			-- el broche del hombro
			piece(wing, Vector3.new(0.62, 0.62, 0.22), hinge * CFrame.new(side * 0.15, 0.3, 0.24) * CFrame.Angles(0, 0, math.rad(45)), GOLD, FOIL)
			local gem = piece(wing, Vector3.new(0.34, 0.34, 0.26), hinge * CFrame.new(side * 0.15, 0.3, 0.3) * CFrame.Angles(0, 0, math.rad(45)), rgb(70, 120, 255), GLASS)
			gem.Reflectance = 0.25
			wing.Parent = m
		end
	end }

	------------------------------------------------------------------
	-- 2. CORONA DE DIAMANTE (Pack Premium), rehecha.
	--    Una corona de verdad: aro redondo de oro con filo de latón arriba
	--    y abajo, ocho gemas engastadas (rubí, zafiro, esmeralda), gorro de
	--    terciopelo granate, ocho puntas (las altas con perla), cuatro arcos
	--    que suben al orbe y la cruz, y encima un DIAMANTE de cristal que
	--    gira y flota.
	------------------------------------------------------------------
	DECOS.coronadiamante = { float = false, build = function(m)
		local y0, R = 1.78, 1.28
		-- terciopelo (debajo de todo)
		local velvet = rgb(128, 18, 38)
		for i, s in ipairs({ { 2.3, 0.5, 2.05 }, { 1.95, 0.4, 2.45 }, { 1.45, 0.34, 2.78 }, { 0.8, 0.26, 3.02 } }) do
			piece(m, Vector3.new(s[1], s[2], s[1]), CFrame.new(0, s[3], 0) * CFrame.Angles(0, math.rad(i % 2 == 0 and 45 or 0), 0), velvet, FABRIC)
		end
		-- el aro y sus filos
		ring(m, 16, R, y0, Vector3.new(0.56, 0.62, 0.22), GOLD, FOIL)
		ring(m, 16, R + 0.05, y0 - 0.33, Vector3.new(0.58, 0.12, 0.28), GOLD_DEEP, METAL)
		ring(m, 16, R + 0.05, y0 + 0.33, Vector3.new(0.58, 0.12, 0.28), GOLD_DEEP, METAL)
		-- gemas engastadas
		local gems = { rgb(214, 30, 64), rgb(60, 110, 255), rgb(30, 186, 112), rgb(60, 110, 255) }
		for k = 0, 7 do
			local a = (k + 0.5) * math.pi / 4
			local cf = CFrame.new(math.cos(a) * (R + 0.14), y0, math.sin(a) * (R + 0.14)) * CFrame.Angles(0, -a + math.pi / 2, 0)
			piece(m, Vector3.new(0.36, 0.36, 0.1), cf * CFrame.Angles(0, 0, math.rad(45)), GOLD_DEEP, METAL)
			local g = piece(m, Vector3.new(0.24, 0.24, 0.16), cf * CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.rad(45)), gems[k % 4 + 1], GLASS)
			g.Reflectance = 0.3
		end
		-- las puntas
		for k = 0, 7 do
			local a = k * math.pi / 4
			local x, z = math.cos(a) * R, math.sin(a) * R
			if k % 2 == 0 then
				piece(m, Vector3.new(0.3, 0.78, 0.3), CFrame.new(x, y0 + 0.66, z) * CFrame.Angles(0, -a, 0), GOLD, FOIL)
				piece(m, Vector3.new(0.44, 0.16, 0.44), CFrame.new(x, y0 + 1.08, z) * CFrame.Angles(0, -a + math.pi / 4, 0), GOLD_DEEP, METAL)
				local pearl = piece(m, Vector3.new(0.38, 0.38, 0.38), CFrame.new(x, y0 + 1.32, z), rgb(250, 244, 236), PLASTIC, Enum.PartType.Ball)
				pearl.Reflectance = 0.25
			else
				piece(m, Vector3.new(0.3, 0.42, 0.26), CFrame.new(x, y0 + 0.5, z) * CFrame.Angles(0, -a, 0), GOLD, FOIL)
				piece(m, Vector3.new(0.22, 0.22, 0.22), CFrame.new(x, y0 + 0.82, z) * CFrame.Angles(0, -a, math.rad(45)), GOLD_PALE, FOIL)
			end
		end
		-- los cuatro arcos al orbe
		local top = Vector3.new(0, y0 + 1.75, 0)
		for k = 0, 3 do
			local a = k * math.pi / 2
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			local prev = dir * R + Vector3.new(0, y0 + 1.15, 0)
			for s = 1, 4 do
				local f = s / 4
				local p = dir * (R * math.cos(f * math.pi / 2)) + Vector3.new(0, y0 + 1.15 + 0.6 * math.sin(f * math.pi / 2), 0)
				bar(m, prev, p, 0.2, GOLD, FOIL)
				prev = p
			end
		end
		piece(m, Vector3.new(0.56, 0.56, 0.56), CFrame.new(top), GOLD, FOIL, Enum.PartType.Ball)
		piece(m, Vector3.new(0.16, 0.66, 0.16), CFrame.new(top + Vector3.new(0, 0.55, 0)), GOLD_PALE, FOIL)
		piece(m, Vector3.new(0.46, 0.16, 0.16), CFrame.new(top + Vector3.new(0, 0.62, 0)), GOLD_PALE, FOIL)
		-- el diamante que flota encima (talla brillante: corona y pabellón)
		local cy = top.Y + 1.45
		local ice = rgb(190, 238, 255)
		local layers = { { 0.55, 0.16, 0.3 }, { 1.05, 0.18, 0.12 }, { 1.25, 0.14, 0 }, { 1.0, 0.18, -0.16 }, { 0.68, 0.2, -0.34 }, { 0.34, 0.2, -0.52 } }
		for i, l in ipairs(layers) do
			local p = piece(m, Vector3.new(l[1], l[2], l[1]), CFrame.new(0, cy + l[3], 0) * CFrame.Angles(0, math.rad(i % 2 == 0 and 22.5 or 67.5), 0), ice, GLASS)
			p.Transparency = 0.12
			p.Reflectance = 0.35
			p.Name = "Diamond"
		end
	end,
	animate = function(rest, t)
		local out = {}
		local spin = CFrame.new(0, math.sin(t * 2.2) * 0.14, 0) * CFrame.Angles(0, t * 1.4, 0)
		for _, r in ipairs(rest) do
			if r.part.Name == "Diamond" then
				out[r.part] = spin * r.rest
			end
		end
		return out
	end }

	------------------------------------------------------------------
	-- 3. AURA DORADA (pase propio). Tres anillos de oro que orbitan la
	--    punta, cada uno con su inclinación y su velocidad, y motas de oro
	--    que suben en espiral alrededor y se desvanecen arriba.
	------------------------------------------------------------------
	local AURA_TILTS = {
		A = { CFrame.Angles(math.rad(22), 0, math.rad(8)), 0.9 },
		B = { CFrame.Angles(math.rad(-30), 0, math.rad(-24)), -1.25 },
		C = { CFrame.new(0, -0.9, 0), 0.55 },
	}
	DECOS.auradorada = { float = false, build = function(m)
		for key, spec in pairs(AURA_TILTS) do
			local r = key == "C" and 2.5 or 2.3
			local parts = ring(m, 26, r, 0, Vector3.new(0.6, 0.24, 0.24), key == "B" and GOLD_PALE or GOLD, FOIL, spec[1], "Aura" .. key)
			for i, p in ipairs(parts) do
				if i % 9 == 0 then
					p.Size = Vector3.new(0.34, 0.4, 0.4) -- un nudo de latón cada tanto: se ve girar
					p.Color = GOLD_DEEP
					p.Material = METAL
				end
				p.Reflectance = 0.15
			end
			-- una gema en cada anillo, que da la vuelta con él
			local gem = piece(m, Vector3.new(0.3, 0.3, 0.3), spec[1] * CFrame.new(r, 0, 0) * CFrame.Angles(math.rad(45), 0, math.rad(45)), rgb(255, 214, 120), GLASS)
			gem.Reflectance = 0.3
			gem.Name = "Aura" .. key
		end
		for i = 1, 14 do
			named(vox(m, 0, 0, 0, 0.32, 0.32, 0.32, i % 3 == 0 and GOLD_PALE or GOLD, FOIL), "Mote" .. i)
		end
	end,
	animate = function(rest, t)
		local out = {}
		for _, r in ipairs(rest) do
			local name = r.part.Name
			local key = name:match("^Aura(%u)$")
			if key then
				local spec = AURA_TILTS[key]
				out[r.part] = spec[1] * CFrame.Angles(0, t * spec[2], 0) * spec[1]:Inverse() * r.rest
			else
				local i = tonumber(name:match("^Mote(%d+)$"))
				if i then
					local f = (t * 0.35 + i / 14) % 1
					local a = t * 1.3 + i * 2.4
					local rad = 1.9 + math.sin(i) * 0.25
					out[r.part] = CFrame.new(math.cos(a) * rad, -1.4 + f * 3.6, math.sin(a) * rad) * CFrame.Angles(t * 2 + i, t * 3, 0)
					r.part.Transparency = math.clamp((f - 0.65) / 0.35, 0, 1)
				end
			end
		end
		return out
	end }

	------------------------------------------------------------------
	-- 4. HALO DE LUZ (pase propio). Un halo grueso de oro pulido con
	--    una corona interior de cuentas de cristal y cuatro destellos de
	--    cuatro puntas que giran a su alrededor. Flota y se mece.
	------------------------------------------------------------------
	DECOS.haloluz = { spin = 0.7, float = true, build = function(m)
		local tilt = CFrame.Angles(math.rad(12), 0, 0)
		for _, p in ipairs(ring(m, 22, 1.3, -0.25, Vector3.new(0.42, 0.3, 0.34), GOLD, FOIL, tilt)) do
			p.Reflectance = 0.2
		end
		ring(m, 22, 1.3, -0.05, Vector3.new(0.4, 0.08, 0.2), GOLD_PALE, FOIL, tilt)
		for i, p in ipairs(ring(m, 12, 0.98, -0.25, Vector3.new(0.2, 0.2, 0.2), rgb(236, 248, 255), GLASS, tilt, "Bead")) do
			p.Reflectance = 0.4
			p.Name = "Bead" .. i
		end
		for i = 1, 4 do
			local a = i * math.pi / 2
			local c = tilt * CFrame.new(math.cos(a) * 1.75, -0.25, math.sin(a) * 1.75)
			named(piece(m, Vector3.new(0.12, 0.62, 0.12), c, CREAM, PLASTIC), "Ray" .. i)
			named(piece(m, Vector3.new(0.62, 0.12, 0.12), c, CREAM, PLASTIC), "Ray" .. i)
			named(piece(m, Vector3.new(0.2, 0.2, 0.2), c * CFrame.Angles(0, 0, math.rad(45)), GOLD_PALE, FOIL), "Ray" .. i)
		end
	end,
	animate = function(rest, t)
		local out = {}
		local sway = CFrame.Angles(math.sin(t * 1.3) * 0.08, 0, math.cos(t * 1.1) * 0.08)
		for _, r in ipairs(rest) do
			local name = r.part.Name
			local b = tonumber(name:match("^Bead(%d+)$"))
			local ray = tonumber(name:match("^Ray(%d)$"))
			if b then
				-- las cuentas brillan por turnos
				r.part.Transparency = 0.1 + 0.45 * (0.5 + 0.5 * math.sin(t * 4 + b * 0.9))
				out[r.part] = sway * r.rest
			elseif ray then
				-- los destellos dan la vuelta al halo y giran sobre sí mismos
				local p = r.rest.Position
				out[r.part] = sway * CFrame.Angles(0, -t * 0.9, 0) * CFrame.new(p) * CFrame.Angles(0, 0, t * 2 + ray) * (r.rest - p)
			else
				out[r.part] = sway * r.rest
			end
		end
		return out
	end }

	------------------------------------------------------------------
	-- 5. CAPA REAL (pase propio). Terciopelo granate que cae por detrás de
	--    la punta y ondea al correr, con ribete de oro, cuello de armiño
	--    (blanco con sus motas negras) y un broche de oro con un rubí.
	------------------------------------------------------------------
	local CAPE_ROWS, CAPE_COLS = 6, 6
	DECOS.capareal = { float = false, build = function(m)
		local velvet, velvetDark = rgb(150, 20, 42), rgb(112, 12, 32)
		for r = 0, CAPE_ROWS - 1 do
			-- cae por detrás de la punta y se abre un poco hacia atrás
			local y = 1.15 - r * 0.46
			local z = 1.55 + r * 0.2
			local width = 3.0 + r * 0.24
			local w = width / CAPE_COLS
			for c = 0, CAPE_COLS - 1 do
				local x = (c - (CAPE_COLS - 1) / 2) * w
				local name = string.format("Cape%d_%d", r, c)
				local base = CFrame.new(x, y, z) * CFrame.Angles(math.rad(-22), 0, 0)
				-- terciopelo liso (cada fila un pelo más oscura: el pliegue)
				local p = piece(m, Vector3.new(w + 0.03, 0.5, 0.16), base, r % 2 == 0 and velvet or velvetDark, FABRIC)
				p.Name = name
				-- ribete fino de oro por los lados y por abajo
				if c == 0 or c == CAPE_COLS - 1 then
					local side = c == 0 and -1 or 1
					local t = piece(m, Vector3.new(0.14, 0.52, 0.2), base * CFrame.new(side * (w / 2 + 0.05), 0, 0), GOLD, FOIL)
					t.Name = name
				end
				if r == CAPE_ROWS - 1 then
					local t = piece(m, Vector3.new(w + 0.05, 0.14, 0.2), base * CFrame.new(0, -0.3, 0), GOLD, FOIL)
					t.Name = name
				end
			end
		end
		-- cuello de armiño (blanco y crema, sin motas)
		for k = 0, 8 do
			local a = math.pi * (k / 8)
			local x, z = math.cos(a) * 1.62, math.sin(a) * 1.2 + 0.25
			vox(m, x, 1.32, z, 0.5, 0.42, 0.5, k % 2 == 0 and rgb(248, 245, 238) or rgb(232, 224, 210), FABRIC)
		end
		-- el broche delante
		piece(m, Vector3.new(0.7, 0.7, 0.16), CFrame.new(0, 1.05, -1.5) * CFrame.Angles(0, 0, math.rad(45)), GOLD, FOIL)
		local ruby = piece(m, Vector3.new(0.38, 0.38, 0.2), CFrame.new(0, 1.05, -1.56) * CFrame.Angles(0, 0, math.rad(45)), rgb(214, 30, 64), GLASS)
		ruby.Reflectance = 0.3
		-- cordón de oro de los hombros al broche
		bar(m, Vector3.new(-1.5, 1.25, -0.2), Vector3.new(-0.3, 1.05, -1.48), 0.1, GOLD_PALE, FOIL)
		bar(m, Vector3.new(1.5, 1.25, -0.2), Vector3.new(0.3, 1.05, -1.48), 0.1, GOLD_PALE, FOIL)
	end,
	animate = function(rest, t)
		local out = {}
		for _, r in ipairs(rest) do
			local row, col = r.part.Name:match("^Cape(%d)_(%d)$")
			if row then
				row, col = tonumber(row), tonumber(col)
				local k = row / (CAPE_ROWS - 1)
				local wave = math.sin(t * 7 - row * 0.9 + col * 0.55) * 0.22 * k
				local lift = math.sin(t * 3.1 + col * 0.4) * 0.08 * k
				out[r.part] = CFrame.new(0, lift, wave) * r.rest * CFrame.Angles(wave * 0.6, 0, 0)
			end
		end
		return out
	end }

	------------------------------------------------------------------
	-- 6. GAFAS ESTRELLA (pase propio). Dos estrellas de cinco puntas con
	--    montura de oro pulido y cristal ahumado, puente y patillas de oro;
	--    un destello blanco cruza los cristales cada poco.
	------------------------------------------------------------------
	local STAR = {
		".....o.....",
		"....olo....",
		"....olo....",
		"ooooolooooo",
		".ollllllao.",
		"..olllllo..",
		"...olllo...",
		"..olo.olo..",
		".olo...olo.",
		".oo.....oo.",
	}
	DECOS.gafasestrella = { float = false, build = function(m)
		local colors = {
			o = { GOLD, FOIL, nil, 0.2 },
			l = { rgb(26, 16, 40), PLASTIC, nil, 0 }, -- cristal ahumado (opaco: sobre la línea se leía gris)
			a = { rgb(96, 70, 150), PLASTIC, nil, 0 },
			d = { rgb(26, 16, 40), PLASTIC, nil, 0 },
		}
		for _, side in ipairs({ -1, 1 }) do
			grid(m, STAR, 0.15, 0.14, colors, FOIL, side * 0.74, 0.32, -1.5)
			named(vox(m, side * 0.74 - 0.18, 0.32, -1.6, 0.1, 0.42, 0.04, rgb(255, 255, 255), PLASTIC), "Glint")
		end
		vox(m, 0, 0.42, -1.5, 0.3, 0.1, 0.12, GOLD, FOIL)
		for _, side in ipairs({ -1, 1 }) do
			vox(m, side * 1.45, 0.38, -0.55, 0.1, 0.12, 1.9, GOLD_DEEP, METAL)
			vox(m, side * 1.42, 0.38, -1.45, 0.14, 0.14, 0.18, GOLD, FOIL)
		end
	end,
	animate = function(rest, t)
		local out = {}
		local f = (t % 3) / 0.6 -- cruza en 0,6 s y descansa
		for _, r in ipairs(rest) do
			if r.part.Name == "Glint" then
				if f <= 1 then
					r.part.Transparency = 0.1
					out[r.part] = r.rest * CFrame.new(0.36 * f, 0, 0) * CFrame.Angles(0, 0, math.rad(-30))
				else
					r.part.Transparency = 1
					out[r.part] = r.rest
				end
			end
		end
		return out
	end }

	------------------------------------------------------------------
	-- 7. ESTELA DE NOTAS (pase propio). Seis notas de oro, crema y rosa
	--    que giran alrededor de la punta en una órbita inclinada, suben y
	--    bajan a su ritmo y se quedan un poco atrás, como si la línea fuera
	--    dejando su canción.
	------------------------------------------------------------------
	local NOTE = {
		"..##",
		"..#.",
		"..#.",
		"###.",
		"###.",
	}
	local DOUBLE = {
		"..####",
		"..#..#",
		"..#..#",
		"###.##",
		"###.##",
	}
	local NOTES = 6
	DECOS.estelanotas = { float = false, build = function(m)
		local tones = { GOLD, CREAM, rgb(236, 128, 160), GOLD_PALE, rgb(196, 160, 236), GOLD }
		for i = 1, NOTES do
			grid(m, i % 2 == 0 and DOUBLE or NOTE, 0.24, 0.2, { ["#"] = { tones[i], FOIL, nil, 0.15 } }, FOIL, 0, 0, 0, "Note" .. i)
		end
	end,
	animate = function(rest, t)
		local out = {}
		local orbit = CFrame.Angles(math.rad(18), 0, math.rad(-10))
		for _, r in ipairs(rest) do
			local i = tonumber(r.part.Name:match("^Note(%d)$"))
			if i then
				local a = t * 1.5 + i * (2 * math.pi / NOTES)
				local bob = math.sin(t * 3 + i * 1.3) * 0.3
				local center = orbit * CFrame.new(math.cos(a) * 3.0, 1.0 + bob, math.sin(a) * 2.6 + 0.6)
				out[r.part] = CFrame.new(center.Position) * CFrame.Angles(0, -a, math.sin(t * 4 + i) * 0.25) * r.rest
			end
		end
		return out
	end }
end
