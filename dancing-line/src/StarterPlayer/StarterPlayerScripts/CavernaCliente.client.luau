--[[
	CavernaCliente (29/11/2026): el viaje en el MONTACARGAS de la Caverna se ve
	como un fundido a negro (el servidor, CavernaService, mueve al jugador
	mientras la pantalla está negra; el atributo CavernaViaje lo avisa).

	(29/11/2026, segunda vuelta; el dueño: "mejorar la iluminación") LA LUZ DE
	LA CUEVA: dentro de la Caverna, la luz del cielo de la cúpula (azulada) se
	cambia poco a poco por una luz de cueva cálida (Caverna.LUZ: ambiente,
	niebla de la Atmosphere y un filtro de color propio, "CavernaCC"). Mientras
	estás dentro se mantiene (si la cúpula cambia de cielo, la cueva sigue
	igual); al salir vuelve lo de antes, pero solo lo que nadie ha tocado
	mientras tanto (si empieza un nivel, manda el nivel).
]]
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Caverna = require(Modules:WaitForChild("Caverna"))
local Lobby = require(Modules:WaitForChild("Lobby"))

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "CavernaFundido"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 90
gui.Parent = player:WaitForChild("PlayerGui")
local negro = Instance.new("Frame")
negro.Size = UDim2.fromScale(1, 1)
negro.BackgroundColor3 = Color3.fromRGB(18, 14, 12)
negro.BackgroundTransparency = 1
negro.BorderSizePixel = 0
negro.Parent = gui

player:GetAttributeChangedSignal("CavernaViaje"):Connect(function()
	local on = player:GetAttribute("CavernaViaje") == true
	TweenService:Create(negro, TweenInfo.new(on and 0.3 or 0.5), { BackgroundTransparency = on and 0 or 1 }):Play()
end)

-- LA LUZ DE LA CUEVA
local L = Caverna.LUZ
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "CavernaCC"
cc.Enabled = false
cc.Parent = Lighting

local function lerp(a, b, t)
	if typeof(a) == "Color3" then
		return a:Lerp(b, t)
	end
	return a + (b - a) * t
end
local function igual(a, b)
	if typeof(a) == "Color3" then
		return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) < 0.01
	end
	return math.abs(a - b) < 0.005
end

local dentro = false
local antes = nil -- { [objeto] = { prop = valor } } al entrar
local puesto = nil -- lo último que puso la cueva, para saber si alguien lo cambió
local mezcla = 0 -- 0 = luz de fuera, 1 = luz de cueva

local NEUTRO = { TintColor = Color3.new(1, 1, 1), Contrast = 0, Saturation = 0, Brightness = 0 }
local function objetivos()
	local t = { [Lighting] = L.lighting }
	local a = Lighting:FindFirstChildOfClass("Atmosphere")
	if a then
		t[a] = L.atmosfera
	end
	-- el filtro de la cúpula (azulado de noche), neutro abajo: manda CavernaCC
	local d = Lighting:FindFirstChild("DomoCC")
	if d and d:IsA("ColorCorrectionEffect") then
		t[d] = NEUTRO
	end
	return t
end

local function guardar()
	antes, puesto = {}, {}
	for obj, props in pairs(objetivos()) do
		antes[obj], puesto[obj] = {}, {}
		for k in pairs(props) do
			antes[obj][k] = obj[k]
		end
	end
end

local function aplicar(t)
	for obj, props in pairs(objetivos()) do
		if not antes[obj] then
			-- (una Atmosphere nueva mientras estás dentro)
			antes[obj], puesto[obj] = {}, {}
			for k in pairs(props) do
				antes[obj][k] = obj[k]
			end
		end
		for k, v in pairs(props) do
			local val = lerp(antes[obj][k], v, t)
			obj[k] = val
			puesto[obj][k] = val
		end
	end
	cc.Enabled = t > 0.001
	cc.TintColor = Color3.new(1, 1, 1):Lerp(L.color.TintColor, t)
	cc.Saturation = L.color.Saturation * t
	cc.Contrast = L.color.Contrast * t
	cc.Brightness = L.color.Brightness * t
end

-- al salir: devuelve lo de antes, pero solo lo que sigue como lo dejó la cueva
local function soltar(t)
	if not antes then
		return
	end
	local meta = objetivos()
	for obj, props in pairs(antes) do
		if obj.Parent and meta[obj] then
			for k, v in pairs(props) do
				local p = puesto[obj] and puesto[obj][k]
				if p ~= nil and igual(obj[k], p) then
					local val = lerp(v, meta[obj][k], t)
					obj[k] = val
					puesto[obj][k] = val
				else
					-- alguien lo cambió (un nivel, la cúpula): ya no es nuestro
					if puesto[obj] then
						puesto[obj][k] = nil
					end
				end
			end
		end
	end
	cc.Enabled = t > 0.001
	cc.TintColor = Color3.new(1, 1, 1):Lerp(L.color.TintColor, t)
	cc.Saturation = L.color.Saturation * t
	cc.Contrast = L.color.Contrast * t
	cc.Brightness = L.color.Brightness * t
end

local acum = 0
RunService.Heartbeat:Connect(function(dt)
	acum += dt
	if acum < 0.1 then
		return
	end
	local paso = acum
	acum = 0
	local ch = player.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	local ahora = root ~= nil and Caverna.dentro(root.Position, Lobby.ORIGIN)
	if ahora and not dentro then
		dentro = true
		if mezcla <= 0.001 then
			guardar()
		end
	elseif not ahora and dentro then
		dentro = false
	end
	if dentro then
		mezcla = math.min(1, mezcla + paso / 1.2)
		aplicar(mezcla)
	elseif mezcla > 0 then
		mezcla = math.max(0, mezcla - paso / 1.2)
		soltar(mezcla)
		if mezcla <= 0 then
			antes, puesto = nil, nil
		end
	end
end)
