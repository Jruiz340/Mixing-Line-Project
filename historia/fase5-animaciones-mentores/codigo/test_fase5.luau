-- Prueba pura (sin Roblox) de la Fase 5: clips de mentores/Lucero/Pinta, 25 despertares de golem e índice completo de escenas.  Ejecutar: luau test_fase5.luau
local Idx = require("./roblox/EscenasClips")
local errores = 0
local function err(s) errores += 1; print("ERROR: " .. s) end
local function aviso(s) print("(aviso) " .. s) end
local cache: { [string]: any } = {}
local function modulo(nombre: string): any
	if cache[nombre] == nil then
		local ruta = nombre:match("^sombra_") and ("../animaciones-sombra/roblox/Clips/" .. nombre) or ("./roblox/Clips/" .. nombre)
		local ok, m = pcall(require, ruta)
		cache[nombre] = ok and m or false
		if not ok then aviso("no se pudo cargar " .. ruta) end
	end
	return cache[nombre]
end
local function resolver(C: any, nombre: string): any
	local c = C.clips[nombre]
	if type(c) == "string" then c = C.clips[c] end
	return c
end
local okM, MD = pcall(require, "../personajes-mentores/roblox/MentoresData")
local okG, GD = pcall(require, "../../mixing-line-v4/golems/roblox/GolemsData")
if not okM then aviso("MentoresData no cargable: no se comprueban los grupos de mentores") end
if not okG then aviso("GolemsData no cargable: no se comprueban los grupos de golems") end
local function revisar(modulo_: string, clave: string, c: any, datos: any, etiqueta: string)
	if c.dur < 0.5 or c.dur > 16 then err(etiqueta .. ": duración rara " .. c.dur) end
	for g, chs in c.pistas do
		if datos and datos[clave] and not datos[clave].pivots[g] then err(etiqueta .. ": grupo sin pivote " .. g) end
		for ch, tr in chs do
			local last = -1
			for _, t in tr.t do if t < last - 1e-6 or t < -1e-6 or t > 1 + 1e-6 then err(etiqueta .. ": tiempos " .. g .. "." .. ch) break end last = t end
		end
	end
end
-- 1) clips nuevos de los mentores, Pinta y Lucero (lista = la de _gen/clips_historia_m.py)
local GEN = { "aplaudir", "mirar_al_cielo", "bajar_la_cabeza", "escuchar_atento" }
local function con(l: { string }): { string } local r = table.clone(l); for _, g in GEN do table.insert(r, g) end return r end
local NUEVOS = {
	concha = con({ "asomar_de_la_concha", "cerrar_la_concha", "chisss", "buscar_pagina", "contar_con_la_mano", "ya_casi", "salir_de_la_concha", "ver_la_funcion_de_frente", "coser_el_compas", "leer_la_nota" }),
	tarabita = con({ "llamar_a_montar", "escuchar_el_cable", "presentar_cabina", "frenar_cabina" }),
	diapason = con({ "pie_en_la_proa", "golpear_la_bota", "afinar_el_mar", "decir_con_pena", "quedarse_mirando_el_mar" }),
	cantera = con({ "toques_tac", "golpe_unico", "invitar_a_bajar" }),
	barlovento = con({ "hoy_sopla_del_sur", "entregar_la_bufanda" }),
	pinta = { "posarse_en_la_mano", "esconderse_en_el_afro", "apagarse", "zumbido_que_se_apaga", "zumbar_a_ritmo", "volver_a_brillar", "asustarse", "aplaudir_con_alas" },
	lucero = con({ "sentada_en_la_fuente", "levantarse_y_senalar", "asombro", "llamar_a_la_linea", "leer_cartel", "mirar_al_suelo", "preguntar", "entender_toques", "intentar_cantar", "cantar_sigue", "cantar_la_ultima_nota", "terminar_la_nota", "quieta_en_el_silencio", "recibir_la_batuta", "ofrecer_la_mano", "cubrir_a_pinta" }),
}
NUEVOS.lucero_muda = NUEVOS.lucero
local nMentores = 0
for pj, lista in NUEVOS do
	local C = modulo("mentor_" .. pj)
	if not C then err("falta módulo mentor_" .. pj) continue end
	for _, n in lista do
		local c = resolver(C, n)
		if not c then err(pj .. ": falta clip " .. n) continue end
		nMentores += 1; revisar("mentor_" .. pj, "mentor_" .. pj, c, okM and (MD :: any) or nil, pj .. "." .. n)
	end
end
if resolver(modulo("mentor_pinta"), "posarse_en_la_mano").meta.siguiente ~= "sentado" then err("pinta: siguiente de posarse_en_la_mano") end
if resolver(modulo("mentor_concha"), "asomar_de_la_concha").meta.siguiente ~= "idle" then err("concha: siguiente de asomar_de_la_concha") end
for pj, a in { concha = { "salir", "coser", "silencio", "faltan" }, tarabita = { "montar", "vean_pues" }, diapason = { "proa", "afinar_mar" }, cantera = { "toques", "golpe" }, barlovento = { "viento_sur", "dar_bufanda" }, pinta = { "posarse", "gris", "ritmo" }, lucero = { "fuente", "ultima_nota" }, lucero_muda = { "fuente", "silencio_4s" } } do
	for _, n in a do if not resolver(modulo("mentor_" .. pj), n) then err(pj .. ": alias roto " .. n) end end
end
-- 2) los 25 despertares de golem: existen, suben desde la estatua y terminan en neutro
local nG, durG = 0, {}
for _, k in Idx.ORDEN_GOLEMS do
	local C = modulo("golem_" .. k)
	if not C then err("falta módulo golem_" .. k) continue end
	local c = resolver(C, "despertar_historia")
	if not c then err("golem " .. k .. ": falta despertar_historia") continue end
	nG += 1; revisar("golem_" .. k, "golem_" .. k, c, okG and (GD :: any) or nil, "golem_" .. k .. ".despertar_historia")
	durG[k] = c.dur
	if c.meta.siguiente ~= "idle" then err(k .. ": siguiente") end
	for g, chs in c.pistas do
		for ch, tr in chs do
			local v = tr.v[#tr.v]
			local tol = (ch:sub(1, 1) == "r") and 0.6 or 0.5
			if math.abs(v) > tol and not (g == "body" and ch == "py") then err(string.format("golem_%s.despertar_historia: %s.%s no termina en neutro (%.2f)", k, g, ch, v)) end
		end
	end
	for _, n in { "estatua", "despertar_estatua", "feliz", "idle", "saludar", "explicar" } do if not resolver(C, n) then err(k .. ": falta " .. n) end end
end
-- 3) índice completo: cada pista apunta a un clip real y cabe en la escena
local function modulo_de(pj: string): string
	local m = Idx.REPARTO[pj]
	if m then return m end
	if pj:sub(1, 6) == "golem:" then return "golem_" .. pj:sub(7) end
	return ""
end
local function revisarEscena(id: string, e: any, tag: string): number
	local fin, nPistas = 0, 0
	for _, p in e.pistas do
		if p.t < 0 or p.t > e.dur + 1e-6 then err(tag .. ": t fuera de la escena " .. p.t) end
		if p.tipo == "evento" then continue end
		nPistas += 1
		local m = modulo_de(p.pj)
		if m == "" then err(tag .. ": personaje desconocido " .. tostring(p.pj)) continue end
		local Cm = modulo(m)
		if not Cm then continue end
		local c = resolver(Cm, p.clip)
		if not c then err(tag .. ": " .. p.pj .. " no tiene el clip " .. p.clip) continue end
		local ritmo = p.ritmo or 1
		if p.tipo == "accion" and not c.bucle and not p.bucle then
			local e_ = p.t + c.dur/ritmo
			if p.hasta then e_ = math.min(e_, p.hasta) end
			if e_ > e.dur + 0.05 then err(string.format("%s: %s.%s termina en %.1f s > escena %d s", tag, p.pj, p.clip, e_, e.dur)) end
			if e_ > fin then fin = e_ end
		end
		if p.tipo == "base" and p.vel and not (c.meta and c.meta.velocidad) then err(tag .. ": clip base sin velocidad " .. p.clip) end
	end
	return fin
end
local nEsc, nPistas = 0, 0
for _, id in Idx.ORDEN do
	local e = Idx.ESCENAS[id]
	if not e then err("falta escena " .. id) continue end
	nEsc += 1; nPistas += #e.pistas
	if e.plantilla then
		for _, k in Idx.ORDEN_GOLEMS do
			local v = Idx.DESPERTAR[k]
			if not v then err("falta variante C04:" .. k) continue end
			if v.dur > 15 or v.dur < 8 then err("C04:" .. k .. " dur " .. v.dur) end
			nPistas += #v.pistas
			revisarEscena(id, v, "C04:" .. k)
		end
		continue
	end
	local fin = revisarEscena(id, e, id)
	print(string.format("%-3s dur=%2d s  pistas=%3d  último clip puntual termina a %.1f s", id, e.dur, #e.pistas, fin))
end
for pj, m in Idx.MUDOS do for k, n in m do if not resolver(modulo("sombra_" .. pj), n) then err("MUDOS." .. pj .. "." .. k .. " -> " .. n) end end end
local ordenado = true
for i, k in Idx.ORDEN_GOLEMS do if Idx.GOLEMS[k].cap ~= i then ordenado = false end end
if not ordenado then err("ORDEN_GOLEMS no sigue los capítulos 1..25") end
local mx, mn = 0, 99
for _, d in durG do mx = math.max(mx, d); mn = math.min(mn, d) end
print(string.format("clips nuevos de mentores/Pinta/Lucero verificados: %d · despertares de golem: %d (%.1f–%.1f s) · escenas: %d · pistas: %d (con las 25 variantes de C04)", nMentores, nG, mn, mx, nEsc, nPistas))
print(errores == 0 and "TODO BIEN" or ("ERRORES: " .. errores))
