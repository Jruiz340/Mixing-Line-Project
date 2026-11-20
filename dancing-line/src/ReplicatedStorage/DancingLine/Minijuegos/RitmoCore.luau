--[[
	RitmoCore (ModuleScript, CLIENTE) · núcleo común de los 5 minijuegos de ritmo de Mixing Line
	(Tambor, Comba, Duelo, Orquesta, Campanería). Sin dependencias de UI ni de zona.

	  local RC = require(ReplicatedStorage.Minijuegos.RitmoCore)
	  local reloj = RC.Reloj.nuevo(100)                 -- bpm
	  reloj:iniciar(0.6 * 4)                            -- el tiempo 0 cae dentro de 4 golpes (cuenta 3-2-1-¡YA!)
	  local juez = RC.Juez.nuevo(settings.offset)       -- retraso calibrado (Calibrate.luau), 0..0.3 s
	  local res = juez:juzgar(reloj:ahora(), tiempoObjetivo)   -- {tipo="perfecto"|"bien"|"justo"|"fallo", error=s, puntos=n}
	  local marcador = RC.Marcador.nuevo()               -- combo, fiebre x2, rango
	  local flujo = RC.Flujo.nuevo({ menu = fn, cuenta = fn, juego = fn, resultados = fn, salir = fn })

	Reloj: os.clock() (monótono) con compensación de la latencia de audio: el juego programa los sonidos en el tiempo
	del reloj y el juez compara el toque MENOS settings.offset (el instante en que el jugador CREYÓ oír el golpe),
	igual que LineClient (musicTime() - settings.offset).
]]
local RC = {}

-------------------------------------------------------------------------------- Reloj
local Reloj = {}
Reloj.__index = Reloj
RC.Reloj = Reloj

function Reloj.nuevo(bpm: number)
	local self = setmetatable({}, Reloj)
	self.bpm = bpm
	self.beat = 60 / bpm
	self.t0 = nil :: number?
	self.pausado = nil :: number?
	return self
end

-- adelanto: segundos hasta el tiempo 0 (normalmente 4 golpes de cuenta)
function Reloj:iniciar(adelanto: number?)
	self.t0 = os.clock() + (adelanto or 0)
	self.pausado = nil
end

function Reloj:ahora(): number          -- segundos desde el tiempo 0 (negativo durante la cuenta)
	if not self.t0 then return 0 end
	return (self.pausado or os.clock()) - self.t0
end

function Reloj:tiempo(): number          -- en golpes (beats), fraccional
	return self:ahora() / self.beat
end

function Reloj:segundosDe(golpe: number): number return golpe * self.beat end

function Reloj:cambiarBpm(bpm: number)  -- mantiene el golpe actual
	local g = self:tiempo()
	self.bpm, self.beat = bpm, 60 / bpm
	self.t0 = (self.pausado or os.clock()) - g * self.beat
end

function Reloj:pausar() if not self.pausado then self.pausado = os.clock() end end
function Reloj:reanudar()
	if self.pausado and self.t0 then self.t0 += os.clock() - self.pausado; self.pausado = nil end
end

-- Llama a fn(golpe) en cada golpe entero (desde el cliente, RenderStepped/Heartbeat). Devuelve la conexión.
function Reloj:alCompas(fn: (number) -> ()): RBXScriptConnection
	local ultimo = math.floor(self:tiempo()) - 1
	return game:GetService("RunService").Heartbeat:Connect(function()
		local g = math.floor(self:tiempo())
		while ultimo < g do ultimo += 1; fn(ultimo) end
	end)
end

-------------------------------------------------------------------------------- Juez
local Juez = {}
Juez.__index = Juez
RC.Juez = Juez

-- Ventanas en segundos (a cada lado del golpe) y puntos. Ajustables por juego.
-- (Mixing Line, 19/11/2026, el dueño: "no doy con ninguna") más margen:
-- antes ±50/100/150 ms, demasiado justo para Roblox (entrada y sonido).
RC.VENTANAS = {
	{ tipo = "perfecto", ventana = 0.070, puntos = 3 },
	{ tipo = "bien", ventana = 0.130, puntos = 2 },
	{ tipo = "justo", ventana = 0.200, puntos = 1 },
}
RC.MAX_VENTANA = 0.200

function Juez.nuevo(offset: number?, ventanas: { any }?)
	local self = setmetatable({}, Juez)
	self.offset = math.clamp(offset or 0, 0, 0.3)
	self.ventanas = ventanas or RC.VENTANAS
	return self
end

-- tToque: reloj:ahora() en el momento del input. tObjetivo: segundos del golpe esperado.
function Juez:juzgar(tToque: number, tObjetivo: number)
	local err = (tToque - self.offset) - tObjetivo
	local a = math.abs(err)
	for _, v in self.ventanas do
		if a <= v.ventana then return { tipo = v.tipo, error = err, puntos = v.puntos } end
	end
	return { tipo = "fallo", error = err, puntos = 0 }
end

-- Busca, entre los golpes pendientes {t=seg, golpe="PUM"|...}, el más cercano dentro de la ventana máxima.
function Juez:emparejar(tToque: number, pendientes: { any }): (number?, any?)
	local mejor, idx = math.huge, nil
	local t = tToque - self.offset
	for i, g in pendientes do
		if not g.hecho then
			local d = math.abs(t - g.t)
			if d < mejor then mejor, idx = d, i end
		end
	end
	if idx and mejor <= RC.MAX_VENTANA then return idx, pendientes[idx] end
	return nil, nil
end

-- Golpes que ya pasaron sin tocar (fallos por omisión)
function Juez:caducados(tAhora: number, pendientes: { any }): { any }
	local out = {}
	local t = tAhora - self.offset
	for _, g in pendientes do
		if not g.hecho and t > g.t + RC.MAX_VENTANA then g.hecho = true; table.insert(out, g) end
	end
	return out
end

-------------------------------------------------------------------------------- Marcador (combo, fiebre, rango)
local Marcador = {}
Marcador.__index = Marcador
RC.Marcador = Marcador
RC.FIEBRE_FRASES = 4          -- frases perfectas seguidas para entrar en fiebre
RC.FIEBRE_MULT = 2
RC.RANGOS = { { "S", 0.92 }, { "A", 0.78 }, { "B", 0.55 }, { "C", 0 } }

function Marcador.nuevo()
	return setmetatable({ puntos = 0, combo = 0, comboMax = 0, racha = 0, fiebre = false, frases = 0, frasesBien = 0,
		cuenta = { perfecto = 0, bien = 0, justo = 0, fallo = 0 }, maximo = 0 }, Marcador)
end

-- Devuelve los puntos sumados
function Marcador:golpe(res: any): number
	self.cuenta[res.tipo] += 1
	self.maximo += 3
	if res.tipo == "fallo" then
		self.combo = 0
		return 0
	end
	self.combo += 1
	self.comboMax = math.max(self.comboMax, self.combo)
	local p = res.puntos * (if self.fiebre then RC.FIEBRE_MULT else 1) * (1 + math.min(self.combo, 50) // 10 * 0.1)
	p = math.floor(p * 10 + 0.5) -- x10 para números de marcador más vistosos
	self.puntos += p
	return p
end

-- Al terminar una frase. perfecta = todos los golpes "perfecto". Devuelve "fiebre_on" | "fiebre_off" | nil
function Marcador:frase(completa: boolean, perfecta: boolean): string?
	self.frases += 1
	if completa then self.frasesBien += 1 end
	if perfecta then self.racha += 1 else self.racha = 0 end
	if not self.fiebre and self.racha >= RC.FIEBRE_FRASES then self.fiebre = true; return "fiebre_on" end
	if self.fiebre and not completa then self.fiebre = false; self.racha = 0; return "fiebre_off" end
	return nil
end

function Marcador:precision(): number
	if self.maximo == 0 then return 0 end
	local c = self.cuenta
	return (c.perfecto * 3 + c.bien * 2 + c.justo) / self.maximo
end

function Marcador:rango(): string
	local p = self:precision()
	for _, r in RC.RANGOS do if p >= r[2] then return r[1] end end
	return "C"
end

-------------------------------------------------------------------------------- Flujo: menu -> cuenta -> juego -> resultados
local Flujo = {}
Flujo.__index = Flujo
RC.Flujo = Flujo
RC.ESTADOS = { "inactivo", "menu", "reglas", "cuenta", "juego", "resultados" }
local SIGUIENTE = {
	inactivo = { menu = true },
	menu = { reglas = true, cuenta = true, inactivo = true },
	reglas = { menu = true },
	cuenta = { juego = true, inactivo = true },
	juego = { resultados = true, inactivo = true },
	resultados = { cuenta = true, menu = true, inactivo = true },
}

-- handlers: { [estado] = function(flujo, datos) } ; se llama al ENTRAR en el estado. handlers.salir(flujo, estado) al salir.
function Flujo.nuevo(handlers: { [string]: any })
	return setmetatable({ estado = "inactivo", h = handlers, datos = {} }, Flujo)
end

function Flujo:ir(estado: string, datos: any?): boolean
	if not (SIGUIENTE[self.estado] and SIGUIENTE[self.estado][estado]) then
		warn(("RitmoCore.Flujo: transición no válida %s -> %s"):format(self.estado, estado))
		return false
	end
	local anterior = self.estado
	if self.h.salir then self.h.salir(self, anterior) end
	self.estado = estado
	self.datos = datos or {}
	if self.h[estado] then task.spawn(self.h[estado], self, self.datos) end
	return true
end

-- 3, 2, 1, ¡YA! al compás. alPaso(n) con n = 3,2,1,0 en cada golpe; devuelve el instante (reloj) del tiempo 0.
-- (Mixing Line, 19/11/2026) `adelanto` (opcional): segundos hasta el tiempo 0
-- (en el dúo, los dos jugadores lo sacan de la hora del servidor).
function RC.cuentaAtras(reloj: any, alPaso: (number) -> (), golpes: number?, adelanto: number?)
	golpes = golpes or 4
	reloj:iniciar(math.max(adelanto or 0, reloj.beat * golpes))
	task.spawn(function()
		for i = golpes - 1, 0, -1 do
			local tGolpe = -i * reloj.beat - reloj.beat
			while reloj:ahora() < tGolpe do task.wait() end
			alPaso(i)
		end
	end)
	return 0
end

-- Puntos -> score para Minigames.claimGame (el servidor recorta a cap). Para el Tambor: frases superadas.
function RC.scoreServidor(marcador: any): number
	return marcador.frasesBien
end

return RC
