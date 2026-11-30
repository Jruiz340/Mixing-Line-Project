--!strict
-- EscenaCamara (LocalScript/ModuleScript de cliente) · Mixing Line · Fase 8 · enlaza EscenaRunner con workspace.CurrentCamera.
-- Pone la cámara en Scriptable, aplica pos/look/fov/roll del solver en cada RenderStepped, dibuja el letterbox 2.35:1 (entra y sale en 0.5 s),
-- evita atravesar piezas (raycast y retroceso) y ofrece «mantener para saltar» (1 s). Al terminar restaura la cámara del juego.
--
--   local EC = require(...EscenaCamara)
--   local resolver = Mundo.nuevo({ escenario = ..., teclado = ..., calderon = ..., mirador = ... }, EscenasData)      -- o Mundo.desdeLobby(...)
--   local ctrl = EC.reproducir("C03", { resolver = resolver, ignorar = { personajes }, alTerminar = function() ... end })
--   -- con los clips: la escena de clips (Sombra.escena / GolemHistoria.escena) y la cámara arrancan juntas y se resincronizan por onEvento
--   local ctrl = EC.conClips("C03", actores, Sombra.escena, { resolver = resolver })
local Runner = require(script.Parent:WaitForChild("EscenaRunner")) :: any
local EC = {}

EC.ASPECTO = 2.35
EC.SALTAR_SEG = 1.0

local function servicio(nombre: string): any
	return (game :: any):GetService(nombre)
end

-- opciones = { resolver, velocidad = 1, ignorar = { Instance }, alPlano(i, plano), alTerminar(), padreGui = PlayerGui?, saltar = true, saltarSeg = 1.0 }
function EC.reproducir(id: string, opciones: any): any
	local op: any = opciones or {}
	assert(op.resolver ~= nil, "[EscenaCamara] falta opciones.resolver")
	local RunService, UIS = servicio("RunService"), servicio("UserInputService")
	local cam: any = (workspace :: any).CurrentCamera
	local guardado = { tipo = cam.CameraType, cf = cam.CFrame, fov = cam.FieldOfView }
	cam.CameraType = Enum.CameraType.Scriptable

	-- letterbox
	local gui: any = Instance.new("ScreenGui")
	gui.Name = "EscenaLetterbox"; gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 50
	local function barra(arriba: boolean): any
		local f: any = Instance.new("Frame")
		f.BackgroundColor3 = Color3.new(0, 0, 0); f.BorderSizePixel = 0
		f.Size = UDim2.new(1, 0, 0, 0)
		f.AnchorPoint = Vector2.new(0, if arriba then 0 else 1)
		f.Position = UDim2.new(0, 0, if arriba then 0 else 1, 0)
		f.Parent = gui
		return f
	end
	local arriba, abajo = barra(true), barra(false)
	local pista: any = Instance.new("TextLabel")
	pista.BackgroundTransparency = 1; pista.TextTransparency = 0.5; pista.TextColor3 = Color3.new(1, 1, 1); pista.TextSize = 14
	pista.AnchorPoint = Vector2.new(1, 1); pista.Position = UDim2.new(1, -12, 1, -6); pista.Size = UDim2.new(0, 220, 0, 18)
	pista.Text = "mantén pulsado para saltar"; pista.Parent = gui
	local pg = op.padreGui
	if not pg then
		local jugador = servicio("Players").LocalPlayer
		pg = jugador and jugador:WaitForChild("PlayerGui")
	end
	gui.Parent = pg

	-- (30/11/2026, Mixing Line) `op.marco`: el CFrame del Escenario en el parque.
	-- Las escenas se resuelven en el marco del Escenario (origen, +Z a la plaza);
	-- aquí se pasan al mundo (en el parque el Escenario no está en el origen).
	local marco: CFrame = op.marco or CFrame.identity
	local ignorar = op.ignorar or {}
	local rp: any = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = ignorar
	local function raycast(o: { number }, d: { number }, largo: number): number?
		local ow = marco * Vector3.new(o[1], o[2], o[3])
		local dw = marco:VectorToWorldSpace(Vector3.new(d[1] * largo, d[2] * largo, d[3] * largo))
		local r = (workspace :: any):Raycast(ow, dw, rp)
		return if r then (r.Position - ow).Magnitude else nil
	end

	local conexiones: { any } = {}
	local function conectar(senal: any, f: any)
		local c: any = senal:Connect(f)
		table.insert(conexiones, c)
	end
	local ctrl: any
	local terminada = false
	local function limpiar()
		if terminada then return end
		terminada = true
		for _, c in conexiones do c:Disconnect() end
		cam.CameraType = guardado.tipo; cam.CFrame = guardado.cf; cam.FieldOfView = guardado.fov
		gui:Destroy()
	end
	local function aplicar(e: any)
		cam.CFrame = marco * CFrame.lookAt(Vector3.new(e.pos[1], e.pos[2], e.pos[3]), Vector3.new(e.look[1], e.look[2], e.look[3])) * CFrame.Angles(0, 0, math.rad(e.roll))
		cam.FieldOfView = e.fov
		local vs = cam.ViewportSize
		local alto = math.max(0, (1 - (vs.X / vs.Y) / EC.ASPECTO) / 2) * e.letterbox
		arriba.Size = UDim2.new(1, 0, alto, 0); abajo.Size = UDim2.new(1, 0, alto, 0)
		pista.TextTransparency = if e.letterbox >= 1 then 0.5 else 1
	end
	ctrl = Runner.jugar(id, {
		resolver = op.resolver, velocidad = op.velocidad, raycast = raycast, alCamara = aplicar, alPlano = op.alPlano,
		alTerminar = function()
			limpiar()
			local fin: (() -> ())? = op.alTerminar
			if fin then fin() end
		end,
	})
	conectar(RunService.RenderStepped, function(dt: number) ctrl.paso(dt) end)

	-- mantener para saltar (espacio, intro, A del mando, toque largo)
	if op.saltar ~= false then
		local desde: number? = nil
		conectar(UIS.InputBegan, function(input: any, _procesado: boolean)
			local t = input.UserInputType
			if t == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.ButtonA then desde = os.clock() end
		end)
		conectar(UIS.InputEnded, function(_input: any, _p: boolean) desde = nil end)
		conectar(RunService.RenderStepped, function()
			if desde and os.clock() - desde >= (op.saltarSeg or EC.SALTAR_SEG) then desde = nil; ctrl.saltar() end
		end)
	end
	return ctrl
end

-- escenaClips = Sombra.escena | GolemHistoria.escena: function(id, actores, { velocidad, onEvento, alTerminar }) -> { cancelar, saltar }
-- La cámara manda el fin de escena; los eventos de clips resincronizan los cortes (ctrl.alEvento) y las pistas «accion» llegan por alAccion si el módulo de clips las expone.
function EC.conClips(id: string, actores: any, escenaClips: (string, any, any) -> any, opciones: any): any
	local op: any = opciones or {}
	local clips: any
	local usuarioFin: (() -> ())? = op.alTerminar
	local usuarioEvento: ((string, any, any) -> ())? = op.onEvento
	local camaraCtrl: any
	camaraCtrl = EC.reproducir(id, {
		resolver = op.resolver, velocidad = op.velocidad, ignorar = op.ignorar, alPlano = op.alPlano, padreGui = op.padreGui, saltar = op.saltar,
		alTerminar = function()
			local cancelar: (() -> ())? = if clips then clips.cancelar else nil
			if cancelar then cancelar() end
			if usuarioFin then usuarioFin() end
		end,
	})
	clips = escenaClips(id, actores, {
		velocidad = op.velocidad or 1,
		onEvento = function(ev: string, valor: any, pista: any)
			camaraCtrl.alEvento(ev, valor, pista)
			if usuarioEvento then usuarioEvento(ev, valor, pista) end
		end,
		alTerminar = function() camaraCtrl.saltar() end,
	})
	return { camara = camaraCtrl, clips = clips, saltar = function() camaraCtrl.saltar() end }
end

return EC
