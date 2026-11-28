-- ===== cuerpo de las pruebas (los módulos van en línea arriba: MODS.<nombre>; EXPECT = esperados de Python resolver2) =====
local fails, checks = 0, 0
local function check(c, m) checks += 1; if not c then fails += 1; print("FALLA: " .. m) end end
local function cuenta(t) local n = 0; for _ in t do n += 1 end; return n end
local function cerca(a, b) return math.abs(a - b) < 1e-6 end

local DM, DR, DF, DE = MODS.ZonaMuelleData, MODS.ZonaMiradorData, MODS.ZonaFosoData, MODS.ZonaCamaraEcoData
local L = MODS.Lobby2Logica
local S = MODS.StoryData
local DATOS = { muelle = DM, mirador = DR, foso = DF, eco = DE }

-- 1. datos
check(#DM.parts == DM.PARTES and DM.PARTES == 438, "muelle partes " .. #DM.parts)
check(#DR.parts == DR.PARTES and DR.PARTES == 321, "mirador partes " .. #DR.parts)
check(#DF.parts == DF.PARTES and DF.PARTES == 618, "foso partes " .. #DF.parts)
check(#DE.parts == DE.PARTES and DE.PARTES == 1109, "eco partes " .. #DE.parts)
check(#DM.anclas == 26 and #DR.anclas == 28 and #DF.anclas == 32 and #DE.anclas == 36, "anclas " .. #DM.anclas .. "/" .. #DR.anclas .. "/" .. #DF.anclas .. "/" .. #DE.anclas)
local function porNombre(z) local m = {}; for _, a in z.anclas do check(m[a.name] == nil, "ancla repetida " .. a.name); m[a.name] = a end; return m end
local AM, AR, AF, AE = porNombre(DM), porNombre(DR), porNombre(DF), porNombre(DE)
for _, n in { "PuntoNPC_Diapason", "PuntoNPC_Diapason_Proa", "PuntoNPC_Lucero_Llegada", "Punto_Barca_Pasajeros", "Barca_Amarre", "Barca_Zarpa_Fin", "Diapason_Monumental", "Camara_PG_Muelle", "Camara_Proa", "VFX_Anillos_Diapason", "VFX_Estela_Barca" } do check(AM[n] ~= nil, "muelle ancla " .. n) end
for _, n in { "PuntoNPC_Barlovento", "Telescopio_Ojo", "Mira_Calderon", "Veleta", "Manga_Origen", "Antena_Punta", "Cartel_Pagina1", "Faro_Lampara", "Camara_PG_Mirador", "Camara_POV_Telescopio" } do check(AR[n] ~= nil, "mirador ancla " .. n) end
for _, n in { "Trampilla_Foso_Base", "PuntoNPC_Cantera", "PuntoNPC_Tictac", "Puerta_Eco", "Pasillo_Eco_Fin", "Plano_Marco", "Camara_PG_Galeria", "Camara_Escalera", "VFX_Gotera" } do check(AF[n] ~= nil, "foso ancla " .. n) end
for _, n in { "Eco_Entrada", "PuntoNPC_Concha_Eco", "Eco_Campana", "Eco_Mural_7", "Camara_PG_Eco", "Camara_Mural_7", "VFX_Eco_Anillos", "VFX_Silencio_Final" } do check(AE[n] ~= nil, "eco ancla " .. n) end
for i = 1, 5 do check(AM["Boya_" .. i] ~= nil and AR["Banderola_" .. i] ~= nil, "boya/banderola " .. i) end
for i = 1, 15 do check(AF["Farol_" .. i] ~= nil, "Farol_" .. i) end
for i = 1, 10 do check(AE["Atril_" .. i] ~= nil, "Atril_" .. i) end
for i = 1, 6 do check(AE["Eco_Mural_" .. i] ~= nil and AE["Camara_Mural_" .. i] ~= nil, "mural " .. i) end
-- contra StoryData
check(S.DESBLOQUEOS ~= nil and #S.PAGINAS == 10, "10 páginas")
local desb = {}
for _, d in S.DESBLOQUEOS do desb[d.id] = d end
for _, Z in { DM, DR, DF, DE } do check(desb[Z.ABRE] ~= nil, "DESBLOQUEOS tiene " .. Z.ABRE) end
check(desb.zona_muelle.cuando.completa == "concertino_mediodia" and desb.zona_mirador.cuando.completa == "concertino_mediodia", "muelle y mirador: concertino_mediodia")
check(desb.zona_foso.cuando.completa == "concertino_atardecer" and desb.zona_camara_eco.cuando.pagina == "plano", "foso: concertino_atardecer · eco: página plano")
check(S.PAGINAS[4].id == "plano", "página 4 = plano")
for _, b in DM.BOYAS do check(S.NIVELES[b.nivel] ~= nil and S.NIVELES[b.nivel].golem == b.golem and S.NIVELES[b.nivel].act == 3, "boya " .. b.n .. " = capítulo del Acto III") end
for _, v in DR.VIENTOS do check(S.NIVELES[v.nivel] ~= nil and S.NIVELES[v.nivel].golem == v.golem and S.NIVELES[v.nivel].act == 5, "viento " .. v.n .. " = capítulo del Acto V") end
for e = 0, 5 do check(cerca(DR.ESCALAS[e + 1], S.CALDERON_ESCALA[e]), "ESCALAS mirador = CALDERON_ESCALA[" .. e .. "]") end
check(#DF.FAROLES == 15 and #DE.ATRILES == 10 and #DE.MURALES == 7, "15 faroles · 10 atriles · 7 murales")
-- listas completas, est por item, flags válidos, grupos móviles definidos
local function revisa(Z, nombre, listas)
	local vistos: { [string]: { [number]: number } } = {}
	local mueve: { [string]: number } = {}
	for _, p in Z.parts do
		check(#p.center == 3 and #p.size == 3 and #p.rot == 3, nombre .. " campos " .. p.name)
		if p.lista then
			vistos[p.lista] = vistos[p.lista] or {}
			vistos[p.lista][p.n] = (vistos[p.lista][p.n] or 0) + 1
			check(listas[p.lista] ~= nil, nombre .. " lista conocida " .. p.lista)
			if p.est then check(#p.est.c == 2, nombre .. " est de lista con 2 items: " .. p.name) end
		end
		if p.lista and p.desde then check(p.desde <= 1, nombre .. " desde de un item de lista debe ser 0 o 1: " .. p.name) end
		if p.flag then check(p.flag == "plano" or p.flag == "finalb", nombre .. " flag " .. p.flag) end
		if p.sinflag then check(p.sinflag == "plano" or p.sinflag == "finalb", nombre .. " sinflag " .. p.sinflag) end
		if p.est and not p.lista then check(#p.est.c == 6, nombre .. " est de 6 estados: " .. p.name) end
		if p.mueve then mueve[p.mueve] = (mueve[p.mueve] or 0) + 1 end
		check(p.desde == nil or p.hasta == nil or p.desde <= p.hasta, nombre .. " desde<=hasta " .. p.name)
	end
	for l, n in listas do
		for i = 1, n do check(vistos[l] ~= nil and vistos[l][i] ~= nil, nombre .. " lista " .. l .. " tiene el item " .. i) end
	end
	return mueve
end
local mM = revisa(DM, "muelle", { boyas = 5 }); revisa(DR, "mirador", { vientos = 5 }); local mF = revisa(DF, "foso", { faroles = 15 }); revisa(DE, "eco", { paginas = 10 })
check(mM[DM.ZARPA.grupo] ~= nil and mM[DM.ZARPA.grupo] > 100, "grupo barca " .. tostring(mM.barca))
check(mF[DF.PUERTA.grupo] ~= nil and mF[DF.PUERTA.grupo] >= 7, "grupo puerta " .. tostring(mF.puerta))

-- 2. lógica pura
local p0 = { color = "#111111", material = "Wood" }
check(L.aspecto(p0, { abierta = true, estado = 0 }).visible, "visible por defecto")
check(not L.aspecto(p0, { abierta = false, estado = 0 }).visible, "zona cerrada oculta")
check(L.aspecto({ color = "#111111", material = "Wood", siempre = true }, { abierta = false, estado = 0 }).visible, "siempre se ve con la zona cerrada")
check(not L.aspecto({ color = "#1", material = "Wood", desde = 2 }, { abierta = true, estado = 1 }).visible and L.aspecto({ color = "#1", material = "Wood", desde = 2 }, { abierta = true, estado = 2 }).visible, "desde")
check(L.aspecto({ color = "#1", material = "Wood", hasta = 1 }, { abierta = true, estado = 1 }).visible and not L.aspecto({ color = "#1", material = "Wood", hasta = 1 }, { abierta = true, estado = 2 }).visible, "hasta")
check(not L.aspecto({ color = "#1", material = "Wood", flag = "plano" }, { abierta = true, estado = 0, flags = {} }).visible and L.aspecto({ color = "#1", material = "Wood", flag = "plano" }, { abierta = true, estado = 0, flags = { plano = true } }).visible, "flag")
check(L.aspecto({ color = "#1", material = "Wood", sinflag = "finalb" }, { abierta = true, estado = 0, flags = {} }).visible and not L.aspecto({ color = "#1", material = "Wood", sinflag = "finalb" }, { abierta = true, estado = 0, flags = { finalb = true } }).visible, "sinflag")
check(not L.aspecto({ color = "#1", material = "Wood", oculto = true, rol = "anillo" }, { abierta = true, estado = 0 }).visible and L.aspecto({ color = "#1", material = "Wood", oculto = true, rol = "anillo" }, { abierta = true, estado = 0 }, { anillo = true }).visible, "oculto + rol")
check(not L.aspecto({ color = "#1", material = "Wood", rol = "tapon" }, { abierta = true, estado = 0, ocultar = { tapon = true } }).visible, "ocultar rol")
local pl = { color = "#222222", material = "Fabric", lista = "faroles", n = 3, est = { c = { "#222222", "#FFE2A8" }, m = { "Fabric", "Neon" } }, luz = { desde = 1 } }
local a0 = L.aspecto(pl, { abierta = true, estado = 5, items = { faroles = {} } })
local a1 = L.aspecto(pl, { abierta = true, estado = 0, items = { faroles = { [3] = 1 } } })
check(a0.color == "#222222" and a0.material == "Fabric" and not a0.luz, "item apagado")
check(a1.color == "#FFE2A8" and a1.material == "Neon" and a1.luz, "item encendido (independiente del estado global)")
local pe = { color = "#000001", material = "Slate", est = { c = { "#A", "#B", "#C" }, t = { 0, 0.5, 0.5 } } }
check(L.aspecto(pe, { abierta = true, estado = 1 }).color == "#B" and L.aspecto(pe, { abierta = true, estado = 5 }).color == "#C" and L.aspecto(pe, { abierta = true, estado = 1 }).transparencia == 0.5, "est por estado y el último se repite")

-- 3. cruce con Python (resolver2): mismas Parts visibles, luces y colores
local DZ = { muelle = DM, mirador = DR, foso = DF, eco = DE }
for i, e in EXPECT do
	local ctx = { abierta = e.abierta, estado = e.estado, items = e.items, flags = e.flags, ocultar = e.ocultar }
	local vis, luz, crc = 0, 0, 0
	for _, p in DZ[e.zona].parts do
		local a = L.aspecto(p, ctx, e.mostrar)
		if a.visible then
			vis += 1
			if p.luz ~= nil and a.luz then luz += 1 end
			local s = 0
			for k = 1, #a.color do s += string.byte(string.upper(string.sub(a.color, k, k))) end
			crc += s + 7 * #a.material + math.floor(1000 * a.transparencia)
		end
	end
	local tag = string.format("[%d] %s estado %d abierta %s", i, e.zona, e.estado, tostring(e.abierta))
	check(vis == e.vis, tag .. ": visibles Lua " .. vis .. " ≠ Python " .. e.vis)
	check(luz == e.luz, tag .. ": luces Lua " .. luz .. " ≠ Python " .. e.luz)
	check(crc == e.crc, tag .. ": firma de color/material/transparencia distinta")
end

-- 4. progreso -> estados (umbrales de StoryData)
local function progreso(hasta: string?, paginas: { string }?, faroles: any?)
	local p: any = {}
	if hasta then
		for _, id in S.ORDEN do
			p[id] = { done = true }
			if id == hasta then break end
		end
	end
	if paginas or faroles then
		p._story = { pages = {}, faroles = faroles }
		for _, id in paginas or {} do p._story.pages[id] = true end
	end
	return p
end
local TODAS = {}
for _, pg in S.PAGINAS do table.insert(TODAS, pg.id) end
local function est(p: any) return L.desdeProgreso(S, p, DATOS) end
local e0 = est(progreso(nil))
check(e0.estado == 0 and cuenta(e0.abiertas) >= 2 and not e0.abiertas.zona_muelle and not e0.abiertas.zona_mirador and not e0.abiertas.zona_foso and not e0.abiertas.zona_camara_eco, "sin progreso: ninguna zona de Lobby 2 abierta")
local e2 = est(progreso("concertino_mediodia"))
check(e2.estado == 2 and e2.abiertas.zona_muelle and e2.abiertas.zona_mirador and not e2.abiertas.zona_foso, "concertino_mediodia abre Muelle y Mirador (estado 2), no el Foso")
check(est(progreso("selva_inquieta")).abiertas.zona_muelle ~= true, "un capítulo del Acto II no basta")
local e3 = est(progreso("concertino_atardecer"))
check(e3.estado == 3 and e3.abiertas.zona_foso and not e3.abiertas.zona_camara_eco and not e3.flags.plano, "concertino_atardecer abre el Foso (estado 3); la Cámara sigue cerrada")
local e3b = est(progreso("bahia_de_la_playa"))
check(e3b.items.boyas[1] == 1 and e3b.items.boyas[2] == 0 and e3b.estado == 2, "boya 1 con un capítulo del Acto III (estado sigue en 2)")
local e4 = est(progreso("concertino_foso", { "plano" }, 15))
check(e4.estado == 4 and e4.abiertas.zona_camara_eco and e4.flags.plano and not e4.flags.finalb and e4.nFaroles == 15 and e4.nPaginas == 1, "estado 4 con la página plano: Cámara abierta, 15 faroles")
check(est(progreso("concertino_atardecer", { "plano" })).abiertas.zona_camara_eco == true, "la página plano abre la Cámara aunque sea en el estado 3")
check(est(progreso(nil, { "plano" })).abiertas.zona_camara_eco == true, "…y por sí sola (condición dura = la página)")
check(est(progreso("concertino_atardecer", nil, { [1] = true, [5] = true })).nFaroles == 2 and est(progreso("concertino_atardecer", nil, 3)).items.faroles[3] == 1 and est(progreso("concertino_atardecer", nil, 3)).items.faroles[4] == nil, "faroles como tabla o como contador")
check(est(progreso("concertino_atardecer", nil, 99)).nFaroles == 15, "faroles saturan en 15")
local e5 = est(progreso("gran_concertino", TODAS))
check(e5.estado == 5 and e5.nPaginas == 10 and not e5.flags.finalb and cerca(e5.calderon, 0), "Acto V completo con 10 páginas pero sin la_ultima_nota: aún sin Final B")
for n = 1, 10 do check(e5.items.paginas[n] == 1, "página " .. n) end
local eB = est(progreso("la_ultima_nota", TODAS))
check(eB.flags.finalb and eB.estado == 5, "la_ultima_nota + 10 páginas = Final B")
local eC = est(progreso("la_ultima_nota", { "cartel", "bota" }))
check(not eC.flags.finalb and eC.nPaginas == 2, "con 2 páginas no hay Final B")
check(e5.items.vientos[5] == 1 and e3.items.vientos[1] == 0 and e5.items.boyas[5] == 1, "vientos y boyas por capítulo")
check(cerca(e3.calderon, 0.4) and cerca(e2.calderon, 0.6), "escala del Calderón por estado")

-- 5. construcción
local function inst(z, nombre) for _, r in z.partes do if r.inst.Name == nombre then return r end end; error("falta " .. nombre) end
local function esNombre(n, pre) return n == pre or (n:sub(1, #pre + 1) == pre .. "_" and tonumber(n:sub(#pre + 2)) ~= nil) end
local function insts(z, nombre) local out = {}; for _, r in z.partes do if esNombre(r.inst.Name, nombre) then table.insert(out, r) end end; return out end
local function visibles(z) local n = 0; for _, r in z.partes do if r.vis then n += 1 end end; return n end
local function luces(z) local n = 0; for _, r in z.partes do for _, l in r.luces do if l.Enabled then n += 1 end end end; return n end
local function loc(z, r) return z.marco:ToObjectSpace(r.inst.CFrame).p end
local CL = MODS.ConstruirLobby2
local lobby = CL.construir(CFrame.new(0, 0, 0), workspace)
check(workspace:FindFirstChild("Lobby2") ~= nil and #workspace:GetChildren() == 1, "Lobby2 colgado del workspace")
for k, n in { muelle = 438, mirador = 321, foso = 618, eco = 1109 } do check(#lobby[k].partes == n and lobby[k].modelo:GetAttribute("Partes") == n, "partes construidas " .. k) end
check(cuenta(CL.anclas(lobby)) == 26 + 28 + 32 + 36 - 3, "anclas únicas entre zonas (" .. cuenta(CL.anclas(lobby)) .. ")")
check(CL.ancla(lobby, "Camara_PG_Foso") == nil and CL.ancla(lobby, "Camara_PG_Galeria") ~= nil and CL.ancla(lobby, "Veleta") ~= nil and CL.ancla(lobby, "Atril_10") ~= nil, "CL.ancla")
-- estado inicial: cerrado. Solo la Torre y lo «siempre» del Mirador se ven
check(visibles(lobby.muelle) == 0 and visibles(lobby.foso) == 0 and visibles(lobby.eco) == 0, "zonas cerradas: nada visible")
local sMir = 0
for _, p in DR.parts do if p.siempre and not (p.hasta ~= nil and 0 > p.hasta) and not (p.desde ~= nil and 0 < p.desde) then sMir += 1 end end
check(visibles(lobby.mirador) == sMir and sMir > 20, "mirador cerrado: solo la torre (" .. sMir .. ")")
check(luces(lobby.muelle) == 0 and luces(lobby.foso) == 0 and luces(lobby.eco) == 0, "sin luces con las zonas cerradas")
check(not lobby.foso.partes[1].inst.CanCollide and not lobby.muelle.partes[1].inst.CanCollide, "cerrada: sin colisión")
-- APIs a mano
CL.abrir(lobby, "muelle", true); CL.Muelle.estado(lobby, 3)
check(visibles(lobby.muelle) > 300, "muelle abierto")
local fa = insts(lobby.muelle, "Farolillo_Cuerpo")
check(#fa == 5 and fa[1].inst.Material ~= "Neon", "farolillos apagados")
CL.Muelle.boya(lobby, 2, true)
check(fa[2].inst.Material == "Neon" and fa[2].luces[1].Enabled and fa[1].inst.Material ~= "Neon" and not fa[1].luces[1].Enabled, "boya 2 encendida, 1 no")
CL.Muelle.boya(lobby, 2, false); check(fa[2].inst.Material ~= "Neon", "boya 2 apagada")
local anillo = insts(lobby.muelle, "Anillo_Vibracion")[1]
check(anillo.inst.Transparency == 1, "anillos ocultos"); CL.Muelle.afinar(lobby, true); check(anillo.inst.Transparency < 1, "afinar(true)"); CL.Muelle.afinar(lobby, false); check(anillo.inst.Transparency == 1, "afinar(false)")
local casco = inst(lobby.muelle, "Casco_Alto"); local l0 = loc(lobby.muelle, casco)
CL.Muelle.zarpar(lobby, 0.5); check(cerca(loc(lobby.muelle, casco).Z, l0.Z - 35) and cerca(loc(lobby.muelle, casco).X, l0.X) and cerca(loc(lobby.muelle, casco).Y, l0.Y), "zarpar 0.5 mueve la barca -35")
CL.Muelle.zarpar(lobby, 1); check(cerca(loc(lobby.muelle, casco).Z, l0.Z + DM.ZARPA.dz), "zarpar 1 = dz " .. DM.ZARPA.dz)
CL.Muelle.zarpar(lobby, 0); check(cerca(loc(lobby.muelle, casco).Z, l0.Z), "zarpar 0 devuelve la barca")
local con = CL.Muelle.animarZarpa(lobby, 0.0001)
local t0 = os.clock(); while os.clock() - t0 < 0.01 do end
PASO(); PASO()
check(cerca(lobby.muelle.ctx.zarpe, 1) and cerca(loc(lobby.muelle, casco).Z, l0.Z + DM.ZARPA.dz), "animarZarpa termina en 1")
CL.Muelle.zarpar(lobby, 0)
-- mirador
CL.abrir(lobby, "mirador", true); CL.Mirador.estado(lobby, 1)
check(inst(lobby.mirador, "Suelo_Viejo").inst.Transparency < 1 and inst(lobby.mirador, "Suelo_Tabla").inst.Transparency == 1, "mirador estado 1: plataforma vieja")
CL.Mirador.estado(lobby, 2)
check(inst(lobby.mirador, "Suelo_Viejo").inst.Transparency == 1 and inst(lobby.mirador, "Suelo_Tabla").inst.Transparency < 1, "mirador estado 2: tablas del mirador, plataforma vieja fuera")
local vel = lobby.mirador.porRol.veleta[1]; check(vel.inst.Transparency == 1, "Barlovento/veleta desde el estado 4")
CL.Mirador.estado(lobby, 4); check(vel.inst.Transparency < 1, "veleta visible en el estado 4")
local piv = AR.Veleta.pos; local v0 = loc(lobby.mirador, vel)
CL.Mirador.viento(lobby, 90, 0)
local dx, dz = v0.X - piv[1], v0.Z - piv[3]
local v1 = loc(lobby.mirador, vel)
check(cerca(v1.Y, v0.Y) and cerca(v1.X - piv[1], dx * math.cos(math.rad(90)) + dz * math.sin(math.rad(90))) and cerca(v1.Z - piv[3], -dx * math.sin(math.rad(90)) + dz * math.cos(math.rad(90))), "veleta gira 90° alrededor de su pivote")
local manga = lobby.mirador.porRol.manga[1]; local m0 = loc(lobby.mirador, manga)
check(cerca(m0.X, manga.d.center[1]) and cerca(m0.Z, manga.d.center[3]), "manga sin giro conserva su sitio")
CL.Mirador.viento(lobby, 0, 0); check(cerca(loc(lobby.mirador, vel).X, v0.X) and cerca(loc(lobby.mirador, vel).Z, v0.Z), "viento 0 devuelve la veleta")
local ban = insts(lobby.mirador, "Banderola")
check(#ban == 20 and ban[1].vis, "banderolas (5 × 4 tiras) visibles con la zona abierta"); CL.Mirador.banderola(lobby, 3, true)
local lit = 0; for _, r in lobby.mirador.porLista.vientos[3] do if r.inst.Color ~= "#A29C95" then lit += 1 end end
check(lit == 4 and lobby.mirador.porLista.vientos[2][1].inst.Color == "#A29C95", "banderola 3 coloreada (4 tiras), la 2 sigue gris")
-- foso
CL.abrir(lobby, "foso", true); CL.Foso.estado(lobby, 3)
check(inst(lobby.foso, "Techo_Fieltro").inst.Transparency < 1 and inst(lobby.foso, "Boveda_Costilla").inst.Transparency == 1, "foso estado 3: techo de fieltro")
CL.Foso.estado(lobby, 4)
check(inst(lobby.foso, "Techo_Fieltro").inst.Transparency == 1 and inst(lobby.foso, "Boveda_Costilla").inst.Transparency < 1 and inst(lobby.foso, "Estrella").inst.Transparency < 1, "foso estado 4: el fieltro se derrite, bóveda de estrellas")
check(not inst(lobby.foso, "Puerta_Hoja").vis and inst(lobby.foso, "Muro_Falso").vis, "sin plano: muro liso")
local far = lobby.foso.porLista.faroles
CL.Foso.farol(lobby, 15, true); check(far[15][1].luces ~= nil and inst(lobby.foso, "Farol_Cuerpo").inst.Material ~= "Neon", "farol 1 sigue apagado"); local c15 = nil
for _, r in far[15] do if r.d.name:find("Farol_Cuerpo") then c15 = r end end
check(c15 ~= nil and c15.inst.Material == "Neon" and c15.luces[1].Enabled, "farol 15 encendido")
CL.Foso.plano(lobby, true)
local hoja = inst(lobby.foso, "Puerta_Hoja")
check(hoja.vis and not inst(lobby.foso, "Muro_Falso").vis and inst(lobby.foso, "Pasillo_Suelo").vis and inst(lobby.foso, "Plano_Papel").vis, "con plano: puerta, pasillo y plano en el atril")
local h0 = loc(lobby.foso, hoja)
CL.Foso.puerta(lobby, 1); check(cerca(loc(lobby.foso, hoja).Y, h0.Y + DF.PUERTA.dy) and cerca(loc(lobby.foso, hoja).Z, h0.Z), "puerta abierta: sube dy")
local pauta = insts(lobby.foso, "Puerta_Pauta")[1]; check(cerca(loc(lobby.foso, pauta).Y, pauta.d.center[2] + DF.PUERTA.dy), "las pautas suben con la hoja")
CL.Foso.puerta(lobby, 0); check(cerca(loc(lobby.foso, hoja).Y, h0.Y), "puerta cerrada")
local conP = CL.Foso.animarPuerta(lobby, true); t0 = os.clock(); while os.clock() - t0 < 0.01 do end
check(conP ~= nil, "animarPuerta devuelve conexión"); CL.Foso.puerta(lobby, 0)
check(inst(lobby.foso, "Suelo_Losa").inst.CanCollide and inst(lobby.foso, "Escalon").inst.CanCollide == true, "suelo y escalones con colisión")
check(not inst(lobby.foso, "Estrella").inst.CanCollide and not inst(lobby.foso, "Juego_Ficha").inst.CanCollide, "decorado sin colisión")
-- eco
CL.abrir(lobby, "eco", true); CL.Eco.estado(lobby, 4)
check(visibles(lobby.eco) > 800, "eco abierto " .. visibles(lobby.eco))
check(inst(lobby.eco, "Mural7_Lienzo").vis and not inst(lobby.eco, "Mural7_Fondo").vis and inst(lobby.eco, "Campana_Cupula").inst.Color ~= "#E2B84A", "sin Final B: mural 7 cubierto y campana de fieltro")
local pg = lobby.eco.porLista.paginas
local function pagina(n) for _, r in pg[n] do if esNombre(r.d.name, "Atril_Pagina") then return r end end; error("sin página") end
check(pagina(4).inst.Material ~= "Neon" and not pagina(4).luces[1].Enabled, "atril 4 vacío")
CL.Eco.pagina(lobby, 4, true); check(pagina(4).inst.Material == "Neon" and pagina(4).luces[1].Enabled and pagina(5).inst.Material ~= "Neon", "página 4 colocada")
local renglones = 0; for _, r in pg[4] do if esNombre(r.d.name, "Atril_Renglon") and r.vis then renglones += 1 end end
check(renglones == 3, "los 3 renglones de la página 4 aparecen")
CL.Eco.finalB(lobby, true)
check(not inst(lobby.eco, "Mural7_Lienzo").vis and inst(lobby.eco, "Mural7_Fondo").vis and inst(lobby.eco, "Campana_Badajo").vis and inst(lobby.eco, "Atril_Director").vis, "Final B: mural 7, badajo y atril del director")
local cup = {}; for _, r in lobby.eco.porRol.campana do if esNombre(r.d.name, "Campana_Cupula") and r.vis then table.insert(cup, r) end end
check(#cup == 1 and cup[1].inst.Color == "#E2B84A", "una sola cúpula visible: la dorada")
local ca = insts(lobby.eco, "Campana_Cadena")[1]; local cp = loc(lobby.eco, ca)
CL.Eco.campana(lobby, 6); CL.Eco.campana(lobby, 0); check(cerca(loc(lobby.eco, ca).Y, cp.Y) and cerca(loc(lobby.eco, ca).Z, cp.Z), "campana(0) deja la campana en reposo")
local an = lobby.eco.porRol.anillo[1]; check(an.inst.Transparency == 1, "anillos del eco ocultos"); CL.Eco.anillos(lobby, true); check(an.inst.Transparency < 1, "anillos del eco visibles")

-- 6. aplicarProgreso extremo a extremo (mismo resultado que los esperados de Python)
local lb = CL.construir(CFrame.new(0, 0, 0), workspace)
local casos = {
	{ p = progreso(nil), z = { muelle = 0, foso = 0, eco = 0 }, estado = 0 },
	{ p = progreso("concertino_mediodia"), estado = 2 },
	{ p = progreso("concertino_atardecer"), estado = 3 },
	{ p = progreso("concertino_foso", { "plano" }, 15), estado = 4 },
	{ p = progreso("la_ultima_nota", TODAS, 15), estado = 5 },
}
for i, c in casos do
	local e = CL.aplicarProgreso(lb, c.p, S)
	check(e.estado == c.estado and lb.progreso == e, "aplicarProgreso estado " .. c.estado)
	for k, abre in { muelle = "zona_muelle", mirador = "zona_mirador", foso = "zona_foso", eco = "zona_camara_eco" } do
		check(lb[k].ctx.abierta == (e.abiertas[abre] == true) and lb[k].ctx.estado == c.estado, "ctx " .. k .. " caso " .. i)
	end
	if i == 1 then check(visibles(lb.muelle) == 0 and visibles(lb.foso) == 0 and visibles(lb.eco) == 0, "caso 1: cerradas") end
end
-- cruza el último caso (todo abierto, Final B) con el cálculo Python equivalente
local fin = { eco = nil :: any }
for _, e in EXPECT do if e.zona == "eco" and e.estado == 5 and e.flags.finalb and e.vis > 0 and next(e.mostrar) == nil then fin.eco = e end end
check(fin.eco ~= nil and visibles(lb.eco) == fin.eco.vis and luces(lb.eco) == fin.eco.luz, "aplicarProgreso final: cámara del Eco idéntica a Python (" .. visibles(lb.eco) .. " visibles)")
local fF = nil
for _, e in EXPECT do if e.zona == "foso" and e.estado == 5 and e.items.faroles and cuenta(e.items.faroles) == 15 and e.ocultar.tapon then fF = e end end
check(fF ~= nil and visibles(lb.foso) == fF.vis and luces(lb.foso) == fF.luz, "aplicarProgreso final: Foso idéntico a Python con 15 faroles (" .. visibles(lb.foso) .. ")")
check(lb.foso.ctx.puerta == 1 and not inst(lb.foso, "Pasillo_Tapon").vis, "plano: puerta abierta y tapón del pasillo fuera (la Cámara está abierta)")
local lc = CL.construir(CFrame.new(0, 0, 0), workspace); CL.aplicarProgreso(lc, progreso("concertino_foso", { "plano" }, 3), S)
check(inst(lc.foso, "Pasillo_Tapon").vis == false, "plano abre la Cámara y el tapón se quita")
local ld = CL.construir(CFrame.new(0, 0, 0), workspace); CL.aplicarProgreso(ld, progreso("concertino_atardecer", nil, 3), S)
check(inst(ld.foso, "Muro_Falso").vis and not inst(ld.foso, "Puerta_Hoja").vis and ld.foso.ctx.puerta == 0, "sin plano: muro falso")

-- 7. composición
local C = L.COMPOSICION
local lc2 = CL.construir(CFrame.new(0, 0, 0), workspace)
local b = lc2.foso.marco * Vector3.new(AF.Trampilla_Foso_Base.pos[1], AF.Trampilla_Foso_Base.pos[2], AF.Trampilla_Foso_Base.pos[3])
check(cerca(b.X, -11) and cerca(b.Y, 2.74) and cerca(b.Z, -9.5), "Trampilla_Foso_Base del Foso = Trampilla_Foso del Escenario (Lobby 1): " .. b.X .. "," .. b.Y .. "," .. b.Z)
local pe = lc2.foso.marco * Vector3.new(AF.Pasillo_Eco_Fin.pos[1], AF.Pasillo_Eco_Fin.pos[2], AF.Pasillo_Eco_Fin.pos[3])
local ee = lc2.eco.marco * Vector3.new(AE.Eco_Entrada.pos[1], AE.Eco_Entrada.pos[2], AE.Eco_Entrada.pos[3])
check(cerca(pe.X, ee.X) and cerca(pe.Y, ee.Y) and cerca(pe.Z, ee.Z), "la Cámara del Eco encaja en el pasillo del Foso")
local dirM = lc2.mirador.marco:VectorToWorldSpace(Vector3.new(0, 0, -1))
local tx, tz = 0 - lc2.mirador.marco.p.X, -85 - lc2.mirador.marco.p.Z
local ln = math.sqrt(tx * tx + tz * tz)
check((dirM.X * tx + dirM.Z * tz) / ln > 0.999, "el Mirador mira al Calderón (0, 42, -85)")
local dirU = lc2.muelle.marco:VectorToWorldSpace(Vector3.new(0, 0, 1))
check(dirU.X > 0.99, "el Muelle mira a la plaza (+Z local = +X mundo)")

print(string.format("lobby2: %d comprobaciones, %d fallas", checks, fails))
if fails > 0 then error("fallas: " .. fails) end
