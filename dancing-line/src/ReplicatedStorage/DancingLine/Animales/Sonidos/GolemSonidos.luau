--!strict
-- GolemSonidos: voces de balbuceo (sin idioma), emotes, pisadas y efectos de los 25 golems v2.
-- Va en el CLIENTE (LocalScript), junto al AnimalAnimator que anima a los golems.
--
--   local GolemSonidos = require(path.GolemSonidos)
--   local modelo, anim = Golem.crear("primavera", cf)
--   GolemSonidos.agregar(modelo, anim, "primavera")        -- pisadas, emotes por clip, ambiente de criaturas
--   GolemSonidos.decir(modelo, "¡Hola, viajero!")         -- burbuja + blips por letra (usa BurbujasDialogo)
--   GolemSonidos.ding(modelo)                              -- al interactuar (ProximityPrompt.Triggered)
--   GolemSonidos.emote(modelo, "pregunta")                -- emote suelto: saludo pregunta afirmar negar risa enojo triste sorpresa bostezo
--
-- Todo lo que dispara un clip ya funciona solo: anim:accion("saludar"), Golem.dormir, Golem.estatua, Golem.emerger…
local Core = require(script.Parent.SonidosCore)
local CFG = require(script.Parent.GolemSonidosConfig)
local FASES = require(script.Parent.FasesPasos).golems
local Burbujas: any = nil -- se busca BurbujasDialogo la primera vez que se usa decir()

local GolemSonidos = {}
local porModelo: { [Model]: any } = {}
local rng = Random.new()
local grupo = Core.grupo("Golems")
Core.limite(CFG.MAX_VOCES)

local SILABAS = 10

local function id(nombre: string, ruta: string): string?
	if ruta:find("%*") then -- "voz/hablar_*" → una al azar
		local base = ruta:gsub("%*", "")
		local n = if base:find("hablar") then 3 else 1
		ruta = base .. tostring(rng:NextInteger(1, n))
	end
	return CFG.IDS[nombre .. "/" .. ruta]
end

local function tipoDe(ruta: string): string
	if ruta:sub(1, 4) == "voz/" then return "emote" end
	return "sfx"
end

local function perfil(nombre: string): any
	return CFG.PERFIL[nombre] or { cadaLetras = 3, variacionTono = 0.08, velocidadTexto = 26, volumenVoz = 0.5, pasoVolumen = 0.32, flota = false }
end

local function actualizarAmbiente(f: any)
	local g = f.golem
	local apagado = g.modelo:GetAttribute("Estatua") == true
	if apagado or not Core.cerca(f, CFG.AMBIENTE_DISTANCIA) then
		Core.bucle(f, "ambiente", nil, "ambiente")
	else
		Core.bucle(f, "ambiente", id(g.nombre, "sfx/ambiente_bucle"), "ambiente", { volumen = if g.durmiendo then 0.5 else 1 })
	end
end

-- frases de "hablar" mientras el clip está activo y no hay burbuja escribiendo (la burbuja ya pone blips)
local function bucleHablar(f: any)
	local g = f.golem
	if g.hablando then return end
	g.hablando = true
	task.spawn(function()
		while g.hablando and g.anim.acc and g.anim.acc.c and g.anim.acc.c.nombre == CFG.HABLAR.clip and not g.anim.acc.saliendo do
			if not g.escribiendo then
				local cual = id(g.nombre, "voz/hablar_*")
				local s = Core.tocar(f, cual, "voz", { volumen = perfil(g.nombre).volumenVoz / CFG.VOLUMEN.voz, variacion = 0.04 })
				task.wait((if s then Core.duracion(cual, s) else 1) + rng:NextNumber(CFG.HABLAR.pausaMin, CFG.HABLAR.pausaMax))
			else
				task.wait(0.2)
			end
		end
		g.hablando = false
	end)
end

-- misma lógica que Golem.ancla: la cabeza (o la pieza soldada al pivote de la cabeza)
local function anclaDe(modelo: Model): BasePart
	local p = modelo:FindFirstChild("cabeza", true)
	if p and p:IsA("BasePart") then return p end
	for _, d in modelo:GetDescendants() do
		if d:IsA("Weld") and d.Part0 and d.Part0.Name == "Pivote_head" and d.Part1 then return d.Part1 end
	end
	return modelo.PrimaryPart :: BasePart
end

-- simula el tecleo de BurbujasDialogo si no tiene el parche op.alLetra (mismos tiempos: 0.15 s + 1/velocidad + pausas)
local PAUSAS = { ["."] = 0.22, [","] = 0.1, ["!"] = 0.2, ["?"] = 0.2, ["…"] = 0.3 }
local function simularTecleo(texto: string, velocidad: number, alLetra: (number, string) -> (), alFin: () -> ())
	task.spawn(function()
		task.wait(0.15)
		local i = 0
		for _, cp in utf8.codes(texto) do
			i += 1
			local ch = utf8.char(cp)
			alLetra(i, ch)
			task.wait(1 / velocidad + (PAUSAS[ch] or 0))
		end
		alFin()
	end)
end

function GolemSonidos.agregar(modelo: Model, anim: any, nombre: string, ancla: BasePart?)
	local a = ancla or anclaDe(modelo)
	local f = Core.fuente(modelo, a, CFG, grupo)
	f.golem = { modelo = modelo, anim = anim, nombre = nombre, durmiendo = false, hablando = false, escribiendo = false, tAmb = 0 }
	porModelo[modelo] = f
	local p = perfil(nombre)
	Core.observar(f, anim, FASES[nombre], {
		alPisar = function(f2, clip, i)
			if modelo:GetAttribute("Estatua") then return end
			if not Core.cerca(f2, CFG.PASOS_DISTANCIA) then return end
			local rel = CFG.MARCHAS[clip.nombre] or 1
			Core.tocar(f2, id(nombre, "sfx/paso_" .. tostring(rng:NextInteger(1, 3))), "paso",
				{ volumen = p.pasoVolumen / CFG.VOLUMEN.paso * rel, variacion = 0.06 })
		end,
		alAccion = function(f2, clip)
			local n = clip.nombre
			if n == "dormir" then f2.golem.durmiendo = true elseif n == "despertar" or n == "levantarse_sentado" then f2.golem.durmiendo = false end
			if n == CFG.HABLAR.clip then bucleHablar(f2); return end
			local ruta = CFG.ACCIONES[n]
			if not ruta then return end
			local tono = if n == "levantarse_sentado" then 1.12 elseif n == "feliz" then 1.06 else 1
			Core.tocar(f2, id(nombre, ruta), tipoDe(ruta), { tono = tono, variacion = 0.02 })
		end,
		cadaFrame = function(f2, dt)
			f2.golem.tAmb += dt
			if f2.golem.tAmb > 0.5 then f2.golem.tAmb = 0; actualizarAmbiente(f2) end
		end,
	})
	return f
end

function GolemSonidos.quitar(modelo: Model)
	local f = porModelo[modelo]
	if f then Core.olvidar(f); porModelo[modelo] = nil end
end

function GolemSonidos.emote(modelo: Model, cual: string)
	local f = porModelo[modelo]; if not f then return end
	Core.tocar(f, id(f.golem.nombre, "voz/emote_" .. cual), "emote", { variacion = 0.02 })
end

function GolemSonidos.ding(modelo: Model)
	local f = porModelo[modelo]; if not f then return end
	Core.tocar(f, id(f.golem.nombre, "sfx/ding"), "ding")
end

-- blip de una letra (lo llama BurbujasDialogo vía op.alLetra). Solo letras: espacios y signos no suenan.
function GolemSonidos.blip(modelo: Model, i: number, ch: string)
	local f = porModelo[modelo]; if not f then return end
	local p = perfil(f.golem.nombre)
	if not ch:match("[%w\128-\255]") then return end
	if (i - 1) % p.cadaLetras ~= 0 then return end
	local k = ((i * 7 + utf8.codepoint(ch)) % SILABAS) + 1 -- la misma letra suena parecida: el balbuceo "suena" a frase
	local tono = 1
	if ch:match("%u") then tono = 1.06 end
	Core.tocar(f, id(f.golem.nombre, string.format("voz/silaba_%02d", k)), "voz",
		{ volumen = p.volumenVoz / CFG.VOLUMEN.voz, tono = tono, variacion = p.variacionTono })
end

-- burbuja de diálogo con blips. opciones = las de Burbujas.decir (+ emoteFinal = "pregunta"|"risa"|...)
function GolemSonidos.decir(modelo: Model, texto: string, opciones: any?)
	if not Burbujas then
		local m = script.Parent:FindFirstChild("BurbujasDialogo") or game:GetService("ReplicatedStorage"):FindFirstChild("BurbujasDialogo", true)
		assert(m, "GolemSonidos.decir: no encuentro el ModuleScript BurbujasDialogo")
		Burbujas = require(m :: ModuleScript)
	end
	local f = porModelo[modelo]
	local op = table.clone(opciones or {})
	if f then
		local p = perfil(f.golem.nombre)
		op.velocidad = op.velocidad or p.velocidadTexto
		local g = f.golem
		local alLetraPrevio = op.alLetra
		op.alLetra = function(i: number, ch: string)
			g.escribiendo = true
			GolemSonidos.blip(modelo, i, ch)
			if alLetraPrevio then alLetraPrevio(i, ch) end
		end
		local alFinPrevio = op.alTerminarEscribir
		op.alTerminarEscribir = function()
			g.escribiendo = false
			if op.emoteFinal then GolemSonidos.emote(modelo, op.emoteFinal)
			elseif texto:sub(-1) == "?" then GolemSonidos.emote(modelo, "pregunta")
			elseif texto:sub(-1) == "!" and rng:NextNumber() < 0.5 then GolemSonidos.emote(modelo, "afirmar") end
			if alFinPrevio then alFinPrevio() end
		end
	end
	local ancla: Instance = if f then f.ancla else anclaDe(modelo)
	Burbujas.decir(ancla, texto, op)
	-- BurbujasDialogo sin el parche (ver parches/): simulamos el tecleo con los mismos tiempos
	if f and not Burbujas.SOPORTA_AL_LETRA then
		simularTecleo(texto, op.velocidad or 26, op.alLetra, op.alTerminarEscribir)
	end
end

return GolemSonidos
