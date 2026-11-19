-- stubs mínimos de la API de Roblox para probar la lógica fuera de Studio
local T = 0
local cola = {}
local function senal()
	local s = { f = {} }
	function s:Connect(fn) local c = { Connected = true }; table.insert(s.f, { fn = fn, c = c }); function c:Disconnect() c.Connected = false end; return c end
	function s:Fire(...) for _, e in s.f do if e.c.Connected then e.fn(...) end end end
	return s
end
LOG = {}
local function V(x, y, z) return setmetatable({ X = x, Y = y, Z = z }, VM) end
VM = { __sub = function(a, b) return V(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end,
	__index = function(v, k) if k == "Magnitude" then return math.sqrt(v.X ^ 2 + v.Y ^ 2 + v.Z ^ 2) end end }
Vector3 = { zero = V(0, 0, 0), new = V }
Enum = { RollOffMode = { InverseTapered = "InverseTapered" } }
local Heartbeat = senal()
local servicios = { RunService = { Heartbeat = Heartbeat }, SoundService = { FindFirstChild = function() return nil end }, ReplicatedStorage = { FindFirstChild = function() return nil end } }
game = { GetService = function(_, n) return servicios[n] end }
workspace = { CurrentCamera = { CFrame = { Position = V(0, 0, 0) } } }
Random = { new = function() return { NextNumber = function(_, a, b) a = a or 0; b = b or 1; return a + math.random() * (b - a) end, NextInteger = function(_, a, b) return math.random(a, b) end } end }
Instance = { new = function(clase)
	local o = { ClassName = clase, IsPlaying = false, TimeLength = 0.4, TimePosition = 0, Ended = senal() }
	function o:Play() o.IsPlaying = true; table.insert(LOG, { t = T, id = o.SoundId, vol = o.Volume, tono = o.PlaybackSpeed, bucle = o.Looped }); if not o.Looped then local s = o; task.delay(o.TimeLength, function() s.IsPlaying = false; s.Ended:Fire() end) end end
	function o:Stop() o.IsPlaying = false end
	function o:Destroy() o.IsPlaying = false end
	return o
end }
task = {
	spawn = function(fn, ...) local co = coroutine.create(fn); local ok, e = coroutine.resume(co, ...); if not ok then error(e) end; return co end,
	delay = function(d, fn) table.insert(cola, { t = T + d, fn = fn }) end,
	wait = function(d) local co = coroutine.running(); table.insert(cola, { t = T + (d or 0), co = co }); coroutine.yield(); return d end,
}
function AVANZAR(dt)
	T += dt
	local listos = {}
	for i = #cola, 1, -1 do if cola[i].t <= T then table.insert(listos, table.remove(cola, i)) end end
	table.sort(listos, function(a, b) return a.t < b.t end)
	for _, e in listos do
		if e.co then local ok, er = coroutine.resume(e.co); if not ok then error(er) end else e.fn() end
	end
	Heartbeat:Fire(dt)
end
function MODELO(attrs)
	local m = { attrs = attrs or {}, Destroying = senal() }
	local parte = { Position = V(5, 0, 5), Name = "cabeza", IsA = function(_, c) return c == "BasePart" end }
	m.PrimaryPart = parte
	function m:GetAttribute(k) return m.attrs[k] end
	function m:SetAttribute(k, v) m.attrs[k] = v end
	function m:FindFirstChild(n) return parte end
	function m:GetDescendants() return {} end
	return m
end
function TIEMPO() return T end
