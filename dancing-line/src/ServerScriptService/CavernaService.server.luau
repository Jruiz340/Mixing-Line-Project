--[[
	CavernaService (29/11/2026): los MONTACARGAS de la Caverna (Lobby →
	Caverna.construir). Al usar el aviso "Bajar" / "Subir", el jugador viaja al
	otro montacargas (el atributo Destino del aviso). Su cliente funde la
	pantalla a negro (CavernaCliente) mientras tanto.
]]
local Players = game:GetService("Players")

local ESPERA = 0.35 -- s: lo que tarda en fundirse a negro

local function conectar(pp)
	if pp:GetAttribute("_conectado") then
		return
	end
	pp:SetAttribute("_conectado", true)
	pp.Triggered:Connect(function(player)
		local destino = pp:GetAttribute("Destino")
		local ch = player.Character
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		if typeof(destino) ~= "Vector3" or not root then
			return
		end
		if player:GetAttribute("CavernaViaje") then
			return
		end
		player:SetAttribute("CavernaViaje", true)
		task.delay(ESPERA, function()
			-- (29/11/2026) que el suelo de llegada ya esté cargado en su
			-- cliente antes de moverlo (con StreamingEnabled, si no, se cae
			-- antes de que llegue el terreno); quieto mientras tanto
			pcall(function()
				player:RequestStreamAroundAsync(destino, 4)
			end)
			if ch.Parent then
				root.Anchored = true
				ch:PivotTo(CFrame.new(destino) * root.CFrame.Rotation)
				task.delay(0.4, function()
					if root.Parent then
						root.Anchored = false
					end
				end)
			end
			task.delay(0.6, function()
				player:SetAttribute("CavernaViaje", nil)
			end)
		end)
	end)
end

task.spawn(function()
	local lobby = workspace:WaitForChild("Lobby", 120)
	local cav = lobby and lobby:WaitForChild("Caverna", 60)
	if not cav then
		warn("[CavernaService] no está la Caverna en el lobby")
		return
	end
	for _, d in cav:GetDescendants() do
		if d:IsA("ProximityPrompt") and d.Name == "PromptCaverna" then
			conectar(d)
		end
	end
	-- (29/11/2026) y los que lleguen después (el de la Galería)
	cav.DescendantAdded:Connect(function(d)
		if d:IsA("ProximityPrompt") and d.Name == "PromptCaverna" then
			conectar(d)
		end
	end)
end)

Players.PlayerRemoving:Connect(function() end)
