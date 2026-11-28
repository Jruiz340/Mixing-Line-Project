--!strict
--[[
	PersonajesOrquesta (ModuleScript) · crea a Maese Fuelle (golem_fuelle), Remigio Pajares y Lula Clavijas de La Orquesta del Granero
	con el mismo pipeline que Golem.lua / PersonajeNovia.lua (ConstruirAnimal + AnimalAnimator + Clips).

	local PO = require(ReplicatedStorage.Animales.PersonajesOrquesta)
	local A = CZ.anclas(zona)
	local fuelle, aF = PO.crearGolem(A.PuntoGolem.WorldCFrame, workspace)
	local remigio, aR = PO.crear("remigio_pajares", A.PuntoNPC_Acomodador.WorldCFrame, workspace)
	local lula,    aL = PO.crear("lula_clavijas",   A.PuntoNPC_Afinadora.WorldCFrame, workspace)
	PO.dirigir(aF, 104, fase)              -- bucle de batuta al bpm de la pieza
	PO.darEntrada(aF, "Izq", 104)          -- aviso un tiempo antes (Izq | Arr | Der | Aba)
	PO.decir(remigio, "remigio_pajares", "ovacion")
]]
local carpeta = script.Parent :: Instance
local Registro = require(carpeta:WaitForChild("RegistroRitmo")) :: any
Registro.registrar()
local ConstruirAnimal = require(carpeta:WaitForChild("ConstruirAnimal")) :: any
local AnimalAnimator = require(carpeta:WaitForChild("AnimalAnimator")) :: any
local Dialogos = require(carpeta:WaitForChild("DialogosOrquesta")) :: any
local modGolem = carpeta:FindFirstChild("Golem")
local Golem = if modGolem then require(modGolem :: ModuleScript) :: any else nil

local PO = {}
PO.GOLEM = "fuelle"
PO.APODO = { fuelle = "Maese Fuelle", remigio_pajares = "Remigio Pajares", lula_clavijas = "Lula Clavijas" }
PO.CLIPS_GOLEM = { "dirigir", "dar_entrada_izq", "dar_entrada_arr", "dar_entrada_der", "dar_entrada_aba", "dar_la", "cuenta_atras",
	"bravo", "aplausos", "silencio", "fallo", "animar_publico", "esperar" }
PO.CLIPS_PERSONAJE = {
	remigio_pajares = { "dirigir_aplauso", "picar_entrada", "contar", "acomodar", "limpiar_gafas", "emocionarse", "vitorear", "aplaudir", "presentar", "marcar_pulso" },
	lula_clavijas = { "afinar", "golpear_diapason", "tararear", "saltitos", "sonrojarse", "vitorear", "aplaudir", "presentar", "marcar_pulso", "reaccion_choque" },
}
PO.BPM_GOLEM = 96    -- bpm nativo de dirigir / dar_entrada_* / cuenta_atras / animar_publico
PO.BPM_PJ = 100      -- bpm nativo de dirigir_aplauso / afinar / tararear / marcar_pulso
local SEC_CLIP = { Izq = "dar_entrada_izq", Arr = "dar_entrada_arr", Der = "dar_entrada_der", Aba = "dar_entrada_aba" }

function PO.crearGolem(origen: CFrame, padre: Instance?, gestor: any?): (Model, any, any)
	if Golem then
		return Golem.crear(PO.GOLEM, origen, padre, gestor) -- añade el aditivo "criaturas" (fuelle + diapasón)
	end
	local modelo = ConstruirAnimal.construir("golem_" .. PO.GOLEM, origen, padre)
	modelo.Name = "Golem_" .. PO.GOLEM
	local g = gestor or AnimalAnimator.gestor()
	local a = g:agregar(modelo)
	a:aditivo("criaturas", 1)
	return modelo, a, g
end

function PO.crear(nombre: string, origen: CFrame, padre: Instance?, gestor: any?): (Model, any, any)
	local modelo = ConstruirAnimal.construir(nombre, origen, padre)
	modelo.Name = nombre
	local g = gestor or AnimalAnimator.gestor()
	local a = g:agregar(modelo)
	return modelo, a, g
end

-- batuta en bucle al bpm de la pieza; 'fase' 0..1 del reloj para que la bajada caiga en el tiempo
function PO.dirigir(anim: any, bpm: number, fase: number?)
	anim:base_("dirigir", 0.15)
	if anim.base then
		anim.base.ritmo = bpm / PO.BPM_GOLEM
		if fase then anim.base.t = (fase % 1) * anim.base.c.dur end
	end
end

-- aviso de entrada: el clip dura 2 tiempos (alza = aviso, bajada = entrada) -> lanzarlo un tiempo antes de la entrada
function PO.darEntrada(anim: any, seccion: string, bpm: number)
	local c = SEC_CLIP[seccion]
	if c then anim:accion(c, { ritmo = bpm / PO.BPM_GOLEM, fundido = 0.05 }) end
end

function PO.cuentaAtras(anim: any, bpm: number)
	anim:accion("cuenta_atras", { ritmo = bpm / PO.BPM_GOLEM, fundido = 0.05 })
end

-- reacción al rango final (Bravo | Aplausos | Silencio)
function PO.rango(anim: any, rango: string)
	anim:accion(if rango == "Bravo" then "bravo" elseif rango == "Aplausos" then "aplausos" else "silencio")
end

-- palmas del público al ritmo (personajes): dirigir_aplauso / marcar_pulso ajustados al bpm
function PO.pulso(anim: any, bpm: number, clip: string?)
	anim:base_(clip or "marcar_pulso", 0.15)
	if anim.base then anim.base.ritmo = bpm / PO.BPM_PJ end
end

local Burbujas: any = nil
local function burbujas(): any
	if Burbujas then return Burbujas end
	local m = carpeta:FindFirstChild("BurbujasDialogo") or game:GetService("ReplicatedStorage"):FindFirstChild("BurbujasDialogo", true)
	if m then Burbujas = require(m :: ModuleScript) end
	return Burbujas
end

function PO.decir(modelo: Model, quien: string, situacion: string, datos: { [string]: any }?, opciones: any?)
	local texto = Dialogos.linea(quien, situacion, datos) or situacion
	local op = opciones or {}
	op.tipo = op.tipo or Dialogos.TIPO[situacion] or "dialogo"
	local B = burbujas()
	local cabeza = modelo:FindFirstChild("cabeza", true)
	if B and cabeza then B.decir(cabeza, texto, op) end
	return texto
end

-- (Mixing Line, 28/11/2026) quita el bocadillo que tenga (al empezar la pieza)
function PO.callar(modelo: Model)
	local B = burbujas()
	local cabeza = modelo:FindFirstChild("cabeza", true)
	if B and cabeza and B.callar then pcall(B.callar, cabeza) end
end

return PO
