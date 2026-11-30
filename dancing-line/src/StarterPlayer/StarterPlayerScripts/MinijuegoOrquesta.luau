--[[
	MinijuegoOrquesta (28/11/2026): LA ORQUESTA DEL GRANERO en el parque
	(minijuego 4 de 5 del dueño; paquete en assets/minijuegos/4-orquesta). Une:
	  - la zona (la construye Lobby: "Zona_OrquestaGranero", en
	    Lobby.MINIGAMES.orquesta, el prado entre la Galería y la Academia),
	  - la partida del cliente (Minijuegos/Orquesta/OrquestaJuego): el que sube
	    al atril ("Dirigir", lo pone el servidor) es el DIRECTOR: elige músicos,
	    da las entradas al compás (flechas / deslizar) y cobra; los demás que
	    están cerca son PÚBLICO: dan palmas y llenan la Ovación,
	  - la pantalla (OrquestaUI) y los sonidos y la música (SonidosOrquestaConfig,
	    en hojas de audio),
	  - el premio: ClaimMinigame("orquesta", score) (el servidor lo recorta con
	    lo que juzgó él, OrquestaServidor.scoreMaximo).
	Solo se entera quien está cerca (CERCA): el público lejano no ve el HUD ni
	oye la música.
]]
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))

local M = {}

local CERCA = 45 -- studs desde el centro: lo mismo que el servidor (OrquestaServidor.DISTANCIA_MAX)
local LEJOS = 60 -- studs desde el centro para dejar de mirar / bajar del atril
local SECCIONES = { izq = "Izq", arr = "Arr", der = "Der", aba = "Aba" }

function M.start(ctx)
	local self = {}
	local Carpeta = Modules:WaitForChild("Minijuegos"):WaitForChild("Orquesta")
	local SC = require(Carpeta:WaitForChild("SonidosOrquestaConfig"))
	local OUI = require(script.Parent:WaitForChild("OrquestaUI"))
	local claimRemote = Modules:WaitForChild("Remotes"):WaitForChild("ClaimMinigame", 10)
	local centro = Lobby.minigameAt("orquesta")
	local zona, juego, ui
	local abierto = false
	local preparando = false
	local dentro = false

	-- LOS SONIDOS (2D, desde las hojas de audio; cada uno se crea una vez)
	local grupo = SoundService:FindFirstChild("Minijuegos") or Instance.new("SoundGroup")
	grupo.Name = "Minijuegos"
	grupo.Volume = 0.8
	grupo.Parent = SoundService
	local bucles, pool, enOrden = {}, {}, {}
	local rng = Random.new()
	local musicaActual = nil
	local function trozo(id)
		local base, ini, dur = id:match("^([^|]+)|([%d%.]+)|([%d%.]+)$")
		return base or id, tonumber(ini), tonumber(dur)
	end
	local function sonido(id)
		local base, ini, dur = trozo(id)
		local s = Instance.new("Sound")
		s.SoundId = base
		if ini then
			s.PlaybackRegionsEnabled = true
			s.PlaybackRegion = NumberRange.new(ini, ini + dur)
			s.LoopRegion = s.PlaybackRegion
			s.TimePosition = ini
		end
		s.SoundGroup = grupo
		s.Parent = SoundService
		return s
	end
	local function idDe(clave)
		local e = SC.JUEGO[clave]
		if not e then
			return nil, nil
		end
		local ruta
		if e.enOrden then
			enOrden[clave] = (enOrden[clave] or 0) % #e.rutas + 1
			ruta = e.rutas[enOrden[clave]]
		else
			ruta = e.rutas[rng:NextInteger(1, #e.rutas)]
		end
		local id = SC.IDS[ruta]
		if not id or id == "" then
			return nil, e
		end
		return id, e
	end
	-- un sonido del juego; `velocidad` = PlaybackSpeed (las notas de cada
	-- sección van transpuestas así)
	local function sonar(clave, velocidad)
		local id, e = idDe(clave)
		if not id then
			return
		end
		if e.bucle then
			if bucles[clave] then
				return
			end
			local s = sonido(id)
			s.Looped = true
			s.Volume = e.bus == "ambiente" and 0.3 or 0.4
			s:Play()
			bucles[clave] = s
			return
		end
		local p = pool[id]
		if not p then
			p = { i = 0 }
			for k = 1, 4 do
				p[k] = sonido(id)
			end
			pool[id] = p
		end
		p.i = p.i % 4 + 1
		local s = p[p.i]
		s.Volume = e.bus == "ui" and 0.5 or e.bus == "voz" and 0.6 or e.bus == "ambiente" and 0.45 or 0.8
		s.PlaybackSpeed = velocidad or 1
		local _, ini = trozo(id)
		s.TimePosition = ini or 0
		s:Play()
	end
	-- la música de la pieza: un bucle; `desde` = segundos ya sonados (si se
	-- entra a mitad)
	local function musica(clave, velocidad, desde)
		if musicaActual then
			musicaActual:Destroy()
			musicaActual = nil
		end
		if not clave then
			return
		end
		local id = idDe(clave)
		if not id then
			return
		end
		local s = sonido(id)
		s.Looped = true
		s.Volume = 0.45
		s.PlaybackSpeed = velocidad or 1
		local _, ini, dur = trozo(id)
		if desde and desde > 0 then
			s.TimePosition = (ini or 0) + (dur and dur > 0 and desde % dur or desde)
		end
		s:Play()
		musicaActual = s
	end
	local function callarBucles()
		for k, s in pairs(bucles) do
			s:Destroy()
			bucles[k] = nil
		end
		musica(nil)
	end
	local precargado = false
	local function precargar()
		if precargado then
			return
		end
		precargado = true
		task.spawn(function()
			local vistas, lista = {}, {}
			for _, v in pairs(SC.IDS) do
				local base = tostring(v):match("^([^|]+)")
				if base and not vistas[base] then
					vistas[base] = true
					local s = Instance.new("Sound")
					s.SoundId = base
					table.insert(lista, s)
				end
			end
			pcall(function()
				game:GetService("ContentProvider"):PreloadAsync(lista)
			end)
		end)
	end

	-- mientras está abierto, fuera la interfaz de la plaza (como en el Tambor)
	local velo = nil
	local function velarPlaza(on)
		local hud = ctx.gui and ctx.gui:FindFirstChild("LobbyHUD")
		if not hud then
			return
		end
		if on then
			if velo then
				return
			end
			velo = { antes = hud.Visible }
			hud.Visible = false
			velo.con = hud:GetPropertyChangedSignal("Visible"):Connect(function()
				if hud.Visible then
					velo.antes = true
					hud.Visible = false
				end
			end)
		elseif velo then
			velo.con:Disconnect()
			hud.Visible = velo.antes
			velo = nil
		end
	end

	local function premio(score)
		if not claimRemote then
			return
		end
		task.spawn(function()
			local ok, res = pcall(function()
				return claimRemote:InvokeServer("orquesta", score)
			end)
			if not ui then
				return
			end
			if ok and type(res) == "table" and res.ok and (res.reward or 0) > 0 then
				ui:texto("premio", string.format("+%d notas", res.reward))
				if ctx.toast then
					ctx.toast(string.format("La Orquesta del Granero · +%d notas", res.reward))
				end
			elseif ok and type(res) == "table" and res.why == "espera" then
				ui:texto("premio", string.format("Premio otra vez en %d s", math.ceil(res.wait or 0)))
			elseif ok and type(res) == "table" and res.why == "tope" then
				ui:texto("premio", "Ya tienes el tope de notas de hoy")
			end
		end)
	end

	local function cerrar()
		abierto = false
		callarBucles()
		velarPlaza(false)
		if ui then
			ui:cerrarTodo()
		end
	end

	local function abrir()
		abierto = true
		velarPlaza(true)
		sonar("ambiente")
	end

	-- prepara la zona (cuando está cargada cerca) y la partida, una vez
	local function asegurar()
		if juego then
			return true
		end
		if preparando then
			return false
		end
		zona = zona or workspace:FindFirstChild("Zona_OrquestaGranero", true)
		if not (zona and zona:FindFirstChild("Anclas") and zona:FindFirstChild("Atril_Base", true)) then
			return false
		end
		if not Carpeta:FindFirstChild("OrquestaRemoto") then
			return false -- el servidor aún no la arrancó
		end
		preparando = true
		precargar()
		local OJ = require(Carpeta:WaitForChild("OrquestaJuego"))
		ui = OUI.nuevo(ctx.gui)
		local ok, err = pcall(function()
			juego = OJ.nuevo({
				zona = zona,
				-- del retraso calibrado, como mucho 0,05 s (como en el Tambor)
				settings = { offset = math.min(ctx.offset and ctx.offset() or 0, 0.05) },
				sonar = sonar,
				musica = musica,
				ui = ui,
				claim = premio,
				alTerminar = cerrar,
				cerca = function()
					return dentro
				end,
			})
		end)
		preparando = false
		if not ok then
			warn("[MinijuegoOrquesta] " .. tostring(err))
			juego = nil
			return false
		end
		-- el menú del atril
		ui:al("boton_cerrar", function()
			sonar("ui_click")
			juego:bajar()
		end)
		ui:al("boton_reglas", function()
			sonar("ui_click")
			juego:verReglas()
		end)
		ui:al("boton_entendido", function()
			sonar("ui_click")
			juego:volverMenu()
		end)
		ui:al("boton_dirigir", function()
			juego:empezar()
		end)
		for s, sec in pairs(SECCIONES) do
			ui:al("seccion_" .. s, function()
				sonar("ui_click")
				ui:elegirSeccion(sec)
			end)
			-- la rosa del HUD: tocar una flecha = dar la entrada a esa sección
			ui:al("flecha_" .. s, function()
				juego:gesto(sec)
			end)
		end
		for k = 1, 7 do
			ui:al("musico_" .. k, function()
				ui:elegirMusico(k)
			end)
		end
		ui.alElegir = function(sec, especie)
			juego:elegir(sec, especie)
		end
		ui.puntosDe = function()
			return juego.dir and juego.dir.puntos or nil
		end
		ui.piezaDe = function()
			return juego.P and juego.P.pieza or nil
		end
		-- el público
		ui:al("palmas", function()
			juego:palmada()
		end)
		-- los resultados (el director vuelve a subir al atril con "Dirigir")
		ui:al("boton_otra", function()
			sonar("ui_click")
			juego:cerrarResultados()
		end)
		ui:al("boton_salir_res", function()
			sonar("ui_click")
			juego:cerrarResultados()
		end)
		-- las voces de Maese Fuelle, Remigio Pajares y Lula Clavijas
		pcall(function()
			local Animales = Modules:WaitForChild("Animales")
			local GS = require(Animales:WaitForChild("Sonidos"):WaitForChild("GolemSonidos"))
			SC.fusionar(require(Animales.Sonidos:WaitForChild("GolemSonidosConfig")))
			if juego.fuelle then
				GS.agregar(juego.fuelle, juego.animFuelle, "fuelle")
			end
			if juego.remigio then
				GS.agregar(juego.remigio, juego.animRemigio, "remigio_pajares")
			end
			if juego.lula then
				GS.agregar(juego.lula, juego.animLula, "lula_clavijas")
			end
		end)
		return true
	end

	function self.step(root)
		local pos = root.Position
		local flat = Vector3.new(pos.X - centro.X, 0, pos.Z - centro.Z).Magnitude
		-- (29/11/2026) la zona está en la Caverna: quien pasa por encima, por
		-- el parque, no está cerca (ni al revés)
		if math.abs(pos.Y - centro.Y) > 40 then
			flat = math.huge
		end
		dentro = flat < CERCA
		if flat > LEJOS + 20 and not abierto then
			return
		end
		if not asegurar() then
			return
		end
		local e = juego.estado
		if e ~= "inactivo" and not abierto then
			abrir()
		elseif e == "inactivo" and abierto then
			cerrar()
		end
		if flat > LEJOS and e ~= "inactivo" then
			local dirijo = juego.directorId == Players.LocalPlayer.UserId
			if dirijo and (e == "menu" or e == "reglas") then
				-- se fue del atril sin empezar
				juego:bajar()
			elseif not dirijo and e ~= "menu" and e ~= "reglas" then
				juego:dejarDeMirar()
			end
		end
	end

	-- desde fuera (abrir niveles, la casa...): se baja del atril / se deja de mirar
	function self.stop()
		if not juego then
			return
		end
		local dirijo = juego.directorId == Players.LocalPlayer.UserId
		if dirijo and (juego.estado == "menu" or juego.estado == "reglas") then
			juego:bajar()
		elseif not dirijo and juego.estado ~= "inactivo" then
			juego:dejarDeMirar()
		end
	end

	return self
end

return M
