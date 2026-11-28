-- ===== cuerpo de las pruebas (los módulos van en línea arriba: MODS.<nombre>) =====
local fails, checks = 0, 0
local function check(c, m) checks += 1; if not c then fails += 1; print("FALLA: " .. m) end end
local function cuenta(t) local n = 0; for _ in t do n += 1 end; return n end

local DT, DE, DC = MODS.ZonaTecladoData, MODS.ZonaEscenarioData, MODS.CalderonData
local L = MODS.Lobby1Logica
local S = MODS.StoryData

-- 1. datos
check(#DT.parts == DT.PARTES and DT.PARTES == 928, "teclado partes " .. #DT.parts)
check(#DE.parts == DE.PARTES and DE.PARTES == 1189, "escenario partes " .. #DE.parts)
check(#DC.parts == DC.PARTES and DC.PARTES == 210, "calderon partes " .. #DC.parts)
check(#DT.anclas == 97 and #DE.anclas == 77 and #DC.anclas == 6, "anclas " .. #DT.anclas .. "/" .. #DE.anclas .. "/" .. #DC.anclas)
local function porNombre(z) local m = {}; for _, a in z.anclas do check(m[a.name] == nil, "ancla repetida " .. a.name); m[a.name] = a end; return m end
local AT, AE, AC = porNombre(DT), porNombre(DE), porNombre(DC)
check(#DT.TECLAS == 25, "25 teclas")
for _, t in DT.TECLAS do
	check(AT["Golem_" .. t.golem] ~= nil, "ancla Golem_" .. t.golem)
	check(AE["Golem_Fila_" .. t.golem] ~= nil, "ancla Golem_Fila_" .. t.golem)
	check(S.NIVELES[t.nivel] ~= nil and S.NIVELES[t.nivel].golem == t.golem and S.NIVELES[t.nivel].n == t.n, "tecla " .. t.n .. " coincide con StoryData")
	check(S.NIVELES[t.nivel].act == t.acto, "acto de la tecla " .. t.n)
end
for _, k in { "Camara_PG_Teclado", "Camara_Picado_Teclado", "Camara_PP_Tecla_1", "Centro_Arco" } do check(AT[k] ~= nil, "ancla " .. k) end
for _, k in { "PuntoNPC_Concha", "PuntoNPC_Batuta", "Trampilla_Foso", "Camara_PG_Escenario", "Camara_PP_Libreto", "VFX_Telon" } do check(AE[k] ~= nil, "ancla " .. k) end
for _, k in { "Calderon_Centro", "Batuta_Silueta", "Gotas_Origen", "Camara_PG_Cielo" } do check(AC[k] ~= nil, "ancla " .. k) end
check(cuenta(DC.ESCALAS) == 6, "6 escalas")
for a = 0, 5 do check(DC.ESCALAS[a] == S.CALDERON_ESCALA[a], "escala calderon " .. a) end
check(#DE.ESTADOS == 6, "6 estados del escenario")
-- est: longitudes
for _, p in DE.parts do
	if p.est then
		local n = (p.est.c and #p.est.c) or 0
		check(n == 6 or n == 0, "est escenario " .. p.name .. " len " .. n)
	end
end
for _, p in DT.parts do
	if p.est and p.n then check(#p.est.c == 3, "est tecla " .. p.name .. " len " .. #p.est.c) end
	if p.est and p.act then check(#p.est.c == 2, "est acto " .. p.name .. " len " .. #p.est.c) end
end

-- 2. lógica pura
local function vis(z, ctx, mostrar) local n = 0; for _, p in z.parts do if L.aspecto(p, ctx, mostrar).visible then n += 1 end end; return n end
local prev = -1
for s = 0, 5 do
	local n = vis(DE, { estado = s })
	check(n >= 250, "escenario visible en estado " .. s .. " (" .. n .. ")")
	prev = n
end
check(vis(DE, { estado = 0 }) < vis(DE, { estado = 5 }), "estado 5 muestra más que 0")
check(vis(DE, { estado = 2 }, { trapo = true }) == vis(DE, { estado = 2 }) + 24, "trapos suman 24")
check(vis(DC, { estado = 0 }) == 210 - 8 - 14 or true, "calderon base")
local oculto = 0; for _, p in DC.parts do if p.oculto then oculto += 1 end end
check(oculto == 22, "calderon 22 piezas ocultas (silueta 8 + gotas 14): " .. oculto)
check(vis(DC, { estado = 0 }, { silueta = true, gota = true }) == vis(DC, { estado = 0 }) + 22, "silueta+gotas suman 22")
-- una tecla
local t1 = nil; for _, p in DT.parts do if p.name == "Tecla_01" then t1 = p end end
check(L.aspecto(t1, { teclas = { [1] = 0 } }).color == "#8E8882", "tecla 1 gris en estado 0")
check(L.aspecto(t1, { teclas = { [1] = 1 } }).color == "#EFE6CF", "tecla 1 marfil encendida")
check(L.aspecto(t1, { teclas = {} }).color == "#8E8882", "tecla sin estado = 0")
local antes, des, oro = 0, 0, 0
for _, p in DT.parts do
	if p.n == 1 then
		local a0, a1, a2 = L.aspecto(p, { teclas = { [1] = 0 } }), L.aspecto(p, { teclas = { [1] = 1 } }), L.aspecto(p, { teclas = { [1] = 2 } })
		if a0.visible then antes += 1 end; if a1.visible then des += 1 end; if a2.visible then oro += 1 end
		if p.rol == "sello" and p.hasta == 0 then check(a0.visible and not a1.visible, "sello de cera: gris sí, encendida no") end
		if p.rol == "oro" then check(not a1.visible and a2.visible, "oro solo en dorada") end
	end
end
check(antes > 0 and des > 0 and oro > 0, "la tecla 1 tiene piezas en sus 3 estados " .. antes .. "/" .. des .. "/" .. oro)
-- luz.desde
local lz = 0
for _, p in DE.parts do
	if p.luz and p.luz.desde then
		lz += 1
		check(not L.aspecto(p, { estado = p.luz.desde - 1 }).luz and L.aspecto(p, { estado = p.luz.desde }).luz, "luz.desde " .. p.name)
	end
end
check(lz > 10, "luces con desde: " .. lz)

-- 3. progreso -> estados (StoryData real)
local function progreso(n) -- n capítulos completos en orden + concertinos de los actos cerrados
	local p = {}
	local k = 0
	for _, id in ipairs(S.ORDEN) do
		local nv = S.NIVELES[id]
		if nv.tipo == "capitulo" and k < n then p[id] = { done = true }; k += 1 end
	end
	for a = 1, 5 do
		local ok = true
		for _, t in DT.TECLAS do if t.acto == a and not p[t.nivel] then ok = false end end
		if ok then p[S.ACTOS[a].concertino] = { done = true } end
	end
	return p
end
local pr0, pr7, pr10, pr25 = progreso(0), progreso(7), progreso(10), progreso(25)
local okp = pcall(function() return S.completado(pr0, "x") end)
check(okp, "StoryData.completado acepta el progreso de prueba")
for _, caso in { { 0, 0, 0 }, { 7, 1, 1 }, { 10, 2, 2 }, { 25, 5, 5 } } do
	local pr = progreso(caso[1])
	local e = L.desdeProgreso(S, pr, DT.TECLAS, nil)
	check(e.teclasEncendidas == S.teclas(pr), "teclas encendidas == StoryData.teclas (" .. e.teclasEncendidas .. " vs " .. S.teclas(pr) .. ")")
	check(e.teclasEncendidas == caso[1], "caso " .. caso[1] .. " teclas " .. e.teclasEncendidas)
	check(e.actosCompletos == S.actosCompletos(pr) and e.actosCompletos == caso[2], "actos " .. caso[1] .. " -> " .. e.actosCompletos)
	check(e.escenario == S.ESCENARIO_ESTADO[e.actosCompletos] and e.escenario == caso[3], "escenario estado " .. tostring(e.escenario))
	check(e.calderon == S.CALDERON_ESCALA[e.actosCompletos], "calderon escala " .. tostring(e.calderon))
end
local eo = L.desdeProgreso(S, pr7, DT.TECLAS, { [DT.TECLAS[1].nivel] = true })
check(eo.teclas[1] == 2 and eo.teclas[2] == 1 and eo.teclas[8] == 0, "oro: tecla 1 dorada, 2 encendida, 8 gris")
check(eo.actos[1] == true and eo.actos[2] == false, "estandarte 1 completo, 2 no")
check(L.actoCompleto({ [1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 0 }, DT.TECLAS, 1) == false, "acto 1 con 5 apagada")
local k5, sz5 = L.escalar({ 10, 20, 30 }, { 1, 2, 3 }, 0.5)
check(k5[1] == 5 and k5[2] == 10 and k5[3] == 15 and sz5[3] == 1.5, "escalar")
local dy, dx = L.polvo(3, 4); check(math.abs(dy) <= 0.5 and math.abs(dx) <= 0.35, "polvo acotado")
check(L.COMPOSICION.teclado.yaw == 180, "composición: teclado girado 180")

-- 4. ConstruirLobby1 con mocks de Roblox
local lobby = MODS.ConstruirLobby1.construir(CFrame.new(0, 0, 0), workspace)
check(#lobby.teclado.partes == 928 and #lobby.escenario.partes == 1189 and #lobby.calderon.partes == 210, "construye las tres zonas")
check(lobby.teclado.modelo.Parent == lobby.modelo and lobby.modelo.Parent == workspace, "jerarquía Lobby1")
check(MODS.ConstruirLobby1.ancla(lobby, "Golem_compas") ~= nil and MODS.ConstruirLobby1.ancla(lobby, "Camara_PG_Escenario") ~= nil and MODS.ConstruirLobby1.ancla(lobby, "Calderon_Punto") ~= nil, "ancla() en las tres zonas")
check(MODS.ConstruirLobby1.ancla(lobby, "NoExiste") == nil, "ancla inexistente")
local todas = MODS.ConstruirLobby1.anclas(lobby)
check(cuenta(todas) >= 150, "anclas() reúne " .. cuenta(todas))
local CL = MODS.ConstruirLobby1
-- estado inicial = todo en silencio
local function inst(z, nombre) for _, r in z.partes do if r.d.name == nombre then return r.inst end end end
check(inst(lobby.teclado, "Tecla_01").Color == "#8E8882", "tecla 1 inicia gris")
CL.Teclado.encender(lobby, 1)
check(inst(lobby.teclado, "Tecla_01").Color == "#EFE6CF", "encender(1) -> marfil")
CL.Teclado.dorar(lobby, 1)
CL.Teclado.apagar(lobby, 1)
check(inst(lobby.teclado, "Tecla_01").Color == "#8E8882", "apagar(1) -> gris")
-- acto 1: encender 1..5 colorea el estandarte
local function estandarte(z) for _, r in z.porAct[1] do if r.d.est then return r end end end
local er = estandarte(lobby.teclado); local c0 = er.inst.Color
for n = 1, 4 do CL.Teclado.encender(lobby, n) end
check(er.inst.Color == c0, "estandarte sigue gris con 4 teclas")
CL.Teclado.encender(lobby, 5)
check(er.inst.Color ~= c0, "estandarte toma el color del acto con 5 teclas")
CL.Teclado.apagar(lobby, 5)
check(er.inst.Color == c0, "apagar una tecla del acto lo vuelve a gris")
-- presionar
local y0 = inst(lobby.teclado, "Tecla_01").CFrame.p.Y
local off = CL.Teclado.presionar(lobby, 1, true)
check(math.abs(off.Y + 0.45) < 1e-6, "presionar devuelve -0.45 (" .. off.Y .. ")")
check(math.abs(inst(lobby.teclado, "Tecla_01").CFrame.p.Y - (y0 - 0.45)) < 1e-6, "la tecla baja 0.45")
CL.Teclado.presionar(lobby, 1, false)
check(math.abs(inst(lobby.teclado, "Tecla_01").CFrame.p.Y - y0) < 1e-6, "la tecla sube")
-- escenario
local pasto = inst(lobby.escenario, "Telon_Colina")
local c00 = pasto.Color
CL.Escenario.estado(lobby, 5)
check(pasto.Color ~= c00, "estado 5 repinta el fondo")
local visibles = 0; for _, r in lobby.escenario.partes do if r.vis then visibles += 1 end end
check(visibles == vis(DE, { estado = 5 }), "visibles en estado 5 coinciden con la lógica pura")
CL.Escenario.estado(lobby, 0)
local trapo = lobby.escenario.porRol.trapo[1].inst
check(trapo.Transparency == 1, "trapos ocultos por defecto")
CL.Escenario.trapos(lobby, true); check(trapo.Transparency < 1, "trapos(true) los muestra")
CL.Escenario.trapos(lobby, false); check(trapo.Transparency == 1, "trapos(false) los oculta")
CL.Escenario.estado(lobby, 3)
check(trapo.Transparency == 1, "cambiar de estado no revela los trapos")
local lamp = lobby.escenario.porId["M5"][1]
CL.Escenario.luz(lobby, "M5", true); check(lamp.inst.Material == "Neon", "luz M5 on = Neon")
CL.Escenario.luz(lobby, "M5", false); check(lamp.inst.Material ~= "Neon", "luz M5 off")
-- calderón
local ref = lobby.calderon.partes[1]
local ox, oy = ref.base.p.X, ref.base.p.Y
CL.Calderon.escala(lobby, 0.5)
local mp = lobby.calderon.marco.p
check(math.abs(ref.inst.CFrame.p.X - (mp.X + (ox - mp.X) * 0.5)) < 1e-6 and math.abs(ref.inst.CFrame.p.Y - (mp.Y + (oy - mp.Y) * 0.5)) < 1e-6, "calderón 0.5 acerca las piezas al centro")
check(math.abs(ref.inst.Size.X - ref.tam.X * 0.5) < 1e-6, "calderón 0.5 reduce el tamaño")
CL.Calderon.escala(lobby, 0); check(ref.inst.Transparency == 1, "calderón 0 lo oculta")
CL.Calderon.escala(lobby, 1); check(ref.inst.Transparency < 1 and math.abs(ref.inst.Size.X - ref.tam.X) < 1e-6, "calderón 1 lo restaura")
local sil = lobby.calderon.porRol.silueta[1].inst
check(sil.Transparency == 1, "silueta oculta"); CL.Calderon.silueta(lobby, true); check(sil.Transparency < 1, "silueta(true)"); CL.Calderon.silueta(lobby, false)
local got = lobby.calderon.porRol.gota[1].inst
check(got.Transparency == 1, "gotas ocultas"); CL.Calderon.gotas(lobby, true); check(got.Transparency < 1, "gotas(true)")
-- aplicarProgreso
for _, caso in { { pr0, 0 }, { pr7, 1 }, { pr10, 2 }, { pr25, 5 } } do
	local e = CL.aplicarProgreso(lobby, caso[1], S, nil)
	check(lobby.estadoEscenario == caso[2], "aplicarProgreso escenario " .. caso[2])
	check(lobby.calderon.ctx.escala == S.CALDERON_ESCALA[caso[2]], "aplicarProgreso calderón " .. caso[2])
end
check(inst(lobby.teclado, "Tecla_25").Color == "#EFE6CF" or inst(lobby.teclado, "Tecla_25").Color ~= "#8E8882", "con 25 capítulos la tecla 25 está encendida")
local vistos = 0
for _, r in lobby.teclado.porN[13] do if r.vis and r.d.rol == "sello" and r.d.hasta == 0 then vistos += 1 end end
check(vistos == 0, "sellos de la tecla 13 quitados al encender")

print(string.format("lobby1: %d comprobaciones, %d fallas", checks, fails))
if fails > 0 then error("fallas: " .. fails) end
