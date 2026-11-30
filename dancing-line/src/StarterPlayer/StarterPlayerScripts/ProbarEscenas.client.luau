--[[
	ProbarEscenas (30/11/2026; Fases 8 y 9). SOLO EN STUDIO: F7 reproduce las
	cámaras de las escenas de la historia una tras otra (C00, C01, … C20, FB;
	C04 con el Golem del Manglar), para verlas en el parque real. F6, la
	anterior. Mantener Espacio salta. En el juego publicado no hace nada: las
	escenas las lanzará la historia (tanda D).
]]
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local E = ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("Historia"):WaitForChild("Escenas")
local EC = require(E:WaitForChild("EscenaCamara"))
local Datos = require(E:WaitForChild("EscenasData"))
local R = require(E:WaitForChild("ResolverParque"))

local orden = {}
for id in pairs(Datos.ESCENAS) do
	table.insert(orden, id)
end
table.sort(orden, function(a, b)
	if a == "FB" then
		return false
	elseif b == "FB" then
		return true
	end
	return a < b
end)
-- C04 es una plantilla: va con un golem
table.insert(orden, 5, "C04:manglar")

local i = 0
local actual = nil
local resolver, marco = nil, nil
local function jugar(k)
	if actual then
		pcall(function()
			actual.cancelar()
		end)
		actual = nil
	end
	if not resolver then
		resolver, marco = R.nuevo()
	end
	i = (k - 1) % #orden + 1
	local id = orden[i]
	print("[ProbarEscenas] " .. id .. " (" .. i .. "/" .. #orden .. ")")
	local ok, err = pcall(function()
		actual = EC.reproducir(id, {
			resolver = resolver,
			marco = marco,
			alTerminar = function()
				actual = nil
			end,
		})
	end)
	if not ok then
		warn("[ProbarEscenas] " .. id .. ": " .. tostring(err))
	end
end

UserInputService.InputBegan:Connect(function(input, procesado)
	if procesado then
		return
	end
	if input.KeyCode == Enum.KeyCode.F7 then
		jugar(i + 1)
	elseif input.KeyCode == Enum.KeyCode.F6 then
		jugar(i - 1)
	end
end)
