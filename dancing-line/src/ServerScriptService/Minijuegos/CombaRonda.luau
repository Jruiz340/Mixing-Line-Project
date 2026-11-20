--!strict
--[[
	CombaRonda (ModuleScript, SERVIDOR) · La Comba de los Golems — estado de la ronda, SIN servicios de Roblox (se prueba en luau).
	CombaServidor lo envuelve con RemoteEvents, el reloj (workspace:GetServerTimeNow()) y el pago.

	espera  -> (1er jugador en la cola) cuenta atrás de la cola R.ESPERA s (R.ESPERA_LLENO si hay 12)
	prepara -> semilla + t0 = ahora + R.PREPARACION (intro de cámara + 3-2-1 en el cliente)
	juego   -> cada cliente manda sus despegues; el servidor re-juzga con CombaPatrones y elimina con R.GRACIA s de margen de red
	fin     -> clasificación, récord y score validado por jugador (R.FIN s) -> espera

	Eventos que devuelve actualizar(): { tipo = "cola" | "inicio" | "eliminado" | "fin" | "espera", ... } (CombaServidor los reenvía).
]]
local P: any
if script then   -- Roblox: junto a este módulo o en ReplicatedStorage.Minijuegos.Comba
	local m = (script.Parent :: Instance):FindFirstChild("CombaPatrones")
		or game:GetService("ReplicatedStorage"):WaitForChild("DancingLine"):WaitForChild("Minijuegos"):WaitForChild("Comba"):WaitForChild("CombaPatrones")
	P = require(m :: ModuleScript)
else             -- luau de línea de comandos (pruebas)
	P = (require :: any)("./CombaPatrones")
end

local R = {}
R.__index = R
R.MAX = 12
R.ESPERA = 10            -- s de cola desde que entra el primero
R.ESPERA_LLENO = 3
-- (Mixing Line, 19/11/2026) 9,5 s (antes 7,5): a 70 bpm la cuenta es más larga y
-- el dueño la notaba "demasiado rápida"
R.PREPARACION = 9.5      -- s entre "inicio" y t0 (recorrido de cámara ~4.6 s + cuenta 3-2-1)
R.GRACIA = 0.5           -- s de margen para que lleguen los saltos antes de juzgar un golpe
R.FIN = 7                -- s mostrando resultados antes de abrir la cola
R.TOLERANCIA_FUTURO = 0.25
R.MIN_ENTRE_SALTOS = 0.12

function R.nuevo(semillaFn: (() -> number)?)
	local self = setmetatable({}, R)
	self.estado = "espera"
	self.cola = {} :: { any }
	self.jugadores = {} :: { [any]: any }
	self.orden = {} :: { any }
	self.tCola = nil :: number?
	self.t0 = 0
	self.plan = nil :: any
	self.semillaFn = semillaFn or function() return math.random(1, 2 ^ 30) end
	self.record = { saltos = 0, nombre = "" }
	self.scores = {} :: { [any]: number }
	self.tFin = 0
	return self
end

local function enCola(self, id): number?
	for i, c in self.cola do if c.id == id then return i end end
	return nil
end

function R:unirse(id: any, nombre: string, ahora: number): (boolean, string?)
	if self.estado ~= "espera" then return false, "ronda_en_curso" end
	if enCola(self, id) then return true, nil end
	if #self.cola >= R.MAX then return false, "lleno" end
	table.insert(self.cola, { id = id, nombre = nombre })
	if not self.tCola then self.tCola = ahora end
	return true, nil
end

function R:salir(id: any, ahora: number)
	local i = enCola(self, id)
	if i then table.remove(self.cola, i) end
	if #self.cola == 0 then self.tCola = nil end
	local j = self.jugadores[id]
	if j and j.vivo and self.estado == "juego" then
		self:_eliminar(j, ahora - self.t0, "abandono", j.est and j.est.saltos or 0)
	end
end

function R:quedaCola(ahora: number): number
	if not self.tCola then return R.ESPERA end
	local limite = if #self.cola >= R.MAX then R.ESPERA_LLENO else R.ESPERA
	return math.max(0, limite - (ahora - self.tCola))
end

-- despegue: s desde t0 (el cliente ya restó settings.offset)
function R:salto(id: any, despegue: number, ahora: number): boolean
	local j = self.jugadores[id]
	if not (j and j.vivo and self.estado == "juego") then return false end
	if despegue > (ahora - self.t0) + R.TOLERANCIA_FUTURO then return false end          -- no se aceptan saltos "del futuro"
	local ult = j.saltos[#j.saltos]
	if ult and despegue < ult + R.MIN_ENTRE_SALTOS then return false end                 -- ni ráfagas imposibles
	table.insert(j.saltos, despegue)
	return true
end

-- el cliente avisa de que se enredó (se acepta siempre: sólo puede perjudicarle)
function R:caida(id: any, ahora: number)
	local j = self.jugadores[id]
	if j and j.vivo and self.estado == "juego" then
		local est = P.evaluar(self.plan, j.saltos, ahora - self.t0 - R.GRACIA)
		self:_eliminar(j, ahora - self.t0, "enredo", est.saltos)
	end
end

function R:vivos(): number
	local n = 0
	for _, j in self.jugadores do if j.vivo then n += 1 end end
	return n
end

function R:_eliminar(j: any, t: number, causa: string, saltos: number, golpe: number?)
	j.vivo = false
	j.tCaida = t
	j.golpeCaida = golpe or P.golpeEn(self.plan, t)
	j.causa = causa
	j.saltosFin = saltos
	table.insert(self._eventos, { tipo = "eliminado", id = j.id, nombre = j.nombre, causa = causa, saltos = saltos, t = t, golpe = j.golpeCaida })
end

function R:actualizar(ahora: number): { any }
	self._eventos = {}
	local ev = self._eventos
	if self.estado == "espera" then
		if #self.cola > 0 and self:quedaCola(ahora) <= 0 then
			self.estado = "juego"
			self.plan = P.generar(self.semillaFn())
			self.t0 = ahora + R.PREPARACION
			self.jugadores, self.orden, self.scores = {}, {}, {}
			for k, c in self.cola do
				local j = { id = c.id, nombre = c.nombre, puesto = k, vivo = true, saltos = {}, est = nil, sitio = k }
				self.jugadores[c.id] = j
				table.insert(self.orden, c.id)
			end
			table.insert(ev, { tipo = "inicio", semilla = self.plan.semilla, t0 = self.t0, jugadores = table.clone(self.cola) })
			self.cola, self.tCola = {}, nil
		end
	elseif self.estado == "juego" then
		local t = ahora - self.t0
		local antes = self:vivos()
		for _, id in self.orden do
			local j = self.jugadores[id]
			if j.vivo then
				local est = P.evaluar(self.plan, j.saltos, t - R.GRACIA)
				j.est = est
				if est.eliminado then self:_eliminar(j, est.eliminado.t, est.eliminado.causa, est.saltos, est.eliminado.golpe) end
			end
		end
		-- puestos: los que caen en el mismo golpe comparten puesto (= vivos antes de caer)
		local caidos = {}
		for _, e in ev do if e.tipo == "eliminado" then table.insert(caidos, e) end end
		table.sort(caidos, function(a, b) return a.golpe < b.golpe end)
		local vivosAntes = antes
		local k = 1
		while k <= #caidos do
			local g = caidos[k].golpe
			local grupo = {}
			while k <= #caidos and caidos[k].golpe == g do table.insert(grupo, caidos[k]); k += 1 end
			for _, e in grupo do e.puesto = vivosAntes; self.jugadores[e.id].puesto = vivosAntes end
			vivosAntes -= #grupo
		end
		local n = self:vivos()
		local total = #self.orden
		local fin = (total > 1 and n <= 1) or (total == 1 and n == 0) or t > self.plan.duracion + R.GRACIA + 0.5
		if fin then self:_terminar(ahora, caidos) end
	elseif self.estado == "fin" then
		if ahora - self.tFin >= R.FIN then
			self.estado = "espera"
			table.insert(ev, { tipo = "espera" })
		end
	end
	return ev
end

function R:_terminar(ahora: number, ultimos: { any })
	local ev = self._eventos
	local total = #self.orden
	local ganadores = {}
	for _, id in self.orden do
		local j = self.jugadores[id]
		if j.vivo then j.puesto = 1; j.saltosFin = j.est and j.est.saltos or 0; table.insert(ganadores, id) end
	end
	-- nadie en pie: ganan los que cayeron en el último golpe (empate)
	if #ganadores == 0 and total > 1 then
		for _, e in ultimos do
			if e.golpe == ultimos[#ultimos].golpe then self.jugadores[e.id].puesto = 1; table.insert(ganadores, e.id) end
		end
	end
	local clasif = {}
	local mejor = nil
	for _, id in self.orden do
		local j = self.jugadores[id]
		local gana = table.find(ganadores, id) ~= nil and (total > 1 or j.vivo)
		local esRecord = false
		if j.saltosFin > self.record.saltos then
			self.record = { saltos = j.saltosFin, nombre = j.nombre }
			mejor = j; esRecord = true
		end
		local score = P.score(j.saltosFin, gana)
		self.scores[id] = score
		table.insert(clasif, { id = id, nombre = j.nombre, puesto = j.puesto, saltos = j.saltosFin, ganador = gana, score = score,
			rango = P.rango(j.saltosFin, j.puesto, total, esRecord), causa = j.causa })
	end
	table.sort(clasif, function(a, b) if a.puesto ~= b.puesto then return a.puesto < b.puesto end return a.saltos > b.saltos end)
	self.estado = "fin"
	self.tFin = ahora
	table.insert(ev, { tipo = "fin", clasificacion = clasif, ganadores = ganadores, record = table.clone(self.record), nuevoRecord = mejor ~= nil })
end

-- Score máximo validado de la última ronda (para recortar el claim "tiles" en Minigames.claimGame)
function R:scoreMaximo(id: any): number
	return self.scores[id] or 0
end

-- Estado para un jugador que entra a mitad (espectador)
function R:instantanea(ahora: number)
	local vivos = {}
	for _, id in self.orden do local j = self.jugadores[id]; if j.vivo then table.insert(vivos, id) end end
	return { estado = self.estado, semilla = self.plan and self.plan.semilla, t0 = self.t0, cola = self.cola, queda = self:quedaCola(ahora),
		vivos = vivos, total = #self.orden, record = self.record }
end

return R
