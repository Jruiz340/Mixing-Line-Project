--[[
	TorreArriba (18/11/2026): LA TORRE DEL RITMO SIGUE SUBIENDO. El dueño:
	"ábrele una escotilla a la cúpula para que la torre pueda seguir subiendo
	naturalmente, hazla súper alta y cada vez más difícil, con mecánicas de
	parkour de Roblox; dependiendo de cuánto suba, más notas".

	La base de siempre (Lobby.PARKOUR_STEPS, hasta el disco de 77) sigue igual;
	desde ahí, NUEVE TRAMOS en espiral alrededor de la columna, cada uno con
	una mecánica clásica de los obbies de Roblox y más difícil que el de antes:
	  1 La escotilla      escalera de rejilla (truss) y postes; cruza la cúpula
	  2 La cuerda floja   pasarelas finísimas
	  3 Las que caen      plataformas que se hunden al pisarlas
	  4 Las barras        barras que giran: si te tocan, vuelves al puesto
	  5 Los trampolines   saltos que te lanzan hacia arriba
	  6 Los rodeos        rodear una pared colgado del borde (wraparound)
	  7 Las cintas        cintas que te empujan hacia atrás
	  8 La lava           pisa lo seguro: la lava te devuelve al puesto
	  9 La cumbre         todo junto, más pequeño
	Al final de cada tramo, un PUESTO (checkpoint): guarda dónde vuelves y da
	notas por subir. El 1 es el disco de siempre (77) y el 10, la CUMBRE.

	Aquí solo hay datos y cuentas (se prueban en Lune); Lobby construye y el
	cliente (TorreParkour) mueve lo que se mueve.
]]

local T = {}

T.BASE_Y = 77 -- el disco de siempre (Lobby.PARKOUR.top)
T.BASE_ANG = 810 -- el último escalón de la base está en 770

-- tipo, pasos, subida por paso, giro por paso (grados), radio, tamaño
T.TRAMOS = {
	{ id = "escotilla", nombre = "La escotilla", tipo = "poste", pasos = 11, dy = 3.6, dAng = 36, r = 15, tam = 3 },
	{ id = "cuerda", nombre = "La cuerda floja", tipo = "cuerda", pasos = 8, dy = 3.4, dAng = 52, r = 15, tam = 0.9 },
	{ id = "caen", nombre = "Las que caen", tipo = "cae", pasos = 10, dy = 3.6, dAng = 38, r = 15, tam = 4 },
	{ id = "barras", nombre = "Las barras", tipo = "barra", pasos = 9, dy = 3.6, dAng = 40, r = 15, tam = 5 },
	{ id = "trampolines", nombre = "Los trampolines", tipo = "trampolin", pasos = 5, dy = 10, dAng = 50, r = 15, tam = 4 },
	{ id = "rodeos", nombre = "Los rodeos", tipo = "rodeo", pasos = 8, dy = 3, dAng = 38, r = 15, tam = 2.6 },
	{ id = "cintas", nombre = "Las cintas", tipo = "cinta", pasos = 7, dy = 3.4, dAng = 48, r = 15, tam = 3 },
	{ id = "lava", nombre = "La lava", tipo = "lava", pasos = 10, dy = 3.6, dAng = 38, r = 15, tam = 5 },
	{ id = "cumbre", nombre = "La cumbre", tipo = "mezcla", pasos = 12, dy = 3.7, dAng = 36, r = 15, tam = 2.6 },
}
T.MEZCLA = { "poste", "cae", "barra", "cuerda", "lava" }
T.REJILLA = 16 -- lo que sube la escalera del primer paso
T.SALTO = 74 -- velocidad hacia arriba de un trampolín (sube ~14 studs)
T.CINTA = 11 -- studs por segundo hacia atrás

-- mitad del ancho de cada tipo (para las cuentas de los saltos)
function T.mitad(paso)
	local t = paso.tipo
	if t == "puesto" then
		return 3.5
	elseif t == "cuerda" then
		return 5.5 -- la pasarela es larga (11), va de lado
	elseif t == "cinta" then
		return 5
	elseif t == "rejilla" then
		return 1
	end
	return (paso.tam or 4) / 2
end

local cache = nil
-- Todos los pasos de arriba y los puestos: { pasos, puestos, cumbre }.
-- paso = { tipo, ang, y, r, tam, tramo, i }; puesto = { n, nombre, ang, y, r }
function T.pasos()
	if cache then
		return cache
	end
	local pasos, puestos = {}, {}
	local ang, y = T.BASE_ANG, T.BASE_Y
	table.insert(puestos, { n = 1, nombre = "El disco", ang = 0, y = T.BASE_Y + 1, r = 0 })
	for t, tr in ipairs(T.TRAMOS) do
		for i = 1, tr.pasos do
			local tipo = tr.tipo
			local tam = tr.tam
			if tipo == "mezcla" then
				tipo = T.MEZCLA[(i - 1) % #T.MEZCLA + 1]
				tam = ({ poste = 2.4, cae = 3, barra = 3.6, cuerda = 0.7, lava = 3.8 })[tipo]
			end
			if t == 1 and i == 1 then
				-- la primera: una escalera de rejilla desde el disco, pegada a él
				tipo = "rejilla"
				y += T.REJILLA
				table.insert(pasos, { tipo = tipo, ang = ang, y = y, r = 10, tam = 2, tramo = t, i = i })
			else
				ang += tr.dAng
				-- al primer trampolín se llega saltando normal; desde él, a lo alto
				y += (tipo == "trampolin" and i == 1) and 3.4 or tr.dy
				table.insert(pasos, { tipo = tipo, ang = ang, y = y, r = tr.r, tam = tam, tramo = t, i = i })
			end
		end
		ang += 40
		y += 3.4
		table.insert(pasos, { tipo = "puesto", ang = ang, y = y, r = 15, tam = 7, tramo = t, n = t + 1 })
		table.insert(puestos, { n = t + 1, nombre = tr.nombre, ang = ang, y = y, r = 15 })
	end
	cache = { pasos = pasos, puestos = puestos, cumbre = puestos[#puestos].y }
	return cache
end

-- Posición de un paso en el marco de la torre (x a la derecha, z hacia la plaza).
function T.local_(ang, y, r)
	local a = math.rad(ang)
	return Vector3.new(math.sin(a) * r, y, math.cos(a) * r)
end

----------------------------------------------------------------------
-- LAS NOTAS POR SUBIR (las juzga el servidor)
----------------------------------------------------------------------

T.CUMBRE_PRIMERA = 500 -- la primera cumbre de tu vida
T.MIN_SEGUNDOS = 4 -- entre puesto y puesto (nadie sube un tramo en menos)

-- lo que da llegar al puesto n: la primera vez en tu vida, y la primera de hoy
function T.premio(n, primeraVida, primeraHoy)
	if primeraVida then
		return 20 + 14 * n + (n == #T.TRAMOS + 1 and T.CUMBRE_PRIMERA or 0)
	elseif primeraHoy then
		return 4 + 3 * n
	end
	return 0
end

-- El registro (_parkour): { last, count, best, dia, hoy = { [n] = true } }
-- (last y count son los de siempre: count = cumbres, para el título).
function T.registro(raw)
	raw = typeof(raw) == "table" and raw or {}
	local r = {
		last = typeof(raw.last) == "number" and raw.last or 0,
		count = typeof(raw.count) == "number" and raw.count or 0,
		best = typeof(raw.best) == "number" and raw.best or 0,
		dia = typeof(raw.dia) == "number" and raw.dia or -1,
		hoy = {},
	}
	if typeof(raw.hoy) == "table" then
		for k, v in pairs(raw.hoy) do
			if v == true then
				r.hoy[tonumber(k) or k] = true
			end
		end
	end
	-- (los que subieron a la cima vieja ya tenían el 1)
	if r.count > 0 and r.best < 1 then
		r.best = 1
	end
	return r
end

-- Llegar al puesto n el día `dia`, a la hora `ahora`. Devuelve el registro
-- nuevo, las notas y { vida = primera vez en tu vida, hoy = primera de hoy }.
function T.llegar(raw, n, dia, ahora)
	local r = T.registro(raw)
	if r.dia ~= dia then
		r.dia = dia
		r.hoy = {}
	end
	local vida = n > r.best
	local hoy = not r.hoy[n]
	local notas = T.premio(n, vida, hoy)
	r.hoy[n] = true
	if n > r.best then
		r.best = n
	end
	if n == #T.TRAMOS + 1 then
		r.count += 1
		r.last = ahora or r.last
	end
	return r, notas, { vida = vida, hoy = hoy }
end

--[[
	¿Vale este puesto en esta subida? `subida` = { n, en } (el último puesto
	de la subida y cuándo). El 1 empieza una subida; el resto, solo el
	siguiente al último y no demasiado deprisa. Volver a un puesto ya
	pasado (por caerse) no da nada pero tampoco rompe la subida.
]]
function T.valePuesto(subida, n, ahora)
	if n == 1 then
		return true, { n = 1, en = ahora }
	end
	if not subida then
		return false, nil
	end
	if n <= subida.n then
		return false, subida
	end
	if n == subida.n + 1 and ahora - subida.en >= T.MIN_SEGUNDOS then
		return true, { n = n, en = ahora }
	end
	return false, subida
end

return T
