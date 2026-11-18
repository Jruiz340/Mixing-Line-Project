--!strict
--[[
	Golem (ModuleScript, CLIENTE)  ->  ReplicatedStorage/Animales/Golem                          · Mixing Line
	Crea cualquiera de los 25 golems de bioma con ConstruirAnimal + AnimalAnimator y maneja sus estados
	especiales (dormir con las criaturas posadas, estatua inactiva con ojos apagados, emerger del suelo).
	Requiere en la misma carpeta: ConstruirAnimal, AnimalAnimator, GolemsData, Clips/golem_<nombre>.

	local Golem = require(ReplicatedStorage.Animales.Golem)
	local modelo, anim = Golem.crear("primavera", CFrame.new(0, 0, 0))   -- Y=0 = suelo, mira a -Z
	anim:accion("saludar")            -- ver Golem.CLIPS
	anim:accion("hablar")             -- bucle mientras habla en la historia; anim:detenerAccion() al terminar
	Golem.dormir(modelo, anim) ; Golem.despertar(modelo, anim)
	Golem.estatua(modelo, anim, true) ; Golem.estatua(modelo, anim, false)   -- inactivo como estatua / despierta
	Golem.emerger(modelo, anim)       -- aparece saliendo del suelo
	anim:bailar(bpm) ; anim:mover(cf, velocidad, giro) ; anim:cerebro({ centro = ..., radio = 14 }, semilla)
]]
local ConstruirAnimal = require(script.Parent:WaitForChild("ConstruirAnimal")) :: any
local AnimalAnimator = require(script.Parent:WaitForChild("AnimalAnimator")) :: any

local Golem = {}

Golem.NOMBRES = { "primavera", "invierno", "desierto", "otono", "selva", "pantano", "volcan", "arrecife", "cristal", "hongos",
	"bambu", "sabana", "aurora", "montana", "cerezo", "oeste", "glaciar", "girasoles", "manglar", "luciernagas",
	"tormenta", "oasis", "ruinas", "playa", "compas" }

-- v2: identidad de cada golem (útil para la historia y para elegir gestos)
Golem.PERSONALIDAD = {
	primavera = { caracter = "bonachón y paciente, jardinero", rasgo = "es una colina andante con un cerezo en flor en la cumbre", cuerpo = "agachado", ritmo = 1.15 },
	invierno = { caracter = "gruñón pero tierno", rasgo = "cuerpo de muñeco de nieve grumoso con barba de carámbanos y ceño fruncido", cuerpo = "bipedo", ritmo = 1.0 },
	desierto = { caracter = "tímido y curioso", rasgo = "su brazo izquierdo es un cactus saguaro gigante con una flor", cuerpo = "bipedo", ritmo = 0.95 },
	otono = { caracter = "perezoso y dormilón", rasgo = "montón de hojas secas por espalda y párpados a media asta", cuerpo = "agachado", ritmo = 1.35 },
	selva = { caracter = "juguetón e inquieto", rasgo = "cuatro brazos de liana-piedra, dos tocan el suelo, y una cresta de hojas alta", cuerpo = "cuatro_brazos", ritmo = 0.8 },
	pantano = { caracter = "nervioso y asustadizo", rasgo = "silueta de rana agazapada con un nenúfar y un loto de sombrero", cuerpo = "agachado", ritmo = 0.75 },
	volcan = { caracter = "temperamental y orgulloso", rasgo = "un cráter con lava y humo en lugar de espalda", cuerpo = "bipedo", ritmo = 1.1 },
	arrecife = { caracter = "curioso y entrometido", rasgo = "forma de cangrejo con una pinza gigante (asimétrico) y corales en el lomo", cuerpo = "cangrejo", ritmo = 0.85 },
	cristal = { caracter = "orgulloso y elegante", rasgo = "una gran punta de amatista cruzando la silueta en diagonal", cuerpo = "bipedo", ritmo = 1.05 },
	hongos = { caracter = "soñador y despistado", rasgo = "la cabeza es un sombrero de seta gigante con puntos que brillan", cuerpo = "bipedo", ritmo = 1.25 },
	bambu = { caracter = "disciplinado y sereno", rasgo = "alto como una caña: segmentos y nudos marcados de pies a cabeza", cuerpo = "bipedo", ritmo = 1.0 },
	sabana = { caracter = "tranquilo y protector", rasgo = "camina en cuatro patas y lleva una acacia en el lomo", cuerpo = "cuadrupedo", ritmo = 1.15 },
	aurora = { caracter = "místico y callado", rasgo = "silueta de campana encapuchada con un único ojo y cintas de aurora flotando", cuerpo = "bipedo", ritmo = 1.2 },
	montana = { caracter = "sabio y lentísimo", rasgo = "lleva una cordillera en la espalda", cuerpo = "anciano", ritmo = 1.3 },
	cerezo = { caracter = "romántico y delicado", rasgo = "silueta de árbol con brazos-rama levantados y raíces", cuerpo = "bipedo", ritmo = 1.1 },
	oeste = { caracter = "relajado y socarrón, tipo vaquero", rasgo = "sombrero-meseta enorme y piernas patizambas", cuerpo = "bipedo", ritmo = 1.1 },
	glaciar = { caracter = "gigante torpe y amable", rasgo = "iceberg descomunal en el hombro derecho que lo vuelve asimétrico", cuerpo = "bipedo", ritmo = 1.35 },
	girasoles = { caracter = "alegre y siempre sonriente", rasgo = "aureola de girasol gigante sobre un cuerpo bolita", cuerpo = "bipedo", ritmo = 0.8 },
	manglar = { caracter = "paciente y contemplativo", rasgo = "camina sobre un enredo de raíces-zancos", cuerpo = "bipedo", ritmo = 1.2 },
	luciernagas = { caracter = "tímido y nocturno", rasgo = "es un farolito andante con la panza encendida", cuerpo = "bipedo", ritmo = 0.85 },
	tormenta = { caracter = "irritable e inquieto", rasgo = "flota: es una nube de tormenta con un rayo por cola", cuerpo = "flotante", ritmo = 0.8 },
	oasis = { caracter = "hospitalario y sin prisa", rasgo = "lleva un oasis entero (estanque y palmera) sobre el caparazón", cuerpo = "cuadrupedo", ritmo = 1.3 },
	ruinas = { caracter = "melancólico y poeta", rasgo = "torso de columna rota con un brazo de piedras que flotan", cuerpo = "bipedo", ritmo = 1.2 },
	playa = { caracter = "despreocupado y bromista", rasgo = "la cabeza es un castillo de arena con torres y banderita", cuerpo = "bipedo", ritmo = 0.95 },
	compas = { caracter = "showman extrovertido", rasgo = "bocina de gramófono en la cabeza y un tambor por barriga", cuerpo = "bipedo", ritmo = 0.9 },
}

-- clips de cada golem (todos los golems tienen los mismos nombres)
Golem.CLIPS = {
	base = { "idle", "caminar", "correr", "girar_izq", "girar_der" },
	idles = { "idle_mirar", "idle_criaturas", "idle_estirar", "idle_sacudir" },
	historia = { "saludar", "hablar", "explicar", "senalar", "asentir", "negar" },
	emociones = { "feliz", "enojado", "triste", "reir" },
	descanso = { "sentarse", "sentado", "levantarse_sentado", "dormir", "despertar" },
	especiales = { "bailar", "emerger", "estatua", "despertar_estatua" },
	-- v2: idle, caminar, correr, saludar y feliz cambian según la personalidad de cada golem (ver Golem.PERSONALIDAD)
	criaturas = { "criaturas", "criaturas_quietas" }, -- aditivos
}
Golem.GESTOS = { "saludar", "feliz", "asentir", "reir", "idle_criaturas", "idle_sacudir" }

local OJOS_ATTR = "ColorOjo"

local function ojos(modelo: Model): { BasePart }
	local out = {}
	for _, p in modelo:GetDescendants() do
		-- v2: ojos de gema (ojo_L/ojo_R), ojo único o visera (ojo_L), y corazones/núcleos brillantes
		if p:IsA("BasePart") and (p.Name:match("^ojo_") or p.Name == "semilla") and p.Material == Enum.Material.Neon then
			table.insert(out, p)
		end
	end
	return out
end

function Golem.crear(nombre: string, origen: CFrame, padre: Instance?, gestor: any?): (Model, any, any)
	local especie = "golem_" .. nombre
	local modelo = ConstruirAnimal.construir(especie, origen, padre)
	modelo.Name = "Golem_" .. nombre
	local g = gestor or AnimalAnimator.gestor()
	local a = g:agregar(modelo)
	a:aditivo("criaturas", 1) -- abejas, copos, peces… siempre en movimiento
	for _, p in ojos(modelo) do p:SetAttribute(OJOS_ATTR, p.Color) end
	return modelo, a, g
end

-- ojos encendidos / apagados (Neon -> piedra oscura) con un fundido corto
function Golem.ojos(modelo: Model, encendidos: boolean)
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

-- se sienta y se duerme; las criaturas voladoras dejan de orbitar y se posan
function Golem.dormir(modelo: Model, a: any)
	a:accion("sentarse", { mantener = true }) -- encadena solo a "sentado" (meta.siguiente)
	task.delay(a.d.clips.sentarse.dur + 0.6, function()
		a:accion("dormir")
	end)
	a:aditivo("criaturas", 0)
	a:aditivo("criaturas_quietas", 1)
end

function Golem.despertar(modelo: Model, a: any)
	a:aditivo("criaturas_quietas", 0)
	a:aditivo("criaturas", 1)
	a:accion("despertar", { mantener = true }) -- termina sentado y despierto
	task.delay(a.d.clips.despertar.dur, function()
		a:accion("levantarse_sentado")
	end)
end

-- estatua: pose inactiva sin respirar, ojos apagados y criaturas quietas. activo=false lo despierta con temblor.
function Golem.estatua(modelo: Model, a: any, activo: boolean)
	if activo then
		Golem.ojos(modelo, false)
		a:aditivo("criaturas", 0)
		a:aditivo("criaturas_quietas", 1)
		a:accion("estatua", { fundido = 0.6 })
		modelo:SetAttribute("Estatua", true)
	else
		modelo:SetAttribute("Estatua", false)
		a:accion("despertar_estatua", { fundido = 0.05 })
		task.delay(0.9, function() Golem.ojos(modelo, true) end) -- los ojos se encienden cuando empieza a moverse
		task.delay(1.4, function()
			a:aditivo("criaturas_quietas", 0)
			a:aditivo("criaturas", 1)
		end)
	end
end

-- aparece saliendo del suelo (el clip ya empieza bajo tierra)
function Golem.emerger(modelo: Model, a: any)
	a:accion("emerger", { fundido = 0 })
end

function Golem.gestoAleatorio(a: any, rng: Random?)
	local r = rng or Random.new()
	a:accion(Golem.GESTOS[r:NextInteger(1, #Golem.GESTOS)])
end

-- ancla para burbujas de diálogo (BurbujasDialogo de personaje-novia sirve tal cual)
function Golem.ancla(modelo: Model): BasePart?
	local p = modelo:FindFirstChild("cabeza", true)
	if p and p:IsA("BasePart") then return p end
	-- v2: algunos golems no tienen pieza "cabeza" (p. ej. el cangrejo del arrecife): primera pieza soldada al pivote de la cabeza
	for _, d in modelo:GetDescendants() do
		if d:IsA("Weld") and d.Part0 and d.Part0.Name == "Pivote_head" and d.Part1 then return d.Part1 end
	end
	return modelo.PrimaryPart
end

return Golem
