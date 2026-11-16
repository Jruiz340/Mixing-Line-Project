--[[
	MountsClient (15/11/2026) — LO QUE MONTAN LOS DEMÁS.

	El fallo que vio el dueño: "montando una vaca, los demás te ven montando
	en el aire". Los animales del parque son de cada jugador (LobbyFauna
	corre en su cliente): al montar, tu personaje sube (HipHeight) y en tu
	pantalla el animal va debajo, pero en la de los demás no hay animal.

	Ahora, al montar, AnimalTasksClient avisa al servidor (remoto Mount) y
	este pone en el jugador el atributo "Riding" con la especie (caballo,
	mustang, camello, elefante, reno). Aquí, cada cliente dibuja ESE animal
	bajo cada jugador que lo tenga (no bajo el suyo: el suyo ya lo lleva
	LobbyFauna), a ras del suelo y mirando hacia donde mira el jinete, con
	un trote suave si se mueve. Al bajarse, el atributo se borra y el
	animal desaparece.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local LobbyFauna = require(script.Parent:WaitForChild("LobbyFauna"))

local MountsClient = {}
local started = false

function MountsClient.start()
	if started then
		return
	end
	started = true
	local me = Players.LocalPlayer
	local folder = Instance.new("Folder")
	folder.Name = "OtherRiders"
	folder.Parent = workspace
	local mounts = {}

	local function clear(plr)
		local m = mounts[plr]
		if m then
			if m.anim and m.gestor then
				pcall(m.gestor.quitar, m.gestor, m.anim)
			end
			m.model:Destroy()
			mounts[plr] = nil
		end
	end

	local function watch(plr)
		if plr == me then
			return
		end
		local function update()
			local kind = plr:GetAttribute("Riding")
			local cur = mounts[plr]
			if cur and cur.kind == kind then
				return
			end
			clear(plr)
			if typeof(kind) == "string" then
				-- (16/11/2026) el animal voxel con sus clips de montar, si lo hay
				local okV, vm, va, vg = pcall(LobbyFauna.voxelMount, kind)
				if okV and vm then
					vm.Parent = folder
					mounts[plr] = { model = vm, anim = va, gestor = vg, kind = kind }
					return
				end
				local ok, model, rest = pcall(LobbyFauna.mountModel, kind)
				if ok and model then
					model.Parent = folder
					mounts[plr] = { model = model, rest = rest, kind = kind, phase = math.random() * 10 }
				end
			end
		end
		plr:GetAttributeChangedSignal("Riding"):Connect(update)
		update()
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		watch(plr)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(clear)

	RunService.RenderStepped:Connect(function()
		local t = os.clock()
		for plr, m in pairs(mounts) do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				local p = root.Position
				local look = root.CFrame.LookVector
				local yaw = math.atan2(-look.X, -look.Z)
				local speed = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
				-- un trote suave al andar (sube y baja un pelo)
				if m.anim then
					local cf = CFrame.new(p.X, Lobby.groundY(p) + 0.02, p.Z) * CFrame.Angles(0, yaw, 0)
					local giro = m.yaw and math.deg(math.atan2(math.sin(yaw - m.yaw), math.cos(yaw - m.yaw))) * 60 or 0
					m.yaw = yaw
					m.anim:mover(cf, speed, math.clamp(giro, -400, 400))
					-- de lejos el motor no lo mueve (LOD): se coloca aquí
					local cam = workspace.CurrentCamera
					if not m.placed or (cam and (cam.CFrame.Position - p).Magnitude > 140) then
						m.anim.raiz.CFrame = cf
						m.placed = true
					end
					continue
				end
				local bob = speed > 1 and math.abs(math.sin(t * 9 + m.phase)) * 0.18 or 0
				local base = CFrame.new(p.X, Lobby.groundY(p) + 0.12 + bob, p.Z) * CFrame.Angles(0, yaw, 0)
				for part, cf in pairs(m.rest) do
					part.CFrame = base * cf
				end
			elseif m.anim then
				m.anim.raiz.CFrame = CFrame.new(0, -500, 0)
			else
				for part in pairs(m.rest) do
					part.CFrame = CFrame.new(0, -500, 0)
				end
			end
		end
	end)
end

return MountsClient
