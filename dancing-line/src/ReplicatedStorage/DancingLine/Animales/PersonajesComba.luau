--!strict
--[[
	PersonajesComba (ModuleScript) · crea a los dos golems giradores y a los dos personajes de La Comba de los Golems
	con el mismo pipeline que Golem.lua / PersonajeNovia.lua (ConstruirAnimal + AnimalAnimator + Clips).

	local PC = require(ReplicatedStorage.Animales.PersonajesComba)
	local A = zona.Anclas
	local molinete, aM = PC.crearGolem("cabrestante", A.PuntoGolem_Izq.WorldCFrame, workspace)
	local badajo,   aB = PC.crearGolem("campanario",  A.PuntoGolem_Der.WorldCFrame, workspace)
	local pita,     aP = PC.crear("pita_cuentasaltos", A.PuntoNPC_Arbitro.WorldCFrame, workspace)
	local tito,     aT = PC.crear("tito_cordel",       A.PuntoNPC_Animador.WorldCFrame, workspace)
	PC.girar(aM, 132)                 -- bucle de giro al bpm actual (elige lento/medio/rápido y ajusta la velocidad)
	aB:accion("amago")                -- clips de juego: ver PC.CLIPS_GOLEM / PC.CLIPS_PERSONAJE
	PC.decir(pita, "pita_cuentasaltos", "silencio")   -- línea al azar de DialogosComba en burbuja
]]
local carpeta = script.Parent :: Instance
local Registro = require(carpeta:WaitForChild("RegistroRitmo")) :: any
Registro.registrar()
local ConstruirAnimal = require(carpeta:WaitForChild("ConstruirAnimal")) :: any
local AnimalAnimator = require(carpeta:WaitForChild("AnimalAnimator")) :: any
local Dialogos = require(carpeta:WaitForChild("DialogosComba")) :: any
local modGolem = carpeta:FindFirstChild("Golem")
local Golem = if modGolem then require(modGolem :: ModuleScript) :: any else nil

local PC = {}
PC.GOLEMS = { "cabrestante", "campanario" }       -- Tío Molinete (izq, pedestal alto) · Doña Badajo (der, pedestal bajo)
PC.APODO = { cabrestante = "Tío Molinete", campanario = "Doña Badajo" }
PC.CLIPS_GOLEM = { "girar_cuerda_lento", "girar_cuerda_medio", "girar_cuerda_rapido", "pausa_silencio", "amago",
	"celebrar_superviviente", "reir", "compadecer", "esperar" }
PC.CLIPS_PERSONAJE = { "pitar", "silencio_aviso", "contar_saltos", "cuenta_atras", "reaccion_eliminado", "mirar_cronometro",
	"tocar_matraca", "saltar_comba", "animar", "vitorear", "aplaudir", "presentar", "reverencia", "marcar_pulso" }
-- bpm nativo de cada bucle de giro (una vuelta por tiempo; la mano pasa ABAJO en t=0 = golpe de cuerda)
PC.GIRO = { { clip = "girar_cuerda_lento", bpm = 90 }, { clip = "girar_cuerda_medio", bpm = 120 }, { clip = "girar_cuerda_rapido", bpm = 160 } }

function PC.crearGolem(nombre: string, origen: CFrame, padre: Instance?, gestor: any?): (Model, any, any)
	if Golem then
		return Golem.crear(nombre, origen, padre, gestor) -- añade el aditivo "criaturas" (rueda+molinete / campana+veleta)
	end
	local modelo = ConstruirAnimal.construir("golem_" .. nombre, origen, padre)
	modelo.Name = "Golem_" .. nombre
	local g = gestor or AnimalAnimator.gestor()
	local a = g:agregar(modelo)
	a:aditivo("criaturas", 1)
	return modelo, a, g
end

function PC.crear(nombre: string, origen: CFrame, padre: Instance?, gestor: any?): (Model, any, any)
	local modelo = ConstruirAnimal.construir(nombre, origen, padre)
	modelo.Name = nombre
	local g = gestor or AnimalAnimator.gestor()
	local a = g:agregar(modelo)
	return modelo, a, g
end

-- elige el bucle de giro más cercano al bpm y devuelve (clip, velocidad) para que una vuelta = un tiempo
function PC.giroPara(bpm: number): (string, number)
	local mejor = PC.GIRO[1]
	for _, gdef in PC.GIRO do
		if math.abs(gdef.bpm - bpm) < math.abs(mejor.bpm - bpm) then mejor = gdef end
	end
	return mejor.clip, bpm / mejor.bpm
end

-- pone el bucle de giro como base con ritmo = bpm/bpm_nativo (AnimalAnimator: base.ritmo escala el tiempo del clip).
-- 'fase' (0..1, opcional) = fracción del tiempo actual del Reloj (RitmoCore): así la mano pasa abajo justo en cada tiempo.
function PC.girar(anim: any, bpm: number, fase: number?)
	local clip, vel = PC.giroPara(bpm)
	anim:base_(clip, 0.15)
	if anim.base then
		anim.base.ritmo = vel
		if fase then anim.base.t = (fase % 1) * anim.base.c.dur end
	end
end

-- para el giro (silencio): la acción pausa_silencio deja la cuerda arriba; ritmo de la acción ajustado al bpm
function PC.silencio(anim: any, bpm: number)
	anim:accion("pausa_silencio", { ritmo = math.clamp(bpm / 120, 0.6, 1.6), fundido = 0.08 })
end

local Burbujas: any = nil
local function burbujas(): any
	if Burbujas then return Burbujas end
	local m = carpeta:FindFirstChild("BurbujasDialogo") or game:GetService("ReplicatedStorage"):FindFirstChild("BurbujasDialogo", true)
	if m then Burbujas = require(m :: ModuleScript) end
	return Burbujas
end

function PC.decir(modelo: Model, quien: string, situacion: string, datos: { [string]: any }?, opciones: any?)
	local texto = Dialogos.linea(quien, situacion, datos) or situacion
	local op = opciones or {}
	op.tipo = op.tipo or Dialogos.TIPO[situacion] or "dialogo"
	local B = burbujas()
	local cabeza = modelo:FindFirstChild("cabeza", true)
	if B and cabeza then B.decir(cabeza, texto, op) end
	return texto
end

return PC
