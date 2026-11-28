-- ===== cuerpo de pruebas =====
local fallos, total = 0, 0
local function ok(c: any, msg: string)
	total += 1
	if not c then fallos += 1; print("FALLA: " .. msg) end
end
local function cerca(a: number, b: number, tol: number?) return math.abs(a - b) <= (tol or 2e-3) end
local function cerca3(a: any, b: any, tol: number?) return cerca(a[1], b[1], tol) and cerca(a[2], b[2], tol) and cerca(a[3], b[3], tol) end

local Datos, Mundo, R, EC = MODS.EscenasData, MODS.EscenasMundo, MODS.EscenaRunner, MODS.EscenaCamara
local Idx = require("./test_refs/EscenasClips")
local ZE, ZT, ZC = require("./test_refs/ZonaEscenarioData"), require("./test_refs/ZonaTecladoData"), require("./test_refs/CalderonData")
local ZM, ZMU, ZF, ZEC = require("./test_refs/ZonaMiradorData"), require("./test_refs/ZonaMuelleData"), require("./test_refs/ZonaFosoData"), require("./test_refs/ZonaCamaraEcoData")
local L1, L2 = require("./test_refs/Lobby1Logica"), require("./test_refs/Lobby2Logica")
local Story = require("./test_refs/StoryData")
local zonas = { escenario = ZE, teclado = ZT, calderon = ZC, mirador = ZM, muelle = ZMU, foso = ZF, eco = ZEC }
local resolver = Mundo.nuevo(zonas, Datos)

-- ---------------------------------------------------------------- 1. datos
local IDS = { "C00", "C01", "C02", "C03", "C05", "C06", "C07", "C08", "C09", "C10", "C11", "C12", "C13", "C14", "C15", "C16", "C17", "C18", "C19", "C20", "FB" }
local SUBSUELO = { C14 = true, C15 = true, C16 = true, FB = true }   -- planos dentro del Foso/Eco (y < 0 es correcto)
local nPlanos = 0
for _, id in IDS do
	local e = Datos.ESCENAS[id]
	ok(e ~= nil, id .. " existe")
	nPlanos += #e.planos
	ok(e.dur == Idx.ESCENAS[id].dur, id .. ": dur = índice de clips (" .. tostring(e.dur) .. ")")
	ok(e.golpes == math.ceil(e.dur * e.bpm / 60 - 1e-9), id .. ": golpes = ceil(dur / spb)")
end
ok(nPlanos == 138, "138 planos en C00–C20 + FB sin C04 (48 de C00–C09 + 90 de C10–FB; hay " .. nPlanos .. ")")
ok(Datos.PLANTILLA_C04 ~= nil and #Datos.PLANTILLA_C04.planos == 4, "plantilla C04 de 4 planos")
local nClaves = 0
for k, d in Datos.DESPERTAR do nClaves += 1; ok(Idx.GOLEMS[k] ~= nil and Idx.GOLEMS[k].cap == d.cap, "C04: golem " .. k .. " = EscenasClips.GOLEMS") end
ok(nClaves == 25 and #Datos.ORDEN_C04 == 25, "25 variantes de despertar")
ok(Idx.ESCENAS["C04"] ~= nil and Idx.DESPERTAR ~= nil, "C04 y DESPERTAR existen en el índice de clips")
ok(Idx.ESCENAS.C04.dur == 14 and Datos.PLANTILLA_C04.dur == 14, "C04 dura 14 s como el índice")
-- las escenas se pueden pedir también con su cuando de StoryData
for _, id in IDS do
	local ok_ = false
	for _, es in Story.ESCENAS do if es.id == id then ok_ = true end end
	ok(ok_, id .. " existe en StoryData.ESCENAS")
end

-- ---------------------------------------------------------------- 2. reglas de 12.4 y ataduras al índice (138 + 25 variantes)
local conAta, sinAta = 0, 0
for _, id in IDS do
	local c = R.compilar(R.escena(id))
	local pr = R.revisar(c, Idx.ESCENAS, resolver)
	for _, m in pr do print("  " .. m) end
	ok(#pr == 0, id .. ": reglas 12.4 y ataduras (" .. #pr .. " problemas)")
	for _, p in c.planos do if p.ata then conAta += 1 else sinAta += 1 end end
end
for _, k in Datos.ORDEN_C04 do
	local c = R.compilar(R.escena("C04:" .. k))
	local pr = R.revisar(c, Idx.ESCENAS, resolver)
	ok(#pr == 0, "C04:" .. k .. ": reglas y ataduras (" .. #pr .. ")")
	ok(#c.planos == 4 and c.planos[1].t == 0 and c.planos[2].t == 4 and c.planos[3].t == 8 and c.planos[4].t == 28, "C04:" .. k .. ": cortes 0/4/8/28 golpes")
end
ok(conAta >= 120, "casi todos los planos atados al índice (" .. conAta .. " atados, " .. sinAta .. " libres)")
-- los cortes de escena coinciden con los eventos `camara` del índice: cada evento camara tiene un plano atado
for _, id in IDS do
	local c = R.compilar(R.escena(id))
	for _, x in Idx.ESCENAS[id].pistas do
		if x.tipo == "evento" and x.ev == "camara" then
			local hay = false
			for _, p in c.planos do if p.ata and p.ata.ev == "camara" and p.ata.valor == x.valor then hay = true end end
			ok(hay, id .. ": evento de cámara «" .. tostring(x.valor) .. "» del índice tiene su plano")
		end
	end
end

-- ---------------------------------------------------------------- 3. anclas en el marco de mundo
ok(cerca3(Mundo.COMPOSICION.teclado.pos, L1.COMPOSICION.teclado.centroArco) and Mundo.COMPOSICION.teclado.yaw == L1.COMPOSICION.teclado.yaw, "composición del teclado = Lobby1Logica")
ok(cerca3(Mundo.COMPOSICION.calderon.pos, L1.COMPOSICION.calderon.pos) and Mundo.COMPOSICION.calderon.yaw == L1.COMPOSICION.calderon.yaw, "composición del Calderón = Lobby1Logica")
for _, k in { "muelle", "mirador", "foso" } do
	ok(cerca3(Mundo.COMPOSICION[k].pos, L2.COMPOSICION[k].pos) and Mundo.COMPOSICION[k].yaw == L2.COMPOSICION[k].yaw, "composición de " .. k .. " = Lobby2Logica")
end
ok(cerca3(Mundo.COMPOSICION.eco.pos, { L2.COMPOSICION.foso.pos[1] + L2.COMPOSICION.camaraEco.enFoso[1], L2.COMPOSICION.foso.pos[2] + L2.COMPOSICION.camaraEco.enFoso[2], L2.COMPOSICION.foso.pos[3] + L2.COMPOSICION.camaraEco.enFoso[3] }), "composición de la Cámara del Eco = foso + enFoso")
local nA = 0
for nombre, e in ANCLAS_EXP do
	nA += 1
	local a = resolver(nombre)
	ok(cerca3(a.pos, e.pos), "ancla " .. nombre .. " (pos) = Python")
	ok((a.mira == nil) == (e.mira == nil) and (a.mira == nil or cerca3(a.mira, e.mira)), "ancla " .. nombre .. " (mira) = Python")
	ok(a.fov == e.fov, "ancla " .. nombre .. " (fov) = Python")
end
ok(nA >= 60, "anclas usadas por las escenas: " .. nA)
-- la trampilla del Foso coincide con la del Escenario (ya probado en Lobby 2); aquí: el Teclado concéntrico con el Escenario
ok(cerca3(resolver("teclado:Centro_Arco").pos, { 0, 0, 0 }), "Centro_Arco del Teclado cae en el origen (frente del Escenario)")
ok(cerca(resolver("teclado:Golem_compas").pos[1], 51.156) and cerca(resolver("teclado:Golem_compas").pos[3], 51.515), "Golem_compas en mundo")
local okE = pcall(resolver, "Esc_NoExiste"); ok(not okE, "ancla desconocida falla con error")
-- marco: si el lobby se construye en otro marco, las anclas se desplazan
local r2 = Mundo.nuevo(zonas, Datos, { marco = { pos = { 100, 0, 0 }, yaw = 0 } })
ok(cerca3(r2("Esc_Fuente").pos, { 78, 0, 28 }), "marco desplaza las anclas")
-- desdeLobby con Attachments simulados
local function att(x, y, z, lx, lz, fov) return { WorldPosition = { X = x, Y = y, Z = z }, WorldCFrame = { LookVector = { X = lx, Y = 0, Z = lz } }, GetAttribute = function(_, k) return if k == "FOV" then fov else nil end } end
local rL = Mundo.desdeLobby(function(n, z) return if n == "Camara_PG_Escenario" then att(0, 17, 56, 0, -1, 58) else nil end, Datos)
ok(rL("escenario:Camara_PG_Escenario").fov == 58 and rL("escenario:Camara_PG_Escenario").mira[3] == -44, "desdeLobby lee Attachment")
ok(rL("Esc_Fuente").pos[1] == -22, "desdeLobby usa PUNTOS para Esc_*")

-- ---------------------------------------------------------------- 4. solver = Python (todas las escenas y las 25 variantes)
local compiladas: { [string]: any } = {}
local function comp(id: string) if not compiladas[id] then compiladas[id] = R.compilar(R.escena(id)) end return compiladas[id] end
local nM = 0
for _, m in SOLVE_EXP do
	local id, i, b, pos, look, fov, roll = m[1], m[2], m[3], m[4], m[5], m[6], m[7]
	local c = comp(id)
	local s = R.solve(c.planos[i], b, resolver, c.spb)
	nM += 1
	ok(cerca3(s.pos, pos, 2e-3) and cerca3(s.look, look, 2e-3) and cerca(s.fov, fov, 2e-3) and cerca(s.roll, roll, 2e-3), string.format("solver %s plano %d b=%.2f = Python", id, i, b))
	ok(s.pos[2] > (if SUBSUELO[id] then -30 else 0.1), string.format("%s plano %d b=%.2f: la cámara no queda bajo el suelo (y=%.2f)", id, i, b, s.pos[2]))
end
ok(nM == #SOLVE_EXP and nM > 700, "muestras cruzadas con Python: " .. nM)

-- ---------------------------------------------------------------- 5. propiedades del solver
-- cortes en el golpe: en t = plano.t * spb arranca el plano siguiente y `corte` se marca una sola vez por plano
for _, id in IDS do
	local c = comp(id)
	local prev: number? = nil
	local cortes = 0
	local t = 0.0
	while t <= c.dur + 1e-9 do
		local e = R.camara(c, t, resolver, nil, prev)
		if e.corte then cortes += 1 end
		prev = e.plano
		t += 1 / 60
	end
	ok(cortes == #c.planos - 1, id .. ": " .. cortes .. " cortes a 60 fps (" .. (#c.planos - 1) .. " esperados)")
	for i, p in c.planos do ok(R.camara(c, p.tS + 1e-6, resolver).plano == i, id .. ": en el golpe " .. p.t .. " empieza el plano " .. i) end
end
-- DOLLY de C01: la distancia baja de 13 a 5.5 con ease inout; el roll de C06 plano 4 está dentro de ±3
do
	local c = comp("C01"); local p = c.planos[5]
	local function dist(b) local s = R.solve(p, b, resolver, c.spb); local S = resolver(p.sujeto).pos; return math.sqrt((s.pos[1] - S[1])^2 + (s.pos[3] - S[3])^2) end
	ok(cerca(dist(0), 13, 1e-3) and cerca(dist(p.dur), 5.5, 1e-3) and cerca(dist(p.dur / 2), 9.25, 1e-3), "C01 dolly 13 -> 5.5 (ease inout, mitad = media)")
	ok(dist(p.dur * 0.25) > dist(p.dur * 0.75), "dolly monótono")
	local c6 = comp("C06")
	ok(math.abs(R.solve(c6.planos[4], 3, resolver, c6.spb).roll) <= 3, "roll de C06 ≤ 3°")
end
-- ORBITA de C05: el ángulo respecto al sujeto gira `grados`
do
	local c = comp("C05"); local p = c.planos[2]
	local S = resolver(p.sujeto).pos
	local function ang(b) local s = R.solve(p, b, resolver, c.spb); return math.deg(math.atan2(s.pos[1] - S[1], s.pos[3] - S[3])) end
	local d = ang(p.dur) - ang(0)
	ok(cerca(math.abs(d), 70, 1e-2) or cerca(math.abs(d), 290, 1e-2), "C05 órbita de 70° (" .. d .. ")")
end
-- PAN de C08: la cámara no se mueve y la mirada recorre el cable
do
	local c = comp("C08"); local p = c.planos[2]
	local a, b = R.solve(p, 0, resolver, c.spb), R.solve(p, p.dur, resolver, c.spb)
	ok(cerca3(a.pos, b.pos, 1e-6) and not cerca3(a.look, b.look, 1), "C08 PAN: cámara fija, mirada se mueve")
	ok(cerca3(b.look, { resolver("Esc_Cable_U45").pos[1], resolver("Esc_Cable_U45").pos[2] + p.dy, resolver("Esc_Cable_U45").pos[3] }, 1e-3), "C08 PAN termina en Esc_Cable_U45")
end
-- RESPIRO de C08: avanza 1 stud por golpe
do
	local c = comp("C08"); local p = c.planos[6]
	local function dist(b) local s = R.solve(p, b, resolver, c.spb); local S = resolver(p.sujeto).pos; return math.sqrt((s.pos[1] - S[1])^2 + (s.pos[3] - S[3])^2) end
	ok(cerca(dist(0) - dist(8), 8, 1e-3), "RESPIRO avanza 1 stud por golpe")
end
-- shake de C04: solo 0.3 s, fuera de la ventana no se mueve, determinista
do
	local c = comp("C04:compas"); local p = c.planos[3]
	local a0 = R.solve(p, 0.0, resolver, c.spb); local a1 = R.solve(p, 0.5, resolver, c.spb); local a2 = R.solve(p, 3.0, resolver, c.spb); local a3 = R.solve(p, 3.0, resolver, c.spb)
	local q0 = table.clone(p); q0.shake = nil
	ok(not cerca3(a0.pos, R.solve(q0, 0.0, resolver, c.spb).pos, 1e-6), "el temblor mueve la cámara al golpe 0")
	ok(a2.pos[1] == a3.pos[1], "el temblor es determinista")
	local q = table.clone(p); q.shake = nil
	local sin = R.solve(q, 3.0, resolver, c.spb)
	ok(cerca3(a2.pos, sin.pos, 1e-9), "fuera de la ventana de 0.3 s no hay temblor")
	ok(p.shake.dur <= 0.3 and p.shake.amp <= 0.2, "shake suave de ≤ 0.3 s")
	-- shake solo en C04 (golpes de despertar/concertino)
	for _, id in IDS do for _, pp in comp(id).planos do ok(pp.shake == nil, id .. ": sin shake (solo despertares y concertinos)") end end
end
-- colisión: si el raycast choca a 6 studs, la cámara retrocede a 5.5; sin impacto no se mueve
do
	local pos, obj = { 0, 5, 40 }, { 0, 5, 0 }
	local r = R.ajustarColision(obj, pos, function(o, d, largo) return 6 end, 0.5)
	ok(cerca(r[3], 5.5, 1e-6) and cerca(r[2], 5, 1e-6), "colisión: retrocede hasta el impacto - margen")
	ok(R.ajustarColision(obj, pos, function() return nil end, 0.5)[3] == 40, "sin impacto no se mueve")
	ok(R.ajustarColision(obj, pos, nil, 0.5)[3] == 40, "sin raycast no se mueve")
	ok(R.ajustarColision(obj, pos, function() return 0.1 end, 0.5)[3] >= 0.5, "nunca pasa del objetivo")
end
-- letterbox 2.35:1: entra en 0.5 s y sale en 0.5 s
ok(R.letterbox(0, 30) == 0 and R.letterbox(0.5, 30) == 1 and R.letterbox(15, 30) == 1 and R.letterbox(30, 30) == 0 and cerca(R.letterbox(0.25, 30), 0.5, 1e-9) and cerca(R.letterbox(29.75, 30), 0.5, 1e-9), "letterbox entra/sale en 0.5 s")

-- ---------------------------------------------------------------- 6. reproductor
do
	local planos, cortes, estados, fin = {}, 0, 0, 0
	local ctrl = R.jugar("C03", { resolver = resolver, alPlano = function(i, p, c) table.insert(planos, i) end, alCamara = function(e) estados += 1; if e.corte then cortes += 1 end end, alTerminar = function() fin += 1 end })
	local pasos = 0
	while ctrl.activo() and pasos < 5000 do ctrl.paso(1 / 60); pasos += 1 end
	ok(fin == 1 and #planos == 6 and planos[1] == 1 and planos[6] == 6, "C03: 6 planos en orden, un solo alTerminar")
	ok(cortes == 5, "C03: 5 cortes")
	ok(pasos >= 1499 and pasos <= 1502, "C03 dura 25 s a 60 fps (" .. pasos .. " pasos)")
	ok(cerca(ctrl.tiempo(), 25, 1e-6), "tiempo final = dur")
	local t0 = ctrl.paso(1 / 60)
	ok(fin == 1, "tras terminar, paso no hace nada")
end
do -- velocidad x2 y determinismo
	local function correr(vel)
		local seq = {}
		local ctrl = R.jugar("C02", { resolver = resolver, velocidad = vel, alCamara = function(e) table.insert(seq, e.pos[1] + e.pos[2] * 3 + e.pos[3] * 7 + e.fov) end })
		local n = 0
		while ctrl.activo() do ctrl.paso(1 / 30); n += 1 end
		return n, seq
	end
	local n1, s1 = correr(1); local n2, s2 = correr(2); local n3, s3 = correr(1)
	ok(n1 >= 598 and n1 <= 602 and n2 >= 298 and n2 <= 302, "velocidad 2 = mitad de pasos (" .. n1 .. "/" .. n2 .. ")")
	local igual = #s1 == #s3
	for i = 1, #s1 do if s1[i] ~= s3[i] then igual = false end end
	ok(igual, "dos reproducciones idénticas (nada aleatorio)")
end
do -- resincronización con el índice de clips
	local ctrl = R.jugar("C03", { resolver = resolver })
	ctrl.alEvento("camara", "dolly_fila")
	ok(cerca(ctrl.tiempo(), 12.0, 1e-9) and ctrl.estado().plano == 4, "alEvento(camara, dolly_fila) salta a 12.0 s y al plano 4")
	ctrl.paso(0.2)
	ctrl.alEvento("camara", "dolly_fila")
	ok(cerca(ctrl.tiempo(), 12.2, 1e-9), "dentro de un golpe no se reajusta")
	ctrl.alAccion("concha", "contar_con_la_mano")
	ok(cerca(ctrl.tiempo(), 20.0, 1e-9) and ctrl.estado().plano == 6, "alAccion(concha, contar_con_la_mano) salta al plano 6")
	ctrl.alEvento("camara", "no_existe")
	ok(cerca(ctrl.tiempo(), 20.0, 1e-9), "evento desconocido se ignora")
	ctrl.saltar()
	ok(not ctrl.activo(), "saltar termina la escena")
	local c2 = R.jugar("C00", { resolver = resolver }); c2.cancelar(); c2.paso(1); ok(c2.tiempo() == 0, "cancelar detiene sin llamar a alTerminar")
end
do -- las 25 variantes de despertar se reproducen
	local n = 0
	for _, k in Datos.ORDEN_C04 do
		local fin = 0
		local ctrl = R.jugar("C04:" .. k, { resolver = resolver, alTerminar = function() fin += 1 end })
		while ctrl.activo() do ctrl.paso(1 / 20) end
		n += fin
	end
	ok(n == 25, "25 variantes de C04 terminan")
end

-- ---------------------------------------------------------------- 7. binding de Roblox (EscenaCamara) con mocks
do
	CAM.CameraType = "Custom"; CAM.FieldOfView = 70; CAM.CFrame = "cf0"
	local fin = 0
	local ctrl = EC.reproducir("C02", { resolver = resolver, alTerminar = function() fin += 1 end, saltarSeg = 0 })
	ok(CAM.CameraType == "Scriptable", "cámara en Scriptable")
	RENDER:Fire(1.0)
	ok(CAM.FieldOfView == resolver("escenario:Camara_PG_Escenario").fov and CAM.CFrame.pos.X ~= nil, "aplica FOV y CFrame del plano 1 (ancla de cámara)")
	for _ = 1, 10 do RENDER:Fire(1.0) end
	ok(fin == 0, "aún no termina")
	local barras = 0
	for _, h in (ctrl and {} or {}) do barras += 1 end
	INBEGAN:Fire({ UserInputType = "Keyboard", KeyCode = "Space" }, false)
	RENDER:Fire(0.016)
	ok(fin == 1, "mantener para saltar (saltarSeg = 0) termina la escena")
	ok(CAM.CameraType == "Custom" and CAM.FieldOfView == 70 and CAM.CFrame == "cf0", "al terminar restaura la cámara del juego")
	RENDER:Fire(1.0)
	ok(fin == 1, "tras terminar no reacciona")
end
do -- raycast simulado: si hay pared a 3 studs del objetivo, la cámara se acerca
	CAM.CameraType = "Custom"
	RAYO = function(o, d) return { Position = { X = o.X, Y = o.Y, Z = o.Z, Magnitude = 0 } } end
	local ctrl = EC.reproducir("C01", { resolver = resolver, saltar = false })
	RENDER:Fire(0.016)
	RAYO = nil
	local dx, dy, dz = CAM.CFrame.pos.X - CAM.CFrame.look.X, CAM.CFrame.pos.Y - CAM.CFrame.look.Y, CAM.CFrame.pos.Z - CAM.CFrame.look.Z
	ok(math.sqrt(dx * dx + dy * dy + dz * dz) <= 0.6, "con una pared pegada al objetivo la cámara se queda a ≤ 0.6 studs")
	ctrl.saltar()
	ok(CAM.CameraType == "Custom", "saltar restaura")
end
do -- conClips: cámara y clips arrancan juntos; los eventos del índice resincronizan
	CAM.CameraType = "Custom"
	local eventos, fin = {}, 0
	local sincronizado
	local fake = function(id, actores, op)
		sincronizado = op
		return { cancelar = function() eventos.cancelado = true end, saltar = function() end }
	end
	local h = EC.conClips("C03", { a = 1 }, fake, { resolver = resolver, saltar = false, onEvento = function(ev, v) table.insert(eventos, ev .. ":" .. tostring(v)) end, alTerminar = function() fin += 1 end })
	ok(sincronizado ~= nil and sincronizado.velocidad == 1, "conClips lanza la escena de clips")
	sincronizado.onEvento("camara", "dolly_fila", {})
	ok(cerca(h.camara.tiempo(), 12.0, 1e-9) and eventos[1] == "camara:dolly_fila", "onEvento resincroniza y reenvía al usuario")
	h.saltar()
	ok(fin == 1 and eventos.cancelado == true and CAM.CameraType == "Custom", "saltar cancela los clips, restaura la cámara y avisa una vez")
end

-- ---------------------------------------------------------------- 7. Fase 9: C10–C20 + FB
do
	local EXP = { C10 = { 150, 50, 6 }, C11 = { 90, 45, 5 }, C12 = { 90, 38, 6 }, C13 = { 100, 67, 8 }, C14 = { 120, 60, 9 }, C15 = { 100, 84, 8 }, C16 = { 100, 59, 9 }, C17 = { 120, 80, 5 }, C18 = { 80, 60, 8 }, C19 = { 72, 72, 11 }, C20 = { 110, 110, 8 }, FB = { 72, 48, 7 } }
	local nTot = 0
	for id, v in EXP do
		local c = comp(id)
		ok(c.bpm == v[1] and c.golpes == v[2] and #c.planos == v[3], string.format("%s: bpm %d, %d golpes, %d planos", id, v[1], v[2], v[3]))
		ok(c.planos[1].t == 0, id .. ": el primer plano arranca en el golpe 0")
		ok(c.planos[#c.planos].t + c.planos[#c.planos].dur == c.golpes, id .. ": los planos cubren todos los golpes")
		nTot += #c.planos
		for i, p in c.planos do
			ok(p.dur >= 4, string.format("%s plano %d: >= 4 golpes", id, i))
			ok(p.fov == nil or (p.fov >= 35 and p.fov <= 65), string.format("%s plano %d: fov 35–65", id, i))
		end
	end
	ok(nTot == 90, "90 planos nuevos en C10–FB (hay " .. nTot .. ")")
	-- cada escena nueva tiene sus actores y su mundo declarados para quien construya la escena
	for id in EXP do ok(Datos.ESCENAS[id].mundo ~= nil, id .. ": declara su mundo") end
	-- anclas de las zonas del Lobby 2 en el marco de mundo (muelle yaw 90, foso y eco sin giro)
	local pg = resolver("muelle:Camara_PG_Muelle")
	ok(pg.pos[1] < -100 and pg.mira ~= nil, "muelle:Camara_PG_Muelle está en el lago (x < -100)")
	ok(cerca3(resolver("foso:Escalera_Inicio").pos, { -11, -0.2, -10.6 }, 0.2), "foso:Escalera_Inicio en mundo")
	ok(cerca(resolver("eco:Camara_Contra_Campana").pos[1], -11, 0.2) and resolver("eco:Camara_Contra_Campana").pos[3] < -120, "eco:Camara_Contra_Campana en mundo")
	-- C17: el DOLLY recorre las 25 teclas de lado a lado a altura constante
	local c = comp("C17"); local p = c.planos[2]
	local a, b = R.solve(p, 0, resolver, c.spb), R.solve(p, p.dur, resolver, c.spb)
	ok(p.plano == "DOLLY" and p.dur >= 51 and cerca(a.pos[1], 40, 1e-3) and cerca(b.pos[1], -40, 1e-3) and cerca(a.pos[2], b.pos[2], 1e-6), "C17 dolly lateral de x=+40 a x=-40 (" .. p.dur .. " golpes)")
	-- las 25 anclas de la fila existen y el PM del Compás las usa
	for _, k in Datos.ORDEN_C04 do ok(resolver("teclado:Fila_" .. string.format("%02d", table.find(Datos.ORDEN_C04, k) :: number) .. "_" .. k).pos ~= nil, "teclado:Fila_NN_" .. k) end
	-- C19: DOLLY-OUT con grúa: la distancia crece y la cámara sube
	local c19 = comp("C19"); local q = c19.planos[3]
	local S = resolver(q.sujeto).pos
	local function dd(bb) local s = R.solve(q, bb, resolver, c19.spb); return math.sqrt((s.pos[1] - S[1])^2 + (s.pos[3] - S[3])^2), s.pos[2] end
	local d0, y0 = dd(0); local d1, y1 = dd(q.dur)
	ok(q.plano == "DOLLY" and q.dur >= 8 and cerca(d0, 8, 1e-3) and cerca(d1, 70, 1e-3) and y1 - y0 > 30, "C19 dolly-out con grúa (8 -> 70 studs, sube " .. string.format("%.1f", y1 - y0) .. ")")
	-- C20: ORBITA de 80° alrededor del grupo
	local c20 = comp("C20"); local o = c20.planos[8]
	local G = resolver(o.sujeto).pos
	local function an(bb) local s = R.solve(o, bb, resolver, c20.spb); return math.deg(math.atan2(s.pos[1] - G[1], s.pos[3] - G[3])) end
	ok(o.plano == "ORBITA" and cerca(math.abs(an(o.dur) - an(0)), 80, 1e-2), "C20 órbita de 80° alrededor del grupo")
	-- FB: DOLLY-OUT lento con la cámara real del Escenario
	local fb = comp("FB"); local f7 = fb.planos[7]
	local fa, fz = R.solve(f7, 0, resolver, fb.spb), R.solve(f7, f7.dur, resolver, fb.spb)
	ok(f7.plano == "DOLLY" and f7.dur >= 8 and fz.pos[3] > fa.pos[3] + 20, "FB dolly-out lento (" .. f7.dur .. " golpes)")
	-- C13: los CONTRA de Sordina llevan roll de ±3°; C18/C19 también
	for _, par in { { "C13", 2 }, { "C13", 7 }, { "C18", 2 }, { "C19", 7 }, { "FB", 4 } } do
		local cc = comp(par[1]); local pp = cc.planos[par[2]]
		ok(pp.plano == "CONTRA" and math.abs(pp.roll or 0) >= 2 and math.abs(pp.roll or 0) <= 3, par[1] .. " plano " .. par[2] .. ": CONTRA de Sordina con roll")
	end
	-- cambios de modelo atados: Lucero muda (C13), Lucero recupera la voz (C16), Batuta despierta (C19)
	for _, par in { { "C13", "lucero->lucero_muda" }, { "C16", "lucero_muda->lucero" }, { "C19", "batuta_dormida->batuta" } } do
		local cc = comp(par[1]); local hay = false
		for _, pp in cc.planos do if pp.ata and pp.ata.ev == "modelo" and pp.ata.valor == par[2] then hay = true end end
		ok(hay, par[1] .. ": un plano atado al cambio de modelo " .. par[2])
	end
	-- C11 es un recuerdo: los planos de Sordina llevan sepia; el resto de las escenas no
	local c11 = comp("C11"); local nSep = 0
	for _, pp in c11.planos do if pp.mundo and pp.mundo.sepia then nSep += 1 end end
	ok(nSep == 4, "C11: 4 planos en sepia (" .. nSep .. ")")
	-- los planos que bajan al Foso/Eco avisan `subsuelo`: sin suelo de plaza
	local nSub = 0
	for _, id in { "C14", "C15", "C16", "FB" } do for _, pp in comp(id).planos do if (pp.mundo and pp.mundo.subsuelo) or Datos.ESCENAS[id].mundo.subsuelo then nSub += 1 end end end
	ok(nSub >= 12, "planos subterráneos marcados `subsuelo` (" .. nSub .. ")")
	-- los 5 planos de la Capitana en C10/C12 usan anclas del Muelle
	local nMu = 0
	for _, id in { "C10", "C12" } do for _, pp in comp(id).planos do if (pp.cam and string.find(pp.cam, "muelle:")) or (pp.sujeto and string.find(pp.sujeto, "muelle:")) then nMu += 1 end end end
	ok(nMu == 12, "C10 y C12: 12 planos con anclas del Muelle (" .. nMu .. ")")
	-- reproductor: FB (el silencio) y C19 (la más larga) corren de principio a fin
	for _, id in { "FB", "C19", "C15" } do
		local planos, fin = {}, 0
		local ctrl = R.jugar(id, { resolver = resolver, alPlano = function(i) table.insert(planos, i) end, alTerminar = function() fin += 1 end })
		local pasos = 0
		while ctrl.activo() and pasos < 9000 do ctrl.paso(1 / 60); pasos += 1 end
		local ce = comp(id)
		ok(fin == 1 and #planos == #ce.planos and cerca(ctrl.tiempo(), ce.dur, 1e-6), id .. ": el reproductor recorre sus " .. #ce.planos .. " planos y termina una vez")
	end
end

print(string.format("escenas-b (C00–C20 + FB): %d comprobaciones, %d fallas", total, fallos))
if fallos > 0 then error("hay fallas") end
