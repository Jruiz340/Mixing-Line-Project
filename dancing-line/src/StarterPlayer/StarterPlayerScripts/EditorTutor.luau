--[[
	EL PROFE NOOB (05/10/2026): la Academia del Editor.

	En el pabellon de la Academia (Lobby, al oeste) vive un noob de bloques
	que lo arma y lo anima este modulo, en el cliente (cada uno ve el suyo).
	Esta VIVO: respira, te sigue con la mirada cuando te acercas, saluda,
	y de vez en cuando se rasca la cabeza o se estira. Encima, un bocadillo
	"¿Te enseño el editor?" y un ProximityPrompt (E) para empezar.

	LA CLASE: la camara se pone delante del profe, la interfaz de la plaza
	se esconde y aparecen:
	  - LA PIZARRA (a la izquierda): siete capitulos arriba (se puede saltar
	    a cualquiera) y un dibujo ANIMADO de lo que se explica: una rejilla
	    donde se ponen piezas, la linea que gira con cada toque, la barra
	    del tiempo con sus golpes, el Revisor con su lista...
	  - EL DIALOGO (abajo): la cara del profe, su nombre y lo que dice, que
	    se escribe solo letra a letra (con un tic de voz), y Atras /
	    Siguiente / Salir. Teclado: → o Espacio sigue, ← vuelve, Esc sale.
	    Mando: A sigue, B sale.
	  - el profe hace un gesto en cada paso (senala la pizarra, piensa,
	    aplaude, salta...) y "habla" moviendo la cabeza mientras escribe.
	  - la pizarra 3D del pabellon muestra el capitulo y el titulo.
	Al terminar, un diploma: 100 notas y el titulo "Arquitecto 🎓" la
	primera vez (ClaimTutor, lo da el servidor).

	El contenido es el editor de verdad (ver Editor/Help y Editor/Tour): si
	cambia una herramienta, se cambia aqui tambien.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Scenery = require(Modules:WaitForChild("Scenery"))
local Lobby = require(Modules:WaitForChild("Lobby"))
local UI = require(script.Parent:WaitForChild("UI"))

local EditorTutor = {}

local INK = Color3.fromRGB(50, 54, 88)
local INK_SOFT = Color3.fromRGB(110, 112, 150)
local PAPER = Color3.fromRGB(246, 248, 255)

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local function tween(object, seconds, goal, style, direction)
	local t = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

----------------------------------------------------------------------
-- La clase: capitulos y pasos
----------------------------------------------------------------------

--[[
	Cada paso: title (corto, para la pizarra), art (el dibujo), gesture (lo
	que hace el profe) y say (lo que dice; <b>negrita</b> para lo que hay
	que recordar; %s es tu nombre). sayOther: lo que dice en vez de `say`
	a quien todavia no puede abrir el editor.
]]
EditorTutor.CHAPTERS = {
	{ title = "Bienvenida", icon = "🎓", steps = {
		{ title = "¡Hola!", art = "hola", gesture = "wave",
			say = "¡Hola, <b>%s</b>! Soy <b>%t</b>, el profe de la Academia, y te voy a enseñar a usar el <b>editor de niveles</b> de Mixing Line, paso a paso. ¡Con él puedes crear tus propios niveles!" },
		{ title = "Abrir el editor", art = "abrir", gesture = "point",
			say = "El editor se abre desde la pestaña <b>Editor</b> del menú, o con la pastilla <b>🛠️ Editor</b> de la plaza. ¡Tú ya puedes usarlo!",
			sayOther = "El editor se abre desde la pestaña <b>Editor</b> del menú. Ahora lo usan los creadores del juego, ¡pero muy pronto podrás usarlo tú! Así ya sabrás cómo va." },
		{ title = "Los cuatro modos", art = "modos", gesture = "talk",
			say = "Arriba tienes los <b>cuatro modos</b>: <b>Construir (1)</b> pone piezas, <b>Editar (2)</b> cambia lo que ya está, <b>Borrar (3)</b> quita, y <b>Ritmo (4)</b> es para la música." },
	} },
	{ title = "Construir", icon = "🧱", steps = {
		{ title = "Poner piezas", art = "construir", gesture = "point",
			say = "En <b>Construir</b>, elige una pieza del catálogo de abajo y toca el mundo para ponerla. Si <b>mantienes y arrastras</b>, pintas una pieza en cada celda: ¡un suelo entero de una pasada!" },
		{ title = "La capa", art = "capa", gesture = "think",
			say = "¿A qué altura se construye? Eso es la <b>capa</b>. Apunta a la cara de algo y pulsa <b>C</b>: la capa salta ahí. Con <b>[</b> y <b>]</b> la bajas y la subes. <b>Q</b> y <b>E</b> giran la pieza antes de ponerla." },
		{ title = "Suelo y Sólido", art = "suelo", gesture = "talk",
			say = "¡Muy importante! En <b>Transformar</b> decides si una pieza es <b>Suelo</b> (la línea la pisa) o <b>Sólido</b> (si la línea choca, pierde). Lo demás es decoración y se atraviesa." },
	} },
	{ title = "La línea", icon = "〰️", steps = {
		{ title = "Inicio y Meta", art = "marcadores", gesture = "point",
			say = "En la pestaña <b>Marcadores</b> están las piezas que mandan. Pon un <b>INICIO</b>: su flecha dice hacia dónde sale la línea. Y una <b>META</b>: se gana al pisarla. ¡Nada se pone solo, todo lo colocas tú!" },
		{ title = "Cómo se mueve", art = "linea", gesture = "talk",
			say = "La línea sale del INICIO y avanza sola. Cada toque del jugador la gira <b>90°</b>, un lado y luego el otro. Sin suelo debajo, <b>cae</b>; si no aterriza en nada, pierde. En el aire, tocar no gira." },
		{ title = "Los giros", art = "giro", gesture = "point",
			say = "El <b>Giro de toque</b> es una caja: si el jugador toca con la línea dentro, gira hacia su lado. El <b>Giro de momento</b> va por tiempo: si toca en ese tramo de la canción. ¡Ninguno gira solo!" },
		{ title = "Velocidad e Impulso", art = "velocidad", gesture = "jump",
			say = "<b>Velocidad</b> cambia lo rápido que va la línea: al pisarlo, o en un segundo de la canción. El <b>Impulso</b> la lanza hacia arriba: ¡saltos!" },
		{ title = "Diamantes y checkpoints", art = "coleccionables", gesture = "clap",
			say = "Pon <b>diamantes</b> y <b>coronas</b> para recoger, y <b>checkpoints</b> (la caja con corazón): al morir, el jugador puede <b>Continuar</b> desde el último." },
	} },
	{ title = "Editar", icon = "✋", steps = {
		{ title = "Elegir y mover", art = "editar", gesture = "point",
			say = "En <b>Editar</b>, toca una pieza para elegirla y aparecen flechas para moverla. <b>Shift + clic</b> suma más piezas; arrastrar en el vacío <b>barre</b> y elige todo lo de dentro." },
		{ title = "Transformar", art = "transformar", gesture = "talk",
			say = "La pestaña <b>Transformar</b> mueve, gira y cambia el tamaño con números exactos. Con el teclado: las flechas mueven, <b>R</b> gira 90°, <b>Ctrl+D</b> duplica y <b>Supr</b> borra." },
		{ title = "Organizar", art = "organizar", gesture = "think",
			say = "<b>Organizar</b> te ahorra trabajo: repite en fila o en rejilla, alinea, reparte, hace espejos… y <b>«A la línea»</b> lleva una pieza a donde pasó la línea en ese segundo." },
	} },
	{ title = "Ritmo", icon = "🎵", steps = {
		{ title = "La música", art = "ritmo", gesture = "talk",
			say = "En <b>Ritmo</b> pones la canción (el número del audio). Dale a <b>Espacio</b> y marca los golpes con <b>M</b> o con clic: son tu guía para que todo pase justo al ritmo. También hay <b>BPM</b>, metrónomo y detectar golpes solos." },
		{ title = "La línea de tiempo", art = "timeline", gesture = "point",
			say = "La <b>línea de tiempo</b> de abajo es la canción, y el cursor dice en qué segundo estás. Verde: tus golpes. De color: los giros de tu última prueba. Arriba, un puntito por cada animación (azul: cámara y cielo). <b>,</b> y <b>.</b> saltan de marca en marca." },
		{ title = "Animar", art = "animar", gesture = "jump",
			say = "Para <b>Animar</b>: elige una pieza, pon el cursor en un golpe y elige qué hace: aparecer, caer, subir, girar, latir, moverse, cambiar de color… ¡Así el nivel baila con la música!" },
		{ title = "Grupos y triggers", art = "grupos", gesture = "clap",
			say = "Un <b>grupo</b> (un número) une piezas. Un <b>Trigger</b> anima a todo su grupo a la vez, como en Geometry Dash. Y los <b>canales</b> cambian el color de muchas piezas juntas." },
		{ title = "Cámara y cielo", art = "camara", gesture = "talk",
			say = "Los marcadores de <b>cámara</b> hacen zoom, giran o tiemblan en un segundo; el de <b>cielo</b> cambia el color del fondo. También hay partículas, sonidos y textos en pantalla." },
	} },
	{ title = "Probar", icon = "✅", steps = {
		{ title = "Probar aquí", art = "probar", gesture = "jump",
			say = "Pulsa <b>P</b> para <b>probar aquí</b>, sin salir del editor, desde el INICIO. Si pierdes, vuelves justo antes y queda una marca roja. <b>Shift+P</b> sigue desde el último checkpoint. ¡Prueba mucho!" },
		{ title = "Revisar", art = "revisar", gesture = "think",
			say = "<b>Revisar</b> (arriba a la izquierda) te dice todo lo que está mal: si falta el INICIO o la META, giros en el aire, si te pasas de piezas… Cada problema es un botón que te lleva al sitio." },
		{ title = "Guardar y compartir", art = "guardar", gesture = "thumbs",
			say = "<b>Ctrl+S</b> guarda en tu cuenta, y <b>Copias</b> guarda las versiones de antes. Si completas tu nivel con <b>Probar</b> desde el inicio, queda <b>verificado</b>. Y con <b>Código</b> lo compartes con tus amigos." },
	} },
	--[[
		(13/11/2026) EL TALLER PRO: lo nuevo del editor (PLAN_EDITOR.md,
		fases 1 a 7), en seis pasos con sus dibujos.
	]]
	{ title = "El taller pro", icon = "🛠️", steps = {
		{ title = "Buscar acciones", art = "buscar", gesture = "point",
			say = "¿No encuentras un botón? Pulsa <b>Ctrl+K</b> (o el botón <b>⌘</b> de arriba) y escribe lo que quieres hacer: <b>duplicar</b>, <b>rejilla</b>, <b>cámara</b>… Sale la acción y con <b>Enter</b> se hace. ¡Las últimas que usaste salen primero!" },
		{ title = "El esquema", art = "esquema", gesture = "talk",
			say = "El botón <b>Esquema</b> (a la derecha) enseña <b>todo lo que hay</b> en tu nivel, ordenado: inicio y meta, marcadores, suelo, sólidos y decorado. Tiene buscador, y cada pieza un <b>ojo</b> para ocultarla y un <b>candado</b> para no elegirla sin querer." },
		{ title = "Propiedades", art = "propiedades", gesture = "think",
			say = "<b>Propiedades</b> lo enseña todo de lo elegido: <b>posición, tamaño y giro</b> (escribe el número o <b>arrastra la letra</b> del eje), el <b>color</b> con su código y los colores que ya usa tu nivel, el material, si es sólido o suelo, y su grupo." },
		{ title = "Herramientas de zona", art = "zona", gesture = "clap",
			say = "En <b>Herramientas</b>: <b>Reemplazar</b> un color o un material en todo el nivel, <b>Apilar</b> copias (¡escaleras en un segundo!), <b>Rellenar</b> un suelo entero entre dos piezas y <b>Dispersar</b> decorado con una semilla." },
		{ title = "Menú circular", art = "circular", gesture = "point",
			say = "Un <b>clic derecho rápido</b> abre un <b>menú en círculo</b> donde está tu ratón, con lo de siempre: copiar, pegar, duplicar, borrar, girar… (arrastrar con el clic derecho sigue girando la cámara)." },
		{ title = "Bucle y dificultad", art = "bucle", gesture = "jump",
			say = "En la línea de tiempo, el botón <b>A–B</b> marca un tramo que se <b>repite solo</b> al reproducir. Después de probar, una franja <b>roja o naranja</b> te avisa de dónde los toques van muy seguidos: ¡ahí está lo difícil!" },
	} },
	{ title = "Trucos", icon = "⌨️", steps = {
		{ title = "Atajos", art = "atajos", gesture = "talk",
			say = "Atajos que ahorran tiempo: <b>WASD</b> mueve la cámara, <b>F</b> encuadra lo elegido, <b>G</b> muestra todo, <b>Ctrl+Z</b> deshace, <b>V</b> enseña lo que verá el jugador y <b>H</b> pliega el panel. Y el botón <b>Guía</b> del editor lo repasa todo." },
		{ title = "¡Diploma!", art = "final", gesture = "jump", final = true,
			say = "¡Y ya está, <b>%s</b>! Ahora sabes usar el editor a fondo. Toma tu <b>diploma</b>… ¡y a crear niveles increíbles! 🎉" },
	} },
}

-- Todos los pasos en fila, con su capitulo.
local STEPS = {}
for c, chapter in ipairs(EditorTutor.CHAPTERS) do
	for s, step in ipairs(chapter.steps) do
		table.insert(STEPS, { chapter = c, index = s, step = step })
	end
end
EditorTutor.STEPS = STEPS

----------------------------------------------------------------------
-- El profe: un noob de bloques con poses
----------------------------------------------------------------------

--[[
	Las poses: cuanto se levanta cada brazo hacia delante (ax) y hacia el
	lado (az), como mira la cabeza (pitch, yaw, roll), y el cuerpo (hop:
	salto, turn: giro). Cada gesto es una funcion del tiempo; el profe va
	hacia la pose suavemente.
]]
local GESTURES = {}
GESTURES.idle = function(t)
	return { raz = 0.08 + math.sin(t * 1.3) * 0.03, laz = 0.08 + math.sin(t * 1.3 + 1) * 0.03, yaw = math.sin(t * 0.45) * 0.18, bob = math.sin(t * 2) * 0.04 }
end
GESTURES.talk = function(t)
	return { rax = 0.55 + math.sin(t * 4) * 0.25, raz = 0.3, laz = 0.12, lax = 0.15 + math.sin(t * 3 + 1) * 0.1, bob = math.sin(t * 2) * 0.04 }
end
GESTURES.wave = function(t)
	return { raz = 2.6 + math.sin(t * 9) * 0.35, roll = 0.15, laz = 0.1, bob = math.sin(t * 3) * 0.05 }
end
GESTURES.point = function(t)
	return { raz = 1.5 + math.sin(t * 3) * 0.06, rax = 0.25, yaw = -0.6, laz = 0.1, bob = math.sin(t * 2) * 0.03 }
end
GESTURES.think = function(t)
	return { rax = 2.1, raz = -0.45, roll = 0.22 + math.sin(t * 1.2) * 0.05, pitch = -0.12, laz = 0.05, lax = 0.6 }
end
GESTURES.jump = function(t)
	local h = math.abs(math.sin(t * 5))
	return { hop = h * 1.3, raz = 2.5 + h * 0.3, laz = 2.5 + h * 0.3, pitch = -0.15 }
end
GESTURES.clap = function(t)
	local k = math.sin(t * 12)
	return { rax = 1.4, lax = 1.4, raz = -0.35 + k * 0.22, laz = -0.35 + k * 0.22, bob = math.abs(k) * 0.05 }
end
GESTURES.thumbs = function(t)
	return { rax = 1.25, raz = 0.15, pitch = -0.1 + math.sin(t * 2) * 0.04, laz = 0.1, bob = math.sin(t * 2) * 0.04 }
end
GESTURES.stretch = function(t)
	return { raz = 2.9, laz = 2.9, pitch = -0.25, bob = 0.1 + math.sin(t * 1.5) * 0.05 }
end
GESTURES.scratch = function(t)
	return { rax = 2.6, raz = 0.6 + math.sin(t * 10) * 0.12, roll = 0.18, laz = 0.08 }
end

local function makeProfe(folder, spot)
	local model = Scenery.noob(folder)
	model.Name = "ProfeNoob"
	local parts = {}
	for _, name in ipairs({ "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }) do
		parts[name] = model:FindFirstChild(name)
	end
	-- Un birrete de graduado: el profe es profe.
	local cap = Scenery.block(model, Vector3.zero, Vector3.new(1.5, 0.18, 1.5), rgb(46, 42, 70))
	cap.Name = "Cap"
	cap.CanCollide = false
	local capBase = Scenery.block(model, Vector3.zero, Vector3.new(1.1, 0.35, 1.1), rgb(46, 42, 70))
	capBase.Name = "CapBase"
	capBase.CanCollide = false
	local tassel = Scenery.block(model, Vector3.zero, Vector3.new(0.12, 0.6, 0.12), rgb(255, 206, 84), 0, Enum.Material.Neon)
	tassel.Name = "Tassel"
	tassel.CanCollide = false
	-- El puntero de madera en la mano derecha.
	local pointer = Scenery.block(model, Vector3.zero, Vector3.new(0.15, 2.4, 0.15), rgb(198, 150, 104))
	pointer.Name = "Pointer"
	pointer.CanCollide = false
	local tipBall = Scenery.block(model, Vector3.zero, Vector3.new(0.3, 0.3, 0.3), rgb(255, 120, 150), 0, Enum.Material.Neon)
	tipBall.Shape = Enum.PartType.Ball
	tipBall.Name = "PointerTip"
	tipBall.CanCollide = false

	local self = { model = model, parts = parts, gesture = "idle", talking = false, base = spot, turn = 0 }
	local pose = { rax = 0, raz = 0, lax = 0, laz = 0, pitch = 0, yaw = 0, roll = 0, hop = 0, bob = 0 }

	function self.apply(dt, t, lookAt)
		local f = GESTURES[self.gesture] or GESTURES.idle
		local target = f(t)
		if self.talking then
			target.pitch = (target.pitch or 0) + math.sin(t * 14) * 0.07
		end
		-- Mira a quien tiene cerca (girando el cuerpo un poco, la cabeza mas).
		local want = 0
		if lookAt then
			local rel = spot:PointToObjectSpace(lookAt)
			if rel.Magnitude < 40 then
				want = math.clamp(math.atan2(-rel.X, -rel.Z), -1.1, 1.1)
			end
		end
		self.turn += (want * 0.5 - self.turn) * math.min(1, dt * 3)
		local a = 1 - math.exp(-dt * 9)
		for key in pairs(pose) do
			local goal = target[key] or 0
			if key == "yaw" and lookAt and self.gesture ~= "point" then
				goal += want * 0.5
			end
			pose[key] += (goal - pose[key]) * a
		end
		local body = spot * CFrame.new(0, pose.hop + pose.bob, 0) * CFrame.Angles(0, self.turn, 0)
		parts.Torso.CFrame = body * CFrame.new(0, 3, 0)
		local head = body * CFrame.new(0, 4, 0) * CFrame.Angles(pose.pitch, pose.yaw, pose.roll) * CFrame.new(0, 0.6, 0)
		parts.Head.CFrame = head
		local rArm = body * CFrame.new(1.5, 4, 0) * CFrame.Angles(pose.rax, 0, pose.raz) * CFrame.new(0, -1, 0)
		parts.RightArm.CFrame = rArm
		parts.LeftArm.CFrame = body * CFrame.new(-1.5, 4, 0) * CFrame.Angles(pose.lax, 0, -pose.laz) * CFrame.new(0, -1, 0)
		local step = pose.hop > 0.05 and 0.3 or 0
		parts.RightLeg.CFrame = body * CFrame.new(0.5, 2, 0) * CFrame.Angles(-step, 0, 0) * CFrame.new(0, -1, 0)
		parts.LeftLeg.CFrame = body * CFrame.new(-0.5, 2, 0) * CFrame.Angles(step, 0, 0) * CFrame.new(0, -1, 0)
		capBase.CFrame = head * CFrame.new(0, 0.7, 0)
		cap.CFrame = head * CFrame.new(0, 0.92, 0) * CFrame.Angles(0, math.rad(45), 0)
		tassel.CFrame = head * CFrame.new(0.55, 0.62, 0.55) * CFrame.Angles(0, 0, math.sin(t * 3) * 0.2)
		pointer.CFrame = rArm * CFrame.new(0, -1.1, -0.4) * CFrame.Angles(math.rad(-80), 0, 0) * CFrame.new(0, 1, 0)
		tipBall.CFrame = pointer.CFrame * CFrame.new(0, 1.2, 0)
	end
	return self
end

--[[
	EL PROFE CON AVATAR DE VERDAD (el del dueño, que arma el servidor en
	DancingLine.TutorAvatar). Se anima con las animaciones de Roblox
	(estar de pie, saludar, senalar, celebrar, reir) y, encima, a mano: el
	cuerpo gira hacia quien tiene cerca (o hacia la pizarra al senalar), y
	la cabeza mira y asiente al hablar (el cuello). Misma forma que el noob
	(apply, gesture, talking, parts) para que el resto no note la
	diferencia. nil si el modelo no sirve.
]]
local EMOTES = {
	R15 = { idle = "507766388", wave = "507770239", point = "507770453", cheer = "507770677", laugh = "507770818" },
	R6 = { idle = "180435571", wave = "128777973", point = "128853357", cheer = "129423030", laugh = "129423131" },
}
-- Que animacion pone cada gesto (los demas: de pie, con la cabeza).
local GESTURE_EMOTE = { wave = "wave", point = "point", jump = "cheer", clap = "laugh", thumbs = "cheer" }

local function makeAvatarProfe(folder, spot, template)
	local model = template:Clone()
	model.Name = "Profe"
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then
		model:Destroy()
		return nil
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("Sound") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			-- Solo la raiz anclada: el esqueleto (Motor6D) cuelga de ella.
			d.Anchored = false
			d.CanCollide = false
			d.CanTouch = false
			d.Massless = true
		end
	end
	root.Anchored = true
	root.Transparency = 1
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	pcall(function()
		humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
	end)
	local r6 = humanoid.RigType == Enum.HumanoidRigType.R6
	local height = Scenery.rootHeight(humanoid, root)
	root.CFrame = spot * CFrame.new(0, height, 0)
	model.Parent = folder

	local head = model:FindFirstChild("Head")
	local torso = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
	local hand = model:FindFirstChild("RightHand") or model:FindFirstChild("Right Arm")
	local neck = r6 and torso and torso:FindFirstChild("Neck") or (head and head:FindFirstChild("Neck"))
	local neckBase = neck and neck:IsA("Motor6D") and neck.C0 or nil

	-- El puntero de madera, en la mano.
	if hand then
		local pointer = Scenery.block(model, Vector3.zero, Vector3.new(0.15, 2.4, 0.15), rgb(198, 150, 104))
		pointer.Name = "Pointer"
		pointer.Anchored = false
		pointer.Massless = true
		pointer.CFrame = hand.CFrame * CFrame.new(0, -hand.Size.Y / 2, -0.2) * CFrame.Angles(math.rad(-80), 0, 0) * CFrame.new(0, 1, 0)
		local tip = Scenery.block(model, Vector3.zero, Vector3.new(0.3, 0.3, 0.3), rgb(255, 120, 150), 0, Enum.Material.Neon)
		tip.Shape = Enum.PartType.Ball
		tip.Anchored = false
		tip.Massless = true
		tip.CFrame = pointer.CFrame * CFrame.new(0, 1.2, 0)
		for _, p in ipairs({ pointer, tip }) do
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = hand
			weld.Part1 = p
			weld.Parent = p
		end
	end

	-- Las animaciones.
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	local ids = r6 and EMOTES.R6 or EMOTES.R15
	local tracks = {}
	for key, id in pairs(ids) do
		local anim = Instance.new("Animation")
		anim.AnimationId = "rbxassetid://" .. id
		local ok, track = pcall(function()
			return animator:LoadAnimation(anim)
		end)
		if ok and track then
			track.Looped = true
			track.Priority = key == "idle" and Enum.AnimationPriority.Idle or Enum.AnimationPriority.Action
			tracks[key] = track
		end
	end
	if tracks.idle then
		tracks.idle:Play(0.3)
	end

	local self = { model = model, parts = { Head = head or root, Torso = torso or root }, gesture = "idle", talking = false, base = spot, turn = 0 }
	local playing, playingName = nil, nil
	local look = { pitch = 0, yaw = 0, roll = 0, hop = 0 }

	function self.apply(dt, t, lookAt)
		-- La animacion del gesto (si tiene) sobre la de estar de pie.
		local wanted = GESTURE_EMOTE[self.gesture]
		if wanted ~= playingName then
			if playing then
				playing:Stop(0.3)
			end
			playing = wanted and tracks[wanted] or nil
			playingName = wanted
			if playing then
				playing:Play(0.3)
			end
		end
		-- El cuerpo: hacia quien tiene cerca; al senalar, hacia la pizarra
		-- (que esta a su derecha).
		local want = 0
		if lookAt then
			local rel = spot:PointToObjectSpace(lookAt)
			if rel.Magnitude < 40 then
				want = math.clamp(math.atan2(-rel.X, -rel.Z), -1.1, 1.1)
			end
		end
		local bodyGoal = self.gesture == "point" and -0.85 or want * 0.5
		self.turn += (bodyGoal - self.turn) * math.min(1, dt * 3)
		local hopGoal = self.gesture == "jump" and math.abs(math.sin(t * 5)) * 0.8 or 0
		local a = 1 - math.exp(-dt * 9)
		look.hop += (hopGoal - look.hop) * a
		root.CFrame = spot * CFrame.new(0, height + look.hop, 0) * CFrame.Angles(0, self.turn, 0)
		-- La cabeza: mira, piensa ladeada y asiente al hablar.
		if neckBase then
			local yaw = self.gesture == "point" and 0 or (want - self.turn) * 0.6
			local roll = (self.gesture == "think" or self.gesture == "scratch") and 0.22 or 0
			local pitch = self.talking and math.sin(t * 14) * 0.08 or 0
			look.yaw += (yaw - look.yaw) * a
			look.roll += (roll - look.roll) * a
			look.pitch += (pitch - look.pitch) * a
			if r6 then
				neck.C0 = neckBase * CFrame.Angles(-look.pitch, look.roll, look.yaw)
			else
				neck.C0 = neckBase * CFrame.Angles(look.pitch, look.yaw, look.roll)
			end
		end
	end
	return self
end

EditorTutor.makeAvatarProfe = makeAvatarProfe

----------------------------------------------------------------------
-- Los dibujos de la pizarra
----------------------------------------------------------------------

--[[
	Cada dibujo arma Frames en un lienzo de 600x300 y los anima mientras
	`alive()` sea verdad (cambiar de paso lo apaga). Pequenas piezas:
	rect (caja centrada en x, y), label, keycap, icon y pop (aparecer con
	rebote).
]]
local A = {}

function A.rect(parent, x, y, w, h, color, radius, name)
	local f = Instance.new("Frame")
	f.Name = name or "Box"
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.new(0, x, 0, y)
	f.Size = UDim2.new(0, w, 0, h)
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	f.Parent = parent
	if radius and radius > 0 then
		UI.corner(f, radius)
	end
	return f
end

function A.label(parent, x, y, w, h, text, size, color, font)
	local l = Instance.new("TextLabel")
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.new(0, x, 0, y)
	l.Size = UDim2.new(0, w, 0, h)
	l.BackgroundTransparency = 1
	l.Font = font or UI.font.display
	l.Text = text
	l.TextSize = size or 18
	l.TextColor3 = color or INK
	l.TextWrapped = true
	l.RichText = true
	l.Parent = parent
	return l
end

function A.icon(parent, x, y, glyph, size)
	return A.label(parent, x, y, (size or 30) + 16, (size or 30) + 10, glyph, size or 30)
end

function A.keycap(parent, x, y, text, w)
	local k = A.rect(parent, x, y, w or 40, 40, rgb(255, 255, 255), 10, "Key")
	UI.stroke(k, rgb(180, 186, 214), 2, 0)
	local lip = A.rect(k, (w or 40) / 2, 38, (w or 40) - 4, 6, rgb(206, 210, 230), 3)
	lip.ZIndex = 0
	A.label(k, (w or 40) / 2, 19, (w or 40) - 4, 30, text, 18, INK)
	return k
end

function A.pop(object, delay, from)
	local s = object:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	s.Scale = from or 0
	s.Parent = object
	task.delay(delay or 0, function()
		if s.Parent then
			tween(s, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end)
	return s
end

-- Una pulsacion: la tecla (o lo que sea) se hunde y vuelve.
function A.press(object)
	local s = object:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	s.Parent = object
	tween(s, 0.08, { Scale = 0.85 })
	task.delay(0.09, function()
		tween(s, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	end)
end

-- Espera mientras el dibujo siga en pantalla; false si ya no.
local function hold(alive, seconds)
	local t = os.clock() + seconds
	while os.clock() < t do
		if not alive() then
			return false
		end
		task.wait(0.05)
	end
	return alive()
end

local PASTEL = { rgb(255, 184, 208), rgb(255, 203, 164), rgb(255, 228, 140), rgb(158, 232, 196), rgb(160, 212, 255), rgb(204, 186, 255) }
local LINE = rgb(255, 96, 140)

local ART = {}

ART.hola = function(c, alive)
	local cap = A.icon(c, 300, 92, "🎓", 84)
	A.label(c, 300, 182, 560, 40, "ACADEMIA DEL EDITOR", 34, rgb(144, 118, 224))
	A.label(c, 300, 222, 560, 30, "Aprende a crear tus propios niveles", 18, INK_SOFT, UI.font.bold)
	for i = 1, 6 do
		local b = A.rect(c, 90 + (i - 1) * 84, 270, 60, 22, PASTEL[i], 8)
		A.pop(b, 0.2 + i * 0.08)
	end
	task.spawn(function()
		while alive() do
			tween(cap, 0.6, { Rotation = 10 }, Enum.EasingStyle.Sine)
			if not hold(alive, 0.6) then
				return
			end
			tween(cap, 0.6, { Rotation = -10 }, Enum.EasingStyle.Sine)
			if not hold(alive, 0.6) then
				return
			end
		end
	end)
end

ART.abrir = function(c, alive)
	-- La plaza: la rejilla de pastillas, y la del Editor que late.
	A.label(c, 150, 26, 260, 24, "En la plaza", 16, INK_SOFT, UI.font.bold)
	local icons = { "🛍️", "💎", "🏆", "📊", "🌍", "😊", "🛠️" }
	local editorTile
	for i, ic in ipairs(icons) do
		local col, row = (i - 1) % 2, (i - 1) // 2
		local t = A.rect(c, 110 + col * 74, 70 + row * 62, 62, 54, PASTEL[(i - 1) % 6 + 1], 14)
		A.label(t, 31, 27, 60, 40, ic, 26)
		A.pop(t, i * 0.05)
		if i == 7 then
			editorTile = t
		end
	end
	UI.stroke(editorTile, rgb(255, 96, 140), 3, 0)
	local hand = A.icon(c, 260, 270, "👆", 34)
	local window = A.rect(c, 440, 160, 250, 190, rgb(28, 31, 42), 14)
	window.Visible = false
	A.label(window, 125, 20, 240, 22, "Editor", 18, rgb(232, 236, 245))
	for i = 1, 4 do
		A.rect(window, 34 + (i - 1) * 60, 52, 50, 22, i == 1 and rgb(86, 180, 255) or rgb(56, 62, 80), 6)
	end
	for gx = 0, 5 do
		for gy = 0, 2 do
			A.rect(window, 40 + gx * 34, 100 + gy * 26, 30, 22, rgb(40, 44, 58), 4)
		end
	end
	task.spawn(function()
		while alive() do
			window.Visible = false
			hand.Position = UDim2.new(0, 260, 0, 270)
			tween(hand, 0.8, { Position = UDim2.new(0, 120, 0, 270) }, Enum.EasingStyle.Sine)
			if not hold(alive, 0.9) then
				return
			end
			A.press(editorTile)
			if not hold(alive, 0.3) then
				return
			end
			window.Visible = true
			A.pop(window, 0, 0.6)
			if not hold(alive, 2.4) then
				return
			end
		end
	end)
end

ART.modos = function(c, alive)
	local modes = { { "🧱", "Construir", "1" }, { "✋", "Editar", "2" }, { "🧽", "Borrar", "3" }, { "🎵", "Ritmo", "4" } }
	local tiles = {}
	for i, m in ipairs(modes) do
		local t = A.rect(c, 90 + (i - 1) * 140, 130, 124, 124, rgb(236, 238, 250), 20)
		UI.stroke(t, rgb(200, 204, 228), 2, 0)
		A.label(t, 62, 46, 100, 50, m[1], 40)
		A.label(t, 62, 92, 120, 24, m[2], 18)
		local key = A.keycap(t, 108, 16, m[3], 32)
		key.Size = UDim2.new(0, 32, 0, 32)
		tiles[i] = t
		A.pop(t, i * 0.08)
	end
	local caption = A.label(c, 300, 250, 560, 28, "", 18, INK_SOFT, UI.font.bold)
	local texts = { "Pone piezas nuevas", "Elige y cambia lo que ya está", "Quita piezas", "La canción y sus golpes" }
	task.spawn(function()
		local i = 0
		while alive() do
			i = i % 4 + 1
			for k, t in ipairs(tiles) do
				tween(t, 0.25, { BackgroundColor3 = k == i and PASTEL[k + 1] or rgb(236, 238, 250) })
			end
			A.press(tiles[i])
			caption.Text = texts[i]
			if not hold(alive, 1.3) then
				return
			end
		end
	end)
end

-- Una rejilla vista desde arriba (para construir y editar).
local function grid(c, cols, rows, cell, ox, oy)
	local g = A.rect(c, ox + cols * cell / 2, oy + rows * cell / 2, cols * cell, rows * cell, rgb(232, 236, 248), 8, "Grid")
	for x = 1, cols - 1 do
		A.rect(g, x * cell, rows * cell / 2, 1, rows * cell, rgb(214, 220, 238))
	end
	for y = 1, rows - 1 do
		A.rect(g, cols * cell / 2, y * cell, cols * cell, 1, rgb(214, 220, 238))
	end
	return g
end

ART.construir = function(c, alive)
	local cell = 40
	local g = grid(c, 12, 5, cell, 60, 30)
	local ghost = A.rect(g, cell / 2, cell / 2, cell - 4, cell - 4, rgb(255, 255, 255), 6, "Ghost")
	ghost.BackgroundTransparency = 0.5
	UI.stroke(ghost, LINE, 2, 0)
	local hand = A.icon(g, cell, cell, "👆", 28)
	local caption = A.label(c, 300, 262, 560, 26, "Toca para poner una pieza", 18, INK_SOFT, UI.font.bold)
	task.spawn(function()
		while alive() do
			for _, child in ipairs(g:GetChildren()) do
				if child.Name == "Placed" then
					child:Destroy()
				end
			end
			caption.Text = "Toca para poner una pieza"
			for i, spot in ipairs({ { 2, 2 }, { 4, 1 }, { 6, 3 } }) do
				local x, y = (spot[1] - 0.5) * cell, (spot[2] - 0.5) * cell
				tween(ghost, 0.35, { Position = UDim2.new(0, x, 0, y) })
				tween(hand, 0.35, { Position = UDim2.new(0, x + 12, 0, y + 16) })
				if not hold(alive, 0.45) then
					return
				end
				local b = A.rect(g, x, y, cell - 4, cell - 4, PASTEL[i], 6, "Placed")
				A.pop(b)
			end
			if not hold(alive, 0.5) then
				return
			end
			caption.Text = "Mantén y arrastra: ¡una fila de una pasada!"
			for k = 1, 8 do
				local x, y = (k + 1.5) * cell, 4.5 * cell
				tween(ghost, 0.1, { Position = UDim2.new(0, x, 0, y) })
				tween(hand, 0.1, { Position = UDim2.new(0, x + 12, 0, y + 16) })
				if not hold(alive, 0.12) then
					return
				end
				local b = A.rect(g, x, y, cell - 4, cell - 4, PASTEL[5], 6, "Placed")
				A.pop(b)
			end
			if not hold(alive, 1.6) then
				return
			end
		end
	end)
end

ART.capa = function(c, alive)
	-- De lado: el suelo, dos bloques y la linea de la capa que salta.
	A.rect(c, 300, 250, 520, 14, rgb(170, 200, 150), 4)
	A.rect(c, 220, 213, 60, 60, PASTEL[5], 8)
	A.rect(c, 220, 153, 60, 60, PASTEL[6], 8)
	A.rect(c, 360, 213, 60, 60, PASTEL[4], 8)
	local layer = A.rect(c, 300, 240, 520, 3, LINE, 0, "Layer")
	local tag = A.label(c, 520, 228, 120, 20, "capa", 16, LINE)
	local key = A.keycap(c, 470, 70, "C")
	local k1 = A.keycap(c, 520, 70, "[")
	local k2 = A.keycap(c, 570, 70, "]")
	local hand = A.icon(c, 300, 60, "🖱️", 26)
	local caption = A.label(c, 210, 40, 380, 40, "Apunta a la cara de algo y pulsa C", 17, INK_SOFT, UI.font.bold)
	task.spawn(function()
		while alive() do
			layer.Position = UDim2.new(0, 300, 0, 240)
			tag.Position = UDim2.new(0, 520, 0, 228)
			caption.Text = "Apunta a la cara de algo y pulsa C"
			tween(hand, 0.5, { Position = UDim2.new(0, 220, 0, 112) })
			if not hold(alive, 0.7) then
				return
			end
			A.press(key)
			tween(layer, 0.35, { Position = UDim2.new(0, 300, 0, 122) }, Enum.EasingStyle.Back)
			tween(tag, 0.35, { Position = UDim2.new(0, 520, 0, 110) }, Enum.EasingStyle.Back)
			local b = A.rect(c, 360, 93, 60, 60, PASTEL[1], 8, "New")
			A.pop(b, 0.3)
			if not hold(alive, 1.4) then
				return
			end
			caption.Text = "[ baja la capa · ] la sube"
			A.press(k1)
			tween(layer, 0.3, { Position = UDim2.new(0, 300, 0, 182) })
			tween(tag, 0.3, { Position = UDim2.new(0, 520, 0, 170) })
			if not hold(alive, 0.8) then
				return
			end
			A.press(k2)
			tween(layer, 0.3, { Position = UDim2.new(0, 300, 0, 122) })
			tween(tag, 0.3, { Position = UDim2.new(0, 520, 0, 110) })
			if not hold(alive, 1.2) then
				return
			end
			b:Destroy()
		end
	end)
end

ART.suelo = function(c, alive)
	local kinds = {
		{ "Suelo", "se pisa ✓", rgb(130, 210, 150), 110 },
		{ "Sólido", "¡choca! ✗", rgb(255, 120, 130), 300 },
		{ "Decoración", "se atraviesa", rgb(196, 200, 220), 490 },
	}
	for i, k in ipairs(kinds) do
		local b = A.rect(c, k[4], 150, 150, 90, k[3], 14)
		A.label(b, 75, 34, 140, 28, k[1], 22, rgb(255, 255, 255))
		A.label(b, 75, 64, 140, 22, k[2], 16, rgb(255, 255, 255))
		A.pop(b, i * 0.12)
	end
	A.label(c, 300, 40, 560, 30, "En Transformar marcas qué es cada pieza", 18, INK_SOFT, UI.font.bold)
	local head = A.rect(c, 40, 250, 18, 18, LINE, 4, "Head")
	local trail = A.rect(c, 40, 250, 0, 10, LINE, 3, "Trail")
	trail.AnchorPoint = Vector2.new(0, 0.5)
	local boom = A.icon(c, 225, 248, "💥", 34)
	boom.Visible = false
	task.spawn(function()
		while alive() do
			boom.Visible = false
			head.Position = UDim2.new(0, 40, 0, 250)
			trail.Size = UDim2.new(0, 0, 0, 10)
			tween(head, 1.2, { Position = UDim2.new(0, 222, 0, 250) }, Enum.EasingStyle.Linear)
			tween(trail, 1.2, { Size = UDim2.new(0, 182, 0, 10) }, Enum.EasingStyle.Linear)
			if not hold(alive, 1.25) then
				return
			end
			boom.Visible = true
			A.pop(boom, 0, 0.3)
			if not hold(alive, 1.6) then
				return
			end
		end
	end)
end

ART.marcadores = function(c, alive)
	-- Un camino en L con INICIO y META, y la linea que lo recorre.
	A.rect(c, 210, 220, 300, 44, rgb(232, 236, 248), 8)
	A.rect(c, 360, 150, 44, 184, rgb(232, 236, 248), 8)
	A.rect(c, 470, 80, 260, 44, rgb(232, 236, 248), 8)
	local start = A.rect(c, 80, 220, 54, 54, rgb(130, 210, 150), 10)
	A.label(start, 27, 27, 50, 40, "▶", 26, rgb(255, 255, 255))
	A.label(c, 80, 268, 100, 22, "INICIO", 16, rgb(60, 150, 90))
	local finish = A.rect(c, 560, 80, 54, 54, rgb(255, 255, 255), 10)
	UI.stroke(finish, INK, 2, 0)
	A.label(finish, 27, 27, 50, 40, "🏁", 28)
	A.label(c, 560, 128, 100, 22, "META", 16, INK)
	local head = A.rect(c, 80, 220, 16, 16, LINE, 4, "Head")
	local caption = A.label(c, 200, 40, 360, 40, "", 18, INK_SOFT, UI.font.bold)
	task.spawn(function()
		while alive() do
			caption.Text = "Sale del INICIO, hacia su flecha…"
			head.Position = UDim2.new(0, 80, 0, 220)
			tween(head, 0.9, { Position = UDim2.new(0, 360, 0, 220) }, Enum.EasingStyle.Linear)
			if not hold(alive, 0.95) then
				return
			end
			tween(head, 0.6, { Position = UDim2.new(0, 360, 0, 80) }, Enum.EasingStyle.Linear)
			if not hold(alive, 0.65) then
				return
			end
			tween(head, 0.7, { Position = UDim2.new(0, 560, 0, 80) }, Enum.EasingStyle.Linear)
			if not hold(alive, 0.75) then
				return
			end
			caption.Text = "¡Pisa la META y gana! 🎉"
			A.pop(finish, 0, 1.4)
			if not hold(alive, 1.5) then
				return
			end
		end
	end)
end

ART.linea = function(c, alive)
	local cell = 30
	-- El suelo: un camino en zigzag con un hueco al final.
	local path = { { 1, 7 }, { 2, 7 }, { 3, 7 }, { 4, 7 }, { 5, 7 }, { 5, 6 }, { 5, 5 }, { 5, 4 }, { 6, 4 }, { 7, 4 }, { 8, 4 }, { 9, 4 }, { 9, 3 }, { 9, 2 } }
	for _, p in ipairs(path) do
		A.rect(c, 40 + p[1] * cell, p[2] * cell + 20, cell, cell, rgb(232, 236, 248), 2)
	end
	local tap = A.icon(c, 470, 150, "👆", 40)
	tap.Visible = false
	local caption = A.label(c, 460, 60, 260, 70, "", 17, INK_SOFT, UI.font.bold)
	local function at(p)
		return UDim2.new(0, 40 + p[1] * cell, 0, p[2] * cell + 20)
	end
	task.spawn(function()
		while alive() do
			for _, child in ipairs(c:GetChildren()) do
				if child.Name == "Dot" then
					child:Destroy()
				end
			end
			caption.Text = "Avanza sola…"
			local head = A.rect(c, 0, 0, 20, 20, LINE, 4, "Dot")
			head.Position = at(path[1])
			for i = 2, #path do
				local turn = i == 6 or i == 9 or i == 13
				if turn then
					caption.Text = "¡Toque! Gira 90°"
					tap.Visible = true
					A.pop(tap, 0, 0.5)
				end
				local d = A.rect(c, 0, 0, 12, 12, LINE, 3, "Dot")
				d.Position = head.Position
				tween(head, 0.16, { Position = at(path[i]) }, Enum.EasingStyle.Linear)
				if not hold(alive, 0.17) then
					return
				end
				if turn then
					tap.Visible = false
				end
			end
			caption.Text = "Sin suelo… ¡cae!"
			tween(head, 0.5, { Position = UDim2.new(0, 40 + 9 * cell, 0, 0), Size = UDim2.new(0, 4, 0, 4), BackgroundTransparency = 1 })
			if not hold(alive, 1.4) then
				return
			end
		end
	end)
end

ART.giro = function(c, alive)
	-- Arriba, el giro de toque (una caja); abajo, el de momento (tiempo).
	A.rect(c, 300, 100, 520, 30, rgb(232, 236, 248), 6)
	A.rect(c, 400, 60, 30, 110, rgb(232, 236, 248), 6)
	local box = A.rect(c, 400, 100, 70, 70, rgb(255, 184, 208), 10)
	box.BackgroundTransparency = 0.45
	UI.stroke(box, LINE, 2, 0)
	A.label(box, 35, 35, 60, 40, "↰", 32, LINE)
	A.label(c, 400, 150, 220, 22, "Giro de toque", 16, LINE)
	local head = A.rect(c, 60, 100, 16, 16, LINE, 4, "Head")
	-- La linea de tiempo con su tramo.
	local bar = A.rect(c, 300, 240, 500, 16, rgb(226, 230, 246), 8)
	local seg = A.rect(bar, 300, 8, 90, 16, rgb(204, 186, 255), 8)
	A.label(c, 300, 272, 400, 22, "Giro de momento: toca en su tramo de la canción", 15, INK_SOFT, UI.font.bold)
	local cursor = A.rect(bar, 0, 8, 4, 30, INK, 2)
	task.spawn(function()
		while alive() do
			head.Position = UDim2.new(0, 60, 0, 100)
			cursor.Position = UDim2.new(0, 0, 0, 8)
			tween(cursor, 2.6, { Position = UDim2.new(0, 500, 0, 8) }, Enum.EasingStyle.Linear)
			tween(head, 1.1, { Position = UDim2.new(0, 400, 0, 100) }, Enum.EasingStyle.Linear)
			if not hold(alive, 1.15) then
				return
			end
			A.press(box)
			tween(head, 0.4, { Position = UDim2.new(0, 400, 0, 12) }, Enum.EasingStyle.Linear)
			if not hold(alive, 0.6) then
				return
			end
			A.press(seg)
			if not hold(alive, 1.2) then
				return
			end
		end
	end)
end

ART.velocidad = function(c, alive)
	-- Velocidad: el punto va despacio y, tras el rayo, rapido.
	A.rect(c, 300, 90, 520, 26, rgb(232, 236, 248), 6)
	local bolt = A.rect(c, 260, 90, 34, 34, rgb(255, 228, 140), 8)
	A.label(bolt, 17, 17, 30, 30, "⚡", 22)
	A.label(c, 120, 50, 200, 22, "Velocidad", 18, rgb(200, 150, 30))
	local dot = A.rect(c, 50, 90, 16, 16, LINE, 4, "Dot")
	-- Impulso: de lado, el punto salta.
	A.rect(c, 300, 250, 520, 14, rgb(170, 200, 150), 4)
	local pad = A.rect(c, 230, 238, 50, 12, rgb(160, 212, 255), 4)
	A.label(c, 230, 216, 120, 20, "🚀 Impulso", 15, rgb(60, 120, 200))
	local jumper = A.rect(c, 60, 234, 16, 16, LINE, 4, "Jumper")
	task.spawn(function()
		while alive() do
			dot.Position = UDim2.new(0, 50, 0, 90)
			jumper.Position = UDim2.new(0, 60, 0, 234)
			tween(dot, 1.3, { Position = UDim2.new(0, 260, 0, 90) }, Enum.EasingStyle.Linear)
			tween(jumper, 0.8, { Position = UDim2.new(0, 230, 0, 234) }, Enum.EasingStyle.Linear)
			if not hold(alive, 0.82) then
				return
			end
			A.press(pad)
			tween(jumper, 0.35, { Position = UDim2.new(0, 330, 0, 140) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			if not hold(alive, 0.36) then
				return
			end
			tween(jumper, 0.4, { Position = UDim2.new(0, 430, 0, 234) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			if not hold(alive, 0.15) then
				return
			end
			A.press(bolt)
			tween(dot, 0.35, { Position = UDim2.new(0, 550, 0, 90) }, Enum.EasingStyle.Linear)
			if not hold(alive, 1.2) then
				return
			end
		end
	end)
end

ART.coleccionables = function(c, alive)
	local items = {
		{ "💎", "Diamantes", 110 }, { "👑", "Coronas", 300 }, { "❤️", "Checkpoint", 490 },
	}
	local icons = {}
	for i, it in ipairs(items) do
		local holder = A.rect(c, it[3], 120, 150, 150, PASTEL[i + 3], 24)
		icons[i] = A.label(holder, 75, 64, 120, 80, it[1], 60)
		A.label(holder, 75, 128, 140, 26, it[2], 18, INK)
		A.pop(holder, i * 0.12)
	end
	A.label(c, 300, 250, 560, 40, "Al morir: <b>Continuar</b> desde el último checkpoint", 18, INK_SOFT, UI.font.bold)
	task.spawn(function()
		local t = 0
		while alive() do
			t += 0.05
			for i, ic in ipairs(icons) do
				ic.Position = UDim2.new(0, 75, 0, 64 + math.sin(t * 4 + i) * 6)
				ic.Rotation = math.sin(t * 3 + i) * 8
			end
			task.wait(0.05)
		end
	end)
end

ART.editar = function(c, alive)
	local g = grid(c, 12, 5, 40, 60, 30)
	local piece = A.rect(g, 140, 100, 76, 76, PASTEL[2], 10, "Piece")
	local ring = Instance.new("UIStroke")
	ring.Color = rgb(86, 180, 255)
	ring.Thickness = 4
	ring.Transparency = 1
	ring.Parent = piece
	local arrow = A.label(piece, 110, 38, 40, 40, "➡️", 30)
	arrow.Visible = false
	local hand = A.icon(g, 300, 160, "👆", 30)
	local caption = A.label(c, 300, 262, 560, 26, "", 18, INK_SOFT, UI.font.bold)
	task.spawn(function()
		while alive() do
			piece.Position = UDim2.new(0, 140, 0, 100)
			ring.Transparency = 1
			arrow.Visible = false
			caption.Text = "Toca una pieza para elegirla"
			tween(hand, 0.5, { Position = UDim2.new(0, 150, 0, 116) })
			if not hold(alive, 0.6) then
				return
			end
			A.press(piece)
			tween(ring, 0.2, { Transparency = 0 })
			arrow.Visible = true
			if not hold(alive, 0.6) then
				return
			end
			caption.Text = "Arrastra la flecha para moverla"
			tween(hand, 0.2, { Position = UDim2.new(0, 260, 0, 116) })
			if not hold(alive, 0.25) then
				return
			end
			tween(piece, 0.9, { Position = UDim2.new(0, 340, 0, 100) }, Enum.EasingStyle.Quad)
			tween(hand, 0.9, { Position = UDim2.new(0, 460, 0, 116) }, Enum.EasingStyle.Quad)
			if not hold(alive, 1.6) then
				return
			end
		end
	end)
end

ART.transformar = function(c, alive)
	local panel = A.rect(c, 200, 150, 300, 250, rgb(28, 31, 42), 16)
	A.label(panel, 150, 22, 280, 24, "Transformar", 18, rgb(232, 236, 245))
	local fields = {}
	for i, f in ipairs({ { "Posición X", "12" }, { "Giro", "0°" }, { "Tamaño", "4" } }) do
		A.label(panel, 80, 30 + i * 40, 140, 24, f[1], 15, rgb(176, 184, 203), UI.font.bold)
		local box = A.rect(panel, 220, 30 + i * 40, 100, 28, rgb(40, 44, 58), 8)
		fields[i] = A.label(box, 50, 14, 96, 24, f[2], 16, rgb(232, 236, 245))
	end
	local suelo = A.label(panel, 150, 200, 260, 24, "☑ Suelo    ☐ Sólido", 16, rgb(108, 226, 158), UI.font.bold)
	local block = A.rect(c, 470, 150, 70, 70, PASTEL[5], 10)
	local keys = A.keycap(c, 470, 262, "R")
	task.spawn(function()
		while alive() do
			fields[1].Text, fields[2].Text, fields[3].Text = "12", "0°", "4"
			block.Rotation = 0
			block.Size = UDim2.new(0, 70, 0, 70)
			block.Position = UDim2.new(0, 470, 0, 150)
			if not hold(alive, 0.6) then
				return
			end
			fields[1].Text = "18"
			tween(block, 0.4, { Position = UDim2.new(0, 520, 0, 150) })
			if not hold(alive, 0.8) then
				return
			end
			A.press(keys)
			fields[2].Text = "90°"
			tween(block, 0.4, { Rotation = 90 })
			if not hold(alive, 0.8) then
				return
			end
			fields[3].Text = "6"
			tween(block, 0.4, { Size = UDim2.new(0, 100, 0, 100) }, Enum.EasingStyle.Back)
			UI.pop(suelo, 1.2)
			if not hold(alive, 1.6) then
				return
			end
		end
	end)
end

ART.organizar = function(c, alive)
	local caption = A.label(c, 300, 40, 560, 28, "", 18, INK_SOFT, UI.font.bold)
	local base = A.rect(c, 90, 140, 60, 60, PASTEL[4], 10)
	local mirrorLine = A.rect(c, 300, 230, 3, 90, LINE, 0)
	mirrorLine.Visible = false
	task.spawn(function()
		while alive() do
			for _, child in ipairs(c:GetChildren()) do
				if child.Name == "Copy" then
					child:Destroy()
				end
			end
			mirrorLine.Visible = false
			caption.Text = "Repetir en fila ×5"
			A.press(base)
			for i = 1, 5 do
				local b = A.rect(c, 90 + i * 80, 140, 60, 60, PASTEL[(i % 6) + 1], 10, "Copy")
				A.pop(b)
				if not hold(alive, 0.18) then
					return
				end
			end
			if not hold(alive, 0.8) then
				return
			end
			caption.Text = "Espejo: la otra mitad, igual"
			mirrorLine.Visible = true
			local left = A.rect(c, 230, 230, 80, 40, PASTEL[6], 8, "Copy")
			left.Rotation = -15
			if not hold(alive, 0.4) then
				return
			end
			local right = A.rect(c, 370, 230, 80, 40, PASTEL[6], 8, "Copy")
			right.Rotation = 15
			A.pop(right)
			if not hold(alive, 1.8) then
				return
			end
		end
	end)
end

ART.ritmo = function(c, alive)
	-- La onda de la cancion, el cabezal y los golpes que se marcan.
	local wave = Instance.new("Frame")
	wave.BackgroundTransparency = 1
	wave.Size = UDim2.new(0, 560, 0, 120)
	wave.Position = UDim2.new(0, 20, 0, 40)
	wave.Parent = c
	for i = 0, 55 do
		local h = 16 + math.abs(math.sin(i * 0.55) * math.cos(i * 0.21)) * 90
		local bar = A.rect(wave, 5 + i * 10, 60, 6, h, rgb(204, 186, 255), 3)
		bar.Name = "W"
	end
	local head = A.rect(wave, 0, 60, 3, 130, LINE, 0)
	local bpm = A.label(c, 120, 215, 200, 40, "120 BPM", 28, rgb(144, 118, 224))
	local dotBeat = A.rect(c, 230, 215, 22, 22, rgb(158, 232, 196), 11)
	local key = A.keycap(c, 470, 215, "M")
	A.label(c, 300, 270, 560, 26, "Marca los golpes con M (o clic) mientras suena", 16, INK_SOFT, UI.font.bold)
	task.spawn(function()
		while alive() do
			for _, child in ipairs(wave:GetChildren()) do
				if child.Name == "Beat" then
					child:Destroy()
				end
			end
			head.Position = UDim2.new(0, 0, 0, 60)
			for beat = 1, 8 do
				tween(head, 0.5, { Position = UDim2.new(0, beat * 70, 0, 60) }, Enum.EasingStyle.Linear)
				if not hold(alive, 0.5) then
					return
				end
				A.press(key)
				A.press(dotBeat)
				UI.pop(bpm, 1.08)
				local mark = A.rect(wave, beat * 70, 118, 10, 24, rgb(90, 200, 130), 3, "Beat")
				A.pop(mark)
			end
			if not hold(alive, 0.8) then
				return
			end
		end
	end)
end

ART.timeline = function(c, alive)
	local bar = A.rect(c, 300, 150, 540, 40, rgb(28, 31, 42), 12)
	for i = 1, 9 do
		A.rect(bar, i * 54, 20, 4, 30, rgb(90, 200, 130), 2)
	end
	local colors = { rgb(255, 120, 150), rgb(255, 184, 90), rgb(120, 190, 255) }
	for i, x in ipairs({ 80, 190, 300, 410 }) do
		A.rect(bar, x, 34, 14, 8, colors[(i - 1) % 3 + 1], 3)
	end
	local cursor = A.rect(bar, 0, 20, 4, 54, rgb(255, 255, 255), 2)
	A.label(c, 120, 80, 200, 26, "▶  Espacio", 18, INK)
	local k1 = A.keycap(c, 400, 80, ",")
	local k2 = A.keycap(c, 450, 80, ".")
	A.label(c, 300, 224, 560, 26, "Verde: tus golpes · De color: los giros de tu prueba", 16, INK_SOFT, UI.font.bold)
	task.spawn(function()
		while alive() do
			cursor.Position = UDim2.new(0, 0, 0, 20)
			tween(cursor, 2.4, { Position = UDim2.new(0, 540, 0, 20) }, Enum.EasingStyle.Linear)
			if not hold(alive, 2.6) then
				return
			end
			for i = 9, 6, -1 do
				A.press(k1)
				tween(cursor, 0.15, { Position = UDim2.new(0, i * 54, 0, 20) })
				if not hold(alive, 0.4) then
					return
				end
			end
			A.press(k2)
			tween(cursor, 0.15, { Position = UDim2.new(0, 7 * 54, 0, 20) })
			if not hold(alive, 0.8) then
				return
			end
		end
	end)
end

ART.animar = function(c, alive)
	local block = A.rect(c, 170, 160, 80, 80, PASTEL[1], 12)
	local beat = A.rect(c, 170, 250, 200, 10, rgb(226, 230, 246), 5)
	local mark = A.rect(beat, 100, 5, 6, 24, rgb(90, 200, 130), 2)
	local chips = { "aparecer", "caer", "subir", "girar", "latir", "moverse", "color" }
	local labels = {}
	for i, ch in ipairs(chips) do
		local col, row = (i - 1) % 2, (i - 1) // 2
		local chip = A.rect(c, 400 + col * 120, 70 + row * 46, 110, 36, rgb(236, 238, 250), 18)
		labels[i] = chip
		A.label(chip, 55, 18, 104, 30, ch, 16, INK)
	end
	task.spawn(function()
		local i = 0
		while alive() do
			i = i % #chips + 1
			for k, chip in ipairs(labels) do
				chip.BackgroundColor3 = k == i and PASTEL[(k % 6) + 1] or rgb(236, 238, 250)
			end
			A.press(mark)
			local name = chips[i]
			block.Position = UDim2.new(0, 170, 0, 160)
			block.Rotation = 0
			block.BackgroundTransparency = 0
			block.BackgroundColor3 = PASTEL[1]
			if name == "aparecer" then
				A.pop(block)
			elseif name == "caer" then
				block.Position = UDim2.new(0, 170, 0, 40)
				tween(block, 0.5, { Position = UDim2.new(0, 170, 0, 160) }, Enum.EasingStyle.Bounce)
			elseif name == "subir" then
				tween(block, 0.5, { Position = UDim2.new(0, 170, 0, 90) }, Enum.EasingStyle.Back)
			elseif name == "girar" then
				tween(block, 0.6, { Rotation = 180 })
			elseif name == "latir" then
				A.pop(block, 0, 1.4)
			elseif name == "moverse" then
				tween(block, 0.5, { Position = UDim2.new(0, 250, 0, 160) }, Enum.EasingStyle.Back)
			else
				tween(block, 0.5, { BackgroundColor3 = PASTEL[5] })
			end
			if not hold(alive, 1.2) then
				return
			end
		end
	end)
end

ART.grupos = function(c, alive)
	local blocks = {}
	for i = 1, 6 do
		local inGroup = i % 2 == 1
		local b = A.rect(c, 70 + (i - 1) * 76, 120, 60, 60, inGroup and PASTEL[5] or rgb(226, 230, 246), 10)
		if inGroup then
			A.label(b, 48, 12, 22, 22, "1", 14, INK)
			table.insert(blocks, b)
		end
	end
	local trig = A.rect(c, 520, 220, 110, 60, rgb(255, 228, 140), 14)
	A.label(trig, 55, 20, 100, 30, "⚡ Trigger", 16, INK)
	A.label(trig, 55, 44, 100, 20, "Grupo 1", 13, INK_SOFT, UI.font.bold)
	local head = A.rect(c, 40, 220, 16, 16, LINE, 4)
	A.label(c, 250, 270, 420, 26, "Un trigger anima todo su grupo a la vez", 16, INK_SOFT, UI.font.bold)
	task.spawn(function()
		while alive() do
			head.Position = UDim2.new(0, 40, 0, 220)
			tween(head, 1.4, { Position = UDim2.new(0, 520, 0, 220) }, Enum.EasingStyle.Linear)
			if not hold(alive, 1.45) then
				return
			end
			A.press(trig)
			for _, b in ipairs(blocks) do
				tween(b, 0.3, { Position = b.Position - UDim2.new(0, 0, 0, 40), Rotation = 20 }, Enum.EasingStyle.Back)
			end
			if not hold(alive, 1) then
				return
			end
			for _, b in ipairs(blocks) do
				tween(b, 0.3, { Position = b.Position + UDim2.new(0, 0, 0, 40), Rotation = 0 })
			end
			if not hold(alive, 0.6) then
				return
			end
		end
	end)
end

ART.camara = function(c, alive)
	local sky = A.rect(c, 300, 140, 540, 220, rgb(160, 212, 255), 16)
	local skyGrad = Instance.new("UIGradient")
	skyGrad.Rotation = 90
	skyGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), rgb(200, 200, 220))
	skyGrad.Parent = sky
	A.rect(sky, 270, 190, 540, 60, rgb(170, 220, 160), 0)
	A.rect(sky, 150, 165, 120, 50, rgb(130, 200, 140), 30)
	local frame = A.rect(sky, 270, 110, 200, 130, rgb(255, 255, 255), 10)
	frame.BackgroundTransparency = 1
	UI.stroke(frame, rgb(255, 255, 255), 3, 0)
	A.label(sky, 60, 24, 100, 24, "🎥", 24)
	local caption = A.label(c, 300, 272, 560, 26, "", 16, INK_SOFT, UI.font.bold)
	task.spawn(function()
		local skies = { rgb(160, 212, 255), rgb(255, 184, 150), rgb(120, 100, 200) }
		local i = 0
		while alive() do
			i = i % 3 + 1
			caption.Text = "Zoom…"
			tween(frame, 0.6, { Size = UDim2.new(0, 120, 0, 80) })
			if not hold(alive, 0.9) then
				return
			end
			caption.Text = "…temblor…"
			for _ = 1, 8 do
				frame.Position = UDim2.new(0, 270 + math.random(-6, 6), 0, 110 + math.random(-4, 4))
				if not hold(alive, 0.05) then
					return
				end
			end
			frame.Position = UDim2.new(0, 270, 0, 110)
			tween(frame, 0.5, { Size = UDim2.new(0, 200, 0, 130) })
			caption.Text = "…y el cielo cambia de color"
			tween(sky, 0.8, { BackgroundColor3 = skies[i] })
			if not hold(alive, 1.4) then
				return
			end
		end
	end)
end

ART.probar = function(c, alive)
	local key = A.keycap(c, 70, 50, "P")
	local key2 = A.keycap(c, 150, 50, "⇧+P", 70)
	A.label(c, 380, 50, 340, 30, "Probar aquí, sin salir del editor", 17, INK_SOFT, UI.font.bold)
	-- Un nivel corto con un hueco y un checkpoint.
	A.rect(c, 170, 200, 260, 26, rgb(232, 236, 248), 6)
	A.rect(c, 440, 200, 200, 26, rgb(232, 236, 248), 6)
	local cp = A.label(c, 200, 172, 40, 30, "❤️", 22)
	local cross = A.label(c, 318, 200, 40, 40, "✕", 30, rgb(230, 70, 90))
	cross.Visible = false
	local head = A.rect(c, 50, 200, 16, 16, LINE, 4)
	task.spawn(function()
		while alive() do
			cross.Visible = false
			A.press(key)
			head.Position = UDim2.new(0, 50, 0, 200)
			head.BackgroundTransparency = 0
			tween(head, 1.1, { Position = UDim2.new(0, 312, 0, 200) }, Enum.EasingStyle.Linear)
			if not hold(alive, 1.15) then
				return
			end
			tween(head, 0.4, { Position = UDim2.new(0, 330, 0, 270), BackgroundTransparency = 1 })
			cross.Visible = true
			A.pop(cross, 0, 0.3)
			if not hold(alive, 1) then
				return
			end
			A.press(key2)
			A.pop(cp, 0, 1.4)
			head.Position = UDim2.new(0, 200, 0, 200)
			head.BackgroundTransparency = 0
			tween(head, 0.5, { Position = UDim2.new(0, 300, 0, 200) }, Enum.EasingStyle.Linear)
			if not hold(alive, 0.5) then
				return
			end
			-- Esta vez se toca a tiempo y salta el hueco.
			tween(head, 0.35, { Position = UDim2.new(0, 360, 0, 160) })
			if not hold(alive, 0.35) then
				return
			end
			tween(head, 0.6, { Position = UDim2.new(0, 520, 0, 200) })
			if not hold(alive, 1.4) then
				return
			end
		end
	end)
end

ART.revisar = function(c, alive)
	local panel = A.rect(c, 230, 150, 380, 260, rgb(28, 31, 42), 16)
	A.label(panel, 190, 24, 340, 26, "Revisar", 20, rgb(232, 236, 245))
	local rows = {
		{ "✓ Hay INICIO", rgb(108, 226, 158) },
		{ "✓ Hay META", rgb(108, 226, 158) },
		{ "✗ Un giro en el aire  ›", rgb(255, 108, 120) },
		{ "✓ 1240 de 6000 partes", rgb(108, 226, 158) },
	}
	local bad
	for i, r in ipairs(rows) do
		local row = A.rect(panel, 190, 30 + i * 48, 340, 38, rgb(40, 44, 58), 10)
		A.label(row, 170, 19, 320, 30, r[1], 17, r[2], UI.font.bold)
		A.pop(row, i * 0.15)
		if i == 3 then
			bad = row
		end
	end
	local hand = A.icon(c, 560, 260, "👆", 32)
	local spotIcon = A.label(c, 520, 120, 100, 80, "📍", 50)
	spotIcon.Visible = false
	task.spawn(function()
		while alive() do
			spotIcon.Visible = false
			hand.Position = UDim2.new(0, 560, 0, 260)
			if not hold(alive, 0.8) then
				return
			end
			tween(hand, 0.5, { Position = UDim2.new(0, 360, 0, 196) })
			if not hold(alive, 0.6) then
				return
			end
			A.press(bad)
			spotIcon.Visible = true
			A.pop(spotIcon, 0, 0.3)
			if not hold(alive, 1.8) then
				return
			end
		end
	end)
end

ART.guardar = function(c, alive)
	local key = A.keycap(c, 90, 60, "Ctrl+S", 90)
	local stack = {}
	for i = 1, 3 do
		local card = A.rect(c, 110 + i * 8, 170 - i * 8, 140, 90, rgb(255, 255, 255), 12)
		UI.stroke(card, rgb(200, 204, 228), 2, 0)
		A.label(card, 70, 45, 130, 40, "v" .. (4 - i), 22, INK_SOFT)
		stack[i] = card
	end
	A.label(c, 130, 250, 220, 24, "Copias: versiones de antes", 15, INK_SOFT, UI.font.bold)
	local badge = A.rect(c, 420, 110, 230, 60, rgb(158, 232, 196), 30)
	A.label(badge, 115, 30, 220, 40, "✓ Verificado", 24, rgb(18, 90, 60))
	local code = A.rect(c, 420, 210, 230, 60, rgb(255, 228, 140), 16)
	A.label(code, 115, 18, 220, 20, "Código para compartir", 13, rgb(106, 72, 6), UI.font.bold)
	A.label(code, 115, 40, 220, 24, "MXL-7Q4K", 22, rgb(106, 72, 6))
	task.spawn(function()
		while alive() do
			A.press(key)
			A.pop(stack[3], 0, 1.2)
			if not hold(alive, 0.8) then
				return
			end
			A.pop(badge, 0, 0.5)
			if not hold(alive, 0.8) then
				return
			end
			A.pop(code, 0, 0.5)
			if not hold(alive, 1.8) then
				return
			end
		end
	end)
end

ART.atajos = function(c, alive)
	local keys = {
		{ "W", 40 }, { "A", 40 }, { "S", 40 }, { "D", 40 }, { "Q", 40 }, { "E", 40 },
		{ "F", 40 }, { "G", 40 }, { "V", 40 }, { "H", 40 }, { "L", 40 }, { "P", 40 },
		{ "Ctrl+Z", 84 }, { "Ctrl+D", 84 }, { "Ctrl+K", 84 }, { "Supr", 70 }, { "Espacio", 120 },
	}
	local caps = {}
	local x, y = 60, 70
	for i, k in ipairs(keys) do
		if x + k[2] > 560 then
			x, y = 60, y + 62
		end
		caps[i] = A.keycap(c, x + k[2] / 2, y, k[1], k[2])
		A.pop(caps[i], i * 0.03)
		x += k[2] + 14
	end
	local caption = A.label(c, 300, 272, 560, 26, "", 16, INK_SOFT, UI.font.bold)
	local what = {
		W = "mover la cámara", A = "mover la cámara", S = "mover la cámara", D = "mover la cámara",
		Q = "girar 45°", E = "girar 45°", F = "encuadrar lo elegido", G = "ver todo el nivel",
		V = "ver lo que verá el jugador", H = "plegar el panel", L = "la cámara sigue a la línea",
		P = "probar aquí", ["Ctrl+Z"] = "deshacer", ["Ctrl+D"] = "duplicar", ["Ctrl+K"] = "buscar una acción", Supr = "borrar", Espacio = "reproducir",
	}
	task.spawn(function()
		while alive() do
			local i = math.random(1, #keys)
			A.press(caps[i])
			caption.Text = keys[i][1] .. ": " .. what[keys[i][1]]
			if not hold(alive, 0.9) then
				return
			end
		end
	end)
end

--[[
	(13/11/2026) Los dibujos de "El taller pro": un panel del taller (carbón y
	latón, como el editor de verdad) con lo que se aprende en cada paso.
]]
local TALLER, TALLER_SOFT, LATON, CREMA = rgb(33, 29, 27), rgb(48, 42, 38), rgb(217, 164, 65), rgb(242, 234, 216)
local function tallerPanel(c, x, y, w, h)
	local p = A.rect(c, x, y, w, h, TALLER, 14)
	UI.stroke(p, LATON, 1.5, 0.4)
	return p
end

ART.buscar = function(c, alive)
	local key = A.keycap(c, 80, 60, "Ctrl+K", 90)
	local p = tallerPanel(c, 340, 160, 380, 230)
	A.label(p, 190, 22, 340, 18, "BUSCAR UNA ACCIÓN", 12, LATON, UI.font.bold)
	local box = A.rect(p, 190, 58, 350, 34, rgb(18, 16, 15), 8)
	local typed = A.label(box, 175, 17, 330, 26, "", 16, CREMA, UI.font.bold)
	typed.TextXAlignment = Enum.TextXAlignment.Left
	local rows = {}
	for i, t in ipairs({ "Duplicar", "Duplicar fila", "Pegar estado" }) do
		local r = A.rect(p, 190, 98 + i * 36, 350, 30, TALLER_SOFT, 8)
		local l = A.label(r, 175, 15, 330, 24, t, 15, CREMA, UI.font.bold)
		l.TextXAlignment = Enum.TextXAlignment.Left
		rows[i] = { r = r, l = l }
	end
	task.spawn(function()
		while alive() do
			A.press(key)
			for _, row in ipairs(rows) do
				row.r.BackgroundColor3 = TALLER_SOFT
				row.l.TextColor3 = CREMA
			end
			for k = 1, 4 do
				typed.Text = "  " .. string.sub("dupl", 1, k)
				if not hold(alive, 0.25) then
					return
				end
			end
			rows[1].r.BackgroundColor3 = LATON
			rows[1].l.TextColor3 = rgb(36, 24, 10)
			A.pop(rows[1].r, 0, 0.85)
			if not hold(alive, 1.6) then
				return
			end
		end
	end)
end

ART.esquema = function(c, alive)
	local p = tallerPanel(c, 300, 155, 420, 270)
	A.label(p, 210, 20, 380, 18, "ESQUEMA", 12, LATON, UI.font.bold)
	local items = {
		{ "Inicio y meta", nil }, { "Inicio", rgb(120, 230, 160) }, { "Marcadores", nil }, { "Giro", rgb(255, 255, 255) },
		{ "Suelo", nil }, { "Losa ancha", rgb(214, 196, 166) }, { "Decorado", nil }, { "Pino", rgb(60, 110, 70) },
	}
	local eyes = {}
	for i, it in ipairs(items) do
		local y = 26 + i * 28
		if it[2] == nil then
			local h = A.label(p, 210, y, 380, 20, "–  " .. it[1], 13, LATON, UI.font.bold)
			h.TextXAlignment = Enum.TextXAlignment.Left
		else
			local r = A.rect(p, 210, y, 380, 24, TALLER_SOFT, 6)
			A.rect(r, 16, 12, 12, 12, it[2], 3)
			local l = A.label(r, 170, 12, 260, 20, it[1], 13, CREMA, UI.font.bold)
			l.TextXAlignment = Enum.TextXAlignment.Left
			local eye = A.rect(r, 330, 12, 22, 12, CREMA, 6)
			A.rect(eye, 11, 6, 6, 6, TALLER, 3)
			A.rect(r, 360, 14, 12, 9, CREMA, 2)
			table.insert(eyes, eye)
		end
	end
	task.spawn(function()
		while alive() do
			local eye = eyes[4]
			eye.BackgroundTransparency = 0.6
			if not hold(alive, 1.2) then
				return
			end
			eye.BackgroundTransparency = 0
			if not hold(alive, 1.2) then
				return
			end
		end
	end)
end

ART.propiedades = function(c, alive)
	local p = tallerPanel(c, 300, 150, 420, 250)
	A.label(p, 210, 20, 380, 18, "PROPIEDADES", 12, LATON, UI.font.bold)
	local colors = { rgb(226, 98, 82), rgb(122, 196, 110), rgb(92, 150, 230) }
	local values = {}
	for row, title in ipairs({ "POSICIÓN", "TAMAÑO", "GIRO" }) do
		local y = 30 + row * 58
		local t = A.label(p, 210, y - 22, 380, 14, title, 11, LATON, UI.font.bold)
		t.TextXAlignment = Enum.TextXAlignment.Left
		for i, axis in ipairs({ "X", "Y", "Z" }) do
			local x = 30 + (i - 1) * 126
			local grip = A.rect(p, x + 10, y, 20, 26, colors[i], 6)
			A.label(grip, 10, 13, 20, 20, axis, 12, rgb(255, 255, 255))
			local box = A.rect(p, x + 66, y, 88, 26, rgb(18, 16, 15), 6)
			values[#values + 1] = A.label(box, 44, 13, 80, 20, tostring(({ { 12, 3, -6 }, { 8, 1, 4 }, { 0, 90, 0 } })[row][i]), 14, CREMA, UI.font.bold)
		end
	end
	task.spawn(function()
		local v = 12
		while alive() do
			for _ = 1, 5 do
				v += 1
				values[1].Text = tostring(v)
				if not hold(alive, 0.18) then
					return
				end
			end
			if not hold(alive, 0.8) then
				return
			end
			v = 12
			values[1].Text = "12"
			if not hold(alive, 0.6) then
				return
			end
		end
	end)
end

ART.zona = function(c, alive)
	local tiles = {}
	for i = 0, 4 do
		for k = 0, 2 do
			local t = A.rect(c, 110 + i * 46, 140 + k * 46, 42, 42, (i + k) % 2 == 0 and rgb(214, 196, 166) or rgb(200, 180, 150), 6)
			t.Visible = false
			table.insert(tiles, t)
		end
	end
	A.label(c, 200, 270, 260, 22, "Rellenar", 16, INK_SOFT, UI.font.bold)
	local steps = {}
	for i = 0, 4 do
		local s = A.rect(c, 400 + i * 36, 210 - i * 26, 34, 24, rgb(176, 112, 78), 5)
		s.Visible = false
		steps[i + 1] = s
	end
	A.label(c, 470, 270, 220, 22, "Apilar", 16, INK_SOFT, UI.font.bold)
	task.spawn(function()
		while alive() do
			for _, t in ipairs(tiles) do
				t.Visible = false
			end
			for _, s in ipairs(steps) do
				s.Visible = false
			end
			for i, t in ipairs(tiles) do
				t.Visible = true
				A.pop(t, 0, 0.4)
				if i % 3 == 0 and not hold(alive, 0.08) then
					return
				end
			end
			for _, s in ipairs(steps) do
				s.Visible = true
				A.pop(s, 0, 0.4)
				if not hold(alive, 0.18) then
					return
				end
			end
			if not hold(alive, 1.6) then
				return
			end
		end
	end)
end

ART.circular = function(c, alive)
	local cx, cy = 300, 150
	local ring = A.rect(c, cx, cy, 190, 190, rgb(18, 16, 15), 95)
	ring.BackgroundTransparency = 0.6
	local labels = { "Copiar", "Pegar", "Duplicar", "Borrar", "Girar", "Centrar", "Propie-\ndades", "Esquema" }
	local bubbles = {}
	for i, t in ipairs(labels) do
		local a = -math.pi / 2 + (i - 1) / #labels * math.pi * 2
		local b = A.rect(c, cx + math.cos(a) * 92, cy + math.sin(a) * 92, 62, 62, TALLER, 31)
		A.label(b, 31, 31, 58, 40, t, 11, CREMA, UI.font.bold)
		bubbles[i] = b
	end
	A.rect(c, cx, cy, 10, 10, LATON, 5)
	task.spawn(function()
		while alive() do
			for i, b in ipairs(bubbles) do
				A.pop(b, i * 0.03, 0.4)
			end
			if not hold(alive, 1.2) then
				return
			end
			bubbles[3].BackgroundColor3 = LATON
			if not hold(alive, 1.2) then
				return
			end
			bubbles[3].BackgroundColor3 = TALLER
		end
	end)
end

ART.bucle = function(c, alive)
	local bar = A.rect(c, 300, 140, 500, 16, rgb(48, 42, 38), 8)
	local loop = A.rect(bar, 250, 8, 140, 26, LATON, 6)
	loop.BackgroundTransparency = 0.6
	for _, s in ipairs({ { 120, 30, rgb(232, 160, 70) }, { 330, 22, rgb(232, 104, 88) }, { 400, 34, rgb(232, 160, 70) } }) do
		A.rect(bar, s[1], 22, s[2], 5, s[3], 2)
	end
	local cursor = A.rect(bar, 180, 8, 4, 30, CREMA, 2)
	A.label(c, 300, 200, 420, 22, "A–B: el tramo se repite al reproducir", 15, INK_SOFT, UI.font.bold)
	A.label(c, 300, 236, 460, 22, "rojo y naranja: toques muy seguidos (lo difícil)", 15, INK_SOFT, UI.font.bold)
	task.spawn(function()
		while alive() do
			for x = 180, 320, 4 do
				cursor.Position = UDim2.new(0, x, 0, 8)
				if not hold(alive, 0.03) then
					return
				end
			end
		end
	end)
end

ART.final = function(c, alive, ctx)
	local diploma = A.rect(c, 300, 150, 420, 240, rgb(255, 250, 236), 18)
	UI.stroke(diploma, rgb(226, 180, 66), 4, 0)
	A.label(diploma, 210, 40, 400, 40, "🎓 DIPLOMA", 30, rgb(160, 120, 30))
	A.label(diploma, 210, 92, 380, 30, "Academia del Editor", 18, INK_SOFT, UI.font.bold)
	A.label(diploma, 210, 134, 380, 40, ctx and ctx.name or "", 30, rgb(144, 118, 224))
	A.label(diploma, 210, 186, 380, 30, "Arquitecto 🎓  ·  +100 ♪", 18, rgb(18, 90, 60))
	A.pop(diploma, 0.1, 0.3)
	task.spawn(function()
		local rng = Random.new()
		while alive() do
			local bit = A.rect(c, rng:NextInteger(20, 580), -10, 10, 14, PASTEL[rng:NextInteger(1, 6)], 3, "Confetti")
			tween(bit, rng:NextNumber(1.4, 2.2), { Position = UDim2.new(0, bit.Position.X.Offset + rng:NextInteger(-40, 40), 0, 320), Rotation = rng:NextInteger(-360, 360) }, Enum.EasingStyle.Linear)
			task.delay(2.4, function()
				bit:Destroy()
			end)
			if not hold(alive, 0.08) then
				return
			end
		end
	end)
end

EditorTutor.ART = ART

----------------------------------------------------------------------
-- Arrancar: el profe en su sitio, el bocadillo y la clase
----------------------------------------------------------------------

--[[
	ctx: { gui (ScreenGui de la plaza), canEdit (bool), setHud(bool),
	       freeze(bool), inLobby() -> bool, celebrate(info), sounds }
]]
function EditorTutor.start(ctx)
	local player = Players.LocalPlayer
	-- El sitio sale de los datos (Lobby.tutorSpot): con StreamingEnabled el
	-- pabellon puede no haber llegado todavia (ver Lobby.academyFrame).
	local spot = Lobby.tutorSpot()

	local folder = Instance.new("Folder")
	folder.Name = "LocalTutor"
	folder.Parent = workspace
	-- El profe es el avatar del dueño (lo arma el servidor); si no llega,
	-- el noob de bloques.
	local template = Modules:WaitForChild("TutorAvatar", 20)
	local profe = template and makeAvatarProfe(folder, spot, template) or makeProfe(folder, spot)
	local teacherName = template and template:GetAttribute("DisplayName") or "Noob"
	local teacherId = template and template:GetAttribute("UserId")
	local self = { active = false, at = 1 }

	-- El bocadillo y el aviso para empezar.
	local head = profe.parts.Head
	local bubble = Instance.new("BillboardGui")
	bubble.Name = "Bubble"
	bubble.Adornee = head
	bubble.Size = UDim2.new(0, 230, 0, 64)
	bubble.StudsOffsetWorldSpace = Vector3.new(0, 3.4, 0)
	bubble.MaxDistance = 70
	bubble.LightInfluence = 0
	bubble.Parent = folder
	local bubbleFrame = Instance.new("Frame")
	bubbleFrame.Size = UDim2.new(1, 0, 1, -10)
	bubbleFrame.BackgroundColor3 = Color3.new(1, 1, 1)
	bubbleFrame.Parent = bubble
	UI.corner(bubbleFrame, 16)
	UI.stroke(bubbleFrame, UI.pastel.lilac.lip, 3, 0)
	local bubbleText = Instance.new("TextLabel")
	bubbleText.BackgroundTransparency = 1
	bubbleText.Size = UDim2.new(1, -16, 1, 0)
	bubbleText.Position = UDim2.new(0, 8, 0, 0)
	bubbleText.Font = UI.font.display
	bubbleText.TextSize = 16
	bubbleText.TextWrapped = true
	-- (12/11/2026) el globo es blanco: letra oscura (la "ink" es crema desde
	-- el rediseño y no se leía)
	bubbleText.TextColor3 = UI.pastel.lilac.lip
	bubbleText.Text = "¡Hola! ¿Te enseño a usar el editor? 🎓"
	bubbleText.Parent = bubbleFrame
	local tail = Instance.new("Frame")
	tail.AnchorPoint = Vector2.new(0.5, 0.5)
	tail.Position = UDim2.new(0.5, 0, 1, -6)
	tail.Size = UDim2.new(0, 16, 0, 16)
	tail.Rotation = 45
	tail.BackgroundColor3 = Color3.new(1, 1, 1)
	tail.Parent = bubble
	UI.stroke(tail, UI.pastel.lilac.lip, 3, 0)
	local idleLines = {
		"¡Hola! ¿Te enseño a usar el editor? 🎓",
		"¡Pulsa E y aprende a crear niveles!",
		"¿Sabías que puedes hacer tus propios niveles?",
		"La clase dura poquito… ¡y hay diploma!",
	}

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Aprender el editor"
	prompt.ObjectText = "Profe " .. teacherName
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = profe.parts.Torso

	----------------------------------------------------------------
	-- La interfaz de la clase

	local screen = Instance.new("ScreenGui")
	screen.Name = "EditorTutor"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = 30
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Enabled = false
	screen.Parent = player:WaitForChild("PlayerGui")

	-- La pizarra: capitulos arriba, titulo y el dibujo.
	local board = Instance.new("Frame")
	board.Name = "Board"
	board.AnchorPoint = Vector2.new(0, 0)
	board.Position = UDim2.new(0, 22, 0, 60)
	board.Size = UDim2.new(0, 640, 0, 430)
	board.BackgroundColor3 = PAPER
	board.Parent = screen
	UI.corner(board, 26)
	UI.stroke(board, UI.pastel.lilac.lip, 4, 0)
	UI.fit(board, 1280, 760, 0.5, 1)
	local chapters = Instance.new("Frame")
	chapters.BackgroundTransparency = 1
	chapters.Position = UDim2.new(0, 16, 0, 12)
	chapters.Size = UDim2.new(1, -32, 0, 40)
	chapters.Parent = board
	UI.list(chapters, 6, true)
	local chapterTiles = {}
	for i, chapter in ipairs(EditorTutor.CHAPTERS) do
		chapterTiles[i] = UI.tile(chapters, {
			name = "Chapter" .. i, icon = chapter.icon, iconSize = 18, tint = "cloud", order = i, shine = false,
			width = UDim2.new(0, 80, 0, 40), radius = 14, hoverScale = 1.1,
		})
	end
	local stepTitle = Instance.new("TextLabel")
	stepTitle.BackgroundTransparency = 1
	stepTitle.Font = UI.font.display
	stepTitle.TextSize = 28
	stepTitle.TextColor3 = rgb(144, 118, 224)
	stepTitle.TextXAlignment = Enum.TextXAlignment.Left
	stepTitle.Position = UDim2.new(0, 22, 0, 58)
	stepTitle.Size = UDim2.new(1, -44, 0, 36)
	stepTitle.Parent = board
	local canvasHolder = Instance.new("Frame")
	canvasHolder.Name = "Art"
	canvasHolder.BackgroundColor3 = Color3.new(1, 1, 1)
	canvasHolder.Position = UDim2.new(0.5, 0, 0, 104)
	canvasHolder.AnchorPoint = Vector2.new(0.5, 0)
	canvasHolder.Size = UDim2.new(0, 600, 0, 300)
	canvasHolder.ClipsDescendants = true
	canvasHolder.Parent = board
	UI.corner(canvasHolder, 18)

	-- El dialogo, abajo.
	local dialog = Instance.new("Frame")
	dialog.Name = "Dialog"
	dialog.AnchorPoint = Vector2.new(0.5, 1)
	dialog.Position = UDim2.new(0.5, 0, 1, -16)
	dialog.Size = UDim2.new(0, 860, 0, 176)
	dialog.BackgroundColor3 = Color3.new(1, 1, 1)
	dialog.Parent = screen
	UI.corner(dialog, 28)
	UI.stroke(dialog, UI.pastel.butter.lip, 4, 0)
	UI.fit(dialog, 980, 700, 0.5, 1)
	do
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = ColorSequence.new(Color3.new(1, 1, 1), UI.pastel.butter.top)
		g.Parent = dialog
	end
	local face = Instance.new("Frame")
	face.Name = "Face"
	face.BackgroundColor3 = rgb(245, 205, 48)
	face.Position = UDim2.new(0, 20, 0, 20)
	face.Size = UDim2.new(0, 96, 0, 96)
	face.Parent = dialog
	UI.corner(face, 22)
	UI.stroke(face, rgb(200, 160, 30), 3, 0)
	local faceText = Instance.new("TextLabel")
	faceText.BackgroundTransparency = 1
	faceText.Size = UDim2.new(1, 0, 1, 0)
	faceText.Font = UI.font.display
	faceText.TextSize = 30
	faceText.Text = "• ‿ •"
	faceText.TextColor3 = rgb(40, 40, 40)
	faceText.Parent = face
	local nameTag = Instance.new("TextLabel")
	nameTag.BackgroundColor3 = UI.pastel.lilac.fill
	nameTag.Position = UDim2.new(0, 14, 0, 122)
	nameTag.Size = UDim2.new(0, 108, 0, 30)
	nameTag.Font = UI.font.display
	nameTag.TextSize = 16
	nameTag.Text = "Profe " .. teacherName
	nameTag.TextScaled = true
	-- La cara del dialogo: la foto del profe (si es un avatar).
	if teacherId then
		task.spawn(function()
			local ok, image = pcall(function()
				return Players:GetUserThumbnailAsync(teacherId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
			end)
			if ok and image then
				faceText.Visible = false
				local photo = Instance.new("ImageLabel")
				photo.BackgroundTransparency = 1
				photo.Size = UDim2.new(1, 0, 1, 0)
				photo.Image = image
				photo.Parent = face
				UI.corner(photo, 22)
				face.BackgroundColor3 = UI.pastel.sky.fill
			end
		end)
	end
	nameTag.TextColor3 = UI.pastel.lilac.ink
	nameTag.Parent = dialog
	UI.corner(nameTag, 15)
	local speech = Instance.new("TextLabel")
	speech.Name = "Speech"
	speech.BackgroundTransparency = 1
	speech.Position = UDim2.new(0, 140, 0, 18)
	speech.Size = UDim2.new(1, -160, 0, 96)
	speech.Font = UI.font.bold
	speech.TextSize = 19
	speech.TextWrapped = true
	speech.RichText = true
	speech.TextXAlignment = Enum.TextXAlignment.Left
	speech.TextYAlignment = Enum.TextYAlignment.Top
	speech.TextColor3 = INK
	speech.Parent = dialog
	local progress = Instance.new("TextLabel")
	progress.BackgroundTransparency = 1
	progress.Position = UDim2.new(0, 140, 1, -50)
	progress.Size = UDim2.new(0, 260, 0, 30)
	progress.Font = UI.font.bold
	progress.TextSize = 14
	progress.TextXAlignment = Enum.TextXAlignment.Left
	progress.TextColor3 = INK_SOFT
	progress.Parent = dialog
	local exitButton = UI.tile(dialog, { name = "Exit", icon = "✕", iconSize = 18, tint = "coral", width = UDim2.new(0, 50, 0, 46), radius = 16, shine = false })
	exitButton.AnchorPoint = Vector2.new(1, 1)
	exitButton.Position = UDim2.new(1, -330, 1, -14)
	local backButton = UI.tile(dialog, { name = "Back", text = "◀ Atrás", tint = "cloud", layout = "row", textSize = 18, width = UDim2.new(0, 120, 0, 46), radius = 16, shine = false })
	backButton.AnchorPoint = Vector2.new(1, 1)
	backButton.Position = UDim2.new(1, -196, 1, -14)
	local nextButton = UI.tile(dialog, { name = "Next", text = "Siguiente ▶", tint = "mint", layout = "row", textSize = 19, width = UDim2.new(0, 170, 0, 46), radius = 16, pulse = true })
	nextButton.AnchorPoint = Vector2.new(1, 1)
	nextButton.Position = UDim2.new(1, -18, 1, -14)

	-- La pizarra 3D del pabellon: el capitulo y el titulo en grande. Se
	-- pinta cuando la pizarra llega al cliente (streaming), y otra vez si
	-- se va y vuelve.
	local boardTitle, boardIcon
	local function paintBoard(boardPart)
		if boardPart:FindFirstChild("Lesson") then
			return
		end
		local surface = Instance.new("SurfaceGui")
		surface.Name = "Lesson"
		surface.Face = Enum.NormalId.Back
		surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		surface.PixelsPerStud = 40
		surface.LightInfluence = 0
		surface.Parent = boardPart
		boardIcon = Instance.new("TextLabel")
		boardIcon.BackgroundTransparency = 1
		boardIcon.Size = UDim2.new(1, 0, 0.5, 0)
		boardIcon.Font = UI.font.display
		boardIcon.TextScaled = true
		boardIcon.Text = "🎓"
		boardIcon.Parent = surface
		boardTitle = Instance.new("TextLabel")
		boardTitle.BackgroundTransparency = 1
		boardTitle.Position = UDim2.new(0.05, 0, 0.55, 0)
		boardTitle.Size = UDim2.new(0.9, 0, 0.35, 0)
		boardTitle.Font = UI.font.display
		boardTitle.TextScaled = true
		boardTitle.TextColor3 = rgb(144, 118, 224)
		boardTitle.Text = "Academia del Editor"
		boardTitle.Parent = surface
	end
	task.spawn(function()
		while folder.Parent do
			local lobby = workspace:FindFirstChild("Lobby")
			local boardPart = lobby and lobby:FindFirstChild("AcademyBoard", true)
			if boardPart then
				paintBoard(boardPart)
			end
			task.wait(2)
		end
	end)

	----------------------------------------------------------------
	-- Mostrar un paso

	local artToken = 0
	local typing = false
	local fullText = ""
	local function textOf(step)
		local text = step.say
		if step.sayOther and not ctx.canEdit then
			text = step.sayOther
		end
		text = string.gsub(text, "%%t", teacherName)
		return (string.gsub(text, "%%s", player.DisplayName))
	end

	local function show(index)
		self.at = math.clamp(index, 1, #STEPS)
		local entry = STEPS[self.at]
		local step = entry.step
		local chapter = EditorTutor.CHAPTERS[entry.chapter]
		for i, tile in ipairs(chapterTiles) do
			UI.retint(tile, i == entry.chapter and "lilac" or (i < entry.chapter and "mint" or "cloud"))
		end
		stepTitle.Text = chapter.icon .. "  " .. step.title
		progress.Text = string.format("Capítulo %d de %d · %s · paso %d/%d", entry.chapter, #EditorTutor.CHAPTERS, chapter.title, self.at, #STEPS)
		UI.setTileText(nextButton, step.final and "¡Diploma! 🎓" or "Siguiente ▶")
		backButton.Visible = self.at > 1
		if boardTitle then
			boardTitle.Text = step.title
			boardIcon.Text = chapter.icon
		end
		-- El dibujo nuevo (el viejo se apaga solo con el token).
		artToken += 1
		local token = artToken
		for _, child in ipairs(canvasHolder:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		local canvas = Instance.new("Frame")
		canvas.BackgroundTransparency = 1
		canvas.Size = UDim2.new(1, 0, 1, 0)
		canvas.Parent = canvasHolder
		local art = ART[step.art]
		if art then
			task.spawn(art, canvas, function()
				return artToken == token and self.active and canvas.Parent ~= nil
			end, { name = player.DisplayName })
		end
		UI.pop(canvasHolder, 0.94)
		profe.gesture = step.gesture or "talk"
		-- El texto se escribe solo, con un tic de voz.
		fullText = textOf(step)
		speech.Text = fullText
		speech.MaxVisibleGraphemes = 0
		typing = true
		local myToken = token
		task.spawn(function()
			local total = utf8.len(speech.ContentText) or #speech.ContentText
			local shown = 0
			while shown < total and typing and artToken == myToken do
				shown += 2
				speech.MaxVisibleGraphemes = shown
				profe.talking = true
				if shown % 6 == 0 then
					UI.hover()
				end
				task.wait(0.022)
			end
			if artToken == myToken then
				speech.MaxVisibleGraphemes = -1
				typing = false
				profe.talking = false
			end
		end)
	end

	----------------------------------------------------------------
	-- Empezar, avanzar y salir

	local savedCamera = nil
	local function frameCamera()
		local camera = workspace.CurrentCamera
		savedCamera = { type = camera.CameraType, cframe = camera.CFrame }
		camera.CameraType = Enum.CameraType.Scriptable
		-- Delante del profe y corrida hacia la pizarra (que esta a su
		-- derecha, +X): en pantalla el profe queda a la derecha y la
		-- pizarra a la izquierda, debajo de la pizarra 2D.
		local eye = spot * CFrame.new(3.5, 4.8, -15)
		local target = spot * CFrame.new(4.6, 3.6, 0)
		tween(camera, 1, { CFrame = CFrame.lookAt(eye.Position, target.Position) }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)
	end
	-- Tu personaje se esconde durante la clase (si no, tapa la camara).
	local function hideCharacter(hidden)
		local character = player.Character
		if not character then
			return
		end
		for _, d in ipairs(character:GetDescendants()) do
			if d:IsA("BasePart") or d:IsA("Decal") then
				d.LocalTransparencyModifier = hidden and 1 or 0
			end
		end
	end
	local function restoreCamera()
		local camera = workspace.CurrentCamera
		camera.CameraType = (savedCamera and savedCamera.type) or Enum.CameraType.Custom
		if camera.CameraType ~= Enum.CameraType.Scriptable then
			camera.CameraType = Enum.CameraType.Custom
		end
	end

	function self.begin()
		if self.active or (ctx.inLobby and not ctx.inLobby()) then
			return
		end
		self.active = true
		prompt.Enabled = false
		bubble.Enabled = false
		if ctx.setHud then
			ctx.setHud(false)
		end
		if ctx.freeze then
			ctx.freeze(true)
		end
		frameCamera()
		hideCharacter(true)
		screen.Enabled = true
		UI.whoosh()
		UI.pop(board, 0.6)
		UI.pop(dialog, 0.6)
		show(1)
	end

	function self.stop()
		if not self.active then
			return
		end
		self.active = false
		typing = false
		artToken += 1
		screen.Enabled = false
		profe.gesture = "wave"
		profe.talking = false
		restoreCamera()
		hideCharacter(false)
		if ctx.setHud then
			ctx.setHud(true)
		end
		if ctx.freeze then
			ctx.freeze(false)
		end
		prompt.Enabled = true
		bubble.Enabled = true
		bubbleText.Text = "¡Vuelve cuando quieras! 👋"
		if boardTitle then
			boardTitle.Text = "Academia del Editor"
			boardIcon.Text = "🎓"
		end
		task.delay(3, function()
			if not self.active then
				profe.gesture = "idle"
			end
		end)
	end

	local function finish()
		local step = STEPS[self.at].step
		self.stop()
		if step.final then
			task.spawn(function()
				local ok, result = pcall(function()
					return Modules:WaitForChild("Remotes"):WaitForChild("ClaimTutor"):InvokeServer()
				end)
				if ok and typeof(result) == "table" and result.ok and ctx.celebrate then
					ctx.celebrate({ icon = "🎓", title = "¡DIPLOMA!", subtitle = "Título: Arquitecto 🎓", notas = result.reward, tint = "lilac" })
				end
			end)
			profe.gesture = "jump"
			bubbleText.Text = "¡Eres un crack! ¡A crear! 🎉"
		end
	end

	local function nextStep()
		if not self.active then
			return
		end
		if typing then
			-- El primer toque termina de escribir; el segundo pasa.
			typing = false
			speech.MaxVisibleGraphemes = -1
			profe.talking = false
			return
		end
		if self.at >= #STEPS then
			finish()
		else
			show(self.at + 1)
		end
	end
	local function backStep()
		if self.active and self.at > 1 then
			show(self.at - 1)
		end
	end

	nextButton.MouseButton1Click:Connect(nextStep)
	backButton.MouseButton1Click:Connect(backStep)
	exitButton.MouseButton1Click:Connect(function()
		self.stop()
	end)
	for i, tile in ipairs(chapterTiles) do
		tile.MouseButton1Click:Connect(function()
			for s, entry in ipairs(STEPS) do
				if entry.chapter == i and entry.index == 1 then
					show(s)
					return
				end
			end
		end)
	end
	prompt.Triggered:Connect(function()
		self.begin()
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if not self.active or processed then
			return
		end
		local key = input.KeyCode
		if key == Enum.KeyCode.Right or key == Enum.KeyCode.Space or key == Enum.KeyCode.Return or key == Enum.KeyCode.ButtonA then
			nextStep()
		elseif key == Enum.KeyCode.Left or key == Enum.KeyCode.DPadLeft then
			backStep()
		elseif key == Enum.KeyCode.Escape or key == Enum.KeyCode.ButtonB then
			self.stop()
		end
	end)

	----------------------------------------------------------------
	-- La vida del profe

	local idleClock = 0
	local lineIndex = 1
	local conn = RunService.Heartbeat:Connect(function(dt)
		if not folder.Parent then
			return
		end
		local t = os.clock()
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local lookAt = nil
		if self.active then
			-- En clase mira a la camara (a quien aprende).
			lookAt = workspace.CurrentCamera.CFrame.Position
		elseif root then
			lookAt = root.Position
		end
		profe.apply(dt, t, lookAt)
		if self.active then
			return
		end
		-- Fuera de clase: de vez en cuando hace algo.
		idleClock += dt
		local near = root and (root.Position - spot.Position).Magnitude < 30
		if idleClock > 7 then
			idleClock = 0
			if near then
				profe.gesture = "wave"
				lineIndex = lineIndex % #idleLines + 1
				bubbleText.Text = idleLines[lineIndex]
				UI.pop(bubbleFrame, 1.15)
			else
				local options = { "idle", "stretch", "scratch", "think" }
				profe.gesture = options[math.random(1, #options)]
			end
			task.delay(2.2, function()
				if not self.active then
					profe.gesture = "idle"
				end
			end)
		end
	end)
	folder.Destroying:Connect(function()
		conn:Disconnect()
	end)

	return self
end

return EditorTutor
