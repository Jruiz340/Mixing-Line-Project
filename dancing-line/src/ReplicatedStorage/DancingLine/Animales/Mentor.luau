--!strict
--[[
	Mentor (ModuleScript, CLIENTE)  ->  ReplicatedStorage/Animales/Mentor                         · Mixing Line · La Última Nota · Fase 3
	Los cinco mentores (Doña Concha, Doña Tarabita, Capitana Diapasón, Maruja Cantera, Aníbal Barlovento), Pinta (la mariquita compañera) y Lucero
	(la novia con nombre, con y sin voz). MISMA API que Golem.lua / Sombra.lua (crear, dormir, despertar, gestoAleatorio, ancla), más luces y gestos de historia.
	Requiere en la misma carpeta: ConstruirAnimal (versión parcheada: busca también en MentoresData), AnimalAnimator, MentoresData, Clips/mentor_<nombre>.

	local Mentor = require(ReplicatedStorage.Animales.Mentor)
	local modelo, anim = Mentor.crear("concha", CFrame.new(0, 0, 0))     -- Y=0 = suelo, mira a -Z
	anim:accion("soplar_texto") ; anim:accion("hablar") ; anim:detenerAccion()
	local lucero, a2 = Mentor.crear("lucero_muda", cf)                  -- tras el dedo de fieltro; Mentor.reemplazar(lucero, a2, "lucero") = recupera la voz
	Mentor.crear("pinta", cf)                                           -- vuela a HoverHeight (atributo del modelo): colócala a esa altura
]]
local ConstruirAnimal = require(script.Parent:WaitForChild("ConstruirAnimal")) :: any
local AnimalAnimator = require(script.Parent:WaitForChild("AnimalAnimator")) :: any

local Mentor = {}

Mentor.NOMBRES = { "concha", "tarabita", "diapason", "cantera", "barlovento", "pinta", "lucero", "lucero_muda" }

Mentor.PERSONALIDAD = {
	concha = { nombre = "Doña Concha", caracter = "susurrona, seca, aguda y cariñosa; contesta con preguntas y lo sabe todo a medias", rasgo = "concha-cabina de vieira, brazo de latón con lámpara, manos con tinta", acto = "I", fija = true, alto = 8.7 },
	tarabita = { nombre = "Doña Tarabita", caracter = "brusca por fuera y tierna por dentro; canturrea y llama a todos «mijo/mija»", rasgo = "sombrero con polea que gira, cabina de teleférico a la espalda, manivela enorme", acto = "II", alto = 10.1 },
	diapason = { nombre = "Capitana Diapasón", caracter = "teatral, ruidosa y leal; se ríe a carcajadas, nunca falla una nota y llora fácil", rasgo = "diapasón gigante en Y y abrigo de capitana con tricornio", acto = "III", alto = 8.0 },
	cantera = { nombre = "Maruja Cantera", caracter = "práctica, seca, maternal sin decirlo; habla en toques de martillo", rasgo = "casco con lámpara grande, martillo de afinar y soga en bandolera", acto = "IV", alto = 6.8 },
	barlovento = { nombre = "Aníbal Barlovento", caracter = "manso, lento y filosófico, con humor seco; sabe despedir", rasgo = "bufanda de 10 studs que ondea, veleta en el sombrero, farolito-barómetro", acto = "V", alto = 10.55 },
	pinta = { nombre = "Pinta", caracter = "curiosa y cabezona; zumba en el ritmo de lo que Lucero no puede decir", rasgo = "mariquita grande con la mancha-nota en el élitro", vuela = true, alto = 2.9 },
	lucero = { nombre = "Lucero", caracter = "valiente, tímida de frente, de pocas palabras; toca su afro cuando piensa", rasgo = "afro con mariquitas y Pinta a su lado", alto = 5.6 },
	lucero_muda = { nombre = "Lucero (sin voz)", caracter = "muda: gestos, tarareo y el zumbido de Pinta; escucha más que nunca", rasgo = "fieltro gris en los labios y mariquitas grises", alto = 5.6 },
}

-- clips (los mismos nombres que Golem.CLIPS / Sombra.CLIPS, más los de historia de cada uno)
Mentor.CLIPS = {
	base = { "idle", "caminar", "correr", "girar_izq", "girar_der" },
	idles = { "idle_mirar", "idle_estirar", "idle_sacudir" },
	historia = { "saludar", "hablar", "explicar", "senalar", "asentir", "negar" },
	emociones = { "feliz", "enojado", "triste", "reir" },
	descanso = { "sentarse", "sentado", "levantarse_sentado", "dormir", "despertar" },
	especiales = { "bailar", "emerger", "estatua", "despertar_estatua" },
	secundarios = { "secundario", "secundario_quieto" }, -- aditivos; alias criaturas / criaturas_quietas (en Lucero: mariquitas)
	propios = {
		concha = { "soplar_texto", "pasar_pagina", "lampara", "asomarse", "reir_bajito", "idle_leer" },
		tarabita = { "girar_manivela", "silbar_cable", "asomar_por_ventana", "senalar_al_otro_lado", "idle_cantar" },
		diapason = { "golpear_diapason", "brindar", "mirar_horizonte", "carcajada", "timon", "idle_marinero" },
		cantera = { "tocar_roca", "alumbrar", "cargar_soga", "asentir_seca", "idle_escuchar_piedra" },
		barlovento = { "bufanda_al_viento", "leer_nubes", "soltar", "sonreir_despacio", "idle_nubes" },
		pinta = { "zumbar_voz", "idle_curiosa" },
		lucero = { "tocar_afro", "mirar_mariquita", "timida", "abrazar", "tararear", "callar", "gesto_sigue", "escuchar", "cantar", "tocar_nota", "apoyarse_borde", "buscar_con_la_mano", "gestos_mudos" },
		lucero_muda = { "tocar_afro", "mirar_mariquita", "timida", "abrazar", "tararear", "tocar_labios", "callar", "gesto_sigue", "escuchar", "llorar_sin_voz", "cantar", "tocar_nota", "apoyarse_borde", "buscar_con_la_mano", "gestos_mudos" },
	},
}
Mentor.GESTOS = { "saludar", "asentir", "negar", "idle_mirar", "idle_estirar" }

-- luces: partes Neon que alumbran de verdad (lámpara de Concha, casco de Cantera, farolito de Barlovento)
local LUCES: { [string]: any } = {
	lampara_foco = { tipo = "PointLight", rango = 16, brillo = 1.6, color = Color3.fromRGB(255, 226, 168) },
	lampara_cristal = { tipo = "SpotLight", rango = 36, brillo = 3, angulo = 55, color = Color3.fromRGB(255, 226, 168) },
	farol_llama = { tipo = "PointLight", rango = 12, brillo = 1.2, color = Color3.fromRGB(255, 214, 150) },
}

local function conLuces(modelo: Model)
	for nombre, cfg in LUCES do
		local p = modelo:FindFirstChild(nombre, true)
		if p and p:IsA("BasePart") then
			local l = Instance.new(cfg.tipo) :: any
			l.Range = cfg.rango; l.Brightness = cfg.brillo; l.Color = cfg.color; l.Shadows = false
			if cfg.tipo == "SpotLight" then l.Angle = cfg.angulo; l.Face = Enum.NormalId.Front end
			l.Name = "Luz"; l.Parent = p
		end
	end
end

function Mentor.luz(modelo: Model, encendida: boolean)
	for nombre in LUCES do
		local p = modelo:FindFirstChild(nombre, true)
		if p and p:IsA("BasePart") then
			local l = p:FindFirstChild("Luz") :: any
			if l then l.Enabled = encendida end
			p.Material = if encendida then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
end

function Mentor.crear(nombre: string, origen: CFrame, padre: Instance?, gestor: any?): (Model, any, any)
	assert(Mentor.PERSONALIDAD[nombre], "[Mentor] personaje desconocido: " .. nombre)
	local modelo = ConstruirAnimal.construir("mentor_" .. nombre, origen, padre)
	modelo.Name = "Mentor_" .. nombre
	local g = gestor or AnimalAnimator.gestor()
	local a = g:agregar(modelo)
	if nombre == "lucero" or nombre == "lucero_muda" then a:aditivo("mariquitas", 1) else a:aditivo("secundario", 1) end
	conLuces(modelo)
	modelo:SetAttribute("Personaje", nombre)
	if nombre == "pinta" then modelo:SetAttribute("HoverHeight", 0.95) end
	if nombre == "concha" then modelo:SetAttribute("Fija", true) end
	return modelo, a, g
end

-- cambia de variante en el sitio (p. ej. Lucero sin voz -> Lucero con voz en el Foso). Devuelve el modelo y el animador nuevos.
function Mentor.reemplazar(modelo: Model, a: any, nuevo: string, gestor: any?): (Model, any)
	local cf = modelo:GetPivot()
	local padre = modelo.Parent
	if gestor and gestor.quitar then pcall(function() gestor:quitar(modelo) end) end
	modelo:Destroy()
	local m, an = Mentor.crear(nuevo, cf, padre, gestor)
	return m, an
end

function Mentor.dormir(modelo: Model, a: any)
	a:accion("sentarse", { mantener = true })
	task.delay(a.d.clips.sentarse.dur + 0.6, function() a:accion("dormir") end)
end

function Mentor.despertar(modelo: Model, a: any)
	a:accion("despertar", { mantener = true })
	task.delay(a.d.clips.despertar.dur, function() a:accion("levantarse_sentado") end)
end

function Mentor.gestoAleatorio(a: any, rng: Random?)
	local r = rng or Random.new()
	a:accion(Mentor.GESTOS[r:NextInteger(1, #Mentor.GESTOS)])
end

-- ancla para burbujas de diálogo (cabeza)
function Mentor.ancla(modelo: Model): BasePart?
	for _, d in modelo:GetDescendants() do
		if d:IsA("Weld") and d.Part0 and d.Part0.Name == "Pivote_head" and d.Part1 then return d.Part1 end
	end
	return modelo.PrimaryPart
end

return Mentor
