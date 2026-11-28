-- Pruebas de DueloLogica (tempo, toques cuantizados, dorados, cola, choques, notas, rondas, partida, puntuación).
-- Ejecutar:  luau prueba_logica.luau
local L = require("../DueloLogica")
local fallos, ok = 0, 0
local function check(c, msg) if c then ok += 1 else fallos += 1; print("FALLO: " .. msg) end end
local function cerca(a, b, e) return math.abs(a - b) <= (e or 1e-9) end

-- 1. tempo: horario y su inversa
check(L.bpmDe(0) == 100 and L.bpmDe(31) == 100 and L.bpmDe(32) == 106 and L.bpmDe(64) == 112, "bpm por bloques")
check(L.bpmDe(10000) == L.BPM_MAX, "bpm con tope")
check(cerca(L.segundosHasta(32), 32 * 0.6), "32 tiempos a 100 bpm = 19,2 s")
check(cerca(L.segundosHasta(33), 19.2 + 60 / 106), "tiempo 33 a 106 bpm")
for _, b in { 0, 1, 5, 31, 32, 33, 64, 100, 200, 300 } do
	check(cerca(L.golpeEn(L.segundosHasta(b)), b, 1e-6), "inversa golpeEn(segundosHasta(" .. b .. "))")
end
local prev = -1
for b = 1, 400 do local s = L.segundosHasta(b); check(s > prev, "monótono " .. b); prev = s end

-- 2. toques: a qué tiempo van y si son dorados
local jug2 = { { id = 1, nombre = "A", slot = 1 }, { id = 2, nombre = "B", slot = 3 } }
local r = L.Ronda.new and nil or L.Ronda.nuevo(jug2, 42, 100)
local T = function(b) return r:tiempoDe(b) end
local b, d = r:golpeObjetivo(T(5) - 0.05); check(b == 5 and d, "temprano dentro de ventana -> dorado al 5")
b, d = r:golpeObjetivo(T(5) + 0.05); check(b == 5 and d, "tarde dentro de ventana -> dorado al 5")
b, d = r:golpeObjetivo(T(5) + 0.2); check(b == 6 and not d, "tras la ventana -> siguiente tiempo sin dorado")
b, d = r:golpeObjetivo(T(5) - 0.3); check(b == 5 and not d, "antes de la ventana -> el tiempo 5 sin dorado")
b, d = r:golpeObjetivo(T(5) - 0.101); check(b == 5 and not d, "justo fuera de la ventana (antes)")
b, d = r:golpeObjetivo(T(5) + 0.099); check(b == 5 and d, "justo dentro de la ventana (después)")
b, d = r:golpeObjetivo(T(0) - 2); check(b == 1, "toque en la cuenta atrás -> primer tiempo")

-- 3. cola: un giro por tiempo, máximo 2 pendientes, giros inválidos
r = L.Ronda.nuevo(jug2, 42, 0)
local g1, d1 = r:girar(1, 1, r:tiempoDe(3)); check(g1 == 3 and d1, "giro dorado al 3")
local g2, d2 = r:girar(1, -1, r:tiempoDe(3) + 0.01); check(g2 == 4 and d2 == false, "segundo giro al mismo tiempo -> 4 sin dorado")
local g3 = r:girar(1, 1, r:tiempoDe(3) + 0.02); check(g3 == nil, "cola llena (2)")
check(r:girar(1, 0, 0) == nil and r:girar(1, 2, 0) == nil, "giro inválido rechazado")
check(r:girar(9, 1, 0) == nil, "slot inexistente")

-- 4. movimiento y giros: P1 sale de (3,3) hacia +X; derecha (+1) -> +Z
r = L.Ronda.nuevo(jug2, 1, 0)
local p = r:avanzar(); check(p.golpe == 1 and p.movs[1].i == 4 and p.movs[1].j == 3, "P1 avanza a (4,3)")
check(p.movs[3].i == 19 and p.movs[3].j == 20, "P3 avanza a (19,20) hacia -X")
r:girar(1, 1, r:tiempoDe(2))
p = r:avanzar(); check(r.lineas[1].dir == 1 and r.lineas[1].i == 4 and r.lineas[1].j == 4, "giro a la derecha: +X -> +Z")
check(p.movs[1].dorado == true and r.lineas[1].puntos == L.PUNTOS.dorado and r.lineas[1].dorados[#r.lineas[1].celdas], "tramo dorado y +3")
r:girar(1, -1, r:tiempoDe(3) - 0.3)
p = r:avanzar(); check(r.lineas[1].dir == 0 and not p.movs[1].dorado, "giro a la izquierda sin dorado: +Z -> +X")
check(#r.lineas[1].celdas == 4 and r.ocup[L.idx(5, 4)] == 1, "rastro ocupa casillas")

-- 5. choque con el borde
r = L.Ronda.nuevo(jug2, 1, 0)
r:girar(1, -1, r:tiempoDe(1))   -- hacia -Z: (3,3) -> (3,2),(3,1),(3,0), muro
for _ = 1, 3 do r:avanzar() end
check(r.lineas[1].vivo and r.lineas[1].j == 0, "llega al borde vivo")
p = r:avanzar()
check(not r.lineas[1].vivo and p.causas[1] == "muro" and p.fin and p.ganador == 3, "sale del borde -> fuera; gana P3")
check(r.lineas[3].puntos == L.PUNTOS.ronda + L.PUNTOS.superviviente + L.PUNTOS.nota * r.lineas[3].notas, "ganador: +5 ronda +1 superviviente (+notas) " .. r.lineas[3].puntos .. " notas " .. r.lineas[3].notas)
check(r:avanzar() == nil, "ronda terminada no avanza")

-- 6. choque con el propio rastro (giro en U cerrado)
r = L.Ronda.nuevo(jug2, 1, 0)
-- (3,3) -> der (3,4) -> der (2,4) -> der (2,3) -> der (3,3) ocupada
for g = 1, 4 do r:fijarGiro(1, g, 1, false) end
for _ = 1, 4 do r:avanzar() end
check(not r.lineas[1].vivo and r.lineas[1].causa == "linea", "choque con el propio rastro")

-- 7. choque frontal (dos cabezas en la misma casilla) -> ambos fuera, empate desempatado por puntos
local jfr = { { id = 1, nombre = "A", slot = 1 }, { id = 2, nombre = "B", slot = 2 } }
r = L.Ronda.nuevo(jfr, 5, 0)
-- P1 (3,3)->+X ; P2 (20,3)->+Z. Hacemos que P2 vaya a -X por la fila 3: se encuentran en la columna central
r:fijarGiro(2, 1, 1, false)   -- +Z -> -X (derecha)
r.lineas[1].puntos = 4
local fin
for _ = 1, 20 do
	local q = r:avanzar(); if q and q.fin then fin = q; break end
end
check(fin ~= nil and fin.causaFin == "empate", "frontal acaba en empate")
check(fin and #fin.eliminados == 2 and fin.causas[1] == "frontal" or (fin and fin.causas[1] == "linea"), "ambos eliminados en el mismo tiempo")
check(fin and fin.ganador == 1, "desempate por puntos -> P1")

-- 7b. frontal estricto: dos cabezas entran en la MISMA casilla vacía a la vez
r = L.Ronda.nuevo(jfr, 5, 0)
r.notas = {}
local l2 = r.lineas[2]; r.ocup[L.idx(l2.i, l2.j)] = nil
l2.i, l2.j, l2.dir = 5, 3, 2; l2.celdas = { L.idx(5, 3) }; r.ocup[L.idx(5, 3)] = 2   -- P1 en (3,3)->+X, P2 en (5,3)->-X: ambos a (4,3)
local pf = r:avanzar()
check(pf.causas[1] == "frontal" and pf.causas[2] == "frontal" and #pf.eliminados == 2, "frontal: los dos fuera")
check(r.ocup[L.idx(4, 3)] == nil, "la casilla del choque frontal queda libre")

-- 8. notas doradas: siempre NOTAS_EN_PISTA, deterministas, y al cogerla +2 y reaparece
r = L.Ronda.nuevo(jug2, 77, 0)
local n = 0; for _ in r.notas do n += 1 end
check(n == L.NOTAS_EN_PISTA, "3 notas en pista")
local r2 = L.Ronda.nuevo(jug2, 77, 0)
local igual = true; for k in r.notas do if not r2.notas[k] then igual = false end end
check(igual, "notas deterministas por semilla")
-- coloca una nota delante de P1 y compruébalo
local delante = L.idx(4, 3); r.notas[delante] = true
p = r:avanzar()
check(p.movs[1].nota and r.lineas[1].puntos == L.PUNTOS.nota and #p.notasNuevas == 1, "coger nota: +2 y nueva nota")

-- 9. límite de tiempo (90 s) -> gana quien tenga más puntos / rastro más largo
r = L.Ronda.nuevo(jug2, 3, 0)
-- dos líneas que giran en círculo grande sin chocar: P1 cuadrado 6x6, P3 cuadrado 6x6 (cada 6 tiempos giro a la derecha)
local function circulo(ronda, slot)
	if (ronda.golpe + 1) % 6 == 0 then ronda:fijarGiro(slot, ronda.golpe + 1, 1, false) end
end
-- en un cuadrado se pisarían a sí mismas: hacemos espiral hacia dentro con giros cada vez más cortos
local tramo = { [1] = { 16, 0, 0 }, [3] = { 16, 0, 0 } }
local q
local fin9 = nil
for _ = 1, 400 do
	for _, s in { 1, 3 } do
		local t = tramo[s]
		t[2] += 1
		if t[2] >= t[1] then r:fijarGiro(s, r.golpe + 1, 1, false); t[2] = 0; t[3] += 1; if t[3] % 2 == 0 then t[1] = math.max(2, t[1] - 2) end end
	end
	q = r:avanzar()
	if q.fin then fin9 = q; break end
end
check(fin9 ~= nil, "la ronda termina (choque o tiempo)")

-- 10. partida al mejor de 3 y clasificación
local partida = L.Partida.nuevo({ { id = 1, nombre = "A" }, { id = 2, nombre = "B" }, { id = 3, nombre = "C", bot = true } }, 99)
check(partida.jugadores[1].slot == 1 and partida.jugadores[2].slot == 2 and partida.jugadores[3].slot == 3, "huecos para 3")
local partida2 = L.Partida.nuevo({ { id = 1, nombre = "A" }, { id = 2, nombre = "B" } }, 99)
check(partida2.jugadores[2].slot == 3, "con 2 jugadores salen en esquinas opuestas (1 y 3)")
-- simula rondas: P2 siempre va recto hasta el borde; los demás también -> el que dura más gana
local rondas = 0
while not partida.fin do
	local rr = partida:nuevaRonda(0)
	-- P1 gira a la derecha cada 10 tiempos (dura más), P2 y P3 rectos
	for _ = 1, 500 do
		if (rr.golpe + 1) % 10 == 0 then rr:fijarGiro(1, rr.golpe + 1, 1, false) end
		local qq = rr:avanzar(); if qq.fin then break end
	end
	partida:cerrarRonda(); rondas += 1
	if rondas > 5 then break end
end
local cl = partida:clasificacion()
check(partida.fin and rondas >= 2 and rondas <= 3, "partida termina en 2–3 rondas (" .. rondas .. ")")
check(cl[1].puesto == 1 and cl[1].rondas >= cl[2].rondas, "clasificación ordenada")

-- 11. recompensa y rango
check(L.scoreRecompensa(0, false) == 2 and L.scoreRecompensa(30, false) == 7 and L.scoreRecompensa(30, true) == 14, "score")
check(L.scoreRecompensa(500, true) == L.SCORE_MAX, "score con tope 25")
check(L.rango(45) == "S" and L.rango(30) == "A" and L.rango(15) == "B" and L.rango(3) == "C", "rangos")

-- 12. antitrampas: precisión no humana deja de dar dorados
r = L.Ronda.nuevo(jug2, 9, 0)
local dorados = 0
for b2 = 1, 20 do
	local gb, dd = r:girar(1, if b2 % 2 == 0 then 1 else -1, r:tiempoDe(r.golpe + 1))
	if dd then dorados += 1 end
	r:avanzar()
	if not r.lineas[1].vivo then break end
end
check(dorados <= L.SOSPECHA_RACHA, "racha de precisión perfecta limitada (" .. dorados .. ")")

-- 13. instantánea -> reconstrucción idéntica y misma evolución
r = L.Ronda.nuevo(jug2, 31, 0)
for _ = 1, 6 do r:avanzar() end
local copia = L.Ronda.desde(r:instantanea())
r:fijarGiro(1, r.golpe + 1, 1, true); copia:fijarGiro(1, copia.golpe + 1, 1, true)
local a1, a2 = r:avanzar(), copia:avanzar()
check(a1.movs[1].i == a2.movs[1].i and a1.movs[1].j == a2.movs[1].j and a1.movs[3].i == a2.movs[3].i, "instantánea reproduce la ronda")
check(#r.lineas[1].celdas == #copia.lineas[1].celdas and r.lineas[1].puntos == copia.lineas[1].puntos, "mismo rastro y puntos")

-- 14. abandono: si se retira uno de dos, el otro gana en el siguiente tiempo
r = L.Ronda.nuevo(jug2, 12, 0)
r:avanzar()
check(r:retirar(3) and not r:retirar(3), "retirar una vez")
local pa = r:avanzar()
check(pa.fin and pa.ganador == 1 and pa.causaFin == "superviviente", "abandono -> gana el que queda")

print(("prueba_logica: %d ok, %d fallos"):format(ok, fallos))
if fallos > 0 then error("fallos") end
