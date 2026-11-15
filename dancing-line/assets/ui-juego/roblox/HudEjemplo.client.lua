--!nonstrict
-- HudEjemplo (LocalScript en StarterPlayerScripts): HUD de la plaza con PNG.
-- Estados: ofertas abiertas/cerradas y bandeja "Creador" abierta/cerrada (cada combinación es una pantalla de UIConfig).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIKit = require(ReplicatedStorage:WaitForChild("UIKit"))

local jugador = Players.LocalPlayer
local estado = { ofertas = true, creador = false }
local ui

-- Datos reales (Claude: leer de leaderstats / atributos / RemoteEvents)
local function formatear(n)
	local s = tostring(math.floor(n))
	return (s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", ""))
end
local function refrescarDatos()
	if not ui then
		return
	end
	ui.refs.Nombre.Text = jugador.DisplayName
	local notas = jugador:GetAttribute("Notas") or 13267
	ui.refs.NotasValor.Text = formatear(notas)
	ui.refs.VidasValor.Text = tostring(jugador:GetAttribute("Vidas") or 10)
	ui.refs.TituloJugador.Text = string.upper(jugador:GetAttribute("Titulo") or "Perfeccionista")
end

local abrirPantalla = ReplicatedStorage:FindFirstChild("AbrirPantalla") -- BindableEvent opcional para abrir menús/tiendas
local function abrir(nombre)
	if abrirPantalla then
		abrirPantalla:Fire(nombre)
	else
		print("[HUD] abrir", nombre)
	end
end

local construir -- forward
local manejadores = {
	AlternarOfertas = function()
		estado.ofertas = not estado.ofertas
		construir()
	end,
	AlternarCreador = function()
		estado.creador = not estado.creador
		construir()
	end,
	Jugar = function() abrir("Niveles") end,
	AbrirTiendaNotas = function() abrir("TiendaPremium:Notas") end,
	AbrirTienda = function() abrir("Tienda") end,
	AbrirPremium = function() abrir("TiendaPremium") end,
	AbrirLogros = function() abrir("Logros") end,
	["AbrirRécords"] = function() abrir("Records") end,
	AbrirComunidad = function() abrir("Comunidad") end,
	AbrirPerfil = function() abrir("Perfil") end,
	AbrirEditor = function() abrir("Editor") end,
	AbrirRevisar = function() abrir("Revisar") end,
	AbrirMapear = function() abrir("Mapear") end,
	["AbrirDueño"] = function() abrir("Dueno") end,
	Oferta_Notas500 = function() print("Comprar oferta 500 notas (Developer Product)") end,
	Oferta_NotasX2 = function() print("Comprar Notas x2 (Developer Product)") end,
}

construir = function()
	if ui then
		ui.destruir()
	end
	local nombre = "hud"
	if not estado.ofertas and estado.creador then
		nombre = "hud_ofertas_cerradas_creador"
	elseif not estado.ofertas then
		nombre = "hud_ofertas_cerradas"
	elseif estado.creador then
		nombre = "hud_creador"
	end
	ui = UIKit.construir(nombre, manejadores)
	-- La bandeja Creador solo para quien tenga permiso (Claude: cambiar la regla)
	if jugador:GetAttribute("EsCreador") == false then
		for _, k in ipairs({ "Creador", "Creador_Fondo", "Creador_Texto", "Creador_flecha" }) do
			if ui.refs[k] then
				ui.refs[k].Visible = false
			end
		end
	end
	refrescarDatos()
end

jugador:GetAttributeChangedSignal("Notas"):Connect(refrescarDatos)
jugador:GetAttributeChangedSignal("Vidas"):Connect(refrescarDatos)
construir()
