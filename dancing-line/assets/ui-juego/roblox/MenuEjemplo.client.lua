--!nonstrict
-- MenuEjemplo (LocalScript en StarterPlayerScripts): menú con barra inferior (Niveles, Comunidad, Récords, Perfil, Editor).
-- Abrir: ReplicatedStorage.AbrirPantalla:Fire("Niveles") (o "Records", "Comunidad", "Perfil", "Editor"). Cerrar: botón Plaza.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIKit = require(ReplicatedStorage:WaitForChild("UIKit"))
local C = require(ReplicatedStorage:WaitForChild("UIConfig"))

local PESTANAS = { "niveles", "comunidad", "records", "perfil", "editor" }
local NOMBRE_A_PESTANA = { Niveles = 1, Comunidad = 2, Records = 3, Perfil = 4, Editor = 5 }
local ui
local actual = 1
local nivelElegido = 1

-- Datos de ejemplo (Claude: traer del servidor)
local NIVELES = {
	{ etiqueta = "NIVEL 1 · MONTAÑAS Y PRIMAVERA", nombre = "Primera Luz", sub = "Del lago al amanecer, por las mesetas del valle", duracion = "1:55", ritmo = "105 BPM", imagen = "ref_vista_nivel.png" },
	{ etiqueta = "NIVEL 2", nombre = "Ruta de Ámbar", sub = "", duracion = "—", ritmo = "—", imagen = "ref_vista_nivel.png" },
	{ etiqueta = "NIVEL 3", nombre = "Senda de Escarcha", sub = "", duracion = "—", ritmo = "—", imagen = "ref_vista_nivel.png" },
	{ etiqueta = "NIVEL 4", nombre = "La Fragua", sub = "", duracion = "—", ritmo = "—", imagen = "ref_vista_nivel.png" },
}

local abrirEvento = ReplicatedStorage:FindFirstChild("AbrirPantalla")
if not abrirEvento then
	abrirEvento = Instance.new("BindableEvent")
	abrirEvento.Name = "AbrirPantalla"
	abrirEvento.Parent = ReplicatedStorage
end

local mostrar -- forward

local function pintarNivel()
	local n = NIVELES[nivelElegido]
	if not (ui and ui.refs.NivelNombre) then
		return
	end
	ui.refs.NivelEtiqueta.Text = n.etiqueta
	ui.refs.NivelNombre.Text = n.nombre
	ui.refs.NivelSub.Text = n.sub
	ui.refs.Dato2Valor.Text = n.duracion
	ui.refs.Dato3Valor.Text = n.ritmo
	for i = 1, #NIVELES do
		local fondo = ui.refs["Selector" .. i .. "_Fondo"]
		if fondo then
			local pieza = (i == nivelElegido) and "tarjeta_seleccionada" or "tarjeta"
			fondo.Image = C.ASSETS[pieza] or ""
		end
	end
end

local manejadores = {
	IrPlaza = function()
		if ui then
			ui.destruir()
			ui = nil
		end
	end,
	-- Niveles
	NivelAnterior = function()
		nivelElegido = (nivelElegido - 2) % #NIVELES + 1
		pintarNivel()
	end,
	NivelSiguiente = function()
		nivelElegido = nivelElegido % #NIVELES + 1
		pintarNivel()
	end,
	JugarNivel = function() print("Jugar nivel", nivelElegido) end,
	AlternarGuias = function()
		local t = ui.refs.Guias_Texto
		t.Text = (t.Text == "Guías: no") and "Guías: sí" or "Guías: no"
	end,
	ElegirLinea = function() print("Abrir selector de línea") end,
	-- Editor
	NuevoNivel = function() print("Nuevo nivel en blanco") end,
	CopiarElegido = function() print("Copiar nivel", nivelElegido) end,
	AbrirCodigo = function() print("Abrir código", ui.refs.CodigoCampo.Text) end,
	-- Perfil
	AlternarGuiaGiros = function(valor)
		ui.refs.AjusteGuiaSub.Text = (valor and "Encendida" or "Apagada") .. " · muestra una ayuda antes de cada giro"
	end,
	VolumenMusica = function(v)
		ui.refs.AjusteMusicaValor.Text = math.floor(v * 100 + 0.5) .. " %"
	end,
}
for i = 1, 5 do
	manejadores["Pestana" .. i] = function() mostrar(i) end
end
for i = 1, 4 do
	manejadores["ElegirNivel" .. i] = function()
		nivelElegido = i
		pintarNivel()
	end
end
-- filas del Editor: Editar / Jugar / ⋯ (Hacer oficial, Copiar código, Borrar)
for i = 1, 3 do
	manejadores["Editar" .. i] = function() print("Editar nivel guardado", i) end
	manejadores["Jugar" .. i] = function() print("Probar nivel guardado", i) end
	manejadores["Opciones" .. i] = function(boton)
		local nombre = ui.refs["Nivel" .. i .. "Nombre"].Text
		UIKit.menuOpciones(boton, {
			{ "Hacer oficial", "bandera", "texto_1", function() print("Hacer oficial", i) end },
			{ "Copiar código", "codigo", "texto_1", function() print("Copiar código", i) end },
			{ "Borrar", "papelera", "rojo", function()
				UIKit.confirmar("¿Borrar «" .. nombre .. "»?", "Se borrarán el nivel y su código. Esta acción no se puede deshacer.", function()
					print("Borrar nivel", i) -- Claude: RemoteFunction al servidor
				end)
			end },
		})
	end
end

mostrar = function(i)
	actual = i
	if ui then
		ui.destruir()
	end
	ui = UIKit.construir(PESTANAS[i], manejadores)
	if i == 1 then
		pintarNivel()
	end
end

abrirEvento.Event:Connect(function(nombre)
	local i = NOMBRE_A_PESTANA[nombre]
	if i then
		mostrar(i)
	end
end)
local _ = actual
