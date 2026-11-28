
local queue = {}
local now = 0
task = { delay = function(t, fn) local h = {t = now + t, fn = fn}; table.insert(queue, h); return h end, cancel = function(h) h.c = true end }
function warn(...) print("WARN", ...) end
local function run(limit)
  while true do
    table.sort(queue, function(a, b) return a.t < b.t end)
    local h = table.remove(queue, 1)
    if not h or h.t > limit then if h then table.insert(queue, h) end break end
    now = h.t
    if not h.c then h.fn() end
  end
end
local log = {}
MOCK_GOLEM = { ojos = function(m, v) table.insert(log, string.format("%.2f ojos %s", now, tostring(v))) end, estatua = function(m, a, v) table.insert(log, "estatua " .. tostring(v)) end }
MOCK_ESC = { ESCENAS = {}, DESPERTAR = { cerezo = { dur = 10, pistas = {
 { tipo = "evento", t = 0, ev = "camara", valor = "x" },
 { tipo = "accion", t = 0, pj = "golem:cerezo", clip = "estatua" },
 { tipo = "accion", t = 3.2, pj = "golem:cerezo", clip = "despertar_historia", ritmo = 1.2 },
 { tipo = "accion", t = 8, pj = "lucero", clip = "asentir" } } } } }
local function anim(n) return { d = { clips = { despertar_historia = { dur = 6 } } }, accion = function(self, c, o) table.insert(log, string.format("%.2f %s accion %s r=%s", now, n, c, tostring(o.ritmo))) end, aditivo = function(self, k, v) table.insert(log, string.format("%.2f %s aditivo %s %s", now, n, k, v)) end, base_ = function() end, detenerAccion = function() end }
end
local model = { Name = "Golem_cerezo", GetAttribute = function() return nil end, SetAttribute = function(self, k, v) table.insert(log, "attr " .. k .. "=" .. tostring(v)) end }
local GolemHistoria_mod = (function()

--[[
	GolemHistoria (ModuleScript, CLIENTE)  ->  ReplicatedStorage/Animales/GolemHistoria                 · Mixing Line · La Última Nota · Fase 5
	El despertar de historia de los 25 golems (clip `despertar_historia` de cada Clips/golem_<clave>) + el reproductor de las variantes C04:<clave>.
	Requiere en la misma carpeta: Golem (v4), EscenasClips (Fase 5) y, para escenas no-C04, Sombra (opcional).

	local GH = require(ReplicatedStorage.Animales.GolemHistoria)
	local modelo, anim = Golem.crear("cerezo", CFrame.new(0, 0, 0))
	GH.estatua(modelo, anim, true)                                  -- piedra inerte, ojos apagados
	GH.despertar(modelo, anim, { onEvento = function(ev, valor, pista) ... end, alTerminar = function() end })
	GH.escena("C04:cerezo", { ["golem:cerezo"] = { anim = anim, modelo = modelo }, lucero = luceroAnim }, { onEvento = ..., alTerminar = ... })
	GH.aplauso(listaDeModelos_y_anims, { intervalo = 0.35 })        -- los golems «aplauden» uno por uno, en orden de capítulo
	-- Los VFX (flores, pétalos, brasas, lluvia…), sonidos y cámaras NO los dibuja este módulo: llegan por onEvento(ev, valor, pista) (ev = vfx | sonido | camara | modelo | flag).
]]
local okE, Escenas = pcall(function() return MOCK_ESC end)
local okG, Golem = pcall(function() return MOCK_GOLEM end)

local GolemHistoria = {}

GolemHistoria.ORDEN = { "compas", "primavera", "girasoles", "cerezo", "bambu", "selva", "sabana", "desierto", "oasis", "oeste", "playa", "arrecife", "manglar", "otono", "luciernagas", "pantano", "hongos", "cristal", "ruinas", "volcan", "tormenta", "invierno", "glaciar", "aurora", "montana" }

-- clave -> { cap, nombre, tecla, balbuceo, gesto, clip, vfx = { {f = fracción 0..1 del clip, ev, valor} } }
GolemHistoria.DESPERTARES = ({
	compas = { cap = 1, nombre = "Golem del Compás", tecla = "Do3", balbuceo = "¡Pa-pa-RAM, tin-tin-TÍN!", gesto = "se levanta de su reverencia; la barriga-tambor hace pa-pa-RAM y la bocina toca la fanfarria", clip = "despertar_historia", vfx = { { f = 0.6, ev = "vfx", valor = "tambor_pa" }, { f = 0.7, ev = "vfx", valor = "tambor_pa" }, { f = 0.82, ev = "vfx", valor = "bocina_fanfarria" } } },
	primavera = { cap = 2, nombre = "Golem de Primavera", tecla = "Do♯3", balbuceo = "Mmo-ro, mmo-ro… ¡mmo-ROOO!", gesto = "estira los brazos de nudillos, le brotan flores de los hombros y la abeja se le posa en la cabeza", clip = "despertar_historia", vfx = { { f = 0.62, ev = "vfx", valor = "flores_hombros" }, { f = 0.8, ev = "modelo", valor = "abeja_se_posa" } } },
	girasoles = { cap = 3, nombre = "Golem de los Girasoles", tecla = "Re3", balbuceo = "¡Ji-ji-jii-LÍ!", gesto = "su girasol-aureola gira hacia el sol por primera vez; risita de cuatro notas", clip = "despertar_historia", vfx = { { f = 0.62, ev = "vfx", valor = "aureola_gira_al_sol" }, { f = 0.8, ev = "sonido", valor = "risita_4_notas" } } },
	cerezo = { cap = 4, nombre = "Golem del Cerezo", tecla = "Re♯3", balbuceo = "Aaah-lu… lu-lai… lai.", gesto = "suspira largo; los pétalos caen cuando la línea y Lucero suenan juntas", clip = "despertar_historia", vfx = { { f = 0.7, ev = "vfx", valor = "petalos_caen" } } },
	bambu = { cap = 5, nombre = "Golem de Bambú", tecla = "Mi3", balbuceo = "¡Toc. Toc-toc. TOC!", gesto = "un nudo cruje: se dobla en reverencia y no se rompe", clip = "despertar_historia", vfx = { { f = 0.5, ev = "sonido", valor = "crujido_nudo" } } },
	selva = { cap = 6, nombre = "Golem de la Selva", tecla = "Fa3", balbuceo = "¡Uu-a-a-UU! Ka-ka-KAA!", gesto = "sus 4 brazos tocan 4 ritmos distintos y de repente se sincronizan", clip = "despertar_historia", vfx = { { f = 0.78, ev = "sonido", valor = "ritmos_se_sincronizan" } } },
	sabana = { cap = 7, nombre = "Golem de la Sabana", tecla = "Fa♯3", balbuceo = "Rrrom-bo… rrom-BO.", gesto = "los pájaros de su lomo cantan; las voces de la fauna regresan", clip = "despertar_historia", vfx = { { f = 0.68, ev = "sonido", valor = "pajaros_cantan" }, { f = 0.85, ev = "sonido", valor = "voces_de_la_fauna" } } },
	desierto = { cap = 8, nombre = "Golem del Desierto", tecla = "Sol3", balbuceo = "S-s-su… sss-suu?", gesto = "asoma la cabeza, apoya la oreja en la arena y señala hacia arriba (el Calderón)", clip = "despertar_historia", vfx = { { f = 0.82, ev = "camara", valor = "mirar_al_calderon" } } },
	oasis = { cap = 9, nombre = "Golem del Oasis", tecla = "Sol♯3", balbuceo = "Glu-glu… glooo.", gesto = "el estanque de su caparazón se llena, la palmera da sombra y asoman los peces", clip = "despertar_historia", vfx = { { f = 0.6, ev = "vfx", valor = "estanque_se_llena" }, { f = 0.8, ev = "vfx", valor = "palmera_sombra" } } },
	oeste = { cap = 10, nombre = "Golem del Cañón", tecla = "La3", balbuceo = "Jey-jo… jeyyy-JO.", gesto = "se toca el ala del sombrero-meseta; su eco responde dos compases tarde", clip = "despertar_historia", vfx = { { f = 0.62, ev = "sonido", valor = "toque_ala" }, { f = 0.86, ev = "sonido", valor = "eco_2_compases_tarde" } } },
	playa = { cap = 11, nombre = "Golem de la Playa", tecla = "La♯3", balbuceo = "¡Pfff-ja-ja-JAA!", gesto = "su cabeza de castillo se deshace en arena y se rehace con la ola", clip = "despertar_historia", vfx = { { f = 0.6, ev = "vfx", valor = "castillo_se_deshace" }, { f = 0.82, ev = "vfx", valor = "ola_lo_rehace" } } },
	arrecife = { cap = 12, nombre = "Golem del Arrecife", tecla = "Si3", balbuceo = "¡Clic-clic! ¿Clic-CLAC?", gesto = "una pinza abre un nicho donde guardaba un recuerdo; los peces nadan por el aire", clip = "despertar_historia", vfx = { { f = 0.64, ev = "vfx", valor = "nicho_se_abre" }, { f = 0.8, ev = "vfx", valor = "peces_en_el_aire" } } },
	manglar = { cap = 13, nombre = "Golem del Manglar", tecla = "Do4", balbuceo = "Uuum… uuum-mmm.", gesto = "estira el cuello como garza y da UN paso lento que mueve todo el manglar", clip = "despertar_historia", vfx = { { f = 0.74, ev = "vfx", valor = "manglar_se_mueve" } } },
	otono = { cap = 14, nombre = "Golem de Otoño", tecla = "Do♯4", balbuceo = "Hhh-aaa-ahmm… zzz.", gesto = "bosteza, se estira y las hojas que le cubrían caen en remolino", clip = "despertar_historia", vfx = { { f = 0.8, ev = "vfx", valor = "hojas_en_remolino" } } },
	luciernagas = { cap = 15, nombre = "Golem de las Luciérnagas", tecla = "Re4", balbuceo = "Pi-pi… pi-PI-pi.", gesto = "su farol-panza se enciende y las luciérnagas encienden los neones uno por uno", clip = "despertar_historia", vfx = { { f = 0.62, ev = "vfx", valor = "farol_se_enciende" }, { f = 0.8, ev = "vfx", valor = "neones_uno_por_uno" } } },
	pantano = { cap = 16, nombre = "Golem del Pantano", tecla = "Re♯4", balbuceo = "¡Kro! ¡Kro-kro-kro!", gesto = "asoma los ojos de torreta; las libélulas titilan una a una", clip = "despertar_historia", vfx = { { f = 0.64, ev = "sonido", valor = "libelulas_titilan" } } },
	hongos = { cap = 17, nombre = "Golem de los Hongos", tecla = "Mi4", balbuceo = "Pomf… po-po-pomf…?", gesto = "su sombrero de seta se infla y suelta esporas de luz que forman un mapa", clip = "despertar_historia", vfx = { { f = 0.7, ev = "vfx", valor = "esporas_forman_mapa" } } },
	cristal = { cap = 18, nombre = "Golem de Cristal", tecla = "Fa4", balbuceo = "¡Tiiin-ling! Ti-ling.", gesto = "su cristal de hombro vibra con una nota pura y la lanza al aire", clip = "despertar_historia", vfx = { { f = 0.68, ev = "sonido", valor = "nota_pura" }, { f = 0.8, ev = "vfx", valor = "cristal_lanza_nota" } } },
	ruinas = { cap = 19, nombre = "Golem de las Ruinas", tecla = "Fa♯4", balbuceo = "Mmmh… arr-oo… mmhh.", gesto = "sus piedras flotantes forman, una a una, los 6 murales", clip = "despertar_historia", vfx = { { f = 0.7, ev = "vfx", valor = "murales_6_piedras" } } },
	volcan = { cap = 20, nombre = "Golem del Volcán", tecla = "Sol4", balbuceo = "¡RRRUM-ba-BUM!", gesto = "su cráter humea y lanza un chorro de brasas", clip = "despertar_historia", vfx = { { f = 0.7, ev = "vfx", valor = "chorro_de_brasas" } } },
	tormenta = { cap = 21, nombre = "Golem de la Tormenta", tecla = "Sol♯4", balbuceo = "¡Bzzt-KRAK! Bzzt!", gesto = "estalla un trueno en el golpe y la lluvia empieza como un aplauso", clip = "despertar_historia", vfx = { { f = 0.62, ev = "vfx", valor = "trueno_flash" }, { f = 0.74, ev = "sonido", valor = "lluvia_aplauso" } } },
	invierno = { cap = 22, nombre = "Golem de Invierno", tecla = "La4", balbuceo = "Grrrmf. Hmpf. …Grmf.", gesto = "se le caen los carámbanos de la barba y refunfuña con los brazos cruzados… sonriendo", clip = "despertar_historia", vfx = { { f = 0.6, ev = "vfx", valor = "caen_caramb" } } },
	glaciar = { cap = 23, nombre = "Golem del Glaciar", tecla = "La♯4", balbuceo = "Brrr-RUUM… bruu.", gesto = "se endereza (crujen los hielos) y extiende el iceberg-hombro como puente", clip = "despertar_historia", vfx = { { f = 0.5, ev = "sonido", valor = "crujen_hielos" }, { f = 0.8, ev = "modelo", valor = "iceberg_puente" } } },
	aurora = { cap = 24, nombre = "Golem de la Aurora", tecla = "Si4", balbuceo = "Aaa-ooo-iii (coro)", gesto = "se abre la capucha, el ojo brilla y las cintas se mueven como una partitura", clip = "despertar_historia", vfx = { { f = 0.62, ev = "vfx", valor = "capucha_se_abre" }, { f = 0.76, ev = "vfx", valor = "cintas_aurora" } } },
	montana = { cap = 25, nombre = "Golem Anciano de la Montaña", tecla = "Do5", balbuceo = "Muuuu… mmmm… ¡MUUU!", gesto = "levanta la cabeza (tardó una eternidad), mira al Calderón y su nota cierra la octava", clip = "despertar_historia", vfx = { { f = 0.78, ev = "camara", valor = "mirar_al_calderon" }, { f = 0.88, ev = "sonido", valor = "nota_cierra_octava" } } },
} :: any) :: { [string]: any }

local OJOS_F = 0.30 -- fracción del clip en la que se encienden los ojos
local BAL_F = 0.55 -- balbuceo
local NOTA_F = 0.92 -- su nota (golpe de la tecla)

function GolemHistoria.clave(modelo: Instance): string?
	local c = modelo:GetAttribute("Clave")
	if type(c) == "string" then return c end
	local n = modelo.Name:match("^Golem_(.+)$")
	return n
end

local function ojos(modelo: any, v: boolean)
	if okG and modelo and Golem.ojos then pcall(Golem.ojos, modelo, v) end
end

-- pose de estatua (delegada en Golem.estatua del v4)
function GolemHistoria.estatua(modelo: any, a: any, activo: boolean)
	if okG and Golem.estatua then
		local ok, err = pcall(Golem.estatua, modelo, a, activo)
		if not ok then warn("[GolemHistoria] estatua:", err) end
	else
		warn("[GolemHistoria] falta el módulo Golem")
	end
end

local function criaturas(a: any, vivas: boolean)
	pcall(function()
		a:aditivo("criaturas_quietas", vivas and 0 or 1)
		a:aditivo("criaturas", vivas and 1 or 0)
	end)
end

-- Despierta al golem: estatua -> clip despertar_historia -> idle. opciones = { ritmo = 1, onEvento, alTerminar, sinEstatua = false }
-- Devuelve { cancelar = fn, dur = segundos reales }.
function GolemHistoria.despertar(modelo: any, a: any, opciones: any?): any
	local op: any = opciones or {}
	local ritmo = op.ritmo or 1
	local clave = GolemHistoria.clave(modelo)
	local d: any = clave and GolemHistoria.DESPERTARES[clave]
	if not d then warn("[GolemHistoria] golem desconocido:", modelo and modelo.Name) end
	local clip = (d and d.clip) or "despertar_historia"
	local dur = 5.6
	pcall(function() dur = a.d.clips[clip].dur end)
	dur = dur / ritmo
	local activo = true
	local hilos: { thread } = {}
	local function en(f: number, fn: () -> ())
		table.insert(hilos, task.delay(f * dur, function() if activo then fn() end end))
	end
	if not op.sinEstatua and modelo:GetAttribute("Estatua") ~= true then
		ojos(modelo, false); criaturas(a, false)
	end
	modelo:SetAttribute("Estatua", false)
	a:accion(clip, { ritmo = ritmo, fundido = 0.05 })
	en(OJOS_F, function() ojos(modelo, true) end)
	en(0.5, function() criaturas(a, true) end)
	local function ev(e: string, v: string, f: number)
		if op.onEvento then op.onEvento(e, v, { golem = clave, f = f }) end
	end
	if d then
		for _, x in d.vfx do en(x.f, function() ev(x.ev, x.valor, x.f) end) end
		en(BAL_F, function() ev("sonido", "balbuceo:" .. d.balbuceo, BAL_F) end)
		en(NOTA_F, function() ev("sonido", "nota:" .. d.tecla, NOTA_F) end)
	end
	table.insert(hilos, task.delay(dur, function()
		if activo then
			activo = false
			if op.alTerminar then op.alTerminar() end
		end
	end))
	return {
		dur = dur,
		cancelar = function() activo = false; for _, h in hilos do pcall(task.cancel, h) end end,
	}
end

-- «Aplauso» de los golems: lista = { {modelo, anim}, ... } o { [clave] = {modelo=, anim=} }; uno por uno en orden de capítulo.
-- opciones = { intervalo = 0.35, clip = "feliz" }
function GolemHistoria.aplauso(lista: any, opciones: any?)
	local op: any = opciones or {}
	local paso = op.intervalo or 0.35
	local clip = op.clip or "feliz"
	local porClave: { [string]: any } = {}
	for k, x in lista do
		local anim = x.anim or x[2]
		local modelo = x.modelo or x[1]
		local c = (type(k) == "string" and k) or (modelo and GolemHistoria.clave(modelo))
		if c then porClave[c] = anim end
	end
	local i = 0
	local activo = true
	for _, k in GolemHistoria.ORDEN do
		local a = porClave[k]
		if a then
			task.delay(i * paso, function() if activo then a:accion(clip, { fundido = 0.15 }) end end)
			i += 1
		end
	end
	return { cancelar = function() activo = false end, dur = i * paso }
end

-- ===== reproductor de escenas (variantes C04:<clave> y cualquier id de EscenasClips) =====
-- actores["golem:<clave>"] = { anim =, modelo = } | animador ; actores.lucero = animador …
-- opciones = { velocidad = 1, onEvento = fn(ev, valor, pista), alTerminar = fn }  ->  { cancelar, saltar }
function GolemHistoria.escena(id: string, actores: { [string]: any }, opciones: any?): any
	assert(okE and Escenas, "[GolemHistoria] falta el módulo EscenasClips")
	local e
	local clave = id:match("^C04:(.+)$")
	if clave then e = Escenas.DESPERTAR[clave] else e = Escenas.ESCENAS[id] end
	assert(e, "[GolemHistoria] escena desconocida: " .. id)
	local op: any = opciones or {}
	local vel = op.velocidad or 1
	local activo = true
	local hilos: { thread } = {}
	-- la estatua debe estar puesta antes de empezar (ojos apagados)
	for pj, x in actores do
		if type(pj) == "string" and pj:sub(1, 6) == "golem:" and type(x) == "table" and x.modelo and x.anim then
			local c = pj:sub(7)
			if clave and c == clave then GolemHistoria.estatua(x.modelo, x.anim, true) end
		end
	end
	for _, p in e.pistas do
		table.insert(hilos, task.delay(p.t / vel, function()
			if not activo then return end
			if p.tipo == "evento" then
				if op.onEvento then op.onEvento(p.ev, p.valor, p) end
				return
			end
			local x = actores[p.pj]
			if not x then return end
			local a = x.anim or x
			if p.tipo == "base" then
				a:base_(p.clip, 0.4)
			else
				if p.clip == "despertar_historia" and type(x) == "table" and x.modelo then
					-- ojos y criaturas siguen el clip; los VFX del golem salen por onEvento
					local d: any = GolemHistoria.DESPERTARES[p.pj:sub(7)]
					local ritmo = (p.ritmo or 1) * vel
					local dur = 5.6
					pcall(function() dur = a.d.clips.despertar_historia.dur end)
					dur = dur / ritmo
					x.modelo:SetAttribute("Estatua", false)
					table.insert(hilos, task.delay(OJOS_F * dur, function() if activo then ojos(x.modelo, true) end end))
					table.insert(hilos, task.delay(0.5 * dur, function() if activo then criaturas(a, true) end end))
					if d then
						for _, v in d.vfx do
							table.insert(hilos, task.delay(v.f * dur, function()
								if activo and op.onEvento then op.onEvento(v.ev, v.valor, { golem = p.pj, f = v.f }) end
							end))
						end
					end
				end
				a:accion(p.clip, { ritmo = (p.ritmo or 1) * vel, mantener = p.mantener, fundido = 0.25 })
				if p.hasta then
					task.delay((p.hasta - p.t) / vel, function() if activo then a:detenerAccion(0.3) end end)
				end
			end
		end))
	end
	table.insert(hilos, task.delay(e.dur / vel, function()
		if activo then activo = false; if op.alTerminar then op.alTerminar() end end
	end))
	local ctrl = {}
	function ctrl.cancelar() activo = false; for _, h in hilos do pcall(task.cancel, h) end end
	function ctrl.saltar()
		if not activo then return end
		ctrl.cancelar()
		if op.alTerminar then op.alTerminar() end
	end
	return ctrl
end

return GolemHistoria

end)()

local GH = GolemHistoria_mod
local ev = {}
GH.despertar(model, anim("g"), { ritmo = 1, onEvento = function(e, v) table.insert(ev, string.format("%.2f %s %s", now, e, v)) end, alTerminar = function() table.insert(ev, string.format("%.2f FIN", now)) end })
run(20)
for _, l in log do print(l) end
for _, l in ev do print(l) end
log = {}; ev = {}; now = 0
local c = GH.escena("C04:cerezo", { ["golem:cerezo"] = { anim = anim("g"), modelo = model }, lucero = anim("l") }, { onEvento = function(e, v) table.insert(ev, string.format("%.2f %s %s", now, e, v)) end, alTerminar = function() table.insert(ev, string.format("%.2f FIN", now)) end })
run(20)
print("--- escena"); for _, l in log do print(l) end
for _, l in ev do print(l) end
print(#GH.ORDEN, GH.ORDEN[1], GH.ORDEN[25])
