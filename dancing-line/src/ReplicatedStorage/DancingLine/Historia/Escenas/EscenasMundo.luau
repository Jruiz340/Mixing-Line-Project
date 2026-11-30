--!strict
-- EscenasMundo (ModuleScript) · Mixing Line · Fase 8 · resolución de anclas en el marco de MUNDO (el del Escenario: origen, +Z hacia la plaza).
-- Puro (sin APIs de Roblox, números en vez de Vector3). Une: anclas de las zonas del Lobby 1 y 2 (en su composición) + anclas propias `Esc_*` (EscenasData.PUNTOS).
--   local Mundo = require(...EscenasMundo)
--   local resolver = Mundo.nuevo({ escenario = ZonaEscenarioData, teclado = ZonaTecladoData, calderon = CalderonData, mirador = ZonaMiradorData }, EscenasData)
--   resolver("escenario:Camara_PG_Escenario") --> { pos = {x,y,z}, mira = {x,y,z}?, fov = number? }
-- En el juego, con el lobby ya construido, usar Mundo.desdeLobby(buscar) donde buscar(nombre) devuelve el Attachment (CL.ancla de ConstruirLobby1/2).
local Mundo = {}

Mundo.ORDEN = { "escenario", "teclado", "calderon", "mirador", "muelle", "foso", "eco" }
-- misma composición que Lobby1Logica.COMPOSICION y Lobby2Logica.COMPOSICION (el teclado: giro 180° alrededor del centro del arco, que cae en z = 0)
Mundo.COMPOSICION = ({
	escenario = { pos = { 0, 0, 0 }, yaw = 0 },
	teclado = { pos = { 0, 0, 60 }, yaw = 180 },
	calderon = { pos = { 0, 42, -85 }, yaw = 0 },
	mirador = { pos = { 150, 35.6, 40 }, yaw = 50.2 },
	muelle = { pos = { -170, 0, 70 }, yaw = 90 },
	foso = { pos = { -11, -14.16, -54.9 }, yaw = 0 },
	eco = { pos = { -11, -14.16, -96.2 }, yaw = 0 }, -- foso + camaraEco.enFoso (0, 0, -41.3)
} :: any) :: { [string]: { pos: { number }, yaw: number } }

export type Ancla = { pos: { number }, mira: { number }?, fov: number? }

-- giro de yaw grados alrededor de +Y (igual que CFrame.Angles(0, yaw, 0))
function Mundo.giroY(v: { number }, yaw: number): { number }
	local c, s = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
	return { v[1] * c + v[3] * s, v[2], -v[1] * s + v[3] * c }
end

function Mundo.aMundo(zona: string, p: { number }): { number }
	local k = Mundo.COMPOSICION[zona]
	local q = Mundo.giroY(p, k.yaw)
	return { q[1] + k.pos[1], q[2] + k.pos[2], q[3] + k.pos[3] }
end

-- zonas = { [clave] = módulo Data con .anclas = { {name, pos, mira?, fov?} } }; extras = EscenasData (PUNTOS); opciones.marco = { pos, yaw } si el lobby se construyó con otro marco
function Mundo.nuevo(zonas: { [string]: any }, extras: any?, opciones: any?): (string) -> Ancla
	local marco = opciones and opciones.marco
	local function aM(p: { number }): { number }
		if not marco then return p end
		local q = Mundo.giroY(p, marco.yaw or 0)
		return { q[1] + marco.pos[1], q[2] + marco.pos[2], q[3] + marco.pos[3] }
	end
	local porZona: { [string]: { [string]: Ancla } } = {}
	for _, z in Mundo.ORDEN do
		local data = zonas[z]
		if data then
			local t = {}
			for _, a in data.anclas do
				local e: Ancla = { pos = aM(Mundo.aMundo(z, a.pos)) }
				if a.mira then e.mira = aM(Mundo.aMundo(z, a.mira)) end
				if a.fov then e.fov = a.fov end
				t[a.name] = e
			end
			porZona[z] = t
		end
	end
	local propios: { [string]: Ancla } = {}
	if extras and extras.PUNTOS then
		for n, a in extras.PUNTOS do propios[n] = { pos = aM(a.pos), mira = if a.mira then aM(a.mira) else nil, fov = a.fov } end
	end
	return function(nombre: string): Ancla
		local p = propios[nombre]
		if p then return p end
		local z, n = string.match(nombre, "^(%a+):(.+)$")
		if z and n then
			local t = porZona[z]
			local a = t and t[n]
			assert(a, "[EscenasMundo] ancla desconocida: " .. nombre)
			return a
		end
		for _, zz in Mundo.ORDEN do
			local t = porZona[zz]
			if t and t[nombre] then return t[nombre] end
		end
		error("[EscenasMundo] ancla desconocida: " .. nombre)
	end
end

-- Con el lobby construido: buscar(nombre, zona?) -> Attachment? (zona = 'escenario'|'teclado'|… si el nombre iba como 'zona:Nombre'; p. ej. function(n) return CL1.ancla(lobby1, n) or CL2.ancla(lobby2, n) end). Los Esc_* siguen saliendo de EscenasData.PUNTOS
-- (o de `propios`, una tabla nombre -> Attachment/BasePart con el objeto real del lobby para sustituir una propuesta).
function Mundo.desdeLobby(buscar: (string, string?) -> any?, extras: any?, propios: { [string]: any }?): (string) -> Ancla
	local function deAtt(at: any): Ancla
		local wp, look = at.WorldPosition, at.WorldCFrame.LookVector
		local a: Ancla = { pos = { wp.X, wp.Y, wp.Z }, mira = { wp.X + look.X * 100, wp.Y + look.Y * 100, wp.Z + look.Z * 100 } }
		local f = at:GetAttribute("FOV")
		if f then a.fov = f end
		return a
	end
	return function(nombre: string): Ancla
		if propios and propios[nombre] then return deAtt(propios[nombre]) end
		if extras and extras.PUNTOS and extras.PUNTOS[nombre] then
			local a = extras.PUNTOS[nombre]
			return { pos = a.pos, mira = a.mira }
		end
		local z, n = string.match(nombre, "^(%a+):(.+)$")
		local at = buscar(n or nombre, z)
		assert(at, "[EscenasMundo] ancla desconocida: " .. nombre)
		return deAtt(at)
	end
end

return Mundo
