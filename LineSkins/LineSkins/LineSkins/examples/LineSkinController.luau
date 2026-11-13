--!nonstrict
--[[
	LineSkinController (ModuleScript de EJEMPLO, lado cliente)
	=========================================================
	Adaptador entre el controlador de la línea del juego y LineSkins.
	El juego solo tiene que llamar a 5 funciones; nada más depende de cómo
	esté programada la línea.

		local Skins = require(ReplicatedStorage.Shared.LineSkinController)
		local ctl = Skins.attach(cabezaDeLaLinea, { skin = "oso_explorador", scale = 1 })

		-- cada frame, DESPUÉS de mover la cabeza de la línea:
		ctl:step(dt)                         (o ctl:step(dt, { airborne = true }) al caer)

		-- cuando el juego crea un segmento nuevo del rastro:
		ctl:styleSegment(segmento)

		-- al chocar / perder:            ctl:die()
		-- al reiniciar el nivel:          ctl:restart()
		-- al cambiar de skin en la tienda: ctl:setSkin("fenix")

	Ajusta las rutas de require a tu árbol de Rojo.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LineSkins = require(ReplicatedStorage.Shared.LineSkins)

local Controller = {}
Controller.__index = Controller

--[[ head : BasePart que representa la cabeza de la línea (el cubo que se mueve)
	opts:
		skin      id inicial (por defecto el primero del catálogo)
		scale     ancho de la línea en studs (por defecto head.Size.X)
		hideHead  ocultar el cubo original (por defecto true)
		hideSegments  ocultar los bloques del rastro del juego y dejar solo la
		              estela plana de la skin (por defecto true). Con false,
		              los bloques se pintan con el color/material de la skin.
		parent    dónde va el modelo de la skin (por defecto workspace) ]]
function Controller.attach(head, opts)
	opts = opts or {}
	local self = setmetatable({}, Controller)
	self.head = head
	self.scale = opts.scale or head.Size.X
	self.parent = opts.parent or workspace
	self.hideHead = opts.hideHead ~= false
	self.hideSegments = opts.hideSegments ~= false
	self.originalTransparency = head.Transparency
	self.segments = {}
	self:setSkin(opts.skin or LineSkins.list()[1].id)
	return self
end

function Controller:setSkin(id)
	if self.skin then
		self.skin:destroy()
	end
	self.skinId = id
	self.skin = LineSkins.create(id, { parent = self.parent, scale = self.scale })
	if self.hideHead then
		self.head.Transparency = 1
	end
	-- repintar los segmentos que ya existen
	for i = #self.segments, 1, -1 do
		local seg = self.segments[i]
		if seg.Parent then
			if not self.hideSegments then
				self.skin:styleSegment(seg)
			end
		else
			table.remove(self.segments, i)
		end
	end
end

function Controller:step(dt, input)
	if self.skin then
		self.skin:update(dt, self.head.CFrame, input)
	end
end

function Controller:styleSegment(part)
	table.insert(self.segments, part)
	if self.hideSegments then
		-- el segmento sigue existiendo (colisiones/lógica intactas), solo no se ve
		part.Transparency = 1
	elseif self.skin then
		self.skin:styleSegment(part)
	end
end

function Controller:die()
	if self.skin then
		self.skin:die()
	end
end

function Controller:restart()
	table.clear(self.segments)
	if self.skin then
		self.skin:revive()
	end
end

function Controller:detach()
	if self.skin then
		self.skin:destroy()
		self.skin = nil
	end
	self.head.Transparency = self.originalTransparency
end

return Controller
