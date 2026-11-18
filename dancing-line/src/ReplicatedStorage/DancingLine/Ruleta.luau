--[[
	Ruleta (18/11/2026): las reglas de la RULETA DEL RITMO (paquete v5 de
	Grok, premios aprobados por el dueño el 18/11/2026). Las usa el servidor
	(decide el premio) y el cliente (dibuja la rueda). Nada de gemas ni de
	anuncios: todo son cosas que ya existen en el juego.

	- Un giro gratis al día (el día de Daily.day, en UTC).
	- Ocho premios en el orden de la rueda (el 1 arriba, en sentido horario):
	  notas, corazones, x2 de notas y el cofre grande (1.000 notas o un
	  diseño que no tengas).
	- PREMIO SEGURO: si en SEGURO giros no ha salido el cofre, el siguiente
	  lo es (lo dice la barra de la pantalla).
]]

local Ruleta = {}

Ruleta.PREMIOS = {
	{ id = "notas50", tipo = "notas", n = 50, peso = 24, icono = "notas_100", texto = "50", nombre = "50 notas" },
	{ id = "corazon1", tipo = "corazones", n = 1, peso = 14, icono = "vida", texto = "+1", nombre = "1 corazón" },
	{ id = "notas150", tipo = "notas", n = 150, peso = 14, icono = "notas_100", texto = "150", nombre = "150 notas" },
	{ id = "x2", tipo = "x2", segundos = 15 * 60, peso = 7, icono = "x2", texto = "15 MIN", nombre = "Notas x2 durante 15 min" },
	{ id = "notas25", tipo = "notas", n = 25, peso = 26, icono = "notas_100", texto = "25", nombre = "25 notas" },
	{ id = "corazon2", tipo = "corazones", n = 2, peso = 6, icono = "vida", texto = "+2", nombre = "2 corazones" },
	{ id = "notas300", tipo = "notas", n = 300, peso = 6, icono = "notas_250", texto = "300", nombre = "300 notas" },
	{ id = "cofre", tipo = "cofre", n = 1000, peso = 3, icono = "cofre", texto = "COFRE", nombre = "Cofre grande" },
}
Ruleta.COFRE = 8
Ruleta.SEGURO = 10
-- El diseño del cofre: uno que se compre con notas, de precio parecido a
-- las 1.000 notas, que no sea de logro, de Robux ni de un guardián.
Ruleta.DISENO_MIN, Ruleta.DISENO_MAX = 300, 1500

--[[
	(18/11/2026) GIROS CON NOTAS (el dueño: "la ruleta también se puede
	jugar con notas"). Cuando ya usaste el gratis del día, cada giro más
	cuesta PRECIO notas, hasta PAGADOS_DIA al día. Un giro vale de media
	≈ 160 notas (con el cofre y el premio seguro), así que pagar 250 es un
	gasto de notas (sumidero), no una fábrica; y el tope diario evita que
	se juegue sin parar. Los giros pagados también cuentan para el premio
	seguro.
]]
Ruleta.PRECIO = 250
Ruleta.PAGADOS_DIA = 5

-- Lo que se guarda: { last = día del último giro, spins = giros, seguro = giros sin cofre,
-- pagadosDia = día de los pagados, pagados = cuántos ese día }
function Ruleta.record(raw)
	local r = { last = -1, spins = 0, seguro = 0, pagadosDia = -1, pagados = 0 }
	if typeof(raw) == "table" then
		if typeof(raw.pagadosDia) == "number" and typeof(raw.pagados) == "number" and raw.pagados == raw.pagados then
			r.pagadosDia = math.floor(raw.pagadosDia)
			r.pagados = math.clamp(math.floor(raw.pagados), 0, Ruleta.PAGADOS_DIA)
		end
		if typeof(raw.last) == "number" then
			r.last = math.floor(raw.last)
		end
		if typeof(raw.spins) == "number" and raw.spins == raw.spins then
			r.spins = math.max(0, math.floor(raw.spins))
		end
		if typeof(raw.seguro) == "number" and raw.seguro == raw.seguro then
			r.seguro = math.clamp(math.floor(raw.seguro), 0, Ruleta.SEGURO - 1)
		end
	end
	return r
end

function Ruleta.puede(rec, today)
	return rec.last ~= today
end

-- Segundos hasta el siguiente giro gratis (0 si ya hay uno).
function Ruleta.falta(rec, now)
	local today = math.floor(now / 86400)
	if rec.last ~= today then
		return 0
	end
	return (today + 1) * 86400 - now
end

-- El premio para un número r de [0, 1): por pesos.
function Ruleta.porPeso(r)
	local total = 0
	for _, p in ipairs(Ruleta.PREMIOS) do
		total += p.peso
	end
	local x = math.clamp(r, 0, 0.999999) * total
	for i, p in ipairs(Ruleta.PREMIOS) do
		x -= p.peso
		if x < 0 then
			return i
		end
	end
	return 1
end

--[[
	Girar el día `today` con un número r de [0, 1). Devuelve el registro
	nuevo y el segmento (1..8), o nil y "ya" si hoy ya giró.
]]
function Ruleta.girar(rec, today, r)
	if not Ruleta.puede(rec, today) then
		return nil, "ya"
	end
	local out = table.clone(rec)
	out.last = today
	out.spins += 1
	local k
	if rec.seguro >= Ruleta.SEGURO - 1 then
		k = Ruleta.COFRE
	else
		k = Ruleta.porPeso(r)
	end
	out.seguro = (k == Ruleta.COFRE) and 0 or rec.seguro + 1
	return out, k
end

-- Cuántos giros con notas quedan hoy (0 si aún tiene el gratis: primero el gratis).
function Ruleta.pagablesHoy(rec, today)
	if Ruleta.puede(rec, today) then
		return 0
	end
	local usados = rec.pagadosDia == today and rec.pagados or 0
	return math.max(0, Ruleta.PAGADOS_DIA - usados)
end

--[[
	Un giro pagado con notas. Devuelve (registro, segmento, notas que
	quedan) o (nil, por qué): "gratis" (aún tiene el gratis), "tope" o
	"notas".
]]
function Ruleta.girarPagado(rec, today, r, notas)
	if Ruleta.puede(rec, today) then
		return nil, "gratis"
	end
	if Ruleta.pagablesHoy(rec, today) <= 0 then
		return nil, "tope"
	end
	if (notas or 0) < Ruleta.PRECIO then
		return nil, "notas"
	end
	local out = table.clone(rec)
	out.spins += 1
	out.pagadosDia = today
	out.pagados = (rec.pagadosDia == today and rec.pagados or 0) + 1
	local k
	if rec.seguro >= Ruleta.SEGURO - 1 then
		k = Ruleta.COFRE
	else
		k = Ruleta.porPeso(r)
	end
	out.seguro = (k == Ruleta.COFRE) and 0 or rec.seguro + 1
	return out, k, notas - Ruleta.PRECIO
end

--[[
	Los diseños que puede dar el cofre: `lista` (Skins.LIST), `tiene(skin)`
	dice si ya es suyo y `bloqueado(skin)` si es de un guardián sin liberar.
]]
function Ruleta.disenos(lista, tiene, bloqueado)
	local out = {}
	for _, s in ipairs(lista) do
		if not s.retired and not s.robux and not s.unlock and typeof(s.price) == "number"
			and s.price >= Ruleta.DISENO_MIN and s.price <= Ruleta.DISENO_MAX
			and not tiene(s) and not (bloqueado and bloqueado(s)) then
			table.insert(out, s)
		end
	end
	return out
end

return Ruleta
