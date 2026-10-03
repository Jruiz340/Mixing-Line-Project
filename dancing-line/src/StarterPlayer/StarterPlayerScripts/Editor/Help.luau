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
			"5. Probar aquí (o P) lo juega dentro del editor sin salir; Probar lo juega en el juego de verdad y lo verifica. Guardar lo guarda en tu cuenta.",
		},
	},
	{
		title = "Ratón y teclado",
		lines = {
			"Clic: colocar / elegir / borrar según el modo (1, 2, 3, 4). Doble clic en una pieza: elegirla y encuadrarla.",
			"Al construir, mantener pulsado y arrastrar pinta una pieza en cada celda nueva; todo es UN solo deshacer.",
			"C: la capa salta a la altura de la cara que señalas (así no hay que contar con ▲▼). X: siguiente paso de rejilla.",
			"Y mantenida: borrar sin cambiar de modo; al soltarla vuelves a lo que estabas.",
			"Shift + clic: sumar o quitar de la selección. Arrastrar en vacío: barrer.",
			"Clic derecho + mover: girar la cámara. Botón central: desplazar. Rueda: acercar hacia donde apunta el ratón.",
			"W A S D: mover la cámara. I / O: subir y bajar. Shift: más rápido. Q / E: girar 45° (o la pieza, al construir).",
			"Flechas: mover la selección (Shift ×4, Alt fino). Re Pág / Av Pág: subir y bajar. R: girar 90°. T: volcar.",
			"[ / ]: bajar o subir la capa de construcción.",
			"Ctrl+Z / Ctrl+Y: deshacer / rehacer. Ctrl+C / Ctrl+V: copiar / pegar. Ctrl+D: duplicar. Ctrl+A: elegir todo.",
			"Supr: borrar. Esc: soltar. F: encuadrar lo elegido (sin nada, todo). G: ver todo el nivel. H: plegar abajo.",
			"Espacio: reproducir. , y .: giro anterior / siguiente (con Shift, beat a beat). Inicio / Fin: principio / último giro.",
			"L: la cámara sigue a la línea al reproducir. P: probar aquí dentro del editor (Shift+P desde el principio); Esc para.",
			"Ctrl+S: guardar. Ctrl+Shift+C / Ctrl+Shift+V: copiar / pegar estado (animación, grupos, color) sin mover.",
			"Ritmo: arrastra las marcas de la línea de tiempo para mover un giro.",
			"K: marcar un golpe que no es un giro (Shift+K quita). Ctrl + , . saltan entre golpes marcados.",
			"V: ver en el suelo lo que verá el jugador. Ctrl+Shift+1..4 guarda la cámara; Ctrl+1..4 vuelve a ella.",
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
			"La línea dobla hacia donde HAY SUELO: cuelga suelo a un lado del camino y tendrás una ruta alternativa.",
			"Cruces (columna izquierda) marca dónde se puede doblar: cian la ruta normal, magenta un ramal, rojo que ahí se muere.",
			"Revisar (arriba a la izquierda) lista todo lo que está mal antes de publicar, y cada problema te lleva al sitio.",
			"Un nivel admite 6000 partes y 4000 objetos. Si te pasas, NO se guarda y Revisar te dice cuánto sobra.",
			"Todo se deshace: cada acción es un paso de Deshacer.",
			"Sólido (mata) y Suelo (se pisa) están en Transformar: el resto es decoración.",
			"Un grupo (número) une piezas; un Trigger anima a todo su grupo a la vez.",
			"Copias… guarda las versiones anteriores de cada guardado: puedes volver a una.",
			"Pasa el ratón por encima de un botón para ver qué hace. El botón Guía te enseña todo paso a paso.",
		},
	},
}
