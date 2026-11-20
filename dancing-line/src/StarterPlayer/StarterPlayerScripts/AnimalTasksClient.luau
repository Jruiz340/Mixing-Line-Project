--[[
	LO QUE SE PUEDE HACER CON LOS ANIMALES (09/10/2026; el dueño: "la
	mayoria es acariciar y ya"). Cada animal de tierra tiene un boton
	"Interactuar" (E, o X del mando); abre un menu a la derecha con lo que
	se puede hacer con ese animal:

	  ❤️ Acariciar        a todos (algunos te siguen un rato)
	  🥕 Dar de comer     cada uno con lo suyo (zanahoria, heno, hueso,
	                      pescado, platano, bambu...): se lo come y ❤️
	  🪮 Cepillar         caballos, gatos, cerdos, elefantes...: brilla ✨
	  🥛 Ordeñar          las vacas: un cubo de leche a sus pies
	  🥚 Recoger huevos   las gallinas: un huevo en el nido
	  ✂️ Esquilar         las ovejas: se quedan sin lana un rato (y les
	                      vuelve a crecer)
	  🦴 Lanzar el palo   los perros: corren a por el y te lo traen
	  🐎 Montar           caballos, mustangs, camellos, elefantes y renos:
	                      vas encima y te lleva (Saltar o "Bajar" para
	                      bajarte)
	  + su evento, si tiene (robar un pollito, domar al mustang...)

	Cada tarea cuenta para los logros "Cuidador" (30 tareas) y "Jinete"
	(montar tres animales distintos) y da unas pocas notas (el servidor
	limita cuantas al dia: AnimalEvents.TASKS).
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local AnimalEvents = require(Modules:WaitForChild("AnimalEvents"))
local Lobby = require(Modules:WaitForChild("Lobby"))

local AnimalTasksClient = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
-- (16/11/2026) el clip propio del animal voxel para una tarea (comer de tu
-- mano, feliz, esquilada...). `act`: la acción de la IA que ya lo cubre,
-- para que LobbyFauna no la pise con la suya.
function AnimalTasksClient.clip(a, name, act)
	local an = a.anim
	if an and an:tiene(name) then
		pcall(an.accion, an, name)
		if act then
			a.vAct = act
		end
	end
end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

-- La comida de cada uno.
AnimalTasksClient.FOOD = {
	vaca = "🌾", caballo = "🥕", oveja = "🌾", cabra = "🌾", perro = "🦴", gato = "🐟", cerdo = "🍎", gallina = "🌽",
	ardilla = "🌰", erizo = "🍎", oso = "🍯", conejo = "🥕", panda = "🎋", ciervo = "🍃", tanuki = "🍎", mono = "🍌",
	tortuga = "🥬", capibara = "🍉", mustang = "🥕", longhorn = "🌾", camello = "🌾", fenec = "🫐", jirafa = "🍃",
	elefante = "🍉", cebra = "🌾", avestruz = "🌽", rinoceronte = "🍃", pinguino = "🐟", osopolar = "🐟", foca = "🐟",
	reno = "🥕", liebre = "🥕",
}
-- Lo que se monta y lo alto que vas (studs sobre el suelo, el lomo).
AnimalTasksClient.RIDE = { caballo = 26, mustang = 28, camello = 18, elefante = 14, reno = 24 }

local SIT_ANIM = { R15 = "rbxassetid://2506281703", R6 = "rbxassetid://178130996" }

function AnimalTasksClient.start(ctx)
	local fauna, UI, events = ctx.fauna, ctx.UI, ctx.events
	local player = Players.LocalPlayer
	local remotes = Modules:WaitForChild("Remotes")
	local self = { open = nil, riding = nil }
	-- (15/11/2026) que los demás vean el animal que montas (MountsClient)
	pcall(function()
		require(script.Parent:WaitForChild("MountsClient")).start()
	end)
	local function tellMount(kind)
		local r = remotes:FindFirstChild("Mount")
		if r then
			r:FireServer(kind)
		end
	end

	local function report(taskId, kind)
		task.spawn(function()
			local r = remotes:FindFirstChild("AnimalEvent")
			if not r then
				return
			end
			local ok, result = pcall(function()
				return r:InvokeServer("task", taskId, kind)
			end)
			if ok and typeof(result) == "table" and (result.reward or 0) > 0 then
				ctx.toast(string.format("+%d notas", result.reward))
			end
		end)
	end

	----------------------------------------------------------------
	-- El menu

	local panel = Instance.new("Frame")
	panel.Name = "AnimalMenu"
	panel.AnchorPoint = Vector2.new(1, 0.5)
	panel.Position = UDim2.new(1, -18, 0.5, 0)
	panel.Size = UDim2.new(0, 260, 0, 100)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.BackgroundColor3 = Color3.new(1, 1, 1)
	panel.Visible = false
	panel.Parent = ctx.gui
	UI.corner(panel, 22)
	UI.stroke(panel, UI.pastel.mint.lip, 3, 0)
	UI.fit(panel, 1280, 720, 0.6, 1)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 12), UDim.new(0, 12)
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
	pad.Parent = panel
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = panel
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Font = UI.font.display
	title.TextSize = 22
	title.TextColor3 = UI.pastel.mint.lip -- (12/11/2026) sobre blanco: oscura
	title.Size = UDim2.new(1, 0, 0, 28)
	title.LayoutOrder = 0
	title.Parent = panel
	local buttons = {}

	local function close()
		panel.Visible = false
		self.open = nil
	end
	self.close = close

	----------------------------------------------------------------
	-- Las tareas

	local function face(a)
		local p = fauna.player
		if p then
			local d = flat(p - a.pos)
			if d.Magnitude > 0.1 then
				a.yaw = math.atan2(-d.X, -d.Z)
			end
		end
	end

	local function prop(size, cf, color, shape, material)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		if shape then
			p.Shape = shape
		end
		p.Parent = workspace
		return p
	end
	local function groundAt(p)
		return Vector3.new(p.X, Lobby.groundY(p), p.Z)
	end

	local TASKS = {}
	TASKS.pet = { label = "Acariciar", icon = "❤️", tint = "pink", run = function(a)
		fauna.pet(a)
		report("pet", a.kind)
	end }
	TASKS.feed = { label = "Dar de comer", icon = "🥕", tint = "mint", run = function(a)
		local food = AnimalTasksClient.FOOD[a.kind] or "🍎"
		face(a)
		fauna.say(a, food, 2)
		a.override = { kind = "stay", untilT = os.clock() + 4 }
		a.action = { kind = "sniff", t0 = os.clock(), untilT = os.clock() + 3.5 }
		AnimalTasksClient.clip(a, "comer_mano", "sniff")
		task.delay(2.2, function()
			fauna.say(a, "❤️", 2)
			a.happyUntil = os.clock() + 5
		end)
		report("feed", a.kind)
	end }
	TASKS.brush = { label = "Cepillar", icon = "🪮", tint = "lilac", run = function(a)
		face(a)
		a.override = { kind = "stay", untilT = os.clock() + 3 }
		fauna.say(a, "✨", 2.5)
		a.happyUntil = os.clock() + 5
		AnimalTasksClient.clip(a, "feliz")
		local main = a.body.main
		if main then
			local sparkle = Instance.new("ParticleEmitter")
			sparkle.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			sparkle.Rate = 25
			sparkle.Lifetime = NumberRange.new(0.6, 1)
			sparkle.Speed = NumberRange.new(2, 4)
			sparkle.Size = NumberSequence.new(0.5, 0)
			sparkle.LightEmission = 1
			sparkle.Parent = main
			task.delay(2.2, function()
				sparkle.Enabled = false
				task.delay(1.5, function()
					sparkle:Destroy()
				end)
			end)
		end
		report("brush", a.kind)
	end }
	TASKS.milk = { label = "Ordeñar", icon = "🥛", tint = "sky", run = function(a)
		face(a)
		a.override = { kind = "stay", untilT = os.clock() + 4 }
		local at = groundAt(a.pos) + Vector3.new(0, 0.6, 0)
		local bucket = prop(Vector3.new(1.2, 1.2, 1.2), CFrame.new(at + Vector3.new(1.6, 0, 0)), rgb(170, 176, 190), Enum.PartType.Cylinder, Enum.Material.Metal)
		bucket.CFrame = CFrame.new(at + Vector3.new(1.6, 0, 0)) * CFrame.Angles(0, 0, math.rad(90))
		local milk = prop(Vector3.new(0.1, 1, 1), bucket.CFrame * CFrame.new(0.52, 0, 0), rgb(255, 255, 250))
		milk.Shape = Enum.PartType.Cylinder
		fauna.say(a, "🥛", 2.5)
		ctx.toast("🥛 ¡Un cubo de leche fresca!")
		task.delay(6, function()
			bucket:Destroy()
			milk:Destroy()
		end)
		report("milk", a.kind)
	end }
	TASKS.eggs = { label = "Recoger huevos", icon = "🥚", tint = "butter", run = function(a)
		local at = groundAt(a.pos) + Vector3.new(1.4, 0.35, 0)
		local egg = prop(Vector3.new(0.5, 0.65, 0.5), CFrame.new(at), rgb(250, 244, 230), Enum.PartType.Ball)
		local nest = prop(Vector3.new(0.3, 1.4, 1.4), CFrame.new(at - Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, 0, math.rad(90)), rgb(200, 170, 100), Enum.PartType.Cylinder, Enum.Material.Grass)
		fauna.say(a, "🥚", 2)
		ctx.toast("🥚 ¡Un huevo recién puesto!")
		TweenService:Create(egg, TweenInfo.new(1.2), { CFrame = CFrame.new(at + Vector3.new(0, 2.5, 0)), Transparency = 1 }):Play()
		task.delay(3, function()
			egg:Destroy()
			nest:Destroy()
		end)
		report("eggs", a.kind)
	end }
	TASKS.shear = { label = "Esquilar", icon = "✂️", tint = "cloud", run = function(a)
		if a.sheared then
			ctx.toast("Esta oveja ya está esquilada: deja que le crezca la lana.")
			return
		end
		face(a)
		a.override = { kind = "stay", untilT = os.clock() + 2.5 }
		a.sheared = true
		AnimalTasksClient.clip(a, "esquilada")
		local wool = {}
		for p in pairs(a.body.rest) do
			if p.Shape == Enum.PartType.Ball and p.Material == Enum.Material.Fabric then
				table.insert(wool, p)
				p.Transparency = 1
			end
		end
		fauna.say(a, "✂️", 2)
		ctx.toast("✂️ ¡Un saco de lana! (Le volverá a crecer.)")
		task.delay(90, function()
			for _, p in ipairs(wool) do
				p.Transparency = 0
			end
			a.sheared = false
		end)
		report("shear", a.kind)
	end }
	TASKS.fetch = { label = "Lanzar el palo", icon = "🦴", tint = "peach", run = function(a)
		local p = fauna.player
		if not p then
			return
		end
		local look = Vector3.new(-math.sin(fauna.playerYaw), 0, -math.cos(fauna.playerYaw))
		local land = groundAt(p + look * 18)
		local stick = prop(Vector3.new(0.3, 0.3, 2), CFrame.new(p + Vector3.new(0, 1, 0)), rgb(140, 100, 60), nil, Enum.Material.Wood)
		TweenService:Create(stick, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = CFrame.new(land + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 1, 0) }):Play()
		fauna.say(a, "❗", 1)
		a.override = { kind = "path", to = land, speed = (a.def.run or 12) }
		task.spawn(function()
			local t0 = os.clock()
			while a.override and a.override.kind == "path" and not a.override.arrived and os.clock() - t0 < 6 do
				task.wait(0.1)
			end
			stick:Destroy()
			fauna.say(a, "🦴", 3)
			a.override = { kind = "follow", dist = 2.5, untilT = os.clock() + 6 }
			a.happyUntil = os.clock() + 8
		end)
		report("fetch", a.kind)
	end }

	-- MONTAR: vas encima del animal (subes la cadera del personaje y te
	-- sientas) y el animal va debajo, contigo. Saltar te baja.
	local function dismount()
		local r = self.riding
		if not r then
			return
		end
		self.riding = nil
		tellMount(nil)
		if r.track then
			r.track:Stop(0.2)
		end
		if r.humanoid and r.humanoid.Parent then
			r.humanoid.HipHeight = r.hip
			r.humanoid.WalkSpeed = r.speed
		end
		if r.jumpConn then
			r.jumpConn:Disconnect()
		end
		r.animal.override = { kind = "stay", untilT = os.clock() + 2 }
		-- (19/11/2026) su caja de choque vuelve a chocar
		local m = r.animal.body and r.animal.body.model
		local choque = m and m:FindFirstChild("Choque")
		if choque then
			task.delay(1, function()
				choque.CanCollide = true
			end)
		end
		fauna.say(r.animal, "❤️", 2)
	end
	self.dismount = dismount
	TASKS.ride = { label = "Montar", icon = "🐎", tint = "butter", run = function(a)
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or self.riding then
			return
		end
		-- El lomo: lo alto del cuerpo (no de la cabeza).
		local o = a.body.o
		local back = o and (a.body.by + o.H * 0.5) or a.top * 0.7
		local r = { animal = a, humanoid = humanoid, hip = humanoid.HipHeight, speed = humanoid.WalkSpeed }
		humanoid.HipHeight = math.max(r.hip, back - 0.6)
		humanoid.WalkSpeed = AnimalTasksClient.RIDE[a.kind] or 22
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if animator then
			local anim = Instance.new("Animation")
			anim.AnimationId = humanoid.RigType == Enum.HumanoidRigType.R15 and SIT_ANIM.R15 or SIT_ANIM.R6
			pcall(function()
				r.track = animator:LoadAnimation(anim)
				r.track.Priority = Enum.AnimationPriority.Action
				r.track.Looped = true
				r.track:Play(0.2)
			end)
		end
		a.override = { kind = "ridden" }
		-- (19/11/2026) montado, su caja de choque no te empuja
		do
			local m = a.body and a.body.model
			local choque = m and m:FindFirstChild("Choque")
			if choque then
				choque.CanCollide = false
			end
		end
		r.jumpConn = humanoid.Jumping:Connect(function(on)
			if on then
				dismount()
			end
		end)
		self.riding = r
		tellMount(a.kind)
		ctx.toast("🐎 ¡Arre! Salta para bajarte.")
		report("ride", a.kind)
	end }

	-- Lo que se puede hacer con un animal (en orden).
	local function actionsFor(a)
		local out = { { id = "pet" } }
		for _, t in ipairs(a.def.tasks or {}) do
			if TASKS[t] then
				table.insert(out, { id = t })
			end
		end
		if not a.def.tasks and AnimalTasksClient.FOOD[a.kind] then
			table.insert(out, { id = "feed" })
		end
		local label, fn = nil, nil
		if events and events.eventFor then
			label, fn = events.eventFor(a)
		end
		if label then
			table.insert(out, { id = "event", label = label, run = fn })
		end
		return out
	end

	-- (16/11/2026) EL MENÚ DE ANIMALES v4 (diseño de Grok, AnimalesMenuV4):
	-- el retrato y el abanico de acciones bajo el pulgar, para el caballo,
	-- la vaca, la oveja y el perro. Solo salen las acciones que ese animal
	-- tiene de verdad (las demás se ocultan); si le falta la acción dorada
	-- (la principal), sigue el menú de antes. Sin esperas ni "hecho hoy"
	-- inventados: el servidor no los manda todavía.
	local V4_SPECIES = { caballo = "Caballo", vaca = "Vaca", oveja = "Oveja", perro = "Perro" }
	local V4_ACTION = {
		Acariciar = "pet", Comer = "feed", Cepillar = "brush", Montar = "ride",
		Ordenar = "milk", Esquilar = "shear", Traer = "fetch", Evento = "event",
	}
	local MenuV4, MenuV4Config = nil, nil
	pcall(function()
		local kit = Modules:WaitForChild("KitV4", 5)
		MenuV4 = require(kit:WaitForChild("AnimalesMenuV4"))
		MenuV4Config = require(kit:WaitForChild("AnimalesMenuV4Config"))
	end)
	self.v4open = false
	local function openV4(a)
		local especie = V4_SPECIES[a.kind]
		local info = especie and MenuV4 and MenuV4Config and MenuV4Config.Datos.Animales[especie]
		if not info then
			return false
		end
		local have = {}
		for _, act in ipairs(actionsFor(a)) do
			have[act.id] = act
		end
		if not have[V4_ACTION[info.principal]] then
			return false
		end
		local ocultas = {}
		for _, name in ipairs(info.acciones) do
			if name ~= "Evento" and not have[V4_ACTION[name]] then
				ocultas[name] = true
			end
		end
		local layer = require(script.Parent:WaitForChild("LobbyGames")).v4Layer()
		local ok = pcall(MenuV4.abrir, layer, {
			especie = especie,
			nombre = AnimalEvents.NAMES[a.kind] or especie,
			evento = have.event ~= nil,
			eventoTexto = have.event and have.event.label or nil,
			ocultas = ocultas,
		}, function(name)
			local act = have[V4_ACTION[name]]
			pcall(MenuV4.cerrar)
			self.v4open = false
			self.open = nil
			if not act then
				return
			end
			if act.run then
				act.run()
			else
				TASKS[act.id].run(a)
			end
		end, function()
			self.v4open = false
			self.open = nil
		end)
		if ok then
			self.v4open = true
			self.open = a
		end
		return ok
	end
	local oldClose = close
	close = function()
		oldClose()
		if self.v4open then
			self.v4open = false
			pcall(MenuV4.cerrar)
		end
	end
	self.close = close

	local function openFor(a)
		if openV4(a) then
			return
		end
		for _, b in ipairs(buttons) do
			b:Destroy()
		end
		buttons = {}
		title.Text = AnimalEvents.NAMES[a.kind] or a.kind
		for i, act in ipairs(actionsFor(a)) do
			local t = TASKS[act.id]
			local b = UI.tile(panel, {
				name = act.id, icon = act.id == "event" and "⭐" or t.icon, text = act.label or t.label, tint = act.id == "event" and "coral" or t.tint,
				layout = "row", width = UDim2.new(1, 0, 0, 48), radius = 16, textSize = 17, iconSize = 18, order = i, shine = false,
				onClick = function()
					close()
					if act.run then
						act.run()
					else
						t.run(a)
					end
				end,
			})
			table.insert(buttons, b)
		end
		panel.Visible = true
		UI.pop(panel, 0.9)
		self.open = a
	end

	fauna.onPrompt = function(a)
		if self.riding then
			return
		end
		if self.open == a and (panel.Visible or self.v4open) then
			close()
			return
		end
		openFor(a)
	end
	for _, a in ipairs(fauna.animals) do
		if a.prompt then
			a.prompt.ActionText = "Interactuar"
		end
	end

	-- Se cierra si te alejas o con Esc / B.
	task.spawn(function()
		while true do
			task.wait(0.25)
			if self.open and fauna.player and flat(fauna.player - self.open.pos).Magnitude > 14 then
				close()
			end
		end
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if (panel.Visible or self.v4open) and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then
			close()
		end
	end)

	-- Al irse a un nivel: bajarse y cerrar.
	function self.stop()
		close()
		dismount()
	end

	return self
end

return AnimalTasksClient
