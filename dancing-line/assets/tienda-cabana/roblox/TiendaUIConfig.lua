--!strict
-- TiendaUIConfig: datos para la interfaz de la TIENDA (diorama 3D frontal).
-- Generado automáticamente. Coordenadas de pantalla normalizadas 0-1 (origen arriba-izquierda) dentro de un contenedor 16:9.
local Config = {}

-- Cámara por defecto (modelo importado sin rotar, frente = -Z, base en Y=0, centro en X=0, Z=0)
Config.CameraFOV = 30 -- grados, vertical (Camera.FieldOfView)
Config.CameraCFrame = CFrame.lookAt(Vector3.new(0, 13.9, -53), Vector3.new(0, 13.9, 0))
-- Cámara relativa al CENTRO de model:GetBoundingBox() (no depende de dónde quedó el pivote al importar)
Config.CameraDistance = 53
Config.CameraOffsetFromBBox = CFrame.new(0, 0, -53) * CFrame.Angles(0, math.pi, 0)
-- La versión de Parts (.rbxmx) trae además una Part invisible 'Camara_UI' con este CFrame exacto
Config.AspectRatio = 16 / 9
Config.ContentSizeStuds = Vector3.new(49.6, 27.7, 5.2)

export type Rect = { x: number, y: number, w: number, h: number, hx: number, hy: number, hw: number, hh: number, kind: string, ui: string, text: string }
-- x,y,w,h = cara visible de la placa; hx,hy,hw,hh = zona táctil recomendada (mínimo ~44 pt en un teléfono de 390 pt de alto)
Config.Rects = {
	Sign_Title = { x = 0.3308, y = 0.0789, w = 0.3384, h = 0.1196, hx = 0.3308, hy = 0.0789, hw = 0.3384, hh = 0.1196, kind = "title", ui = "TextLabel", text = "TIENDA" },
	Btn_Back = { x = 0.0551, y = 0.0793, w = 0.0853, h = 0.0867, hx = 0.0551, hy = 0.0662, hw = 0.0853, hh = 0.1128, kind = "button_icon", ui = "TextButton", text = "←" },
	Coin_Display = { x = 0.8108, y = 0.0793, w = 0.1341, h = 0.0867, hx = 0.8108, hy = 0.0793, hw = 0.1341, hh = 0.0867, kind = "coins", ui = "TextLabel", text = "2,450" },
	Coin_AddButton = { x = 0.9093, y = 0.0834, w = 0.0409, h = 0.0728, hx = 0.8980, hy = 0.0634, hw = 0.0635, hh = 0.1128, kind = "plus", ui = "TextButton", text = "+" },
	Tab_01 = { x = 0.0869, y = 0.2268, w = 0.1214, h = 0.0731, hx = 0.0869, hy = 0.2069, hw = 0.1214, hh = 0.1128, kind = "tab", ui = "TextButton", text = "Destacado" },
	Tab_02 = { x = 0.2279, y = 0.2268, w = 0.1214, h = 0.0731, hx = 0.2279, hy = 0.2069, hw = 0.1214, hh = 0.1128, kind = "tab", ui = "TextButton", text = "Personajes" },
	Tab_03 = { x = 0.3688, y = 0.2268, w = 0.1214, h = 0.0731, hx = 0.3688, hy = 0.2069, hw = 0.1214, hh = 0.1128, kind = "tab", ui = "TextButton", text = "Líneas" },
	Tab_04 = { x = 0.5098, y = 0.2268, w = 0.1214, h = 0.0731, hx = 0.5098, hy = 0.2069, hw = 0.1214, hh = 0.1128, kind = "tab", ui = "TextButton", text = "Adornos" },
	Tab_05 = { x = 0.6507, y = 0.2268, w = 0.1214, h = 0.0731, hx = 0.6507, hy = 0.2069, hw = 0.1214, hh = 0.1128, kind = "tab", ui = "TextButton", text = "Mascotas" },
	Tab_06 = { x = 0.7917, y = 0.2268, w = 0.1214, h = 0.0731, hx = 0.7917, hy = 0.2069, hw = 0.1214, hh = 0.1128, kind = "tab", ui = "TextButton", text = "Emotes" },
	Preview_Screen = { x = 0.1249, y = 0.3537, w = 0.2296, h = 0.4287, hx = 0.1249, hy = 0.3537, hw = 0.2296, hh = 0.4287, kind = "screen", ui = "ViewportFrame", text = "" },
	Preview_NamePlate = { x = 0.1275, y = 0.7207, w = 0.1913, h = 0.0651, hx = 0.1275, hy = 0.7207, hw = 0.1913, hh = 0.0651, kind = "nameplate", ui = "TextLabel", text = "Zorro Veloz" },
	Shelf_Header = { x = 0.4961, y = 0.3373, w = 0.1618, h = 0.0411, hx = 0.4961, hy = 0.3373, hw = 0.1618, hh = 0.0411, kind = "header", ui = "TextLabel", text = "Personajes" },
	Card_01 = { x = 0.4292, y = 0.389, w = 0.1376, h = 0.1697, hx = 0.4292, hy = 0.3890, hw = 0.1376, hh = 0.1697, kind = "card", ui = "ImageButton", text = "Zorro Veloz" },
	Card_02 = { x = 0.5995, y = 0.389, w = 0.1384, h = 0.1697, hx = 0.5995, hy = 0.3890, hw = 0.1384, hh = 0.1697, kind = "card", ui = "ImageButton", text = "Búho Sabio" },
	Card_03 = { x = 0.7691, y = 0.389, w = 0.1398, h = 0.1697, hx = 0.7691, hy = 0.3890, hw = 0.1398, hh = 0.1697, kind = "card", ui = "ImageButton", text = "Ciervo del Bosque" },
	Card_04 = { x = 0.4292, y = 0.5936, w = 0.1376, h = 0.1714, hx = 0.4292, hy = 0.5936, hw = 0.1376, hh = 0.1714, kind = "card", ui = "ImageButton", text = "Conejo Saltarín" },
	Card_05 = { x = 0.5995, y = 0.5936, w = 0.1384, h = 0.1714, hx = 0.5995, hy = 0.5936, hw = 0.1384, hh = 0.1714, kind = "card", ui = "ImageButton", text = "Pingüino Polar" },
	Card_06 = { x = 0.7691, y = 0.5936, w = 0.1398, h = 0.1714, hx = 0.7691, hy = 0.5936, hw = 0.1398, hh = 0.1714, kind = "card", ui = "ImageButton", text = "Tortuga del Río" },
	Info_Panel = { x = 0.0403, y = 0.8399, w = 0.2929, h = 0.1157, hx = 0.0403, hy = 0.8399, hw = 0.2929, hh = 0.1157, kind = "info", ui = "TextLabel", text = "¡Los objetos desbloqueados aparecerán en tu aldea!" },
	Btn_Detalles = { x = 0.3556, y = 0.8399, w = 0.1342, h = 0.1157, hx = 0.3556, hy = 0.8399, hw = 0.1342, hh = 0.1157, kind = "button", ui = "TextButton", text = "DETALLES" },
	Btn_Equipar = { x = 0.5142, y = 0.8399, w = 0.1342, h = 0.1157, hx = 0.5142, hy = 0.8399, hw = 0.1342, hh = 0.1157, kind = "button", ui = "TextButton", text = "EQUIPAR" },
	Btn_Comprar = { x = 0.6749, y = 0.8363, w = 0.2766, h = 0.1229, hx = 0.6749, hy = 0.8363, hw = 0.2766, hh = 0.1229, kind = "button_main", ui = "TextButton", text = "COMPRAR" },
} :: { [string]: Rect }

-- Piezas 2D (ui_png/). SliceCenter en píxeles de la imagen original. AssetId vacío hasta subirlas.
export type Piece = { File: string, SizePx: Vector2, SliceCenter: any, AssetId: string }
Config.Pieces = {
	titulo_cartel = { File = "ui_png/titulo_cartel.png", SizePx = Vector2.new(1573, 376), SliceCenter = nil, AssetId = "" },
	titulo_cartel_sin_texto = { File = "ui_png/titulo_cartel_sin_texto.png", SizePx = Vector2.new(1573, 376), SliceCenter = nil, AssetId = "" },
	pestana = { File = "ui_png/pestana.png", SizePx = Vector2.new(538, 210), SliceCenter = Rect.new(28, 28, 510, 182), AssetId = "" },
	pestana_presionado = { File = "ui_png/pestana_presionado.png", SizePx = Vector2.new(538, 210), SliceCenter = Rect.new(28, 28, 510, 182), AssetId = "" },
	pestana_seleccion_brillo = { File = "ui_png/pestana_seleccion_brillo.png", SizePx = Vector2.new(574, 246), SliceCenter = nil, AssetId = "" },
	pestana_seleccionada = { File = "ui_png/pestana_seleccionada.png", SizePx = Vector2.new(538, 210), SliceCenter = Rect.new(28, 28, 510, 182), AssetId = "" },
	pestana_seleccionada_presionado = { File = "ui_png/pestana_seleccionada_presionado.png", SizePx = Vector2.new(538, 210), SliceCenter = Rect.new(28, 28, 510, 182), AssetId = "" },
	tarjeta_item = { File = "ui_png/tarjeta_item.png", SizePx = Vector2.new(602, 434), SliceCenter = Rect.new(28, 28, 574, 406), AssetId = "" },
	tarjeta_item_presionado = { File = "ui_png/tarjeta_item_presionado.png", SizePx = Vector2.new(602, 434), SliceCenter = Rect.new(28, 28, 574, 406), AssetId = "" },
	tarjeta_item_seleccion_brillo = { File = "ui_png/tarjeta_item_seleccion_brillo.png", SizePx = Vector2.new(638, 470), SliceCenter = nil, AssetId = "" },
	boton = { File = "ui_png/boton.png", SizePx = Vector2.new(570, 298), SliceCenter = Rect.new(28, 28, 542, 270), AssetId = "" },
	boton_presionado = { File = "ui_png/boton_presionado.png", SizePx = Vector2.new(570, 298), SliceCenter = Rect.new(28, 28, 542, 270), AssetId = "" },
	boton_principal = { File = "ui_png/boton_principal.png", SizePx = Vector2.new(1130, 314), SliceCenter = Rect.new(28, 28, 1102, 286), AssetId = "" },
	boton_principal_presionado = { File = "ui_png/boton_principal_presionado.png", SizePx = Vector2.new(1130, 314), SliceCenter = Rect.new(28, 28, 1102, 286), AssetId = "" },
	boton_volver = { File = "ui_png/boton_volver.png", SizePx = Vector2.new(378, 234), SliceCenter = Rect.new(28, 28, 350, 206), AssetId = "" },
	boton_volver_presionado = { File = "ui_png/boton_volver_presionado.png", SizePx = Vector2.new(378, 234), SliceCenter = Rect.new(28, 28, 350, 206), AssetId = "" },
	panel_monedas = { File = "ui_png/panel_monedas.png", SizePx = Vector2.new(570, 234), SliceCenter = nil, AssetId = "" },
	panel_info = { File = "ui_png/panel_info.png", SizePx = Vector2.new(1194, 298), SliceCenter = Rect.new(28, 28, 1166, 270), AssetId = "" },
	placa_nombre = { File = "ui_png/placa_nombre.png", SizePx = Vector2.new(794, 186), SliceCenter = Rect.new(28, 28, 766, 158), AssetId = "" },
	cabecera_estante = { File = "ui_png/cabecera_estante.png", SizePx = Vector2.new(714, 143), SliceCenter = Rect.new(28, 28, 686, 115), AssetId = "" },
	arco_preview = { File = "ui_png/arco_preview.png", SizePx = Vector2.new(1154, 1102), SliceCenter = nil, AssetId = "" },
	barra_inferior = { File = "ui_png/barra_inferior.png", SizePx = Vector2.new(3730, 395), SliceCenter = Rect.new(56, 56, 3674, 339), AssetId = "" },
	estante_fondo = { File = "ui_png/estante_fondo.png", SizePx = Vector2.new(2274, 1098), SliceCenter = Rect.new(64, 64, 2210, 1034), AssetId = "" },
	linterna = { File = "ui_png/linterna.png", SizePx = Vector2.new(165, 439), SliceCenter = nil, AssetId = "" },
	moneda_icono = { File = "ui_png/moneda_icono.png", SizePx = Vector2.new(154, 154), SliceCenter = nil, AssetId = "" },
	boton_mas = { File = "ui_png/boton_mas.png", SizePx = Vector2.new(162, 162), SliceCenter = nil, AssetId = "" },
	fondo_tienda = { File = "ui_png/fondo_tienda_1920x1080.png", SizePx = Vector2.new(1920, 1080), SliceCenter = nil, AssetId = "" },
}

return Config
