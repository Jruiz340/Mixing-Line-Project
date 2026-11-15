--[[
	Beat — EL RELOJ DEL RITMO (14/11/2026; fase H2 de
	PLAN_MUNDOS_Y_GUARDIANES.md).

	"Todo se mueve por la música": un solo reloj dice en qué golpe va la
	canción que suena, para que el lobby (y luego las cinemáticas y los
	menús) laten a tiempo, como Hi-Fi Rush, que construyó todo el juego
	desde el compás.

	  - Beat.TRACKS: el tempo de cada canción ({ bpm, first = segundo del
	    primer golpe }), medido con tools/levels/tempo (sin darle a Probar).
	    Una canción sin tempo medido no hace latir nada (mejor quieto que a
	    destiempo).
	  - Beat.at(t, bpm, first): el golpe (con decimales) en el segundo t.
	  - Beat.envelope(beat): el latido, de 0 a 1: sube rápido (pero no de
	    golpe: nada de destellos) y se apaga suave antes del golpe
	    siguiente; el primero de cada compás pesa más.
	  - Beat.follow(sound): el cliente sigue esa canción. Beat.state() da
	    { beat, pulse, strength, bpm }: `pulse` ya va multiplicado por
	    `strength` (0 si no suena o está en silencio, y entra y sale
	    despacio).
]]

local RunService = game:GetService("RunService")

local Beat = {}

-- Medidas el 14/11/2026 con tools/levels/tempo (pasos 1 y 2). `firm`: lo
-- claro que es el pulso (pico/media; con menos de ~1,3 casi no hay).
Beat.TRACKS = {
	["rbxassetid://139568344220252"] = { bpm = 108.90, first = 0.428, firm = 2.07 }, -- Slow Mornings
	["rbxassetid://90139276217402"] = { bpm = 93.72, first = 0.268, firm = 2.09 }, -- Coffee and Strings (mide 187,4: va a la mitad)
	["rbxassetid://108941007756808"] = { bpm = 81.10, first = 0.220, firm = 1.77 }, -- September Jazz
	["rbxassetid://97402087391351"] = { bpm = 77.40, first = 0.088, firm = 2.65 }, -- Wooden Strings
	["rbxassetid://81391601751942"] = { bpm = 80.00, first = 0.536, firm = 3.73 }, -- Quiet Jazz Affair
	["rbxassetid://129233339440750"] = { bpm = 97.02, first = 0.412, firm = 2.71 }, -- Late Afternoon
}

-- El latido sube en este trozo del golpe (no de golpe: no destella).
Beat.RISE = 0.06
-- Lo que pesan los golpes que no abren compás.
Beat.OFFBEAT = 0.55

function Beat.at(t, bpm, first)
	if not bpm or bpm <= 0 then
		return 0
	end
	return (t - (first or 0)) * bpm / 60
end

function Beat.envelope(beat)
	if beat < 0 then
		return 0
	end
	local phase = beat % 1
	local rise = math.clamp(phase / Beat.RISE, 0, 1)
	local v = rise * (1 - phase) ^ 2.4
	if math.floor(beat) % 4 ~= 0 then
		v *= Beat.OFFBEAT
	end
	return v
end

-- Registrar una canción a mano (la de un nivel, que trae su bpm).
-- `mode = "loud"`: una canción sin pulso firme (orquestal): el latido sale de
-- su volumen en cada momento, no de la rejilla del tempo.
function Beat.register(soundId, bpm, first, firm, mode)
	if typeof(soundId) == "string" and typeof(bpm) == "number" and bpm > 0 then
		Beat.TRACKS[soundId] = { bpm = bpm, first = first or 0, firm = firm, mode = mode }
	end
end

local clock = { sound = nil, est = 0, beat = -1, pulse = 0, strength = 0, bpm = 0, id = nil, avg = 0, peak = 1, loud = 0 }

function Beat.state()
	return clock
end

function Beat.step(dt)
	local s = clock.sound
	local info = s and s.Parent and s.IsPlaying and Beat.TRACKS[s.SoundId]
	local target = 0
	if info then
		if clock.id ~= s.SoundId then
			clock.id = s.SoundId
			clock.est = s.TimePosition
		end
		-- TimePosition llega a saltos: se avanza con el reloj y se corrige
		-- solo si se aleja
		clock.est += dt * s.PlaybackSpeed
		if math.abs(clock.est - s.TimePosition) > 0.12 then
			clock.est = s.TimePosition
		end
		clock.bpm = info.bpm
		clock.beat = Beat.at(clock.est, info.bpm, info.first)
		-- con la música muy baja (o apagada en Perfil), no late
		target = math.clamp(s.Volume / 0.05, 0, 1)
	end
	clock.strength += (target - clock.strength) * math.min(1, dt * 1.5)
	if clock.strength < 0.002 then
		clock.strength = 0
	end
	if info and info.mode == "loud" then
		local L = s.PlaybackLoudness
		clock.avg += (L - clock.avg) * math.min(1, dt * 1.2)
		clock.peak = math.max(clock.peak * (1 - dt * 0.25), L, clock.avg + 1)
		local x = math.clamp((L - clock.avg) / (clock.peak - clock.avg), 0, 1)
		clock.loud = math.max(x, clock.loud - dt * 2.2)
		clock.pulse = clock.loud * clock.strength
	else
		clock.pulse = Beat.envelope(clock.beat) * clock.strength
	end
end

local connection = nil
function Beat.follow(sound)
	clock.sound = sound
	clock.id = nil
	if not connection and RunService:IsClient() then
		connection = RunService.RenderStepped:Connect(Beat.step)
	end
end

return Beat
