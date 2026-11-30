--[[
	CalidadGrafica (21/11/2026, el dueño: "optimizar el lobby para usuarios de
	celular o configuración gráfica ajustable"). Solo en el CLIENTE.

	Medido con Play (19/11): el jugador tiene ~45.000 piezas a la vista, ~18.500
	con sombra (la mayoría pequeñas), 328 luces, ~40 efectos de partículas y
	~200 seres animados (animales, golems), y en Studio iba a ~15 FPS.

	Niveles (Ajustes -> Gráficos -> Calidad; se guarda en _settings.calidad):
	  auto   elige según el aparato: teléfono -> baja, tableta -> media, PC -> alta
	  alta   todo, salvo la sombra de las piezas diminutas (no se nota)
	  media  sin sombra en piezas de menos de 4 studs; luces, efectos y seres
	         lejanos (más de 180 / 160 / 220 studs) apagados o escondidos
	  baja   sin sombras; luces, efectos y seres a partir de 70 / 70 / 130 studs;
	         sin rayos de sol ni desenfoque
	Lo apagado por aquí lleva el atributo "CG" y solo esto lo vuelve a encender
	(si otro código apagó una luz, aquí no se toca).

	CalidadGrafica.aplicar(nivel)   "auto" | "baja" | "media" | "alta"
	CalidadGrafica.real()           el nivel en uso ("auto" ya resuelto)
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")

local CG = {}

CG.PARAMS = {
	alta = { sombraMin = 1.5, luces = math.huge, particulas = math.huge, seres = math.huge, efectos = true },
	media = { sombraMin = 4, luces = 180, particulas = 160, seres = 220, efectos = true },
	-- (en baja las sombras se quitan del todo con GlobalShadows: las piezas no se tocan más)
	baja = { sombraMin = 4, luces = 70, particulas = 70, seres = 130, efectos = false, sinSombras = true },
}
-- carpetas de seres animados del cliente (se esconden de lejos)
CG.SERES = { "LobbyFauna", "Golems" }

local nivel = "alta"
local arrancado = false
local luces, emisores = {}, {}
local seres = {} -- [Model] = { partes = {...}, oculto = bool }

function CG.auto(): string
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		local cam = workspace.CurrentCamera
		local v = cam and cam.ViewportSize or Vector2.new(800, 400)
		return if math.min(v.X, v.Y) < 600 then "baja" else "media"
	end
	return "alta"
end

function CG.real(): string
	return nivel
end

-- la sombra de una pieza pequeña: fuera. Se apunta cuál se quitó desde aquí
-- para devolverla si se sube la calidad (tabla débil: no retiene piezas)
local sinSombra = setmetatable({}, { __mode = "k" })
local function sombra(p: BasePart)
	if p.CastShadow then
		local s = p.Size
		if math.max(s.X, s.Y, s.Z) < CG.PARAMS[nivel].sombraMin then
			p.CastShadow = false
			sinSombra[p] = true
		end
	end
end

local function apuntar(d: Instance)
	if d:IsA("BasePart") then
		sombra(d)
	elseif d:IsA("Light") then
		luces[d] = true
	elseif d:IsA("ParticleEmitter") then
		emisores[d] = true
	end
end

local function posDe(o: Instance): Vector3?
	local p = o.Parent
	if p and p:IsA("BasePart") then
		return p.Position
	elseif p and p:IsA("Attachment") then
		return p.WorldPosition
	end
	return nil
end

-- enciende o apaga lo que se apagó desde aquí (atributo "CG")
local function poner(o: any, on: boolean)
	if on then
		if o:GetAttribute("CG") then
			o:SetAttribute("CG", nil)
			o.Enabled = true
		end
	elseif o.Enabled then
		o.Enabled = false
		o:SetAttribute("CG", true)
	end
end

local function partesDe(m: Instance)
	local l = {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then
			table.insert(l, d)
		end
	end
	return l
end

local function esconder(m: Model, oculto: boolean)
	local s = seres[m]
	if not s then
		s = { partes = partesDe(m), oculto = false }
		seres[m] = s
	end
	if s.oculto == oculto then
		return
	end
	s.oculto = oculto
	for _, p in s.partes do
		if p.Parent then
			p.LocalTransparencyModifier = if oculto then 1 else 0
		end
	end
end

--[[
	(30/11/2026, tanda 6 del Campamento en dos pisos) LOS DOS PISOS: lo de un
	piso no se ve desde el otro (la roca de la cueva lo tapa), pero se dibujaba
	igual: desde la plaza, la Caverna y sus grutas están "cerca" (justo debajo)
	y sus ~90 luces seguían encendidas. Ahora, en todos los niveles de calidad:
	  - las luces y los efectos del OTRO piso, apagados;
	  - arriba se esconde la Caverna con todo lo que bajó (menos la boca del
	    montacargas, que está en la plaza); abajo, el Escenario de la historia,
	    el Gran Teclado y el Calderón (LocalTransparencyModifier: solo en este
	    cliente; lo que llega luego por streaming también se esconde).
]]
CG.PISO_ABAJO = { "Caverna", "Game_tambor", "Game_comba", "Game_duelo", "Game_orquesta", "Game_campanas", "BoardClub", "Academy", "Room_taller", "Room_baile" }
CG.PISO_ARRIBA = { "Lobby1" }
-- lo que se queda a la vista aunque esté dentro de un modelo del otro piso
CG.SIEMPRE = { MontacargasArriba = true, MontacargasGaleria = true }
local CavernaM, ORIGEN = nil, nil
local function abajo(p: Vector3): boolean
	if not CavernaM then
		local ok = pcall(function()
			local M = script.Parent
			CavernaM = require(M:WaitForChild("Caverna", 5))
			ORIGEN = require(M:WaitForChild("Lobby", 5)).ORIGIN
		end)
		if not ok or not CavernaM then
			return false
		end
	end
	return CavernaM.dentro(p, ORIGEN)
end

local ocultosPiso = {} -- [Model] = { partes = {...}, conn = RBXScriptConnection }
local function siempreVisible(d: Instance, m: Instance): boolean
	local q = d.Parent
	while q and q ~= m do
		if CG.SIEMPRE[q.Name] then
			return true
		end
		q = q.Parent
	end
	return false
end
local function ocultarPiso(m: Model, oculto: boolean)
	local s = ocultosPiso[m]
	if oculto and not s then
		s = { partes = {} }
		for _, d in m:GetDescendants() do
			if (d:IsA("BasePart") or d:IsA("Decal")) and not siempreVisible(d, m) then
				d.LocalTransparencyModifier = 1
				table.insert(s.partes, d)
			end
		end
		s.conn = m.DescendantAdded:Connect(function(d)
			if (d:IsA("BasePart") or d:IsA("Decal")) and not siempreVisible(d, m) then
				d.LocalTransparencyModifier = 1
				table.insert(s.partes, d)
			end
		end)
		ocultosPiso[m] = s
	elseif not oculto and s then
		s.conn:Disconnect()
		for _, d in s.partes do
			if d.Parent then
				d.LocalTransparencyModifier = 0
			end
		end
		ocultosPiso[m] = nil
	end
end

-- una vuelta: luces, efectos y seres según la distancia a la cámara
local function vuelta()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local c = cam.CFrame.Position
	local P = CG.PARAMS[nivel]
	local camAbajo = abajo(c)
	-- los modelos de cada piso: se esconde el del otro
	local lobby = workspace:FindFirstChild("Lobby")
	if lobby then
		for _, nombre in CG.PISO_ABAJO do
			local m = lobby:FindFirstChild(nombre)
			if m then
				ocultarPiso(m, not camAbajo)
			end
		end
		for _, nombre in CG.PISO_ARRIBA do
			local m = lobby:FindFirstChild(nombre)
			if m then
				ocultarPiso(m, camAbajo)
			end
		end
	end
	for m in ocultosPiso do
		if not m.Parent then
			ocultosPiso[m].conn:Disconnect()
			ocultosPiso[m] = nil
		end
	end
	for o in luces do
		if not o.Parent then
			luces[o] = nil
		else
			local p = posDe(o)
			if p then
				poner(o, (p - c).Magnitude <= P.luces and abajo(p) == camAbajo)
			end
		end
	end
	for o in emisores do
		if not o.Parent then
			emisores[o] = nil
		else
			local p = posDe(o)
			if p then
				poner(o, (p - c).Magnitude <= P.particulas and abajo(p) == camAbajo)
			end
		end
	end
	for _, nombre in CG.SERES do
		local carpeta = workspace:FindFirstChild(nombre, true)
		if carpeta then
			for _, m in carpeta:GetChildren() do
				if m:IsA("Model") then
					local r = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
					if r then
						esconder(m, (r.Position - c).Magnitude > P.seres)
					end
				end
			end
		end
	end
	for m in seres do
		if not m.Parent then
			seres[m] = nil
		end
	end
	-- en baja, fuera rayos de sol y desenfoque
	for _, e in Lighting:GetChildren() do
		if e:IsA("SunRaysEffect") or e:IsA("DepthOfFieldEffect") then
			poner(e, P.efectos)
		end
	end
end

local function arrancar()
	if arrancado then
		return
	end
	arrancado = true
	task.spawn(function()
		local n = 0
		for _, d in workspace:GetDescendants() do
			apuntar(d)
			n += 1
			if n % 4000 == 0 then
				task.wait()
			end
		end
	end)
	workspace.DescendantAdded:Connect(apuntar)
	task.spawn(function()
		while true do
			pcall(vuelta)
			task.wait(1)
		end
	end)
end

function CG.aplicar(pedido: string?)
	local n = pedido
	if n ~= "baja" and n ~= "media" and n ~= "alta" then
		n = CG.auto()
	end
	local antes = nivel
	nivel = n
	arrancar()
	-- al subir de calidad, vuelven las sombras que se quitaron de más
	if CG.PARAMS[n].sombraMin < CG.PARAMS[antes].sombraMin then
		local min = CG.PARAMS[n].sombraMin
		for p in sinSombra do
			local s = p.Size
			if math.max(s.X, s.Y, s.Z) >= min then
				p.CastShadow = true
				sinSombra[p] = nil
			end
		end
	end
	-- al bajar de calidad, otra pasada de sombras con el nuevo tamaño
	if CG.PARAMS[n].sombraMin > CG.PARAMS[antes].sombraMin then
		task.spawn(function()
			local k = 0
			for _, d in workspace:GetDescendants() do
				if d:IsA("BasePart") then
					sombra(d)
				end
				k += 1
				if k % 4000 == 0 then
					task.wait()
				end
			end
		end)
	end
	pcall(vuelta)
	return n
end

-- ¿quitar todas las sombras? (lo mira PausaV5 al poner GlobalShadows)
function CG.sinSombras(): boolean
	return CG.PARAMS[nivel].sinSombras == true
end

return CG
