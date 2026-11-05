--[[
	TunnelRunners — las líneas que salen de un túnel y entran en otro
	(04/11/2026; el dueño: "que una que otra línea salga de un mini túnel A
	en el bosque, se invente un recorrido sin atravesar nada y entre en un
	túnel B; con los accesorios, o que sea una de las skins; no tantas").

	Los recorridos y las bocas los pone Lobby (Lobby.tunnelPaths, las
	bocas en el servidor). Aquí, en la pantalla de cada jugador:
	  - cada túnel echa una carrera cada rato (con pausas distintas, para
	    que no salgan todas a la vez);
	  - en cada carrera corre un diseño de la tienda al azar: o una LÍNEA
	    (con su estela y su adorno, LineLook, como al jugar) que va
	    dibujando sus tramos y luego se apaga, o un PERSONAJE 3D (que es la
	    línea, sin tramos);
	  - a media escala (no es un nivel) y solo con el jugador cerca (NEAR);
	    lejos, no se arma nada.

	TunnelRunners.start() -> { setActive(on), destroy() }
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local Skins = require(Modules:WaitForChild("Skins"))
local Config = require(Modules:WaitForChild("Config"))
local LineLook = require(script.Parent:WaitForChild("LineLook"))

local TunnelRunners = {}

TunnelRunners.SCALE = 0.6 -- del tamaño de la línea del juego
TunnelRunners.SPEED = 15 -- studs por segundo
TunnelRunners.NEAR = 230 -- a menos de esto corren
TunnelRunners.FADE = 1.2 -- segundos que tarda en apagarse lo dibujado
TunnelRunners.REST = { 5, 11 } -- pausa entre carreras (segundos)
TunnelRunners.FIGURE_CHANCE = 0.4

-- Lo que puede salir: líneas, estelas, adornos y personajes de la tienda.
local POOL = { line = {}, trail = {}, head = {}, figure = {} }
for _, s in ipairs(Skins.LIST) do
	local kind = Skins.kindOf(s)
	if POOL[kind] and Skins.visible(s) and not s.avatar then
		table.insert(POOL[kind], s)
	end
end

local function pick(rng, list, fallback)
	if #list == 0 then
		return fallback
	end
	return list[rng:NextInteger(1, #list)]
end

function TunnelRunners.start()
	local self = { active = true }
	local folder = Instance.new("Folder")
	folder.Name = "TunnelRunners"
	folder.Parent = workspace
	local rng = Random.new()
	local scale = TunnelRunners.SCALE
	local w, h = Config.lineWidth * scale, Config.lineHeight * scale

	local runners = {}
	for i, path in ipairs(Lobby.tunnelPaths()) do
		local pts = {}
		for k, p in ipairs(path.points) do
			pts[k] = Vector3.new(p.X, Lobby.GRASS_TOP, p.Z)
		end
		local lengths, total = {}, 0
		for k = 1, #pts - 1 do
			lengths[k] = (pts[k + 1] - pts[k]).Magnitude
			total += lengths[k]
		end
		local mid = Vector3.zero
		for _, p in ipairs(pts) do
			mid += p
		end
		table.insert(runners, {
			pts = pts, lengths = lengths, total = total, center = mid / #pts,
			segments = {}, look = nil, figure = false,
			-- la primera salida, escalonada
			startAt = os.clock() + 2 + i * 3.5, running = false,
		})
	end

	local function clearRun(r)
		if r.look then
			r.look:destroy()
			r.look = nil
		end
		for _, seg in ipairs(r.segments) do
			seg:Destroy()
		end
		r.segments = {}
		r.running = false
	end

	local function startRun(r, now)
		clearRun(r)
		r.running = true
		r.startAt = now
		r.figure = rng:NextNumber() < TunnelRunners.FIGURE_CHANCE and #POOL.figure > 0
		local line = pick(rng, POOL.line, Skins.byId("clasica"))
		local opts = {
			line = line,
			theme = Lobby.theme,
			scale = Config.lineWidth / 2.8 * scale,
			lineHeight = h,
		}
		if r.figure then
			opts.figure = pick(rng, POOL.figure, nil)
			opts.figureScale = Config.figureScale
		else
			-- la mitad de las veces con estela y adorno, la otra solo la línea
			opts.trail = rng:NextNumber() < 0.6 and pick(rng, POOL.trail, nil) or Skins.byId("sinestela")
			opts.head = rng:NextNumber() < 0.6 and pick(rng, POOL.head, nil) or Skins.byId("sincabeza")
		end
		local ok, look = pcall(LineLook.new, folder, opts)
		if ok then
			r.look = look
		end
		for k = 1, #r.pts - 1 do
			local seg = Instance.new("Part")
			seg.Name = "TunnelLine"
			seg.Anchored = true
			seg.CanCollide = false
			seg.CanQuery = false
			seg.CanTouch = false
			seg.CastShadow = false
			seg.TopSurface = Enum.SurfaceType.Smooth
			seg.BottomSurface = Enum.SurfaceType.Smooth
			seg.Size = Vector3.new(0.05, 0.05, 0.05)
			seg.CFrame = CFrame.new(r.pts[1] - Vector3.new(0, 50, 0))
			pcall(Skins.apply, seg, line, Lobby.theme, k)
			if r.look then
				pcall(r.look.styleSegment, r.look, seg)
			end
			seg.Parent = folder
			r.segments[k] = seg
		end
	end

	local function stepRun(r, now)
		local elapsed = now - r.startAt
		local d = elapsed * TunnelRunners.SPEED
		local acc = 0
		local headAt, headDir = nil, nil
		local fading = d > r.total
		local fadeK = fading and math.clamp((d - r.total) / (TunnelRunners.FADE * TunnelRunners.SPEED), 0, 1) or 0
		for k, seg in ipairs(r.segments) do
			local a, b = r.pts[k], r.pts[k + 1]
			local len = r.lengths[k]
			local along = math.clamp(d - acc, 0, len)
			local dir = (b - a).Unit
			if along > 0 then
				-- la regla de la esquina: el tramo que termina se queda el cubo
				local extend = (along >= len) and w / 2 or 0
				local l = along + extend
				local c = a + dir * (l / 2) + Vector3.new(0, h / 2, 0)
				seg.Size = Vector3.new(w, h, l)
				seg.CFrame = CFrame.lookAt(c, c + dir)
				if not r.figure then
					seg.Transparency = fadeK
				end
			end
			if along > 0 and along < len then
				headAt, headDir = a + dir * along, dir
			end
			acc += len
		end
		if r.look then
			if headAt then
				pcall(r.look.update, r.look, headAt + Vector3.new(0, h / 2, 0), headDir, false)
			else
				-- ya entró en el túnel: sin cabeza ni personaje
				r.look:destroy()
				r.look = nil
			end
		end
		if fading and fadeK >= 1 then
			clearRun(r)
			r.startAt = now + rng:NextNumber(TunnelRunners.REST[1], TunnelRunners.REST[2])
		end
	end

	local player = Players.LocalPlayer
	self.connection = RunService.Heartbeat:Connect(function()
		if not self.active then
			return
		end
		local now = os.clock()
		local camera = workspace.CurrentCamera
		local character = player and player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local eye = root and root.CFrame.Position or (camera and camera.Focus.Position) or Lobby.ORIGIN
		for _, r in ipairs(runners) do
			local near = ((r.center - eye) * Vector3.new(1, 0, 1)).Magnitude < TunnelRunners.NEAR
			if r.running then
				if near then
					stepRun(r, now)
				else
					clearRun(r)
					r.startAt = now + 2
				end
			elseif near and now >= r.startAt then
				startRun(r, now)
			end
		end
	end)

	function self.setActive(on)
		self.active = on
		folder.Parent = on and workspace or nil
		if not on then
			for _, r in ipairs(runners) do
				clearRun(r)
			end
		end
	end

	function self.destroy()
		if self.connection then
			self.connection:Disconnect()
		end
		for _, r in ipairs(runners) do
			clearRun(r)
		end
		folder:Destroy()
	end

	return self
end

return TunnelRunners
