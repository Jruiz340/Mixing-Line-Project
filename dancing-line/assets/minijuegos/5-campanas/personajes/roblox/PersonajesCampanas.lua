--!strict
--[[
	PersonajesCampanas (ModuleScript) · crea a Tío Crisol (golem_fundidor, #106), Adelina Repiques y Gaspar Cigüeño de La Campanería
	con el mismo pipeline que Golem.lua / PersonajeNovia.lua (ConstruirAnimal + AnimalAnimator + Clips).

	local PC = require(ReplicatedStorage.Animales.PersonajesCampanas)
	local A = CZ.anclas(zona)
	local crisol,  aC = PC.crearGolem(A.PuntoGolem.WorldCFrame, workspace)
	local adelina, aA = PC.crear("adelina_repiques", A.PuntoNPC_Campanera.WorldCFrame, workspace)
	local gaspar,  aG = PC.crear("gaspar_cigueno",   A.PuntoNPC_Cartero.WorldCFrame, workspace)
	PC.martillar(aC, 100, fase)            -- bucle de martillo de afinar al bpm de la canción
	PC.senalar(aC, 3, 100)                 -- avisa a la campana 3 un tiempo antes de su nota
	PC.soga(aA, 100, fase)                 -- Adelina tira de la soga de la campana mayor en cada compás
	PC.decir(adelina, "adelina_repiques", "armonia")
]]
local carpeta = script.Parent :: Instance
local Registro = require(carpeta:WaitForChild("RegistroRitmo")) :: any
Registro.registrar()
local ConstruirAnimal = require(carpeta:WaitForChild("ConstruirAnimal")) :: any
local AnimalAnimator = require(carpeta:WaitForChild("AnimalAnimator")) :: any
local Dialogos = require(carpeta:WaitForChild("DialogosCampanas")) :: any
local modGolem = carpeta:FindFirstChild("Golem")
local Golem = if modGolem then require(modGolem :: ModuleScript) :: any else nil

local PC = {}
PC.GOLEM = "fundidor"
PC.APODO = { fundidor = "Tío Crisol", adelina_repiques = "Adelina Repiques", gaspar_cigueno = "Gaspar Cigüeño" }
PC.CLIPS_GOLEM = { "martillar", "tararear", "senalar_1", "senalar_2", "senalar_3", "senalar_4", "senalar_5", "senalar_6", "cuenta_atras",
	"armonia", "bravo", "aplausos", "silencio", "fallo", "animar_publico", "esperar" }
PC.CLIPS_PERSONAJE = {
	adelina_repiques = { "tirar_soga", "contar_dindon", "gritar", "escuchar", "recordar_boda", "reganar", "vitorear", "aplaudir", "presentar", "marcar_pulso" },
	gaspar_cigueno = { "crotorear", "repartir", "suspirar", "mirar_reloj", "aletear", "vitorear", "aplaudir", "presentar", "marcar_pulso", "reaccion_choque" },
}
PC.BPM_GOLEM = 100   -- bpm nativo de martillar / senalar_* / cuenta_atras / animar_publico
PC.BPM_PJ = 100      -- bpm nativo de tirar_soga / contar_dindon / crotorear / marcar_pulso

function PC.crearGolem(origen: CFrame, padre: Instance?, gestor: any?): (Model, any, any)
	if Golem then
		return Golem.crear(PC.GOLEM, origen, padre, gestor) -- añade el aditivo "criaturas" (brasas + sombrerete)
	end
	local modelo = ConstruirAnimal.construir("golem_" .. PC.GOLEM, origen, padre)
	modelo.Name = "Golem_" .. PC.GOLEM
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

local function bucle(anim: any, clip: string, bpm: number, nativo: number, fase: number?)
	anim:base_(clip, 0.15)
	if anim.base then
		anim.base.ritmo = bpm / nativo
		if fase then anim.base.t = (fase % 1) * anim.base.c.dur end
	end
end

-- martillo de afinar en bucle al bpm; 'fase' 0..1 del reloj para que el golpe caiga en el tiempo
function PC.martillar(anim: any, bpm: number, fase: number?) bucle(anim, "martillar", bpm, PC.BPM_GOLEM, fase) end
-- Adelina: soga de la campana mayor (2 tiempos por tirón) / campanilla «din-don»
function PC.soga(anim: any, bpm: number, fase: number?) bucle(anim, "tirar_soga", bpm, PC.BPM_PJ, fase) end
function PC.dindon(anim: any, bpm: number, fase: number?) bucle(anim, "contar_dindon", bpm, PC.BPM_PJ, fase) end
-- Gaspar: crotoreo del pico al compás
function PC.crotorear(anim: any, bpm: number, fase: number?) bucle(anim, "crotorear", bpm, PC.BPM_PJ, fase) end

-- aviso a una campana (1..6): el clip dura 2 tiempos (alza = aviso, bajada = nota) -> lanzarlo un tiempo antes
function PC.senalar(anim: any, campana: number, bpm: number)
	if campana >= 1 and campana <= 6 then anim:accion("senalar_" .. campana, { ritmo = bpm / PC.BPM_GOLEM, fundido = 0.05 }) end
end

function PC.cuentaAtras(anim: any, bpm: number)
	anim:accion("cuenta_atras", { ritmo = bpm / PC.BPM_GOLEM, fundido = 0.05 })
end

-- frase perfecta del coro (toda la frase acertada)
function PC.armonia(anim: any) anim:accion("armonia", { fundido = 0.05 }) end

-- reacción al rango final (Repique | Aplausos | Silencio)
function PC.rango(anim: any, rango: string)
	anim:accion(if rango == "Repique" then "bravo" elseif rango == "Aplausos" then "aplausos" else "silencio")
end

function PC.pulso(anim: any, bpm: number, clip: string?)
	anim:base_(clip or "marcar_pulso", 0.15)
	if anim.base then anim.base.ritmo = bpm / PC.BPM_PJ end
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
	local cabeza = modelo:FindFirstChild("cabeza", true) or modelo:FindFirstChild("crisol", true)
	if B and cabeza then B.decir(cabeza, texto, op) end
	return texto
end

return PC
