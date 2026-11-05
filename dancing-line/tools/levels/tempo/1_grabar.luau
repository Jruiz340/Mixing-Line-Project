-- MEDIR EL TEMPO, paso 1: pegar en execute_luau del MCP de Studio (modo edicion,
-- SIN darle a Probar). Graba el flujo espectral de cada cancion 60 veces por
-- segundo en _G.REC[clave]. Tarda lo que dura la cancion (mirar _G.REC.mia.done).
-- Al acabar: borrar workspace.ClaudeAudio. Ver LEEME.md.
local RunService = game:GetService("RunService")
local old = workspace:FindFirstChild("ClaudeAudio"); if old then old:Destroy() end
local folder = Instance.new("Folder"); folder.Name = "ClaudeAudio"; folder.Parent = workspace
_G.REC = {}
local function record(key, id)
	local player = Instance.new("AudioPlayer"); player.Asset = "rbxassetid://" .. id; player.Parent = folder
	local analyzer = Instance.new("AudioAnalyzer"); analyzer.Parent = folder
	local wire = Instance.new("Wire"); wire.SourceInstance = player; wire.TargetInstance = analyzer; wire.Parent = folder
	local rec = { id = id, t = {}, flux = {}, low = {}, done = false, length = 0 }
	_G.REC[key] = rec
	task.spawn(function()
		local t0 = os.clock()
		while not player.IsReady and os.clock() - t0 < 20 do task.wait(0.1) end
		rec.length = player.TimeLength
		player.TimePosition = 0
		player:Play()
		local prev = nil
		local start = os.clock()
		while os.clock() - start < rec.length + 1 do
			RunService.Heartbeat:Wait()
			local spec = analyzer:GetSpectrum()
			if spec and #spec > 0 then
				local f, lo = 0, 0
				for i = 1, #spec do
					local v = spec[i]
					if prev and prev[i] then
						local d = v - prev[i]
						if d > 0 then f += d * (i <= 24 and 2 or 1) end
					end
					if i <= 16 then lo += v end
				end
				prev = spec
				table.insert(rec.t, player.TimePosition)
				table.insert(rec.flux, f)
				table.insert(rec.low, lo)
			end
		end
		player:Stop()
		rec.done = true
	end)
end
-- LAS CANCIONES: clave = id de la Creator Store. Varias a la vez; suenan en
-- silencio (el AudioPlayer no va a los altavoces).
local CANCIONES = { mia = "95869931651984" }
for key, id in pairs(CANCIONES) do
	record(key, id)
end
task.wait(4)
local out = {}
for k, r in pairs(_G.REC) do
	table.insert(out, string.format("%s largo=%.1f muestras=%d", k, r.length, #r.t))
end
return table.concat(out, " | ")