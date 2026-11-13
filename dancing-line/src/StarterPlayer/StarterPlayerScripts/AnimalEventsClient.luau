--[[
	LOS EVENTOS CON ANIMALES, del lado del cliente (08/10/2026). Los juega
	con la fauna de LobbyFauna (que vive solo en tu maquina) y cobra con
	el servidor (remoto AnimalEvent; las reglas, en AnimalEvents).

	  🐥 ¡Roba un pollito! (Granja): "Robar pollito" en un pollito. Te lo
	     llevas en la cabeza y su gallina te persigue, cada vez mas rapido y
	     con arrancones (💢). Aguanta 25 s sin que te alcance ni salir de la
	     granja: notas y el logro secreto "Ladron de pollitos".
	  🍯 La miel de la osa (Otoño): el tarro junto al campamento. La osa te
	     persigue 20 s.
	  🐷 ¡Cerditos escapados! (Granja): el saco de comida junto al barro.
	     Los tres cerdos salen disparados: atrapalos (45 s).
	  🐒 El mono ladron (Selva): el cesto de platanos delante del templo. Un
	     mono se lleva el platano dando brincos: alcanzalo (40 s).
	  🎋 Comida para el panda (Bambu): "Dar de comer" en un panda. Cuatro
	     brotes de bambu brillan por la zona: recogelos y vuelve (90 s).
	  🐪 El camellito perdido (Desierto): "¿Que te pasa?" en el primer
	     camello. Busca al camellito (❗), te sigue: llevalo a la caravana.
	  🐧 Carrera de pingüinos (Invierno): "¡Echar una carrera!" en un
	     pingüino. 3-2-1 y a la bandera del otro lado del lago helado.
	  📷 Safari (Sabana): la camara junto a la charca. Acercate a seis
	     animales distintos de la sabana para hacerles la foto (150 s).
	  🤠 Rodeo (Oeste): "Domar" en un mustang. Corre a su lado 8 s en total
	     mientras da vueltas (45 s).

	Arriba, un marcador con lo que toca, una barra y una X para dejarlo.
]]

local Players = game:GetService("Players")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local AnimalEvents = require(Modules:WaitForChild("AnimalEvents"))

local AnimalEventsClient = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

local SAFARI = { jirafa = true, elefante = true, elefantito = true, cebra = true, leona = true, leon = true, nu = true, avestruz = true, rinoceronte = true }

--[[
	ctx: { fauna, UI, gui, toast(texto), celebrate(info) }
]]
function AnimalEventsClient.start(ctx)
	local fauna = ctx.fauna
	local UI = ctx.UI
	local player = Players.LocalPlayer
	local remotes = Modules:WaitForChild("Remotes")
	local self = { current = nil }
	fauna.events = self

	local function server(...)
		local args = table.pack(...)
		local r = remotes:FindFirstChild("AnimalEvent")
		if not r then
			return nil
		end
		local ok, result = pcall(function()
			return r:InvokeServer(table.unpack(args, 1, args.n))
		end)
		return ok and result or nil
	end

	----------------------------------------------------------------
	-- El marcador

	local hud = Instance.new("Frame")
	hud.Name = "AnimalEventHud"
	hud.AnchorPoint = Vector2.new(0.5, 0)
	hud.Position = UDim2.new(0.5, 0, 0, 52)
	hud.Size = UDim2.new(0, 460, 0, 96)
	hud.BackgroundColor3 = Color3.new(1, 1, 1)
	hud.Visible = false
	hud.Parent = ctx.gui
	UI.corner(hud, 24)
	local hudStroke = UI.stroke(hud, UI.pastel.mint.lip, 3, 0)
	UI.fit(hud, 1280, 720, 0.6, 1)
	local function text(y, size, font)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Font = font
		l.TextSize = size
		l.TextWrapped = true
		l.TextColor3 = UI.pastel.mint.lip -- (12/11/2026) sobre blanco: oscura
		l.Position = UDim2.new(0, 16, 0, y)
		l.Size = UDim2.new(1, -80, 0, size + 8)
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.Parent = hud
		return l
	end
	local title = text(6, 21, UI.font.display)
	local info = text(32, 14, UI.font.bold)
	info.Size = UDim2.new(1, -80, 0, 34)
	local bar = Instance.new("Frame")
	bar.BackgroundColor3 = rgb(226, 232, 246)
	bar.Position = UDim2.new(0, 16, 1, -18)
	bar.Size = UDim2.new(1, -92, 0, 10)
	bar.Parent = hud
	UI.corner(bar, 5)
	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = UI.pastel.mint.lip
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.Parent = bar
	UI.corner(fill, 5)
	local quit = UI.tile(hud, { name = "Quit", icon = "✕", iconSize = 20, tint = "coral", width = UDim2.new(0, 46, 0, 48), radius = 18, shine = false })
	quit.AnchorPoint = Vector2.new(1, 0.5)
	quit.Position = UDim2.new(1, -10, 0.5, -2)

	local function show(t, i, progress, tint)
		hud.Visible = true
		title.Text = t
		info.Text = i or ""
		fill.Size = UDim2.new(math.clamp(progress or 0, 0, 1), 0, 1, 0)
		local p = UI.pastel[tint or "mint"]
		hudStroke.Color = p.lip
		fill.BackgroundColor3 = p.lip
	end

	-- Un destello blanco (las fotos del safari).
	local flash = Instance.new("Frame")
	flash.BackgroundColor3 = Color3.new(1, 1, 1)
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundTransparency = 1
	flash.ZIndex = 50
	flash.Parent = ctx.gui
	local function photoFlash()
		flash.BackgroundTransparency = 0.2
		task.spawn(function()
			for i = 1, 10 do
				task.wait(0.03)
				flash.BackgroundTransparency = 0.2 + i * 0.08
			end
		end)
	end

	----------------------------------------------------------------
	-- Accesorios (el tarro de miel, el cesto, el saco, la camara...)

	local props = Instance.new("Folder")
	props.Name = "AnimalEventProps"
	props.Parent = workspace
	local function part(model, size, cf, color, shape, material)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		if shape then
			p.Shape = shape
		end
		p.Parent = model
		return p
	end
	local function prop(name, at, build, action, objectText, onTrigger)
		local m = Instance.new("Model")
		m.Name = name
		local base = CFrame.new(at)
		local main = build(m, base)
		m.Parent = props
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = action
		prompt.ObjectText = objectText
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
		prompt.RequiresLineOfSight = false
		prompt.MaxActivationDistance = 9
		prompt.HoldDuration = 0
		prompt.Parent = main
		prompt.Triggered:Connect(onTrigger)
		local glow = Instance.new("PointLight")
		glow.Range = 8
		glow.Brightness = 0.8
		glow.Color = rgb(255, 230, 150)
		glow.Parent = main
		return m, main
	end
	local ground = (Lobby.BIOME_Y or 2.75) + 0.12
	local function towardPark(name, dist, side)
		local p = Lobby.landmark(name)
		local d = flat(Lobby.ORIGIN - p).Unit
		local s = Vector3.new(-d.Z, 0, d.X)
		local at = p + d * dist + s * (side or 0)
		return Vector3.new(at.X, ground, at.Z)
	end

	local honeyAt = towardPark("camp", 12, 7)
	local honey = prop("HoneyPot", honeyAt, function(m, base)
		part(m, Vector3.new(1.6, 0.3, 1.6), base * CFrame.new(0, 0.15, 0), rgb(150, 104, 70), nil, Enum.Material.WoodPlanks)
		local pot = part(m, Vector3.new(1.3, 1.3, 1.3), base * CFrame.new(0, 0.95, 0), rgb(240, 170, 50), Enum.PartType.Ball, Enum.Material.Glass)
		part(m, Vector3.new(0.9, 0.25, 0.9), base * CFrame.new(0, 1.62, 0), rgb(200, 80, 60), nil, Enum.Material.Fabric)
		part(m, Vector3.new(1.32, 0.2, 1.32), base * CFrame.new(0, 1.15, 0), rgb(255, 214, 90), Enum.PartType.Cylinder).CFrame = base * CFrame.new(0, 1.15, 0) * CFrame.Angles(0, 0, math.rad(90))
		return pot
	end, "Robar la miel", "Tarro de miel", function()
		self.begin("miel")
	end)
	local sackAt = towardPark("mud", 13, -5)
	prop("FeedSack", sackAt, function(m, base)
		local sack = part(m, Vector3.new(1.4, 1.8, 1.2), base * CFrame.new(0, 0.9, 0), rgb(214, 190, 140), nil, Enum.Material.Fabric)
		part(m, Vector3.new(1.45, 0.3, 1.25), base * CFrame.new(0, 1.5, 0), rgb(170, 140, 90), nil, Enum.Material.Fabric)
		part(m, Vector3.new(0.9, 0.2, 0.9), base * CFrame.new(0, 1.85, 0), rgb(240, 200, 90), Enum.PartType.Ball)
		return sack
	end, "Echar comida", "Saco de comida", function()
		self.begin("cerditos")
	end)
	local basketAt = towardPark("temple", 34, 8)
	prop("BananaBasket", basketAt, function(m, base)
		local basket = part(m, Vector3.new(2, 1, 2), base * CFrame.new(0, 0.5, 0), rgb(170, 120, 70), nil, Enum.Material.WoodPlanks)
		for i = 0, 4 do
			local a = i / 5 * math.pi * 2
			part(m, Vector3.new(0.3, 0.3, 1.1), base * CFrame.new(math.cos(a) * 0.45, 1.15, math.sin(a) * 0.45) * CFrame.Angles(0.3, a, 0.4), rgb(255, 220, 60))
		end
		return basket
	end, "Coger un plátano", "Cesto de plátanos", function()
		self.begin("mono")
	end)
	local cameraAt = towardPark("waterhole", 22, -6)
	prop("SafariCamera", cameraAt, function(m, base)
		for _, x in ipairs({ -0.5, 0.5 }) do
			part(m, Vector3.new(0.15, 2.4, 0.15), base * CFrame.new(x, 1.2, 0) * CFrame.Angles(0, 0, x * 0.4), rgb(60, 56, 60))
		end
		local cam = part(m, Vector3.new(1.4, 0.9, 0.8), base * CFrame.new(0, 2.6, 0), rgb(50, 50, 56))
		part(m, Vector3.new(0.6, 0.6, 0.5), base * CFrame.new(0, 2.6, -0.6), rgb(30, 30, 36), Enum.PartType.Cylinder).CFrame = base * CFrame.new(0, 2.6, -0.6) * CFrame.Angles(0, math.rad(90), 0)
		part(m, Vector3.new(0.3, 0.2, 0.3), base * CFrame.new(0.4, 3.12, 0.1), rgb(240, 60, 60))
		return cam
	end, "Empezar el safari", "Cámara de safari", function()
		self.begin("safari")
	end)

	-- Los "Acariciar" que cambian por un evento.
	local leadCamel = fauna.byKind.camello and fauna.byKind.camello[1]
	for _, a in ipairs(fauna.animals) do
		if a.prompt then
			if a.kind == "pollito" and a.mother then
				a.prompt.ActionText = "Robar pollito"
			elseif a.kind == "panda" then
				a.prompt.ActionText = "Dar de comer"
			elseif a == leadCamel then
				a.prompt.ActionText = "¿Qué te pasa?"
			elseif a.kind == "pinguino" then
				a.prompt.ActionText = "¡Echar una carrera!"
			elseif a.kind == "mustang" then
				a.prompt.ActionText = "Domar"
			end
		end
	end

	----------------------------------------------------------------
	-- Empezar y acabar

	local function playerPos()
		return fauna.player
	end
	local function inBiome(id)
		local p = playerPos()
		local b = p and Lobby.biomeAt(p)
		return b and b.id == id
	end

	-- Un tarro pequeño encima de tu cabeza (la miel robada).
	local carriedProp = nil

	local EV = {}

	function self.begin(id, a)
		if self.current then
			ctx.toast("Termina antes lo que estás haciendo.")
			return
		end
		local def = AnimalEvents.BY_ID[id]
		if not def or not playerPos() then
			return
		end
		if not inBiome(def.biome) then
			ctx.toast("Tienes que estar en " .. (Lobby.BIOME_BY_ID[def.biome] and Lobby.BIOME_BY_ID[def.biome].label or "su zona") .. ".")
			return
		end
		local ev = { id = id, def = def, t0 = os.clock(), a = a, data = {} }
		local okStart = EV[id].begin(ev)
		if okStart == false then
			return
		end
		self.current = ev
		task.spawn(server, "start", id)
		show(def.icon .. "  " .. def.name, def.how, 0)
	end

	local function finish(success, message)
		local ev = self.current
		if not ev then
			return
		end
		self.current = nil
		EV[ev.id].clean(ev, success)
		if carriedProp then
			carriedProp:Destroy()
			carriedProp = nil
		end
		show(ev.def.icon .. "  " .. ev.def.name, message, success and 1 or 0, success and "mint" or "coral")
		task.delay(3, function()
			if not self.current then
				hud.Visible = false
			end
		end)
		if success then
			task.spawn(function()
				local result = server("finish", ev.id)
				if typeof(result) == "table" and result.ok and (result.reward or 0) > 0 then
					ctx.celebrate({ icon = ev.def.icon, title = ev.def.name, subtitle = "¡Lo lograste!", notas = result.reward, tint = "mint" })
				elseif typeof(result) == "table" and result.wait then
					ctx.toast(string.format("¡Bien hecho! El próximo premio de este evento en %d:%02d.", result.wait // 60, math.floor(result.wait % 60)))
				else
					ctx.toast("¡Bien hecho!")
				end
			end)
		end
	end
	self.finish = finish

	function self.cancel()
		if self.current then
			finish(false, "Lo dejaste.")
		end
	end
	quit.MouseButton1Click:Connect(self.cancel)

	-- El evento de un animal, para el menu de Interactuar: texto y que hacer.
	function self.eventFor(a)
		if a.kind == "pollito" and a.mother then
			return "Robar pollito", function()
				self.begin("pollito", a)
			end
		elseif a.kind == "panda" then
			return "Buscarle bambú", function()
				self.begin("bambu", a)
			end
		elseif a == leadCamel then
			return "¿Qué te pasa?", function()
				self.begin("camellito", a)
			end
		elseif a.kind == "pinguino" then
			return "¡Echar una carrera!", function()
				self.begin("pinguinos", a)
			end
		elseif a.kind == "mustang" then
			return "Domar (rodeo)", function()
				self.begin("rodeo", a)
			end
		end
		return nil
	end

	-- Si se toca el animal de un evento: empezar ese evento.
	function self.prompt(a)
		if self.current then
			return false
		end
		if a.kind == "pollito" and a.mother then
			self.begin("pollito", a)
			return true
		elseif a.kind == "panda" then
			self.begin("bambu", a)
			return true
		elseif a == leadCamel then
			self.begin("camellito", a)
			return true
		elseif a.kind == "pinguino" then
			self.begin("pinguinos", a)
			return true
		elseif a.kind == "mustang" then
			self.begin("rodeo", a)
			return true
		end
		return false
	end

	local function near(a, d)
		local p = playerPos()
		return p and flat(p - a.pos).Magnitude < d
	end
	local function left(ev, seconds)
		return math.max(0, math.ceil(seconds - (os.clock() - ev.t0)))
	end

	----------------------------------------------------------------
	-- 🐥 EL POLLITO

	EV.pollito = {
		begin = function(ev)
			local chick, hen = ev.a, ev.a and ev.a.mother
			if not hen then
				return false
			end
			ev.data.chick, ev.data.hen = chick, hen
			chick.override = { kind = "carried" }
			fauna.say(chick, "😱", 2)
			hen.override = { kind = "chase", speed = 15.5, every = 4, burst = 24, burstLen = 0.9 }
			fauna.say(hen, "💢", 2)
		end,
		step = function(ev, now)
			local hen = ev.data.hen
			local t = now - ev.t0
			hen.override.speed = 15.5 + t * 0.12
			if not inBiome("granja") then
				return finish(false, "¡Saliste de la granja! La gallina recuperó a su pollito.")
			end
			if near(hen, 2.8) then
				return finish(false, "¡La gallina te alcanzó y recuperó a su pollito! 🐔")
			end
			if t >= 25 then
				return finish(true, "¡Aguantaste! Le devuelves el pollito a su mamá (¡qué susto!).")
			end
			show("🐥  ¡Roba un pollito!", string.format("¡Que no te alcance la gallina! Aguanta %d s", left(ev, 25)), t / 25, "butter")
		end,
		clean = function(ev, success)
			local chick, hen = ev.data.chick, ev.data.hen
			chick.override = nil
			local p = playerPos()
			if p then
				chick.pos = Vector3.new(p.X, ground, p.Z) + Vector3.new(2, 0, 0)
			end
			hen.override = nil
			fauna.say(hen, success and "😮" or "😤", 2)
			fauna.say(chick, "♪", 2)
		end,
	}

	----------------------------------------------------------------
	-- 🍯 LA MIEL DE LA OSA

	EV.miel = {
		begin = function(ev)
			local bear = fauna.byKind.oso and fauna.byKind.oso[1]
			if not bear then
				return false
			end
			ev.data.bear = bear
			bear.override = { kind = "chase", speed = 13.5, every = 4.5, burst = 21, burstLen = 1.1 }
			fauna.say(bear, "💢", 2)
			honey.Parent = nil
			-- El tarro, en tu cabeza.
			local m = Instance.new("Model")
			m.Name = "CarriedHoney"
			local pot = part(m, Vector3.new(0.9, 0.9, 0.9), CFrame.new(), rgb(240, 170, 50), Enum.PartType.Ball, Enum.Material.Glass)
			m.PrimaryPart = pot
			m.Parent = props
			carriedProp = m
		end,
		step = function(ev, now)
			local bear = ev.data.bear
			local t = now - ev.t0
			local p = playerPos()
			if carriedProp and p then
				carriedProp:PivotTo(CFrame.new(p + Vector3.new(0, 2.9, 0)))
			end
			if not inBiome("otono") then
				return finish(false, "¡Saliste del bosque! La osa recuperó su miel.")
			end
			if near(bear, 3.6) then
				return finish(false, "¡La osa te atrapó! 🐻 Se queda con su miel.")
			end
			if t >= 20 then
				return finish(true, "¡Escapaste con la miel! (Se la dejas en su sitio: es suya.)")
			end
			show("🍯  La miel de la osa", string.format("¡Corre! Aguanta %d s sin que te atrape", left(ev, 20)), t / 20, "peach")
		end,
		clean = function(ev, success)
			ev.data.bear.override = nil
			fauna.say(ev.data.bear, success and "😮" or "😋", 2)
			honey.Parent = props
		end,
	}

	----------------------------------------------------------------
	-- 🐷 LOS CERDITOS ESCAPADOS

	EV.cerditos = {
		begin = function(ev)
			local pigs = {}
			for _, pig in ipairs(fauna.byKind.cerdo or {}) do
				if pig.biome == "granja" then
					table.insert(pigs, pig)
					pig.override = { kind = "flee", speed = 13, calm = 45 }
					fauna.say(pig, "❗", 1.5)
				end
			end
			if #pigs == 0 then
				return false
			end
			ev.data.pigs, ev.data.caught = pigs, 0
		end,
		step = function(ev, now)
			for _, pig in ipairs(ev.data.pigs) do
				if pig.override and pig.override.kind == "flee" and near(pig, 3.4) then
					pig.override = { kind = "path", to = pig.home or pig.pos, speed = 7 }
					fauna.say(pig, "♪", 2)
					ev.data.caught += 1
				end
			end
			if ev.data.caught >= #ev.data.pigs then
				return finish(true, "¡Todos los cerditos de vuelta en el barro! 🐷")
			end
			if now - ev.t0 > 45 then
				return finish(false, "Se acabó el tiempo... los cerditos vuelven solos (y llenos de barro).")
			end
			show("🐷  ¡Cerditos escapados!", string.format("Atrapados: %d/%d  ·  ⏱ %d s", ev.data.caught, #ev.data.pigs, left(ev, 45)), ev.data.caught / #ev.data.pigs, "pink")
		end,
		clean = function(ev)
			for _, pig in ipairs(ev.data.pigs) do
				pig.override = nil
				if pig.home then
					pig.pos = Vector3.new(pig.home.X, ground, pig.home.Z) + Vector3.new(math.random(-3, 3), 0, math.random(-3, 3))
				end
			end
		end,
	}

	----------------------------------------------------------------
	-- 🐒 EL MONO LADRON

	EV.mono = {
		begin = function(ev)
			local best, bestD = nil, math.huge
			for _, m in ipairs(fauna.byKind.mono or {}) do
				local d = flat(m.pos - basketAt).Magnitude
				if d < bestD then
					best, bestD = m, d
				end
			end
			if not best then
				return false
			end
			-- Llega de un brinco, coge el platano y sale corriendo.
			best.pos = Vector3.new(basketAt.X, ground, basketAt.Z) + Vector3.new(3, 0, 0)
			best.override = { kind = "flee", speed = 15, calm = 60 }
			fauna.say(best, "🍌", 40)
			ev.data.monkey = best
		end,
		step = function(ev, now)
			local m = ev.data.monkey
			if near(m, 3.6) then
				return finish(true, "¡Lo pillaste! El mono te devuelve el plátano (y te lo pide con ojitos). 🙈")
			end
			if now - ev.t0 > 40 then
				return finish(false, "El mono se comió el plátano. 🐒")
			end
			show("🐒  El mono ladrón", string.format("¡Alcánzalo!  ·  ⏱ %d s", left(ev, 40)), (now - ev.t0) / 40, "lilac")
		end,
		clean = function(ev, success)
			ev.data.monkey.override = nil
			fauna.say(ev.data.monkey, success and "🙈" or "😋", 2)
		end,
	}

	----------------------------------------------------------------
	-- 🎋 COMIDA PARA EL PANDA

	EV.bambu = {
		begin = function(ev)
			local panda = ev.a
			panda.override = { kind = "stay" }
			fauna.say(panda, "🥺", 3)
			local shoots = {}
			for i = 1, 4 do
				local at
				for _ = 1, 20 do
					at = fauna.spotIn("bambu", 14)
					if flat(at - panda.pos).Magnitude > 25 then
						break
					end
				end
				local m = Instance.new("Model")
				m.Name = "BambooShoot"
				local base = CFrame.new(at.X, ground, at.Z)
				local stem = part(m, Vector3.new(0.4, 2.2, 0.4), base * CFrame.new(0, 1.1, 0), rgb(130, 220, 100), nil, Enum.Material.Neon)
				part(m, Vector3.new(1, 0.08, 0.35), base * CFrame.new(0.4, 2, 0) * CFrame.Angles(0, 0, 0.5), rgb(90, 200, 80))
				part(m, Vector3.new(1, 0.08, 0.35), base * CFrame.new(-0.4, 1.6, 0) * CFrame.Angles(0, 0, -0.5), rgb(90, 200, 80))
				local light = Instance.new("PointLight")
				light.Color = rgb(150, 255, 120)
				light.Range = 10
				light.Parent = stem
				local sparkle = Instance.new("ParticleEmitter")
				sparkle.Texture = "rbxasset://textures/particles/sparkles_main.dds"
				sparkle.Rate = 6
				sparkle.Lifetime = NumberRange.new(1, 1.6)
				sparkle.Speed = NumberRange.new(1, 2)
				sparkle.Size = NumberSequence.new(0.4, 0)
				sparkle.Color = ColorSequence.new(rgb(200, 255, 160))
				sparkle.LightEmission = 1
				sparkle.Parent = stem
				m.Parent = props
				shoots[i] = { model = m, at = at }
				local _ = i
			end
			ev.data.panda, ev.data.shoots, ev.data.got = panda, shoots, 0
		end,
		step = function(ev, now)
			for _, s in ipairs(ev.data.shoots) do
				if s.model.Parent and playerPos() and flat(playerPos() - s.at).Magnitude < 3.2 then
					s.model:Destroy()
					ev.data.got += 1
				end
			end
			local all = ev.data.got >= #ev.data.shoots
			if all and near(ev.data.panda, 6) then
				return finish(true, "¡Al panda le encanta! 🐼❤️")
			end
			if now - ev.t0 > 90 then
				return finish(false, "Se acabó el tiempo. El panda se durmió esperando. 💤")
			end
			show("🎋  Comida para el panda", all and string.format("¡Ya los tienes! Llévaselos al panda  ·  ⏱ %d s", left(ev, 90))
				or string.format("Brotes: %d/%d  ·  ⏱ %d s", ev.data.got, #ev.data.shoots, left(ev, 90)), ev.data.got / #ev.data.shoots, "mint")
		end,
		clean = function(ev, success)
			for _, s in ipairs(ev.data.shoots) do
				s.model:Destroy()
			end
			local panda = ev.data.panda
			panda.override = nil
			if success then
				fauna.say(panda, "❤️", 3)
				panda.happyUntil = os.clock() + 6
				panda.action = { kind = "eat", t0 = os.clock(), untilT = os.clock() + 10 }
			end
		end,
	}

	----------------------------------------------------------------
	-- 🐪 EL CAMELLITO PERDIDO

	EV.camellito = {
		begin = function(ev)
			local lead = ev.a
			fauna.say(lead, "😢", 3)
			local baby = ev.data.baby or self.baby
			if not baby then
				baby = fauna.spawn("camellito", "desierto", nil)
				self.baby = baby
			end
			-- Se pierde lejos de la caravana.
			local at
			for _ = 1, 30 do
				at = fauna.spotIn("desierto", 14)
				if flat(at - lead.pos).Magnitude > 70 then
					break
				end
			end
			baby.pos = Vector3.new(at.X, ground, at.Z)
			baby.mode = nil
			baby.override = { kind = "stay" }
			ev.data.baby, ev.data.lead, ev.data.found = baby, lead, false
		end,
		step = function(ev, now)
			local baby, lead = ev.data.baby, ev.data.lead
			if not ev.data.found then
				if math.floor(now) % 2 == 0 then
					fauna.say(baby, "❗", 1)
				end
				if near(baby, 6) then
					ev.data.found = true
					baby.override = { kind = "follow", dist = 3.5 }
					fauna.say(baby, "❤️", 2)
				end
			elseif flat(baby.pos - lead.pos).Magnitude < 10 then
				return finish(true, "¡El camellito vuelve con su familia! 🐪❤️")
			end
			if now - ev.t0 > 120 then
				return finish(false, "Se acabó el tiempo... (el camellito sabe volver solo, tranquilo).")
			end
			show("🐪  El camellito perdido", ev.data.found and string.format("¡Te sigue! Llévalo a la caravana  ·  ⏱ %d s", left(ev, 120))
				or string.format("Búscalo por el desierto (❗)  ·  ⏱ %d s", left(ev, 120)), ev.data.found and 0.5 or 0, "butter")
		end,
		clean = function(ev, success)
			local baby, lead = ev.data.baby, ev.data.lead
			baby.override = nil
			baby.mode = "follow"
			baby.leader = lead
			baby.offset = Vector3.new(3, 0, 1)
			if not success then
				baby.pos = lead.pos + Vector3.new(3, 0, 2)
			end
			fauna.say(lead, success and "❤️" or "😌", 2)
		end,
	}

	----------------------------------------------------------------
	-- 🐧 LA CARRERA DE PINGÜINOS

	EV.pinguinos = {
		begin = function(ev)
			local peng = ev.a
			local ice = Lobby.landmark("frozenLake")
			local dir = flat(ice - peng.pos)
			dir = dir.Magnitude > 2 and dir.Unit or Vector3.new(1, 0, 0)
			local finishAt = peng.pos + dir * 44
			finishAt = fauna.clampToBiome(peng, Vector3.new(finishAt.X, ground, finishAt.Z))
			ev.data.peng, ev.data.finishAt, ev.data.start = peng, finishAt, playerPos()
			peng.override = { kind = "stay" }
			-- La bandera de meta.
			local m = Instance.new("Model")
			m.Name = "RaceFlag"
			local base = CFrame.new(finishAt)
			part(m, Vector3.new(0.3, 7, 0.3), base * CFrame.new(0, 3.5, 0), rgb(240, 240, 240))
			part(m, Vector3.new(0.1, 1.8, 2.6), base * CFrame.new(0, 6, 1.3), rgb(230, 60, 60), nil, Enum.Material.Fabric)
			part(m, Vector3.new(5, 0.1, 5), base * CFrame.new(0, 0.2, 0), rgb(255, 214, 90), Enum.PartType.Cylinder, Enum.Material.Neon).CFrame = base * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90))
			m.Parent = props
			ev.data.flag = m
		end,
		step = function(ev, now)
			local t = now - ev.t0
			local peng = ev.data.peng
			if t < 3 then
				-- 3, 2, 1... sin moverse.
				if ev.data.start and playerPos() and flat(playerPos() - ev.data.start).Magnitude > 4 then
					return finish(false, "¡Salida falsa! Espera al ¡YA!")
				end
				fauna.say(peng, tostring(3 - math.floor(t)), 0.5)
				show("🐧  Carrera de pingüinos", string.format("Preparados... %d", 3 - math.floor(t)), 0, "sky")
				return
			end
			if not ev.data.go then
				ev.data.go = true
				peng.override = { kind = "path", to = ev.data.finishAt, speed = 17.5 }
				fauna.say(peng, "💨", 1.5)
			end
			if playerPos() and flat(playerPos() - ev.data.finishAt).Magnitude < 4 then
				return finish(true, "¡Ganaste al pingüino! 🏁")
			end
			if peng.override and peng.override.arrived then
				return finish(false, "¡El pingüino llegó primero! 🐧🏁")
			end
			if t > 25 then
				return finish(false, "Se acabó la carrera.")
			end
			local total = flat(ev.data.finishAt - (ev.data.start or ev.data.finishAt)).Magnitude
			local done = playerPos() and (1 - flat(ev.data.finishAt - playerPos()).Magnitude / math.max(total, 1)) or 0
			show("🐧  Carrera de pingüinos", "¡YA! ¡A la bandera roja!", done, "sky")
		end,
		clean = function(ev, success)
			ev.data.peng.override = nil
			fauna.say(ev.data.peng, success and "😮" or "😎", 2)
			if ev.data.flag then
				ev.data.flag:Destroy()
			end
		end,
	}

	----------------------------------------------------------------
	-- 📷 EL SAFARI

	EV.safari = {
		begin = function(ev)
			ev.data.got = {}
			ev.data.count = 0
		end,
		step = function(ev, now)
			local p = playerPos()
			if p then
				for _, a in ipairs(fauna.animals) do
					if SAFARI[a.kind] and not ev.data.got[a.kind] and flat(a.pos - p).Magnitude < 10 then
						ev.data.got[a.kind] = true
						ev.data.count += 1
						photoFlash()
						fauna.say(a, "📸", 2)
						ctx.toast(string.format("📸 ¡Foto: %s! (%d/6)", AnimalEvents.NAMES[a.kind] or a.kind, ev.data.count))
					end
				end
			end
			if ev.data.count >= 6 then
				return finish(true, "¡Álbum completo! Seis animales de la sabana. 📷")
			end
			if now - ev.t0 > 150 then
				return finish(false, string.format("Se acabó el tiempo: %d de 6 fotos.", ev.data.count))
			end
			show("📷  Safari", string.format("Fotos: %d/6 (acércate a cada animal)  ·  ⏱ %d s", ev.data.count, left(ev, 150)), ev.data.count / 6, "butter")
		end,
		clean = function() end,
	}

	----------------------------------------------------------------
	-- 🤠 EL RODEO

	EV.rodeo = {
		begin = function(ev)
			local horse = ev.a
			local center = horse.pos
			if not fauna.okSpot(horse, center) then
				center = fauna.spotIn("oeste", 24)
			end
			horse.override = { kind = "loop", center = center, radius = 15, speed = 15, dir = 1 }
			fauna.say(horse, "❗", 1.5)
			ev.data.horse, ev.data.held = horse, 0
		end,
		step = function(ev, now, dt)
			local horse = ev.data.horse
			if near(horse, 7) then
				ev.data.held += dt
				if math.floor(now * 2) % 2 == 0 then
					fauna.say(horse, "🤠", 0.5)
				end
			end
			if ev.data.held >= 8 then
				return finish(true, "¡Domaste al mustang! 🐎🤠")
			end
			if now - ev.t0 > 45 then
				return finish(false, "El mustang se cansó antes que tú. 🐎")
			end
			show("🤠  Rodeo", string.format("¡Corre a su lado!  ·  %.1f / 8 s  ·  ⏱ %d s", ev.data.held, left(ev, 45)), ev.data.held / 8, "peach")
		end,
		clean = function(ev, success)
			local horse = ev.data.horse
			horse.override = success and { kind = "stay", untilT = os.clock() + 4 } or nil
			if success then
				fauna.say(horse, "❤️", 3)
				horse.happyUntil = os.clock() + 4
			end
		end,
	}

	function self.step(now, dt)
		local ev = self.current
		if ev then
			EV[ev.id].step(ev, now, dt)
		end
	end

	return self
end

return AnimalEventsClient
