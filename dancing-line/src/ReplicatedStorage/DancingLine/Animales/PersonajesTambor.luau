--!strict
--[[
	PersonajesTambor (ModuleScript) · crea el Golem Metrónomo y los dos personajes del Tambor del Compás
	con el mismo pipeline que Golem.lua / PersonajeNovia.lua (ConstruirAnimal + AnimalAnimator + Clips).

	local PT = require(ReplicatedStorage.Animales.PersonajesTambor)
	local golem, aG = PT.crearGolem(zona.Anclas.PuntoNPC_Golem.WorldCFrame, workspace)
	local maestra, aM = PT.crear("maestra_celestina", zona.Anclas.PuntoNPC_Maestra.WorldCFrame, workspace)
	aG:accion("golpe_pum")                         -- clips de juego: golpe_pum, golpe_tac, redoble, contar_entrada,
	                                                -- escuchar, aprobar, decepcion, celebrar_fiebre, esperar, ensenar, reverencia_final
	PT.decir(maestra, "maestra_celestina", "perfecto")   -- línea al azar de DialogosTambor en burbuja
]]
local carpeta = script.Parent :: Instance
local Registro = require(carpeta:WaitForChild("RegistroRitmo")) :: any
Registro.registrar()
local ConstruirAnimal = require(carpeta:WaitForChild("ConstruirAnimal")) :: any
local AnimalAnimator = require(carpeta:WaitForChild("AnimalAnimator")) :: any
local Dialogos = require(carpeta:WaitForChild("DialogosTambor")) :: any
local modGolem = carpeta:FindFirstChild("Golem")
local Golem = if modGolem then require(modGolem :: ModuleScript) :: any else nil

local PT = {}
PT.CLIPS_GOLEM = { "golpe_pum", "golpe_tac", "redoble", "contar_entrada", "escuchar", "aprobar", "decepcion",
	"celebrar_fiebre", "esperar", "ensenar", "reverencia_final" }
PT.CLIPS_PERSONAJE = { "aplaudir", "vitorear", "animar", "reganar", "anunciar", "presentar", "contar_entrada",
	"marcar_pulso", "reverencia" }
-- momento del impacto dentro de cada golpe (s): programa el clip IMPACTO antes del tiempo del compás
PT.IMPACTO = { golpe_pum = 0.25, golpe_tac = 0.18 }

function PT.crearGolem(origen: CFrame, padre: Instance?, gestor: any?): (Model, any, any)
	if Golem then
		return Golem.crear("metronomo", origen, padre, gestor) -- usa el aditivo "criaturas" = péndulo + llave de cuerda
	end
	local modelo = ConstruirAnimal.construir("golem_metronomo", origen, padre)
	modelo.Name = "Golem_metronomo"
	local g = gestor or AnimalAnimator.gestor()
	local a = g:agregar(modelo)
	a:aditivo("criaturas", 1)
	return modelo, a, g
end

function PT.crear(nombre: string, origen: CFrame, padre: Instance?, gestor: any?): (Model, any, any)
	local modelo = ConstruirAnimal.construir(nombre, origen, padre)
	modelo.Name = nombre
	local g = gestor or AnimalAnimator.gestor()
	local a = g:agregar(modelo)
	return modelo, a, g
end

local Burbujas: any = nil
local function burbujas(): any
	if Burbujas then return Burbujas end
	local m = carpeta:FindFirstChild("BurbujasDialogo") or game:GetService("ReplicatedStorage"):FindFirstChild("BurbujasDialogo", true)
	if m then Burbujas = require(m :: ModuleScript) end
	return Burbujas
end

-- línea de DialogosTambor en burbuja sobre la Part "cabeza" del modelo (texto libre si 'situacion' no existe)
function PT.decir(modelo: Model, quien: string, situacion: string, datos: { [string]: any }?, opciones: any?)
	local texto = Dialogos.linea(quien, situacion, datos) or situacion
	local op = opciones or {}
	op.tipo = op.tipo or Dialogos.TIPO[situacion] or "dialogo"
	local B = burbujas()
	local cabeza = modelo:FindFirstChild("cabeza", true)
	if B and cabeza then B.decir(cabeza, texto, op) end
	return texto
end

return PT
