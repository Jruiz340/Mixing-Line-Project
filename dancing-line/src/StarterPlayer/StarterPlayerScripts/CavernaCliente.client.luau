--[[
	CavernaCliente (29/11/2026): el viaje en el MONTACARGAS de la Caverna se ve
	como un fundido a negro (el servidor, CavernaService, mueve al jugador
	mientras la pantalla está negra; el atributo CavernaViaje lo avisa).
]]
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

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
