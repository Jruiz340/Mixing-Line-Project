--[[
	LobbyGolems (18/11/2026): LOS 25 GOLEMS DE BIOMA de Grok (Animales/Golem,
	GolemsData y sus clips con personalidad) en el parque. El dueño: cada uno
	en su zona, "que igual en un futuro los vamos a usar en la historia".

	  - Cada golem vive cerca de la entrada de su zona (o de la zona que más
	    se le parece) y pasea despacio en un círculo pequeño con el cerebro
	    del motor (AnimalAnimator: mira al jugador, se sienta, duerme y se
	    despierta si llegas). El del Compás, el musical, en la plaza.
	  - El sitio lo busca solo, la primera vez, lejos de caminos, lagunas,
	    sitios de la zona y de lo que ya hay construido (siempre el mismo:
	    semilla fija por golem).
	  - "Saludar" (ProximityPrompt): saluda a su manera y se alegra.
	  - Para la historia: LobbyGolems.de(nombre) da { modelo, anim } y el
	    módulo Golem tiene estatua / despertar / hablar / emerger.

	LobbyGolems.start(padre) -> { setActive(on), de(nombre) }
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local Carpeta = Modules:WaitForChild("Animales")
local Golem = require(Carpeta:WaitForChild("Golem"))
local AA = require(Carpeta:WaitForChild("AnimalAnimator"))
local GolemsData = require(Carpeta:WaitForChild("GolemsData"))
-- (18/11/2026) sus sonidos: balbuceo al hablar, emotes, pisadas, ambiente
local GolemSonidos = nil
pcall(function()
	GolemSonidos = require(Carpeta:WaitForChild("Sonidos"):WaitForChild("GolemSonidos"))
end)
-- Lo que dice un golem al saludarle (balbucea, no habla ningún idioma).
-- Sin explicar reglas del juego (LORE §9, regla 6).
local SALUDOS_GOLEM = { "¡Hola, viajero!", "¡Qué alegría verte!", "¿Oyes el ritmo?", "Mmm… ¡hola!", "¡Buenas!" }

local LobbyGolems = {}
LobbyGolems.SALUDOS = SALUDOS_GOLEM

-- Dónde vive cada uno: la zona del parque ("plaza" = la plaza del centro).
LobbyGolems.ZONAS = {
	granja = { "primavera", "girasoles" },
	otono = { "otono", "hongos", "luciernagas" },
	bambu = { "bambu", "cerezo" },
	selva = { "selva", "manglar", "pantano", "ruinas", "arrecife" },
	oeste = { "oeste", "volcan" },
	desierto = { "desierto", "oasis", "playa" },
	sabana = { "sabana", "tormenta" },
	invierno = { "invierno", "glaciar", "aurora", "montana", "cristal" },
	plaza = { "compas" },
}
LobbyGolems.PASEO = 3 -- radio (studs) de su paseo: poco, para no salirse de su sitio

-- (18/11/2026) La novia, en la plaza: sitios a probar (ángulo, radio) en
-- el anillo de fuera, lejos del golem del Compás (137°) y de la palanca.
-- (mirado en Play: en 205° quedaba pegada a un farol que la tapaba; en
-- 225°/26 no hay nada a menos de 8,5 studs)
LobbyGolems.SITIOS_NOVIA = { { 225, 26 }, { 230, 24 }, { 315, 26 }, { 90, 26 } }
-- Lo que dice al hablarle (la primera, al saludar). Sin explicar reglas
-- del juego (LORE §9, regla 6): solo su forma de ser.
LobbyGolems.FRASES_NOVIA = {
	{ texto = "¡Hola! Qué bueno verte por aquí.", gesto = "saludar", emote = "corazon", quienEmote = "lado" },
	{ texto = "¡Mi afro está esponjosito!", gesto = "tocar_afro", emote = "nota", quienEmote = "pelo" },
	{ texto = "Mira, ¡se me posó en la mano!", gesto = "mirar_mariquita" },
	{ texto = "¿Bailamos un ratito?", gesto = "feliz", emote = "nota", quienEmote = "lado" },
	{ texto = "¡Esa canción me encanta!", gesto = "feliz" },
	{ texto = "Mmm… ¿y si me esponjo el afro otra vez?", tipo = "pensamiento", gesto = "timida" },
	{ texto = "¡bzz bzz!", quien = "lado", gesto = "mirar_mariquita" },
	{ texto = "Aquí arribita se está genial.", quien = "pelo", gesto = "tocar_afro" },
}

local function huella(nombre)
	local d = GolemsData["golem_" .. nombre]
	local s = d and d.totalSize or { 6, 8, 6 }
	return math.max(s[1], s[3]) / 2, s[2]
end

local function distSegmento(p, a, b)
	local ab = b - a
	local t = ab.Magnitude > 1e-6 and math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1) or 0
	return (p - (a + ab * t)).Magnitude
end

local function plano(v)
	return Vector3.new(v.X, 0, v.Z)
end

-- ¿Está libre de lo construido? (árboles, casas, faroles... no el suelo)
local function libreDePartes(p, R, alto, excluir)
	local params = OverlapParams.new()
	params.FilterDescendantsInstances = excluir
	params.FilterType = Enum.RaycastFilterType.Exclude
	local hits = workspace:GetPartBoundsInBox(CFrame.new(p + Vector3.new(0, alto / 2 + 0.8, 0)), Vector3.new(R * 2, alto, R * 2), params)
	for _, h in hits do
		if h.Transparency < 0.95 and h.Size.Magnitude > 0.6 then
			return false
		end
	end
	return true
end

local function sueloEn(p, excluir)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = excluir
	params.FilterType = Enum.RaycastFilterType.Exclude
	local r = workspace:Raycast(p + Vector3.new(0, 40, 0), Vector3.new(0, -80, 0), params)
	return r and r.Position.Y or p.Y
end

--[[
	Un sitio en la zona `id` para un golem de radio R (studs) y alto `alto`.
	El dueño (18/11/2026): "que estén en la entrada de la zona, no
	obstaculizando pero sí a un lado". Se prueba de dentro afuera: justo
	pasada la puerta (la cúpula acaba en 297), a un lado del camino de
	entrada, cada vez un poco más lejos, alternando el lado (`orden` = el
	puesto del golem en su zona).
]]
local function candidatosEntrada(b, radio, orden)
	local lista = {}
	local lado0 = (orden % 2 == 1) and 1 or -1
	for _, r in { 304, 310, 316, 324, 332, 342, 354 } do
		local rr = r + radio
		for _, extra in { 4, 8, 13, 19, 26 } do
			for _, lado in { lado0, -lado0 } do
				local lateral = radio + extra
				table.insert(lista, Lobby.polar(b.angle + lado * math.deg(lateral / rr), rr, Lobby.BIOME_Y))
			end
		end
	end
	return lista
end

local function sitioEnZona(id, nombre, R, alto, ocupados, excluir, orden)
	local b = Lobby.BIOME_BY_ID[id]
	local radio = R + LobbyGolems.PASEO
	local mejor = nil
	local _ = nombre
	for _, p in candidatosEntrada(b, radio, orden) do
		local ok = true
		for nom, l in Lobby.LANDMARKS do
			if l[1] == id and (plano(p) - plano(Lobby.landmark(nom))).Magnitude < (l[4] or 0) + radio + 3 then
				ok = false
				break
			end
		end
		if ok then
			for _, lg in Lobby.LAGOONS do
				if lg[1] == id then
					local c = Lobby.polar(b.angle + lg[2], lg[3], Lobby.BIOME_Y)
					if (plano(p) - plano(c)).Magnitude < lg[4] + radio + 4 then
						ok = false
						break
					end
				end
			end
		end
		if ok then
			for _, tramo in Lobby.TRAILS[id] or {} do
				for k = 1, #tramo - 1 do
					local a = plano(Lobby.polar(b.angle + tramo[k][1], tramo[k][2], 0))
					local c = plano(Lobby.polar(b.angle + tramo[k + 1][1], tramo[k + 1][2], 0))
					if distSegmento(plano(p), a, c) < radio + 4 then
						ok = false
						break
					end
				end
				if not ok then
					break
				end
			end
		end
		if ok then
			local portal = Lobby.noobPortal(id).Position
			if (plano(p) - plano(portal)).Magnitude < radio + 10 then
				ok = false
			end
		end
		if ok then
			for _, o in ocupados do
				if (plano(p) - plano(o)).Magnitude < radio + 12 then
					ok = false
					break
				end
			end
		end
		if ok and libreDePartes(p, radio, alto, excluir) then
			mejor = p
			break
		end
	end
	return mejor
end

-- En la plaza: en el anillo de fuera, a la izquierda de la salida (la
-- palanca de los cielos está a la derecha).
local function sitioEnPlaza(R, alto, excluir)
	-- (mirado en Studio: en 120° pisaba la base de un farol)
	for _, c in { { 137, 26 }, { 170, 23 }, { 145, 26 } } do
		local p = Lobby.polar(c[1], c[2], 0)
		if libreDePartes(p, R + 2, alto, excluir) then
			return p
		end
	end
	return Lobby.polar(137, 26, 0)
end

function LobbyGolems.start(padre)
	local carpeta = Instance.new("Folder")
	carpeta.Name = "Golems"
	carpeta.Parent = padre or workspace
	local gestor = AA.gestor()
	local lista = {}
	local porNombre = {}
	local self = { lista = lista }

	local function excluir()
		local ex = { carpeta, workspace.Terrain }
		for _, pl in Players:GetPlayers() do
			if pl.Character then
				table.insert(ex, pl.Character)
			end
		end
		local fauna = workspace:FindFirstChild("LobbyFauna")
		if fauna then
			table.insert(ex, fauna)
		end
		return ex
	end

	--[[
		(18/11/2026) LA NOVIA (paquete "personaje-novia-v2" del dueño: chica
		afro voxel con sus mariquitas). El dueño: "añádela en la zona del
		lobby; ya después le vamos a dar un trabajo en la historia". Vive en
		la plaza, pasea un poco, hace sus gestos (se esponja el afro, mira su
		mariquita...) y al hablarle dice algo en su burbuja de pergamino.
		Para la historia: self.de("novia") da { modelo, anim } y
		PersonajeNovia.decir/emote hacen hablar a ella o a sus mariquitas.
	]]
	task.spawn(function()
		local ok, err = pcall(function()
			local PN = require(Carpeta:WaitForChild("PersonajeNovia"))
			local ex = excluir()
			local p
			for _, c in LobbyGolems.SITIOS_NOVIA do
				local q = Lobby.polar(c[1], c[2], 0)
				if libreDePartes(q, 3.5, 6, ex) then
					p = q
					break
				end
			end
			p = p or Lobby.polar(LobbyGolems.SITIOS_NOVIA[1][1], LobbyGolems.SITIOS_NOVIA[1][2], 0)
			p = Vector3.new(p.X, sueloEn(p, ex), p.Z)
			local mira = Vector3.new(Lobby.ORIGIN.X, p.Y, Lobby.ORIGIN.Z)
			local modelo, anim = PN.crear(CFrame.lookAt(p, mira), carpeta, gestor)
			modelo.Name = "Novia"
			anim:cerebro({ centro = p, radio = 4, medio = "tierra" }, 1402)
			local raiz = modelo.PrimaryPart or modelo:FindFirstChildWhichIsA("BasePart")
			if raiz then
				local prompt = Instance.new("ProximityPrompt")
				prompt.Name = "NoviaPrompt"
				prompt.ObjectText = "Novia"
				prompt.ActionText = "Hablar"
				prompt.KeyboardKeyCode = Enum.KeyCode.E
				prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
				prompt.RequiresLineOfSight = false
				prompt.MaxActivationDistance = 10
				prompt.HoldDuration = 0
				prompt.UIOffset = Vector2.new(0, 18)
				prompt.Parent = raiz
				local rng = Random.new()
				local ocupado = false
				local turno = 0
				prompt.Triggered:Connect(function()
					if ocupado then
						return
					end
					ocupado = true
					turno += 1
					local char = Players.LocalPlayer.Character
					local hrp = char and char:FindFirstChild("HumanoidRootPart")
					if hrp then
						pcall(function()
							anim:mirar(hrp.Position)
						end)
					end
					-- la primera vez saluda; luego, una frase con su gesto
					local f = turno == 1 and LobbyGolems.FRASES_NOVIA[1] or LobbyGolems.FRASES_NOVIA[rng:NextInteger(2, #LobbyGolems.FRASES_NOVIA)]
					-- (mirado en Play: con el tiempo de serie se iba antes de poder leerla)
					pcall(PN.decir, modelo, f.quien or "novia", f.texto, { tipo = f.tipo, duracion = 2.6 + 0.06 * utf8.len(f.texto) })
					if f.emote then
						task.delay(1.2, function()
							pcall(PN.emote, modelo, f.quienEmote or "lado", f.emote)
						end)
					end
					pcall(function()
						anim:accion(f.gesto or "saludar")
					end)
					task.delay(4, function()
						ocupado = false
					end)
				end)
			end
			local g = { nombre = "novia", zona = "plaza", modelo = modelo, anim = anim, PN = PN }
			table.insert(lista, g)
			porNombre.novia = g
		end)
		if not ok then
			warn("[LobbyGolems] novia: " .. tostring(err))
		end
	end)

	-- se arman aparte (pedir cargar cada zona espera un poco): LobbyLife sigue
	task.spawn(function()
	local ocupados = {}
	local player = Players.LocalPlayer
	for zona, nombres in LobbyGolems.ZONAS do
		-- con StreamingEnabled lo lejano puede no estar cargado: se pide antes
		-- de mirar si el sitio está libre (si no, no se vería lo que estorba)
		pcall(function()
			local centro = zona == "plaza" and Lobby.ORIGIN or Lobby.polar(Lobby.BIOME_BY_ID[zona].angle, 320, Lobby.BIOME_Y)
			player:RequestStreamAroundAsync(centro, 8)
		end)
		for orden, nombre in nombres do
			local ok, err = pcall(function()
				local R, alto = huella(nombre)
				local ex = excluir()
				local p
				if zona == "plaza" then
					p = sitioEnPlaza(R, alto, ex)
				else
					p = sitioEnZona(zona, nombre, R, alto, ocupados, ex, orden)
				end
				if not p then
					warn("[LobbyGolems] sin sitio libre para " .. nombre .. " en " .. zona)
					return
				end
				table.insert(ocupados, p)
				p = Vector3.new(p.X, sueloEn(p, ex), p.Z)
				local mira = Vector3.new(Lobby.ORIGIN.X, p.Y, Lobby.ORIGIN.Z)
				local modelo, anim = Golem.crear(nombre, CFrame.lookAt(p, mira), carpeta, gestor)
				anim:cerebro({ centro = p, radio = LobbyGolems.PASEO, medio = "tierra" }, #lista + 7)
				if GolemSonidos then
					pcall(GolemSonidos.agregar, modelo, anim, nombre)
				end
				local d = GolemsData["golem_" .. nombre]
				-- Saludar: saluda a su manera y luego se alegra
				local raiz = modelo.PrimaryPart or modelo:FindFirstChildWhichIsA("BasePart")
				if raiz then
					local prompt = Instance.new("ProximityPrompt")
					prompt.Name = "GolemPrompt"
					prompt.ObjectText = d and d.nombre_es or ("Golem " .. nombre)
					prompt.ActionText = "Saludar"
					prompt.KeyboardKeyCode = Enum.KeyCode.E
					prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
					prompt.RequiresLineOfSight = false
					prompt.MaxActivationDistance = math.clamp(alto * 0.8 + 6, 9, 16)
					prompt.HoldDuration = 0
					prompt.UIOffset = Vector2.new(0, alto * 4)
					prompt.Parent = raiz
					local ocupado = false
					prompt.Triggered:Connect(function()
						if ocupado then
							return
						end
						ocupado = true
						if GolemSonidos then
							pcall(GolemSonidos.ding, modelo)
							local frases = LobbyGolems.SALUDOS
							pcall(GolemSonidos.decir, modelo, frases[math.random(1, #frases)], { duracion = 2.6 })
						end
						anim:accion("saludar", {
							alTerminar = function()
								anim:accion("feliz", {
									alTerminar = function()
										ocupado = false
									end,
								})
							end,
						})
						task.delay(8, function()
							ocupado = false
						end)
					end)
				end
				local g = { nombre = nombre, zona = zona, modelo = modelo, anim = anim }
				table.insert(lista, g)
				porNombre[nombre] = g
			end)
			if not ok then
				warn("[LobbyGolems] " .. nombre .. ": " .. tostring(err))
			end
			task.wait() -- de uno en uno, sin trabar el arranque
		end
	end

	end)

	-- de vez en cuando, un gesto suelto (cada uno a su ritmo)
	local rng = Random.new(1811)
	local proximo = {}
	local con
	local function conectar()
		con = RunService.Heartbeat:Connect(function()
			local t = os.clock()
			for _, g in lista do
				local cuando = proximo[g]
				if not cuando then
					proximo[g] = t + rng:NextNumber(6, 20)
				elseif t >= cuando then
					proximo[g] = t + rng:NextNumber(14, 32)
					if not g.anim.estadoReposo and not g.anim.dormido then
						-- (la novia tiene sus propios gestos)
						pcall(g.PN and g.PN.gestoAleatorio or Golem.gestoAleatorio, g.anim, rng)
					end
				end
			end
		end)
	end
	conectar()

	-- Mientras se juega un nivel, quietos (y fuera, con el resto de LobbyLife)
	function self.setActive(on)
		if on then
			if not gestor.con.Connected then
				gestor.con = RunService.PreSimulation:Connect(function(dt)
					gestor:paso(math.min(dt, 0.1))
				end)
			end
			if not con.Connected then
				conectar()
			end
		else
			gestor.con:Disconnect()
			con:Disconnect()
		end
	end

	-- Para la historia: el golem `nombre` ({ modelo, anim }) o nil.
	function self.de(nombre)
		return porNombre[nombre]
	end
	return self
end

return LobbyGolems
