--[[
	LobbyPulse (14/11/2026) — EL CAMPAMENTO LATE CON LA MÚSICA.

	Fase H2 de PLAN_MUNDOS_Y_GUARDIANES.md: en este mundo todo existe
	mientras suena, así que el Campamento respira con la canción que suena
	en la plaza (el reloj del ritmo, `Beat`). Suave: las luces suben un poco
	en cada golpe y se apagan despacio, y la fogata se aviva. Nada de
	destellos (lo que el dueño llamó "estroboso" en las Ofertas).

	Cuanto más curado está el Campamento (Story.campStage, 0-4), más late:
	herido late poco; curado, del todo. Las luces que CampRestore tiene
	heridas (atributo CampHurt) no se tocan.

	Solo lo cercano (CAN_SEE studs alrededor de la cámara): lo lejano vuelve a
	su brillo y se deja quieto. Es del cliente: cada uno ve el suyo.

	LobbyPulse.start(lobby) -> { setLife(stage), stop() }
]]

local RunService = game:GetService("RunService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Beat = require(Modules:WaitForChild("Beat"))

local LobbyPulse = {}

-- Lo que sube cada cosa en el golpe fuerte (con el Campamento curado).
LobbyPulse.LIGHT = 0.35
LobbyPulse.FIRE = 0.22
LobbyPulse.CAN_SEE = 160
-- Lo que late herido (etapa 0) y curado (etapa 4).
LobbyPulse.LIFE = { [0] = 0.35, 0.55, 0.7, 0.85, 1 }

local function hurtNow(inst)
	return inst:GetAttribute("CampHurt") == true or (inst.Parent and inst.Parent:GetAttribute("CampHurt") == true)
end

function LobbyPulse.start(lobby)
	local self = { life = LobbyPulse.LIFE[0] }
	local lights, fires = {}, {}
	local known = {}

	local function add(inst)
		if known[inst] then
			return
		end
		if inst:IsA("Light") then
			known[inst] = true
			table.insert(lights, { inst = inst, base = inst.Brightness, last = inst.Brightness, on = false })
		elseif inst:IsA("Fire") then
			known[inst] = true
			table.insert(fires, { inst = inst, base = inst.Size, last = inst.Size, on = false })
		end
	end
	local function gather()
		if not lobby or not lobby.Parent then
			return
		end
		local all = lobby:GetDescendants()
		for k, d in ipairs(all) do
			add(d)
			if k % 4000 == 0 then
				task.wait()
			end
		end
	end
	-- (el streaming trae piezas nuevas: se vuelve a mirar de vez en cuando)
	local alive = true
	task.spawn(function()
		while alive do
			gather()
			task.wait(20)
		end
	end)

	-- Pone el valor nuevo, respetando si alguien (CampRestore) lo cambió.
	local function drive(entry, prop, k, near)
		local inst = entry.inst
		if not inst.Parent then
			return false
		end
		local now = (inst :: any)[prop]
		if math.abs(now - entry.last) > 1e-3 then
			entry.base = now
		end
		local want = entry.base
		if near and not hurtNow(inst) then
			want = entry.base * (1 + k)
		end
		if math.abs(want - now) > 1e-3 then
			(inst :: any)[prop] = want
		end
		entry.last = want
		return true
	end

	local camera = workspace.CurrentCamera
	local conn = RunService.RenderStepped:Connect(function()
		local p = Beat.state().pulse * self.life
		local at = camera and camera.CFrame.Position or Vector3.zero
		local function near(inst)
			local part = inst.Parent
			return part and part:IsA("BasePart") and (part.Position - at).Magnitude < LobbyPulse.CAN_SEE
		end
		for i = #lights, 1, -1 do
			local e = lights[i]
			local close = p > 0.002 and near(e.inst)
			if close or e.on then
				if not drive(e, "Brightness", LobbyPulse.LIGHT * p, close) then
					known[e.inst] = nil
					table.remove(lights, i)
				end
				e.on = close
			end
		end
		for i = #fires, 1, -1 do
			local e = fires[i]
			local close = p > 0.002 and near(e.inst)
			if close or e.on then
				if not drive(e, "Size", LobbyPulse.FIRE * p, close) then
					known[e.inst] = nil
					table.remove(fires, i)
				end
				e.on = close
			end
		end
	end)

	function self.setLife(stage)
		self.life = LobbyPulse.LIFE[math.clamp(math.floor(tonumber(stage) or 0), 0, 4)]
	end

	function self.count()
		return #lights, #fires
	end

	function self.stop()
		alive = false
		conn:Disconnect()
		for _, e in ipairs(lights) do
			if e.inst.Parent then
				e.inst.Brightness = e.base
			end
		end
		for _, e in ipairs(fires) do
			if e.inst.Parent then
				e.inst.Size = e.base
			end
		end
	end

	return self
end

return LobbyPulse
