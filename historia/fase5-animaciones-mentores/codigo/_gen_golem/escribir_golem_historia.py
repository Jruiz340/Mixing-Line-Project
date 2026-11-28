# Genera roblox/GolemHistoria.lua (datos de los 25 despertares + reproductor). Uso: python3 escribir_golem_historia.py
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import despertares as D
SAL = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "roblox", "GolemHistoria.lua")
orden = sorted(D.META, key=lambda k: D.META[k][0])
def q(s): return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'
datos = []
for k in orden:
    cap, nom, tecla, bal, ges = D.META[k]
    v = ", ".join('{ f = %s, ev = %s, valor = %s }' % (f, q(e), q(val)) for f, e, val in D.VFX.get(k, []))
    datos.append("\t%s = { cap = %d, nombre = %s, tecla = %s, balbuceo = %s, gesto = %s, clip = \"despertar_historia\", vfx = { %s } }," % (k, cap, q(nom), q(tecla), q(bal), q(ges), v))
LUA = r'''--!strict
--[[
	GolemHistoria (ModuleScript, CLIENTE)  ->  ReplicatedStorage/Animales/GolemHistoria                 · Mixing Line · La Última Nota · Fase 5
	El despertar de historia de los 25 golems (clip `despertar_historia` de cada Clips/golem_<clave>) + el reproductor de las variantes C04:<clave>.
	Requiere en la misma carpeta: Golem (v4), EscenasClips (Fase 5) y, para escenas no-C04, Sombra (opcional).

	local GH = require(ReplicatedStorage.Animales.GolemHistoria)
	local modelo, anim = Golem.crear("cerezo", CFrame.new(0, 0, 0))
	GH.estatua(modelo, anim, true)                                  -- piedra inerte, ojos apagados
	GH.despertar(modelo, anim, { onEvento = function(ev, valor, pista) ... end, alTerminar = function() end })
	GH.escena("C04:cerezo", { ["golem:cerezo"] = { anim = anim, modelo = modelo }, lucero = luceroAnim }, { onEvento = ..., alTerminar = ... })
	GH.aplauso(listaDeModelos_y_anims, { intervalo = 0.35 })        -- los golems «aplauden» uno por uno, en orden de capítulo
	-- Los VFX (flores, pétalos, brasas, lluvia…), sonidos y cámaras NO los dibuja este módulo: llegan por onEvento(ev, valor, pista) (ev = vfx | sonido | camara | modelo | flag).
]]
local okE, Escenas = pcall(function() return require(script.Parent:WaitForChild("EscenasClips", 5)) end)
local okG, Golem = pcall(function() return require(script.Parent:WaitForChild("Golem", 5)) end)

local GolemHistoria = {}

GolemHistoria.ORDEN = { %(orden)s }

-- clave -> { cap, nombre, tecla, balbuceo, gesto, clip, vfx = { {f = fracción 0..1 del clip, ev, valor} } }
GolemHistoria.DESPERTARES = ({
%(datos)s
} :: any) :: { [string]: any }

local OJOS_F = 0.30 -- fracción del clip en la que se encienden los ojos
local BAL_F = 0.55 -- balbuceo
local NOTA_F = 0.92 -- su nota (golpe de la tecla)

function GolemHistoria.clave(modelo: Instance): string?
	local c = modelo:GetAttribute("Clave")
	if type(c) == "string" then return c end
	local n = modelo.Name:match("^Golem_(.+)$")
	return n
end

local function ojos(modelo: any, v: boolean)
	if okG and modelo and Golem.ojos then pcall(Golem.ojos, modelo, v) end
end

-- pose de estatua (delegada en Golem.estatua del v4)
function GolemHistoria.estatua(modelo: any, a: any, activo: boolean)
	if okG and Golem.estatua then
		local ok, err = pcall(Golem.estatua, modelo, a, activo)
		if not ok then warn("[GolemHistoria] estatua:", err) end
	else
		warn("[GolemHistoria] falta el módulo Golem")
	end
end

local function criaturas(a: any, vivas: boolean)
	pcall(function()
		a:aditivo("criaturas_quietas", vivas and 0 or 1)
		a:aditivo("criaturas", vivas and 1 or 0)
	end)
end

-- Despierta al golem: estatua -> clip despertar_historia -> idle. opciones = { ritmo = 1, onEvento, alTerminar, sinEstatua = false }
-- Devuelve { cancelar = fn, dur = segundos reales }.
function GolemHistoria.despertar(modelo: any, a: any, opciones: any?): any
	local op: any = opciones or {}
	local ritmo = op.ritmo or 1
	local clave = GolemHistoria.clave(modelo)
	local d: any = clave and GolemHistoria.DESPERTARES[clave]
	if not d then warn("[GolemHistoria] golem desconocido:", modelo and modelo.Name) end
	local clip = (d and d.clip) or "despertar_historia"
	local dur = 5.6
	pcall(function() dur = a.d.clips[clip].dur end)
	dur = dur / ritmo
	local activo = true
	local hilos: { thread } = {}
	local function en(f: number, fn: () -> ())
		table.insert(hilos, task.delay(f * dur, function() if activo then fn() end end))
	end
	if not op.sinEstatua and modelo:GetAttribute("Estatua") ~= true then
		ojos(modelo, false); criaturas(a, false)
	end
	modelo:SetAttribute("Estatua", false)
	a:accion(clip, { ritmo = ritmo, fundido = 0.05 })
	en(OJOS_F, function() ojos(modelo, true) end)
	en(0.5, function() criaturas(a, true) end)
	local function ev(e: string, v: string, f: number)
		if op.onEvento then op.onEvento(e, v, { golem = clave, f = f }) end
	end
	if d then
		for _, x in d.vfx do en(x.f, function() ev(x.ev, x.valor, x.f) end) end
		en(BAL_F, function() ev("sonido", "balbuceo:" .. d.balbuceo, BAL_F) end)
		en(NOTA_F, function() ev("sonido", "nota:" .. d.tecla, NOTA_F) end)
	end
	table.insert(hilos, task.delay(dur, function()
		if activo then
			activo = false
			if op.alTerminar then op.alTerminar() end
		end
	end))
	return {
		dur = dur,
		cancelar = function() activo = false; for _, h in hilos do pcall(task.cancel, h) end end,
	}
end

-- «Aplauso» de los golems: lista = { {modelo, anim}, ... } o { [clave] = {modelo=, anim=} }; uno por uno en orden de capítulo.
-- opciones = { intervalo = 0.35, clip = "feliz" }
function GolemHistoria.aplauso(lista: any, opciones: any?)
	local op: any = opciones or {}
	local paso = op.intervalo or 0.35
	local clip = op.clip or "feliz"
	local porClave: { [string]: any } = {}
	for k, x in lista do
		local anim = x.anim or x[2]
		local modelo = x.modelo or x[1]
		local c = (type(k) == "string" and k) or (modelo and GolemHistoria.clave(modelo))
		if c then porClave[c] = anim end
	end
	local i = 0
	local activo = true
	for _, k in GolemHistoria.ORDEN do
		local a = porClave[k]
		if a then
			task.delay(i * paso, function() if activo then a:accion(clip, { fundido = 0.15 }) end end)
			i += 1
		end
	end
	return { cancelar = function() activo = false end, dur = i * paso }
end

-- ===== reproductor de escenas (variantes C04:<clave> y cualquier id de EscenasClips) =====
-- actores["golem:<clave>"] = { anim =, modelo = } | animador ; actores.lucero = animador …
-- opciones = { velocidad = 1, onEvento = fn(ev, valor, pista), alTerminar = fn }  ->  { cancelar, saltar }
function GolemHistoria.escena(id: string, actores: { [string]: any }, opciones: any?): any
	assert(okE and Escenas, "[GolemHistoria] falta el módulo EscenasClips")
	local e
	local clave = id:match("^C04:(.+)$")
	if clave then e = Escenas.DESPERTAR[clave] else e = Escenas.ESCENAS[id] end
	assert(e, "[GolemHistoria] escena desconocida: " .. id)
	local op: any = opciones or {}
	local vel = op.velocidad or 1
	local activo = true
	local hilos: { thread } = {}
	-- la estatua debe estar puesta antes de empezar (ojos apagados)
	for pj, x in actores do
		if type(pj) == "string" and pj:sub(1, 6) == "golem:" and type(x) == "table" and x.modelo and x.anim then
			local c = pj:sub(7)
			if clave and c == clave then GolemHistoria.estatua(x.modelo, x.anim, true) end
		end
	end
	for _, p in e.pistas do
		table.insert(hilos, task.delay(p.t / vel, function()
			if not activo then return end
			if p.tipo == "evento" then
				if op.onEvento then op.onEvento(p.ev, p.valor, p) end
				return
			end
			local x = actores[p.pj]
			if not x then return end
			local a = x.anim or x
			if p.tipo == "base" then
				a:base_(p.clip, 0.4)
			else
				if p.clip == "despertar_historia" and type(x) == "table" and x.modelo then
					-- ojos y criaturas siguen el clip; los VFX del golem salen por onEvento
					local d: any = GolemHistoria.DESPERTARES[p.pj:sub(7)]
					local ritmo = (p.ritmo or 1) * vel
					local dur = 5.6
					pcall(function() dur = a.d.clips.despertar_historia.dur end)
					dur = dur / ritmo
					x.modelo:SetAttribute("Estatua", false)
					table.insert(hilos, task.delay(OJOS_F * dur, function() if activo then ojos(x.modelo, true) end end))
					table.insert(hilos, task.delay(0.5 * dur, function() if activo then criaturas(a, true) end end))
					if d then
						for _, v in d.vfx do
							table.insert(hilos, task.delay(v.f * dur, function()
								if activo and op.onEvento then op.onEvento(v.ev, v.valor, { golem = p.pj, f = v.f }) end
							end))
						end
					end
				end
				a:accion(p.clip, { ritmo = (p.ritmo or 1) * vel, mantener = p.mantener, fundido = 0.25 })
				if p.hasta then
					task.delay((p.hasta - p.t) / vel, function() if activo then a:detenerAccion(0.3) end end)
				end
			end
		end))
	end
	table.insert(hilos, task.delay(e.dur / vel, function()
		if activo then activo = false; if op.alTerminar then op.alTerminar() end end
	end))
	local ctrl = {}
	function ctrl.cancelar() activo = false; for _, h in hilos do pcall(task.cancel, h) end end
	function ctrl.saltar()
		if not activo then return end
		ctrl.cancelar()
		if op.alTerminar then op.alTerminar() end
	end
	return ctrl
end

return GolemHistoria
'''
open(SAL, "w").write(LUA % dict(orden=", ".join(q(k) for k in orden), datos="\n".join(datos)).replace("%%", "%") if False else LUA.replace("%(orden)s", ", ".join(q(k) for k in orden)).replace("%(datos)s", "\n".join(datos)))
print("GolemHistoria.lua", os.path.getsize(SAL))
