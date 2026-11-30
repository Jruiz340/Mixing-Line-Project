--[[
	ResolverParque (30/11/2026; Fases 8 y 9 de la historia). Las cámaras de las
	escenas (EscenasData, paquetes de Grok) se piensan en el marco del Escenario
	(origen en su frente, +Z hacia la plaza) y con la composición del paquete.
	En el parque las zonas están en otros sitios (Lobby.ESCENARIO_HISTORIA,
	Lobby.fase7Frames: el Mirador al noreste, el Muelle en el lago de la pesca,
	el Foso y la Cámara del Eco bajo la Caverna), así que aquí cada ancla se
	calcula con SU marco real, pasado al marco del Escenario. EscenaCamara lo
	lleva al mundo con `marco` = Lobby.escenarioHistoriaFrame().

	Sale de los datos, no del mapa: con StreamingEnabled las zonas lejanas no
	están en el cliente.

	local R = require(...ResolverParque)
	local resolver, marco = R.nuevo()
	EscenaCamara.reproducir("C03", { resolver = resolver, marco = marco })
]]
local R = {}

local function v3(t)
	return Vector3.new(t[1], t[2], t[3])
end
local function t3(v)
	return { v.X, v.Y, v.Z }
end

function R.nuevo()
	local DL = script.Parent.Parent.Parent -- DancingLine
	local Lobby = require(DL:WaitForChild("Lobby"))
	local H = DL:WaitForChild("Historia")
	local L1, L2 = H:WaitForChild("Lobby1"), H:WaitForChild("Lobby2")
	local Logica1 = require(L1:WaitForChild("Lobby1Logica"))
	local Datos = require(script.Parent:WaitForChild("EscenasData"))

	local mEsc = Lobby.escenarioHistoriaFrame()
	local C = Logica1.COMPOSICION
	local c = C.teclado.centroArco
	local mTec = mEsc * CFrame.new(C.teclado.comoEscenario[1], C.teclado.comoEscenario[2], C.teclado.comoEscenario[3])
		* CFrame.Angles(0, math.rad(C.teclado.yaw), 0) * CFrame.new(-c[1], -c[2], -c[3])
	local cal = Lobby.ESCENARIO_HISTORIA.calderon
	local mCal = mEsc * CFrame.new(cal[1], cal[2], cal[3])
	local f7 = Lobby.fase7Frames()

	local zonas = {
		{ "escenario", require(L1:WaitForChild("ZonaEscenarioData")), mEsc },
		{ "teclado", require(L1:WaitForChild("ZonaTecladoData")), mTec },
		{ "calderon", require(L1:WaitForChild("CalderonData")), mCal },
		{ "mirador", require(L2:WaitForChild("ZonaMiradorData")), f7.mirador },
		{ "muelle", require(L2:WaitForChild("ZonaMuelleData")), f7.muelle },
		{ "foso", require(L2:WaitForChild("ZonaFosoData")), f7.foso },
		{ "eco", require(L2:WaitForChild("ZonaCamaraEcoData")), f7.eco },
	}
	local inv = mEsc:Inverse()
	local porZona, porNombre = {}, {}
	for _, z in ipairs(zonas) do
		local clave, data, marco = z[1], z[2], z[3]
		local rel = inv * marco -- el marco de la zona, visto desde el Escenario
		local t = {}
		for _, a in ipairs(data.anclas or {}) do
			local e = { pos = t3(rel * v3(a.pos)) }
			if a.mira then
				e.mira = t3(rel * v3(a.mira))
			end
			if a.fov then
				e.fov = a.fov
			end
			t[a.name] = e
			if not porNombre[a.name] then
				porNombre[a.name] = e
			end
		end
		porZona[clave] = t
	end

	--[[
		Los puntos propios de las escenas (EscenasData.PUNTOS, `Esc_*`) están en el
		marco del Escenario con la composición del PAQUETE: los que caen en el
		Foso o la Cámara del Eco (bajo tierra), en el Mirador o en el Muelle se
		llevan con su zona a donde está en el parque (Lobby2Logica.COMPOSICION =
		dónde la ponía el paquete). Los de la plaza se quedan como vienen.
	]]
	local C2 = require(L2:WaitForChild("Lobby2Logica")).COMPOSICION
	local function marcoPaquete(k)
		local c2 = C2[k]
		return CFrame.new(c2.pos[1], c2.pos[2], c2.pos[3]) * CFrame.Angles(0, math.rad(c2.yaw), 0)
	end
	local llevar = {
		foso = (inv * f7.foso) * marcoPaquete("foso"):Inverse(),
		mirador = (inv * f7.mirador) * marcoPaquete("mirador"):Inverse(),
		muelle = (inv * f7.muelle) * marcoPaquete("muelle"):Inverse(),
	}
	local function zonaDe(p)
		if p[2] < -5 then
			return "foso"
		end
		local v = v3(p)
		if (v - v3(C2.mirador.pos)).Magnitude < 40 then
			return "mirador"
		end
		if (v - v3(C2.muelle.pos)).Magnitude < 90 then
			return "muelle"
		end
		return nil
	end
	local propios = {}
	for n, p in pairs(Datos.PUNTOS or {}) do
		local k = zonaDe(p.pos)
		local m = k and llevar[k]
		if m then
			propios[n] = { pos = t3(m * v3(p.pos)), mira = p.mira and t3(m * v3(p.mira)) or nil, fov = p.fov }
		else
			propios[n] = { pos = p.pos, mira = p.mira, fov = p.fov }
		end
	end

	local function resolver(nombre)
		local p = propios[nombre]
		if p then
			return p
		end
		local z, n = string.match(nombre, "^(%a+):(.+)$")
		if z and n and porZona[z] and porZona[z][n] then
			return porZona[z][n]
		end
		local e = porNombre[n or nombre]
		assert(e, "[ResolverParque] ancla desconocida: " .. tostring(nombre))
		return e
	end
	return resolver, mEsc
end

return R
