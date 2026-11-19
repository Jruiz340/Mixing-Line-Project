--[[
	RunTests
	Corre las pruebas (los *.spec de esta carpeta) al darle a Play en
	Studio y deja el resultado en la ventana Salida: una linea si todo va
	bien, y la lista de lo que falla (en amarillo) si no. Nunca corre en
	un servidor publicado. Se apaga con Config.runTests = false.

	Las mismas pruebas corren fuera de Studio con `lune run tools/test`.
]]

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("Config"))
if not RunService:IsStudio() or Config.runTests == false then
	return
end

local Spec = require(script.Parent:WaitForChild("Spec"))
local results = Spec.runAll(script.Parent, require, task.wait)
local text = Spec.report(results)
if results.failed > 0 then
	warn(text)
else
	print(text)
end
workspace:SetAttribute("DL_Tests", string.format("%d/%d", results.passed, results.total))
