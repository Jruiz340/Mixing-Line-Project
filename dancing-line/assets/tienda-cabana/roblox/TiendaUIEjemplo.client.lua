--!strict
-- EJEMPLO de referencia para Claude (no es código final). Muestra las dos formas de usar el diorama como interfaz.
-- Requiere: ReplicatedStorage.TiendaModelo (el modelo importado, sin rotar) y ReplicatedStorage.TiendaUIConfig.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage:WaitForChild("TiendaUIConfig"))

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Contenedor 16:9 centrado (las coordenadas de Config.Rects son relativas a este marco)
local function makeContainer(parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.Name = "Tienda16x9"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 1
	local ar = Instance.new("UIAspectRatioConstraint")
	ar.AspectRatio = Config.AspectRatio
	ar.AspectType = Enum.AspectType.FitWithinMaxSize
	ar.Parent = frame
	frame.Parent = parent
	return frame
end

-- Botones invisibles sobre cada placa interactiva (usa la zona táctil ampliada)
local function addHitButtons(container: Frame, onPress: (string) -> ())
	for name, r in pairs(Config.Rects) do
		if r.ui == "TextButton" or r.ui == "ImageButton" then
			local b = Instance.new("TextButton")
			b.Name = name
			b.Text = ""
			b.BackgroundTransparency = 1
			b.Position = UDim2.fromScale(r.hx, r.hy)
			b.Size = UDim2.fromScale(r.hw, r.hh)
			b.ZIndex = 10
			b.Activated:Connect(function()
				onPress(name)
			end)
			b.Parent = container
		end
	end
end

-- OPCIÓN A: modelo dentro de un ViewportFrame a pantalla completa (recomendada)
local function openViewportVersion(onPress: (string) -> ()): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = "TiendaUI"
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	gui.ResetOnSpawn = false
	local container = makeContainer(gui)
	local vpf = Instance.new("ViewportFrame")
	vpf.Size = UDim2.fromScale(1, 1)
	vpf.BackgroundTransparency = 1
	vpf.Ambient = Color3.fromRGB(200, 180, 150)
	vpf.LightColor = Color3.fromRGB(255, 226, 176)
	vpf.LightDirection = Vector3.new(-0.4, -0.6, 0.7)
	vpf.Parent = container
	local model = (ReplicatedStorage:WaitForChild("TiendaModelo") :: Model):Clone()
	model.Parent = vpf
	local cam = Instance.new("Camera")
	cam.FieldOfView = Config.CameraFOV
	local bboxCF = model:GetBoundingBox()
	cam.CFrame = bboxCF * Config.CameraOffsetFromBBox
	cam.Parent = vpf
	vpf.CurrentCamera = cam
	addHitButtons(container, onPress)
	gui.Parent = playerGui
	return gui
end

-- OPCIÓN B: modelo real delante de la CurrentCamera (local). Se escala para que quede a 5 studs y no choque con el mapa.
local function openWorldVersion(): () -> ()
	local camera = workspace.CurrentCamera
	local model = (ReplicatedStorage:WaitForChild("TiendaModelo") :: Model):Clone()
	local scale = 0.1
	model:ScaleTo(scale)
	model.Parent = camera
	local oldFov = camera.FieldOfView
	camera.FieldOfView = Config.CameraFOV
	local bboxCF = model:GetBoundingBox()
	local pivotFromBBox = bboxCF:ToObjectSpace(model:GetPivot()) -- pivote expresado desde el centro del bbox
	local dist = Config.CameraDistance * scale
	RunService:BindToRenderStep("TiendaUI", Enum.RenderPriority.Camera.Value + 1, function()
		local targetBBox = camera.CFrame * CFrame.new(0, 0, -dist) * CFrame.Angles(0, math.pi, 0)
		model:PivotTo(targetBBox * pivotFromBBox)
	end)
	return function()
		RunService:UnbindFromRenderStep("TiendaUI")
		camera.FieldOfView = oldFov
		model:Destroy()
	end
end

return { openViewportVersion = openViewportVersion, openWorldVersion = openWorldVersion }
