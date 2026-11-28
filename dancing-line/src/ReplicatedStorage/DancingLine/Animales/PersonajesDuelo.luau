--!strict
--[[
	PersonajesDuelo (ModuleScript) · crea a Don Agujas (golem_guardagujas), Paco Bocina y Tomasa Remaches del Duelo de Líneas
	con el mismo pipeline que Golem.lua / PersonajeNovia.lua (ConstruirAnimal + AnimalAnimator + Clips).

	local PD = require(ReplicatedStorage.Animales.PersonajesDuelo)
	local A = CZ.anclas(zona)
	local agujas, aG = PD.crearGolem(A.PuntoGolem.WorldCFrame, workspace)
	local paco,   aP = PD.crear("paco_bocina",     A.PuntoNPC_Comentarista.WorldCFrame, workspace)
	local tomasa, aT = PD.crear("tomasa_remaches", A.PuntoNPC_Mecanica.WorldCFrame, workspace)
	PD.marcarCompas(aG, 112, fase)    -- bucle de pulso al bpm actual
	aG:accion("cuenta_atras")         -- clips de juego: ver PD.CLIPS_GOLEM / PD.CLIPS_PERSONAJE
	PD.senalarGanador(aG, modelo, posGanador)  -- gira al golem hacia el ganador y lanza senalar_ganador
	PD.decir(paco, "paco_bocina", "giro_dorado", {n = "Ana"})
]]
local carpeta = script.Parent :: Instance
local Registro = require(carpeta:WaitForChild("RegistroRitmo")) :: any
Registro.registrar()
local ConstruirAnimal = require(carpeta:WaitForChild("ConstruirAnimal")) :: any
local AnimalAnimator = require(carpeta:WaitForChild("AnimalAnimator")) :: any
local Dialogos = require(carpeta:WaitForChild("DialogosDuelo")) :: any
local modGolem = carpeta:FindFirstChild("Golem")
local Golem = if modGolem then require(modGolem :: ModuleScript) :: any else nil

local PD = {}
PD.GOLEM = "guardagujas"
PD.APODO = { guardagujas = "Don Agujas", paco_bocina = "Paco Bocina", tomasa_remaches = "Tomasa Remaches" }
PD.CLIPS_GOLEM = { "agitar_bandera", "senalar_ganador", "reaccion_choque", "cuenta_atras", "animar_publico", "marcar_compas",
	"senalar_giro_izq", "senalar_giro_der", "silbato", "esperar" }
PD.CLIPS_PERSONAJE = {
	paco_bocina = { "narrar", "megafono_grito", "apuntar_libreta", "cuenta_atras", "reaccion_choque", "vitorear", "aplaudir", "presentar", "marcar_pulso", "reverencia" },
	tomasa_remaches = { "pintar_linea", "martillar", "aceitar", "secar_frente", "refunfunar", "reaccion_choque", "vitorear", "aplaudir", "presentar", "marcar_pulso" },
}
PD.BPM_CLIP = 100   -- bpm nativo de marcar_compas / marcar_pulso / agitar_bandera / cuenta_atras

function PD.crearGolem(origen: CFrame, padre: Instance?, gestor: any?): (Model, any, any)
	if Golem then
		return Golem.crear(PD.GOLEM, origen, padre, gestor) -- añade el aditivo "criaturas" (aguja + semáforo)
	end
	local modelo = ConstruirAnimal.construir("golem_" .. PD.GOLEM, origen, padre)
	modelo.Name = "Golem_" .. PD.GOLEM
	local g = gestor or AnimalAnimator.gestor()
	local a = g:agregar(modelo)
	a:aditivo("criaturas", 1)
	return modelo, a, g
end

function PD.crear(nombre: string, origen: CFrame, padre: Instance?, gestor: any?): (Model, any, any)
	local modelo = ConstruirAnimal.construir(nombre, origen, padre)
	modelo.Name = nombre
	local g = gestor or AnimalAnimator.gestor()
	local a = g:agregar(modelo)
	return modelo, a, g
end

-- bucle de pulso (golem: marcar_compas; personajes: marcar_pulso) ajustado al bpm; 'fase' 0..1 del Reloj para caer en el tiempo
function PD.marcarCompas(anim: any, bpm: number, fase: number?, clip: string?)
	anim:base_(clip or "marcar_compas", 0.15)
	if anim.base then
		anim.base.ritmo = bpm / PD.BPM_CLIP
		if fase then anim.base.t = (fase % 1) * anim.base.c.dur * (if (clip or "marcar_compas") == "marcar_compas" then 1 else 0.5) end
	end
end

-- cuenta atrás sincronizada: el clip dura 5 tiempos a 100 bpm (3, 2, 1, ¡ya! + bajada) -> se ajusta al bpm de la ronda
function PD.cuentaAtras(anim: any, bpm: number)
	anim:accion("cuenta_atras", { ritmo = bpm / PD.BPM_CLIP, fundido = 0.05 })
end

-- gira el modelo (sólo yaw) hacia 'objetivo' y lanza senalar_ganador
function PD.senalarGanador(anim: any, modelo: Model, objetivo: Vector3)
	local pp = modelo.PrimaryPart
	if pp then
		local p = pp.Position
		local mira = Vector3.new(objetivo.X, p.Y, objetivo.Z)
		if (mira - p).Magnitude > 0.1 then modelo:PivotTo(CFrame.lookAt(p, mira)) end
	end
	anim:accion("senalar_ganador")
end

local Burbujas: any = nil
local function burbujas(): any
	if Burbujas then return Burbujas end
	local m = carpeta:FindFirstChild("BurbujasDialogo") or game:GetService("ReplicatedStorage"):FindFirstChild("BurbujasDialogo", true)
	if m then Burbujas = require(m :: ModuleScript) end
	return Burbujas
end

function PD.decir(modelo: Model, quien: string, situacion: string, datos: { [string]: any }?, opciones: any?)
	local texto = Dialogos.linea(quien, situacion, datos) or situacion
	local op = opciones or {}
	op.tipo = op.tipo or Dialogos.TIPO[situacion] or "dialogo"
	local B = burbujas()
	local cabeza = modelo:FindFirstChild("cabeza", true) or modelo:FindFirstChild("farol", true)
	if B and cabeza then B.decir(cabeza, texto, op) end
	return texto
end

-- (Mixing Line, 28/11/2026) quita el bocadillo que tenga (al empezar la ronda)
function PD.callar(modelo: Model)
	local B = burbujas()
	local cabeza = modelo:FindFirstChild("cabeza", true) or modelo:FindFirstChild("farol", true)
	if B and cabeza and B.callar then pcall(B.callar, cabeza) end
end

return PD
