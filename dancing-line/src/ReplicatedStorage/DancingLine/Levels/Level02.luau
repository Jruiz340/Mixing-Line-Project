return {
	name = "Nivel 2",
	theme = "cueva",
	audioId = "rbxassetid://91109027785901",
	bpm = 120.00,
	firstBeatOffset = 0,
	studsPerBeat = 7,

	-- 74 giros. Marcados a mano con el editor y luego depurados:
	-- se quitaron los pares cuya separacion era menor que la ventana de
	-- tolerancia (quedaban ambiguos) y se aflojaron los primeros 12 segundos
	-- para que el nivel ensene antes de exigir.
	turns = {
		1.000, 2.000, 3.000, 4.750, 5.750, 6.750, 9.500, 10.500,
		12.250, 13.250, 14.250, 15.250, 16.250, 17.000, 18.000, 19.000,
		20.000, 20.750, 21.750, 22.750, 23.500, 24.500, 25.500, 26.500,
		27.250, 28.250, 29.250, 30.250, 31.000, 32.250, 32.750, 33.500,
		34.250, 34.750, 35.250, 36.250, 36.750, 37.250, 38.000, 38.500,
		39.000, 39.750, 40.500, 41.000, 41.750, 42.250, 42.750, 43.500,
		44.250, 44.750, 45.500, 46.000, 46.500, 47.500, 48.000, 48.500,
		49.250, 49.750, 50.250, 51.000, 51.750, 52.250, 53.000, 53.500,
		54.000, 55.000, 55.500, 56.000, 56.750, 57.250, 57.750, 58.500,
		59.000, 59.750,
	},
}