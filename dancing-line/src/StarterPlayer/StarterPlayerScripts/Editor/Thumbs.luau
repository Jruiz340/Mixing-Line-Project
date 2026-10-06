--[[
	Thumbs
	La miniatura de cada ficha del catalogo (E2): la pieza de verdad,
	construida con el mismo codigo que la coloca, dentro de un
	ViewportFrame y vista desde la diagonal del juego. Asi la ficha ensena
	exactamente lo que se va a poner.

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Config = require(Modules:WaitForChild("Config"))

local Catalog = require(script.Parent:WaitForChild("Catalog"))
local themed = Catalog.themed

local Thumbs = {}

-- Las fichas de los primitivos, en celeste (como en Theme Park Tycoon 2):
-- se lee la forma de un vistazo. Al colocarlos salen del color elegido.
local PRIM_TINT = Color3.fromRGB(64, 196, 235)

-- El modelo de una pieza para mirarlo (no va al escenario).
local function previewOf(piece, theme)
	local model = Instance.new("Model")
	if piece.shape then
		local part = Catalog.newPart(piece.shape)
		part.Anchored = true
		part.Size = piece.size
		part.Material = Enum.Material[piece.material or "SmoothPlastic"]
		part.Color = piece.key and (theme.trail or Config.colors.trail) or (theme.path or Color3.fromRGB(230, 232, 240))
		if piece.prim then
			part.Color = PRIM_TINT
		end
		part.CFrame = CFrame.new(0, Catalog.footprint(piece).Y / 2, 0) * Catalog.pieceRot(piece)
		part.Parent = model
	elseif piece.build then
		local ok = pcall(piece.build, model, Vector3.zero, Random.new(7), theme)
		if not ok then
			model:Destroy()
			return nil
		end
		if piece.prim then
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Color = PRIM_TINT
				end
			end
		end
	elseif piece.prefab then
		local clone = piece.prefab:Clone()
		for _, d in ipairs(clone:GetDescendants()) do
			if d:IsA("BaseScript") then
				d:Destroy()
			end
		end
		clone.Parent = model
	end
	return model
end

--[[
	Pone la miniatura de `piece` a la izquierda de `button` (un cuadrado del
	alto del boton) y corre el texto a su derecha. Si no se puede
	construir, el boton se queda solo con su texto.
]]
function Thumbs.attach(button, piece, worldTheme)
	local theme = (piece.world and themed(piece.world)) or worldTheme or themed(Config.defaultTheme)
	local model = previewOf(piece, theme)
	if not model then
		return nil
	end
	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "Thumb"
	viewport.BackgroundTransparency = 1
	viewport.Size = UDim2.new(1, -4, 1, -4)
	viewport.SizeConstraint = Enum.SizeConstraint.RelativeYY
	viewport.Position = UDim2.new(0, 2, 0, 2)
	viewport.Ambient = Color3.fromRGB(200, 200, 210)
	viewport.LightColor = Color3.fromRGB(255, 255, 255)
	viewport.LightDirection = Vector3.new(-1, -2, -1)
	viewport.ZIndex = button.ZIndex + 1
	model.Parent = viewport

	local cf, size = model:GetBoundingBox()
	local radius = math.max(size.Magnitude / 2, 0.5)
	local cam = Instance.new("Camera")
	cam.FieldOfView = 40
	local distance = radius / math.tan(math.rad(cam.FieldOfView / 2)) * 1.05
	local dir = Vector3.new(-1, 0.8, -1).Unit
	-- Desde atras y arriba, como la camara del juego.
	cam.CFrame = CFrame.lookAt(cf.Position + dir * distance, cf.Position)
	cam.Parent = viewport
	viewport.CurrentCamera = cam
	viewport.Parent = button

	-- El texto pasa a la derecha de la miniatura.
	local pad = button:FindFirstChildOfClass("UIPadding") or Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 30)
	pad.Parent = button
	button.TextXAlignment = Enum.TextXAlignment.Left
	viewport.Position = UDim2.new(0, -28, 0, 2)
	return viewport
end

return Thumbs
