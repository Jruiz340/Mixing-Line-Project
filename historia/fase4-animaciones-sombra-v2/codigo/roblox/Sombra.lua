--!strict
--[[
	Sombra (ModuleScript, CLIENTE)  ->  ReplicatedStorage/Animales/Sombra                         · Mixing Line · La Última Nota
	Personajes de la sombra: Don Sordina, los Mudos (Raso, Plomo, Polilla) y Madama Batuta (despierta y dormida).
	MISMA API que Golem.lua (crear, ojos, dormir, despertar, estatua, emerger, gestoAleatorio, ancla), más gestos de historia.
	Requiere en la misma carpeta: ConstruirAnimal (versión con PersonajesHistoriaData), AnimalAnimator, PersonajesHistoriaData, Clips/sombra_<nombre>.

	local Sombra = require(ReplicatedStorage.Animales.Sombra)
	local modelo, anim = Sombra.crear("sordina", CFrame.new(0, 0, 0))   -- Y=0 = suelo, mira a -Z
	anim:accion("hablar") ; anim:detenerAccion()
	anim:accion("shhh")                      -- ver Sombra.CLIPS.historia
	Sombra.estatua(modelo, anim, true)       -- pose inactiva (batuta_dormida nace así)
	anim:mover(cf, velocidad, giro)          -- Sordina "se desliza" (clip caminar / alias deslizar)
]]
local ConstruirAnimal = require(script.Parent:WaitForChild("ConstruirAnimal")) :: any
local AnimalAnimator = require(script.Parent:WaitForChild("AnimalAnimator")) :: any

local Sombra = {}

Sombra.NOMBRES = { "sordina", "raso", "plomo", "polilla", "batuta", "batuta_dormida" }

Sombra.PERSONALIDAD = {
	sordina = { nombre = "Don Sordina", caracter = "educado, cansado y con miedo a que lo bello se acabe; habla bajito", rasgo = "cono torcido, capa de telón sin pies (se desliza), discos de fieltro y apagavelas", alto = 14, desliza = true },
	raso = { nombre = "Mudo Raso", caracter = "callado, obediente y un poco perdido; siempre en grupo", rasgo = "botón de latón por boca y un trapo gris", alto = 5.6 },
	plomo = { nombre = "Mudo Plomo", caracter = "cansado y pesado; arrastra los pies", rasgo = "plancha de plomo en el pecho y botas de plomo", alto = 4.15 },
	polilla = { nombre = "Mudo Polilla", caracter = "inquieto y glotón de color", rasgo = "alas de polilla; vuela; come el color de lo que roza", alto = 5.5, vuela = true },
	batuta = { nombre = "Madama Batuta", caracter = "serena, exacta y generosa; ordena sin gritar", rasgo = "mangas de campana como alas, pelo de cometa, batuta marfil", alto = 10 },
	batuta_dormida = { nombre = "Madama Batuta (dormida)", caracter = "dormida: la Canción se detuvo con ella", rasgo = "estatua de bronce dorado con pátina", alto = 10 },
}

-- clips (los mismos nombres que Golem.CLIPS, más los de historia de cada uno)
Sombra.CLIPS = {
	base = { "idle", "caminar", "correr", "girar_izq", "girar_der" },
	idles = { "idle_mirar", "idle_estirar", "idle_sacudir" }, -- (+ idle_escuchar en sordina)
	historia = { "saludar", "hablar", "explicar", "senalar", "asentir", "negar" },
	emociones = { "feliz", "enojado", "triste", "reir" },
	descanso = { "sentarse", "sentado", "levantarse_sentado", "dormir", "despertar" },
	especiales = { "bailar", "emerger", "estatua", "despertar_estatua" },
	secundarios = { "secundario", "secundario_quieto" }, -- aditivos (capa, pelo, alas, reloj); alias criaturas / criaturas_quietas
	propios = {
		sordina = { "shhh", "escuchar", "apagar", "idle_escuchar" },
		raso = { "cubrir" }, plomo = { "cubrir" }, polilla = { "comer_color" },
		batuta = { "marcar_compas", "abrir_mangas" }, batuta_dormida = { "marcar_compas", "abrir_mangas" },
	},
	-- Fase 4: clips de historia (ver INDICE_ESCENAS.md y EscenasClips.lua)
	historia4 = {
		sordina = { "mirar_reloj", "bajar_telon_a_medias", "bajar_telon_despacio", "sonreir_al_silencio", "manos_en_la_cabeza", "mirar_a_lucero", "acercar_dedo", "quedate", "pedir_perdon", "alejarse_lento", "girar_hacia_la_plaza", "idle_vigilante", "caer_la_capa", "apagar_dudando", "para_que_terminar", "sentir_el_final", "soltar_apagavelas", "inclinar_cono", "sentarse_en_la_butaca", "sentado_escuchando", "llorar_pausa", "tomar_la_batuta", "dirigir_silencio" },
		batuta = { "dirigir_acorde_final", "acorde_sostenido", "corte_de_golpe", "no_se_apaga", "dar_la_entrada", "silencio_de_corchea", "abrir_los_ojos", "agradecer", "entregar_batuta", "decir_sabio", "mirar_al_cielo", "mirar_a_la_linea", "tender_la_batuta", "observar_silencio", "aplaudir" },
		batuta_dormida = { "latido_dorado" },
		mudos = { "arrastrar_trapo", "mirar_curioso", "idle_vigilar", "estremecerse", "deshacerse_en_pelusa" }, -- raso, plomo y polilla
		plomo = { "aplastar_paso", "cansarse" }, polilla = { "volar_en_circulo", "aletear_fuerte" },
	},
	alias = { deslizar = "caminar", silencio = "shhh", apagar_velas = "apagar", tapar = "cubrir", volar = "caminar", flotar = "idle", comer = "comer_color",
		dirigir = "marcar_compas", reverencia = "saludar", echarse = "sentado", dormirse = "dormir", levantarse = "levantarse_sentado", embestir = "correr", gesto = "explicar",
		criaturas = "secundario", criaturas_quietas = "secundario_quieto", idle_criaturas = "idle_mirar" },
}
Sombra.GESTOS = { "saludar", "asentir", "negar", "idle_mirar", "idle_estirar" }

local OJOS_ATTR = "ColorOjo"
local TweenService = game:GetService("TweenService")
local okEsc, Escenas = pcall(function() return require(script.Parent:WaitForChild("EscenasClips", 2)) end) -- índice de la Fase 4 (opcional)

local function ojos(modelo: Model): { BasePart }
	local out = {}
	for _, p in modelo:GetDescendants() do
		if p:IsA("BasePart") and p.Name:match("^ojo_") and p.Material == Enum.Material.Neon then table.insert(out, p) end
	end
	return out
end

function Sombra.crear(nombre: string, origen: CFrame, padre: Instance?, gestor: any?): (Model, any, any)
	local modelo = ConstruirAnimal.construir("sombra_" .. nombre, origen, padre)
	modelo.Name = "Sombra_" .. nombre
	local g = gestor or AnimalAnimator.gestor()
	local a = g:agregar(modelo)
	a:aditivo("secundario", 1) -- capa, pelo, alas y reloj siempre en movimiento
	for _, p in ojos(modelo) do p:SetAttribute(OJOS_ATTR, p.Color) end
	modelo:SetAttribute("Personaje", nombre)
	if nombre == "batuta_dormida" then Sombra.estatua(modelo, a, true) end
	return modelo, a, g
end

function Sombra.ojos(modelo: Model, encendidos: boolean)
	for _, p in ojos(modelo) do
		local c = p:GetAttribute(OJOS_ATTR) :: Color3?
		if encendidos then
			p.Material = Enum.Material.Neon
			if c then p.Color = c end
		else
			p.Material = Enum.Material.Slate
			if c then p.Color = c:Lerp(Color3.fromRGB(40, 38, 36), 0.85) end
		end
	end
end

function Sombra.dormir(modelo: Model, a: any)
	a:accion("sentarse", { mantener = true })
	task.delay(a.d.clips.sentarse.dur + 0.6, function() a:accion("dormir") end)
	a:aditivo("secundario", 0)
	a:aditivo("secundario_quieto", 1)
end

function Sombra.despertar(modelo: Model, a: any)
	a:aditivo("secundario_quieto", 0)
	a:aditivo("secundario", 1)
	a:accion("despertar", { mantener = true })
	task.delay(a.d.clips.despertar.dur, function() a:accion("levantarse_sentado") end)
end

-- estatua: pose inactiva sin respirar, ojos apagados. activo=false la despierta con temblor.
function Sombra.estatua(modelo: Model, a: any, activo: boolean)
	if activo then
		Sombra.ojos(modelo, false)
		a:aditivo("secundario", 0)
		a:aditivo("secundario_quieto", 1)
		a:accion("estatua", { fundido = 0.6 })
		modelo:SetAttribute("Estatua", true)
	else
		modelo:SetAttribute("Estatua", false)
		a:accion("despertar_estatua", { fundido = 0.05 })
		task.delay(0.9, function() Sombra.ojos(modelo, true) end)
		task.delay(1.4, function()
			a:aditivo("secundario_quieto", 0)
			a:aditivo("secundario", 1)
		end)
	end
end

function Sombra.emerger(modelo: Model, a: any) a:accion("emerger", { fundido = 0 }) end

function Sombra.gestoAleatorio(a: any, rng: Random?)
	local r = rng or Random.new()
	a:accion(Sombra.GESTOS[r:NextInteger(1, #Sombra.GESTOS)])
end

-- ancla para burbujas de diálogo (cabeza)
function Sombra.ancla(modelo: Model): BasePart?
	for _, d in modelo:GetDescendants() do
		if d:IsA("Weld") and d.Part0 and d.Part0.Name == "Pivote_head" and d.Part1 then return d.Part1 end
	end
	return modelo.PrimaryPart
end

-- ================= Fase 4 =================
-- Reproduce una escena del índice EscenasClips (C00…FB) con los animadores que le pases.
--   actores = { sordina = animador | { anim = animador }, batuta = …, raso = …, lucero = … }
--   opciones = { velocidad = 1, onEvento = function(ev, valor, pista), alTerminar = function() end }
-- Devuelve { cancelar = fn, saltar = fn } (saltar = cancela y llama a alTerminar: el botón «mantener para saltar»).
function Sombra.escena(id: string, actores: { [string]: any }, opciones: any?): any
	assert(okEsc and Escenas, "[Sombra] falta el módulo EscenasClips junto a Sombra")
	local e = Escenas.ESCENAS[id]
	assert(e, "[Sombra] escena desconocida: " .. id)
	local op = opciones or {}
	local vel = op.velocidad or 1
	local activo = true
	local hilos: { thread } = {}
	for _, p in e.pistas do
		table.insert(hilos, task.delay(p.t / vel, function()
			if not activo then return end
			if p.tipo == "evento" then
				if op.onEvento then op.onEvento(p.ev, p.valor, p) end
				return
			end
			local actor = actores[p.pj]
			if not actor then return end
			local a = actor.anim or actor
			if p.tipo == "base" then
				a:base_(p.clip, 0.4)
			else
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
	function ctrl.cancelar()
		activo = false
		for _, h in hilos do pcall(task.cancel, h) end
	end
	function ctrl.saltar()
		if not activo then return end
		ctrl.cancelar()
		if op.alTerminar then op.alTerminar() end
	end
	return ctrl
end

-- Mudos: respingo + deshacerse en pelusa (la transparencia sube en el último tramo; destruye el modelo al terminar si destruir = true)
function Sombra.pelusa(modelo: Model, a: any, destruir: boolean?)
	a:accion("estremecerse", { fundido = 0.05 })
	local d1 = a.d.clips.estremecerse.dur
	task.delay(d1, function()
		a:accion("deshacerse_en_pelusa", { fundido = 0.1, mantener = true })
		local d2 = a.d.clips.deshacerse_en_pelusa.dur
		task.delay(d2 * 0.45, function()
			for _, p in modelo:GetDescendants() do
				if p:IsA("BasePart") then TweenService:Create(p, TweenInfo.new(d2 * 0.55), { Transparency = 1 }):Play() end
			end
		end)
		if destruir then task.delay(d2 + 0.1, function() modelo:Destroy() end) end
	end)
end

-- el apagavelas de Sordina (piezas vara*, copa* del grupo armR) se suelta del puño (C19, evento atrezo soltar:apagavelas)
function Sombra.soltarApagavelas(modelo: Model)
	for _, p in modelo:GetDescendants() do
		if p:IsA("BasePart") and (p.Name:match("^apagavelas") or p.Name:match("^vara") or p.Name:match("^copa")) then
			for _, w in p:GetChildren() do if w:IsA("Weld") or w:IsA("WeldConstraint") then w:Destroy() end end
			p.Anchored = false
			p.CanCollide = true
			p.Massless = false
		end
	end
end

return Sombra
