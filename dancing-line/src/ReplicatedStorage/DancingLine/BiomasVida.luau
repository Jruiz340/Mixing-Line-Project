--[[
	BiomasVida (21/11/2026): LO NUEVO DE LAS 8 ZONAS DE LOS ANIMALES.

	El dueño: "estudiar y mejorar todas las zonas de los biomas, darle más
	vida, mejor distribución, que los animales no estén escondidos o
	atraviesen cosas. Todo con sus partículas y efectos de su bioma. Tienes
	total libertad, crear estructuras, túneles, etc. La idea es que cada
	bioma se sienta vivo y completo, sin texturas bugueadas o que parpadean,
	sin saturar una sola zona con todo, bien distribuido".

	Lo que se vio con Play (21/11): en todas las zonas el CENTRO estaba casi
	vacío (todo pegado a los bordes y al bosque del fondo). Aquí se añaden,
	en los huecos del centro y de los lados, escenas pensadas para cada zona
	(una cosa por sitio, repartidas, sin pisar caminos, agua ni lo que ya
	había), con un TÚNEL o paso cubierto en varias:

	  granja    huerto de frutales con valla, colmenas, campo de girasoles con
	            su espantapájaros, molino de viento, pozo y carro de heno
	  otono     TRONCO HUECO gigante (se cruza por dentro), corro de setas,
	            ruinas de piedra con hiedra, árbol con columpio, montones de
	            hojas y bosquecillos en el centro
	  bambu     TÚNEL DE BAMBÚ, puerta de luna, casa de té, bonsáis en peana,
	            faroles de piedra, cerezos y pasaderas
	  selva     ÁRBOLES DE SELVA (tronco con raíces, copa en pisos, lianas) en
	            vez de solo palmeras secas, ARCO DE RAÍCES, cabezas de piedra,
	            columnas caídas, helechos y hojas gigantes
	  oeste     calle del pueblo con BANCO, HOTEL y SHERIFF, barriles, cajas y
	            barandillas para caballos, MINA en una meseta con sus raíles y
	            vagoneta, arcos y pilares de roca
	  desierto  RUINAS de columnas, obelisco, BAZAR de toldos con alfombras y
	            vasijas, CAÑÓN con arco de roca, esqueleto en la arena, dunas
	  sabana    termiteros, roquedal, MIRADOR de safari en zancos, matas de
	            pasto alto y espigas
	  invierno  CUEVA DE HIELO (se cruza), cabaña con chimenea que humea, leña y
	            trineo, cascada helada, cristales de hielo y muñecos de nieve

	Lo que se mueve (hojas, pétalos, nieve, polvo...) va en el cliente
	(AmbienteZonas). Los animales no pisan nada de esto: lo marca el mapa de
	Lobby.mapaObstaculos.

	H: las herramientas del constructor del lobby (kit, bdecor, free...).
]]
local BV = {}
-- (22/11/2026) zona -> nombre de escena -> dónde (lo llena construir)
BV.SITIOS = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local V = Vector3.new
local M = Enum.Material

--[[
	El contexto de una zona: buscar un sitio libre cerca de (grados, radio)
	con un hueco `radio` (en espiral, sin salirse de la zona, sin pisar lo
	apartado), y apartarlo.
]]
local function contexto(group, b, rng, taken, H, Lobby)
	local C = { g = group, b = b, rng = rng, taken = taken, H = H }
	local ring = Lobby.BIOME_RING
	function C.sitio(deg, r, radio, gap)
		gap = gap or 2
		local base = H.bp(b, deg, r)
		for paso = 0, 14 do
			local n = paso == 0 and 1 or 14
			for i = 0, n - 1 do
				local a = (i / n) * math.pi * 2 + paso * 0.7
				local p = base + V(math.cos(a), 0, math.sin(a)) * (paso * 3.5)
				local d = (p - Lobby.ORIGIN) * V(1, 0, 1)
				local rr = d.Magnitude
				local off = (math.deg(math.atan2(d.Z, d.X)) - b.angle + 540) % 360 - 180
				local margenDeg = 22.5 - math.deg((radio + 9) / rr)
				if rr > ring.inner + radio + 6 and rr < ring.outer - 14 - radio and math.abs(off) < margenDeg and H.free(taken, p, radio + gap) then
					table.insert(taken, { p, radio })
					return V(p.X, Lobby.BIOME_Y, p.Z)
				end
			end
		end
		return nil
	end
	-- un kit (marco) en p: z hacia `hacia` (un punto) o hacia el parque
	function C.kit(p, hacia, giro)
		local t = hacia and H.flatV(hacia - p) or H.flatV(Lobby.ORIGIN - p)
		t = t.Magnitude > 0.01 and t.Unit or V(0, 0, 1)
		if giro then
			t = (CFrame.Angles(0, giro, 0) * CFrame.new(t)).Position
		end
		return H.kit(group, p, t)
	end
	-- la tangente de la zona en p (para lo que va "de lado")
	function C.tangente(p)
		local d = H.flatV(p - Lobby.ORIGIN).Unit
		return V(-d.Z, 0, d.X)
	end
	function C.d(id, cf, opts)
		return H.bdecor(id, group, cf, opts)
	end
	-- un modelo con nombre para agrupar una escena
	function C.modelo(nombre)
		local m = Instance.new("Model")
		m.Name = nombre
		m.Parent = group
		return m
	end
	return C
end

-- Un trozo con el kit de un modelo propio (para que cada escena sea un Model).
local function kitEn(H, modelo, k)
	return H.kit(modelo, k.frame.Position, k.toward)
end

-- Una luz cálida dentro de una pieza.
local function luz(part, color, rango, brillo)
	local l = Instance.new("PointLight")
	l.Color = color or rgb(255, 214, 150)
	l.Range = rango or 12
	l.Brightness = brillo or 0.8
	l.Shadows = false
	l.Parent = part
	return l
end

-- Humo que sube (chimeneas, hogueras).
local function humo(part, color, rate)
	local e = Instance.new("ParticleEmitter")
	e.Name = "Humo"
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Color = ColorSequence.new(color or rgb(206, 202, 198))
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 4.5) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(4, 6)
	e.Rate = rate or 3
	e.Speed = NumberRange.new(2, 3.5)
	e.SpreadAngle = Vector2.new(10, 10)
	e.Acceleration = V(1.2, 0.4, 0.5)
	e.RotSpeed = NumberRange.new(-20, 20)
	e.Rotation = NumberRange.new(0, 360)
	e.LightInfluence = 1
	e.EmissionDirection = Enum.NormalId.Top
	e.Parent = part
	return e
end

-- Abejas: puntitos que zumban alrededor de una pieza.
local function abejas(part)
	local e = Instance.new("ParticleEmitter")
	e.Name = "Abejas"
	e.Texture = "rbxassetid://119505268050449"
	e.Color = ColorSequence.new(rgb(236, 196, 70))
	e.Size = NumberSequence.new(0.18)
	e.Lifetime = NumberRange.new(1.5, 2.5)
	e.Rate = 6
	e.Speed = NumberRange.new(1, 2.5)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Drag = 1.5
	e.LockedToPart = true
	e.Parent = part
	return e
end

-- Destellos suaves (setas mágicas, cristales).
local function destellos(part, color)
	local e = Instance.new("ParticleEmitter")
	e.Name = "Destellos"
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(color)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
	e.Lifetime = NumberRange.new(1.5, 2.5)
	e.Rate = 4
	e.Speed = NumberRange.new(0.3, 1)
	e.SpreadAngle = Vector2.new(180, 180)
	e.LightEmission = 0.7
	e.Parent = part
	return e
end

----------------------------------------------------------------------
-- Piezas que se repiten
----------------------------------------------------------------------

-- UN ÁRBOL DE SELVA: tronco alto con raíces de contrafuerte, copa en tres
-- pisos de verdes oscuros y lianas que cuelgan. Lo usa también Lobby (en
-- lugar de solo palmeras).
function BV.arbolSelva(H, group, p, h, rng)
	local m = Instance.new("Model")
	m.Name = "ArbolSelva"
	m.Parent = group
	local k = H.kit(m, p, V(1, 0, 0))
	local bark = rgb(104, 84, 64):Lerp(rgb(86, 76, 60), rng:NextNumber())
	local w = 1.6 + h * 0.04
	local giro = rng:NextNumber(0, math.pi)
	local trunk = k.box("SelvaTronco", V(w, h, w), 0, h / 2, 0, bark, M.Wood, true)
	trunk.CFrame = k.at(0, h / 2, 0) * CFrame.Angles(0, giro, 0)
	-- raíces: cuñas que abrazan el pie
	for i = 0, 3 do
		local a = giro + i * math.pi / 2
		local r = k.box("SelvaRaiz", V(0.7, h * 0.18, w * 1.3), 0, 0, 0, bark:Lerp(rgb(0, 0, 0), 0.12), M.Wood, true)
		r.CFrame = k.at(0, 0, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, h * 0.07, w * 0.75) * CFrame.Angles(math.rad(28), 0, 0)
	end
	-- la copa: tres pisos anchos y planos, cada uno girado
	local verdes = { rgb(56, 92, 54), rgb(66, 104, 58), rgb(74, 112, 62) }
	for i = 0, 2 do
		local s = h * (0.62 - i * 0.15)
		local y = h * (0.82 + i * 0.12)
		local c = verdes[i + 1]:Lerp(rgb(60, 84, 50), rng:NextNumber(0, 0.4))
		local piso = k.box("SelvaCopa", V(s, h * 0.1 + 0.6, s * 0.86), 0, y, 0, c, M.Grass)
		piso.CFrame = k.at(rng:NextNumber(-0.6, 0.6), y, rng:NextNumber(-0.6, 0.6)) * CFrame.Angles(0, giro + i * 0.6, 0)
	end
	-- lianas que cuelgan del piso de abajo
	for _ = 1, rng:NextInteger(3, 5) do
		local a, d = rng:NextNumber(0, math.pi * 2), h * rng:NextNumber(0.2, 0.42)
		local l = rng:NextNumber(h * 0.25, h * 0.5)
		k.box("SelvaLiana", V(0.25, l, 0.25), math.cos(a) * d, h * 0.78 - l / 2, math.sin(a) * d, rgb(70, 104, 56), M.Grass)
	end
	return m
end

-- Una hoja gigante de la selva: tres láminas inclinadas.
local function hojaGigante(H, group, p, rng)
	local m = Instance.new("Model")
	m.Name = "HojaGigante"
	m.Parent = group
	local k = H.kit(m, p, V(1, 0, 0))
	local verde = rgb(70, 116, 62):Lerp(rgb(58, 98, 56), rng:NextNumber())
	for i = 0, 2 do
		local a = i * 2.1 + rng:NextNumber(-0.4, 0.4)
		local l = rng:NextNumber(3.5, 5)
		local hoja = k.box("HojaGigante", V(l * 0.5, 0.15, l), 0, 0, 0, verde, M.Grass)
		hoja.CFrame = k.at(0, 0.4, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, l * 0.22, l * 0.42) * CFrame.Angles(math.rad(-30), 0, 0)
		k.box("HojaNervio", V(0.12, 0.2, l * 0.9), 0, 0, 0, verde:Lerp(rgb(200, 210, 150), 0.25), M.Grass).CFrame = hoja.CFrame * CFrame.new(0, 0.08, 0)
	end
end

-- Cristales de hielo: bloques azulados e inclinados sobre un montón de nieve
-- (los de Decor salían rosas y morados).
local function cristalesHielo(H, group, p, rng, escala)
	local m = Instance.new("Model")
	m.Name = "CristalesHielo"
	m.Parent = group
	local k = H.kit(m, p, V(1, 0, 0))
	local e = escala or 1
	k.box("CristalNieve", V(3.4, 0.7, 3) * e, 0, 0.2 * e, 0, rgb(232, 236, 242), M.Snow, true)
	for i = 1, 5 do
		local a = i / 5 * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
		local h = rng:NextNumber(1.6, 3.4) * e
		local c = k.box("Cristal", V(0.7 + i * 0.03, h, 0.7) * V(e, 1, e), 0, 0, 0, rgb(170, 210, 232):Lerp(rgb(214, 236, 246), rng:NextNumber()), M.Ice, true)
		c.Transparency = 0.18
		c.CFrame = k.at(math.cos(a) * 0.8 * e, 0, math.sin(a) * 0.8 * e) * CFrame.Angles(0, a, 0) * CFrame.Angles(math.rad(rng:NextNumber(8, 26)), 0, 0) * CFrame.new(0, h / 2, 0)
	end
	return m
end
BV.cristalesHielo = cristalesHielo

----------------------------------------------------------------------
-- LAS ESCENAS DE CADA ZONA
----------------------------------------------------------------------
local E = {}

function E.granja(C, Lobby)
	local H, rng = C.H, C.rng
	-- EL HUERTO DE FRUTALES: 3 x 3 árboles con fruta, valla alrededor
	do
		local p = C.sitio(-14, 318, 15)
		if p then
			local k = C.kit(p)
			for ix = -1, 1 do
				for iz = -1, 1 do
					C.d("roble_frutal", k.at(ix * 9 + rng:NextNumber(-0.8, 0.8), 0, iz * 9 + rng:NextNumber(-0.8, 0.8)), { scale = rng:NextNumber(1.2, 1.45), palette = "bosque", detail = 1 })
				end
			end
			-- la valla (con entrada hacia el parque) y unas cestas de fruta
			local m = C.modelo("HuertoValla")
			local vk = kitEn(H, m, k)
			local wood = rgb(124, 92, 64)
			for _, lado in ipairs({ { 14, 0, 0.4, 28 }, { -14, 0, 0.4, 28 }, { 0, -14, 28, 0.4 } }) do
				vk.box("ValleHuerto", V(lado[3], 0.3, lado[4]), lado[1], 1.6, lado[2], wood, M.Wood, false)
				vk.box("ValleHuerto", V(lado[3], 0.3, lado[4]), lado[1], 0.8, lado[2], wood, M.Wood, false)
			end
			for _, x in ipairs({ -14, -9, -4, 4, 9, 14 }) do
				vk.box("PosteHuerto", V(0.45, 2.2, 0.45), x, 1.1, 14, wood:Lerp(rgb(0, 0, 0), 0.15), M.Wood, true)
				vk.box("ValleHuerto", V(0.4, 0.3, 0.4), x, 1.6, 14, wood, M.Wood)
			end
			for _, x in ipairs({ -14, 14 }) do
				for z = -14, 9, 5.75 do
					vk.box("PosteHuerto", V(0.45, 2.2, 0.45), x, 1.1, z, wood:Lerp(rgb(0, 0, 0), 0.15), M.Wood, true)
				end
			end
			vk.box("ValleHuerto", V(10, 0.3, 0.4), -9, 1.6, 14, wood, M.Wood)
			vk.box("ValleHuerto", V(10, 0.3, 0.4), 9, 1.6, 14, wood, M.Wood)
			for _, c in ipairs({ { -4.5, 4.5, rgb(186, 70, 56) }, { 4.5, -4.5, rgb(214, 170, 70) } }) do
				vk.box("Cesta", V(1.4, 0.9, 1.1), c[1], 0.45, c[2], rgb(150, 112, 70), M.WoodPlanks)
				vk.box("CestaFruta", V(1.2, 0.3, 0.9), c[1], 1.02, c[2], c[3], M.SmoothPlastic)
			end
		end
	end
	-- LAS COLMENAS: tres cajas apiladas con su tejadillo, y abejas
	do
		local p = C.sitio(-20, 350, 6)
		if p then
			local m = C.modelo("Colmenas")
			local k = H.kit(m, p, C.tangente(p))
			for i = -1, 1 do
				local x = i * 3.2
				k.box("ColmenaPata", V(1.8, 0.5, 1.8), x, 0.25, 0, rgb(110, 84, 60), M.Wood, true)
				for j = 0, 2 do
					k.box("ColmenaCaja", V(1.6, 0.8, 1.6), x, 0.9 + j * 0.82, 0, j % 2 == 0 and rgb(226, 214, 186) or rgb(208, 180, 110), M.WoodPlanks, true)
				end
				local techo = k.box("ColmenaTecho", V(2, 0.3, 2), x, 3.35, 0, rgb(96, 82, 72), M.Wood)
				k.box("ColmenaPuerta", V(0.6, 0.2, 0.12), x, 1.05, 0.84, rgb(60, 44, 34))
				abejas(techo)
			end
		end
	end
	-- EL CAMPO DE GIRASOLES con su espantapájaros
	do
		local p = C.sitio(19, 338, 10)
		if p then
			local k = C.kit(p)
			for ix = -2, 2 do
				for iz = -1, 1 do
					if not (ix == 0 and iz == 0) then
						C.d("girasol", k.at(ix * 3 + rng:NextNumber(-0.4, 0.4), 0, iz * 3.2 + rng:NextNumber(-0.4, 0.4)) * CFrame.Angles(0, math.pi + rng:NextNumber(-0.3, 0.3), 0), { scale = rng:NextNumber(1.1, 1.4), yaw = 0, detail = 1 })
					end
				end
			end
			-- el espantapájaros, en medio
			local m = C.modelo("Espantapajaros")
			local ek = kitEn(H, m, k)
			local paja, tela = rgb(214, 184, 112), rgb(120, 86, 70)
			ek.box("EspPalo", V(0.4, 6, 0.4), 0, 3, 0, rgb(110, 80, 56), M.Wood, true)
			ek.box("EspBrazos", V(4.6, 0.35, 0.35), 0, 4.4, 0, rgb(110, 80, 56), M.Wood)
			ek.box("EspCamisa", V(2.2, 2, 1.1), 0, 4, 0, tela, M.Fabric)
			ek.box("EspManga", V(4.2, 0.7, 0.8), 0, 4.45, 0, tela:Lerp(rgb(0, 0, 0), 0.1), M.Fabric)
			for _, s in ipairs({ -1, 1 }) do
				ek.box("EspPaja", V(0.5, 0.6, 0.5), s * 2.3, 4.2, 0, paja, M.Grass)
			end
			ek.box("EspCabeza", V(1.3, 1.3, 1.2), 0, 5.7, 0, rgb(214, 196, 150), M.Fabric)
			ek.box("EspSombrero", V(2.4, 0.2, 2.4), 0, 6.45, 0, rgb(170, 140, 80), M.Grass)
			ek.box("EspSombreroCopa", V(1.2, 0.7, 1.2), 0, 6.9, 0, rgb(160, 130, 72), M.Grass)
			for _, s in ipairs({ -1, 1 }) do
				ek.box("EspOjo", V(0.22, 0.22, 0.1), s * 0.3, 5.85, 0.62, rgb(40, 36, 34))
			end
		end
	end
	-- EL MOLINO DE VIENTO, al fondo, entre el granero y la charca
	do
		local p = C.sitio(-3, 420, 8)
		if p then
			-- (21/11/2026: las aspas, que en Decor van a -z, miran al camino; antes al revés)
			local cfM = C.kit(p).facing(0, 0, 0)
			local mol = C.d("molino", cfM, { scale = 2.6, yaw = 0 })
			-- (23/11/2026) y sus aspas giran (AmbienteZonas)
			Lobby.aspasQueGiran(mol, cfM, 2.6)
		end
	end
	-- EL POZO, junto a la casa
	do
		local p = C.sitio(3, 322, 3)
		if p then
			C.d("pozo", CFrame.new(p), { scale = 1.4 })
		end
	end
	-- EL CARRO DE HENO
	do
		local p = C.sitio(-4, 372, 6)
		if p then
			local m = C.modelo("CarroHeno")
			local k = H.kit(m, p, C.tangente(p))
			local wood = rgb(128, 90, 60)
			k.box("CarroBase", V(7, 0.5, 3.6), 0, 1.6, 0, wood, M.WoodPlanks, true)
			for _, z in ipairs({ -1.9, 1.9 }) do
				k.box("CarroLado", V(7, 0.9, 0.25), 0, 2.3, z, wood:Lerp(rgb(0, 0, 0), 0.1), M.WoodPlanks)
			end
			for _, x in ipairs({ -2.4, 2.4 }) do
				for _, z in ipairs({ -2.05, 2.05 }) do
					local r = k.cyl("CarroRueda", 0.35, 2.4, x, 1.2, z, rgb(92, 66, 46), M.Wood)
					r.CFrame = k.at(x, 1.2, z) * CFrame.Angles(0, math.rad(90), 0)
				end
			end
			k.box("CarroLanza", V(3.5, 0.3, 0.3), 5.2, 1.5, 0, wood, M.Wood)
			k.box("CarroHeno", V(6.4, 1.6, 3.2), 0, 2.65, 0, rgb(214, 184, 112), M.Grass)
			k.box("CarroHenoArriba", V(4.8, 0.9, 2.4), 0.3, 3.85, 0, rgb(222, 194, 122), M.Grass)
		end
	end
	-- (21/11/2026, el dueño: "no veo grandes cambios") LAS VALLAS DEL CAMINO
	-- DE ENTRADA: postes y dos travesaños a cada lado, de la puerta al cruce
	-- (sin pisar faroles ni bancas: un poste que no cabe se salta y su tramo
	-- no se pone)
	do
		local m = C.modelo("VallaCamino")
		local wood, wood2 = rgb(128, 94, 64), rgb(108, 78, 54)
		local b = C.b
		local function postes(off)
			local prev = nil
			for r = 306, 338, 3.2 do
				local base = H.bp(b, 0, r)
				local tang = C.tangente(base)
				local p = base + tang * off
				if H.free(C.taken, p, 0.4) then
					local k = H.kit(m, p, H.flatV(Lobby.ORIGIN - p).Unit)
					k.box("VallaPoste", V(0.45, 2.3, 0.45), 0, 1.15, 0, wood2, M.Wood, true)
					k.box("VallaCapuchon", V(0.6, 0.2, 0.6), 0, 2.38, 0, wood2:Lerp(rgb(0, 0, 0), 0.15), M.Wood)
					if prev then
						local mid = (prev + p) / 2
						local len = (p - prev).Magnitude
						for _, y in ipairs({ 0.9, 1.75 }) do
							local t = Instance.new("Part")
							t.Name = "VallaTravesano"
							t.Anchored, t.CanCollide = true, true
							t.Material, t.Color = M.WoodPlanks, wood
							t.Size = V(0.2, 0.28, len + 0.05)
							t.CFrame = CFrame.lookAt(mid + V(0, y, 0), p + V(0, y, 0)) * CFrame.new(off > 0 and 0.12 or -0.12, 0, 0)
							t.Parent = m
						end
					end
					prev = p
				else
					prev = nil
				end
			end
		end
		postes(6.5)
		postes(-6.5)
	end
	-- EL ESTABLO: una cuadra roja con su cercado delante, pacas y abrevadero
	do
		local p = C.sitio(14, 368, 13)
		if p then
			local k = C.kit(p)
			H.farmCabin(C.g, k.at(0, 0, -4), rgb(150, 62, 50), rgb(70, 62, 60), 16, 10)
			local m = C.modelo("Establo")
			local ek = kitEn(H, m, k)
			local wood = rgb(214, 204, 186)
			-- el cercado (blanco, como en las granjas), con entrada hacia el camino
			for _, lado in ipairs({ { -8.5, 7, 0.3, 10 }, { 8.5, 7, 0.3, 10 } }) do
				for _, y in ipairs({ 0.9, 1.8 }) do
					ek.box("CercadoTravesano", V(lado[3], 0.3, lado[4]), lado[1], y, lado[2], wood, M.WoodPlanks, true)
				end
			end
			for _, x in ipairs({ -5.5, 5.5 }) do
				for _, y in ipairs({ 0.9, 1.8 }) do
					ek.box("CercadoTravesano", V(6, 0.3, 0.3), x * 1.0, y, 12, wood, M.WoodPlanks, true)
				end
			end
			for _, q in ipairs({ { -8.5, 2 }, { -8.5, 7 }, { -8.5, 12 }, { 8.5, 2 }, { 8.5, 7 }, { 8.5, 12 }, { -2.5, 12 }, { 2.5, 12 } }) do
				ek.box("CercadoPoste", V(0.5, 2.4, 0.5), q[1], 1.2, q[2], wood:Lerp(rgb(0, 0, 0), 0.08), M.Wood, true)
			end
			H.hayBale(ek, -6, 1.1, 4.5, 0)
			H.hayBale(ek, -6, 3.3, 4.5, 0.15)
			ek.box("EstabloAbrevadero", V(4, 1.2, 1.6), 5, 0.6, 5, rgb(120, 88, 60), M.WoodPlanks, true)
			local agua = ek.box("EstabloAgua", V(3.4, 0.2, 1), 5, 1.05, 5, rgb(96, 140, 160), M.Glass)
			agua.Transparency = 0.3
			-- una veleta en el tejado
			ek.box("VeletaPalo", V(0.15, 3, 0.15), 0, 9.5, -4, rgb(60, 58, 62), M.Metal)
			ek.box("VeletaGallo", V(0.15, 1, 1.6), 0, 10.6, -4, rgb(60, 58, 62), M.Metal)
		end
	end
end

function E.otono(C, Lobby)
	local H, rng = C.H, C.rng
	-- EL TRONCO HUECO: un árbol caído enorme, hueco; se cruza por dentro
	do
		local p = C.sitio(-2, 372, 11)
		if p then
			local m = C.modelo("TroncoHueco")
			local k = H.kit(m, p, C.tangente(p))
			local L, R, Rc = 18, 4.4, 4.4
			local bark, bark2, moss = rgb(104, 78, 56), rgb(88, 64, 46), rgb(108, 120, 64)
			local w = 2 * R * math.tan(math.rad(22.5)) + 0.25
			for i = 0, 7 do
				local a = i * math.pi / 4
				local tabla = k.box("TroncoCorteza", V(L, 0.9, w), 0, 0, 0, i % 2 == 0 and bark or bark2, M.Wood, true)
				tabla.CFrame = k.at(0, Rc, 0) * CFrame.Angles(a, 0, 0) * CFrame.new(0, -R, 0)
			end
			-- los anillos de las bocas (más claros: la madera cortada)
			for _, x in ipairs({ -L / 2, L / 2 }) do
				for i = 0, 7 do
					local a = i * math.pi / 4
					local aro = k.box("TroncoAro", V(0.5, 1.2, w + 0.5), 0, 0, 0, rgb(170, 132, 90), M.Wood)
					aro.CFrame = k.at(x, Rc, 0) * CFrame.Angles(a, 0, 0) * CFrame.new(0, -R - 0.1, 0)
				end
			end
			-- musgo, setas y hojas por encima
			for _, x in ipairs({ -7, 1, 8 }) do
				k.box("TroncoMusgo", V(rng:NextNumber(3, 5), 0.35, 2.4), x, Rc + R + 0.55, rng:NextNumber(-0.6, 0.6), moss, M.Grass)
			end
			C.d("hongos", k.at(-3, Rc + R + 0.4, 1), { scale = 1.2, palette = "otono", detail = 1 })
			C.d("monton_hojas", k.at(L / 2 + 3, 0, 2), { scale = 1.3, palette = "otono", detail = 1 })
			C.d("monton_hojas", k.at(-L / 2 - 3, 0, -2), { scale = 1.1, palette = "otono", detail = 1 })
			-- una lucecita dentro (que se vea el hueco al anochecer)
			local farol = k.box("TroncoFarol", V(0.5, 0.7, 0.5), 0, Rc + R - 1.4, 0, rgb(255, 214, 150), M.Neon)
			luz(farol, rgb(255, 196, 130), 14, 0.7)
		end
	end
	-- EL CORRO DE SETAS: un círculo de setas con setas que brillan dentro
	do
		local p = C.sitio(14, 380, 7)
		if p then
			local k = C.kit(p)
			for i = 0, 9 do
				local a = i / 10 * math.pi * 2
				C.d("hongos", k.at(math.cos(a) * 5.5, 0, math.sin(a) * 5.5), { scale = rng:NextNumber(0.9, 1.2), palette = "otono", detail = 1 })
			end
			local m = C.modelo("SetasMagicas")
			C.H.bdecor("hongos_brillantes", m, k.at(0, 0, 0), { scale = 1.3 })
			local mk = kitEn(H, m, k)
			local brillo = mk.box("SetasBrillo", V(0.4, 0.4, 0.4), 0, 1, 0, rgb(200, 220, 160), M.SmoothPlastic)
			brillo.Transparency = 1
			destellos(brillo, rgb(214, 232, 170))
			luz(brillo, rgb(190, 230, 170), 10, 0.5)
		end
	end
	-- LAS RUINAS: muros bajos de piedra con hiedra y un arco caído
	do
		local p = C.sitio(-4, 330, 8)
		if p then
			local m = C.modelo("RuinasOtono")
			local k = H.kit(m, p, H.flatV(Lobby.ORIGIN - p).Unit)
			local piedra, hiedra = rgb(146, 138, 124), rgb(110, 96, 58)
			k.box("RuinaMuro", V(9, 3.6, 1.4), -2, 1.8, -4, piedra, M.Cobblestone, true)
			k.box("RuinaMuro", V(1.4, 2.4, 6), -6, 1.2, -0.5, piedra, M.Cobblestone, true)
			k.box("RuinaMuro", V(5, 1.6, 1.3), 3, 0.8, -4, piedra:Lerp(rgb(0, 0, 0), 0.08), M.Cobblestone, true)
			for _, x in ipairs({ 4, 8.5 }) do
				k.box("RuinaPilar", V(1.6, 7, 1.6), x, 3.5, 2, piedra, M.Cobblestone, true)
			end
			k.box("RuinaDintel", V(6.4, 1.2, 1.8), 6.25, 7.6, 2, piedra:Lerp(rgb(255, 255, 255), 0.05), M.Cobblestone, true)
			local caido = k.box("RuinaCaida", V(5, 1.4, 1.6), 0, 0.7, 4, piedra, M.Cobblestone, true)
			caido.CFrame = k.at(0, 0.7, 4) * CFrame.Angles(0, 0.4, 0.08)
			for h = 1, 9 do
				local x, y = rng:NextNumber(-6, 2), rng:NextNumber(0.6, 3)
				k.box("RuinaHiedra", V(rng:NextNumber(0.6, 1.4), rng:NextNumber(0.8, 1.8), 0.25), x, y, -3.17 - h * 0.025, hiedra:Lerp(rgb(150, 92, 52), rng:NextNumber(0, 0.5)), M.Grass)
			end
			C.d("monton_hojas", k.at(-3, 0, 0), { scale = 1.1, palette = "otono", detail = 1 })
		end
	end
	-- EL ÁRBOL DEL COLUMPIO
	do
		local p = C.sitio(9, 338, 7)
		if p then
			local k = C.kit(p)
			C.d("arbol_otono", k.at(0, 0, 0), { scale = 2.1, palette = "otono", yaw = 0 })
			local m = C.modelo("Columpio")
			local ck = kitEn(H, m, k)
			ck.box("ColumpioRama", V(0.8, 0.8, 7), 0, 9.5, 4.2, rgb(104, 76, 54), M.Wood)
			for _, x in ipairs({ -0.9, 0.9 }) do
				ck.box("ColumpioCuerda", V(0.12, 7.2, 0.12), x, 5.9, 6.4, rgb(196, 176, 140), M.Fabric)
			end
			ck.box("ColumpioAsiento", V(2.4, 0.25, 0.9), 0, 2.25, 6.4, rgb(150, 110, 72), M.WoodPlanks)
		end
	end
	-- montones de hojas y calabazas sueltas por los claros
	for i = 1, 8 do
		local p = C.sitio(rng:NextNumber(-18, 18), rng:NextNumber(320, 440), 2, 6)
		if p then
			if i % 3 == 0 then
				C.d("calabaza", CFrame.new(p), { scale = rng:NextNumber(0.9, 1.2) })
			else
				C.d("monton_hojas", CFrame.new(p), { scale = rng:NextNumber(1, 1.4), palette = "otono", detail = 1 })
			end
		end
	end
	-- bosquecillos en el centro (antes vacío)
	for _, g in ipairs({ { -4, 392, 10, 5 }, { 15, 418, 9, 4 }, { -17, 398, 8, 4 } }) do
		H.grove(C.b, rng, C.taken, g[1], g[2], g[3], g[4], 7, function(q)
			H.trees.otono(C.g, q, rng)
		end)
	end
end

function E.bambu(C, Lobby)
	local H, rng = C.H, C.rng
	-- EL TÚNEL DE BAMBÚ: arcos de cañas que forman un pasillo cubierto
	do
		local p = C.sitio(-13, 334, 13)
		if p then
			local m = C.modelo("TunelBambu")
			local k = H.kit(m, p, C.tangente(p))
			local cana, cana2, hoja = rgb(150, 162, 92), rgb(126, 142, 78), rgb(96, 132, 72)
			local L, W, Ht = 21, 6.4, 8
			for i = 0, 7 do
				local x = -L / 2 + i * (L / 7)
				local c = i % 2 == 0 and cana or cana2
				for _, s in ipairs({ -1, 1 }) do
					k.box("BambuPoste", V(0.55, Ht, 0.55), x, Ht / 2, s * W / 2, c, M.Wood, true)
					local diag = k.box("BambuCurva", V(0.45, 2.6, 0.45), 0, 0, 0, c, M.Wood)
					diag.CFrame = k.at(x, Ht + 0.7, s * (W / 2 - 0.8)) * CFrame.Angles(s * math.rad(-42), 0, 0)
				end
				k.box("BambuTecho", V(0.5, 0.45, W - 2.4), x, Ht + 1.6, 0, c, M.Wood)
			end
			-- las cañas largas de arriba (atan los arcos) y las hojas
			for _, z in ipairs({ -W / 2, -1.1, 1.1, W / 2 }) do
				local y = math.abs(z) > 2 and Ht - 0.4 or Ht + 1.9
				k.box("BambuLarguero", V(L + 1, 0.35, 0.35), 0, y, z, cana2, M.Wood)
			end
			for i = 0, 6 do
				local x = -L / 2 + 1.5 + i * 3
				local t = k.box("BambuHojas", V(2.6, 0.5, W + 1.2), x, Ht + 2.3, 0, hoja:Lerp(rgb(70, 104, 60), rng:NextNumber()), M.Grass)
				t.CFrame = k.at(x, Ht + 2.3, 0) * CFrame.Angles(0, rng:NextNumber(-0.3, 0.3), 0)
			end
			-- dos faroles de papel colgando dentro
			for _, x in ipairs({ -L / 4, L / 4 }) do
				k.box("BambuCuerda", V(0.08, 1.2, 0.08), x, Ht + 0.9, 0, rgb(60, 50, 40))
				local f = k.box("BambuFarol", V(0.9, 1.2, 0.9), x, Ht - 0.3, 0, rgb(236, 196, 150), M.Neon)
				f.CastShadow = false
				luz(f, rgb(255, 200, 150), 12, 0.6)
			end
		end
	end
	-- LA PUERTA DE LUNA: un muro encalado con un agujero redondo, en
	-- franjas (como cubitos)
	do
		local p = C.sitio(12, 338, 8)
		if p then
			local m = C.modelo("PuertaLuna")
			local k = kitEn(H, m, C.kit(p))
			local cal, teja = rgb(222, 214, 196), rgb(66, 68, 74)
			local r, cy, hw, alto = 3.8, 4.4, 8, 9
			local y = 0
			while y < alto - 0.01 do
				local mid = y + 0.3
				local dy = mid - cy
				local ch = math.abs(dy) < r and math.sqrt(r * r - dy * dy) or 0
				if ch <= 0 then
					k.box("LunaMuro", V(2 * hw, 0.6, 1.2), 0, mid, 0, cal, M.Plaster, true)
				else
					local w = hw - ch
					for _, s in ipairs({ -1, 1 }) do
						k.box("LunaMuro", V(w, 0.6, 1.2), s * (ch + w / 2), mid, 0, cal, M.Plaster, true)
					end
				end
				y += 0.6
			end
			k.box("LunaTeja", V(2 * hw + 1.2, 0.5, 2.4), 0, alto + 0.25, 0, teja, M.Slate)
			k.box("LunaTejaArriba", V(2 * hw + 0.4, 0.4, 1.4), 0, alto + 0.7, 0, teja:Lerp(rgb(0, 0, 0), 0.15), M.Slate)
			for _, s in ipairs({ -1, 1 }) do
				k.box("LunaZocalo", V(hw - r + 0.15, 0.5, 1.5), s * (r + (hw - r + 0.15) / 2), 0.25, 0, rgb(112, 106, 98), M.Slate)
			end
			C.d("farol_japones", k.at(-hw - 2, 0, 1.5), { scale = 1.1, yaw = 0 })
			C.d("farol_japones", k.at(hw + 2, 0, 1.5), { scale = 1.1, yaw = 0 })
		end
	end
	-- LA CASA DE TÉ: tarima, postes, tejado en dos pisos, mesa baja y cojines
	do
		local p = C.sitio(17, 368, 9)
		if p then
			local m = C.modelo("CasaTe")
			local k = kitEn(H, m, C.kit(p))
			local wood, wood2, teja = rgb(96, 64, 46), rgb(70, 46, 34), rgb(62, 62, 66)
			k.box("TeTarima", V(11, 0.8, 11), 0, 0.4, 0, rgb(150, 112, 76), M.WoodPlanks, true)
			k.box("TeEscalon", V(4, 0.4, 1.4), 0, 0.2, 6.2, wood, M.WoodPlanks, true)
			for _, x in ipairs({ -4.8, 4.8 }) do
				for _, z in ipairs({ -4.8, 4.8 }) do
					k.box("TePoste", V(0.6, 6, 0.6), x, 3.8, z, wood2, M.Wood, true)
				end
			end
			k.box("TeViga", V(10.4, 0.5, 10.4), 0, 6.9, 0, wood2, M.Wood)
			k.box("TeTejado", V(14.5, 0.6, 14.5), 0, 7.4, 0, teja, M.Slate)
			k.box("TeTejado2", V(10.5, 0.6, 10.5), 0, 8, 0, teja:Lerp(rgb(0, 0, 0), 0.12), M.Slate)
			k.box("TeTejado3", V(5.5, 0.9, 5.5), 0, 8.7, 0, teja:Lerp(rgb(0, 0, 0), 0.2), M.Slate)
			k.box("TeRemate", V(0.8, 1, 0.8), 0, 9.6, 0, rgb(150, 116, 66), M.Metal)
			-- pared de papel al fondo
			k.box("TeBiombo", V(9, 4.8, 0.3), 0, 3.2, -4.8, rgb(232, 222, 200), M.Plaster)
			for x = -3, 3, 1.5 do
				k.box("TeBiomboListon", V(0.15, 4.8, 0.35), x, 3.2, -4.75, wood2, M.Wood)
			end
			k.box("TeMesa", V(3, 0.3, 2), 0, 1.6, 0, wood2, M.Wood, true)
			k.box("TeMesaPie", V(2.4, 0.7, 1.4), 0, 1.15, 0, wood2, M.Wood)
			k.box("TeTetera", V(0.6, 0.5, 0.6), 0.4, 2, 0, rgb(96, 110, 96), M.SmoothPlastic)
			for _, c in ipairs({ { -2.4, 0 }, { 2.4, 0 }, { 0, 1.9 } }) do
				k.box("TeCojin", V(1.4, 0.35, 1.4), c[1], 0.98, c[2], rgb(150, 70, 64), M.Fabric)
			end
			local f = k.box("TeFarol", V(0.9, 1.1, 0.9), 0, 5.6, 4.2, rgb(240, 196, 150), M.Neon)
			f.CastShadow = false
			luz(f, rgb(255, 204, 150), 14, 0.7)
		end
	end
	-- BONSÁIS en peanas de piedra
	for i = 1, 3 do
		local p = C.sitio(-4 + i * 3, 322 + i * 2, 2.5, 5)
		if p then
			local m = C.modelo("Bonsai")
			local k = kitEn(H, m, C.kit(p))
			k.box("BonsaiPeana", V(2.2, 1.6, 2.2), 0, 0.8, 0, rgb(120, 116, 110), M.Slate, true)
			k.box("BonsaiMaceta", V(1.8, 0.6, 1.4), 0, 1.9, 0, rgb(110, 70, 56), M.SmoothPlastic)
			C.H.bdecor("arbol_viento", m, k.at(0, 2.2, 0), { scale = 0.55, palette = "sakura" })
		end
	end
	-- cerezos repartidos y pasaderas de piedra
	for _ = 1, 5 do
		local p = C.sitio(rng:NextNumber(-17, 17), rng:NextNumber(330, 430), 3, 7)
		if p then
			C.d("cerezo", CFrame.new(p), { scale = rng:NextNumber(1.3, 1.7), palette = "sakura" })
		end
	end
	do
		local p = C.sitio(-6, 384, 6)
		if p then
			local m = C.modelo("Pasaderas")
			local k = kitEn(H, m, C.kit(p))
			for i = -3, 3 do
				local s = k.cyl("Pasadera", 0.6, rng:NextNumber(1.6, 2.2), i * 1.9 + rng:NextNumber(-0.3, 0.3), 0.18, math.sin(i) * 1.3, rgb(140, 136, 128), M.Slate)
				s.CFrame = k.at(i * 1.9, 0.3, math.sin(i) * 1.3) * CFrame.Angles(0, 0, math.rad(90))
			end
		end
	end
end

function E.selva(C, Lobby)
	local H, rng = C.H, C.rng
	-- EL ARCO DE RAÍCES: dos raíces enormes que se juntan arriba (se pasa por debajo)
	do
		local p = C.sitio(-9, 352, 9)
		if p then
			local m = C.modelo("ArcoRaices")
			local k = H.kit(m, p, C.tangente(p))
			local bark, moss = rgb(98, 80, 60), rgb(76, 108, 60)
			for _, s in ipairs({ -1, 1 }) do
				local pie = k.box("RaizPie", V(3.2, 10, 3.2), s * 5, 4.4, 0, bark, M.Wood, true)
				pie.CFrame = k.at(s * 5, 4.4, 0) * CFrame.Angles(0, 0, s * math.rad(14))
				local rama = k.box("RaizRama", V(7.5, 2.6, 2.8), s * 2.6, 9.6, 0, bark:Lerp(rgb(0, 0, 0), 0.08), M.Wood, true)
				rama.CFrame = k.at(s * 2.6, 9.6, 0) * CFrame.Angles(0, 0, s * math.rad(-16))
				k.box("RaizBase", V(4.6, 1.4, 4.6), s * 5.6, 0.7, 0, bark:Lerp(rgb(0, 0, 0), 0.15), M.Wood, true)
			end
			k.box("RaizMusgo", V(5, 0.6, 3.2), 0, 11.3, 0, moss, M.Grass)
			for _ = 1, 7 do
				local x = rng:NextNumber(-4.5, 4.5)
				local l = rng:NextNumber(2.5, 5)
				k.box("RaizLiana", V(0.25, l, 0.25), x, 10.2 - l / 2, rng:NextNumber(-1.2, 1.2), moss, M.Grass)
			end
			C.d("helecho", k.at(-8, 0, 2), { scale = 1.4, palette = "tropical" })
			C.d("helecho", k.at(8, 0, -2), { scale = 1.3, palette = "tropical" })
		end
	end
	-- LAS CABEZAS DE PIEDRA (dos, medio enterradas, con musgo)
	for i, w in ipairs({ { 9, 362 }, { -15, 408 } }) do
		local p = C.sitio(w[1], w[2], 4)
		if p then
			local m = C.modelo("CabezaPiedra")
			local k = kitEn(H, m, C.kit(p, nil, (i - 1.5) * 0.6))
			local piedra, osc, moss = rgb(138, 136, 120), rgb(70, 68, 62), rgb(84, 112, 64)
			k.box("CabezaBloque", V(4, 5.4, 3.6), 0, 2.4, 0, piedra, M.Slate, true)
			k.box("CabezaFrente", V(4.2, 1, 3.8), 0, 4.65, 0, piedra:Lerp(rgb(0, 0, 0), 0.06), M.Slate)
			for _, s in ipairs({ -1, 1 }) do
				k.box("CabezaOjo", V(1, 0.6, 0.2), s * 0.95, 3.6, 1.85, osc, M.Slate)
				k.box("CabezaOreja", V(0.5, 2.2, 1.2), s * 2.2, 2.9, 0, piedra, M.Slate)
			end
			k.box("CabezaNariz", V(0.9, 1.4, 0.6), 0, 2.8, 1.95, piedra, M.Slate)
			k.box("CabezaBoca", V(1.8, 0.4, 0.2), 0, 1.6, 1.85, osc, M.Slate)
			k.box("CabezaMusgo", V(3.2, 0.5, 3), 0.2, 5.3, -0.1, moss, M.Grass)
		end
	end
	-- COLUMNAS CAÍDAS
	do
		local p = C.sitio(14, 400, 6)
		if p then
			local k = C.kit(p)
			C.d("columna", k.at(-3, 0, 0), { scale = 1.4, yaw = 0 })
			local m = C.modelo("ColumnaCaida")
			local ck = kitEn(H, m, k)
			local c = ck.cyl("ColumnaTumbada", 8, 1.8, 2.5, 0.9, 1, rgb(150, 146, 130), M.Slate, true)
			c.CFrame = ck.at(2.5, 0.9, 1) * CFrame.Angles(0, 0.5, 0)
			ck.box("ColumnaMusgo", V(3, 0.3, 1.4), 2.5, 1.85, 1, rgb(84, 112, 64), M.Grass).CFrame = c.CFrame * CFrame.new(0, 0.95, 0)
		end
	end
	-- helechos y hojas gigantes repartidos (el sotobosque, sin amontonar)
	for i = 1, 16 do
		local p = C.sitio(rng:NextNumber(-19, 19), rng:NextNumber(318, 446), 1.8, 5)
		if p then
			if i % 2 == 0 then
				hojaGigante(H, C.g, p, rng)
			else
				C.d("helecho", CFrame.new(p), { scale = rng:NextNumber(1.2, 1.6), palette = "tropical" })
			end
		end
	end
end

function E.oeste(C, Lobby)
	local H, rng = C.H, C.rng
	local b = C.b
	-- LA CALLE: más casas mirando al camino de en medio
	for _, f in ipairs({ { -6, 342, "BANCO", rgb(150, 112, 80), 10 }, { 6, 342, "HOTEL", rgb(126, 92, 70), 12 }, { -6, 392, "SHERIFF", rgb(118, 86, 62), 10 } }) do
		local p = C.sitio(f[1], f[2], 10, 1)
		if p then
			local calle = H.bp(b, 0, H.flatV(p - Lobby.ORIGIN).Magnitude)
			local k = C.kit(p, calle)
			H.facade(C.g, k, "Casa" .. f[3], f[3], f[4], f[5])
			-- barriles, cajas y la barandilla para los caballos delante
			local m = C.modelo("CalleCosas")
			local ck = kitEn(H, m, k)
			local x = f[5] / 2 + 2
			local barril = ck.cyl("Barril", 1.6, 1.4, x, 0.8, 9, rgb(120, 84, 56), M.WoodPlanks, true)
			barril.CFrame = ck.at(x, 0.8, 9) * CFrame.Angles(0, 0, math.rad(90))
			ck.box("Caja", V(1.4, 1.4, 1.4), -x, 0.7, 9.5, rgb(150, 116, 76), M.WoodPlanks, true)
			ck.box("Caja", V(1, 1, 1), -x + 0.2, 1.9, 9.5, rgb(160, 124, 82), M.WoodPlanks, true)
			for _, px in ipairs({ -3, 3 }) do
				ck.box("AmarrePoste", V(0.4, 2.6, 0.4), px, 1.3, 13.5, rgb(100, 70, 48), M.Wood, true)
			end
			ck.box("AmarreBarra", V(6.6, 0.3, 0.3), 0, 2.3, 13.5, rgb(110, 78, 52), M.Wood)
		end
	end
	-- LA MINA: una meseta con la boca del túnel, raíles y vagoneta
	do
		local p = C.sitio(15, 350, 13)
		if p then
			local m = C.modelo("Mina")
			local k = kitEn(H, m, C.kit(p))
			local roca, roca2 = rgb(160, 104, 78), rgb(176, 120, 88)
			k.box("MinaMeseta", V(22, 12, 12), 0, 6, -6, roca, M.Sandstone, true)
			k.box("MinaMeseta2", V(15, 6, 10), -2, 15, -7, roca2, M.Sandstone, true)
			k.box("MinaMeseta3", V(8, 8, 9), 9, 4, 1, roca2, M.Sandstone, true)
			k.box("MinaRoca", V(6, 5, 6), -9, 2.5, 2, roca, M.Sandstone, true)
			-- la boca: marco de vigas y oscuro dentro
			k.box("MinaOscuro", V(5, 6.5, 0.4), 0, 3.25, 0.15, rgb(24, 20, 18), M.SmoothPlastic)
			for _, x in ipairs({ -3, 3 }) do
				k.box("MinaViga", V(0.9, 7.6, 0.9), x, 3.8, 0.6, rgb(104, 72, 48), M.Wood, true)
			end
			k.box("MinaDintel", V(7.6, 0.9, 1.1), 0, 7.6, 0.6, rgb(96, 66, 44), M.Wood, true)
			k.box("MinaCartel", V(4.4, 1.3, 0.25), 0, 9, 0.7, rgb(150, 116, 76), M.WoodPlanks)
			local farol = k.box("MinaFarol", V(0.6, 0.8, 0.6), 2.4, 6.4, 1.3, rgb(255, 210, 140), M.Neon)
			luz(farol, rgb(255, 196, 120), 12, 0.8)
			-- raíles con traviesas, saliendo de la mina
			for _, x in ipairs({ -1, 1 }) do
				k.box("MinaRail", V(0.25, 0.25, 12), x, 0.35, 6.5, rgb(96, 92, 96), M.Metal)
			end
			for z = 1.5, 12, 1.6 do
				k.box("MinaTraviesa", V(3, 0.2, 0.6), 0, 0.12, z, rgb(110, 80, 56), M.Wood)
			end
			-- la vagoneta, con piedras con brillo
			k.box("VagonetaCaja", V(2.6, 1.6, 3), 0, 1.45, 8, rgb(100, 96, 100), M.Metal, true)
			k.box("VagonetaCarga", V(2.2, 0.6, 2.6), 0, 2.4, 8, rgb(196, 166, 92), M.Slate)
			for _, x in ipairs({ -1, 1 }) do
				for _, z in ipairs({ 7, 9 }) do
					k.cyl("VagonetaRueda", 0.3, 0.9, x * 1.35, 0.5, z, rgb(60, 58, 62), M.Metal).CFrame = k.at(x * 1.35, 0.5, z)
				end
			end
		end
	end
	-- arcos y pilares de roca repartidos
	for i, w in ipairs({ { -15, 360, "arco_roca", 2 }, { 13, 410, "pilar_roca", 1.8 }, { -12, 440, "meseta", 1.6 }, { 4, 445, "pilar_roca", 2.2 } }) do
		local p = C.sitio(w[1], w[2], 7)
		if p then
			C.d(w[3], C.kit(p).at(0, 0, 0), { scale = w[4], palette = "desierto", yaw = i == 1 and 0 or nil })
		end
	end
end

function E.desierto(C, Lobby)
	local H, rng = C.H, C.rng
	-- LAS RUINAS: dos filas de columnas (alguna rota o caída) y un obelisco
	do
		local p = C.sitio(4, 340, 12)
		if p then
			local k = C.kit(p)
			for i = -2, 2 do
				for _, z in ipairs({ -4, 4 }) do
					if not (i == 1 and z == 4) then
						C.d("columna", k.at(i * 4.5, 0, z), { scale = (i + z) % 3 == 0 and 1 or 1.4, palette = "desierto", yaw = 0 })
					end
				end
			end
			local m = C.modelo("RuinasDesierto")
			local rk = kitEn(H, m, k)
			local caida = rk.cyl("ColumnaTumbada", 7, 1.6, 6.5, 0.8, 8.5, rgb(206, 182, 140), M.Sandstone, true)
			caida.CFrame = rk.at(6.5, 0.8, 8.5) * CFrame.Angles(0, 0.3, 0)
			rk.box("RuinaDintel", V(10, 1.2, 1.6), -4.5, 6.9, -4, rgb(200, 176, 134), M.Sandstone)
			-- el obelisco, al fondo de las ruinas
			local arena = rgb(204, 178, 132)
			for i, s in ipairs({ 2.6, 2.2, 1.9, 1.6 }) do
				rk.box("Obelisco", V(s, 4, s), 0, -0.0 + (i - 1) * 4 + 2 + 0.6, -11, arena:Lerp(rgb(255, 255, 255), i * 0.03), M.Sandstone, true)
			end
			rk.box("ObeliscoBase", V(4, 0.6, 4), 0, 0.3, -11, arena:Lerp(rgb(0, 0, 0), 0.1), M.Sandstone, true)
			rk.box("ObeliscoPunta", V(1.1, 1.2, 1.1), 0, 17.2, -11, rgb(196, 160, 90), M.Metal)
		end
	end
	-- EL BAZAR: tres toldos con alfombras, vasijas y cajas
	do
		local p = C.sitio(-6, 352, 12)
		if p then
			local k = C.kit(p)
			local toldos = { rgb(150, 76, 60), rgb(70, 96, 120), rgb(170, 140, 80) }
			for i, x in ipairs({ -8, 0, 8 }) do
				H.canvasTent(C.g, k.at(x, 0, -2), toldos[i], 0.9)
			end
			local m = C.modelo("Bazar")
			local bk = kitEn(H, m, k)
			local alfombras = { rgb(140, 60, 56), rgb(96, 70, 110), rgb(170, 120, 60) }
			for i, x in ipairs({ -8, 0, 8 }) do
				bk.box("Alfombra", V(4.4, 0.12, 3), x, 0.06, 4.5, alfombras[i], M.Fabric)
				bk.box("AlfombraFleco", V(4.6, 0.1, 0.4), x, 0.05, 6.1, rgb(214, 196, 150), M.Fabric)
			end
			for _, v in ipairs({ { -5, 6.5, 1.2 }, { -4, 7.4, 0.9 }, { 4.2, 6.8, 1.3 }, { 11, 5, 1 } }) do
				local va = bk.cyl("Vasija", v[3] * 1.5, v[3], v[1], v[3] * 0.75, v[2], rgb(170, 104, 70), M.Slate)
				va.CFrame = bk.at(v[1], v[3] * 0.75, v[2]) * CFrame.Angles(0, 0, math.rad(90))
				bk.box("VasijaBoca", V(v[3] * 0.55, 0.3, v[3] * 0.55), v[1], v[3] * 1.55, v[2], rgb(150, 90, 60), M.Slate)
			end
			bk.box("Caja", V(1.4, 1.2, 1.4), 12, 0.6, 2, rgb(150, 116, 76), M.WoodPlanks, true)
			bk.box("Caja", V(1.2, 1, 1.2), 12.4, 1.7, 2.2, rgb(160, 124, 82), M.WoodPlanks, true)
		end
	end
	-- EL CAÑÓN: dos mesetas con un arco de roca para cruzar por debajo
	do
		local p = C.sitio(-15, 405, 12)
		if p then
			local k = C.kit(p, nil, math.rad(90))
			C.d("arco_roca", k.at(0, 0, 0), { scale = 2.4, palette = "desierto", yaw = 0 })
			C.d("meseta", k.at(-12, 0, 0), { scale = 1.4, palette = "desierto", yaw = 0 })
			C.d("meseta", k.at(12, 0, 0), { scale = 1.2, palette = "desierto", yaw = 0 })
		end
	end
	-- EL ESQUELETO: costillas de un animal enorme medio enterradas
	do
		local p = C.sitio(16, 380, 6)
		if p then
			local m = C.modelo("Esqueleto")
			local k = H.kit(m, p, C.tangente(p))
			local hueso = rgb(226, 216, 190)
			k.box("EspinaDorsal", V(10, 0.6, 0.6), 0, 0.3, 0, hueso, M.SmoothPlastic, true)
			for i = -2, 2 do
				for _, s in ipairs({ -1, 1 }) do
					local c = k.box("Costilla", V(0.45, 4.2 - math.abs(i) * 0.6, 0.45), 0, 0, 0, hueso, M.SmoothPlastic, true)
					c.CFrame = k.at(i * 1.8, 0, 0) * CFrame.Angles(s * math.rad(28), 0, 0) * CFrame.new(0, c.Size.Y / 2, 0)
				end
			end
			k.box("Craneo", V(2.6, 1.4, 1.6), 6.2, 0.7, 0, hueso, M.SmoothPlastic, true)
			k.box("CraneoOjo", V(0.5, 0.4, 1.65), 6.6, 0.9, 0, rgb(80, 70, 60))
		end
	end
	-- (las dunas de piezas, puntiagudas, se quitaron: ahora son de terreno, ver LOMAS)
end

function E.sabana(C, Lobby)
	local H, rng = C.H, C.rng
	-- TERMITEROS: torres de barro que se afinan
	for _ = 1, 5 do
		local p = C.sitio(rng:NextNumber(-18, 18), rng:NextNumber(325, 445), 2.5, 8)
		if p then
			local m = C.modelo("Termitero")
			local k = H.kit(m, p, V(1, 0, 0))
			local barro = rgb(176, 120, 82):Lerp(rgb(150, 104, 72), rng:NextNumber())
			local h = rng:NextNumber(5, 8)
			for i = 0, 3 do
				local s = 3 - i * 0.6
				local t = k.box("Termitero", V(s, h / 4 + 0.2, s * 0.9), rng:NextNumber(-0.2, 0.2), h / 8 + i * h / 4, rng:NextNumber(-0.2, 0.2), barro:Lerp(rgb(255, 255, 255), i * 0.03), M.Sandstone, true)
				t.CFrame = t.CFrame * CFrame.Angles(0, i * 0.4, 0)
			end
		end
	end
	-- EL ROQUEDAL: un montón de rocas grandes donde tumbarse al sol
	do
		local p = C.sitio(12, 365, 9)
		if p then
			local k = C.kit(p)
			for _, r in ipairs({ { 0, 0, 2.4 }, { -4.5, 2, 1.7 }, { 4, -2, 1.9 }, { 1, 4.5, 1.3 }, { -2, -4, 1.4 } }) do
				C.d("roca", k.at(r[1], 0, r[2]), { scale = r[3], palette = "desierto" })
			end
		end
	end
	-- EL MIRADOR DE SAFARI: tarima en zancos con techo de paja y escalera
	do
		local p = C.sitio(-15, 338, 6)
		if p then
			local m = C.modelo("Mirador")
			local k = kitEn(H, m, C.kit(p))
			local wood, paja = rgb(120, 88, 60), rgb(196, 168, 104)
			for _, x in ipairs({ -2.6, 2.6 }) do
				for _, z in ipairs({ -2.6, 2.6 }) do
					k.box("MiradorZanco", V(0.6, 7, 0.6), x, 3.5, z, wood, M.Wood, true)
				end
			end
			k.box("MiradorSuelo", V(6.6, 0.5, 6.6), 0, 7.2, 0, wood:Lerp(rgb(255, 255, 255), 0.05), M.WoodPlanks, true)
			for _, s in ipairs({ -1, 1 }) do
				k.box("MiradorBaranda", V(6.6, 0.3, 0.3), 0, 8.4, s * 3.15, wood, M.Wood)
				k.box("MiradorBaranda", V(0.3, 0.3, 6.6), s * 3.15, 8.4, 0, wood, M.Wood)
			end
			for _, x in ipairs({ -2.6, 2.6 }) do
				for _, z in ipairs({ -2.6, 2.6 }) do
					k.box("MiradorPoste", V(0.35, 3.4, 0.35), x, 9.1, z, wood, M.Wood)
				end
			end
			H.prism(m, paja, k.at(0, 10.8, 0), 8, 2.6, 8)
			-- la escalera (de lado, hasta el suelo)
			for i = 0, 6 do
				k.box("MiradorPeldano", V(1.8, 0.2, 0.4), 0, 0.6 + i * 1, 3.6 + (6 - i) * 0.35, wood, M.Wood)
			end
			for _, x in ipairs({ -0.95, 0.95 }) do
				local l = k.box("MiradorLarguero", V(0.25, 7.8, 0.3), x, 3.9, 4.65, wood:Lerp(rgb(0, 0, 0), 0.1), M.Wood)
				l.CFrame = k.at(x, 3.9, 4.65) * CFrame.Angles(math.rad(19), 0, 0)
			end
		end
	end
	-- matas de pasto alto y espigas (vida en la llanura, sin tapar)
	for i = 1, 22 do
		local p = C.sitio(rng:NextNumber(-19, 19), rng:NextNumber(318, 448), 1.2, 4)
		if p then
			C.d(i % 3 == 0 and "espigas" or "pasto_alto", CFrame.new(p), { scale = rng:NextNumber(1.2, 1.7), palette = "desierto", detail = 1 })
		end
	end
end

function E.invierno(C, Lobby)
	local H, rng = C.H, C.rng
	-- LA CUEVA DE HIELO: arcos de bloques de hielo, se cruza por dentro
	do
		local p = C.sitio(-12, 410, 12)
		if p then
			local m = C.modelo("CuevaHielo")
			local k = H.kit(m, p, C.tangente(p))
			local hielo, hielo2, nieve = rgb(176, 206, 222), rgb(150, 186, 206), rgb(232, 236, 242)
			local L, W = 18, 7
			for i = 0, 5 do
				local joroba = math.sin((i + 0.5) / 6 * math.pi) * 1.4
				local x = -L / 2 + 1.5 + i * 3
				local c = i % 2 == 0 and hielo or hielo2
				for _, s in ipairs({ -1, 1 }) do
					local pared = k.box("CuevaPared", V(3, 6.5 + joroba, 1.6), x, (6.5 + joroba) / 2, s * (W / 2 + 0.6), c, M.Glacier, true)
					pared.Transparency = 0.08
					local hombro = k.box("CuevaHombro", V(3, 1.6, 2.6), x, 7 + joroba, s * (W / 2 - 0.3), c, M.Glacier, true)
					hombro.Transparency = 0.08
				end
				local largo = (i == 0 or i == 5) and 3.1 or 3
				local techo = k.box("CuevaTecho", V(largo, 1.6, W - 1.2), x + (i == 0 and -0.05 or (i == 5 and 0.05 or 0)), 8.2 + joroba, 0, c:Lerp(rgb(255, 255, 255), 0.1), M.Glacier, true)
				techo.Transparency = 0.08
				k.box("CuevaNieve", V(3, 0.6, W + 1.4), x, 9.3 + joroba, 0, nieve, M.Snow)
				-- la nieve amontonada contra los lados (un montículo con su túnel)
				for _, s in ipairs({ -1, 1 }) do
					local monton = k.box("CuevaMonton", V(3, 7 + joroba, 3.2), x, 0, 0, nieve:Lerp(rgb(210, 220, 232), (i % 2) * 0.3), M.Snow, true)
					monton.CFrame = k.at(x, 1.2, s * (W / 2 + 2.6)) * CFrame.Angles(s * math.rad(-32), 0, 0)
				end
				-- carámbanos colgando del techo
				for _ = 1, 2 do
					local l = rng:NextNumber(0.8, 1.8)
					local ca = k.box("CuevaCarambano", V(0.3, l, 0.3), x + rng:NextNumber(-1.2, 1.2), 7.4 + joroba - l / 2, rng:NextNumber(-1.8, 1.8), rgb(210, 230, 240), M.Ice)
					ca.Transparency = 0.15
				end
			end
			local brillo = k.box("CuevaLuz", V(0.6, 0.6, 0.6), 0, 6.5, 0, rgb(200, 230, 255), M.Neon)
			brillo.Transparency = 0.4
			luz(brillo, rgb(170, 210, 255), 16, 0.9)
			destellos(brillo, rgb(220, 240, 255))
		end
	end
	-- LA CABAÑA CON CHIMENEA, leña y trineo
	do
		local p = C.sitio(14, 340, 10)
		if p then
			local k = C.kit(p)
			H.farmCabin(C.g, k.at(0, 0, 0), rgb(110, 78, 56), rgb(232, 236, 242), 11, 8)
			local m = C.modelo("CabanaInvierno")
			local ck = kitEn(H, m, k)
			ck.box("Chimenea", V(1.8, 11, 1.8), -4.5, 5.5, -2, rgb(130, 122, 116), M.Cobblestone, true)
			local boca = ck.box("ChimeneaBoca", V(1.9, 0.5, 1.9), -4.5, 11.25, -2, rgb(110, 104, 98), M.Cobblestone)
			humo(boca, rgb(214, 210, 206), 3)
			for i = 0, 2 do
				for j = 0, 2 - i do
					local t = ck.cyl("Lena", 2.4, 0.7, 7.2, 0.35 + i * 0.6, -1 + j * 0.72 + i * 0.36, rgb(120, 86, 58), M.Wood)
					t.CFrame = ck.at(7.2, 0.35 + i * 0.6, -1 + j * 0.72 + i * 0.36)
				end
			end
			-- el trineo
			local wood = rgb(150, 70, 56)
			ck.box("TrineoAsiento", V(1.8, 0.3, 3.4), 3, 0.9, 6.5, wood, M.WoodPlanks)
			ck.box("TrineoRespaldo", V(1.8, 1, 0.3), 3, 1.5, 4.95, wood, M.WoodPlanks)
			for _, x in ipairs({ -0.8, 0.8 }) do
				ck.box("TrineoPata", V(0.2, 0.6, 0.2), 3 + x, 0.5, 5.5, rgb(80, 76, 80), M.Metal)
				ck.box("TrineoPata", V(0.2, 0.6, 0.2), 3 + x, 0.5, 7.5, rgb(80, 76, 80), M.Metal)
				ck.box("TrineoPatin", V(0.2, 0.2, 4.2), 3 + x, 0.15, 6.6, rgb(80, 76, 80), M.Metal)
			end
		end
	end
	-- LA CASCADA HELADA, contra los peñascos del fondo
	do
		local p = C.sitio(8, 440, 7)
		if p then
			local m = C.modelo("CascadaHelada")
			local k = kitEn(H, m, C.kit(p))
			local roca = rgb(140, 146, 156)
			k.box("CascadaRoca", V(12, 16, 5), 0, 8, -3, roca, M.Slate, true)
			k.box("CascadaRoca2", V(8, 4, 5), -5, 2, 0, roca:Lerp(rgb(0, 0, 0), 0.08), M.Slate, true)
			for i = 0, 6 do
				local w = 4.6 - math.abs(i - 3) * 0.4
				local hielo = k.box("CascadaHielo", V(w, 2.6, 1.4), rng:NextNumber(-0.4, 0.4), 15 - i * 2.2, -0.2 + i * 0.25, rgb(190, 220, 236), M.Ice)
				hielo.Transparency = 0.12
			end
			local charco = k.box("CascadaCharco", V(8, 0.5, 5), 0, 0.25, 3.5, rgb(170, 204, 222), M.Ice, true)
			charco.Transparency = 0.1
			for _ = 1, 8 do
				local l = rng:NextNumber(1, 2.6)
				k.box("CascadaCarambano", V(0.35, l, 0.35), rng:NextNumber(-5.5, 5.5), 16 - l / 2, -0.4, rgb(214, 232, 244), M.Ice).Transparency = 0.15
			end
			k.box("CascadaNieve", V(12.6, 0.8, 5.4), 0, 16.4, -3, rgb(232, 236, 242), M.Snow)
		end
	end
	-- cristales de hielo y muñecos de nieve
	for i = 1, 6 do
		local p = C.sitio(rng:NextNumber(-18, 18), rng:NextNumber(320, 440), 2, 6)
		if p then
			if i <= 2 then
				C.d("muneco_nieve", CFrame.lookAt(p, Lobby.ORIGIN * V(1, 0, 1) + V(0, p.Y, 0)), { scale = rng:NextNumber(1.1, 1.4), yaw = 0, detail = 1 })
			else
				cristalesHielo(H, C.g, p, rng, rng:NextNumber(1, 1.4))
			end
		end
	end
end

----------------------------------------------------------------------
-- EL RELLENO DE LOS CLAROS GRANDES
----------------------------------------------------------------------
--[[
	(21/11/2026, visto desde arriba con Play: aun con las escenas quedaban
	claros enormes) Se recorre la zona en rejilla, en orden barajado, y
	donde hay un claro de más de RELLENO_HUECO studs alrededor se pone un
	grupito propio de la zona (de los de abajo, por turnos, para que no se
	repita el mismo dos veces seguidas). Cada grupo aparta su sitio: los
	siguientes ya no caen encima, y quedan claros más pequeños (para
	pasear y para los animales), no vacíos enormes.
]]
local RELLENO_HUECO = 10
local RELLENO_MAX = 10

local function arboles(C, p, n, poner)
	local rng = C.rng
	for i = 1, n do
		local a = (i / n) * math.pi * 2 + rng:NextNumber(-0.5, 0.5)
		local d = n == 1 and 0 or rng:NextNumber(3.5, 5.5)
		poner(p + V(math.cos(a) * d, 0, math.sin(a) * d))
	end
end

local R = {}
R.granja = {
	function(C, p) -- una arboleda
		arboles(C, p, 3, function(q)
			C.d(C.rng:NextNumber() < 0.6 and "roble" or "abedul", CFrame.new(q), { scale = C.rng:NextNumber(1.3, 1.7), detail = 1 })
		end)
	end,
	function(C, p) -- pacas de heno apiladas
		local m = C.modelo("Pacas")
		local k = kitEn(C.H, m, C.kit(p, nil, C.rng:NextNumber(0, 6)))
		C.H.hayBale(k, -1.5, 1.1, 0, 0)
		C.H.hayBale(k, 1.5, 1.1, 0, 0)
		C.H.hayBale(k, 0, 3.3, 0, 0.1)
		C.H.hayBale(k, 3.5, 1.1, 3, math.rad(80))
	end,
	function(C, p) -- un macizo de flores con arbustos
		C.d("arbusto_flores", CFrame.new(p), { scale = 1.4, detail = 1 })
		C.d("tulipanes", CFrame.new(p + V(3, 0, 1)), { scale = 1.2, detail = 1 })
		C.d("margaritas", CFrame.new(p + V(-2.5, 0, 2)), { scale = 1.2, detail = 1 })
	end,
	function(C, p) -- un abrevadero con un árbol
		local m = C.modelo("Abrevadero")
		local k = kitEn(C.H, m, C.kit(p))
		k.box("AbrevaderoCaja", V(5, 1.4, 1.8), 0, 0.7, 2, rgb(120, 88, 60), M.WoodPlanks, true)
		local agua = k.box("AbrevaderoAgua", V(4.4, 0.2, 1.2), 0, 1.25, 2, rgb(96, 140, 160), M.Glass)
		agua.Transparency = 0.3
		C.d("roble", CFrame.new(p + C.tangente(p) * 4), { scale = 1.5, detail = 1 })
	end,
}
R.otono = {
	function(C, p)
		arboles(C, p, 3, function(q)
			C.d(C.rng:NextNumber() < 0.8 and "arbol_otono" or "abedul", CFrame.new(q), { scale = C.rng:NextNumber(1.4, 1.9), palette = "otono" })
		end)
		C.d("monton_hojas", CFrame.new(p), { scale = 1.2, palette = "otono", detail = 1 })
	end,
	function(C, p) -- rocas con musgo y setas
		C.d("roca_musgo", CFrame.new(p), { scale = 1.6, palette = "otono" })
		C.d("hongos", CFrame.new(p + V(2.5, 0, 2)), { scale = 1.1, palette = "otono", detail = 1 })
		C.d("roca", CFrame.new(p + V(-3, 0, -1)), { scale = 1, palette = "otono", detail = 1 })
	end,
	function(C, p) -- tronco caído y tocón
		C.d("tronco", CFrame.new(p) * CFrame.Angles(0, C.rng:NextNumber(0, 6), 0), { scale = 1.4, palette = "otono", yaw = 0 })
		C.d("tocon", CFrame.new(p + V(3, 0, 2.5)), { scale = 1.2, palette = "otono" })
		C.d("monton_hojas", CFrame.new(p + V(-3, 0, 2)), { scale = 1, palette = "otono", detail = 1 })
	end,
	function(C, p) -- un árbol grande solo, con calabazas
		C.d("arbol_otono", CFrame.new(p), { scale = 2.2, palette = "otono" })
		C.d("calabaza", CFrame.new(p + V(3.5, 0, 0)), { scale = 1 })
	end,
}
R.bambu = {
	function(C, p) -- un bambuzal
		arboles(C, p, 3, function(q)
			C.d("bambu", CFrame.new(q), { scale = C.rng:NextNumber(1.3, 1.8), detail = 1 })
		end)
	end,
	function(C, p) -- cerezo con roca y farol
		C.d("cerezo", CFrame.new(p), { scale = 1.6, palette = "sakura" })
		C.d("roca_musgo", CFrame.new(p + V(3.5, 0, 1)), { scale = 1, palette = "sakura", detail = 1 })
		C.d("farol_japones", CFrame.new(p + V(-3.5, 0, 2)), { scale = 1.1 })
	end,
	function(C, p) -- un macizo de lavanda y arbustos
		C.d("arbusto", CFrame.new(p), { scale = 1.4, detail = 1 })
		C.d("lavanda", CFrame.new(p + V(3, 0, 0)), { scale = 1.3, detail = 1 })
		C.d("lavanda", CFrame.new(p + V(-2.5, 0, 2)), { scale = 1.2, detail = 1 })
	end,
}
R.selva = {
	function(C, p) -- dos árboles de selva
		arboles(C, p, 2, function(q)
			BV.arbolSelva(C.H, C.g, q, C.rng:NextNumber(13, 18), C.rng)
		end)
	end,
	function(C, p) -- helechos y hojas gigantes
		C.d("helecho", CFrame.new(p), { scale = 1.5, palette = "tropical" })
		hojaGigante(C.H, C.g, p + V(3, 0, 2), C.rng)
		hojaGigante(C.H, C.g, p + V(-3, 0, -1.5), C.rng)
	end,
	function(C, p) -- roca con musgo y palmera
		C.d("roca_musgo", CFrame.new(p), { scale = 1.8, palette = "tropical" })
		C.d("palmera", CFrame.new(p + V(4, 0, 1)), { scale = 1.5, palette = "tropical" })
	end,
}
R.oeste = {
	function(C, p) -- cactus y una roca
		C.d("saguaro", CFrame.new(p), { scale = 1.6, palette = "desierto" })
		C.d("nopal", CFrame.new(p + V(3, 0, 2)), { scale = 1.3, palette = "desierto" })
		C.d("roca", CFrame.new(p + V(-3, 0, -1)), { scale = 1.4, palette = "desierto", detail = 1 })
	end,
	function(C, p) -- barriles y una rueda de carro
		local m = C.modelo("Barriles")
		local k = kitEn(C.H, m, C.kit(p, nil, C.rng:NextNumber(0, 6)))
		for i, q in ipairs({ { 0, 0 }, { 1.5, 0.3 }, { 0.7, 1.4 } }) do
			local b = k.cyl("Barril", 1.6, 1.4, q[1], 0.8, q[2], rgb(120, 84, 56):Lerp(rgb(0, 0, 0), i * 0.04), M.WoodPlanks, true)
			b.CFrame = k.at(q[1], 0.8, q[2]) * CFrame.Angles(0, 0, math.rad(90))
		end
		local r = k.cyl("RuedaCarro", 0.3, 3, -2.5, 1.2, 0, rgb(96, 68, 46), M.Wood, true)
		r.CFrame = k.at(-2.5, 1.2, 0) * CFrame.Angles(0, 0, math.rad(75))
	end,
	function(C, p) -- árbol seco con piedras
		C.d("arbol_seco", CFrame.new(p), { scale = 1.6, palette = "desierto" })
		C.d("piedras", CFrame.new(p + V(2.5, 0, 2)), { scale = 1.3, palette = "desierto", detail = 1 })
	end,
}
R.desierto = {
	function(C, p) -- cactus bola y rocas
		C.d("cactus_bola", CFrame.new(p), { scale = 1.4, palette = "desierto" })
		C.d("roca", CFrame.new(p + V(3, 0, 1)), { scale = 1.6, palette = "desierto", detail = 1 })
		C.d("cactus_bola", CFrame.new(p + V(-2, 0, 2.5)), { scale = 1, palette = "desierto" })
	end,
	function(C, p) -- un árbol seco con piedras
		C.d("arbol_seco", CFrame.new(p), { scale = 1.5, palette = "desierto" })
		C.d("piedras", CFrame.new(p + V(2.5, 0, 2)), { scale = 1.2, palette = "desierto", detail = 1 })
	end,
	function(C, p) -- una columna rota caída
		local m = C.modelo("ColumnaRota")
		local k = kitEn(C.H, m, C.kit(p, nil, C.rng:NextNumber(0, 6)))
		k.box("ColumnaBase", V(2.6, 0.8, 2.6), 0, 0.4, 0, rgb(196, 172, 130), M.Sandstone, true)
		k.cyl("ColumnaTrozo", 2.6, 1.7, 0, 2.1, 0, rgb(206, 182, 140), M.Sandstone, true)
		local c = k.cyl("ColumnaTumbada", 4.5, 1.6, 3.5, 0.8, 1, rgb(206, 182, 140), M.Sandstone, true)
		c.CFrame = k.at(3.5, 0.8, 1) * CFrame.Angles(0, 0.6, 0)
	end,
}
R.sabana = {
	function(C, p) -- un baobab
		C.d("baobab", CFrame.new(p), { scale = 1.5, palette = "desierto", detail = 1 })
	end,
	function(C, p) -- pasto alto
		arboles(C, p, 4, function(q)
			C.d("pasto_alto", CFrame.new(q), { scale = C.rng:NextNumber(1.3, 1.8), palette = "desierto", detail = 1 })
		end)
	end,
	function(C, p) -- roca y arbusto
		C.d("roca", CFrame.new(p), { scale = 1.8, palette = "desierto", detail = 1 })
		C.d("arbusto", CFrame.new(p + V(3, 0, 1.5)), { scale = 1.3, palette = "desierto", detail = 1 })
	end,
	function(C, p) -- árbol seco
		C.d("arbol_seco", CFrame.new(p), { scale = 1.7, palette = "desierto" })
	end,
}
R.invierno = {
	function(C, p) -- abetos nevados
		arboles(C, p, 3, function(q)
			C.H.blockFir(C.g, q, C.rng:NextNumber(10, 15), true, C.rng)
		end)
	end,
	function(C, p) -- cristales de hielo y roca
		cristalesHielo(C.H, C.g, p, C.rng, 1.2)
		C.d("roca", CFrame.new(p + V(3, 0, 1)), { scale = 1.3, detail = 1 })
	end,
	function(C, p) -- un montón de nieve con piedras apiladas
		local m = C.modelo("MontonNieve")
		local k = kitEn(C.H, m, C.kit(p, nil, C.rng:NextNumber(0, 6)))
		k.box("Nieve", V(5, 1.2, 3.6), 0, 0.5, 0, rgb(232, 236, 242), M.Snow, true)
		k.box("Nieve", V(3, 1, 2.4), 0.6, 1.4, 0.2, rgb(236, 240, 246), M.Snow, true)
		C.d("cairn", CFrame.new(p + V(3.5, 0, 1)), { scale = 1.2 })
	end,
}

local function rellenar(C, Lobby)
	local lista = R[C.b.id]
	if not lista then
		return
	end
	local ring = Lobby.BIOME_RING
	local puntos = {}
	for r = ring.inner + 14, ring.outer - 26, 13 do
		local paso = math.deg(13 / r)
		local deg = -19
		while deg <= 19 do
			table.insert(puntos, { deg, r })
			deg += paso
		end
	end
	-- barajados (con el azar de la zona: siempre igual)
	for i = #puntos, 2, -1 do
		local j = C.rng:NextInteger(1, i)
		puntos[i], puntos[j] = puntos[j], puntos[i]
	end
	local n = 0
	for _, q in ipairs(puntos) do
		if n >= RELLENO_MAX then
			break
		end
		local p = C.H.bp(C.b, q[1], q[2])
		if Lobby.biomeAt(p) == C.b and C.H.free(C.taken, p, RELLENO_HUECO) then
			n += 1
			table.insert(C.taken, { p, 7 })
			lista[(n - 1) % #lista + 1](C, V(p.X, Lobby.BIOME_Y, p.Z))
		end
	end
	return n
end

--[[
	LAS LOMAS (21/11/2026, segunda vuelta: el suelo de cada zona era una mesa
	plana). Bultos suaves de TERRENO, del material de la zona, en los claros
	que quedan libres al final (lejos de todo lo construido: nada queda
	enterrado ni flotando). En el desierto son dunas largas y más altas; en
	el invierno, ventisqueros. Los animales las suben (miran la altura del
	terreno) y el pasto del terreno crece encima.
]]
local LOMAS = {
	granja = { mat = Enum.Material.Grass, n = 9, alto = { 2.2, 3.4 } },
	otono = { mat = Enum.Material.LeafyGrass, n = 9, alto = { 2, 3.2 } },
	bambu = { mat = Enum.Material.Grass, n = 8, alto = { 1.8, 3 } },
	selva = { mat = Enum.Material.Grass, n = 8, alto = { 2.4, 3.6 } },
	oeste = { mat = Enum.Material.Sandstone, n = 7, alto = { 1.8, 3 } },
	desierto = { mat = Enum.Material.Sand, n = 12, alto = { 3, 4 }, largo = true },
	sabana = { mat = Enum.Material.Mud, n = 8, alto = { 1.6, 2.6 } },
	invierno = { mat = Enum.Material.Snow, n = 10, alto = { 2.2, 3.4 }, largo = true },
}
local function lomas(C, Lobby)
	local d = LOMAS[C.b.id]
	if not (d and C.H.tfill) then
		return 0
	end
	local ring = Lobby.BIOME_RING
	local n = 0
	for _ = 1, 160 do
		if n >= d.n then
			break
		end
		local deg = C.rng:NextNumber(-19, 19)
		local r = C.rng:NextNumber(ring.inner + 16, ring.outer - 22)
		local p = C.H.bp(C.b, deg, r)
		local R = C.rng:NextNumber(11, 16)
		local h = C.rng:NextNumber(d.alto[1], d.alto[2])
		-- lo que ocupa a ras de suelo
		local pie = math.sqrt(2 * R * h - h * h)
		local largo = d.largo and C.rng:NextNumber(1.4, 1.9) or 1
		if Lobby.biomeAt(p) == C.b and C.H.free(C.taken, p, pie * largo + 3) then
			n += 1
			table.insert(C.taken, { p, pie * largo })
			if d.largo then
				-- una duna: tres bolas en fila, la del medio más alta
				local t = C.tangente(p)
				for k = -1, 1 do
					local hk = h * (k == 0 and 1 or 0.7)
					local q = p + t * (k * pie * 0.7)
					C.H.tfill("FillBall", Vector3.new(q.X, Lobby.BIOME_Y + hk - R, q.Z), R, d.mat)
				end
			else
				C.H.tfill("FillBall", Vector3.new(p.X, Lobby.BIOME_Y + h - R, p.Z), R, d.mat)
			end
		end
	end
	return n
end

--[[
	LA LADERA DEL FONDO (21/11/2026, segunda vuelta: cada zona acababa en un
	muro gris de peñascos). Una pendiente de TERRENO, del material de la
	zona, que sube desde detrás del bosque del fondo hasta media altura de
	los peñascos: la zona termina en una colina con árboles, no en una pared.
	Se aparta de las lagunas, de los sitios y del portal de los noobs (ahí
	empieza más atrás o no se pone).
]]
local LADERA_MAT = {
	granja = Enum.Material.Grass, otono = Enum.Material.LeafyGrass, bambu = Enum.Material.Grass,
	selva = Enum.Material.Grass, oeste = Enum.Material.Sandstone, desierto = Enum.Material.Sand,
	sabana = Enum.Material.Mud, invierno = Enum.Material.Snow,
}
local function ladera(C, Lobby)
	if not C.H.tfill then
		return
	end
	local b = C.b
	-- (22/11/2026) al nuevo borde de la zona (antes 471 y 453, a mano)
	local FIN, ALTO = Lobby.BIOME_RING.outer + 5, 14
	local INICIO = FIN - 18
	local paso = 1.5
	local deg = -22.5 + paso / 2
	while deg < 22.5 do
		local inicio = INICIO
		local p = C.H.bp(b, deg, inicio)
		-- lagunas y sitios de la zona: la ladera empieza detrás de ellos
		for _, l in ipairs(Lobby.LAGOONS or {}) do
			if l[1] == b.id then
				local c = C.H.bp(b, l[2], l[3])
				local dAng = math.abs(math.rad(deg - l[2])) * l[3]
				if dAng < l[4] + 6 then
					inicio = math.max(inicio, l[3] + l[4] + 4)
				end
				local _ = c
			end
		end
		for _, lm in pairs(Lobby.LANDMARKS) do
			if lm[1] == b.id and (lm[4] or 0) > 0 then
				local dAng = math.abs(math.rad(deg - lm[2])) * lm[3]
				if dAng < lm[4] + 4 then
					inicio = math.max(inicio, lm[3] + lm[4] + 3)
				end
			end
		end
		-- el portal de los noobs (b.angle + 12, pegado al borde): sin ladera
		local portal = math.abs(deg - 12) < 3.5
		local fondo = FIN - inicio
		if not portal and fondo >= 6 then
			local alto = ALTO * fondo / (FIN - INICIO)
			local mid = (inicio + FIN) / 2
			local c = C.H.bp(b, deg, mid, Lobby.BIOME_Y + alto / 2)
			local hacia = C.H.bp(b, deg, mid - 10, Lobby.BIOME_Y + alto / 2)
			local ancho = 2 * math.pi * FIN * paso / 360 + 1.5
			C.H.tfill("FillWedge", CFrame.lookAt(c, hacia), Vector3.new(ancho, alto, fondo), LADERA_MAT[b.id])
		end
		deg += paso
	end
end

--[[
	LOS PRADOS (21/11/2026, cuarta vuelta: "sigue con la sabana y lo demás").
	Matas de hierbas finas de cubitos (tres tallos inclinados por mata), en
	corros de 10 a 14 matas por los claros: en la SABANA, pasto dorado alto
	(la llanura era tierra pelada); en la GRANJA, prado de flores silvestres
	(blancas, amarillas, lilas). Los animales pasan por en medio
	("Atravesable": no cuentan en el mapa de obstáculos).
]]
local PRADOS = {
	sabana = { corros = 22, tallo = { rgb(214, 180, 104), rgb(196, 160, 88), rgb(226, 196, 124) }, alto = { 1.8, 3 } },
	granja = { corros = 9, tallo = { rgb(96, 138, 70), rgb(110, 150, 76) }, alto = { 2.1, 2.9 },
		flor = { rgb(240, 236, 226), rgb(236, 200, 80), rgb(186, 150, 210), rgb(226, 110, 96) } },
	oeste = { corros = 6, tallo = { rgb(176, 150, 96), rgb(160, 130, 82) }, alto = { 1, 1.6 } },
	-- (21/11/2026, quinta vuelta: "sigue con las demás zonas")
	-- el otoño: alfombras de hojas caídas en el suelo (planas, sin tallo)
	otono = { corros = 12, hojas = { rgb(198, 104, 52), rgb(214, 160, 70), rgb(156, 64, 44), rgb(176, 120, 60) } },
	-- el bambú: hierba fina con flores rosas y blancas, bajas y delicadas
	bambu = { corros = 8, tallo = { rgb(104, 140, 80), rgb(120, 152, 88) }, alto = { 2, 2.6 },
		flor = { rgb(240, 196, 206), rgb(246, 236, 236), rgb(222, 160, 182) } },
	-- la selva: flores tropicales sobre tallos altos
	selva = { corros = 8, tallo = { rgb(62, 104, 56), rgb(74, 118, 62) }, alto = { 2.4, 3.2 },
		flor = { rgb(214, 74, 62), rgb(236, 150, 50), rgb(170, 86, 170), rgb(240, 210, 70) } },
	-- el desierto: matas secas, pocas
	desierto = { corros = 5, tallo = { rgb(190, 166, 110), rgb(170, 146, 96) }, alto = { 0.9, 1.5 } },
	-- el invierno: hierba helada, blanquecina
	invierno = { corros = 7, tallo = { rgb(196, 214, 220), rgb(214, 226, 232), rgb(170, 190, 196) }, alto = { 1, 1.7 } },
}
local function prados(C, Lobby)
	local d = PRADOS[C.b.id]
	if not d then
		return 0
	end
	local ring = Lobby.BIOME_RING
	local m = C.modelo("Prados")
	local function tallo(pos, h, ang, inc, color)
		local p = Instance.new("Part")
		p.Name = "Hierba"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material = Enum.Material.SmoothPlastic
		p.Color = color
		p.Size = V(0.2, h, 0.2)
		p.CFrame = CFrame.new(pos) * CFrame.Angles(0, ang, 0) * CFrame.Angles(inc, 0, 0) * CFrame.new(0, h / 2 - 0.2, 0)
		p:SetAttribute("Atravesable", true)
		p.Parent = m
		return p
	end
	local n = 0
	for _ = 1, 200 do
		if n >= d.corros then
			break
		end
		local p = C.H.bp(C.b, C.rng:NextNumber(-19, 19), C.rng:NextNumber(ring.inner + 12, ring.outer - 24))
		if Lobby.biomeAt(p) == C.b and C.H.free(C.taken, p, 6) then
			n += 1
			table.insert(C.taken, { p, 5 })
			if d.hojas then
				for _ = 1, C.rng:NextInteger(24, 30) do
					local a, r = C.rng:NextNumber(0, math.pi * 2), math.sqrt(C.rng:NextNumber()) * 5
					local q = V(p.X + math.cos(a) * r, Lobby.BIOME_Y + C.rng:NextNumber(0.04, 0.16), p.Z + math.sin(a) * r)
					local h = Instance.new("Part")
					h.Name = "HojaSuelo"
					h.Anchored, h.CanCollide, h.CanQuery, h.CanTouch, h.CastShadow = true, false, false, false, false
					h.Material = Enum.Material.SmoothPlastic
					h.Color = d.hojas[C.rng:NextInteger(1, #d.hojas)]
					h.Size = V(C.rng:NextNumber(0.9, 1.3), 0.08, C.rng:NextNumber(0.55, 0.8))
					h.CFrame = CFrame.new(q) * CFrame.Angles(0, C.rng:NextNumber(0, 6.28), 0) * CFrame.Angles(C.rng:NextNumber(-0.15, 0.15), 0, C.rng:NextNumber(-0.15, 0.15))
					h:SetAttribute("Atravesable", true)
					h.Parent = m
				end
			end
			for _ = 1, (d.hojas and 0 or C.rng:NextInteger(10, 14)) do
				local a, r = C.rng:NextNumber(0, math.pi * 2), math.sqrt(C.rng:NextNumber()) * 5
				local q = V(p.X + math.cos(a) * r, Lobby.BIOME_Y, p.Z + math.sin(a) * r)
				local h = C.rng:NextNumber(d.alto[1], d.alto[2])
				local giro = C.rng:NextNumber(0, math.pi * 2)
				local col = d.tallo[C.rng:NextInteger(1, #d.tallo)]
				for k = 0, 2 do
					tallo(q, h * (k == 1 and 1 or 0.8), giro + k * 2.1, math.rad(C.rng:NextNumber(8, 22)), col)
				end
				if d.flor and C.rng:NextNumber() < 0.7 then
					local f = Instance.new("Part")
					f.Name = "Flor"
					f.Anchored, f.CanCollide, f.CanQuery, f.CanTouch, f.CastShadow = true, false, false, false, false
					f.Material = Enum.Material.SmoothPlastic
					f.Color = d.flor[C.rng:NextInteger(1, #d.flor)]
					f.Size = V(0.8, 0.35, 0.8)
					f.CFrame = CFrame.new(q + V(0, h + 0.05, 0)) * CFrame.Angles(0, giro, 0)
					f:SetAttribute("Atravesable", true)
					f.Parent = m
				end
			end
		end
	end
	return n
end

-- Arma lo nuevo de la zona b (después de lo de siempre, antes de la hilera
-- de rocas del borde). Su propio azar: no mueve nada de lo que ya había.
function BV.construir(group, b, index, taken, H, Lobby)
	local esc = E[b.id]
	if not esc then
		return
	end
	local rng = Random.new(51500 + index * 97)
	local m = Instance.new("Model")
	m.Name = "Vida_" .. b.id
	m.Parent = group
	local C = contexto(m, b, rng, taken, H, Lobby)
	esc(C, Lobby)
	-- (22/11/2026) dónde quedó cada escena (lo usan los noobs para sus
	-- actividades: la mina, el bazar, la casa de té...): por su nombre, el
	-- primero de cada uno, a ras del suelo
	BV.SITIOS[b.id] = BV.SITIOS[b.id] or {}
	for _, hijo in ipairs(m:GetChildren()) do
		if not BV.SITIOS[b.id][hijo.Name] and hijo.Name:match("^[%w_]+$") and (hijo:IsA("Model") or (hijo:IsA("BasePart") and hijo.Name:sub(1, 4) == "Casa")) then
			local ok, cf = pcall(function()
				return hijo:IsA("Model") and hijo:GetBoundingBox() or hijo.CFrame
			end)
			if ok and cf then
				BV.SITIOS[b.id][hijo.Name] = Vector3.new(cf.Position.X, Lobby.BIOME_Y, cf.Position.Z)
			end
		end
	end
	rellenar(C, Lobby)
	prados(C, Lobby)
	lomas(C, Lobby)
	ladera(C, Lobby)
end

return BV
