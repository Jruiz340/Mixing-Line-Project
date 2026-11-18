--[[
	GameSetup
	En este juego el jugador no tiene personaje: es una linea.
	Desactivamos la carga automatica del avatar para que no estorbe.
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

-- (16/11/2026) la hierba del terreno, más baja (el dueño: tapaba a los
-- animales). 0,7 es lo de Roblox; 1 el máximo.
-- (18/11/2026, el dueño: "baja más el césped de las zonas") 0,1: lo mínimo que
-- deja Roblox (comprobado con Play: 1 la deja altísima, 0,1 casi a ras)
pcall(function()
	workspace.Terrain.GrassLength = 0.1
end)

-- El avatar lo carga y lo quita LobbyService segun donde este el jugador.
Players.CharacterAutoLoads = false

-- Un Baseplate en el Workspace (lo deja la plantilla de Studio o de Rojo)
-- es gris, enorme y su cara superior queda en y = 0: exactamente donde
-- esta el suelo de los niveles, y las dos caras parpadean entre si. El
-- juego pone su propio suelo; cualquier Baseplate sobra.
local baseplate = workspace:FindFirstChild("Baseplate")
if baseplate then
	baseplate:Destroy()
end

--[[
	Autoria de niveles. El plugin de Studio saca un escenario a
	workspace.DancingLineEdit para construirlo a la vista, y dibuja la
	ruta en workspace.DL_Route. Si se le da a Play con eso abierto, se
	guarda solo: el escenario vuelve a ReplicatedStorage.Scenes (donde el
	juego lo busca) y la ruta dibujada se quita, porque el nivel la
	construye por su cuenta.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local scenes = ReplicatedStorage:FindFirstChild("Scenes")
local editing = workspace:FindFirstChild("DancingLineEdit")
if editing and scenes then
	for _, model in ipairs(editing:GetChildren()) do
		local old = scenes:FindFirstChild(model.Name)
		if old then
			old:Destroy()
		end
		model.Parent = scenes
	end
	editing:Destroy()
end
local route = workspace:FindFirstChild("DL_Route")
if route then
	route:Destroy()
end

--[[
	LO QUE SOBRA JUNTO AL ORIGEN (10/10/2026). El origen es donde se
	construyen y se juegan los niveles; desde que el editor va con tu
	personaje, ahi se veian (y no se podian quitar) cosas puestas a mano en
	el archivo de Studio: una silla, sus asientos (te sentabas sin querer),
	el Noob de referencia... Al arrancar la partida se quita todo lo que
	quede suelto a menos de ORIGIN_CLEAR studs del origen. Solo en la
	partida: el archivo de Studio queda como esta. Lo que pone el juego
	(el lobby, a 12700 del origen; el suelo del editor) llega despues.
]]
local ORIGIN_CLEAR = 3000
local KEEP = { Terrain = true, Camera = true }
for _, child in ipairs(workspace:GetChildren()) do
	if not KEEP[child.Name] and not child:IsA("Terrain") and not child:IsA("Camera") then
		local at
		if child:IsA("BasePart") then
			at = child.CFrame.Position
		elseif child:IsA("Model") then
			at = child:GetPivot().Position
		elseif child:IsA("Folder") then
			local part = child:FindFirstChildWhichIsA("BasePart", true)
			at = part and part.CFrame.Position
		end
		if at and at.Magnitude < ORIGIN_CLEAR then
			warn(string.format("[GameSetup] Quito %s (%s): está donde se construyen los niveles.", child.Name, child.ClassName))
			child:Destroy()
		end
	end
end

--[[
	El look vive en codigo, no en propiedades puestas a mano en el editor.
	Asi queda versionado y es reproducible: cualquiera que abra el proyecto
	ve exactamente lo mismo sin tener que configurar nada.

	La idea visual: fondo oscuro, camino claro, acentos neon.
	El contraste no se consigue aclarando el camino sino oscureciendo todo
	lo demas.
]]

Lighting.ClockTime = 0
Lighting.Brightness = 1
-- Ambient alto con cielo nocturno: el camino claro se ve claro de verdad
-- y el fondo queda negro. El contraste sale de la diferencia, no del brillo.
Lighting.Ambient = Color3.fromRGB(168, 172, 196)
Lighting.OutdoorAmbient = Color3.fromRGB(150, 154, 182)
Lighting.EnvironmentDiffuseScale = 0.15
Lighting.EnvironmentSpecularScale = 0.15
Lighting.GlobalShadows = true
Lighting.FogColor = Color3.fromRGB(12, 12, 28)
Lighting.FogStart = 260
Lighting.FogEnd = 750

local function ensure(class, name)
	local o = Lighting:FindFirstChildOfClass(class)
	if not o then
		o = Instance.new(class)
		o.Name = name
		o.Parent = Lighting
	end
	return o
end

local atmosphere = ensure("Atmosphere", "Atmosphere")
atmosphere.Density = 0.2
atmosphere.Offset = 0.1
atmosphere.Color = Color3.fromRGB(24, 26, 48)
atmosphere.Decay = Color3.fromRGB(16, 18, 38)
atmosphere.Glare = 0
atmosphere.Haze = 0

-- Hace brillar el neon del rastro, las esquinas y la cabeza.
local bloom = ensure("BloomEffect", "Bloom")
bloom.Intensity = 0.5
bloom.Size = 20
bloom.Threshold = 1.35

-- Sube el contraste para que el camino claro se despegue del fondo.
local cc = ensure("ColorCorrectionEffect", "ColorCorrection")
cc.Contrast = 0.22
cc.Saturation = 0.12
cc.Brightness = 0
cc.TintColor = Color3.fromRGB(240, 242, 255)
