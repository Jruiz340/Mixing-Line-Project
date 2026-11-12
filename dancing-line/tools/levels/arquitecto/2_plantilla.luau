--[[
	Arquitecto 2 — PLANTILLA DE CUADERNO (11/11/2026).

	Lee un guion válido y escribe un borrador en:
	  tools/levels/arquitecto/borradores/<Id>.luau

	ESE borrador, al ejecutarse, escribe DATOS en:
	  tools/ver/salida/<Id>.luau
	NUNCA en src/ReplicatedStorage/DancingLine/Levels/ (código del juego).

	Así Claude puede iterar con tira + linter sin tocar los niveles oficiales.
	Cuando el dueño apruebe, se cambia a mano el `out` / se promueve el nivel.

	Uso, desde dancing-line:
	  lune run tools/levels/arquitecto/1_validar.luau guiones/X.json
	  lune run tools/levels/arquitecto/2_plantilla.luau guiones/X.json
	  lune run tools/levels/arquitecto/borradores/X.luau
	  lune run tools/ver/tira.luau tools/ver/salida/X.luau
	  lune run tools/levels/arquitecto/3_linter.luau guiones/X.json tools/ver/salida/X.luau
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local Lib = require("./lib")

local function fmtRgb(c)
	if type(c) ~= "table" then
		return "{ 200, 200, 200 }"
	end
	return string.format("{ %d, %d, %d }", c[1], c[2], c[3])
end

local function fmtList(list)
	if type(list) ~= "table" or #list == 0 then
		return "{}"
	end
	local parts = {}
	for _, v in ipairs(list) do
		if type(v) == "number" then
			table.insert(parts, tostring(v))
		else
			table.insert(parts, string.format("%q", tostring(v)))
		end
	end
	return "{ " .. table.concat(parts, ", ") .. " }"
end

local function esc(s)
	return (string.gsub(tostring(s or ""), "\\", "\\\\"):gsub("\"", "\\\""):gsub("\n", " "))
end

local path = Lib.argPath("guiones/_ejemplo_caravana.json")
local g, resolved = Lib.loadGuion(path)
print("Guion: " .. resolved)
local report = Lib.validate(g)
if not Lib.printReport(report, "Plantilla · validar") then
	print("No escribo plantilla con errores. Arregla el guion.")
	process.exit(1)
end

local id = g.id
local escala = g.escala or "winter"
local width = (escala == "winter" or escala == "banco") and Lib.WINTER.width or 8
local audio = g.audio or {}
local bpm = audio.bpm
local offset = audio.offset or 0
local spb = audio.spb
local minSpeed = (escala == "banco") and 10 or 28
local outDatos = "tools/ver/salida/" .. id .. ".luau"
local outBorrador = "tools/levels/arquitecto/borradores/" .. id .. ".luau"

-- endBeat
local endBeat = 8
for _, sec in ipairs(g.secciones) do
	if type(sec.b1) == "number" then
		endBeat = math.max(endBeat, sec.b1)
	end
end

local lines = {}
local function W(s)
	table.insert(lines, s)
end

W("--[[")
W("\tBORRADOR del arquitecto — " .. id)
W("\tGenerado desde: " .. resolved)
W("\tNO es un nivel oficial. Al correr escribe: " .. outDatos)
W("\tNO escribe en src/.../Levels/ (protegido a propósito).")
W("")
W("\tViaje: " .. esc(g.viaje or (g.preguntas and g.preguntas["1_viaje"]) or ""))
W("\tEscala: " .. escala .. " (width=" .. width .. ")")
W("")
W("\tUso:")
W("\t  lune run " .. outBorrador)
W("\t  lune run tools/ver/tira.luau " .. outDatos)
W("\t  lune run tools/levels/arquitecto/3_linter.luau " .. path .. " " .. outDatos)
W("]]")
W("")
W("local Kit = require(\"../../../lib/LevelKit\")")
W("local LevelProps = require(\"../../../lib/LevelProps\")")
W("local Vida = require(\"../Vida\")")
W("")
W("----------------------------------------------------------------------")
W("-- Ritmo (mapeo del dueño si existe; si no, taps del guion)")
W("----------------------------------------------------------------------")
W("")

if type(g.mapeo) == "string" and g.mapeo ~= "" then
	W("local MAP = Kit.loadMap(\"" .. esc(g.mapeo) .. "\")")
	W("local TAPS = Kit.tapsFromSeconds(MAP.taps, " .. bpm .. ", " .. offset .. ")")
	W("-- NO editar los giros del mapeo. Saltos/caídas solo si caben.")
else
	local taps = g.taps or {}
	W("local TAPS = " .. fmtList(taps))
	if #taps < 8 then
		W("-- TODO: rellenar TAPS en golpes, o mejor: pide mapeo al dueño y pon g.mapeo")
	end
end

W("")
W("local CREAM = { 253, 242, 224 }")
W("")
W("local SECTIONS = {")
for i, sec in ipairs(g.secciones) do
	local rs = (sec.route and sec.route.style) or "path"
	local mesa = sec.mesa or {}
	local pal = sec.paleta or {}
	local pathColor = pal.path or { 253, 242, 224 }
	W(string.format("\t{ -- %d. %s — %s", i, sec.id, esc(sec.titulo or sec.id)))
	W(string.format("\t\tid = %q, pal = { sky = %s, cap = %s, body = %s }, b0 = %s, b1 = %s, form = %q,",
		sec.id,
		fmtRgb(pal.sky),
		fmtRgb(pal.cap or pal.water),
		fmtRgb(pal.body or pal.cap or { 160, 140, 120 }),
		tostring(sec.b0),
		tostring(sec.b1),
		sec.form or "rise"))
	-- route
	if rs == "planks" then
		W(string.format("\t\troute = { style = \"planks\", tile = { %s, %s }, mat = \"WoodPlanks\", thick = 0.8 },",
			fmtRgb(pathColor), fmtRgb(pal.cap or pathColor)))
	elseif rs == "path" then
		W(string.format("\t\troute = { style = \"path\", color = %s },", fmtRgb(pathColor)))
	else
		W(string.format("\t\troute = { style = %q, color = %s },", rs, fmtRgb(pathColor)))
	end
	-- mesa
	if mesa.style == "lake" then
		W("\t\tmesa = { style = \"lake\" },")
	elseif mesa.style then
		local mw = mesa.width or ((escala == "winter" or escala == "banco") and 6 or 14)
		W(string.format("\t\tmesa = { style = %q, cap = %s, body = %s, width = %s },",
			mesa.style, fmtRgb(pal.cap or { 180, 180, 160 }), fmtRgb(pal.body or { 140, 120, 100 }), tostring(mw)))
	else
		local mw = mesa.width or ((escala == "winter" or escala == "banco") and 6 or 14)
		W(string.format("\t\tmesa = { cap = %s, body = %s, width = %s },",
			fmtRgb(pal.cap or { 180, 180, 160 }), fmtRgb(pal.body or { 140, 120, 100 }), tostring(mw)))
	end
	W(string.format("\t\t-- se_mira: %s", esc(sec.se_mira)))
	W(string.format("\t\t-- momento: %s", esc(sec.momento)))
	W(string.format("\t\t-- vocabulario: %s", table.concat(sec.vocabulario or {}, ", ")))
	if sec.vida then
		W(string.format("\t\t-- vida: ritmo=%s heroe=%s suceso=%s | %s",
			tostring(sec.vida.ritmo), tostring(sec.vida.heroe), tostring(sec.vida.suceso), esc(sec.vida.nota or "")))
	end
	W("\t},")
end
W("}")
W("")
W("local L = Kit.begin({")
W(string.format("\tid = %q, bpm = %s, offset = %s, spb = %s, minSpeed = %s,", id, tostring(bpm), tostring(offset), tostring(spb), tostring(minSpeed)))
W(string.format("\twidth = %s, depth = 3, drop = 10, seed = 7,", tostring(width)))
W("\ttaps = TAPS, endBeat = " .. tostring(endBeat) .. ", sections = SECTIONS,")
W("})")
W("local V, at, beat, levelAt, part = L.V, L.at, L.beat, L.levelAt, L.part")
W("local Props = LevelProps.bind(L)")
W("")
W("-- Cámara por escena (del guion; raw=true como en el banco Winter)")
W("do")
W("\tlocal keys = {}")
for _, sec in ipairs(g.secciones) do
	local cam = sec.camara or { fov = 52, offset = { -16, 24, -16 } }
	local off = cam.offset or { -16, 24, -16 }
	W(string.format("\ttable.insert(keys, { b = %s, fov = %s, offset = { %s, %s, %s }, blend = 1, roll = %s, raw = true })",
		tostring(sec.b0),
		tostring(cam.fov or 52),
		tostring(off[1]), tostring(off[2]), tostring(off[3]),
		tostring(cam.roll or 0)))
end
W("\tL.camera(keys)")
W("end")
W("")
W("L.route()")
W("L.mesas({ sink = " .. ((escala == "winter" or escala == "banco") and "18" or "26") .. " })")
W("L.backdrop()")
W("L.ambientAnim = L.RISE_NEAR")
W("")
W("----------------------------------------------------------------------")
W("-- VIDA (animación fluida del guion). Ver arquitecto/ANIMACIONES.md")
W("----------------------------------------------------------------------")
W("do")
W("\tlocal plans = {}")
for i, sec in ipairs(g.secciones) do
	W(string.format("\t-- %d. %s", i, sec.id))
	-- Inline plans from Vida.plansFromSeccion logic in generator
	local v = sec.vida or {}
	local function emit(kind, extraComment)
		if kind and kind ~= "ninguno" and kind ~= "crumble" then
			W(string.format("\ttable.insert(plans, { kind = %q, b0 = %s, b1 = %s, beat = %s, color = SECTIONS[%d].pal.cap, name = %q })",
				kind,
				tostring(sec.b0),
				tostring(sec.b1),
				tostring(sec.b0 + (sec.b1 - sec.b0) * 0.45),
				i,
				(sec.vocabulario and sec.vocabulario[1]) or sec.id))
			if extraComment then
				W("\t-- " .. extraComment)
			end
		elseif kind == "crumble" then
			W(string.format("\t-- TODO crumble: bridges={{b0=%s,b1=%s,crumble=true}} en Kit.begin (sección %s)",
				tostring(sec.b0 + 4), tostring(sec.b1 - 4), sec.id))
		end
	end
	if v.nota then
		W(string.format("\t-- %s", esc(v.nota)))
	end
	emit(v.ritmo)
	emit(v.heroe)
	emit(v.suceso)
end
W("\tVida.apply(L, plans)")
W("end")
W("L.ambientAnim = nil")
W("")
W("----------------------------------------------------------------------")
W("-- Decorado extra (RELLENAR): vocabulario corto, grupos, vacío")
W("-- Regla: si no cuenta la historia, no va. Nada \"por turnos\".")
W("----------------------------------------------------------------------")
W("")
for i, sec in ipairs(g.secciones) do
	W(string.format("-- %d. %s — mirar: %s | momento: %s", i, sec.id, esc(sec.se_mira), esc(sec.momento)))
	W("-- (La vida ya se aplicó arriba; aquí solo props que CUENTEN)")
	W("")
end

W("L.startMarker()")
W("-- Diamantes / coronas: colocar cuando el ritmo y el guion estén firmes")
W("do")
W("\tlocal f = L.finishPos")
W("\tpart({ n = \"Meta\", p = V(f.X, levelAt(L.trace.t) + 1, f.Z), s = V(L.WIDTH, 2, L.WIDTH), c = { 255, 210, 120 }, tr = 1, a = { Finish = true } })")
W("end")
W("L.cameraKeys()")
W("do")
W("\tlocal keys = {}")
for _, sec in ipairs(g.secciones) do
	local sky = (sec.paleta and sec.paleta.sky) or { 220, 220, 220 }
	W(string.format("\ttable.insert(keys, { b = %s, fog = %s, ambient = %s, blend = 0.8, bloom = 0.25, sat = 0.05 })",
		tostring(sec.b0), fmtRgb(sky), fmtRgb(sky)))
end
W("\tL.skyKeys(keys)")
W("end")
W("")
W("local length = L.verify({ quick = true })")
W("L.percentLabels(length)")
W("")
W("L.write({")
W(string.format("\tname = %q, subtitle = %q, length = length,", esc(g.name), esc(g.subtitle or "")))
W(string.format("\taudio = %q, theme = \"default\", world = \"primavera\", order = 90,", tostring(audio.audioId or "")))
W(string.format("\tout = %q,", outDatos))
W("\theader = {")
W(string.format("\t\t%q,", "Borrador arquitecto: " .. id .. " (NO oficial; out en tools/ver/salida)."))
W(string.format("\t\t%q,", "Viaje: " .. esc(g.viaje or "")))
W(string.format("\t\t%q,", "Escala: " .. escala .. ". Mirar con tira antes de enseñar."))
W("\t},")
W("})")
W("print(\"OK borrador → " .. outDatos .. "\")")
W("print(\"Siguiente: lune run tools/ver/tira.luau " .. outDatos .. "\")")

Lib.ensureDir("tools/levels/arquitecto/borradores")
Lib.ensureDir("tools/ver/salida")

if fs.isFile(outBorrador) then
	print("AVISO: ya existía " .. outBorrador .. " — lo sobrescribo (solo borrador del arquitecto).")
end
fs.writeFile(outBorrador, table.concat(lines, "\n") .. "\n")
print("Escrito: " .. outBorrador)
print("Al ejecutarlo escribirá SOLO: " .. outDatos)
print("(No toca src/.../Levels/)")
print("")
print("Siguiente:")
print("  lune run " .. outBorrador)
print("  lune run tools/ver/tira.luau " .. outDatos)
print("  lune run tools/levels/arquitecto/3_linter.luau " .. path .. " " .. outDatos)
