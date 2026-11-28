-- Prueba pura (sin Roblox) de la Fase 4: clips nuevos + índice de escenas.  Ejecutar: luau test_historia.luau
local Idx = require("./roblox/EscenasClips")
local Data = require("./roblox/PersonajesHistoriaData")
local errores = 0
local function err(s) errores += 1; print("ERROR: " .. s) end
local cache: { [string]: any } = {}
local function clips(pj: string): any
	if cache[pj] == nil then cache[pj] = require("./roblox/Clips/sombra_" .. pj) end
	return cache[pj]
end
local function resolver(C: any, nombre: string): any
	local c = C.clips[nombre]
	if type(c) == "string" then c = C.clips[c] end
	return c
end
-- 1) clips nuevos por personaje: existen, duración razonable, pistas con grupos existentes y tiempos ordenados
local NUEVOS = {
	sordina = { "mirar_reloj", "bajar_telon_a_medias", "bajar_telon_despacio", "sonreir_al_silencio", "manos_en_la_cabeza", "mirar_a_lucero", "acercar_dedo", "quedate", "pedir_perdon", "alejarse_lento", "girar_hacia_la_plaza", "idle_vigilante", "caer_la_capa", "apagar_dudando", "para_que_terminar", "sentir_el_final", "soltar_apagavelas", "inclinar_cono", "sentarse_en_la_butaca", "sentado_escuchando", "llorar_pausa", "tomar_la_batuta", "dirigir_silencio", "shhh", "apagar", "escuchar" },
	batuta = { "dirigir_acorde_final", "acorde_sostenido", "corte_de_golpe", "no_se_apaga", "dar_la_entrada", "silencio_de_corchea", "abrir_los_ojos", "agradecer", "entregar_batuta", "decir_sabio", "mirar_al_cielo", "mirar_a_la_linea", "tender_la_batuta", "observar_silencio", "aplaudir", "marcar_compas", "abrir_mangas" },
	batuta_dormida = { "latido_dorado", "despertar_estatua", "estatua" },
	raso = { "arrastrar_trapo", "mirar_curioso", "idle_vigilar", "estremecerse", "deshacerse_en_pelusa", "cubrir" },
	plomo = { "arrastrar_trapo", "mirar_curioso", "idle_vigilar", "estremecerse", "deshacerse_en_pelusa", "aplastar_paso", "cansarse", "cubrir" },
	polilla = { "arrastrar_trapo", "mirar_curioso", "idle_vigilar", "estremecerse", "deshacerse_en_pelusa", "volar_en_circulo", "aletear_fuerte", "comer_color" },
}
local nClips = 0
for pj, lista in NUEVOS do
	local C = clips(pj); local d = Data["sombra_" .. pj]
	for _, n in lista do
		local c = resolver(C, n)
		if not c then err(pj .. ": falta clip " .. n) continue end
		nClips += 1
		if c.dur < 0.5 or c.dur > 14 then err(pj .. "." .. n .. ": duración rara " .. c.dur) end
		for g, chs in c.pistas do
			if not d.pivots[g] then err(pj .. "." .. n .. ": grupo sin pivote " .. g) end
			for ch, tr in chs do
				local last = -1
				for _, t in tr.t do if t < last - 1e-6 or t < -1e-6 or t > 1 + 1e-6 then err(pj .. "." .. n .. ": tiempos " .. g .. "." .. ch) break end last = t end
			end
		end
	end
end
-- aliases nuevos
for pj, a in { sordina = { "telon", "perdon", "dedo", "llorar", "reloj", "capa", "apagavelas", "reverencia" }, batuta = { "entrada", "silencio_corchea", "gracias", "ovacion", "despertar_directora", "dirigir_final", "ofrecer" }, raso = { "pelusa", "irse", "asustarse" }, plomo = { "pisar", "pelusa" }, polilla = { "revolotear", "pelusa" } } do
	for _, n in a do if not resolver(clips(pj), n) then err(pj .. ": alias roto " .. n) end end
end
if resolver(clips("sordina"), "sentarse_en_la_butaca").meta.siguiente ~= "sentado_escuchando" then err("sordina: siguiente de sentarse_en_la_butaca") end
-- 2) índice: cada pista apunta a un clip real y cabe en la escena
local nPistas, nExt = 0, 0
for _, id in Idx.ORDEN do
	local e = Idx.ESCENAS[id]
	local fin = 0
	for _, p in e.pistas do
		if p.t < 0 or p.t > e.dur then err(id .. ": t fuera de la escena " .. p.t) end
		if p.tipo == "evento" then continue end
		nPistas += 1
		if p.externo then
			nExt += 1
			local ok, C = pcall(require, "../personajes-mentores/roblox/Clips/mentor_" .. (e.externo and e.externo[p.pj] or p.pj):gsub("^mentor_", ""))
			if not ok then print("(aviso) externo no cargable: " .. tostring(p.pj)) elseif not resolver(C, p.clip) then err(id .. ": clip externo inexistente " .. p.pj .. "." .. p.clip) end
			continue
		end
		if not Idx.REPARTO[p.pj] then err(id .. ": personaje desconocido " .. tostring(p.pj)) continue end
		local c = resolver(clips(p.pj), p.clip)
		if not c then err(id .. ": " .. p.pj .. " no tiene el clip " .. p.clip) continue end
		local ritmo = p.ritmo or 1
		if p.tipo == "accion" and not c.bucle and not p.bucle then
			local e_ = p.t + c.dur/ritmo
			if p.hasta then e_ = math.min(e_, p.hasta) end
			if e_ > e.dur + 0.05 then err(string.format("%s: %s.%s termina en %.1f s > escena %d s", id, p.pj, p.clip, e_, e.dur)) end
			if e_ > fin then fin = e_ end
		end
		if p.tipo == "base" and p.vel then
			local v = c.meta and c.meta.velocidad
			if not v then err(id .. ": clip base sin velocidad " .. p.clip) end
		end
	end
	print(string.format("%-3s dur=%2d s  pistas=%2d  último clip puntual termina a %.1f s", id, e.dur, #e.pistas, fin))
end
for pj, m in Idx.MUDOS do for k, n in m do if not resolver(clips(pj), n) then err("MUDOS." .. pj .. "." .. k .. " -> " .. n) end end end
print(string.format("clips nuevos verificados: %d · pistas con clip: %d (externas %d) · escenas: %d", nClips, nPistas, nExt, #Idx.ORDEN))
if errores == 0 then print("TODO BIEN") else print("ERRORES: " .. errores) end
