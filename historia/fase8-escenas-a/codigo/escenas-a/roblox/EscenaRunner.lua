--!strict
-- EscenaRunner (ModuleScript) · Mixing Line · La Última Nota · Fase 8 · solver de cámara + reproductor de las escenas de EscenasData.
-- PURO: sin APIs de Roblox (números y tablas {x,y,z}); se prueba con Luau/Lune. El enlace con workspace.CurrentCamera está en EscenaCamara.lua.
-- Todo es determinista (nada aleatorio): el temblor es una onda seno con envolvente lineal.
--
--   local R = require(...EscenaRunner)
--   local c = R.compilar(R.escena("C03"))                      -- golpes -> segundos; "C04:compas" instancia la plantilla de despertar
--   local est = R.camara(c, t, resolver)                        -- { pos, look, fov, roll, plano, golpe, corte, letterbox }
--   local ctrl = R.jugar("C03", { resolver = resolver, alCamara = function(est) ... end, alTerminar = ... })
--   ctrl.paso(dt)   -- cada fotograma;  ctrl.alEvento(ev, valor)  -- resincroniza con onEvento de Sombra.escena / GolemHistoria.escena
local Datos = require(script.Parent:WaitForChild("EscenasData")) :: any
local R = {}

export type Estado = { pos: { number }, look: { number }, fov: number, roll: number, plano: number, golpe: number, corte: boolean, letterbox: number }

R.PLANOS = Datos.PLANOS
R.ROLL_MAX = 3         -- 12.4: Roll ±3°
R.FOV_MIN, R.FOV_MAX = 35, 65
R.MIN_GOLPES = 4       -- 12.4: un plano dura al menos 4 golpes
R.TOLERANCIA = 1.0     -- el corte cae a ≤ 1 golpe de la pista del índice a la que se ata
R.LETTERBOX_ENTRA, R.LETTERBOX_SALE = 0.5, 0.5   -- 12.4: 2.35:1, entra en 0.5 s y sale en 0.5 s

-- ------------------------------------------------------------------ matemáticas
local function ease(u: number, lineal: boolean?): number
	u = math.min(1, math.max(0, u))
	if lineal then return u end
	return u * u * (3 - 2 * u)
end
local function lerp3(a: { number }, b: { number }, t: number): { number }
	return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t }
end
local function giroY(v: { number }, yaw: number): { number }
	local c, s = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
	return { v[1] * c + v[3] * s, v[2], -v[1] * s + v[3] * c }
end
local function dir0(S: any): { number }
	if S.mira then
		local dx, dz = S.mira[1] - S.pos[1], S.mira[3] - S.pos[3]
		local n = math.sqrt(dx * dx + dz * dz)
		if n > 1e-6 then return { dx / n, 0, dz / n } end
	end
	return { 0, 0, 1 }
end
R.ease, R.giroY = ease, giroY

-- ------------------------------------------------------------------ escenas
local function copiar(v: any): any
	if type(v) ~= "table" then return v end
	local t = {}
	for k, x in v do t[k] = copiar(x) end
	return t
end
local function sustituir(v: any, d: any): any
	if type(v) == "string" then
		local solo = string.match(v, "^{(%w+)}$")
		if solo then return d[solo] end
		return (string.gsub(v, "{(%w+)}", function(k) return tostring(d[k]) end))
	elseif type(v) == "table" then
		local t = {}
		for k, x in v do t[k] = sustituir(x, d) end
		return t
	end
	return v
end

-- plantilla C04 con los datos de un golem (25 variantes por datos)
function R.escenaC04(clave: string): any
	local d = Datos.DESPERTAR[clave]
	assert(d, "[EscenaRunner] golem desconocido: " .. clave)
	local e = sustituir(Datos.PLANTILLA_C04, d)
	e.id = "C04:" .. clave
	local p2 = e.planos[2]
	local h = d.altura
	if p2.plano == "CONTRA" then
		p2.dist, p2.alto, p2.dolly, p2.fov, p2.roll = 14, 0.8, { 16, 8 }, 50, 3
		p2.dy = math.floor(h * 0.78 * 100 + 0.5) / 100
	else
		p2.dist, p2.alto, p2.dy, p2.dolly, p2.fov = 12, math.floor((h + 6) * 100 + 0.5) / 100, math.floor(h * 0.7 * 100 + 0.5) / 100, { 16, 8 }, 50
	end
	e.planos[3].alto, e.planos[3].dy = d.dyPM, d.dyPM
	return e
end

function R.escena(id: string): any
	local clave = string.match(id, "^C04:(.+)$")
	if clave then return R.escenaC04(clave) end
	local e = Datos.ESCENAS[id]
	assert(e, "[EscenaRunner] escena desconocida: " .. id)
	return e
end

-- golpes -> segundos. Devuelve una copia con spb (segundos por golpe), tS y durS en cada plano.
function R.compilar(e: any): any
	local spb = 60 / e.bpm
	local c = { id = e.id, bpm = e.bpm, spb = spb, golpes = e.golpes, dur = e.golpes * spb, titulo = e.titulo, mundo = e.mundo, planos = {} }
	for i, p in e.planos do
		local q = copiar(p)
		q.tS = p.t * spb
		q.durS = p.dur * spb
		q.i = i
		c.planos[i] = q
	end
	return c
end

-- defaults del tipo de plano (12.4) + fov de la ancla de cámara
function R.normalizar(p: any, fovAncla: number?): any
	local base = Datos.PLANOS[p.plano]
	assert(base, "[EscenaRunner] plano desconocido: " .. tostring(p.plano))
	local q = table.clone(p)
	for _, k in { "dist", "alto", "dy" } do
		if q[k] == nil then q[k] = base[k] end
	end
	if q.az == nil then q.az = 0 end
	if q.roll == nil then q.roll = base.roll or 0 end
	if q.fov == nil then q.fov = fovAncla or base.fov end
	return q
end

-- ------------------------------------------------------------------ solver
-- cámara en el golpe `bRel` (0..dur) del plano p; spb = segundos por golpe (para el temblor)
function R.solve(p0: any, bRel: number, resolver: (string) -> any, spb: number): { pos: { number }, look: { number }, fov: number, roll: number }
	local p = p0
	if not p._n then
		local fa = nil
		if p0.cam then fa = resolver(p0.cam).fov end
		p = R.normalizar(p0, fa)
	end
	local u = if p.dur <= 0 then 0 else math.min(1, math.max(0, bRel / p.dur))
	local e = ease(u, p.lineal)
	local pos: { number }, look: { number }
	local fov = p.fov
	if p.cam then
		local Ca = resolver(p.cam)
		local S = if p.sujeto then resolver(p.sujeto) else nil
		local pos0 = Ca.pos
		local look0 = Ca.mira or (if S then S.pos else pos0)
		if p.entre then
			local C2 = resolver(p.entre)
			pos = lerp3(pos0, C2.pos, e)
			look = lerp3(look0, C2.mira or C2.pos, e)
		else
			pos, look = pos0, look0
		end
		if p.dolly or p.orbita then
			local v = { pos[1] - look[1], pos[2] - look[2], pos[3] - look[3] }
			local d0 = math.sqrt(v[1] * v[1] + v[2] * v[2] + v[3] * v[3])
			if p.dolly then
				local k = (p.dolly[1] + (p.dolly[2] - p.dolly[1]) * e) / d0
				v = { v[1] * k, v[2] * k, v[3] * k }
			end
			if p.orbita then v = giroY(v, p.orbita.grados * e) end
			pos = { look[1] + v[1], look[2] + v[2], look[3] + v[3] }
		end
	else
		local S = resolver(p.sujeto)
		local S0 = S.pos
		local Sp = S0
		if p.sigue then Sp = lerp3(S0, resolver(p.sigue.a).pos, e) end
		local az = p.az + (if p.orbita then p.orbita.grados * e else 0)
		local al = p.alto + (if p.orbita then (p.orbita.sube or 0) * e else 0)
		local ds = p.dist
		if p.dolly then ds = p.dolly[1] + (p.dolly[2] - p.dolly[1]) * e end
		if p.plano == "RESPIRO" then ds = p.dist - bRel * 1.0 end
		local d = giroY(dir0(S), az)
		pos = { Sp[1] + d[1] * ds, Sp[2] + al, Sp[3] + d[3] * ds }
		look = { Sp[1], Sp[2] + p.dy, Sp[3] }
		if p.pan then
			local d00 = giroY(dir0(S), p.az)
			pos = { S0[1] + d00[1] * p.dist, S0[2] + p.alto, S0[3] + d00[3] * p.dist }
			local A = resolver(p.pan.a).pos
			local k = p.pan.k or 1.0
			look = lerp3({ S0[1], S0[2] + p.dy, S0[3] }, { A[1], A[2] + p.dy, A[3] }, e * k)
		end
	end
	if p.fovFin then fov = fov + (p.fovFin - fov) * e end
	local roll = p.roll + ((if p.rollFin then p.rollFin else p.roll) - p.roll) * e
	local sh = p.shake
	if sh then
		local tau = (bRel - (sh.t or 0)) * spb
		if tau >= 0 and tau < sh.dur then
			local env = 1 - tau / sh.dur
			local ox, oy = sh.amp * env * math.sin(47 * tau), sh.amp * env * math.sin(61 * tau + 1.3)
			pos = { pos[1] + ox, pos[2] + oy, pos[3] }
			look = { look[1] + ox, look[2] + oy, look[3] }
		end
	end
	return { pos = pos, look = look, fov = fov, roll = roll }
end

-- la cámara nunca atraviesa piezas: raycast(origen, dirUnit, largo) -> distancia del impacto | nil; si choca, retrocede hasta el impacto - margen
function R.ajustarColision(objetivo: { number }, pos: { number }, raycast: ((o: { number }, d: { number }, largo: number) -> number?)?, margen: number?): { number }
	if not raycast then return pos end
	local v = { pos[1] - objetivo[1], pos[2] - objetivo[2], pos[3] - objetivo[3] }
	local L = math.sqrt(v[1] * v[1] + v[2] * v[2] + v[3] * v[3])
	if L < 1e-6 then return pos end
	local d = { v[1] / L, v[2] / L, v[3] / L }
	local h = raycast(objetivo, d, L)
	if h and h < L then
		local m = math.max(0.5, h - (margen or 0.5))
		return { objetivo[1] + d[1] * m, objetivo[2] + d[2] * m, objetivo[3] + d[3] * m }
	end
	return pos
end

-- ------------------------------------------------------------------ consulta por tiempo
-- índice del plano activo en el golpe b (0-based con fracciones)
function R.planoEn(c: any, b: number): number
	local idx = 1
	for i, p in c.planos do
		if b >= p.t then idx = i end
	end
	return idx
end

-- letterbox 0..1 (0 = sin barras, 1 = barras completas 2.35:1): entra en `entra` s y sale en `sale` s antes del final
function R.letterbox(t: number, dur: number, entra: number?, sale: number?): number
	local a, b = entra or R.LETTERBOX_ENTRA, sale or R.LETTERBOX_SALE
	local v = 1
	if t < a then v = t / a end
	if t > dur - b then v = math.min(v, (dur - t) / b) end
	return ease(v)
end

-- estado de la cámara en el instante t (segundos de escena). `prev` = plano anterior para marcar `corte`
function R.camara(c: any, t: number, resolver: (string) -> any, raycast: any?, prevPlano: number?): Estado
	local tt = math.min(math.max(t, 0), c.dur)
	local b = tt / c.spb
	local i = R.planoEn(c, b)
	local p = c.planos[i]
	local s = R.solve(p, math.min(b - p.t, p.dur), resolver, c.spb)
	local pos = s.pos
	if raycast then pos = R.ajustarColision(s.look, pos, raycast, 0.5) end
	return { pos = pos, look = s.look, fov = s.fov, roll = s.roll, plano = i, golpe = b, corte = prevPlano ~= nil and prevPlano ~= i, letterbox = R.letterbox(tt, c.dur) }
end

-- ------------------------------------------------------------------ reglas y ataduras al índice de clips
-- indice = EscenasClips.ESCENAS ; devuelve la lista de problemas (vacía = bien)
function R.revisar(c: any, indice: any, resolver: ((string) -> any)?): { string }
	local pr: { string } = {}
	local id = (string.match(c.id, "^(C%d+)") or c.id)
	local idx = indice and indice[id]
	for i, p0 in c.planos do
		local fa = if p0.cam and resolver then resolver(p0.cam).fov else nil
		local p = R.normalizar(p0, fa)
		local function mal(m: string) table.insert(pr, string.format("%s plano %s: %s", tostring(c.id), tostring(i), m)) end
		if p.t ~= math.floor(p.t) or p.dur ~= math.floor(p.dur) then mal("t y dur deben ser golpes enteros (los cortes caen en el golpe)") end
		if p.dur < R.MIN_GOLPES then mal("dura " .. p.dur .. " golpes (< 4)") end
		if p.fov < R.FOV_MIN or p.fov > R.FOV_MAX then mal("fov " .. p.fov .. " fuera de 35–65") end
		if math.abs(p.roll) > R.ROLL_MAX then mal("roll " .. p.roll .. " > ±3°") end
		if p.plano == "DOLLY" and p.dur < 8 then mal("DOLLY < 8 golpes") end
		if i > 1 and p.t ~= c.planos[i - 1].t + c.planos[i - 1].dur then mal("no empieza donde acaba el anterior") end
		if p.shake and not (c.id:match("^C04") or p.shake.dur <= 0.3) then mal("shake > 0.3 s") end
		local a = p.ata
		if idx and a then
			local tiempos: { number } = {}
			for _, x in idx.pistas do
				if a.ev then
					if x.tipo == "evento" and x.ev == a.ev and x.valor == a.valor then table.insert(tiempos, x.t) end
				else
					local pj: string = a.pj
					if c.id:match("^C04:") then pj = (string.gsub(pj, "^golem:" .. string.sub(c.id, 5) .. "$", "golem:<clave>")) end
					if x.tipo ~= "evento" and x.pj == pj and x.clip == a.clip then table.insert(tiempos, x.t) end
				end
			end
			if #tiempos == 0 then
				mal("atadura inexistente en el índice")
			else
				local mejor = math.huge
				for _, tt in tiempos do mejor = math.min(mejor, math.abs(p.t * c.spb - tt)) end
				if mejor / c.spb > R.TOLERANCIA + 1e-9 then mal(string.format("corte a %.2f s vs índice (%.2f golpes de error)", p.t * c.spb, mejor / c.spb)) end
			end
		end
	end
	local ult = c.planos[#c.planos]
	if ult and ult.t + ult.dur ~= c.golpes then table.insert(pr, c.id .. ": los planos no cubren la escena entera") end
	return pr
end

-- ------------------------------------------------------------------ reproductor
-- opciones = { resolver, velocidad = 1, alCamara(estado), alPlano(i, plano, c), alTerminar(), raycast, bloqueo = false }
-- ctrl = { paso(dt), alEvento(ev, valor, pista?), alAccion(pj, clip), saltar(), cancelar(), tiempo(), estado(), compilada }
function R.jugar(id: string, opciones: any): any
	local op: any = opciones or {}
	assert(op.resolver ~= nil, "[EscenaRunner] falta opciones.resolver")
	local c = R.compilar(R.escena(id))
	local vel = op.velocidad or 1
	local t = 0.0
	local activo = true
	local ult: number? = nil
	local est: Estado? = nil
	local ctrl: any = { compilada = c }
	local alPlano: ((number, any, any) -> ())? = op.alPlano
	local alCamara: ((Estado) -> ())? = op.alCamara
	local alTerminar: (() -> ())? = op.alTerminar
	local function emitir()
		local e = R.camara(c, t, op.resolver, op.raycast, ult)
		if e.plano ~= ult then
			ult = e.plano
			if alPlano then alPlano(e.plano, c.planos[e.plano], c) end
		end
		est = e
		if alCamara then alCamara(e) end
	end
	local function terminar()
		activo = false
		if alTerminar then alTerminar() end
	end
	function ctrl.paso(dt: number): Estado?
		if not activo then return est end
		t += dt * vel
		if t >= c.dur then
			t = c.dur
			emitir()
			terminar()
			return est
		end
		emitir()
		return est
	end
	-- resincroniza con el índice de clips: si el reloj se ha desviado más de un golpe del plano atado, salta a su inicio
	local function sync(p: any)
		local objetivo = p.tS
		if math.abs(t - objetivo) > c.spb then
			t = objetivo
			if activo then emitir() end
		end
	end
	function ctrl.alEvento(ev: string, valor: any?, _pista: any?)
		for _, p in c.planos do
			if p.ata and p.ata.ev == ev and p.ata.valor == valor then sync(p); return end
		end
	end
	function ctrl.alAccion(pj: string, clip: string)
		for _, p in c.planos do
			if p.ata and p.ata.pj == pj and p.ata.clip == clip then sync(p); return end
		end
	end
	function ctrl.saltar()
		if not activo then return end
		t = c.dur
		terminar()
	end
	function ctrl.cancelar() activo = false end
	function ctrl.tiempo(): number return t end
	function ctrl.estado(): Estado? return est end
	function ctrl.activo(): boolean return activo end
	emitir()
	return ctrl
end

return R
