--[[
	Level01
	Un nivel es un ARCHIVO DE DATOS, no codigo ni geometria.

	Puede definir sus giros de dos formas:

	1. turns  = lista explicita de instantes de la cancion, en segundos.
	            Es lo que produce el editor de niveles. Si existe, manda.

	2. sections = estructura ritmica generada desde el tempo.
	            beats = cuantos beats dura cada tramo antes del giro.
	            turns = cuantos giros seguidos usan ese espaciado.
	            Util para prototipar rapido sin marcar a mano.

	Este nivel todavia usa sections porque su ritmo es regular. Cuando lo
	marques con el editor, pega aqui la tabla turns que te imprima y borra
	sections.
]]

return {
	name = "Nivel 1",

	-- En que lugar transcurre. Los nombres validos estan en Config.themes.
	theme = "bosque",

	-- Un CAMPO y no un pasillo: una meseta de este ancho (en studs) sigue
	-- la ruta, con arboles sembrados encima. Se muere por caerse del borde
	-- o chocar con un arbol, no por girar unos milisegundos tarde: el
	-- primer nivel ensena el ritmo sin castigar el mejor error. Quitar
	-- esta linea lo vuelve un pasillo.
	fieldWidth = 52,

	-- Pista con licencia de Roblox (Creator Store, gratis).
	audioId = "rbxassetid://91109027785901",

	-- Tempo de la cancion. Sigue siendo un supuesto sin verificar.
	-- El editor tiene un modo de tap tempo para medirlo de verdad.
	bpm = 120,

	-- Segundos entre el inicio del audio y el primer beat real.
	firstBeatOffset = 0,

	-- Cuantos studs avanza la linea por cada beat.
	-- Sube esto para que se sienta mas rapida sin tocar la musica.
	studsPerBeat = 7,

	-- Un nivel bien disenado ENSENA antes de exigir: las primeras secciones
	-- son amplias y las zonas tensas llegan despues, siempre con un respiro
	-- detras.
	sections = {
		{ beats = 4, turns = 6 },   -- introduccion: tiempo de sobra para leer el camino
		{ beats = 2, turns = 8 },   -- pulso base
		{ beats = 4, turns = 2 },   -- respiro
		{ beats = 2, turns = 10 },
		{ beats = 1, turns = 4 },   -- primera zona tensa
		{ beats = 4, turns = 2 },   -- respiro despues de la tension
		{ beats = 2, turns = 8 },
		{ beats = 1, turns = 6 },   -- clima
		{ beats = 4, turns = 2 },   -- cierre
	},
}
