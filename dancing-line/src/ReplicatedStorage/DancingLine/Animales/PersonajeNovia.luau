--!strict
--[[
	PersonajeNovia (ModuleScript, CLIENTE)  ->  ReplicatedStorage/Animales/PersonajeNovia        · Mixing Line
	Crea a "Novia" (chica afro voxel) con ConstruirAnimal + AnimalAnimator y deja encendidas sus mariquitas.
	Requiere en la misma carpeta: ConstruirAnimal, AnimalAnimator, PersonajesData, Clips/novia (+ AnimalesData).

	Uso:
	  local PN = require(ReplicatedStorage.Animales.PersonajeNovia)
	  local modelo, anim = PN.crear(CFrame.new(0, 0, 0))   -- Y=0 = suelo
	  anim:accion("tocar_afro")      -- se esponja el afro (gesto firma; NO lleva gafas)
	  anim:accion("saludar") ; anim:accion("mirar_mariquita") ; anim:accion("feliz") ; anim:bailar(bpm)
	  anim:mover(cf, velocidad, giro)  -- caminar/correr se eligen solos por velocidad
	  anim:cerebro({ centro = Vector3.new(...), radio = 12 }, semilla)  -- o que pasee sola por el lobby
]]
local ConstruirAnimal = require(script.Parent:WaitForChild("ConstruirAnimal")) :: any
local AnimalAnimator = require(script.Parent:WaitForChild("AnimalAnimator")) :: any

local PN = {}

PN.GESTOS = { "tocar_afro", "saludar", "mirar_mariquita", "feliz", "abrazar", "timida" }

function PN.crear(origen: CFrame, padre: Instance?, gestor: any?): (Model, any, any)
	local modelo = ConstruirAnimal.construir("novia", origen, padre)
	local g = gestor or AnimalAnimator.gestor()
	local a = g:agregar(modelo)
	a:aditivo("mariquitas", 1) -- 3 mariquitas orbitando el afro + la compañera flotando a su lado (siempre)
	return modelo, a, g
end

-- anclas para las burbujas: la cabeza de ella y la costura (centro) de cada mariquita
local ANCLAS = { novia = "cabeza", lado = "mq_lado_costura", pelo = "mq_pelo_costura", vuela1 = "mq1_costura", vuela2 = "mq2_costura", vuela3 = "mq3_costura" }
PN.ANCLAS = ANCLAS

function PN.ancla(modelo: Model, quien: string?): BasePart?
	local p = modelo:FindFirstChild(ANCLAS[quien or "novia"] or "cabeza", true)
	return if p and p:IsA("BasePart") then p else nil
end

local Burbujas: any = nil
local function burbujas(): any
	if not Burbujas then
		local m = script.Parent:FindFirstChild("BurbujasDialogo")
		assert(m, "[PersonajeNovia] falta BurbujasDialogo en la carpeta")
		Burbujas = require(m :: ModuleScript)
	end
	return Burbujas
end

function PN.decir(modelo: Model, quien: string, texto: string, opciones: any?)
	local a = PN.ancla(modelo, quien)
	if a then burbujas().decir(a, texto, opciones) end
end

function PN.emote(modelo: Model, quien: string, icono: string, opciones: any?)
	local a = PN.ancla(modelo, quien)
	if a then burbujas().emote(a, icono, opciones) end
end

-- gesto al azar (para cuando el jugador se acerca, por ejemplo)
function PN.gestoAleatorio(a: any, rng: Random?)
	local r = rng or Random.new()
	a:accion(PN.GESTOS[r:NextInteger(1, #PN.GESTOS)])
end

return PN
