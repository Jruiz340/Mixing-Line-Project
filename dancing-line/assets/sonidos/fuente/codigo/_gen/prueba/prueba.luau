local fallos = 0
local function ok(c, msg) if c then print("  ✓ " .. msg) else print("  ✗ " .. msg); fallos += 1 end end
local GCFG = require({ __mod = "GolemSonidosConfig" })
local ACFG = require({ __mod = "AnimalSonidosConfig" })
for k in GCFG.IDS do GCFG.IDS[k] = "id:" .. k end
for k in ACFG.IDS do ACFG.IDS[k] = "id:" .. k end
BURBUJAS = { decir = function(ancla, texto, op) BURB_ULT = { texto = texto, op = op } end }
local GS = require({ __mod = "GolemSonidos" })
local AS = require({ __mod = "AnimalSonidos" })
local function contar(pat, desde) local n = 0; for _, e in LOG do if e.t >= (desde or 0) and e.id and e.id:find(pat) then n += 1 end end; return n end

print("golem primavera:")
local m = MODELO()
local anim = { base = { c = { nombre = "caminar", dur = 1.0, meta = {} }, t = 0, ritmo = 1 }, acc = nil }
GS.agregar(m, anim, "primavera")
for i = 1, 120 do anim.base.t += 1 / 60; AVANZAR(1 / 60) end
local pasos = contar("primavera/sfx/paso_")
ok(pasos >= 3 and pasos <= 5, "pisadas en 2 s de caminar (fases 0 y 0.5): " .. pasos)
ok(contar("primavera/sfx/ambiente_bucle") == 1, "bucle de criaturas encendido")
local t0 = TIEMPO()
anim.acc = { c = { nombre = "saludar" }, t = 0 }; AVANZAR(1 / 60)
ok(contar("primavera/voz/emote_saludo", t0) == 1, "saludar → emote_saludo")
anim.acc = { c = { nombre = "hablar" }, t = 0 }; for i = 1, 240 do AVANZAR(1 / 60) end
ok(contar("primavera/voz/hablar_", t0) >= 2, "clip hablar → frases hablar_* en bucle: " .. contar("primavera/voz/hablar_", t0))
anim.acc = nil; AVANZAR(0.1)
t0 = TIEMPO()
GS.decir(m, "Hola amigo, ¿qué tal?")
ok(BURB_ULT and BURB_ULT.op.alLetra ~= nil, "decir pasa alLetra a BurbujasDialogo")
for i = 1, 180 do AVANZAR(1 / 60) end
local blips = contar("primavera/voz/silaba_", t0)
ok(blips >= 4 and blips <= 10, "blips de letras (cada " .. GCFG.PERFIL.primavera.cadaLetras .. " letras): " .. blips)
ok(contar("primavera/voz/emote_pregunta", t0) == 1, "frase con ? termina con emote_pregunta")
m:SetAttribute("Estatua", true); anim.acc = { c = { nombre = "estatua" } }; t0 = TIEMPO(); AVANZAR(1 / 60)
ok(contar("primavera/sfx/estatua", t0) == 1, "estatua → sfx/estatua")
GS.ding(m); ok(contar("primavera/sfx/ding") == 1, "ding")

print("golem tormenta (flota, otra personalidad):")
local m2 = MODELO(); local a2 = { base = { c = { nombre = "idle", dur = 2 }, t = 0, ritmo = 1 } }
GS.agregar(m2, a2, "tormenta"); t0 = TIEMPO()
GS.decir(m2, "Grr bzzt fuera de aqui!")
for i = 1, 120 do AVANZAR(1 / 60) end
ok(contar("tormenta/voz/silaba_", t0) > blips, "tormenta (rápido) hace más blips que primavera: " .. contar("tormenta/voz/silaba_", t0))

print("animales:")
local p = MODELO({ Especie = "perro" })
local ap = { base = { c = { nombre = "caminar", dur = 0.934 }, t = 0, ritmo = 1 } }
AS.agregar(p, ap); t0 = TIEMPO()
for i = 1, 112 do ap.base.t += 1 / 60; AVANZAR(1 / 60) end
local pp = contar("_comun/pasos/zarpa_", t0)
ok(pp >= 7 and pp <= 10, "perro: 4 apoyos por ciclo de 0.934 s → ~8 pisadas en 1.87 s: " .. pp)
ap.acc = { c = { nombre = "aullar" } }; t0 = TIEMPO(); AVANZAR(1 / 60)
ok(contar("perro/aullar", t0) == 1, "aullar → perro/aullar")
ap.acc = { c = { nombre = "comer" } }; t0 = TIEMPO(); AVANZAR(1 / 60)
ok(contar("_comun/comer_grande", t0) == 1, "comer → _comun/comer_grande (talla)")
ap.acc = { c = { nombre = "jadear" } }; t0 = TIEMPO(); for i = 1, 40 do AVANZAR(1 / 60) end
ok(contar("perro/jadear_bucle", t0) == 1, "jadear → bucle mientras dura el clip")
ap.acc = nil; ap.base = { c = { nombre = "dormir", dur = 3 }, t = 0, ritmo = 1 }; t0 = TIEMPO(); for i = 1, 40 do AVANZAR(1 / 60) end
ok(contar("_comun/dormir_grande_bucle", t0) == 1, "dormir → ronquido compartido")
local s = MODELO({ Especie = "serpiente" }); local asr = { base = { c = { nombre = "caminar", dur = 1.2 }, t = 0, ritmo = 1 } }
AS.agregar(s, asr); t0 = TIEMPO(); for i = 1, 180 do asr.base.t += 1 / 60; AVANZAR(1 / 60) end
ok(contar("_comun/pasos/reptante_", t0) >= 3, "serpiente sin patas: reptar a ritmo fijo: " .. contar("_comun/pasos/reptante_", t0))
AS.feliz(s); ok(contar("serpiente/feliz") == 1, "feliz")
local g = MODELO({ Especie = "gato" }); local ag = { base = { c = { nombre = "echado", dur = 3 }, t = 0, ritmo = 1 } }
AS.agregar(g, ag); t0 = TIEMPO(); for i = 1, 40 do AVANZAR(1 / 60) end
ok(contar("gato/ambiente_bucle", t0) == 1, "gato echado → ronroneo")
print(if fallos == 0 then "TODO OK" else ("FALLOS: " .. fallos))
