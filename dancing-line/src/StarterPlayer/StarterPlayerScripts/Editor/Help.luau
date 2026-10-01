--[[
	Help
	El texto de la ayuda del editor (boton "?"): primeros pasos y todos los
	controles, con raton y teclado y con el dedo. Solo datos; la interfaz
	lo pinta. Si se anade un atajo o un boton, se anade aqui tambien.

	Parte del editor (ver Editor/init.luau).
]]

return {
	{
		title = "Primeros pasos",
		lines = {
			"1. Construir: elige una pieza abajo y toca el suelo para colocarla.",
			"2. Editar: toca una pieza para elegirla y muévela con las flechas que aparecen, o con la pestaña Transformar.",
			"3. La línea de tiempo (abajo) es la canción: mueve el cursor y verás dónde está la línea en ese segundo.",
			"4. Animar: elige una pieza, pon el cursor en el golpe de la música y elige qué hace (sube, aparece...).",
			"5. Probar o Probar aquí (arriba) para jugarlo. Guardar lo guarda en tu cuenta.",
		},
	},
	{
		title = "Ratón y teclado",
		lines = {
			"Clic: colocar / elegir / borrar según el modo (1, 2, 3).",
			"Shift + clic: sumar o quitar de la selección. Arrastrar en vacío: barrer.",
			"Clic derecho + mover: girar la cámara. Botón central: desplazar. Rueda: acercar.",
			"W A S D: mover la cámara. I / O: subir y bajar. Shift: más rápido. Q / E: girar 45° (o la pieza, al construir).",
			"Flechas: mover la selección. Re Pág / Av Pág: subir y bajar. R: girar 90°. T: volcar.",
			"Ctrl+Z / Ctrl+Y: deshacer / rehacer. Ctrl+C / Ctrl+V: copiar / pegar. Supr: borrar. Esc: soltar.",
			"Espacio: reproducir la canción. , y .: giro anterior / siguiente. G: ver todo. F: centrar. H: plegar abajo.",
			"Ctrl+S: guardar. Ctrl+Shift+C / Ctrl+Shift+V: copiar / pegar estado (animación, grupos, color) sin mover.",
			"Ritmo: arrastra las marcas de la línea de tiempo para mover un giro.",
		},
	},
	{
		title = "Con el dedo",
		lines = {
			"Tocar: colocar / elegir / borrar según el modo.",
			"Un dedo: girar la cámara. Dos dedos: desplazar. Pellizcar: acercar y alejar.",
			"↻ Girar pieza: gira la pieza antes de colocarla.",
			"Sumar: los toques suman a la selección. Barrer: arrastrar sobre el vacío elige lo que quede dentro.",
			"▼ en la línea de tiempo pliega el panel de abajo para ver más mundo.",
		},
	},
	{
		title = "Bueno saber",
		lines = {
			"Todo se deshace: cada acción es un paso de Deshacer.",
			"Sólido (mata) y Suelo (se pisa) están en Transformar: el resto es decoración.",
			"Un grupo (número) une piezas; un Trigger anima a todo su grupo a la vez.",
			"Copias… guarda las versiones anteriores de cada guardado: puedes volver a una.",
			"Pasa el ratón por encima de un botón para ver qué hace. El botón Guía te enseña todo paso a paso.",
		},
	},
}
