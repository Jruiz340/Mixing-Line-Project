--[[
	Pruebas FUERA de Studio, con Lune (https://lune-org.github.io/docs).

	Corre exactamente las mismas pruebas que RunTests en Studio
	(ServerScriptService.Tests, archivos *.spec.luau), sobre los mismos
	modulos del juego: Rojo construye el place y este script ejecuta sus
	ModuleScripts con un require propio.

	Uso, desde la carpeta dancing-line:

	    lune run tools/test

	Necesita `rojo` en el PATH (aftman lo instala) o la variable ROJO con
	la ruta del binario.

	Lune imita Roblox pero no del todo: aqui se completan las piezas que
	usan los modulos (WaitForChild, GetPivot/PivotTo/ScaleTo, WorldPivot, Random) y
	se corrigen dos fallos suyos (CFrame.lookAt y Vector3.fromNormalId). part.Position no se puede: usa CFrame.Position. Random
	es otro generador que el de Roblox, asi que una prueba nunca debe
	depender de los numeros exactos que salen de una semilla.
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local task = require("@lune/task")

local Vector3, CFrame, Instance = roblox.Vector3, roblox.CFrame, roblox.Instance

----------------------------------------------------------------------
-- Construir el place
----------------------------------------------------------------------

local rojo = process.env.ROJO or "rojo"
fs.writeDir("build")
local built = process.exec(rojo, { "build", "default.project.json", "-o", "build/test.rbxl" })
if not built.ok then
	print(built.stdout, built.stderr)
	error("rojo build fallo (¿esta rojo en el PATH? si no, ROJO=ruta/al/binario)")
end
local game = roblox.deserializePlace(fs.readFile("build/test.rbxl"))

----------------------------------------------------------------------
-- Lo que le falta a Lune
----------------------------------------------------------------------

-- WaitForChild: aqui todo el arbol ya esta construido, asi que no hay nada
-- que esperar; si falta, es un error y no un bloqueo.
for _, class in roblox.getReflectionDatabase():GetClassNames() do
	pcall(roblox.implementMethod, class, "WaitForChild", function(inst, name)
		local child = inst:FindFirstChild(name)
		assert(child, string.format("WaitForChild: %s no tiene %s", inst:GetFullName(), tostring(name)))
		return child
	end)
end

local PART_CLASSES ={ "Part", "WedgePart", "CornerWedgePart", "MeshPart", "UnionOperation", "TrussPart", "SpawnLocation" }
for _, class in PART_CLASSES do
	roblox.implementProperty(class, "Position", function(part)
		return part.CFrame.Position
	end, function(part, value)
		part.CFrame = part.CFrame - part.CFrame.Position + value
	end)
end

local function partsIn(model)
	local list = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(list, d)
		end
	end
	return list
end

-- Caja alineada a los ejes (Roblox la orienta con el pivote; para las
-- pruebas basta la alineada).
local function boundingBox(model)
	local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, part in partsIn(model) do
		local s = part.Size / 2
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local p = part.CFrame:PointToWorldSpace(Vector3.new(s.X * sx, s.Y * sy, s.Z * sz))
					lo = Vector3.new(math.min(lo.X, p.X), math.min(lo.Y, p.Y), math.min(lo.Z, p.Z))
					hi = Vector3.new(math.max(hi.X, p.X), math.max(hi.Y, p.Y), math.max(hi.Z, p.Z))
				end
			end
		end
	end
	if lo.X == math.huge then
		return CFrame.new(), Vector3.zero
	end
	return CFrame.new((lo + hi) / 2), hi - lo
end

-- WorldPivot tampoco se puede redefinir: se lee solo si alguien le dio
-- valor (PivotTo o el propio codigo); si no, el centro de la caja, que es
-- lo que pone Roblox al llenar un Model nuevo.
local function worldPivot(model)
	local ok, value = pcall(function()
		return model.WorldPivot
	end)
	if ok and typeof(value) == "CFrame" then
		return value
	end
	return (boundingBox(model))
end
roblox.implementMethod("Model", "GetBoundingBox", function(model)
	return boundingBox(model)
end)
roblox.implementMethod("Model", "GetPivot", function(model)
	if model.PrimaryPart then
		return model.PrimaryPart.CFrame
	end
	return worldPivot(model)
end)
roblox.implementMethod("Model", "PivotTo", function(model, target)
	local delta = target * model:GetPivot():Inverse()
	for _, part in partsIn(model) do
		part.CFrame = delta * part.CFrame
	end
	if not model.PrimaryPart then
		model.WorldPivot = target
	end
end)
-- Lanzar particulas (las skins 3D, LineSkins): aqui no hay nada que dibujar.
pcall(roblox.implementMethod, "ParticleEmitter", "Emit", function() end)
pcall(roblox.implementMethod, "ParticleEmitter", "Clear", function() end)
pcall(roblox.implementMethod, "Trail", "Clear", function() end)
-- ScaleTo: cada parte crece y se aleja del pivote en la misma proporcion.
roblox.implementMethod("Model", "ScaleTo", function(model, factor)
	local pivot = model:GetPivot()
	for _, part in partsIn(model) do
		local rel = pivot:ToObjectSpace(part.CFrame)
		part.Size = part.Size * factor
		part.CFrame = pivot * (rel - rel.Position + rel.Position * factor)
	end
end)

-- CFrame.lookAt de Lune mira al reves en Z (lookAt hacia -Z da +Z). Aqui
-- va el de Roblox: -Z apunta al objetivo.
local CFrameFixed = setmetatable({
	lookAt = function(eye, target, up)
		up = up or Vector3.yAxis
		local look = (target - eye).Unit
		local right = look:Cross(up)
		if right.Magnitude < 1e-6 then
			right = look:Cross(Vector3.zAxis)
		end
		right = right.Unit
		return CFrame.fromMatrix(eye, right, right:Cross(look), -look)
	end,
}, { __index = CFrame })

-- Vector3.fromNormalId de Lune tiene Right y Left cambiados. En Roblox
-- Right es +X y Left es -X. Aqui van los de Roblox (con los dos nombres).
local NORMALS = {
	Right = Vector3.new(1, 0, 0), Left = Vector3.new(-1, 0, 0),
	Top = Vector3.new(0, 1, 0), Bottom = Vector3.new(0, -1, 0),
	Back = Vector3.new(0, 0, 1), Front = Vector3.new(0, 0, -1),
}
local function fromNormalId(normal)
	return NORMALS[normal.Name]
end
local Vector3Fixed = setmetatable({
	fromNormalId = fromNormalId,
	FromNormalId = fromNormalId,
	FromAxis = Vector3.fromAxis,
}, { __index = Vector3 })

-- Random: xorshift32. Otro generador que el de Roblox (ver arriba).
local Random = {}
Random.__index = Random
function Random.new(seed)
	local state = math.floor(tonumber(seed) or os.clock() * 1e6) % 4294967296
	return setmetatable({ state = state == 0 and 2463534242 or state }, Random)
end
function Random:_next()
	local x = self.state
	x = bit32.bxor(x, bit32.lshift(x, 13))
	x = bit32.bxor(x, bit32.rshift(x, 17))
	x = bit32.bxor(x, bit32.lshift(x, 5))
	self.state = x
	return x / 4294967296
end
function Random:NextNumber(min, max)
	min, max = min or 0, max or 1
	return min + (max - min) * self:_next()
end
function Random:NextInteger(min, max)
	return math.floor(min + (max - min + 1) * self:_next())
end

----------------------------------------------------------------------
-- require de ModuleScripts
----------------------------------------------------------------------

-- Por nombre completo y no por la instancia: Lune puede dar dos valores
-- distintos para la misma instancia, y un modulo cargado dos veces tendria
-- dos estados (Roblox carga cada ModuleScript una sola vez).
local loaded = {}
local loading = {}

local function requireModule(module)
	assert(typeof(module) == "Instance" and module:IsA("ModuleScript"), "require: no es un ModuleScript: " .. tostring(module))
	local key = module:GetFullName()
	if loaded[key] ~= nil then
		return loaded[key]
	end
	assert(not loading[key], "require circular: " .. key)
	loading[key] = true
	-- Los tipos de Roblox (Vector3, CFrame, Instance, Enum...) van copiados:
	-- Lune pone su propia metatabla al entorno.
	local env = {}
	for key, value in roblox do
		env[key] = value
	end
	env.script = module
	env.require = requireModule
	env.game = game
	env.workspace = game:GetService("Workspace")
	env.Random = Random
	env.CFrame = CFrameFixed
	env.Vector3 = Vector3Fixed
	env.task = task
	local fn = luau.load(module.Source, { debugName = module:GetFullName(), environment = env })
	local result = fn()
	loading[key] = nil
	loaded[key] = result
	return result
end

----------------------------------------------------------------------
-- Correr las pruebas
----------------------------------------------------------------------

local tests = game:GetService("ServerScriptService"):FindFirstChild("Tests")
assert(tests, "no encuentro ServerScriptService.Tests en el place")
local Spec = requireModule(tests:FindFirstChild("Spec"))
-- `lune run tools/test LobbyFauna`: solo los archivos cuyo nombre lo lleve.
local only = process.args[1]
if only then
	for _, child in ipairs(tests:GetChildren()) do
		if child:IsA("ModuleScript") and string.sub(child.Name, -5) == ".spec" and not string.find(child.Name, only, 1, true) then
			child:Destroy()
		end
	end
end
local results = Spec.runAll(tests, requireModule)
print(Spec.report(results))
process.exit(results.failed == 0 and 0 or 1)
