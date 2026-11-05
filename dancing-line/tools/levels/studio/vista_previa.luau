--[[
	VISTA PREVIA DE UN NIVEL EN STUDIO, sin darle a Probar (pegar en
	execute_luau del MCP, modo edición). Antes, UNA vez: guardar Lighting en
	ServerStorage.ClaudeBackup (hijos + atributos L_*), para devolverla.
	Clona DancingLine a ServerStorage (en modo edición `require` guarda las
	versiones viejas), arma el nivel `id` en workspace.ClaudePreview, corrido
	(6000, 0, 6000), y deja _G.CP.pose(t): pone el escenario, el cielo y la
	cámara del juego en el segundo t (capturar DOS veces: la captura va un
	paso atrás). Al acabar: borrar ClaudePreview y DL_LvPrev4, devolver
	Lighting y borrar ClaudeBackup. Ver MANUAL, "Mirar en Studio".
]]
local SS = game.ServerStorage
local o = SS:FindFirstChild("DL_LvPrev4") if o then o:Destroy() end
local dl = game.ReplicatedStorage.DancingLine:Clone(); dl.Name = "DL_LvPrev4"; dl.Parent = SS
-- rehacer BUILD con módulos frescos (el nivel nuevo)
local Stage = require(dl.Stage)
local Chart = require(dl.Chart)
local Theme = require(dl.Theme)
local Run = require(dl.Run)
local World = require(dl.World)
local GameCamera = require(dl.GameCamera)
local id = "SendaDeEscarcha" -- el nivel a mirar
local old2 = workspace:FindFirstChild("ClaudePreview"); if old2 then old2:Destroy() end
local level = Chart.getLevel(id)
local OFF = Vector3.new(6000, 0, 6000)
local f = Instance.new("Folder"); f.Name = "ClaudePreview"; f.Parent = workspace
local model = Stage.find(level, id):Clone()
model.Name = "Stage"
for _, part in ipairs(model:GetDescendants()) do
	if part:IsA("BasePart") then
		part.Anchored = true
		if Stage.isMarker(part) then part.Transparency = 1; part.CanCollide = false end
	end
end
model:PivotTo(model:GetPivot() + OFF)
model.Parent = f
local stage = Stage.attach(model)
local theme = Theme.get(level)
Theme.apply(theme)
local world = World.forRun(level, id)
_G.CP = { OFF = OFF, pose = function(t)
	local s = Run.new(world)
	Run.advance(s, t, level.solution)
	local head = Vector3.new(s.pos.X, s.y or 0, s.pos.Z) + OFF
	local beat = (t - (level.firstBeatOffset or 0)) * (level.bpm / 60)
	Stage.update(stage, t, beat, head)
	Stage.sky(stage, t, theme.fog, theme.ambient)
	local cf, fov = GameCamera.at(level, stage, t, head, GameCamera.diagonal(s.dir, s.side))
	workspace.CurrentCamera.CFrame = cf
	workspace.CurrentCamera.FieldOfView = fov
	return string.format("t=%.1f y=%.1f", t, s.y or 0)
end }
_G.CP.pose(8) task.wait(2) return _G.CP.pose(8)