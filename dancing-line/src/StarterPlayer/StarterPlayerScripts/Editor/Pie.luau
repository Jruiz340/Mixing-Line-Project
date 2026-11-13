--[[
	Pie
	EL MENÚ CIRCULAR (13/11/2026; fase 7 de PLAN_EDITOR.md, como los "pie
	menus" de Blender): un CLIC DERECHO RÁPIDO (sin arrastrar: arrastrar
	sigue girando la cámara) abre alrededor del ratón un anillo con lo de
	siempre, a un gesto:
	  con algo elegido   Copiar · Pegar · Duplicar · Borrar · Girar 90° ·
	                     Centrar · Propiedades · Esquema
	  sin nada elegido   Pegar · Deshacer · Rehacer · Buscar (Ctrl+K) ·
	                     Ver todo · Esquema · Herramientas · Propiedades
	Se cierra al elegir, con Esc o tocando fuera. Entra con un pequeño
	salto (de 0,6 a 1).

	Parte del editor (ver Editor/init.luau): Pie.build(S, UI, deps) desde
	Interface; S.openPie(posición) lo abre (lo llama Input).
]]

local TweenService = game:GetService("TweenService")

local Pie = {}

local RADIUS = 86
local SIZE = 66

function Pie.build(S, UI, deps)
	local shade = Instance.new("TextButton")
	shade.Name = "PieShade"
	shade.Text = ""
	shade.AutoButtonColor = false
	shade.BackgroundTransparency = 1
	shade.Size = UDim2.fromScale(1, 1)
	shade.ZIndex = 80
	shade.Visible = false
	shade.Parent = S.gui

	local ring = Instance.new("Frame")
	ring.Name = "Pie"
	ring.BackgroundTransparency = 1
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Size = UDim2.new(0, RADIUS * 2 + SIZE, 0, RADIUS * 2 + SIZE)
	ring.ZIndex = 81
	ring.Parent = shade
	local scale = Instance.new("UIScale")
	scale.Parent = ring
	-- el aro de fondo y el punto del centro
	local hub = Instance.new("Frame")
	hub.AnchorPoint = Vector2.new(0.5, 0.5)
	hub.Position = UDim2.fromScale(0.5, 0.5)
	hub.Size = UDim2.new(0, RADIUS * 2, 0, RADIUS * 2)
	hub.BackgroundTransparency = 0.55
	hub.ZIndex = 81
	hub.Parent = ring
	UI.corner(hub, RADIUS)
	UI.bind(hub, function(p)
		hub.BackgroundColor3 = p.bg
	end)
	local edge = UI.stroke(hub, nil, 1.5, 0.6)
	UI.bind(edge, function(p)
		edge.Color = p.accent
	end)
	local dot = Instance.new("Frame")
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.new(0, 10, 0, 10)
	dot.ZIndex = 82
	dot.Parent = ring
	UI.corner(dot, 5)
	UI.bind(dot, function(p)
		dot.BackgroundColor3 = p.accent
	end)

	local buttons = {}
	local function close()
		shade.Visible = false
	end

	local function actions(hasSelection)
		local d = deps
		if hasSelection then
			return {
				{ "Copiar", d.copy, "Ctrl+C" }, { "Pegar", d.paste, "Ctrl+V" }, { "Duplicar", d.duplicate, "Ctrl+D" },
				{ "Borrar", d.delete, "Supr" }, { "Girar 90°", d.rotate, "R" }, { "Centrar", d.focus, "F" },
				{ "Propie-\ndades", function() S.toggleInspector(true) end, "" }, { "Esquema", function() S.toggleOutline(true) end, "" },
			}
		end
		return {
			{ "Pegar", d.paste, "Ctrl+V" }, { "Deshacer", d.undo, "Ctrl+Z" }, { "Rehacer", d.redo, "Ctrl+Y" },
			{ "Buscar", function() S.openPalette() end, "Ctrl+K" }, { "Ver todo", d.frameLevel, "G" },
			{ "Esquema", function() S.toggleOutline(true) end, "" }, { "Herra-\nmientas", function() S.toggleTools(true) end, "" },
			{ "Propie-\ndades", function() S.toggleInspector(true) end, "" },
		}
	end

	function Pie.open(at)
		for _, b in ipairs(buttons) do
			b:Destroy()
		end
		buttons = {}
		local hasSelection = false
		for _ in pairs(S.selected or {}) do
			hasSelection = true
			break
		end
		local list = actions(hasSelection)
		for i, item in ipairs(list) do
			local a = -math.pi / 2 + (i - 1) / #list * math.pi * 2
			local b = UI.button(ring, {
				text = item[1], size = 11, width = UDim2.new(0, SIZE, 0, SIZE), radius = SIZE // 2, role = "soft",
				onClick = function()
					close()
					if item[2] then
						local ok, err = pcall(item[2])
						if not ok then
							S.status("No se pudo: " .. tostring(err), "danger")
						end
					end
				end,
			})
			b.AnchorPoint = Vector2.new(0.5, 0.5)
			b.Position = UDim2.new(0.5, math.cos(a) * RADIUS, 0.5, math.sin(a) * RADIUS)
			b.TextWrapped = true
			b.ZIndex = 83
			if item[3] ~= "" and S.tip then
				S.tip(b, item[1]:gsub("%-\n", "") .. " (" .. item[3] .. ")")
			end
			table.insert(buttons, b)
		end
		-- dentro de la pantalla, con su escala
		local k = S.uiScale or 1
		local screen = S.gui.AbsoluteSize / k
		local half = (RADIUS + SIZE / 2) + 6
		local p = at / k
		ring.Position = UDim2.new(0, math.clamp(p.X, half, screen.X - half), 0, math.clamp(p.Y, half, screen.Y - half))
		shade.Visible = true
		scale.Scale = 0.6
		TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end

	shade.MouseButton1Click:Connect(close)
	shade.MouseButton2Click:Connect(close)
	S.openPie = Pie.open
	S.closePie = function()
		if shade.Visible then
			close()
			return true
		end
		return false
	end
	return Pie
end

return Pie
