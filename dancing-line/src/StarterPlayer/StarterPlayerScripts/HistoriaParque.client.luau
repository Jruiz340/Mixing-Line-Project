--[[
	HistoriaParque (30/11/2026, TANDA D de la historia): la historia avanza en el
	parque con el progreso de CADA jugador (solo en su pantalla).

	El servidor arma en silencio (gris, cerrado) para todos el Escenario, el
	Gran Teclado y el Calderón (Historia/Lobby1) y el Mirador, el Muelle, el Foso
	y la Cámara del Eco (Historia/Lobby2). Aquí:
	  - se ADOPTAN esas piezas (ConstruirLobby1/2.adoptar: cada pieza lleva su
	    número "I"; con el streaming, las que vuelven se pintan otra vez);
	  - se pide la historia del jugador (GetHistoria) y se pinta con StoryData:
	    las teclas encendidas (golems despiertos), los estandartes, el Escenario
	    (0 gris … 5 completo), el Calderón que se encoge, y las zonas de la Fase
	    7 que se abren;
	  - las estatuas del teclado (TecladoGolems) despiertan: se les deja el
	    atributo local "HistoriaTeclas" (25 cifras: 0 dormido, 1 despierto, 2 dorado);
	  - la trampilla del Foso en la Caverna se abre con el Foso;
	  - cuando el servidor avisa (HistoriaCambio: un nivel completado, el
	    prólogo) se vuelve a pedir y se repinta; lo nuevo se anima (el Calderón
	    se encoge despacio y la tecla nueva se hunde y suena).
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Remotes = Modules:WaitForChild("Remotes")
local StoryData = require(Modules:WaitForChild("StoryData"))
local Historia = Modules:WaitForChild("Historia")
local CL1 = require(Historia:WaitForChild("Lobby1"):WaitForChild("ConstruirLobby1"))
local CL2 = require(Historia:WaitForChild("Lobby2"):WaitForChild("ConstruirLobby2"))

local getHistoria = Remotes:WaitForChild("GetHistoria", 30)
local historiaCambio = Remotes:WaitForChild("HistoriaCambio", 30)
if not (getHistoria and historiaCambio) then
	warn("[HistoriaParque] faltan los remotos de la historia")
	return
end

local lobby1, lobby2
local antes -- el último estado pintado (para animar lo nuevo)

local function pedir()
	local ok, prog = pcall(function()
		return getHistoria:InvokeServer()
	end)
	return ok and type(prog) == "table" and prog or nil
end

-- las 25 teclas: "0" dormido, "1" despierto, "2" dorado (afinado y coronado)
local function cifras(prog)
	local t = {}
	for n = 1, #StoryData.TECLAS do
		local id = StoryData.nivelDeTecla(n)
		local e = StoryData.estado(id, prog)
		if not StoryData.completado(prog, id) then
			t[n] = "0"
		elseif e == "maestro" then
			t[n] = "2"
		else
			t[n] = "1"
		end
	end
	return table.concat(t)
end

-- la trampilla del Foso en la Caverna (Caverna.TRAMPILLA): abierta con el Foso
local function trampilla(abierta)
	local lobby = workspace:FindFirstChild("Lobby")
	local tapa = lobby and lobby:FindFirstChild("TrampillaFoso", true)
	if not tapa then
		return
	end
	for _, p in tapa:GetDescendants() do
		if p:IsA("BasePart") and p:GetAttribute("Tapa") then
			p.Transparency = abierta and 1 or (p:GetAttribute("TransparenciaBase") or 0)
			p.CanCollide = not abierta
		end
	end
	tapa:SetAttribute("AbiertaLocal", abierta)
end

local function pintar(prog, animar)
	local oro = {}
	for _, id in ipairs(StoryData.ORDEN) do
		if StoryData.estado(id, prog) == "maestro" then
			oro[id] = true
		end
	end
	local est1, est2
	if lobby1 then
		local ok, res = pcall(CL1.aplicarProgreso, lobby1, prog, StoryData, oro)
		if ok then
			est1 = res
			-- el Calderón: si se encogió, despacio
			if animar and antes and antes.calderon and res.calderon < antes.calderon then
				pcall(CL1.Calderon.escala, lobby1, antes.calderon)
				pcall(CL1.Calderon.animarEscala, lobby1, res.calderon, 6)
			end
		else
			warn("[HistoriaParque] Lobby 1: " .. tostring(res))
		end
	end
	if lobby2 then
		local ok, res = pcall(CL2.aplicarProgreso, lobby2, prog, StoryData)
		if ok then
			est2 = res
		else
			warn("[HistoriaParque] Lobby 2: " .. tostring(res))
		end
	end
	local abiertas = StoryData.desbloqueados(prog)
	trampilla(abiertas.zona_foso == true)
	local s = cifras(prog)
	-- la tecla nueva: se hunde y vuelve (las estatuas despiertan solas)
	if animar and antes and antes.teclas and lobby1 then
		for n = 1, #s do
			if s:sub(n, n) ~= "0" and antes.teclas:sub(n, n) == "0" then
				task.spawn(function()
					pcall(CL1.Teclado.presionar, lobby1, n, true)
					task.wait(0.35)
					pcall(CL1.Teclado.presionar, lobby1, n, false)
				end)
			end
		end
	end
	player:SetAttribute("HistoriaTeclas", s)
	player:SetAttribute("HistoriaPistas", StoryData.actosCompletos(prog))
	antes = { teclas = s, calderon = est1 and est1.calderon, estado2 = est2 and est2.estado }
end

local function adoptar()
	local lobby = workspace:WaitForChild("Lobby", 120)
	if not lobby then
		return
	end
	local m1 = lobby:WaitForChild("Lobby1", 60)
	if m1 then
		local ok, res = pcall(CL1.adoptar, m1)
		if ok then
			lobby1 = res
		else
			warn("[HistoriaParque] adoptar Lobby 1: " .. tostring(res))
		end
	end
	local m2 = lobby:WaitForChild("Lobby2", 60)
	if m2 then
		local ok, res = pcall(CL2.adoptar, m2)
		if ok then
			lobby2 = res
		else
			warn("[HistoriaParque] adoptar Lobby 2: " .. tostring(res))
		end
	end
end

task.spawn(function()
	adoptar()
	local prog = pedir()
	if prog then
		pintar(prog, false)
	end
	historiaCambio.OnClientEvent:Connect(function()
		task.wait(0.2)
		local p = pedir()
		if p then
			pintar(p, true)
		end
	end)
end)
