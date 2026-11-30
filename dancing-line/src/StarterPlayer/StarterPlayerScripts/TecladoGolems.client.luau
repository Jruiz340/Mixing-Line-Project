--[[
	TecladoGolems (30/11/2026; tanda 5, Fase 6 de la historia). En el cliente:
	LOS 25 GOLEMS DE ESTATUA sobre el Gran Teclado y DOÑA CONCHA en su concha del
	Escenario (Lobby.ESCENARIO_HISTORIA; las piezas las arma Lobby con
	Historia/Lobby1).

	El dueño: "me preocupa que en el teclado estén mal ubicados y se traspasen
	o se vean muy amontonados". En el paquete los 25 iban en UNA fila, a 4
	studs uno de otro, y miden de 3 a 11 de ancho: se pisaban. Así que:
	  - los 15 de las TECLAS BLANCAS, sobre su tecla (8 a 12 studs entre uno y
	    otro);
	  - los 10 de las TECLAS NEGRAS, en una FILA DE ATRÁS (más lejos del
	    Escenario y más altos), cada uno en su PEANA de piedra, como un coro;
	  - los más anchos, un poco más pequeños (`ANCHO_MAX`), para que respiren.
	Son estatuas: de piedra (sus colores, apagados), los ojos apagados y
	quietos. Se arman solo cuando estás cerca y se quitan al alejarte.
	Despertarlos con el progreso de cada jugador es la tanda D de la historia.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local Animales = Modules:WaitForChild("Animales")
local Lobby1 = Modules:WaitForChild("Historia"):WaitForChild("Lobby1")
local ConstruirAnimal = require(Animales:WaitForChild("ConstruirAnimal"))
local Golem = require(Animales:WaitForChild("Golem"))
local Mentor = require(Animales:WaitForChild("Mentor"))
local DT = require(Lobby1:WaitForChild("ZonaTecladoData"))
local DE = require(Lobby1:WaitForChild("ZonaEscenarioData"))
local Logica = require(Lobby1:WaitForChild("Lobby1Logica"))

local player = Players.LocalPlayer
local carpetaActual -- (la carpeta de estatuas armada ahora, para despertarlas)

local CERCA, LEJOS = 260, 330 -- se arman / se quitan (studs al Escenario)
local ANCHO_MAX = { blanca = 7.2, negra = 7.6 }
local EMPUJE = 8 -- la fila de atrás: tantos studs más lejos del centro del arco
local PEANA = 4.4 -- alto de la peana de piedra (desde el suelo)
local PIEDRA = Color3.fromRGB(136, 130, 122)
local PIEDRA_PEANA = Color3.fromRGB(118, 112, 104)

-- los marcos del Escenario y del Teclado (como ConstruirLobby1.construir)
local function marcos()
	local mEsc = Lobby.escenarioHistoriaFrame()
	local C = Logica.COMPOSICION
	local c = C.teclado.centroArco
	local mTec = mEsc * CFrame.new(C.teclado.comoEscenario[1], C.teclado.comoEscenario[2], C.teclado.comoEscenario[3])
		* CFrame.Angles(0, math.rad(C.teclado.yaw), 0) * CFrame.new(-c[1], -c[2], -c[3])
	return mEsc, mTec
end

local function v3(t)
	return Vector3.new(t[1], t[2], t[3])
end

-- de piedra: sus colores, apagados hacia el gris de piedra (guardados para despertar)
local function aPiedra(modelo)
	for _, p in modelo:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			p:SetAttribute("ColorVivo", p.Color)
			p:SetAttribute("MaterialVivo", p.Material.Name)
			p.Color = p.Color:Lerp(PIEDRA, 0.68)
			if p.Material == Enum.Material.Neon then
				p.Material = Enum.Material.Slate
			end
			p.CastShadow = false
		end
	end
end

--[[
	(30/11/2026, tanda D) DESPERTAR: HistoriaParque deja en el jugador (atributo
	local "HistoriaTeclas", 25 cifras: 0 dormido, 1 despierto, 2 dorado) qué
	golems despertó con su progreso. Despierto = sus colores de verdad y los ojos
	encendidos; dormido = de piedra.
]]
local function despertar(modelo, vivo)
	if modelo:GetAttribute("Despierto") == vivo then
		return
	end
	modelo:SetAttribute("Despierto", vivo)
	for _, p in modelo:GetDescendants() do
		if p:IsA("BasePart") and p:GetAttribute("ColorVivo") then
			local c = p:GetAttribute("ColorVivo")
			if vivo then
				p.Color = c
				local m = p:GetAttribute("MaterialVivo")
				if m and Enum.Material[m] then
					p.Material = Enum.Material[m]
				end
			else
				p.Color = c:Lerp(PIEDRA, 0.68)
				if p.Material == Enum.Material.Neon then
					p.Material = Enum.Material.Slate
				end
			end
		end
	end
	pcall(Golem.ojos, modelo, vivo)
end

local function pintarDespiertos()
	if not carpetaActual then
		return
	end
	local s = tostring(player:GetAttribute("HistoriaTeclas") or "")
	for _, m in carpetaActual:GetChildren() do
		local n = m:GetAttribute("Tecla")
		if n then
			despertar(m, s:sub(n, n) == "1" or s:sub(n, n) == "2")
		end
	end
end

local carpeta = nil
carpetaActual = nil
local function armar()
	local mEsc, mTec = marcos()
	carpeta = Instance.new("Folder")
	carpeta.Name = "TecladoGolems"
	local anclas = {}
	for _, a in DT.anclas do
		anclas[a.name] = a
	end
	local centro = v3(DT.ARCO.centro)
	for _, t in DT.TECLAS do
		local a = anclas[t.ancla]
		if a then
			local negra = t.tecla == "negra"
			local pos = v3(a.pos)
			if negra then
				-- la fila de atrás: más lejos del centro del arco, sobre su peana
				local fuera = Vector3.new(pos.X - centro.X, 0, pos.Z - centro.Z).Unit
				pos = Vector3.new(pos.X, PEANA, pos.Z) + fuera * EMPUJE
			end
			local mira = Vector3.new(centro.X, pos.Y, centro.Z)
			local cf = mTec * CFrame.lookAt(pos, mira)
			local ok, modelo = pcall(ConstruirAnimal.construir, "golem_" .. t.golem, cf, carpeta)
			if ok and modelo then
				modelo.Name = "Estatua_" .. t.golem
				modelo:SetAttribute("Tecla", t.n)
				local _, size = modelo:GetBoundingBox()
				local ancho = math.max(size.X, 0.1)
				local s = math.min(1, ANCHO_MAX[negra and "negra" or "blanca"] / ancho)
				if s < 0.999 then
					pcall(function()
						modelo:ScaleTo(s)
					end)
					modelo:PivotTo(cf)
				end
				pcall(Golem.ojos, modelo, false)
				aPiedra(modelo)
				if negra then
					-- la peana: de piedra, del suelo a sus pies, un poco más ancha que él
					local _, sz = modelo:GetBoundingBox()
					local w = math.clamp(math.max(sz.X, sz.Z) * 0.8, 3.4, 7)
					local base = (mTec * CFrame.lookAt(Vector3.new(pos.X, PEANA / 2, pos.Z), Vector3.new(centro.X, PEANA / 2, centro.Z)))
					local peana = Instance.new("Part")
					peana.Name = "Peana"
					peana.Anchored = true
					peana.Size = Vector3.new(w, PEANA, w * 0.85)
					peana.CFrame = base
					peana.Color = PIEDRA_PEANA
					peana.Material = Enum.Material.Slate
					peana.TopSurface, peana.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
					peana.Parent = modelo
					local filo = Instance.new("Part")
					filo.Name = "PeanaFilo"
					filo.Anchored, filo.CanCollide = true, false
					filo.Size = Vector3.new(w + 0.5, 0.35, w * 0.85 + 0.5)
					filo.CFrame = base * CFrame.new(0, PEANA / 2 - 0.15, 0)
					filo.Color = Color3.fromRGB(176, 136, 70)
					filo.Material = Enum.Material.Metal
					filo.Parent = modelo
				end
			else
				warn("[TecladoGolems] " .. t.golem .. ": " .. tostring(modelo))
			end
		end
	end
	-- Doña Concha, en su concha de apuntadora, mirando a la platea
	for _, a in DE.anclas do
		if a.name == "PuntoNPC_Concha" then
			local p, m = v3(a.pos), v3(a.mira)
			local ok, err = pcall(function()
				Mentor.crear("concha", mEsc * CFrame.lookAt(p, Vector3.new(m.X, p.Y, m.Z)), carpeta)
			end)
			if not ok then
				warn("[TecladoGolems] Doña Concha: " .. tostring(err))
			end
		end
	end
	carpeta.Parent = workspace
	carpetaActual = carpeta
	pintarDespiertos()
end
player:GetAttributeChangedSignal("HistoriaTeclas"):Connect(pintarDespiertos)

local function quitar()
	if carpeta then
		carpeta:Destroy()
		carpeta = nil
		carpetaActual = nil
	end
end

local centroEsc = Lobby.escenarioHistoriaFrame().Position
local acum = 0
RunService.Heartbeat:Connect(function(dt)
	acum += dt
	if acum < 1 then
		return
	end
	acum = 0
	local ch = player.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local d = (root.Position - centroEsc).Magnitude
	if not carpeta and d < CERCA then
		armar()
	elseif carpeta and d > LEJOS then
		quitar()
	end
end)
