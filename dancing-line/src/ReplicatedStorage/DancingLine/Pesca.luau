--[[
	Pesca (18/11/2026): LA PESCA COMO MODO DE JUEGO. El dueño: "no solo hacer
	clic, es aburrido". Las reglas puras (las usan el cliente, el servidor y
	las pruebas). Lo que pica sigue en Minigames.FISH (pesos, rareza, notas);
	aquí van el tamaño, lo difícil que es cada uno y las cuentas del juego:

	  1. LANZAR CON FUERZA: se mantiene el botón y la fuerza sube y baja; al
	     soltar, más fuerza = más lejos = más suerte con lo raro. En la franja
	     dorada (DULCE) es un lanzamiento perfecto.
	  2. ESPERAR LA PICADA: el corcho hace amagos; si se tira en un amago, el
	     pez se asusta. Cuando pica de verdad hay REACCION segundos para clavar.
	  3. PELEAR: mantener = tensar (la aguja va a "Tenso"), soltar = aflojar.
	     La zona dorada es el pez, que se mueve a su manera (dif 1..5). Con la
	     aguja en la zona sube la captura; fuera, baja. 100 % = tuyo; 0 % = se
	     escapa; demasiado rato a tope de tensión = se rompe el hilo.
	  4. TAMAÑO: cada captura tiene su talla (cm); paga más cuanto más grande
	     y el libro de peces guarda tu récord de cada especie.
]]

local Minigames = require(script.Parent:WaitForChild("Minigames"))

local Pesca = {}

Pesca.MORDIDA = { 3, 8 } -- segundos hasta que pica de verdad
Pesca.REACCION = 1.1 -- segundos para clavar cuando pica
Pesca.DULCE = { 0.76, 0.9 } -- franja de lanzamiento perfecto
Pesca.PELEA_MIN = 2 -- una pelea no puede durar menos (el servidor lo mira)
Pesca.PELEA_MAX = 60
Pesca.CAPTURA_INICIO = 0.3
Pesca.ROMPE = 1.1 -- segundos a tope de tensión y se rompe el hilo

-- Talla (cm) y dificultad de cada cosa que pica (por id de Minigames.FISH).
Pesca.ESPECIE = {
	plateado = { talla = { 8, 16 }, dif = 1 },
	carpa = { talla = { 20, 48 }, dif = 2 },
	globo = { talla = { 10, 26 }, dif = 2 },
	bota = { talla = { 26, 30 }, dif = 1 },
	cangrejo = { talla = { 8, 20 }, dif = 2 },
	pulpo = { talla = { 30, 75 }, dif = 3 },
	dorado = { talla = { 15, 32 }, dif = 4 },
	tesoro = { talla = { 40, 42 }, dif = 3 },
	trucha = { talla = { 25, 58 }, dif = 2 },
	perca = { talla = { 15, 38 }, dif = 2 },
	anguila = { talla = { 40, 95 }, dif = 4 },
	koi = { talla = { 35, 72 }, dif = 3 },
	lucio = { talla = { 50, 115 }, dif = 4 },
	esturion = { talla = { 90, 190 }, dif = 5 },
	pececito = { talla = { 10, 12 }, dif = 5 },
	titulo = { talla = { 60, 60 }, dif = 5 },
}

function Pesca.especie(id)
	return Pesca.ESPECIE[id] or { talla = { 10, 30 }, dif = 2 }
end

--[[
	EL PEZ DEL DÍA: cada día (Daily.day) uno de los peces de verdad paga el
	DOBLE. Lo mismo para todos los jugadores ese día.
]]
function Pesca.pezDelDia(dia)
	local lista = {}
	for _, f in ipairs(Minigames.FISH) do
		if not f.skin and not f.title and (f.notas or 0) > 0 and f.id ~= "tesoro" then
			table.insert(lista, f.id)
		end
	end
	return lista[(math.floor(dia) * 7) % #lista + 1]
end

--[[
	DE NOCHE pican más los nocturnos: cuando la cúpula tiene un cielo de
	noche (noche, aurora, cosmos), su peso se multiplica.
]]
Pesca.NOCTURNOS = { anguila = true, lucio = true, esturion = true, koi = true }
Pesca.NOCHE_X = 2.5
Pesca.CIELOS_NOCHE = { noche = true, aurora = true, cosmos = true }

function Pesca.elegir(r, suerte, deNoche)
	local pesos = Minigames.fishWeights(suerte)
	local total = 0
	for i, f in ipairs(Minigames.FISH) do
		if deNoche and Pesca.NOCTURNOS[f.id] then
			pesos[i] *= Pesca.NOCHE_X
		end
		total += pesos[i]
	end
	local x = math.clamp(r, 0, 0.999999) * total
	for i, w in ipairs(pesos) do
		if x < w then
			return Minigames.FISH[i]
		end
		x -= w
	end
	return Minigames.FISH[#Minigames.FISH]
end

-- LA RACHA: cada captura seguida (sin que se escape ninguno) suma un 10 %
-- a las notas, hasta +50 %.
Pesca.RACHA_MAX = 5
function Pesca.multRacha(racha)
	return 1 + 0.1 * math.clamp(racha or 0, 0, Pesca.RACHA_MAX)
end

-- La suerte que da la fuerza del lanzamiento (se multiplica por la del
-- potenciador): flojo 1, a tope 1,6, perfecto 1,9.
function Pesca.suerteLanzar(fuerza)
	fuerza = math.clamp(tonumber(fuerza) or 0, 0, 1)
	if fuerza >= Pesca.DULCE[1] and fuerza <= Pesca.DULCE[2] then
		return 1.9
	end
	return 1 + 0.6 * fuerza * fuerza
end

-- La talla con un número r de [0, 1): lo grande es más raro.
function Pesca.talla(id, r)
	local t = Pesca.especie(id).talla
	local f = math.clamp(r, 0, 1) ^ 1.6
	return math.floor((t[1] + (t[2] - t[1]) * f) * 10 + 0.5) / 10
end

-- Las notas por tamaño: de x0,8 (la más chica) a x1,3 (la más grande).
function Pesca.notas(base, id, talla)
	local t = Pesca.especie(id).talla
	local f = t[2] > t[1] and (talla - t[1]) / (t[2] - t[1]) or 0.5
	return math.floor((base or 0) * (0.8 + 0.5 * math.clamp(f, 0, 1)) + 0.5)
end

-- El registro (_fishing) con los récords de talla: { count, caught, best }.
function Pesca.registro(raw)
	local rec = Minigames.fishRecord(raw)
	rec.best = {}
	if typeof(raw) == "table" and typeof(raw.best) == "table" then
		for id, v in pairs(raw.best) do
			if typeof(id) == "string" and typeof(v) == "number" and v == v then
				rec.best[id] = v
			end
		end
	end
	return rec
end

-- Apunta una captura. Devuelve si es récord de su especie.
function Pesca.apuntar(rec, id, talla)
	rec.count += 1
	rec.caught[id] = (rec.caught[id] or 0) + 1
	local antes = rec.best[id]
	if not antes or talla > antes then
		rec.best[id] = talla
		return antes ~= nil -- el primero no es "récord", es nuevo
	end
	return false
end

-- ¿A tiempo para clavar? (con un poco de gracia por la red)
function Pesca.clavarATiempo(lanzado, mordida, ahora)
	return ahora >= lanzado + mordida - 0.35 and ahora <= lanzado + mordida + Pesca.REACCION + 0.6
end

-- ¿La pelea duró algo creíble?
function Pesca.peleaCreible(enganchado, ahora)
	local d = ahora - enganchado
	return d >= Pesca.PELEA_MIN and d <= Pesca.PELEA_MAX
end

--[[
	LA PELEA, paso a paso (la usa el cliente; la prueba la mira entera).
	estado = { aguja, vel, zona, zonaVel, captura, tope, t, fin, rng }
	`aprieta` = si se mantiene el botón. `dif` 1..5.
]]
function Pesca.pelea(dif, semilla)
	return {
		dif = math.clamp(dif or 2, 1, 5),
		aguja = 0.3,
		vel = 0,
		zona = 0.5,
		zonaVel = 0,
		destino = 0.5,
		captura = Pesca.CAPTURA_INICIO,
		tope = 0,
		t = 0,
		fin = nil,
		rng = Random.new(semilla or 1),
	}
end

function Pesca.anchoZona(dif)
	return 0.32 - 0.035 * (math.clamp(dif, 1, 5) - 1)
end

function Pesca.paso(e, dt, aprieta)
	if e.fin then
		return e
	end
	e.t += dt
	-- la aguja: tensar sube, aflojar baja (con inercia)
	local acel = aprieta and 2.4 or -2
	e.vel = math.clamp(e.vel + acel * dt, -1.2, 1.2) * (1 - 0.9 * dt)
	e.aguja += e.vel * dt
	if e.aguja <= 0 then
		e.aguja, e.vel = 0, math.max(e.vel, 0)
	elseif e.aguja >= 1 then
		e.aguja, e.vel = 1, math.min(e.vel, 0)
	end
	-- el pez: busca un sitio y de vez en cuando da un tirón
	local d = e.dif
	local ancho = Pesca.anchoZona(d)
	local rapidez = 0.13 + 0.05 * d
	if math.abs(e.destino - e.zona) < 0.03 or e.rng:NextNumber() < (0.2 + 0.12 * d) * dt then
		e.destino = e.rng:NextNumber(ancho / 2, 1 - ancho / 2)
	end
	local hacia = math.sign(e.destino - e.zona)
	e.zonaVel = e.zonaVel + (hacia * rapidez - e.zonaVel) * math.min(1, 3 * dt)
	e.zona = math.clamp(e.zona + e.zonaVel * dt, ancho / 2, 1 - ancho / 2)
	-- la captura
	local dentro = math.abs(e.aguja - e.zona) <= ancho / 2
	if dentro then
		e.captura += 0.32 * dt
	else
		e.captura -= (0.15 + 0.02 * d) * dt
	end
	-- a tope de tensión mucho rato: se rompe el hilo
	if e.aguja >= 0.97 then
		e.tope += dt
	else
		e.tope = math.max(0, e.tope - dt * 2)
	end
	if e.captura >= 1 then
		e.captura, e.fin = 1, "ok"
	elseif e.captura <= 0 then
		e.captura, e.fin = 0, "escapa"
	elseif e.tope >= Pesca.ROMPE then
		e.fin = "rompe"
	end
	return e, dentro
end

return Pesca
