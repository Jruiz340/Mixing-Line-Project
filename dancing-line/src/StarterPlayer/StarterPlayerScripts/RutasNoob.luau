--[[
	RutasNoob (22/11/2026): LOS CAMINOS DE LOS NOOBS.

	El dueño: "hay partes donde los noobs se quedan trabados caminando sobre
	las vallas, no llegan a su punto... tienen que tener bien sus rutas
	marcadas, que nunca se traben y que sea natural".

	Antes iban en línea recta a su destino (solo el destino estaba libre).
	Ahora buscan el camino con A* en una rejilla de 2 studs (la misma del
	mapa de obstáculos, Lobby.mapaObstaculos: vallas, casas, puestos, rocas,
	troncos...), sin cortar esquinas, y lo ALISAN (se saltan los puntos
	intermedios cuando la recta entre dos está libre): andan en tramos
	rectos y giran en las esquinas, como una persona.

	RutasNoob.buscar(desde, hasta, libre, max) -> { puntos } o nil
	  libre(p): si se puede pisar p (lo da LobbyFauna: mapa + lagunas +
	  sitios + su zona). max: cuántas casillas mirar como mucho.
]]
local R = {}

local CEL = 2
R.CEL = CEL

local function clave(i, j)
	return (i + 32768) * 65536 + (j + 32768)
end

-- la montaña binaria (el abierto de A*)
local function meter(h, n, f)
	table.insert(h, { n, f })
	local i = #h
	while i > 1 do
		local p = i // 2
		if h[p][2] <= h[i][2] then
			break
		end
		h[p], h[i] = h[i], h[p]
		i = p
	end
end
local function sacar(h)
	local top = h[1]
	local last = table.remove(h)
	if #h > 0 then
		h[1] = last
		local i = 1
		while true do
			local l, r, m = i * 2, i * 2 + 1, i
			if l <= #h and h[l][2] < h[m][2] then
				m = l
			end
			if r <= #h and h[r][2] < h[m][2] then
				m = r
			end
			if m == i then
				break
			end
			h[m], h[i] = h[i], h[m]
			i = m
		end
	end
	return top
end

-- si la recta de a a b está libre (mirando cada medio stud)
function R.recta(a, b, libre)
	local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	local n = math.ceil(d.Magnitude / 0.5)
	for k = 1, n - 1 do
		if not libre(a + d * (k / n)) then
			return false
		end
	end
	return true
end

local VEC = {
	{ 1, 0, 1 }, { -1, 0, 1 }, { 0, 1, 1 }, { 0, -1, 1 },
	{ 1, 1, 1.4142 }, { 1, -1, 1.4142 }, { -1, 1, 1.4142 }, { -1, -1, 1.4142 },
}

function R.buscar(desde, hasta, libre, max)
	max = max or 5000
	local y = desde.Y
	local function centro(i, j)
		return Vector3.new(i * CEL + CEL / 2, y, j * CEL + CEL / 2)
	end
	local si, sj = math.floor(desde.X / CEL), math.floor(desde.Z / CEL)
	local gi, gj = math.floor(hasta.X / CEL), math.floor(hasta.Z / CEL)
	-- si el destino está tapado (junto a un yunque, un puesto...), vale la
	-- casilla libre más cercana a él
	local libreCache = {}
	local function ok(i, j)
		local k = clave(i, j)
		local v = libreCache[k]
		if v == nil then
			v = libre(centro(i, j))
			libreCache[k] = v
		end
		return v
	end
	if not ok(gi, gj) then
		local mejor, md = nil, math.huge
		for di = -3, 3 do
			for dj = -3, 3 do
				if ok(gi + di, gj + dj) then
					local d = di * di + dj * dj
					if d < md then
						mejor, md = { gi + di, gj + dj }, d
					end
				end
			end
		end
		if not mejor then
			return nil
		end
		gi, gj = mejor[1], mejor[2]
	end
	local function h(i, j)
		local dx, dz = math.abs(i - gi), math.abs(j - gj)
		return (dx + dz) + (1.4142 - 2) * math.min(dx, dz)
	end
	local abierto = {}
	local g = { [clave(si, sj)] = 0 }
	local padre = {}
	local cerrado = {}
	meter(abierto, { si, sj }, h(si, sj))
	local mirados = 0
	local fin = nil
	while #abierto > 0 do
		local top = sacar(abierto)
		local n = top[1]
		local k = clave(n[1], n[2])
		if not cerrado[k] then
			cerrado[k] = true
			if n[1] == gi and n[2] == gj then
				fin = n
				break
			end
			mirados += 1
			if mirados > max then
				break
			end
			for _, v in ipairs(VEC) do
				local i, j = n[1] + v[1], n[2] + v[2]
				local kk = clave(i, j)
				-- (la casilla de salida puede estar tapada: el noob está ahí)
				if not cerrado[kk] and ok(i, j) and (v[3] == 1 or (ok(n[1] + v[1], n[2]) and ok(n[1], n[2] + v[2]))) then
					local ng = g[k] + v[3]
					if ng < (g[kk] or math.huge) then
						g[kk] = ng
						padre[kk] = n
						meter(abierto, { i, j }, ng + h(i, j))
					end
				end
			end
		end
	end
	if not fin then
		return nil
	end
	-- deshacer
	local celdas = {}
	local n = fin
	while n do
		table.insert(celdas, 1, centro(n[1], n[2]))
		n = padre[clave(n[1], n[2])]
	end
	celdas[1] = desde
	-- el punto exacto del final, solo si se puede pisar (si no, se queda en
	-- la casilla libre más cercana: nunca fuera de su zona ni encima de algo)
	local final = Vector3.new(hasta.X, y, hasta.Z)
	if libre(final) then
		table.insert(celdas, final)
	end
	-- ALISAR: desde cada punto, avanzar mientras la recta siga libre (y
	-- dejar ahí la esquina)
	local puntos = { celdas[1] }
	local i = 1
	while i < #celdas do
		local j = i + 1
		while j < #celdas and R.recta(celdas[i], celdas[j + 1], libre) do
			j += 1
		end
		table.insert(puntos, celdas[j])
		i = j
	end
	return puntos
end

return R
